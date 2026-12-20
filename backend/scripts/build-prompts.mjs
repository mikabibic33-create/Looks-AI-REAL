// Copies the prompt files in ../prompts into src/prompts.generated.js, so the same
// text works on Cloudflare Workers (no file system) and in Node.
// Runs by itself before start, test, try and deploy. Edit the .md files, not the generated file.
import { readFileSync, writeFileSync, readdirSync } from "node:fs";
import { fileURLToPath } from "node:url";
import path from "node:path";

const here = path.dirname(fileURLToPath(import.meta.url));
const dir = path.join(here, "..", "prompts");
const out = {};
for (const f of readdirSync(dir).filter((f) => f.endsWith(".md")).sort()) {
  out[f.replace(/\.md$/, "")] = readFileSync(path.join(dir, f), "utf8").trim();
}
const js =
  "// Made by scripts/build-prompts.mjs from the files in prompts/. Do not edit by hand.\n" +
  `export const PROMPTS = ${JSON.stringify(out, null, 2)};\n`;
writeFileSync(path.join(here, "..", "src", "prompts.generated.js"), js);
console.log(`prompts: ${Object.keys(out).join(", ")}`);
