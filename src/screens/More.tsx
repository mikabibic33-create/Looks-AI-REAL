import React, { useEffect, useMemo, useRef, useState } from 'react';
import { Animated, Easing, Image, ScrollView, StyleSheet, Text, TextInput, View, useWindowDimensions } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import Svg, { Circle, Line } from 'react-native-svg';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { C, R, font, native } from '../theme';
import { useNav } from '../nav';
import { WD, MONTHS, addDays, dayKey, fmtShort, fmtTime, levelFor, liveStreak, nowTime, parseKey, useStore, weekStart } from '../store';
import { DISHES, FIRST_WINS, FOODS, IMG, PLAN_WEEKS, QUESTS, QUOTES, ROUTINES, WORK_ON, photoSrc } from '../data';
import { cancelReminder, scheduleDaily } from '../device';
import {
  Bar, Btn, Card, CheckDot, Confetti, FadeUp, Glow, Icon, IconName, IconTile, ListRow, NavBar, Pill, Press, Ring, Row, RoundBtn,
  Screen, Segmented, Spinner, Stepper, T, Toggle, XPFloat, haptic, isReduced, setReduceMotion, useTween,
} from '../ui';
import { FaceSlider, Orbit, TimePill } from './Onboarding2';
import { Avatar, weekStats } from './Main';

/* ---------- Sunday check-in ---------- */
export function CheckIn() {
  const nav = useNav(); const { height } = useWindowDimensions(); const ins = useSafeAreaInsets();
  const next = addDays(new Date(), (7 - new Date().getDay()) % 7);
  const rows: [IconName, string, string][] = [['sun', 'Face a window for soft, even light', C.amber], ['cam', 'Same spot, same time of day', C.teal], ['lock', 'Your photos stay on your phone', C.text2], ['heart', 'Looks AI never scores or rates faces', C.coral]];
  return (
    <View style={{ flex: 1, backgroundColor: C.bg }}>
      <Image source={IMG.checkin} style={{ width: '100%', height: height * 0.42 }} resizeMode="cover" />
      <View style={{ position: 'absolute', top: ins.top + 8, left: 18 }}><RoundBtn icon="close" onPress={nav.pop} label="Close" bg="rgba(0,0,0,0.35)" /></View>
      <View style={{ flex: 1, marginTop: -30, backgroundColor: C.bg, borderTopLeftRadius: 28, borderTopRightRadius: 28, paddingHorizontal: 22, paddingTop: 24, paddingBottom: Math.max(ins.bottom, 14) + 8 }}>
        <T v="label">EVERY SUNDAY · NEXT {fmtShort(next).toUpperCase()}</T>
        <T v="h1" style={{ marginTop: 6 }}>Sunday check-in</T>
        <T v="body" style={{ marginTop: 8 }}>Once a week, take one photo by the same window at the same angle. Over six weeks you'll see how rest, food and routine show up.</T>
        <Card style={{ marginTop: 16, paddingVertical: 4 }}>
          {rows.map(([ic, t, col], i) => <Row key={t} style={{ paddingVertical: 11, borderBottomWidth: i < 3 ? StyleSheet.hairlineWidth : 0, borderBottomColor: C.border }} gap={12}><IconTile name={ic} color={col} size={34} /><Text style={{ color: '#fff', fontSize: 15, flex: 1 }}>{t}</Text></Row>)}
        </Card>
        <View style={{ flex: 1 }} />
        <Btn title={new Date().getDay() === 0 ? 'Take this week’s photo' : 'Got it'} onPress={() => { if (new Date().getDay() === 0) nav.replace('Camera', { purpose: 'sunday' }, 'modal'); else nav.pop(); }} />
      </View>
    </View>
  );
}

export function PhotoSaved() {
  const nav = useNav(); const { st } = useStore();
  const last = st.photos[st.photos.length - 1];
  return (
    <Screen footer={<><Btn title="Compare with week 0" onPress={() => nav.replace('Compare', {}, 'push')} disabled={st.photos.length < 2} /><Btn title="Done" kind="ghost" onPress={nav.pop} style={{ marginTop: 4 }} /></>}>
      <View style={{ flex: 1, alignItems: 'center', justifyContent: 'center' }}>
        <Confetti />
        {last ? <Image source={photoSrc(last.uri)} style={{ width: 200, height: 260, borderRadius: 24 }} /> : null}
        <T v="h1" center style={{ marginTop: 20 }}>Photo saved</T>
        <T v="body" center style={{ marginTop: 6 }}>Week {st.photos.length - 1} is in. Only you can see it.</T>
      </View>
    </Screen>
  );
}

/* ---------- Quick log sheet ---------- */
export function QuickLog() {
  const nav = useNav(); const ins = useSafeAreaInsets();
  const { st, addWater, logMeal } = useStore();
  const [done, setDone] = useState<string | null>(null);
  const flash = (t: string) => { setDone(t); haptic('success'); setTimeout(() => setDone(null), 1400); };
  const recent = st.meals.slice(0, 3);
  const tiles: { icon: IconName; col: string; t: string; s: string; on: () => void }[] = [
    { icon: 'drop', col: C.sky, t: 'Water', s: '+250 ml', on: () => { addWater(250); flash('Water +250 ml'); } },
    { icon: 'leaf', col: C.amber, t: 'Snack', s: 'Pick or type', on: () => nav.replace('MealType', { label: 'Snack' }, 'push') },
    { icon: 'fork', col: C.lime, t: 'Off-plan meal', s: 'Ate out?', on: () => nav.replace('MealType', { label: 'Meal out' }, 'push') },
    { icon: 'spark', col: C.violet, t: 'Supplement', s: 'Creatine, D3', on: () => { logMeal({ label: 'Supplement', name: 'Creatine and vitamin D3', items: [{ n: 'Creatine', p: 0, c: 0 }], veg: 0 }); flash('Supplement logged'); } },
  ];
  return (
    <View style={{ flex: 1, backgroundColor: 'rgba(0,0,0,0.5)', justifyContent: 'flex-end' }}>
      <Press onPress={nav.pop} style={{ flex: 1 }} hapticKind={null} scale={1} accessibilityLabel="Close"><View style={{ flex: 1 }} /></Press>
      <View style={{ backgroundColor: '#121918', borderTopLeftRadius: 28, borderTopRightRadius: 28, borderWidth: 1, borderColor: C.border, paddingHorizontal: 20, paddingTop: 10, paddingBottom: Math.max(ins.bottom, 14) + 10 }}>
        <View style={{ alignSelf: 'center', width: 44, height: 5, borderRadius: 3, backgroundColor: C.borderHi, marginBottom: 12 }} />
        <Row style={{ justifyContent: 'space-between', marginBottom: 14 }}><T v="h2">Quick log</T><RoundBtn icon="close" onPress={nav.pop} label="Close" size={38} /></Row>
        <View style={{ gap: 12 }}>
          {[0, 2].map(r => (
            <Row key={r} gap={12}>
              {tiles.slice(r, r + 2).map(t => (
                <Press key={t.t} onPress={t.on} style={{ flex: 1 }} accessibilityLabel={t.t}>
                  <Card style={{ height: 130 }}><IconTile name={t.icon} color={t.col} /><Text style={{ color: '#fff', fontSize: 17, fontWeight: '700', marginTop: 14 }}>{t.t}</Text><T v="small">{t.s}</T></Card>
                </Press>
              ))}
            </Row>
          ))}
        </View>
        {recent.length ? <>
          <T v="over" style={{ marginTop: 18, marginBottom: 8 }}>RECENT</T>
          <Card style={{ paddingVertical: 4 }}>
            {recent.map((m, i) => <Row key={m.id} style={{ justifyContent: 'space-between', paddingVertical: 11, borderBottomWidth: i < recent.length - 1 ? StyleSheet.hairlineWidth : 0, borderBottomColor: C.border }}><Text style={{ color: '#fff', fontSize: 15, flex: 1 }} numberOfLines={1}>{m.name}</Text><T v="small">{m.time}</T></Row>)}
          </Card>
        </> : null}
        {done ? <View style={{ position: 'absolute', top: -50, alignSelf: 'center' }}><FadeUp dy={8}><Pill text={done} icon="check" color={C.limeText} bg={C.lime} border={C.lime} /></FadeUp></View> : null}
      </View>
    </View>
  );
}

