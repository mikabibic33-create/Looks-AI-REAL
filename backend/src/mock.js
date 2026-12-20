// MOCK=1 runs the whole agent with no keys and no cost: the photo check says "one adult,
// a little redness", and the "preview" is the same photo sent back. For trying the app and tests.
import { makeLimits } from "./limits.js";

export function mockDeps(env) {
  return {
    checker: {
      model: "mock",
      photo: async () => ({
        out: {
          face_count: 1, age_band: "clearly_adult", real_photo: true, face_clear: true, problem: null,
          observations: { hair_now: "short, grown out, no clear shape", facial_hair: "stubble", brows: "medium", skin: ["redness"], lighting: "side_light", angle: "straight" },
          tips: [
            { area: "skin", seen: "Some redness on the cheeks.", step: "Use a gentle cleanser and moisturiser morning and night; skip hot water on your face." },
            { area: "lighting", seen: "The light comes from one side.", step: "Face a window for your Sunday photo so both sides are lit evenly." },
          ],
        },
      }),
      identity: async () => ({ out: { same_person: true, features_changed: [], skin_lightened: false, extra_people: false, realistic: true, note: null } }),
    },
    editImage: async (_env, { photoB64 }) => ({ b64: photoB64, mime: "image/jpeg", model: "mock" }),
    limits: makeLimits(env),
  };
}
