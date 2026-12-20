// How many previews each person can make, and a hard daily cap for the whole app, so the
// bill can never run away. Counts live in Cloudflare KV when the LIMITS binding exists,
// otherwise in memory (fine for one Node server; counts reset when it restarts).
//
// FREE_PREVIEWS_PER_WEEK  default 1
// PLUS_PREVIEWS_PER_WEEK  default 5
// CHECKS_PER_DAY          default 10 (photo checks without a preview, per person)
// MAX_PREVIEWS_PER_DAY    default 200 (whole app; at about $0.03 each that is at most about $6 a day)

const memory = new Map();

function store(env) {
  if (env.LIMITS && typeof env.LIMITS.get === "function") {
    return {
      get: async (k) => Number((await env.LIMITS.get(k)) || 0),
      put: (k, v, ttl) => env.LIMITS.put(k, String(v), { expirationTtl: ttl }),
    };
  }
  return {
    get: async (k) => {
      const e = memory.get(k);
      if (!e || e.until < Date.now()) return 0;
      return e.v;
    },
    put: async (k, v, ttl) => { memory.set(k, { v, until: Date.now() + ttl * 1000 }); },
  };
}

function isoWeek(d = new Date()) {
  const t = new Date(Date.UTC(d.getUTCFullYear(), d.getUTCMonth(), d.getUTCDate()));
  const day = t.getUTCDay() || 7;
  t.setUTCDate(t.getUTCDate() + 4 - day);
  const y = t.getUTCFullYear();
  const w = Math.ceil(((t - Date.UTC(y, 0, 1)) / 86400000 + 1) / 7);
  return `${y}w${w}`;
}

function nextMondayUtc(d = new Date()) {
  const t = new Date(Date.UTC(d.getUTCFullYear(), d.getUTCMonth(), d.getUTCDate()));
  const add = ((8 - (t.getUTCDay() || 7)) % 7) || 7;
  t.setUTCDate(t.getUTCDate() + add);
  return t;
}

const day = () => new Date().toISOString().slice(0, 10);
const num = (v, d) => (v === undefined || v === "" || isNaN(Number(v)) ? d : Number(v));

export function makeLimits(env) {
  const s = store(env);
  const weekly = (plan) => (plan === "plus" ? num(env.PLUS_PREVIEWS_PER_WEEK, 5) : num(env.FREE_PREVIEWS_PER_WEEK, 1));
  const keys = (who) => ({
    mine: `p:${who}:${isoWeek()}`,
    all: `all:${day()}`,
    checks: `c:${who}:${day()}`,
  });
  return {
    /** Throws a limit error object when the person or the app is out of previews this week. */
    async canPreview(who, plan) {
      const k = keys(who);
      const [mine, all] = await Promise.all([s.get(k.mine), s.get(k.all)]);
      if (all >= num(env.MAX_PREVIEWS_PER_DAY, 200)) {
        return { ok: false, code: "app_daily_cap", retryAfter: 3600 };
      }
      const max = weekly(plan);
      if (mine >= max) {
        const until = nextMondayUtc();
        return { ok: false, code: "weekly_limit", retryAfter: Math.ceil((until - Date.now()) / 1000), resetsAt: until.toISOString(), max };
      }
      return { ok: true, remaining: max - mine };
    },
    async countAppPreview() {
      const k = keys("-");
      await s.put(k.all, (await s.get(k.all)) + 1, 2 * 86400);
    },
    async countMyPreview(who) {
      const k = keys(who);
      await s.put(k.mine, (await s.get(k.mine)) + 1, 8 * 86400);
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

export const _test = { isoWeek, nextMondayUtc, memory };