/* ---------- Type what you ate ---------- */
export function parseFood(text: string) {
  const parts = text.toLowerCase().split(/,|\band\b|\+|\n/).map(s => s.trim()).filter(Boolean);
  const words: Record<string, number> = { a: 1, an: 1, one: 1, two: 2, three: 3, four: 4, half: 0.5 };
  return parts.map(p => {
    const m = p.match(/^(\d+(?:\.\d+)?|a|an|one|two|three|four|half)\s+(.*)$/);
    let qty = 1; let rest = p;
    if (m) { qty = words[m[1]] ?? parseFloat(m[1]); rest = m[2]; }
    const f = FOODS.find(f => f.key.some(k => rest.includes(k)));
    if (!f) return { n: p, p: 0, c: 0, veg: 0, known: false, qty };
    return { n: `${qty !== 1 ? qty + ' ' : ''}${rest}`, p: f.protein * qty, c: f.cal * qty, veg: (f.veg ?? 0) * qty, known: true, qty };
  });
}
export function MealType({ params }: { params: { label?: string; text?: string } }) {
  const nav = useNav(); const { st, logMeal } = useStore();
  const h = new Date().getHours();
  const label = params?.label ?? (h < 11 ? 'Breakfast' : h < 16 ? 'Lunch' : 'Dinner');
  const [text, setText] = useState(params?.text ?? '');
  const items = useMemo(() => parseFood(text), [text]);
  const P = Math.round(items.reduce((a, b) => a + b.p, 0)); const Cal = Math.round(items.reduce((a, b) => a + b.c, 0));
  const recentNames = Array.from(new Set(st.meals.map(m => m.name))).slice(0, 3);
  return (
    <Screen scroll footer={<Btn title={`Log ${label.toLowerCase()}`} disabled={!items.length} onPress={() => { logMeal({ label, name: text.trim().replace(/^\w/, c => c.toUpperCase()), items: items.map(i => ({ n: i.n, p: i.p, c: i.c })), veg: items.reduce((a, b) => a + b.veg, 0) }); haptic('success'); nav.pop(); }} />}>
      <NavBar title={`Log ${label.toLowerCase()}`} onBack={nav.pop} />
      <Segmented style={{ marginBottom: 14 }} options={[{ v: 'snap', label: 'Snap' }, { v: 'type', label: 'Type' }]} value="type" onChange={v => { if (v === 'snap') nav.replace('Camera', { purpose: 'meal' }, 'modal'); }} />
      <View style={{ backgroundColor: 'rgba(255,255,255,0.06)', borderRadius: R.lg, borderWidth: 1.5, borderColor: C.lime, paddingHorizontal: 16, paddingVertical: 10 }}>
        <T v="small">What did you eat?</T>
        <TextInput value={text} onChangeText={setText} placeholder="2 eggs, toast and butter, latte" placeholderTextColor={C.text3} autoFocus multiline selectionColor={C.lime}
          style={{ color: '#fff', fontSize: 18, fontWeight: '600', minHeight: 30, outlineStyle: 'none' } as any} accessibilityLabel="What did you eat" />
      </View>
      {items.length ? <>
        <Row style={{ justifyContent: 'space-between', marginTop: 20, marginBottom: 10 }}><T v="h3">Here's what I got</T><T v="small">edit the text to fix</T></Row>
        <Card style={{ paddingVertical: 4 }}>
          {items.map((it, i) => (
            <Row key={i} style={{ paddingVertical: 11, borderBottomWidth: i < items.length - 1 ? StyleSheet.hairlineWidth : 0, borderBottomColor: C.border }} gap={12}>
              {it.known ? <CheckDot on size={26} ring={false} /> : <IconTile name="info" color={C.amber} size={26} />}
              <View style={{ flex: 1 }}><Text style={{ color: '#fff', fontSize: 16, fontWeight: '600', textTransform: 'capitalize' } as any}>{it.n}</Text><T v="small">{it.known ? `${Math.round(it.p)} g protein · ${Math.round(it.c)} cal` : 'Not in the food list yet. Logged without numbers.'}</T></View>
            </Row>
          ))}
        </Card>
        <Row style={[styles.cardRow, { justifyContent: 'space-between', marginTop: 12 }]}><Text style={{ color: '#fff', fontWeight: '700' }}>{label} total</Text><Text style={{ color: C.lime, fontWeight: '800' }}>{P} g protein · {Cal} cal</Text></Row>
      </> : null}
      {recentNames.length ? <>
        <T v="h3" style={{ marginTop: 22, marginBottom: 10 }}>Recent</T>
        <Row gap={8} style={{ flexWrap: 'wrap' }}>{recentNames.map(n => <Press key={n} onPress={() => setText(n)} accessibilityLabel={n}><Pill text={n} icon="clock" /></Press>)}</Row>
      </> : null}
      <T v="small" style={{ marginTop: 18 }}>Estimates come from a simple food list on your phone. They can be off.</T>
    </Screen>
  );
}

/* ---------- Check the estimate (after a meal photo) ---------- */
export function MealCheck({ params }: { params: { photo: string } }) {
  const nav = useNav(); const ins = useSafeAreaInsets(); const { logMeal } = useStore();
  const [d, setD] = useState(0);
  const dish = DISHES[d];
  const [amt, setAmt] = useState(dish.items.map(i => i.a));
  useEffect(() => setAmt(DISHES[d].items.map(i => i.a)), [d]);
  const P = Math.round(dish.items.reduce((a, it, i) => a + it.p * (amt[i] / it.a), 0));
  const Cal = Math.round(dish.items.reduce((a, it, i) => a + it.c * (amt[i] / it.a), 0));
  const h = new Date().getHours(); const label = h < 11 ? 'Breakfast' : h < 16 ? 'Lunch' : 'Dinner';
  const fmt = (v: number) => (v === 0.5 ? '½' : v === 0.25 ? '¼' : v === 0.75 ? '¾' : v === 1.5 ? '1½' : String(v));
  return (
    <View style={{ flex: 1, backgroundColor: C.bg }}>
      <ScrollView contentContainerStyle={{ paddingBottom: 120 }}>
        <View style={{ height: 300 }}>
          <Image source={photoSrc(params.photo)} style={StyleSheet.absoluteFill as any} resizeMode="cover" />
          <LinearGradient colors={['rgba(5,9,10,0.4)', 'rgba(5,9,10,0)', C.bg]} locations={[0, 0.4, 1]} style={StyleSheet.absoluteFill} />
          <View style={{ position: 'absolute', top: ins.top + 8, left: 18 }}><RoundBtn icon="back" onPress={nav.pop} label="Back" bg="rgba(0,0,0,0.35)" /></View>
          <View style={{ position: 'absolute', left: 22, bottom: 8 }}><T v="label">{label.toUpperCase()} · {nowTime()}</T><Text style={[font.h1, { fontSize: 28 }]}>{dish.name}</Text></View>
        </View>
        <View style={{ paddingHorizontal: 22 }}>
          <T v="small" style={{ marginBottom: 8 }}>What's on the plate? Pick the closest:</T>
          <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={{ gap: 8 }}>
            {DISHES.map((x, i) => <Press key={x.name} onPress={() => setD(i)} accessibilityLabel={x.name}><Pill text={x.name} bg={i === d ? C.lime : 'rgba(255,255,255,0.08)'} color={i === d ? C.limeText : '#fff'} border={i === d ? C.lime : C.border} /></Press>)}
          </ScrollView>
          <Row gap={10} style={{ marginTop: 14 }}>
            {[{ v: `${P} g`, l: 'protein' }, { v: String(Cal), l: 'calories' }, { v: String(dish.veg), l: 'veg' }].map(x => <Card key={x.l} style={{ flex: 1, padding: 14 }}><Text style={{ color: C.lime, fontSize: 24, fontWeight: '800' }}>{x.v}</Text><T v="small">{x.l}</T></Card>)}
          </Row>
          <Row style={{ justifyContent: 'space-between', marginTop: 20, marginBottom: 10 }}><T v="h3">Check the amounts</T><T v="small">tap to fix</T></Row>
          <Card style={{ paddingVertical: 4 }}>
            {dish.items.map((it, i) => (
              <Row key={it.n} style={{ paddingVertical: 10, justifyContent: 'space-between', borderBottomWidth: i < dish.items.length - 1 ? StyleSheet.hairlineWidth : 0, borderBottomColor: C.border }}>
                <Text style={{ color: '#fff', fontSize: 15, fontWeight: '600', flex: 1 }}>{it.n}</Text>
                <Stepper value={`${fmt(amt[i] ?? it.a)} ${it.u}`} label={it.n} onMinus={() => setAmt(a => a.map((v, k) => (k === i ? Math.max(0.25, v - 0.25) : v)))} onPlus={() => setAmt(a => a.map((v, k) => (k === i ? v + 0.25 : v)))} />
              </Row>
            ))}
          </Card>
          <Row style={[styles.cardRow, { marginTop: 12 }]} gap={12}>
            <IconTile name="info" color={C.teal} />
            <View style={{ flex: 1 }}><T v="h3" style={{ fontSize: 15 }}>Estimates can be off</T><T v="small">Fix any amount. Your photo stays on your phone.</T></View>
          </Row>
        </View>
      </ScrollView>
      <View style={{ position: 'absolute', left: 22, right: 22, bottom: Math.max(ins.bottom, 14) + 6 }}>
        <Btn title={`Log ${label.toLowerCase()}`} onPress={() => { logMeal({ label, name: dish.name, photo: params.photo, items: dish.items.map((it, i) => ({ n: it.n, p: it.p * (amt[i] / it.a), c: it.c * (amt[i] / it.a) })), veg: dish.veg }); haptic('success'); nav.pop(); }} />
      </View>
    </View>
  );
}

/* ---------- Skin routine by type ---------- */
export function SkinType({ params }: { params: { type?: string } }) {
  const nav = useNav();
  const [t, setT] = useState(params?.type && ROUTINES[params.type] ? params.type : 'combo');
  const r = ROUTINES[t];
  const Step = ({ i, s }: { i: number; s: { t: string; s: string; ev?: string } }) => (
    <Row style={{ paddingVertical: 11, alignItems: 'flex-start' }} gap={12}>
      <View style={{ width: 28, height: 28, borderRadius: 14, backgroundColor: C.lime, alignItems: 'center', justifyContent: 'center' }}><Text style={{ color: C.limeText, fontWeight: '800' }}>{i + 1}</Text></View>
      <View style={{ flex: 1 }}>
        <Text style={{ color: '#fff', fontSize: 16, fontWeight: '700' }}>{s.t}</Text><T v="small">{s.s}</T>
        {s.ev ? <View style={{ marginTop: 6 }}><Pill text={s.ev} color={s.ev.startsWith('Good') ? C.lime : C.teal} bg={s.ev.startsWith('Good') ? C.limeDim : C.tealDim} border="transparent" style={{ height: 26 }} /></View> : null}
      </View>
    </Row>
  );
  return (
    <Screen scroll>
      <NavBar title="Skin" onBack={nav.pop} />
      <View style={{ height: 200, borderRadius: 22, overflow: 'hidden' }}>
        <Image source={IMG.moisturise} style={StyleSheet.absoluteFill as any} resizeMode="cover" />
        <LinearGradient colors={['rgba(5,9,10,0.05)', 'rgba(5,9,10,0.85)']} style={StyleSheet.absoluteFill} />
        <View style={{ position: 'absolute', top: 12, left: 12 }}><Pill text="From your answers" icon="spark" bg="rgba(0,0,0,0.45)" /></View>
        <View style={{ position: 'absolute', left: 16, bottom: 14 }}><T v="small" style={{ color: C.text2 }}>Your skin type</T><Text style={[font.h1, { fontSize: 30, textTransform: 'capitalize' } as any]}>{t === 'combo' ? 'Combination' : t}</Text></View>
      </View>
      <Segmented style={{ marginTop: 14 }} options={[{ v: 'oily', label: 'Oily' }, { v: 'dry', label: 'Dry' }, { v: 'combo', label: 'Combo' }, { v: 'sensitive', label: 'Sensitive' }]} value={t} onChange={v => setT(v)} />
      <Row style={{ justifyContent: 'space-between', marginTop: 22, marginBottom: 8 }}><T v="h2" style={{ fontSize: 22 }}>Morning</T><T v="small">3 min</T></Row>
      <Card style={{ paddingVertical: 4 }}>{r.morning.map((s, i) => <Step key={i} i={i} s={s} />)}</Card>
      <Row style={{ justifyContent: 'space-between', marginTop: 22, marginBottom: 8 }}><T v="h2" style={{ fontSize: 22 }}>Night</T><T v="small">2 min</T></Row>
      <Card style={{ paddingVertical: 4 }}>{r.night.map((s, i) => <Step key={i} i={i} s={s} />)}</Card>
      <T v="small" style={{ marginTop: 14 }}>General guidance, not medical advice. See a dermatologist for anything that hurts, spreads or won't clear.</T>
    </Screen>
  );
}

