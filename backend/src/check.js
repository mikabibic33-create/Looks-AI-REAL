// The two small Claude calls: the photo check before an edit (safety gate + what is visible),
// and the identity check after it. Both use Claude Haiku 5.5, the cheapest Claude model,
// because the user asked for the lowest running cost. Change CHECK_MODEL to use another model.
import Anthropic from "@anthropic-ai/sdk";
import { z } from "zod/v4";
import { zodOutputFormat } from "@anthropic-ai/sdk/helpers/zod";
import { PROMPTS } from "./prompts.generated.js";

const SKIN = ["redness", "shine", "blemishes", "dry_patches", "dark_under_eyes", "uneven_tone"];
const AREAS = ["skin", "under_eyes", "brows", "hair", "facial_hair", "lighting", "angle", "grooming"];

export const PhotoCheck = z.object({
  face_count: z.number().int(),
  age_band: z.enum(["clearly_adult", "unsure", "looks_under_18"]),
  real_photo: z.boolean(),
  face_clear: z.boolean(),
  problem: z.string().nullable(),
  observations: z.object({
    hair_now: z.string(),
    facial_hair: z.enum(["none", "stubble", "beard", "unclear"]),
    brows: z.enum(["full", "medium", "light_or_sparse", "unclear"]),
    skin: z.array(z.enum(SKIN)),
    lighting: z.enum(["good", "too_dark", "harsh_shadows", "side_light", "backlit", "colour_cast", "unclear"]),
    angle: z.enum(["straight", "tilted", "looking_down", "looking_up", "turned", "unclear"]),
  }),
  tips: z.array(z.object({ area: z.enum(AREAS), seen: z.string(), step: z.string() })),
});

export const IdentityCheck = z.object({
  same_person: z.boolean(),
  features_changed: z.array(z.enum(["bone_structure", "nose", "eyes", "lips", "ears", "age"])),
  skin_lightened: z.boolean(),
  extra_people: z.boolean(),
  realistic: z.boolean(),
  note: z.string().nullable(),
});

// Words the app never shows, even if a model slips. A tip containing one is dropped.
const BANNED = /\b(score|rating|rate[sd]?|\d+\s*\/\s*10|attractive|unattractive|ugly|handsome|pretty|potential|mog|psl|bone|jaw|chin|nose|cheekbone|face shape|ethnic|race|weight|fat|skinny|surgery|filler|botox|lighten|bleach|whiten)\b/i;

export function cleanTips(tips) {
  return (tips || [])
    .filter((t) => !BANNED.test(`${t.seen} ${t.step}`))
    .slice(0, 5)
    .map((t) => ({ area: t.area, seen: t.seen.slice(0, 120), step: t.step.slice(0, 160) }));
}

function image(b64, mediaType = "image/jpeg") {
  return { type: "image", source: { type: "base64", media_type: mediaType, data: b64 } };
}

export class RefusedError extends Error {}

async function ask(client, model, system, content, schema) {
  const res = await client.messages.parse({
    model,
    max_tokens: 4000,
    output_config: { effort: "low", format: zodOutputFormat(schema) },
    system,
    messages: [{ role: "user", content }],
  });
  if (res.stop_reason === "refusal") throw new RefusedError("The photo check declined this photo.");
  if (!res.parsed_output) throw new Error(`Photo check gave no answer (${res.stop_reason}).`);
  return { out: res.parsed_output, usage: res.usage };
}

export function makeChecker(env) {
  const client = new Anthropic({ apiKey: env.ANTHROPIC_API_KEY, maxRetries: 1, timeout: 45_000 });
  const model = env.CHECK_MODEL || "claude-haiku-5-5";
  return {
    model,
    photo: (b64) =>
      ask(client, model, PROMPTS["photo-check"], [image(b64), { type: "text", text: "Check this photo." }], PhotoCheck),
    identity: (beforeB64, afterB64) =>
      ask(client, model, PROMPTS["identity-check"],
        [{ type: "text", text: "Image 1:" }, image(beforeB64), { type: "text", text: "Image 2:" }, image(afterB64)],
        IdentityCheck),
  };
}

/** Why a photo check fails, as a code the app understands. Null when the photo can be edited. */
export function gateReason(c) {
  if (!c.real_photo) return "not_a_photo";
  if (c.face_count === 0) return "no_face";
  if (c.face_count > 1) return "several_faces";
  if (c.age_band !== "clearly_adult") return "not_clearly_adult";
  if (!c.face_clear) return "face_not_clear";
  return null;
}

/** Why an edit is rejected after the identity check. Null when it may be shown. */
export function identityReason(c) {
  if (!c.same_person) return "not_same_person";
  if (c.extra_people) return "extra_people";
  if (c.skin_lightened) return "skin_lightened";
  if (c.features_changed.length) return "features_changed";
  if (!c.realistic) return "not_realistic";
  return null;
}
