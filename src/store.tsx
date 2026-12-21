import React, { createContext, useCallback, useContext, useEffect, useMemo, useRef, useState } from 'react';
import AsyncStorage from '@react-native-async-storage/async-storage';
import { DEFAULT_WEEK, QUESTS } from './data';
import { askNotifications, syncReminders } from './device';

export type Meal = { id: string; date: string; time: string; label: string; name: string; items: { n: string; p: number; c: number }[]; veg: number; photo?: string };
export type Photo = { uri: string; date: string; demo?: boolean };

export type State = {
  onboarded: boolean;
  name: string; birthYear: number; tips: 'men' | 'women';
  heightCm: number; weightKg: number; units: 'metric' | 'imperial'; activity: number; bodySkipped: boolean;
  goals: string[]; areas: string[]; skin: string; hair: string; face: string;
  muscles: string[]; trainAt: 'home' | 'gym'; week: number[]; weekChanges: boolean; dailyMin: number;
  photos: Photo[]; photoReminder: boolean; ghost: boolean;
  tip: { on: boolean; h: number; m: number };
  alarm: { on: boolean; h: number; m: number; days: boolean[]; quote: boolean; sunrise: boolean; plan: boolean; lightsOut: boolean };
  notif: Record<string, boolean>; quiet: { on: boolean; from: number; to: number };
  plan: 'free' | 'trial' | 'yearly' | 'monthly'; planPick: 'yearly' | 'monthly'; trialStart?: string; remindBeforePay: boolean;
  xp: number; streak: number; lastActive?: string; freezes: number; freezeWeek?: string; freezeUsedOn?: string;
  days: Record<string, { done: string[]; water: number }>;
  meals: Meal[]; lessonsDone: string[];
  reduceMotion: boolean;
};

export const initial: State = {
  onboarded: false,
  name: '', birthYear: 2001, tips: 'men',
  heightCm: 180, weightKg: 75, units: 'metric', activity: 2, bodySkipped: false,
  goals: [], areas: [], skin: '', hair: '', face: '',
  muscles: [], trainAt: 'gym', week: DEFAULT_WEEK, weekChanges: false, dailyMin: 10,
  photos: [], photoReminder: true, ghost: true,
  tip: { on: false, h: 8, m: 0 },
  alarm: { on: false, h: 6, m: 45, days: [true, true, true, true, true, false, false], quote: true, sunrise: true, plan: true, lightsOut: false },
  notif: { meals: true, lesson: true, streak: true, checkin: true, report: true, glo: false },
  quiet: { on: true, from: 22, to: 7 },
  plan: 'free', planPick: 'yearly', remindBeforePay: true,
  xp: 0, streak: 0, freezes: 1,
  days: {}, meals: [], lessonsDone: [],
  reduceMotion: false,
};