/* ---------- Your plan (6 weeks) and first 3 wins ---------- */
export function PlanWeeks() {
  const nav = useNav(); const { st } = useStore();
  const start = st.photos[0] ? parseKey(st.photos[0].date) : new Date();
  const wk = Math.min(5, Math.floor((Date.now() - start.getTime()) / (7 * 86400000)));
  const dayInWeek = Math.floor((Date.now() - start.getTime()) / 86400000) % 7 + 1;
  return (
    <Screen scroll>
      <NavBar onBack={nav.pop} />
      <T v="over">6 WEEKS · {fmtShort(start).toUpperCase()} TO {fmtShort(addDays(start, 41)).toUpperCase()}</T>
      <T v="h1" style={{ marginTop: 4 }}>Your plan</T>
      <T v="body" style={{ marginTop: 8, marginBottom: 16 }}>One theme a week. Each week builds on the last, so nothing feels like too much.</T>
      <View style={{ gap: 12 }}>
        {PLAN_WEEKS.map((w, i) => {
          const now = i === wk; const locked = i > wk + 1;
          return (
            <FadeUp key={w.title} delay={i * 70}>
              <Row style={[styles.cardRow, now && { borderColor: C.lime, borderWidth: 1.5, backgroundColor: 'rgba(206,246,104,0.06)' }, { paddingVertical: 12 }]} gap={14}>
                <Image source={w.img} style={{ width: 72, height: 72, borderRadius: 14, opacity: locked ? 0.6 : 1 }} />
                <View style={{ flex: 1 }}>
                  <Text style={{ color: now ? C.lime : C.text3, fontSize: 12, fontWeight: '800', letterSpacing: 1 }}>WEEK {i + 1} · {now ? 'NOW' : fmtShort(addDays(start, i * 7)).toUpperCase()}</Text>
                  <Text style={{ color: '#fff', fontSize: 17, fontWeight: '700', marginTop: 2 }}>{w.title}</Text>
                  <T v="small">{w.sub}</T>
                  {now ? <Row gap={8} style={{ marginTop: 8 }}><Bar value={dayInWeek / 7} style={{ flex: 1 }} /><T v="small">{dayInWeek} of 7 days</T></Row> : null}
                </View>
                {locked ? <Icon name="lock" size={16} color={C.text3} /> : !now ? <Icon name="chevron" size={16} color={C.text3} /> : null}
              </Row>
            </FadeUp>
          );
        })}
      </View>
    </Screen>
  );
}
export function FirstWins() {
  const nav = useNav();
  return (
    <Screen scroll footer={<Btn title="Start my first win" onPress={() => nav.pop()} />}>
      <NavBar onBack={nav.pop} />
      <View style={{ backgroundColor: C.lime, borderRadius: R.pill, alignSelf: 'flex-start', paddingHorizontal: 12, paddingVertical: 6 }}><Text style={{ color: C.limeText, fontWeight: '800', fontSize: 12 }}>FREE · NO CARD NEEDED</Text></View>
      <T v="h1" style={{ marginTop: 12 }}>Your first 3 wins</T>
      <T v="body" style={{ marginTop: 8, marginBottom: 16 }}>Start with these this week. Each one takes under 10 minutes a day.</T>
      <View style={{ gap: 12 }}>
        {FIRST_WINS.map((w, i) => (
          <FadeUp key={w.title} delay={i * 90}>
            <Row style={[styles.cardRow, { padding: 0, overflow: 'hidden' }]} gap={0}>
              <View><Image source={w.img} style={{ width: 120, height: 130 }} /><View style={{ position: 'absolute', top: 10, left: 10, width: 28, height: 28, borderRadius: 14, backgroundColor: C.lime, alignItems: 'center', justifyContent: 'center' }}><Text style={{ color: C.limeText, fontWeight: '800' }}>{i + 1}</Text></View></View>
              <View style={{ flex: 1, padding: 14 }}>
                <T v="label" style={{ fontSize: 11 }}>{w.cat.toUpperCase()}</T>
                <Text style={{ color: '#fff', fontSize: 18, fontWeight: '800', marginTop: 4 }}>{w.title}</Text>
                <T v="small" style={{ marginTop: 2 }}>{w.sub}</T>
                <Pill text="Start today" color={C.lime} bg={C.limeDim} border="transparent" style={{ marginTop: 8, height: 28 }} />
              </View>
            </Row>
          </FadeUp>
        ))}
        <Press onPress={() => nav.replace('PlanWeeks', {}, 'push')} accessibilityLabel="Your full 6-week plan">
          <Row style={[styles.cardRow, { borderColor: 'rgba(61,217,193,0.5)' }]} gap={12}>
            <IconTile name="cal" color={C.teal} />
            <View style={{ flex: 1 }}><T v="h3" style={{ fontSize: 16 }}>Your full 6-week plan is ready</T><T v="small">Meals, lessons and daily routines</T></View>
            <Icon name="chevron" size={16} color={C.text3} />
          </Row>
        </Press>
      </View>
    </Screen>
  );
}

/* ---------- Face scan (runs on the phone; marks areas from your picks) ---------- */
export function FaceScan() {
  const nav = useNav(); const ins = useSafeAreaInsets(); const { width, height } = useWindowDimensions();
  const { st } = useStore();
  const photo = st.photos[st.photos.length - 1];
  const [t, setT] = useState(0);
  useEffect(() => { const x = setTimeout(() => setT(100), 150); return () => clearTimeout(x); }, []);
  const v = useTween(t, isReduced() ? 300 : 4800, 0, a => a);
  const scan = useRef(new Animated.Value(0)).current;
  useEffect(() => { if (isReduced()) return; const l = Animated.loop(Animated.sequence([Animated.timing(scan, { toValue: 1, duration: 1600, easing: Easing.inOut(Easing.quad), useNativeDriver: native }), Animated.timing(scan, { toValue: 0, duration: 1600, easing: Easing.inOut(Easing.quad), useNativeDriver: native })])); l.start(); return () => l.stop(); }, []);
  const steps = ['Brows and eyes', 'Skin and redness', 'Hair and hairline', 'Jaw and puffiness'];
  const cx = width / 2, cy = height * 0.36;
  const dots = useMemo(() => { const out: { x: number; y: number; r: number }[] = []; for (let ring = 1; ring <= 6; ring++) { const n = ring * 8; for (let k = 0; k < n; k++) { const a = (k / n) * Math.PI * 2; out.push({ x: cx + Math.cos(a) * ring * 22, y: cy + Math.sin(a) * ring * 28, r: ring }); } } return out; }, [width, height]);
  const shown = Math.floor((v / 100) * dots.length);
  const labels = [{ t: 'Brows', x: cx - 120, y: cy - 110 }, { t: 'Under eyes', x: cx - 150, y: cy - 55 }, { t: 'Skin', x: cx + 60, y: cy - 20 }, { t: 'Jaw line', x: cx + 50, y: cy + 110 }];
  return (
    <View style={{ flex: 1, backgroundColor: '#000' }}>
      <Image source={photo ? photoSrc(photo.uri) : IMG.day1} style={StyleSheet.absoluteFill as any} resizeMode="cover" />
      <View style={[StyleSheet.absoluteFill, { backgroundColor: 'rgba(5,9,10,0.25)' }]} />
      <Svg width={width} height={height} style={StyleSheet.absoluteFill as any}>
        {dots.slice(0, shown).map((d, i) => <Circle key={i} cx={d.x} cy={d.y} r={d.r === 1 ? 2.2 : 1.6} fill={i % 5 ? 'rgba(255,255,255,0.75)' : C.lime} />)}
        <Line x1={cx} y1={cy - 175} x2={cx} y2={cy + 175} stroke="rgba(255,255,255,0.25)" strokeWidth={1} />
      </Svg>
      <Animated.View pointerEvents="none" style={{ position: 'absolute', left: 0, right: 0, height: 2, backgroundColor: C.lime, shadowColor: C.lime, shadowOpacity: 1, shadowRadius: 10, top: cy - 180, transform: [{ translateY: scan.interpolate({ inputRange: [0, 1], outputRange: [0, 360] }) }] }} />
      {labels.map((l, i) => v > 20 + i * 18 ? <View key={l.t} style={{ position: 'absolute', left: l.x, top: l.y }}><FadeUp dy={6} duration={300}><Row gap={6}><Pill text={l.t} bg="rgba(0,0,0,0.6)" style={{ height: 28 }} /><View style={{ width: 10, height: 10, borderRadius: 5, backgroundColor: C.lime }} /></Row></FadeUp></View> : null)}
      <Row style={{ position: 'absolute', top: ins.top + 8, left: 18, right: 18, justifyContent: 'space-between' }}>
        <RoundBtn icon="close" onPress={nav.pop} label="Close" bg="rgba(0,0,0,0.4)" />
        <Text style={{ color: '#fff', fontWeight: '700', fontSize: 17 }}>Scanning your face</Text>
        <View style={{ width: 44 }} />
      </Row>
      <View style={{ position: 'absolute', left: 18, right: 18, bottom: Math.max(ins.bottom, 14) + 8 }}>
        <Card style={{ backgroundColor: 'rgba(18,24,24,0.94)' }}>
          <Row style={{ justifyContent: 'space-between' }}><T v="h3">Mapping 468 points</T><Text style={{ color: C.lime, fontWeight: '800', fontSize: 18 }}>{Math.floor(v)}%</Text></Row>
          <View style={{ height: 6, borderRadius: 3, backgroundColor: 'rgba(255,255,255,0.1)', marginVertical: 12 }}><View style={{ width: `${v}%`, height: 6, borderRadius: 3, backgroundColor: C.lime }} /></View>
          {steps.map((s, i) => { const done = v >= (i + 1) * 25; const act = !done && v >= i * 25; return (
            <Row key={s} gap={10} style={{ paddingVertical: 5 }}>{done ? <CheckDot on size={22} ring={false} /> : act ? <Spinner size={20} /> : <View style={{ width: 22, height: 22, borderRadius: 11, borderWidth: 2, borderColor: C.border }} />}<Text style={{ color: done || act ? '#fff' : C.text3, fontSize: 15, fontWeight: act ? '700' : '500' }}>{s}</Text></Row>
          ); })}
          {v >= 100 ? <Btn title="See what to work on" onPress={() => nav.replace('BestVersion', {}, 'fade')} style={{ marginTop: 12 }} small /> : null}
        </Card>
        <Row style={{ justifyContent: 'center', marginTop: 10 }} gap={6}><Icon name="lock" size={13} color={C.text2} /><T v="small" style={{ color: C.text2 }}>Runs on your phone. Nothing is uploaded.</T></Row>
      </View>
    </View>
  );
}

