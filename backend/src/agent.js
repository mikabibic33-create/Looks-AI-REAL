// The Looks AI face agent.
//
// The phone does the free part: it finds the face with Apple Vision, maps the landmark dots,
// measures light, angle, skin and brows, and crops a square around the face. It sends that
// crop and its findings here. This agent then:
//   1. checks the photo (one face, clearly an adult, a real photo) and reads what is visible,
//   2. picks only the changes the findings support and writes the image prompt,
//   3. makes the preview with the image model (the only step that costs real money),
//   4. checks the preview is still the same person, with nothing reshaped or lightened,
//   5. returns the preview and the list of changes. Nothing is saved on the server.
import { buildGlowUpPrompt, CHANGE_LABELS } from "./prompt.js";
import { cleanTips, gateReason, identityReason, RefusedError } from "./check.js";
import { ImageError } from "./image.js";

const MAX_PHOTO_BYTES = 3_000_000;

/** Plain messages the app can show as they are. */
export const MESSAGES = {
  bad_request: "Something went wrong sending the photo. Try again.",
  under_18: "The glow-up preview is for people 18 and over.",
  no_face: "We couldn't find a face. Face the camera in good light.",
  several_faces: "Only one person should be in the photo.",
  not_clearly_adult: "We can only make previews of adults. Try a clearer, straight-on photo.",
  not_a_photo: "Use a real photo taken with your camera.",
  face_not_clear: "Your face needs to be clear: face the camera, nothing covering it, good light.",
  photo_check_declined: "We couldn't use this photo. Try another one.",
  weekly_limit: "You've made this week's preview. A new one opens on Monday.",
  app_daily_cap: "Previews are busy right now. Try again in an hour.",
  daily_check_limit: "That's enough photo checks for today. Try again tomorrow.",
  not_same_person: "The preview didn't look enough like you, so we didn't keep it. Try again with a clearer photo.",
  extra_people: "The preview didn't come out right, so we didn't keep it. Try again.",
  skin_lightened: "The preview changed your skin colour, so we didn't keep it. Try again.",
  features_changed: "The preview changed your features, so we didn't keep it. Try again.",
  not_realistic: "The preview looked too edited, so we didn't keep it. Try again.",
  image_failed: "The preview couldn't be made right now. Try again later.",
  not_set_up: "The preview isn't set up yet.",
};

function fail(status, code, extra = {}) {
  return { status, json: { ok: false, code, message: MESSAGES[code] || MESSAGES.bad_request, ...extra } };
}

async function sha256(text) {
  const d = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(text));
  return [...new Uint8Array(d)].map((b) => b.toString(16).padStart(2, "0")).join("");
}

const asArray = (v) => (Array.isArray(v) ? v.filter((x) => typeof x === "string") : []);

/** Merges the phone's findings with what the photo check saw. Either can add a finding. */
export function mergeFindings(device = {}, seen = null) {
  const skin = new Set(asArray(device.skin));
  if (seen) for (const s of seen.skin) skin.add(s);
  const brows = seen && seen.brows !== "unclear" ? seen.brows : device.brows || "medium";
  return {
    skin: [...skin],
    brows: device.brows === "light_or_sparse" ? "light_or_sparse" : brows,
    facialHair: seen?.facial_hair && seen.facial_hair !== "unclear" ? seen.facial_hair : device.facialHair || "unclear",
  };
}

/**
 * @param {object} body   the request from the app (see README, "The API")
 * @param {object} env    keys and settings
 * @param {object} deps   { checker, editImage, limits } so tests can swap them
 */
export async function runFaceAgent(body, env, deps) {
  // ---- 0. Is the request sound? -------------------------------------------------------
  if (!body || typeof body !== "object") return fail(400, "bad_request");
  const photo = typeof body.photo === "string" ? body.photo.replace(/^data:image\/\w+;base64,/, "") : "";
  if (!photo || photo.length * 0.75 > MAX_PHOTO_BYTES || !/^[A-Za-z0-9+/=\s]+$/.test(photo.slice(0, 2000))) {
    return fail(400, "bad_request");
  }
  const profile = body.profile || {};
  const age = Number(profile.age);
  if (!Number.isFinite(age) || age < 18) return fail(403, "under_18");
  const device = body.device || {};
  if (device.faceCount === 0) return fail(422, "no_face");
  if (device.faceCount > 1) return fail(422, "several_faces");

  const wantPreview = body.preview !== false;
  const who = await sha256(`looksai:${String(body.user || "anon").slice(0, 100)}`);
  const plan = body.plan === "plus" ? "plus" : "free";

  // ---- Limits first, before any paid call ---------------------------------------------
  if (wantPreview) {
    const lim = await deps.limits.canPreview(who, plan);
    if (!lim.ok) return fail(429, lim.code, { retryAfter: lim.retryAfter, resetsAt: lim.resetsAt });
  } else {
    const lim = await deps.limits.canCheck(who);
    if (!lim.ok) return fail(429, lim.code, { retryAfter: lim.retryAfter });
  }

  // ---- 1. Photo check: the safety gate and what is visible ---------------------------
  let check;
  try {
    check = (await deps.checker.photo(photo)).out;
  } catch (e) {
    if (e instanceof RefusedError) return fail(422, "photo_check_declined");
    throw e;
  }
  const reason = gateReason(check);
  if (reason) return fail(422, reason, { detail: check.problem || undefined });

  const seen = check.observations;
  const findings = mergeFindings(device, seen);
  const tips = cleanTips(check.tips);
  const result = {
    ok: true,
    seen: { hairNow: seen.hair_now, facialHair: findings.facialHair, brows: findings.brows, skin: findings.skin, lighting: seen.lighting, angle: seen.angle },
    tips,
  };
  if (!wantPreview) return { status: 200, json: result };

  // ---- 2. Pick the changes and write the prompt ---------------------------------------
  const tipsFor = profile.tipsFor === "women" ? "women" : "men";
  const choices = body.choices || {};
  const { prompt, changes } = buildGlowUpPrompt({
    tipsFor,
    hairType: profile.hairType,
    seen: findings,
    choices: { tan: !!choices.tan, makeup: !!choices.makeup, hairColour: !!choices.hairColour, beard: choices.beard },
    body: { heightCm: profile.heightCm, weightKg: profile.weightKg },
    weeks: profile.weeks,
    browsUneven: device.browsUneven === true,
  });

  // ---- 3. Make the preview (the paid step) --------------------------------------------
  await deps.limits.countAppPreview();
  let edit;
  try {
    edit = await deps.editImage(env, { photoB64: photo, prompt, safetyId: who.slice(0, 64) });
  } catch (e) {
    if (e instanceof ImageError) return fail(502, "image_failed", { detail: e.code });
    throw e;
  }

  // ---- 4. Is it still them? -----------------------------------------------------------
  if (env.IDENTITY_CHECK !== "off") {
    const id = (await deps.checker.identity(photo, edit.b64)).out;
    const bad = identityReason(id);
    if (bad) return fail(422, bad, { detail: id.note || undefined });
  }
  await deps.limits.countMyPreview(who);

  // ---- 5. Done. Nothing is kept here. -------------------------------------------------
  result.preview = { image: edit.b64, mime: edit.mime || "image/jpeg", model: edit.model };
  result.changes = changes.filter((c) => CHANGE_LABELS[c.id]).map((c) => ({ id: c.id, label: CHANGE_LABELS[c.id] }));
  if (env.RETURN_PROMPT === "1") result.prompt = prompt;
  return { status: 200, json: result };
}
