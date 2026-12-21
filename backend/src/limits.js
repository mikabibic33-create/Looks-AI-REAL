// Each person gets one glow-up preview, ever (free and Plus alike), plus a hard daily cap for
// the whole app so the bill can never run away. Counts live in Cloudflare KV when the LIMITS
// binding exists, otherwise in memory (fine for one Node server; counts reset when it restarts).
//
// PREVIEWS_PER_PERSON   default 1 (for life)
// CHECKS_PER_DAY        default 10 (photo checks without a preview, per person)
// MAX_PREVIEWS_PER_DAY  default 200 (whole app; at about $0.03 each that is at most about $6 a day)

const memory = new Map();

function store(env) {
  if (env.LIMITS && typeof env.LIMITS.get === "function") {
    return {
      get: async (k) => Number((await env.LIMITS.get(k)) || 0),
      put: (k, v, ttl) => env.LIMITS.put(k, String(v), ttl ? { expirationTtl: ttl } : undefined),
    };
  }
  return {
    get: async (k) => {
      const e = memory.get(k);
      if (!e || e.until < Date.now()) return 0;
      return e.v;
    },
    put: async (k, v, ttl) => { memory.set(k, { v, until: ttl ? Date.now() + ttl * 1000 : Infinity }); },
  };
}

const day = () => new Date().toISOString().slice(0, 10);
const num = (v, d) => (v === undefined || v === "" || isNaN(Number(v)) ? d : Number(v));

export function makeLimits(env) {
  const s = store(env);
  const keys = (who) => ({
    mine: `p:${who}`,
    all: `all:${day()}`,
    checks: `c:${who}:${day()}`,
  });
  return {
    /** Whether this person may still have their one preview, and the app is under its daily cap. */
    async canPreview(who) {
      const k = keys(who);
      const [mine, all] = await Promise.all([s.get(k.mine), s.get(k.all)]);
      if (mine >= num(env.PREVIEWS_PER_PERSON, 1)) return { ok: false, code: "already_used" };
      if (all >= num(env.MAX_PREVIEWS_PER_DAY, 200)) return { ok: false, code: "app_daily_cap", retryAfter: 3600 };
      return { ok: true };
    },
    async countAppPreview() {
      const k = keys("-");
      await s.put(k.all, (await s.get(k.all)) + 1, 2 * 86400);
    },
    /** Counted only once a preview passes the identity check and is sent back. Kept for good. */
    async countMyPreview(who) {
      const k = keys(who);
      await s.put(k.mine, (await s.get(k.mine)) + 1);
    },
    async canCheck(who) {
      const k = keys(who);
      const n = await s.get(k.checks);
      if (n >= num(env.CHECKS_PER_DAY, 10)) return { ok: false, code: "daily_check_limit", retryAfter: 3600 };
      await s.put(k.checks, n + 1, 2 * 86400);
      return { ok: true };
    },
  };
}

export const _test = { memory };