/* ---------- Your best version (example preview) ---------- */
export function BestVersion() {
  const nav = useNav(); const { st } = useStore(); const ins = useSafeAreaInsets(); const { height } = useWindowDimensions();
  const chips: [IconName, string][] = [['scissors', 'Textured crop + fade'], ['eye', 'Fuller brows'], ['drop', 'Clear skin'], ['glass', 'Less puffy'], ['smile', 'Short stubble']];
  return (
    <View style={{ flex: 1, backgroundColor: C.bg }}>
      <Image source={IMG.week8} style={{ width: '100%', height: height * 0.5 }} resizeMode="cover" />
      <LinearGradient colors={['rgba(5,9,10,0)', C.bg]} style={{ position: 'absolute', left: 0, right: 0, top: height * 0.3, height: height * 0.2 + 2 }} />
      <Row style={{ position: 'absolute', top: ins.top + 8, left: 18, right: 18, justifyContent: 'space-between' }}>
        <RoundBtn icon="back" onPress={nav.pop} label="Back" bg="rgba(0,0,0,0.4)" />
        <Pill text="Example preview" bg="rgba(0,0,0,0.5)" />
      </Row>
      <View style={{ flex: 1, paddingHorizontal: 22, marginTop: -30, paddingBottom: Math.max(ins.bottom, 14) + 8 }}>
        <Pill text="YOUR BEST VERSION" color={C.lime} bg={C.limeDim} border="transparent" />
        <T v="h1" style={{ marginTop: 10 }}>{st.name ? `${st.name}, this` : 'This'} is still you.</T>
        <T v="body" style={{ marginTop: 6 }}>Same face and bones. Just the habits from your plan, done for about 90 days.</T>
        <Row gap={8} style={{ flexWrap: 'wrap', marginTop: 14 }}>{chips.map(([ic, t]) => <Pill key={t} text={t} icon={ic} iconColor={C.text2} />)}</Row>
        <Row gap={8} style={{ marginTop: 12 }}><Icon name="check" size={15} color={C.lime} /><T v="small">No surgery, no filters. An example, not a promise.</T></Row>
        <View style={{ flex: 1 }} />
        <Row gap={12}><Btn title="Compare" kind="secondary" onPress={() => nav.replace('Compare', { example: true }, 'push')} style={{ flex: 1 }} /><Btn title="See the plan" onPress={() => nav.replace('PlanWeeks', {}, 'push')} style={{ flex: 1 }} /></Row>
      </View>
    </View>
  );
}

/* ---------- Compare two dates ---------- */
export function Compare({ params }: { params: { example?: boolean } }) {
  const nav = useNav(); const { st } = useStore();
  const ps = st.photos;
  const [a, setA] = useState(0); const [b, setB] = useState(Math.max(0, ps.length - 1));
  const example = params?.example || ps.length < 2;
  const skinDays = Object.values(st.days).filter(d => d.done.includes('skinam')).length;
  const changed = example
    ? [{ ic: 'scissors' as IconName, t: 'Textured crop + low fade', s: 'Hair · one barber visit' }, { ic: 'eye' as IconName, t: 'Brush up, trim the strays', s: 'Brows · 2 min, once a week' }, { ic: 'drop' as IconName, t: 'Retinol 3 nights a week', s: 'Skin · night routine' }]
    : [{ ic: 'drop' as IconName, t: 'Skin routine', s: `Done on ${skinDays} day${skinDays === 1 ? '' : 's'}` }, { ic: 'glass' as IconName, t: 'Water', s: `2 litres on ${Object.values(st.days).filter(d => d.water >= 2000).length} days` }, { ic: 'stand' as IconName, t: 'Posture', s: `Stand tall on ${Object.values(st.days).filter(d => d.done.includes('standtall')).length} days` }];
  return (
    <Screen scroll>
      <NavBar title="Compare" onBack={nav.pop} />
      {!example ? (
        <Row gap={8} style={{ justifyContent: 'center', marginBottom: 12 }}>
          <Press onPress={() => setA(x => (x + 1) % ps.length)} accessibilityLabel="Change first date"><Pill text={`${fmtShort(parseKey(ps[a].date))} · Week ${a}`} icon="cal" iconColor={C.lime} /></Press>
          <Icon name="swap" size={18} color={C.text3} />
          <Press onPress={() => setB(x => (x + 1) % ps.length)} accessibilityLabel="Change second date"><Pill text={`${fmtShort(parseKey(ps[b].date))} · Week ${b}`} icon="cal" iconColor={C.lime} /></Press>
        </Row>
      ) : null}
      <View style={{ borderRadius: 22, overflow: 'hidden' }}>
        {example ? <FaceSlider height={420} leftLabel="Now" rightLabel="Example: week 8" />
          : <FaceSlider key={`${a}-${b}`} height={420} left={photoSrc(ps[a].uri)} right={photoSrc(ps[b].uri)} leftLabel={fmtShort(parseKey(ps[a].date))} rightLabel={fmtShort(parseKey(ps[b].date))} demo={false} />}
      </View>
      <Row style={{ justifyContent: 'center', marginTop: 8 }} gap={6}><Icon name="swap" size={14} color={C.text3} /><T v="small">Drag to compare</T></Row>
      {example ? <T v="small" center style={{ marginTop: 6 }}>Sample faces. Your own compare appears after your second Sunday photo.</T> : null}
      <Row style={{ justifyContent: 'space-between', marginTop: 20, marginBottom: 10 }}><T v="h2" style={{ fontSize: 22 }}>{example ? 'What gets you there' : 'What you did'}</T><T v="small">{example ? 'from your plan' : 'between these dates'}</T></Row>
      <Card style={{ paddingVertical: 4 }}>
        {changed.map((c, i) => <Row key={c.t} style={{ paddingVertical: 12, borderBottomWidth: i < 2 ? StyleSheet.hairlineWidth : 0, borderBottomColor: C.border }} gap={12}><IconTile name={c.ic} /><View style={{ flex: 1 }}><Text style={{ color: '#fff', fontSize: 16, fontWeight: '700' }}>{c.t}</Text><T v="small">{c.s}</T></View></Row>)}
      </Card>
    </Screen>
  );
}

