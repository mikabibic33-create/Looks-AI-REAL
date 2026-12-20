// Turns the analysis and the user's choices into the one image-edit prompt.
// The wording lives in prompts/glowup-*.md so it can be changed without touching code.
import { PROMPTS } from "./prompts.generated.js";

/** Reads "id (when): text" lines from a changes file. */
export function parseChanges(md) {
  const lines = {};
  for (const raw of md.split("\n")) {
    const m = raw.match(/^([a-z][a-z-]*)(?: \(([^)]*)\))?: (.+)$/);
    if (m) lines[m[1]] = m[3].trim();
  }
  return lines;
}

const HAIR_TYPES = ["straight", "wavy", "curly", "coily"];

/**
 * Picks the change lines the analysis supports.
 * @param {object} a
 * @param {"men"|"women"} a.tipsFor   from the user's own answer, never guessed from the photo
 * @param {string} a.hairType          straight | wavy | curly | coily (from onboarding)
 * @param {object} a.seen              merged findings from the phone and the photo check
 * @param {object} a.choices           { tan, makeup, hairColour, beard: "shape"|"clean"|"keep" }
 * @returns {{ id: string, text: string }[]}
 */
export function pickChanges({ tipsFor, hairType, seen, choices, body = {}, weeks = 8, browsUneven = false }) {
  const lines = parseChanges(tipsFor === "women" ? PROMPTS["glowup-women"] : PROMPTS["glowup-men"]);
  const type = HAIR_TYPES.includes(hairType) ? hairType : "wavy";
  const out = [];
  const add = (id, text = lines[id]) => { if (text) out.push({ id, text: text.replaceAll("[WEEKS]", String(weeks)) }); };
  const skin = new Set(seen.skin || []);

  add("hair", lines.hair.replace("[hair type]", type).replace("[hair style]", lines[`hair-${type}`] || ""));
  if (tipsFor === "women") add(choices.hairColour ? "hair-colour" : "hair-same-colour");

  if (tipsFor !== "women") {
    if (choices.beard === "clean") add("beard-clean");
    else if (["stubble", "beard"].includes(seen.facialHair) && choices.beard !== "keep") add("beard-shape");
  }

  const browId = seen.brows === "full" ? "brows-tidy" : "brows-fuller";
  add(browId, browsUneven ? `${lines[browId]} Even out the two brows so they match.` : lines[browId]);

  add("skin");
  if (skin.has("redness")) add("skin-redness");
  if (skin.has("shine")) add("skin-shine");
  if (skin.has("blemishes")) add("skin-blemishes");
  if (skin.has("dry_patches")) add("skin-dry");
  if (skin.has("dark_under_eyes")) add("under-eyes");

  const lean = leanLevel(body, weeks);
  if (lean) add("fitter-lean", lines["fitter-lean"].replace("[LEAN]", lean));
  add("fitter-neck");
  add("posture");

  add("colour");
  if (choices.tan) add("tan");
  if (tipsFor === "women") add(choices.makeup ? "makeup" : "no-makeup");
  return out;
}

/**
 * How much leaner the preview face may look. Null leaves the leaner face out:
 * someone already lean (BMI under 20) should never be shown losing more.
 */
export function leanLevel(body, weeks) {
  const h = Number(body.heightCm), w = Number(body.weightKg);
  if (!(h > 100 && h < 250 && w > 30 && w < 300)) return "a little";
  const bmi = w / (h / 100) ** 2;
  if (bmi < 20) return null;
  if (bmi >= 25 && weeks >= 8) return "somewhat";
  return "a little";
}

export function planWeeks(v) {
  const n = Math.round(Number(v));
  return Number.isFinite(n) && n > 0 ? Math.min(12, Math.max(4, n)) : 8;
}

/** The full prompt sent to the image model. */
export function buildGlowUpPrompt(input) {
  const weeks = planWeeks(input.weeks);
  const changes = pickChanges({ ...input, weeks });
  const list = changes.map((c) => `- ${c.text}`).join("\n");
  return { prompt: PROMPTS["glowup-base"].replace("[CHANGES]", list).replaceAll("[WEEKS]", String(weeks)), changes };
}

/** Short labels for the app's chips and "What gets you there" list. */
export const CHANGE_LABELS = {
  hair: "New cut for your hair type",
  "hair-colour": "Colour refresh",
  "beard-shape": "Shaped beard lines",
  "beard-clean": "Clean shave",
  "brows-fuller": "Fuller, darker brows",
  "brows-tidy": "Tidy brows",
  skin: "Even, clearer skin",
  "skin-redness": "Less redness",
  "skin-shine": "Less shine",
  "skin-blemishes": "Clear spots",
  "skin-dry": "No dry patches",
  "under-eyes": "Rested eyes",
  "fitter-lean": "Leaner face from training",
  "fitter-neck": "Stronger neck",
  posture: "Better posture",
  colour: "Healthy colour",
  tan: "Light tan",
  makeup: "Natural makeup",
};
