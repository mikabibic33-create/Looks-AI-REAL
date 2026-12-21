// Try the agent on one photo from your computer.
//
//   npm run try -- me.jpg                      men's changes, age 25, wavy hair
//   npm run try -- me.jpg --women --hair curly --tan --makeup
//   npm run try -- me.jpg --url https://your-worker.workers.dev   (calls a deployed agent)
//
// Without --url it runs the agent right here with the keys in .env (or MOCK=1 for no keys).
// It writes out/result.json and out/preview.jpg. Use a head-and-shoulders photo; the app
// crops a square around the face before sending, so a square photo looks closest.
import { readFileSync, writeFileSync, mkdirSync, existsSync } from "node:fs";
import { handle } from "../src/http.js";

if (existsSync(".env")) {
  for (const line of readFileSync(".env", "utf8").split("\n")) {
    const m = line.match(/^\s*([A-Z0-9_]+)\s*=\s*(.*)\s*$/);
    if (m && process.env[m[1]] === undefined) process.env[m[1]] = m[2].replace(/^["']|["']$/g, "");
  }
}

const args = process.argv.slice(2);
const file = args.find((a) => !a.startsWith("--") && !/^https?:/.test(a) && !/^\d+$/.test(a) && !["straight", "wavy", "curly", "coily"].includes(a));
const opt = (k) => { const i = args.indexOf(`--${k}`); return i >= 0 ? args[i + 1] : undefined; };
const has = (k) => args.includes(`--${k}`);
if (!file) {
  console.log("Usage: npm run try -- photo.jpg [--women] [--hair curly] [--age 25] [--tan] [--makeup] [--clean-shave] [--check-only] [--url https://...]");
  process.exit(1);
}

const body = {
  photo: readFileSync(file).toString("base64"),
  user: `try-${Date.now()}`, // a new id each run, so the one-preview limit doesn't block testing
  preview: !has("check-only"),
  device: { faceCount: 1 },
  profile: {
    tipsFor: has("women") ? "women" : "men",
    age: Number(opt("age") || 25),
    hairType: opt("hair") || "wavy",
    heightCm: Number(opt("height") || 0) || undefined,
    weightKg: Number(opt("weight") || 0) || undefined,
    weeks: Number(opt("weeks") || 8),
  },
  choices: { tan: has("tan"), makeup: has("makeup"), hairColour: has("hair-colour"), beard: has("clean-shave") ? "clean" : "shape" },
};

const env = { ...process.env, RETURN_PROMPT: "1" };
const url = opt("url");
const started = Date.now();
let status, json;
if (url) {
  const r = await fetch(`${url.replace(/\/$/, "")}/v1/glowup`, {
    method: "POST",
    headers: { "Content-Type": "application/json", Authorization: `Bearer ${env.APP_TOKEN}` },
    body: JSON.stringify(body),
  });
  status = r.status;
  json = await r.json();
} else {
  const r = await handle(new Request("http://local/v1/glowup", {
    method: "POST",
    headers: { "Content-Type": "application/json", Authorization: `Bearer ${env.APP_TOKEN}` },
    body: JSON.stringify(body),
  }), env);
  status = r.status;
  json = await r.json();
}

mkdirSync("out", { recursive: true });
if (json.preview?.image) {
  const ext = json.preview.mime === "image/png" ? "png" : "jpg";
  writeFileSync(`out/preview.${ext}`, Buffer.from(json.preview.image, "base64"));
  json.preview.image = `(saved to out/preview.${ext})`;
}
writeFileSync("out/result.json", JSON.stringify(json, null, 2));
console.log(`HTTP ${status} in ${((Date.now() - started) / 1000).toFixed(1)} s`);
console.log(JSON.stringify(json, null, 2));