/* ---------- Adding up your week, then the report ---------- */
export function WeekAdding() {
  const nav = useNav(); const { st } = useStore(); const { width } = useWindowDimensions();
  const w = weekStats(st);
  const pct = Math.round((w.kept / Math.max(1, w.possible)) * 100);
  const v = useTween(pct, isReduced() ? 200 : 2200, 600);
  const ws = weekStart();
  return (
    <Screen footer={<Btn title="See my report" onPress={() => nav.replace('WeekReport', {}, 'push')} />}>
      <NavBar onBack={nav.pop} close />
      <View style={{ alignItems: 'center' }}>
        <Orbit size={Math.min(width - 40, 320)} center={
          <View style={{ backgroundColor: C.bg, borderRadius: 80 }}><Ring value={v / 100} size={130} stroke={10} duration={1}><Text style={{ color: '#fff', fontSize: 34, fontWeight: '800' }}>{Math.round(v)}%</Text></Ring></View>
        } />
      </View>
      <View style={{ flex: 1, justifyContent: 'flex-end' }}>
        <FadeUp delay={900}><T v="over">WEEK · {fmtShort(ws).toUpperCase()} TO {fmtShort(addDays(ws, 6)).toUpperCase()}</T></FadeUp>
        <FadeUp delay={1050}><Text style={[font.h2, { fontSize: 28, lineHeight: 34, marginTop: 8 }]}>You kept {w.kept} of {w.possible} habits{w.kept ? '. Keep that rhythm going.' : '. Every quest from here counts.'}</Text></FadeUp>
        <FadeUp delay={1200}><Row gap={8} style={{ marginTop: 14 }}><Pill text={`+${w.kept * 10} XP`} icon="bolt" iconColor={C.lime} />{w.kept ? <Pill text={`Best day ${WD[w.best]}`} icon="star" iconColor={C.lime} /> : null}</Row></FadeUp>
      </View>
    </Screen>
  );
}
export function WeekReport() {
  const nav = useNav(); const { st } = useStore();
  const w = weekStats(st);
  const pct = Math.round((w.kept / Math.max(1, w.possible)) * 100);
  const ws = weekStart();
  const keys = Array.from({ length: 7 }, (_, i) => dayKey(addDays(ws, i)));
  const count = (ids: string[]) => keys.filter(k => ids.some(id => st.days[k]?.done.includes(id))).length;
  const areas = [
    { t: 'Sleep', s: `${count(['scroll'])} of 7 nights`, v: count(['scroll']) / 7, img: IMG.bedroomDawn },
    { t: 'Skin', s: `${count(['skinam', 'spf'])} of 7 days`, v: count(['skinam', 'spf']) / 7, img: IMG.cleanse },
    { t: 'Food', s: `${w.meals} of 14 meals`, v: w.meals / 14, img: IMG.salmon },
    { t: 'Posture', s: `${count(['standtall', 'neck'])} of 7 days`, v: count(['standtall', 'neck']) / 7, img: IMG.neckStretch, teal: true },
  ];
  return (
    <Screen scroll>
      <NavBar onBack={nav.pop} />
      <T v="label">{WD[new Date().getDay()].toUpperCase()}, {fmtShort(new Date()).toUpperCase()}</T>
      <T v="h1" style={{ marginTop: 6 }}>This week's report</T>
      <T v="body" style={{ marginTop: 8 }}>You kept {w.kept} of {w.possible} habits so far.</T>
      <Row style={[styles.cardRow, { marginTop: 16 }]} gap={14}>
        <Ring value={pct / 100} size={70} stroke={8}><Text style={{ color: '#fff', fontWeight: '800', fontSize: 17 }}>{pct}%</Text></Ring>
        <View style={{ flex: 1 }}><T v="h3">Habits kept</T><T v="small">{w.kept ? `Best day was ${WD[w.best]}` : 'Your first quest starts the count'}</T></View>
        <Pill text={`+${w.kept * 10} XP`} color={C.lime} bg={C.limeDim} border="transparent" />
      </Row>
      <View style={{ gap: 12, marginTop: 12 }}>
        {[0, 2].map(r => <Row key={r} gap={12}>{areas.slice(r, r + 2).map(a => (
          <View key={a.t} style={[styles.cardRow, { flex: 1, padding: 0, overflow: 'hidden' }]}>
            <Image source={a.img} style={{ width: '100%', height: 96 }} />
            <View style={{ padding: 12 }}><Text style={{ color: '#fff', fontWeight: '700', fontSize: 16 }}>{a.t}</Text><T v="small">{a.s}</T><Bar value={a.v} color={a.teal ? C.teal : C.lime} style={{ marginTop: 8 }} /></View>
          </View>
        ))}</Row>)}
      </View>
      <T v="h2" style={{ fontSize: 22, marginTop: 22, marginBottom: 10 }}>Next week</T>
      <Card style={{ borderColor: 'rgba(206,246,104,0.45)' }}><T v="label">WEEK 2 · SKIN ROUTINE</T><T v="h3" style={{ marginTop: 4 }}>Add a 2-minute night routine</T><T v="small" style={{ marginTop: 2 }}>Cleanse and moisturise before bed. Retinol 3 nights a week.</T></Card>
    </Screen>
  );
}

/* ---------- Profile ---------- */
export function Profile() {
  const nav = useNav(); const { st } = useStore();
  const lv = levelFor(st.xp);
  const planLabel = st.plan === 'trial' ? 'Free trial' : st.plan === 'free' ? 'Free' : st.plan === 'yearly' ? 'Yearly' : 'Monthly';
  return (
    <Screen scroll>
      <NavBar title="Profile" onBack={nav.pop} right={<RoundBtn icon="gear" onPress={() => nav.push('Settings')} label="Settings" />} />
      <View style={{ alignItems: 'center', marginTop: 6 }}>
        <Avatar size={108} />
        <T v="h1" style={{ marginTop: 12 }}>{st.name || 'You'}</T>
        <Pill text={`Level ${lv.level} · ${lv.title}`} icon="trophy" iconColor={C.lime} style={{ alignSelf: 'center', marginTop: 8 }} />
      </View>
      <Row gap={10} style={{ marginTop: 18 }}>
        {([['flame', 'Day streak', liveStreak(st), C.amber], ['bolt', 'Total XP', st.xp, C.lime], ['book', 'Lessons', st.lessonsDone.length, C.teal]] as [IconName, string, number, string][]).map(([ic, l, v, col]) => (
          <Card key={l} style={{ flex: 1, padding: 14 }}><Row gap={5}><Icon name={ic} size={14} color={col} /><T v="small">{l}</T></Row><Text style={{ color: '#fff', fontSize: 28, fontWeight: '800', marginTop: 4 }}>{v}</Text></Card>
        ))}
      </Row>
      <Card style={{ marginTop: 12 }}>
        <Row style={{ justifyContent: 'space-between', marginBottom: 8 }}><T v="h3" style={{ fontSize: 16 }}>Level {lv.level + 1}</T><T v="small">{lv.into} of {lv.need} XP</T></Row>
        <Bar value={lv.into / lv.need} />
      </Card>
      <Card style={{ marginTop: 12, paddingVertical: 2 }}>
        <ListRow icon="trophy" iconColor={C.amber} title="Plan and billing" right={<Row gap={6}><T v="small">{planLabel}</T><Icon name="chevron" size={16} color={C.text3} /></Row>} onPress={() => nav.push('PlanBilling')} />
        <ListRow icon="bell" iconColor={C.coral} title="Notifications" onPress={() => nav.push('Notifications')} />
        <ListRow icon="sun" iconColor={C.amber} title="Morning alarm" right={<Row gap={6}><T v="small">{st.alarm.on ? fmtTime(st.alarm.h, st.alarm.m) : 'Off'}</T><Icon name="chevron" size={16} color={C.text3} /></Row>} onPress={() => nav.push('AlarmSettings')} />
        <ListRow icon="cal" iconColor={C.sky} title="Your week" onPress={() => nav.push('Week', { edit: true })} last />
      </Card>
      <Card style={{ marginTop: 12, paddingVertical: 2 }}>
        <ListRow icon="fork" title="Food targets" right={<Row gap={6}><T v="small">{Math.round((st.bodySkipped ? 75 : st.weightKg) * 1.6)} g protein</T><Icon name="chevron" size={16} color={C.text3} /></Row>} onPress={() => nav.push('Body', { edit: true })} />
        <ListRow icon="cam" iconColor={C.teal} title="Sunday check-in" onPress={() => nav.push('CheckIn', {}, 'modal')} />
        <ListRow icon="drop" iconColor={C.sky} title="Skin routine" onPress={() => nav.push('SkinType', { type: st.skin === 'normal' ? 'combo' : st.skin })} />
        <ListRow icon="list" iconColor={C.violet} title="All screens" sub="Open any screen to try it" onPress={() => nav.push('Gallery')} last />
      </Card>
    </Screen>
  );
}

export function Settings() {
  const nav = useNav(); const { st, set, reset } = useStore();
  const [confirm, setConfirm] = useState(false);
  return (
    <Screen scroll>
      <NavBar title="Settings" onBack={nav.pop} />
      <Card style={{ paddingVertical: 2 }}>
        <ListRow icon="user" title="About you" sub={`${st.name || 'No name'} · born ${st.birthYear}`} onPress={() => nav.push('About', { edit: true })} />
        <Row style={{ paddingVertical: 14 }} gap={14}><IconTile name="smile" /><Text style={{ color: '#fff', fontSize: 16, fontWeight: '600', flex: 1 }}>Show me tips for</Text><Segmented style={{ width: 170 }} options={[{ v: 'men', label: 'Men' }, { v: 'women', label: 'Women' }]} value={st.tips} onChange={v => set({ tips: v as any })} /></Row>
      </Card>
      <Card style={{ marginTop: 12, paddingVertical: 2 }}>
        <Row style={{ paddingVertical: 14 }} gap={14}><IconTile name="spark" color={C.violet} /><View style={{ flex: 1 }}><Text style={{ color: '#fff', fontSize: 16, fontWeight: '600' }}>Reduce motion</Text><T v="small">Fewer moving parts</T></View><Toggle on={st.reduceMotion} onChange={v => { set({ reduceMotion: v }); setReduceMotion(v); }} label="Reduce motion" /></Row>
        <ListRow icon="wifioff" iconColor={C.text2} title="Offline screen" sub="What you see without internet" onPress={() => nav.push('Offline')} last />
      </Card>
      <Card style={{ marginTop: 12 }}>
        <T v="h3" style={{ fontSize: 16 }}>Your data</T>
        <T v="small" style={{ marginTop: 4 }}>Everything is stored on this phone only: your answers, photos, meals and streak. Nothing is uploaded and there is no account.</T>
        {!confirm ? <Btn title="Delete all my data" kind="danger" small onPress={() => setConfirm(true)} style={{ marginTop: 12 }} /> : (
          <View style={{ marginTop: 12, gap: 8 }}>
            <T v="small" style={{ color: C.coral }}>This removes your plan, photos and streak from this phone. It can't be undone.</T>
            <Row gap={10}><Btn title="Keep it" kind="secondary" small onPress={() => setConfirm(false)} style={{ flex: 1 }} /><Btn title="Delete" kind="danger" small onPress={() => { reset(); nav.reset('Welcome'); }} style={{ flex: 1 }} /></Row>
          </View>
        )}
      </Card>
      <T v="small" center style={{ marginTop: 16 }}>Looks AI 1.0 · preview build</T>
    </Screen>
  );
}

