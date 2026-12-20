// One HTTP handler, written with web-standard Request and Response so it runs the same on
// Cloudflare Workers, in Node (src/node-server.js) and in tests.
import { runFaceAgent, MESSAGES } from "./agent.js";
import { makeChecker } from "./check.js";
import { editImage } from "./image.js";
import { makeLimits } from "./limits.js";
import { mockDeps } from "./mock.js";

const JSON_HEADERS = { "Content-Type": "application/json", "Cache-Control": "no-store" };
const reply = (status, json, extra = {}) => new Response(JSON.stringify(json), { status, headers: { ...JSON_HEADERS, ...extra } });

function same(a, b) {
  if (typeof a !== "string" || typeof b !== "string" || a.length !== b.length) return false;
  let d = 0;
  for (let i = 0; i < a.length; i++) d |= a.charCodeAt(i) ^ b.charCodeAt(i);
  return d === 0;
}

export function depsFor(env) {
  if (env.MOCK === "1") return mockDeps(env);
  return { checker: makeChecker(env), editImage, limits: makeLimits(env) };
}

export async function handle(request, env, deps = depsFor(env)) {
  const url = new URL(request.url);
  if (request.method === "GET" && url.pathname === "/health") {
    return reply(200, { ok: true, mock: env.MOCK === "1" });
  }
  if (url.pathname !== "/v1/glowup") return reply(404, { ok: false, code: "not_found" });
  if (request.method !== "POST") return reply(405, { ok: false, code: "method_not_allowed" });

  if (!env.APP_TOKEN) return reply(503, { ok: false, code: "not_set_up", message: MESSAGES.not_set_up });
  const auth = request.headers.get("authorization") || "";
  if (!same(auth, `Bearer ${env.APP_TOKEN}`)) return reply(401, { ok: false, code: "unauthorised" });
  if (env.MOCK !== "1" && (!env.ANTHROPIC_API_KEY || !(env.OPENAI_API_KEY || env.GEMINI_API_KEY))) {
    return reply(503, { ok: false, code: "not_set_up", message: MESSAGES.not_set_up });
  }

  const len = Number(request.headers.get("content-length") || 0);
  if (len > 4_500_000) return reply(413, { ok: false, code: "bad_request", message: MESSAGES.bad_request });
  let body;
  try {
    body = await request.json();
  } catch {
    return reply(400, { ok: false, code: "bad_request", message: MESSAGES.bad_request });
  }

  try {
    const out = await runFaceAgent(body, env, deps);
    const extra = out.json.retryAfter ? { "Retry-After": String(out.json.retryAfter) } : {};
    return reply(out.status, out.json, extra);
  } catch (e) {
    // Never log the photo or the request body. The error message only.
    console.error("face agent error:", e?.name, e?.status || "", String(e?.message || e).slice(0, 300));
    return reply(502, { ok: false, code: "image_failed", message: MESSAGES.image_failed });
  }
}
