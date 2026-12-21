// Runs with no keys: `npm test`.
import { test } from "node:test";
import assert from "node:assert/strict";
import { runFaceAgent } from "../src/agent.js";
import { handle } from "../src/http.js";
import { mockDeps } from "../src/mock.js";
import { buildGlowUpPrompt, leanLevel } from "../src/prompt.js";
import { cleanTips } from "../src/check.js";
import { _test } from "../src/limits.js";

const PHOTO = Buffer.from("fake-jpeg-bytes-for-tests").toString("base64");
const base = (over = {}) => ({
  photo: PHOTO, user: `u${Math.random()}`, plan: "free", device: { faceCount: 1 },
  profile: { tipsFor: "men", age: 24, hairType: "curly", heightCm: 180, weightKg: 80 }, choices: {}, ...over,
});
const env = { APP_TOKEN: "t", MOCK: "1" };

test("makes a preview for one adult face", async () => {
  const r = await runFaceAgent(base(), env, mockDeps(env));
  assert.equal(r.status, 200);
  assert.equal(r.json.ok, true);
  assert.ok(r.json.preview.image);
  assert.ok(r.json.changes.some((c) => c.id === "hair"));
  assert.ok(r.json.changes.some((c) => c.id === "skin-redness"), "redness from the photo check");
});

test("refuses under 18 before any paid call", async () => {
  let called = false;
  const deps = { ...mockDeps(env), editImage: async () => { called = true; } };
  const r = await runFaceAgent(base({ profile: { tipsFor: "men", age: 16 } }), env, deps);
  assert.equal(r.status, 403);
  assert.equal(r.json.code, "under_18");
  assert.equal(called, false);
});

test("refuses several faces and faces that may be under 18", async () => {
  assert.equal((await runFaceAgent(base({ device: { faceCount: 2 } }), env, mockDeps(env))).json.code, "several_faces");
  const deps = mockDeps(env);
  const photo = deps.checker.photo;
  deps.checker.photo = async (b) => { const o = await photo(b); o.out.age_band = "unsure"; return o; };
  let edited = false;
  deps.editImage = async () => { edited = true; };
  const r = await runFaceAgent(base(), env, deps);
  assert.equal(r.json.code, "not_clearly_adult");
  assert.equal(edited, false);
});

test("one preview per person, ever, free or Plus", async () => {
  _test.memory.clear();
  const b = base({ user: "same-user" });
  assert.equal((await runFaceAgent(b, env, mockDeps(env))).status, 200);
  const second = await runFaceAgent(b, env, mockDeps(env));
  assert.equal(second.status, 429);
  assert.equal(second.json.code, "already_used");
  const plus = await runFaceAgent({ ...b, plan: "plus" }, env, mockDeps(env));
  assert.equal(plus.json.code, "already_used");
  assert.equal((await runFaceAgent(base({ user: "someone-else" }), env, mockDeps(env))).status, 200);
});

test("the app-wide daily cap stops previews before any paid call", async () => {
  _test.memory.clear();
  const capped = { ...env, MAX_PREVIEWS_PER_DAY: "1" };
  assert.equal((await runFaceAgent(base(), capped, mockDeps(capped))).status, 200);
  let edited = false;
  const deps = { ...mockDeps(capped), editImage: async () => { edited = true; } };
  const r = await runFaceAgent(base(), capped, deps);
  assert.equal(r.json.code, "app_daily_cap");
  assert.equal(edited, false);
});

test("drops a preview that changed the person, and does not use up their one preview", async () => {
  _test.memory.clear();
  const deps = mockDeps(env);
  deps.checker.identity = async () => ({ out: { same_person: true, features_changed: [], skin_lightened: true, extra_people: false, realistic: true, note: "lighter" } });
  const b = base({ user: "drift" });
  const r = await runFaceAgent(b, env, deps);
  assert.equal(r.status, 422);
  assert.equal(r.json.code, "skin_lightened");
  assert.equal(r.json.preview, undefined);
  assert.equal((await runFaceAgent(b, env, mockDeps(env))).status, 200);
});

test("the prompt keeps identity and skin colour, and follows the user's choices", () => {
  const men = buildGlowUpPrompt({ tipsFor: "men", hairType: "coily", seen: { skin: [], brows: "light_or_sparse", facialHair: "none" }, choices: {} }).prompt;
  assert.match(men, /never lighten/);
  assert.match(men, /do not straighten/);
  assert.doesNotMatch(men, /sun-kissed/);
  assert.doesNotMatch(men, /Beard/);
  assert.match(men, /thicker, stronger neck/);
  const women = buildGlowUpPrompt({ tipsFor: "women", hairType: "wavy", seen: { skin: ["shine"], brows: "full" }, choices: { tan: true } }).prompt;
  assert.match(women, /No makeup\./);
  assert.match(women, /sun-kissed tan/);
  assert.match(women, /glow/);
  assert.doesNotMatch(women, /\[/, "no unfilled slots");
});

test("never shows a leaner face to someone already lean", () => {
  assert.equal(leanLevel({ heightCm: 175, weightKg: 58 }, 8), null);
  assert.equal(leanLevel({ heightCm: 175, weightKg: 70 }, 8), "a little");
  assert.equal(leanLevel({ heightCm: 175, weightKg: 90 }, 8), "somewhat");
  const p = buildGlowUpPrompt({ tipsFor: "men", hairType: "wavy", seen: { skin: [] }, choices: {}, body: { heightCm: 175, weightKg: 58 } }).prompt;
  assert.doesNotMatch(p, /less fat/);
});

test("drops tips that score or talk about bone structure", () => {
  const out = cleanTips([
    { area: "skin", seen: "Some redness.", step: "Moisturise twice a day." },
    { area: "angle", seen: "Your jaw looks soft.", step: "Mew." },
    { area: "grooming", seen: "8/10 face.", step: "Nothing." },
  ]);
  assert.deepEqual(out.map((t) => t.area), ["skin"]);
});

test("HTTP: health, token and bad JSON", async () => {
  assert.equal((await handle(new Request("http://x/health"), env)).status, 200);
  const noToken = await handle(new Request("http://x/v1/glowup", { method: "POST", body: "{}" }), env);
  assert.equal(noToken.status, 401);
  const bad = await handle(new Request("http://x/v1/glowup", { method: "POST", headers: { Authorization: "Bearer t" }, body: "nope" }), env);
  assert.equal(bad.status, 400);
  const ok = await handle(new Request("http://x/v1/glowup", { method: "POST", headers: { Authorization: "Bearer t" }, body: JSON.stringify(base()) }), env);
  assert.equal(ok.status, 200);
});