/* ---------- Notifications ---------- */
export function Notifications() {
  const nav = useNav(); const { st, set } = useStore();
  const tog = (k: string) => (v: boolean) => set(s => ({ notif: { ...s.notif, [k]: v } }));
  const Row2 = ({ icon, col, t, r, k, on, onChange, last }: { icon: IconName; col: string; t: string; r?: string; k?: string; on: boolean; onChange: (v: boolean) => void; last?: boolean }) => (
    <Row style={{ paddingVertical: 12, borderBottomWidth: last ? 0 : StyleSheet.hairlineWidth, borderBottomColor: C.border }} gap={12}>
      <IconTile name={icon} color={col} size={34} /><Text style={{ color: '#fff', fontSize: 16, flex: 1 }}>{t}</Text>{r ? <T v="small" style={{ fontSize: 14 }}>{r}</T> : null}<Toggle on={on} onChange={onChange} label={t} />
    </Row>
  );
  return (
    <Screen scroll>
      <NavBar title="Notifications" onBack={nav.pop} />
      <T v="over" style={{ marginBottom: 8 }}>YOUR DAY</T>
      <Card style={{ paddingVertical: 2 }}>
        <Row2 icon="sun" col={C.amber} t="Morning tip" r={fmtTime(st.tip.h, st.tip.m)} on={st.tip.on} onChange={async v => { set(s => ({ tip: { ...s.tip, on: v } })); if (v) await scheduleDaily('morning-tip', st.tip.h, st.tip.m, 'Good morning from Looks AI', 'One short tip and today’s quests are ready.'); else cancelReminder('morning-tip'); }} />
        <Row2 icon="fork" col={C.lime} t="Meal reminders" r="3 a day" on={st.notif.meals} onChange={tog('meals')} />
        <Row2 icon="book" col={C.teal} t="Lesson nudge" r="Noon" on={st.notif.lesson} onChange={tog('lesson')} />
        <Row2 icon="flame" col={C.amber} t="Streak saver" r="8:00 PM" on={st.notif.streak} onChange={async v => { tog('streak')(v); if (v) await scheduleDaily('streak-saver', 20, 0, 'Keep your streak', 'One quick quest keeps your streak going.'); else cancelReminder('streak-saver'); }} last />
      </Card>
      <T v="over" style={{ marginTop: 20, marginBottom: 8 }}>YOUR WEEK</T>
      <Card style={{ paddingVertical: 2 }}>
        <Row2 icon="cam" col={C.sky} t="Sunday check-in" r="9:00 AM" on={st.notif.checkin} onChange={tog('checkin')} />
        <Row2 icon="bars" col={C.violet} t="Weekly report" r="Sunday" on={st.notif.report} onChange={tog('report')} last />
      </Card>
      <T v="over" style={{ marginTop: 20, marginBottom: 8 }}>QUIET HOURS</T>
      <Card style={{ paddingVertical: 2 }}>
        <Row2 icon="moon" col={C.sky} t="Quiet hours" on={st.quiet.on} onChange={v => set(s => ({ quiet: { ...s.quiet, on: v } }))} />
        <Row style={{ justifyContent: 'space-between', paddingVertical: 12 }}><Text style={{ color: '#fff', fontSize: 16 }}>From</Text><Text style={{ color: '#fff', fontWeight: '700' }}>{fmtTime(st.quiet.from, 0)}</Text></Row>
        <Row style={{ justifyContent: 'space-between', paddingVertical: 12 }}><Text style={{ color: '#fff', fontSize: 16 }}>To</Text><Text style={{ color: '#fff', fontWeight: '700' }}>{fmtTime(st.quiet.to, 0)}</Text></Row>
      </Card>
      <Row style={{ justifyContent: 'center', marginTop: 12 }} gap={6}><Icon name="info" size={13} color={C.text3} /><T v="small">Your alarm still rings in quiet hours.</T></Row>
    </Screen>
  );
}

/* ---------- Alarm settings, alarm, good morning ---------- */
export function AlarmSettings() {
  const nav = useNav(); const { st, set } = useStore();
  const a = st.alarm;
  const upd = (p: Partial<typeof a>) => set(s => ({ alarm: { ...s.alarm, ...p } }));
  const toggles: [keyof typeof a, string, string][] = [['quote', 'Quote on wake-up', 'A short line with your alarm'], ['sunrise', 'Gentle sunrise sound', 'Gets louder over 60 seconds'], ['plan', 'Good-morning plan', 'Today’s 3 wins after you stop the alarm'], ['lightsOut', 'Lights-out reminder', `${fmtTime((a.h + 15) % 24, a.m)}, so you get 8 hours`]];
  const save = async (on: boolean) => { upd({ on }); if (on) await scheduleDaily('morning-alarm', a.h, a.m, 'Good morning', `“${QUOTES[0]}” Up first: 2-min skin routine`); else cancelReminder('morning-alarm'); };
  return (
    <Screen scroll>
      <NavBar title="Morning alarm" onBack={nav.pop} />
      <View style={{ height: 190, borderRadius: 22, overflow: 'hidden' }}>
        <Image source={IMG.sunriseRoom} style={StyleSheet.absoluteFill as any} resizeMode="cover" />
        <LinearGradient colors={['rgba(5,9,10,0.1)', 'rgba(5,9,10,0.85)']} style={StyleSheet.absoluteFill} />
        <View style={{ position: 'absolute', top: 12, left: 12 }}><Pill text="WAKE WITH LOOKS AI" icon="clock" color={C.limeText} bg={C.lime} border={C.lime} /></View>
        <View style={{ position: 'absolute', left: 16, bottom: 12, right: 16 }}>
          <Row style={{ justifyContent: 'space-between', alignItems: 'flex-end' }}>
            <Text style={{ color: '#fff', fontSize: 56, fontWeight: '800', letterSpacing: -2 }}>{((a.h + 11) % 12) + 1}:{String(a.m).padStart(2, '0')}<Text style={{ fontSize: 22 }}> {a.h < 12 ? 'AM' : 'PM'}</Text></Text>
            <TimePill h={a.h} m={a.m} onChange={(h, m) => upd({ h, m })} />
          </Row>
        </View>
      </View>
      <Row style={[styles.cardRow, { marginTop: 12, justifyContent: 'space-between' }]}><T v="h3">Alarm on</T><Toggle on={a.on} onChange={save} label="Alarm on" /></Row>
      <T v="over" style={{ marginTop: 18, marginBottom: 8 }}>REPEAT</T>
      <Row style={{ justifyContent: 'space-between' }}>
        {['M', 'T', 'W', 'T', 'F', 'S', 'S'].map((d, i) => (
          <Press key={i} onPress={() => upd({ days: a.days.map((v, k) => (k === i ? !v : v)) })} accessibilityLabel={['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'][i]} scale={0.9}>
            <View style={{ width: 42, height: 42, borderRadius: 21, backgroundColor: a.days[i] ? C.lime : 'rgba(255,255,255,0.08)', alignItems: 'center', justifyContent: 'center' }}><Text style={{ color: a.days[i] ? C.limeText : C.text2, fontWeight: '800' }}>{d}</Text></View>
          </Press>
        ))}
      </Row>
      <Card style={{ marginTop: 16, paddingVertical: 2 }}>
        {toggles.map(([k, t, s], i) => (
          <Row key={k} style={{ paddingVertical: 12, borderBottomWidth: i < 3 ? StyleSheet.hairlineWidth : 0, borderBottomColor: C.border }} gap={12}>
            <View style={{ flex: 1 }}><Text style={{ color: '#fff', fontSize: 16, fontWeight: '700' }}>{t}</Text><T v="small">{s}</T></View>
            <Toggle on={!!a[k]} onChange={v => upd({ [k]: v } as any)} label={t} />
          </Row>
        ))}
      </Card>
      <T v="over" style={{ marginTop: 18, marginBottom: 8 }}>SAMPLE QUOTE</T>
      <Card style={{ borderColor: 'rgba(206,246,104,0.35)' }}><Text style={{ color: '#fff', fontSize: 18, fontWeight: '700' }}>“{QUOTES[1]}”</Text></Card>
      <Btn title="Preview the alarm" kind="secondary" icon="play" onPress={() => nav.push('AlarmPreview', {}, 'fade')} style={{ marginTop: 14 }} />
      <T v="small" style={{ marginTop: 10 }}>The alarm uses a phone notification. In Expo Go it can't ring through silent mode like a real alarm app.</T>
    </Screen>
  );
}
export function AlarmPreview() {
  const nav = useNav(); const ins = useSafeAreaInsets(); const { st } = useStore();
  const now = new Date();
  const drop = useRef(new Animated.Value(isReduced() ? 1 : 0)).current;
  useEffect(() => { if (!isReduced()) Animated.spring(drop, { toValue: 1, useNativeDriver: native, speed: 6, bounciness: 8, delay: 500 } as any).start(); }, []);
  return (
    <View style={{ flex: 1, backgroundColor: '#000' }}>
      <Image source={IMG.bedroomDawn} style={StyleSheet.absoluteFill as any} resizeMode="cover" />
      <View style={[StyleSheet.absoluteFill, { backgroundColor: 'rgba(0,0,0,0.35)' }]} />
      <View style={{ alignItems: 'center', paddingTop: ins.top + 40 }}>
        <Text style={{ color: '#fff', fontSize: 20, fontWeight: '600' }}>{WD[now.getDay()]}, {MONTHS[now.getMonth()]} {now.getDate()}</Text>
        <Text style={{ color: '#fff', fontSize: 96, fontWeight: '800', letterSpacing: -3 }}>{((st.alarm.h + 11) % 12) + 1}:{String(st.alarm.m).padStart(2, '0')}</Text>
      </View>
      <Animated.View style={{ marginHorizontal: 14, marginTop: 30, opacity: drop, transform: [{ translateY: drop.interpolate({ inputRange: [0, 1], outputRange: [-60, 0] }) }] }}>
        <Row style={{ backgroundColor: 'rgba(40,44,44,0.92)', borderRadius: 26, padding: 16, alignItems: 'flex-start' }} gap={12}>
          <View style={{ width: 40, height: 40, borderRadius: 10, overflow: 'hidden' }}><Image source={IMG.logo} style={{ width: 40, height: 40 }} /></View>
          <View style={{ flex: 1 }}>
            <Row style={{ justifyContent: 'space-between' }}><T v="small" style={{ color: C.text2, fontWeight: '700' }}>LOOKS AI · ALARM</T><T v="small">now</T></Row>
            <Text style={{ color: '#fff', fontSize: 18, fontWeight: '800', marginTop: 2 }}>Good morning</Text>
            <Text style={{ color: '#fff', fontSize: 16, marginTop: 2 }}>“{QUOTES[0]}”</Text>
            <Text style={{ color: C.lime, fontWeight: '700', marginTop: 4 }}>Up first: 2-min skin routine</Text>
          </View>
        </Row>
      </Animated.View>
      <View style={{ flex: 1 }} />
      <View style={{ paddingHorizontal: 20, paddingBottom: Math.max(ins.bottom, 14) + 10 }}>
        <Row gap={12}>
          <Btn title="Snooze 9 min" kind="secondary" onPress={nav.pop} style={{ flex: 1 }} />
          <Btn title="Stop" onPress={() => nav.replace('GoodMorning', {}, 'fade')} style={{ flex: 1 }} />
        </Row>
        <T v="small" center style={{ marginTop: 10, color: C.text2 }}>Stop opens your plan for today</T>
      </View>
    </View>
  );
}
export function GoodMorning() {
  const nav = useNav(); const { st, today } = useStore(); const ins = useSafeAreaInsets(); const { height } = useWindowDimensions();
  const items = [{ t: '7:00', n: '2-min skin routine', s: 'Video · 0:25', img: IMG.cleanse, id: 'skinam', go: () => nav.replace('SkinRoutine', { questId: 'skinam' }, 'modal') }, { t: '7:30', n: 'Overnight oats', s: 'Made last night', img: IMG.oatsJar, id: '', go: () => nav.replace('MealType', { label: 'Breakfast', text: 'oats, berries, yogurt' }, 'push') }, { t: '8:15', n: 'Neck reset', s: '4 moves · 2 min', img: IMG.neckStretch, id: 'neck', go: () => nav.replace('NeckReset', { questId: 'neck' }, 'modal') }];
  return (
    <View style={{ flex: 1, backgroundColor: C.bg }}>
      <Image source={IMG.sunriseRoom} style={{ width: '100%', height: height * 0.4 }} resizeMode="cover" />
      <LinearGradient colors={['rgba(5,9,10,0)', C.bg]} style={{ position: 'absolute', left: 0, right: 0, top: height * 0.2, height: height * 0.2 + 2 }} />
      <View style={{ position: 'absolute', top: ins.top + 10, left: 20 }}><Pill text={`ALARM STOPPED · ${nowTime()}`} icon="clock" color={C.limeText} bg={C.lime} border={C.lime} /></View>
      <ScrollView style={{ marginTop: -60 }} contentContainerStyle={{ paddingHorizontal: 20, paddingBottom: ins.bottom + 30 }}>
        <T v="label">FROM LOOKS AI</T>
        <T v="h1" style={{ marginTop: 4 }}>Good morning{st.name ? `, ${st.name}` : ''}</T>
        <T v="body" style={{ marginTop: 4 }}>Here are your 3 wins.</T>
        <View style={{ gap: 10, marginTop: 14 }}>
          {items.map(it => (
            <Press key={it.n} onPress={it.go} accessibilityLabel={it.n}>
              <Row style={styles.cardRow} gap={12}>
                <Image source={it.img} style={{ width: 60, height: 60, borderRadius: 12 }} />
                <View style={{ flex: 1 }}><Text style={{ color: C.lime, fontWeight: '800' }}>{it.t}</Text><Text style={{ color: '#fff', fontSize: 17, fontWeight: '700' }}>{it.n}</Text><T v="small">{it.s}</T></View>
                <CheckDot on={!!it.id && today.done.includes(it.id)} size={28} />
              </Row>
            </Press>
          ))}
        </View>
        <Card style={{ marginTop: 12, borderColor: 'rgba(206,246,104,0.35)' }}><Text style={{ color: '#fff', fontSize: 18, fontWeight: '700' }}>“{QUOTES[0]}”</Text></Card>
        <Btn title="Start my morning" onPress={() => nav.pop()} style={{ marginTop: 16 }} />
      </ScrollView>
    </View>
  );
}