/* ---------- dates ---------- */
export const dayKey = (d = new Date()) => `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
export const parseKey = (k: string) => { const [y, m, d] = k.split('-').map(Number); return new Date(y, m - 1, d); };
export const addDays = (d: Date, n: number) => { const x = new Date(d); x.setDate(x.getDate() + n); return x; };
const diffDays = (a: string, b: string) => Math.round((parseKey(b).getTime() - parseKey(a).getTime()) / 86400000);
export const weekStart = (d = new Date()) => addDays(d, -d.getDay()); // Sunday
export const MONTHS = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
export const WD = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
export const fmtShort = (d: Date) => `${MONTHS[d.getMonth()]} ${d.getDate()}`;
export const fmtTime = (h: number, m: number) => `${((h + 11) % 12) + 1}:${String(m).padStart(2, '0')} ${h < 12 ? 'AM' : 'PM'}`;
export const nowTime = () => { const d = new Date(); return fmtTime(d.getHours(), d.getMinutes()); };

/** Streak as it stands today (0 if a day was missed and no freeze covers it). */
export function liveStreak(st: State) {
  if (!st.lastActive) return 0;
  const gap = diffDays(st.lastActive, dayKey());
  if (gap <= 1) return st.streak;
  if (gap === 2 && st.freezes > 0) return st.streak;
  return 0;
}

export function levelFor(xp: number) {
  // 50 XP per level, level 1 at 0.
  const level = Math.floor(xp / 50) + 1;
  return { level, into: xp % 50, need: 50, title: ['Glow Starter', 'Glow Starter', 'Habit Builder', 'Steady', 'Locked In', 'Glow Pro'][Math.min(level, 5)] };
}

type Ctx = {
  st: State; ready: boolean;
  set: (p: Partial<State> | ((s: State) => Partial<State>)) => void;
  today: { done: string[]; water: number };
  completeQuest: (id: string) => { first: boolean; all: boolean };
  uncompleteQuest: (id: string) => void;
  addWater: (ml?: number) => void;
  addXP: (n: number) => void;
  logMeal: (m: Omit<Meal, 'id' | 'date' | 'time'>) => void;
  addPhoto: (uri: string, demo?: boolean) => void;
  /** Asks for notification permission (from a tap), then schedules every reminder that is switched on. */
  enableReminders: () => Promise<boolean>;
  reset: () => void;
};

const Store = createContext<Ctx>(null as any);
const KEY = 'looksai.state.v1';

export function StoreProvider({ children }: { children: React.ReactNode }) {
  const [st, setSt] = useState<State>(initial);
  const [ready, setReady] = useState(false);
  const saveT = useRef<any>(null);
  const stRef = useRef(st); stRef.current = st;

  useEffect(() => {
    AsyncStorage.getItem(KEY).then(raw => {
      if (raw) {
        try {
          const saved = JSON.parse(raw);
          let next: State = { ...initial, ...saved };
          // New week: one streak freeze back.
          const wk = dayKey(weekStart());
          if (next.freezeWeek !== wk) next = { ...next, freezes: 1, freezeWeek: wk };
          // A single missed day gets covered by the freeze.
          if (next.lastActive && diffDays(next.lastActive, dayKey()) === 2 && next.freezes > 0) {
            next = { ...next, freezes: next.freezes - 1, freezeUsedOn: dayKey(addDays(new Date(), -1)), lastActive: dayKey(addDays(new Date(), -1)) };
          }
          setSt(next);
        } catch {}
      }
      setReady(true);
    }).catch(() => setReady(true));
  }, []);

  useEffect(() => {
    if (!ready) return;
    clearTimeout(saveT.current);
    saveT.current = setTimeout(() => { AsyncStorage.setItem(KEY, JSON.stringify(st)).catch(() => {}); }, 250);
  }, [st, ready]);

  // Keep scheduled reminders in step with the settings that drive them.
  const remKey = JSON.stringify([st.onboarded, st.tip, st.alarm, st.notif, st.quiet]);
  useEffect(() => {
    if (!ready) return;
    const t = setTimeout(() => { syncReminders(stRef.current); }, 600);
    return () => clearTimeout(t);
  }, [remKey, ready]);
  const enableReminders = useCallback(async () => {
    const ok = await askNotifications();
    if (ok) await syncReminders(stRef.current);
    return ok;
  }, []);

  const set = useCallback((p: Partial<State> | ((s: State) => Partial<State>)) => {
    setSt(s => ({ ...s, ...(typeof p === 'function' ? p(s) : p) }));
  }, []);

  const k = dayKey();
  const today = st.days[k] ?? { done: [], water: 0 };

  const markActive = (s: State): Partial<State> => {
    const t = dayKey();
    if (s.lastActive === t) return {};
    let streak = 1;
    if (s.lastActive) {
      const gap = diffDays(s.lastActive, t);
      if (gap === 1) streak = s.streak + 1;
      else if (gap === 2 && s.freezes > 0) return { streak: s.streak + 1, lastActive: t, freezes: s.freezes - 1, freezeUsedOn: dayKey(addDays(new Date(), -1)) };
    }
    return { streak, lastActive: t };
  };

  const completeQuest = useCallback((id: string) => {
    const cur = stRef.current; const ct = dayKey(); const cd = cur.days[ct] ?? { done: [], water: 0 };
    const res = { first: cur.lastActive !== ct, all: !cd.done.includes(id) && cd.done.length + 1 >= QUESTS.length };
    setSt(s => {
      const t = dayKey(); const d = s.days[t] ?? { done: [], water: 0 };
      if (d.done.includes(id)) return s;
      const done = [...d.done, id];
      return { ...s, ...markActive(s), xp: s.xp + 10, days: { ...s.days, [t]: { ...d, done } } };
    });
    return res;
  }, []);

  const uncompleteQuest = useCallback((id: string) => {
    setSt(s => {
      const t = dayKey(); const d = s.days[t]; if (!d || !d.done.includes(id)) return s;
      return { ...s, xp: Math.max(0, s.xp - 10), days: { ...s.days, [t]: { ...d, done: d.done.filter(x => x !== id) } } };
    });
  }, []);

  const addWater = useCallback((ml = 250) => {
    setSt(s => {
      const t = dayKey(); const d = s.days[t] ?? { done: [], water: 0 };
      const water = Math.min(4000, d.water + ml);
      let done = d.done; let xp = s.xp; let extra: Partial<State> = {};
      if (water >= 2000 && !done.includes('water')) { done = [...done, 'water']; xp += 10; extra = markActive(s); }
      return { ...s, ...extra, xp, days: { ...s.days, [t]: { ...d, water, done } } };
    });
  }, []);

  const addXP = useCallback((n: number) => setSt(s => ({ ...s, xp: s.xp + n })), []);

  const logMeal = useCallback((m: Omit<Meal, 'id' | 'date' | 'time'>) => {
    setSt(s => ({ ...s, xp: s.xp + 5, meals: [{ ...m, id: String(Date.now()), date: dayKey(), time: nowTime() }, ...s.meals] }));
  }, []);

  const addPhoto = useCallback((uri: string, demo?: boolean) => {
    setSt(s => ({ ...s, photos: [...s.photos, { uri, date: dayKey(), demo }] }));
  }, []);

  const reset = useCallback(() => { setSt(initial); AsyncStorage.removeItem(KEY).catch(() => {}); syncReminders(initial); }, []);

  const value = useMemo(() => ({ st, ready, set, today, completeQuest, uncompleteQuest, addWater, addXP, logMeal, addPhoto, enableReminders, reset }), [st, ready]);
  return <Store.Provider value={value}>{children}</Store.Provider>;
}

export const useStore = () => useContext(Store);