/* ---------- Plan and billing (mock) ---------- */
export function PlanBilling() {
  const nav = useNav(); const { st, set } = useStore();
  const start = st.trialStart ? parseKey(st.trialStart) : new Date();
  const day = Math.min(7, Math.floor((Date.now() - start.getTime()) / 86400000) + 1);
  const trial = st.plan === 'trial';
  return (
    <Screen scroll>
      <NavBar title="Plan and billing" onBack={nav.pop} />
      <Card style={{ borderColor: 'rgba(206,246,104,0.35)' }}>
        <Row style={{ justifyContent: 'space-between' }}>
          <View><T v="h2" style={{ fontSize: 22 }}>{st.plan === 'free' ? 'Looks AI Free' : 'Looks AI Plus'}</T><T v="small">{trial ? `${st.planPick === 'yearly' ? 'Yearly' : 'Monthly'} · free trial` : st.plan === 'free' ? 'Quests, streak and photos' : st.plan}</T></View>
          {trial ? <Pill text={`Day ${day} of 7`} icon="timer" iconColor={C.lime} /> : null}
        </Row>
        {trial ? <>
          <Row gap={6} style={{ marginTop: 14 }}>{Array.from({ length: 7 }, (_, i) => <View key={i} style={{ flex: 1, height: 4, borderRadius: 2, backgroundColor: i < day ? C.lime : 'rgba(255,255,255,0.15)' }} />)}</Row>
          <Row style={{ justifyContent: 'space-between', marginTop: 10 }}><T v="small">Started {fmtShort(start)}</T><Text style={{ color: '#fff', fontWeight: '700' }}>{st.planPick === 'yearly' ? '$39.99' : '$9.99'} on {fmtShort(addDays(start, 7))}</Text></Row>
        </> : null}
        {st.plan === 'free' ? <Btn title="See Looks AI Plus" small onPress={() => nav.push('Paywall', {}, 'modal')} style={{ marginTop: 14 }} /> : null}
      </Card>
      {trial ? <Card style={{ marginTop: 12, paddingVertical: 2 }}>
        <Row style={{ paddingVertical: 12 }} gap={12}><IconTile name="bell" color={C.teal} size={34} /><Text style={{ color: '#fff', fontSize: 16, flex: 1 }}>Remind me before I pay</Text><Toggle on={st.remindBeforePay} onChange={v => set({ remindBeforePay: v })} label="Remind me before I pay" /></Row>
        <Row style={{ paddingVertical: 12, justifyContent: 'space-between' }} gap={12}><IconTile name="cal" color={C.sky} size={34} /><Text style={{ color: '#fff', fontSize: 16, flex: 1 }}>Reminder date</Text><T v="small" style={{ fontSize: 14 }}>{fmtShort(addDays(start, 5))}</T></Row>
      </Card> : null}
      {st.plan !== 'free' ? <>
        <T v="over" style={{ marginTop: 18, marginBottom: 8 }}>CHANGE PLAN</T>
        <Row gap={10}>
          {(['yearly', 'monthly'] as const).map(p => (
            <Press key={p} onPress={() => set({ planPick: p })} style={{ flex: 1 }} accessibilityLabel={p}>
              <Row style={[styles.cardRow, { borderColor: st.planPick === p ? C.lime : C.border, borderWidth: st.planPick === p ? 2 : 1 }]}>
                <View style={{ flex: 1 }}><Text style={{ color: '#fff', fontWeight: '800', fontSize: 16, textTransform: 'capitalize' } as any}>{p}</Text><T v="small">{p === 'yearly' ? '$39.99 a year' : '$9.99 a month'}</T></View>
                <CheckDot on={st.planPick === p} size={24} />
              </Row>
            </Press>
          ))}
        </Row>
      </> : null}
      <Card style={{ marginTop: 12, paddingVertical: 2 }}>
        <ListRow icon="retry" iconColor={C.lime} title="Restore purchases" onPress={() => nav.push('Restored')} />
        <ListRow icon="list" iconColor={C.violet} title="Payment history" sub="No payments in this preview build" last />
      </Card>
      {trial ? <Btn title="Cancel free trial" kind="danger" onPress={() => nav.push('CancelTrial')} style={{ marginTop: 16 }} /> : null}
      <Row style={{ justifyContent: 'center', marginTop: 12 }} gap={6}><Icon name="info" size={13} color={C.text3} /><T v="small">Billing would run through your phone's app store. This build takes no payments.</T></Row>
    </Screen>
  );
}
export function CancelTrial() {
  const nav = useNav(); const { st, set } = useStore();
  const [why, setWhy] = useState('');
  const ends = addDays(st.trialStart ? parseKey(st.trialStart) : new Date(), 7);
  const lose: [IconName, string, string][] = [['flame', `Your ${liveStreak(st)}-day streak`, C.coral], ['fork', 'Meal ideas and logging', C.lime], ['book', 'All 2-min lessons', C.teal], ['bars', 'Your weekly report', C.violet]];
  return (
    <Screen scroll footer={<>
      <Btn title="Keep my plan" onPress={nav.pop} />
      <Btn title="Cancel trial" kind="ghost" onPress={() => { set({ plan: 'free' }); nav.pop(); }} style={{ marginTop: 4 }} />
    </>}>
      <NavBar onBack={nav.pop} close />
      <T v="h1">Before you go</T>
      <T v="body" style={{ marginTop: 8 }}>You keep full access until {fmtShort(ends)}, and nothing is charged.</T>
      <Card style={{ marginTop: 16 }}>
        <T v="over" style={{ marginBottom: 6 }}>YOU WOULD LOSE</T>
        {lose.map(([ic, t, col]) => <Row key={t} gap={12} style={{ paddingVertical: 8 }}><IconTile name={ic} color={col} size={34} /><Text style={{ color: '#fff', fontSize: 16 }}>{t}</Text></Row>)}
      </Card>
      <T v="over" style={{ marginTop: 18, marginBottom: 8 }}>WHY ARE YOU LEAVING?</T>
      <Row gap={8} style={{ flexWrap: 'wrap' }}>
        {['Too expensive', 'Not using it', 'No results yet', 'Something else'].map(t => <Press key={t} onPress={() => setWhy(t)} accessibilityLabel={t}><Pill text={t} bg={why === t ? C.lime : 'rgba(255,255,255,0.08)'} color={why === t ? C.limeText : '#fff'} border={why === t ? C.lime : C.border} style={{ height: 38 }} /></Press>)}
      </Row>
      {why === 'Not using it' || why === 'No results yet' ? (
        <FadeUp><Row style={[styles.cardRow, { marginTop: 14 }]} gap={12}><IconTile name="bulb" color={C.amber} /><View style={{ flex: 1 }}><T v="h3" style={{ fontSize: 16 }}>Busy week?</T><T v="small">Switch to a light week instead. 3 quests a day, streak paused.</T></View></Row></FadeUp>
      ) : null}
    </Screen>
  );
}
export function Restored() {
  const nav = useNav(); const { st } = useStore();
  return (
    <Screen footer={<Btn title="Done" onPress={nav.pop} />}>
      <NavBar onBack={nav.pop} close />
      <View style={{ flex: 1, alignItems: 'center', justifyContent: 'center' }}>
        <View style={{ width: 100, height: 100, borderRadius: 50, backgroundColor: C.limeDim, alignItems: 'center', justifyContent: 'center' }}><Icon name="retry" size={44} color={C.lime} /></View>
        <T v="h1" center style={{ marginTop: 20 }}>{st.plan === 'free' ? 'Nothing to restore' : 'Purchases restored'}</T>
        <T v="body" center style={{ marginTop: 8 }}>{st.plan === 'free' ? 'This preview build has no real purchases, so there is nothing to bring back.' : 'Your Looks AI Plus access is active on this phone.'}</T>
      </View>
    </Screen>
  );
}
export function PaymentFailed() {
  const nav = useNav();
  return (
    <Screen footer={<><Btn title="Update payment" onPress={nav.pop} /><Btn title="Not now" kind="ghost" onPress={nav.pop} style={{ marginTop: 4 }} /></>}>
      <NavBar onBack={nav.pop} close />
      <View style={{ flex: 1, alignItems: 'center', justifyContent: 'center' }}>
        <View style={{ width: 104, height: 104, borderRadius: 52, backgroundColor: 'rgba(247,185,85,0.15)', borderWidth: 1, borderColor: 'rgba(247,185,85,0.4)', alignItems: 'center', justifyContent: 'center' }}>
          <View style={{ width: 60, height: 60, borderRadius: 30, backgroundColor: C.amber, alignItems: 'center', justifyContent: 'center' }}><Icon name="alert" size={30} color={C.bg} /></View>
        </View>
        <T v="h1" center style={{ marginTop: 20 }}>Your payment didn't go through</T>
        <T v="body" center style={{ marginTop: 8 }}>Your app store couldn't charge you. Nothing was taken, and you keep full access while you sort it out.</T>
        <Card style={{ alignSelf: 'stretch', marginTop: 18 }}>
          {['Your streak and XP are safe', 'Quests, lessons and photos still work'].map(t => <Row key={t} gap={10} style={{ paddingVertical: 6 }}><CheckDot on size={22} ring={false} /><Text style={{ color: '#fff', fontSize: 15 }}>{t}</Text></Row>)}
        </Card>
        <T v="small" center style={{ marginTop: 10 }}>Preview of the screen people see when a renewal fails.</T>
      </View>
    </Screen>
  );
}
export function Offline() {
  const nav = useNav();
  const p = useRef(new Animated.Value(0)).current;
  useEffect(() => { if (isReduced()) return; const l = Animated.loop(Animated.sequence([Animated.timing(p, { toValue: 1, duration: 1100, useNativeDriver: native }), Animated.timing(p, { toValue: 0, duration: 1100, useNativeDriver: native })])); l.start(); return () => l.stop(); }, []);
  return (
    <Screen footer={<Btn title="Retry" kind="secondary" onPress={nav.pop} />}>
      <NavBar onBack={nav.pop} />
      <View style={{ flex: 1, alignItems: 'center', justifyContent: 'center' }}>
        <Animated.View style={{ width: 110, height: 110, borderRadius: 55, backgroundColor: 'rgba(255,255,255,0.08)', borderWidth: 1, borderColor: C.borderHi, alignItems: 'center', justifyContent: 'center', transform: [{ scale: p.interpolate({ inputRange: [0, 1], outputRange: [1, 1.06] }) }] }}><Icon name="wifioff" size={46} color={C.text2} /></Animated.View>
        <T v="h1" center style={{ marginTop: 22 }}>You're offline</T>
        <T v="body" center style={{ marginTop: 8 }}>Good news: Looks AI works without internet. Everything lives on your phone.</T>
        <Card style={{ alignSelf: 'stretch', marginTop: 18, paddingVertical: 4 }}>
          {[['Quests and your streak', true], ['Meals and lessons', true], ['Photos and your progress', true]].map(([t, ok], i) => <Row key={String(t)} gap={10} style={{ paddingVertical: 10 }}><FadeUp delay={300 + i * 200} dy={0}><CheckDot on={!!ok} size={24} ring={false} /></FadeUp><Text style={{ color: '#fff', fontSize: 15 }}>{t as string}</Text></Row>)}
        </Card>
      </View>
    </Screen>
  );
}
export function PhotoTipsView() {
  const nav = useNav();
  return (
    <Screen scroll>
      <NavBar title="Photo tips" onBack={nav.pop} />
      {[['Face a window', 'Soft daylight, no flash', IMG.tipWindow], ['Phone at eye level', 'Arm straight out', IMG.tipEye], ['Plain background', 'Hair off your face', IMG.tipPlain], ['No light behind you', 'It hides your features', IMG.tipBack]].map(([t, s, img]) => (
        <Row key={t as string} style={[styles.cardRow, { marginBottom: 10 }]} gap={12}><Image source={img as any} style={{ width: 70, height: 84, borderRadius: 12 }} /><View style={{ flex: 1 }}><T v="h3">{t as string}</T><T v="small">{s as string}</T></View></Row>
      ))}
    </Screen>
  );
}

/* ---------- All screens (tap-through index) ---------- */
export const GALLERY: { section: string; items: [string, string, any?, string?][] }[] = [
  { section: '1 Sign up', items: [['Splash', 'Splash'], ['Welcome', 'Welcome'], ['About you', 'About'], ['Your body', 'Body'], ['What brings you', 'Goals'], ['Which looks', 'Areas'], ['Tap what looks like you', 'Features'], ['Muscle groups', 'Muscles'], ['Your week', 'Week'], ['Daily goal', 'DailyGoal']] },
  { section: '2 Photo and plan', items: [['How it works', 'HowItWorks'], ['Photo tips', 'PhotoTips'], ['Front photo camera', 'Camera', { purpose: 'onboarding' }, 'modal'], ['Photo check · retake', 'PhotoRetake'], ['Camera is off', 'CameraOffDemo'], ['Building your plan', 'Building'], ['Plan ready', 'Ready'], ['Here’s your first week', 'FirstWeek'], ['First quest: water', 'FirstQuest'], ['Day 1 streak', 'Streak'], ['Morning tip', 'MorningTip'], ['Plan saved', 'Saved'], ['Your first 3 wins', 'FirstWins'], ['Your plan (6 weeks)', 'PlanWeeks']] },
  { section: '3 Face scan', items: [['Face scan', 'FaceScan', {}, 'fade'], ['Your best version', 'BestVersion'], ['Compare', 'Compare', { example: true }]] },
  { section: '4 Paywall (mock)', items: [['Paywall', 'Paywall', {}, 'modal'], ['Free trial', 'FreeTrial'], ['Trial started', 'TrialStarted'], ['Plan and billing', 'PlanBilling'], ['Cancel trial', 'CancelTrial'], ['Purchases restored', 'Restored'], ['Payment failed', 'PaymentFailed']] },
  { section: '5 Today', items: [['Today', 'Main', { tab: 'today' }, 'fade'], ['Stand tall', 'StandTall', {}, 'modal'], ['Skin routine step', 'SkinRoutine', {}, 'modal'], ['Neck reset reps', 'NeckReset', {}, 'modal'], ['Water', 'Water'], ['All done for today', 'AllDone', {}, 'fade'], ['Sunday check-in', 'CheckIn', {}, 'modal']] },
  { section: '6 Meals', items: [['Meals', 'Main', { tab: 'meals' }, 'fade'], ['Snap a meal', 'Camera', { purpose: 'meal' }, 'modal'], ['Type what you ate', 'MealType', { text: '2 eggs, toast and butter, latte' }], ['Quick log', 'QuickLog', {}, 'modal']] },
  { section: '7 Progress', items: [['Progress', 'Main', { tab: 'progress' }, 'fade'], ['Sunday photo with ghost', 'Camera', { purpose: 'sunday' }, 'modal'], ['Adding up your week', 'WeekAdding', {}, 'fade'], ['Weekly report', 'WeekReport']] },
  { section: '8 Learn', items: [['Learn', 'Main', { tab: 'learn' }, 'fade'], ['Lesson player', 'Lesson', { id: 'cleanse' }, 'modal'], ['Skin, routine by type', 'SkinType', { type: 'combo' }]] },
  { section: '9 Profile and settings', items: [['Profile', 'Profile'], ['Settings', 'Settings'], ['Notifications', 'Notifications'], ['Morning alarm settings', 'AlarmSettings'], ['Alarm', 'AlarmPreview', {}, 'fade'], ['Good morning', 'GoodMorning', {}, 'fade']] },
  { section: '10 Errors', items: [['Offline', 'Offline'], ['Camera is off', 'CameraOffDemo']] },
];
export function Gallery() {
  const nav = useNav();
  return (
    <Screen scroll>
      <NavBar title="All screens" onBack={nav.pop} />
      <T v="body" style={{ marginBottom: 14 }}>Open any screen. Your progress is real and saved, so finishing a quest here counts.</T>
      {GALLERY.map(g => (
        <View key={g.section} style={{ marginBottom: 16 }}>
          <T v="over" style={{ marginBottom: 8 }}>{g.section.toUpperCase()}</T>
          <Card style={{ paddingVertical: 2 }}>
            {g.items.map(([t, name, params, mode], i) => <ListRow key={t + i} title={t} onPress={() => nav.push(name, params ?? {}, (mode as any) ?? 'push')} last={i === g.items.length - 1} />)}
          </Card>
        </View>
      ))}
    </Screen>
  );
}

const styles = StyleSheet.create({
  cardRow: { backgroundColor: C.card, borderRadius: R.lg, borderWidth: 1, borderColor: C.border, paddingHorizontal: 14, paddingVertical: 12 },
});
