import React, { useEffect, useRef, useState } from 'react';
import { Animated, Easing, Image, Pressable, ScrollView, StyleSheet, Text, TextInput, View, useWindowDimensions } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { C, R, font, native } from '../theme';
import { useNav } from '../nav';
import { useStore } from '../store';
import { AREAS, DAILY_GOALS, DAYS, DAY_PRESETS, FACE_SHAPES, GOALS, HAIR_TYPES, IMG, MUSCLES, SKIN_TYPES } from '../data';
import { Btn, CheckDot, FadeUp, Icon, IconName, LogoMark, Press, Row, Screen, Segmented, StepBar, T, Toggle, haptic, isReduced, FILL } from '../ui';

export const STEPS = 9;
export const ONB = ['About', 'Body', 'Goals', 'Areas', 'Features', 'Muscles', 'Week', 'DailyGoal', 'HowItWorks', 'PhotoTips', 'Camera', 'DayOne', 'Building', 'Ready', 'FirstWeek', 'FirstQuest', 'Streak', 'MorningTip', 'Saved', 'Paywall'];
export function useNext() {
  const nav = useNav();
  return (params?: any) => {
    if (nav.route.params?.edit) { nav.pop(); return; }
    const i = ONB.indexOf(nav.route.name);
    const next = ONB[i + 1];
    if (next) nav.push(next, params);
  };
}

export function Title({ over, title, sub, style }: { over?: string; title: string; sub?: string; style?: any }) {
  return (
    <FadeUp style={[{ marginBottom: 18 }, style]}>
      {over ? <T v="label" style={{ marginBottom: 8 }}>{over}</T> : null}
      <T v="h1">{title}</T>
      {sub ? <T v="body" style={{ marginTop: 8 }}>{sub}</T> : null}
    </FadeUp>
  );
}

/* ---------- Splash: logo pops in, name slides up ---------- */
export function Splash() {
  const nav = useNav();
  const { st } = useStore();
  const a = useRef(new Animated.Value(0)).current;
  const b = useRef(new Animated.Value(0)).current;
  useEffect(() => {
    Animated.sequence([
      Animated.spring(a, { toValue: 1, useNativeDriver: native, speed: 8, bounciness: 12 }),
      Animated.timing(b, { toValue: 1, duration: 420, easing: Easing.out(Easing.cubic), useNativeDriver: native }),
    ]).start();
    const t = setTimeout(() => nav.reset(st.onboarded ? 'Main' : 'Welcome'), isReduced() ? 600 : 1700);
    return () => clearTimeout(t);
  }, []);
  return (
    <View style={{ flex: 1, backgroundColor: C.bg, alignItems: 'center', justifyContent: 'center' }}>
      <Animated.View style={{ opacity: a, transform: [{ scale: a.interpolate({ inputRange: [0, 1], outputRange: [0.5, 1] }) }] }}>
        <LogoMark size={112} />
      </Animated.View>
      <Animated.Text style={{ color: '#fff', fontSize: 40, fontWeight: '800', letterSpacing: -1, marginTop: 22, opacity: b, transform: [{ translateY: b.interpolate({ inputRange: [0, 1], outputRange: [18, 0] }) }] }}>Looks AI</Animated.Text>
    </View>
  );
}

/* ---------- Welcome: photo drifts, headline rises ---------- */
export function Welcome() {
  const nav = useNav();
  const { st } = useStore();
  const { height, width } = useWindowDimensions();
  const ins = useSafeAreaInsets();
  const kb = useRef(new Animated.Value(0)).current;
  const glow = useRef(new Animated.Value(0)).current;
  useEffect(() => {
    if (isReduced()) return;
    const l = Animated.loop(Animated.sequence([
      Animated.timing(kb, { toValue: 1, duration: 6000, easing: Easing.inOut(Easing.quad), useNativeDriver: native }),
      Animated.timing(kb, { toValue: 0, duration: 6000, easing: Easing.inOut(Easing.quad), useNativeDriver: native }),
    ]));
    const g = Animated.loop(Animated.sequence([
      Animated.timing(glow, { toValue: 1, duration: 1000, useNativeDriver: false }),
      Animated.timing(glow, { toValue: 0, duration: 1000, useNativeDriver: false }),
    ]));
    l.start(); g.start(); return () => { l.stop(); g.stop(); };
  }, []);
  const photoH = Math.min(height * 0.72, width * 1.23);
  return (
    <View style={{ flex: 1, backgroundColor: C.bg }}>
      <Animated.Image source={st.tips === 'women' ? IMG.welcomeW : IMG.welcomeM} resizeMode="cover"
        style={{ position: 'absolute', top: 0, left: 0, width, height: photoH, transform: [{ scale: kb.interpolate({ inputRange: [0, 1], outputRange: [1, 1.07] }) }] }} />
      <LinearGradient colors={['rgba(5,9,10,0.55)', 'rgba(5,9,10,0)']} style={{ position: 'absolute', top: 0, left: 0, right: 0, height: 140 }} />
      <LinearGradient colors={['rgba(5,9,10,0)', 'rgba(5,9,10,0.85)', C.bg]} locations={[0, 0.45, 0.75]} style={{ position: 'absolute', left: 0, right: 0, top: photoH * 0.5, height: photoH * 0.5 + 40 }} />
      <Row style={{ position: 'absolute', top: ins.top + 14, left: 22 }}>
        <LogoMark size={40} />
        <Text style={{ color: '#fff', fontSize: 22, fontWeight: '800', letterSpacing: -0.4 }}>Looks AI</Text>
      </Row>
      <View style={{ flex: 1, justifyContent: 'flex-end', paddingHorizontal: 22, paddingBottom: Math.max(ins.bottom, 14) + 4 }}>
        <FadeUp delay={150}><View style={{ backgroundColor: C.lime, alignSelf: 'flex-start', borderRadius: R.pill, paddingHorizontal: 12, paddingVertical: 6 }}><Text style={{ color: C.limeText, fontWeight: '800', fontSize: 12 }}>NO FACE SCORES. EVER.</Text></View></FadeUp>
        <FadeUp delay={300}><Text style={[font.h1, { fontSize: 40, lineHeight: 44, marginTop: 14 }]}>Small habits.{'\n'}A real glow-up.</Text></FadeUp>
        <FadeUp delay={500}><T v="body" style={{ marginTop: 12, fontSize: 17, lineHeight: 24 }}>Sleep, skin, food, posture and confidence. A few minutes a day, planned around your week.</T></FadeUp>
        <FadeUp delay={700} style={{ marginTop: 24 }}>
          <Animated.View style={{ borderRadius: R.pill, shadowColor: C.lime, shadowOpacity: glow.interpolate({ inputRange: [0, 1], outputRange: [0, 0.6] }) as any, shadowRadius: 18, shadowOffset: { width: 0, height: 0 } }}>
            <Btn title="Get started" onPress={() => nav.push('About')} />
          </Animated.View>
        </FadeUp>
        <Row style={{ justifyContent: 'center', marginTop: 14 }} gap={6}>
          <Icon name="lock" size={14} color={C.text3} />
          <T v="small">No account needed. Saved on this phone only.</T>
        </Row>
      </View>
    </View>
  );
}

/* ---------- Step 1: About you ---------- */
export function About() {
  const nav = useNav(); const next = useNext();
  const { st, set } = useStore();
  const [name, setName] = useState(st.name);
  const [year, setYear] = useState(String(st.birthYear));
  const [focus, setFocus] = useState<'name' | 'year' | null>(null);
  const y = parseInt(year, 10);
  const ok = name.trim().length > 0 && y > 1930 && y <= new Date().getFullYear() - 13;
  const field = (label: string, val: string, onChange: (v: string) => void, k: 'name' | 'year', kb: any) => (
    <View style={[styles.field, focus === k && { borderColor: C.lime }]}>
      <Text style={{ color: C.text3, fontSize: 13 }}>{label}</Text>
      <TextInput value={val} onChangeText={onChange} onFocus={() => setFocus(k)} onBlur={() => setFocus(null)} keyboardType={kb} maxLength={k === 'year' ? 4 : 24}
        placeholder={k === 'name' ? 'Your first name' : '2001'} placeholderTextColor={C.text3} selectionColor={C.lime}
        style={{ color: '#fff', fontSize: 22, fontWeight: '700', paddingVertical: 4, outlineStyle: 'none' } as any} accessibilityLabel={label} />
    </View>
  );
  return (
    <Screen scroll footer={<>
      <Btn title="Continue" disabled={!ok} onPress={() => { set({ name: name.trim(), birthYear: y }); next(); }} />
      <Row style={{ justifyContent: 'center', marginTop: 12 }} gap={6}><Icon name="lock" size={13} color={C.text3} /><T v="small">Saved on this phone only</T></Row>
    </>}>
      <StepBar step={1} total={STEPS} onBack={nav.pop} />
      <Title over={`STEP 1 OF ${STEPS}`} title="About you" sub="So your plan fits you. You can change this later in Settings." />
      {field('First name', name, setName, 'name', 'default')}
      <View style={{ height: 12 }} />
      {field('Birth year', year, v => setYear(v.replace(/[^0-9]/g, '')), 'year', 'number-pad')}
      {year.length === 4 && !ok && name.trim() ? <T v="small" style={{ color: C.coral, marginTop: 8 }}>Looks AI is for people 13 and older.</T> : null}
      <T v="over" style={{ marginTop: 26, marginBottom: 10 }}>SHOW ME TIPS FOR</T>
      <Segmented options={[{ v: 'men', label: 'Men' }, { v: 'women', label: 'Women' }]} value={st.tips} onChange={v => set({ tips: v as any })} />
      <T v="small" style={{ marginTop: 10, lineHeight: 18 }}>Changes the lessons, photos and food amounts. Everything else stays the same.</T>
    </Screen>
  );
}

/* ---------- Step 2: Your body ---------- */
export function Body() {
  const nav = useNav(); const next = useNext();
  const { st, set } = useStore();
  const imp = st.units === 'imperial';
  const h = st.heightCm, w = st.weightKg;
  const totalIn = Math.round(h / 2.54);
  const hTxt = imp ? `${Math.floor(totalIn / 12)}'${totalIn % 12}"` : String(h);
  const wTxt = imp ? String(Math.round(w * 2.2046)) : String(w);
  const ACT = ['Low', 'Some', 'Active', 'Very'];
  const ACT_SUB = ['Low: mostly sitting, little exercise.', 'Some: you walk or train 1 to 2 days a week.', 'Active: you train or walk a lot, 3 to 4 days a week.', 'Very: hard training 5 or more days a week.'];
  const Box = ({ icon, label, val, unit, onM, onP }: { icon: IconName; label: string; val: string; unit: string; onM: () => void; onP: () => void }) => (
    <View style={[styles.cardPad, { flex: 1 }]}>
      <Row gap={6}><Icon name={icon} size={16} color={C.lime} /><T v="small" style={{ color: C.text2 }}>{label}</T></Row>
      <Row gap={4} style={{ alignItems: 'flex-end', marginVertical: 10 }}>
        <Text style={{ color: '#fff', fontSize: 44, fontWeight: '800', letterSpacing: -1 }}>{val}</Text>
        <Text style={{ color: C.text2, fontSize: 18, marginBottom: 8 }}>{unit}</Text>
      </Row>
      <Row style={{ justifyContent: 'space-between' }}>
        <Press onPress={onM} style={styles.pm} accessibilityLabel={`Less ${label}`}><Icon name="minus" size={18} /></Press>
        <Press onPress={onP} style={styles.pm} accessibilityLabel={`More ${label}`}><Icon name="plus" size={18} /></Press>
      </Row>
    </View>
  );
  return (
    <Screen scroll footer={<>
      <Btn title="Continue" onPress={() => { set({ bodySkipped: false }); next(); }} />
      <Btn title="Skip for now" kind="ghost" onPress={() => { set({ bodySkipped: true }); next(); }} style={{ marginTop: 4 }} />
      <Row style={{ justifyContent: 'center' }} gap={6}><Icon name="info" size={13} color={C.text3} /><T v="small">General guidance, not medical advice</T></Row>
    </>}>
      <StepBar step={2} total={STEPS} onBack={nav.pop} />
      <Title over={`STEP 2 OF ${STEPS}`} title="Your body" sub="Sets your daily food and water targets. Skip it and we use a general guide." />
      <Segmented style={{ alignSelf: 'flex-end', width: 170, marginBottom: 14 }} options={[{ v: 'metric', label: 'cm · kg' }, { v: 'imperial', label: 'ft · lb' }]} value={st.units} onChange={v => set({ units: v as any })} />
      <Row gap={12}>
        <Box icon="stand" label="Height" val={hTxt} unit={imp ? '' : 'cm'} onM={() => set({ heightCm: Math.max(130, h - 1) })} onP={() => set({ heightCm: Math.min(220, h + 1) })} />
        <Box icon="bolt" label="Weight" val={wTxt} unit={imp ? 'lb' : 'kg'} onM={() => set({ weightKg: Math.max(35, w - 1) })} onP={() => set({ weightKg: Math.min(200, w + 1) })} />
      </Row>
      <T v="over" style={{ marginTop: 24, marginBottom: 10 }}>HOW ACTIVE ARE YOU?</T>
      <Segmented options={ACT.map((l, i) => ({ v: i, label: l }))} value={st.activity} onChange={v => set({ activity: v })} />
      <T v="small" style={{ marginTop: 10 }}>{ACT_SUB[st.activity]}</T>
    </Screen>
  );
}

/* ---------- photo tile used by goals and looks areas ---------- */
export function PhotoTile({ img, title, sub, on, onPress, icon, height = 150 }: { img: any; title: string; sub?: string; on: boolean; onPress: () => void; icon?: IconName; height?: number }) {
  const pop = useRef(new Animated.Value(1)).current;
  const press = () => {
    if (!isReduced()) Animated.sequence([
      Animated.timing(pop, { toValue: 0.95, duration: 90, useNativeDriver: native }),
      Animated.spring(pop, { toValue: 1, useNativeDriver: native, speed: 14, bounciness: 14 }),
    ]).start();
    haptic(); onPress();
  };
  return (
    <Pressable onPress={press} style={{ flex: 1 }} accessibilityRole="checkbox" accessibilityState={{ checked: on }} accessibilityLabel={title}>
      <Animated.View style={[styles.tile, { height, borderColor: on ? C.lime : 'transparent', transform: [{ scale: pop }] }]}>
        <Image source={img} style={FILL as any} resizeMode="cover" />
        <LinearGradient colors={['rgba(0,0,0,0)', 'rgba(5,9,10,0.92)']} locations={[0.35, 1]} style={StyleSheet.absoluteFill} />
        {icon ? <View style={styles.tileIcon}><Icon name={icon} size={18} color="#fff" /></View> : null}
        <View style={{ position: 'absolute', top: 10, right: 10 }}><CheckDot on={on} size={28} /></View>
        <View style={{ position: 'absolute', left: 12, right: 10, bottom: 10 }}>
          <Text style={{ color: '#fff', fontSize: 16, fontWeight: '800', lineHeight: 19 }} numberOfLines={2}>{title}</Text>
          {sub ? <Text style={{ color: 'rgba(255,255,255,0.75)', fontSize: 12, marginTop: 2 }} numberOfLines={1}>{sub}</Text> : null}
        </View>
      </Animated.View>
    </Pressable>
  );
}

function Grid<T>({ items, render }: { items: T[]; render: (t: T, i: number) => React.ReactNode }) {
  const rows: T[][] = [];
  for (let i = 0; i < items.length; i += 2) rows.push(items.slice(i, i + 2));
  return <View style={{ gap: 12 }}>{rows.map((r, ri) => <Row key={ri} gap={12} style={{ alignItems: 'stretch' }}>{r.map((t, i) => <View key={i} style={{ flex: 1 }}>{render(t, ri * 2 + i)}</View>)}{r.length === 1 ? <View style={{ flex: 1 }} /> : null}</Row>)}</View>;
}

/* ---------- Step 3: What brings you ---------- */
export function Goals() {
  const nav = useNav(); const next = useNext();
  const { st, set } = useStore();
  const tog = (id: string) => set(s => ({ goals: s.goals.includes(id) ? s.goals.filter(g => g !== id) : [...s.goals, id] }));
  return (
    <Screen scroll footer={<Btn title={st.goals.length ? `Continue · ${st.goals.length} picked` : 'Continue'} disabled={!st.goals.length} onPress={() => next()} />}>
      <StepBar step={3} total={STEPS} onBack={nav.pop} />
      <Title over={`STEP 3 OF ${STEPS}`} title="What brings you to Looks AI?" sub="Pick all that fit. We start with 3 small wins and add more as they stick." />
      <Grid items={GOALS} render={(g, i) => <FadeUp delay={i * 60}><PhotoTile img={g.img} title={g.title} icon={g.icon as IconName} on={st.goals.includes(g.id)} onPress={() => tog(g.id)} /></FadeUp>} />
    </Screen>
  );
}

/* ---------- Step 4: Which looks ---------- */
export function Areas() {
  const nav = useNav(); const next = useNext();
  const { st, set } = useStore();
  const [warn, setWarn] = useState(false);
  const tog = (id: string) => {
    if (!st.areas.includes(id) && st.areas.length >= 4) { setWarn(true); haptic('medium'); return; }
    setWarn(false);
    set(s => ({ areas: s.areas.includes(id) ? s.areas.filter(g => g !== id) : [...s.areas, id] }));
  };
  return (
    <Screen scroll footer={<Btn title={st.areas.length ? `Continue · ${st.areas.length} picked` : 'Continue'} disabled={!st.areas.length} onPress={() => next()} />}>
      <StepBar step={4} total={STEPS} onBack={nav.pop} />
      <Title over={`STEP 4 OF ${STEPS}`} title="Which looks do you want to work on?" sub="Pick up to 4. Your plan and your Glow-up start here." />
      {warn ? <T v="small" style={{ color: C.amber, marginBottom: 10 }}>You can pick up to 4. Tap one to swap it out.</T> : null}
      <Grid items={AREAS} render={(g, i) => <FadeUp delay={i * 60}><PhotoTile img={g.img} title={g.title} sub={g.sub} on={st.areas.includes(g.id)} onPress={() => tog(g.id)} height={140} /></FadeUp>} />
    </Screen>
  );
}

/* ---------- Step 5: Tap what looks like you ---------- */
function PickRow({ title, items, value, onPick }: { title: string; items: { id: string; title: string; img: any }[]; value: string; onPick: (id: string) => void }) {
  return (
    <View style={{ marginBottom: 18 }}>
      <T v="h3" style={{ marginBottom: 10 }}>{title}</T>
      <Row gap={8}>
        {items.map(it => <PickChip key={it.id} it={it} on={value === it.id} onPress={() => onPick(it.id)} />)}
      </Row>
    </View>
  );
}
function PickChip({ it, on, onPress }: { it: { id: string; title: string; img: any }; on: boolean; onPress: () => void }) {
  const b = useRef(new Animated.Value(1)).current;
  return (
    <Pressable style={{ flex: 1 }} accessibilityRole="radio" accessibilityState={{ selected: on }} accessibilityLabel={it.title}
      onPress={() => { haptic(); if (!isReduced()) Animated.sequence([Animated.timing(b, { toValue: 0.9, duration: 80, useNativeDriver: native }), Animated.spring(b, { toValue: 1, speed: 12, bounciness: 16, useNativeDriver: native })]).start(); onPress(); }}>
      <Animated.View style={{ height: 104, borderRadius: 18, backgroundColor: '#141B1B', borderWidth: 2, borderColor: on ? C.lime : 'transparent', alignItems: 'center', justifyContent: 'center', transform: [{ scale: b }] }}>
        <Image source={it.img} style={{ width: 52, height: 60, borderRadius: 10 }} resizeMode="contain" />
        <Text style={{ color: on ? C.lime : '#fff', fontWeight: '700', fontSize: 14, marginTop: 6 }}>{it.title}</Text>
        {on ? <View style={{ position: 'absolute', top: -6, right: -6 }}><CheckDot on size={24} ring={false} /></View> : null}
      </Animated.View>
    </Pressable>
  );
}
export function Features() {
  const nav = useNav(); const next = useNext();
  const { st, set } = useStore();
  const ok = st.skin && st.hair && st.face;
  return (
    <Screen scroll footer={<>
      <Row style={{ justifyContent: 'center', marginBottom: 12 }} gap={6}><Icon name="lock" size={13} color={C.text3} /><T v="small">Only you pick these. Never guessed from a photo.</T></Row>
      <Btn title="Continue" disabled={!ok} onPress={() => next()} />
    </>}>
      <StepBar step={5} total={STEPS} onBack={nav.pop} />
      <Title over={`STEP 5 OF ${STEPS}`} title="Tap what looks like you" />
      <PickRow title="Your skin" items={SKIN_TYPES} value={st.skin} onPick={v => set({ skin: v })} />
      <PickRow title="Your hair" items={HAIR_TYPES} value={st.hair} onPick={v => set({ hair: v })} />
      <PickRow title="Your face shape" items={FACE_SHAPES} value={st.face} onPick={v => set({ face: v })} />
    </Screen>
  );
}

/* ---------- Step 6: Muscles ---------- */
export function Muscles() {
  const nav = useNav(); const next = useNext();
  const { st, set } = useStore();
  const tog = (id: string) => set(s => ({ muscles: s.muscles.includes(id) ? s.muscles.filter(g => g !== id) : [...s.muscles, id] }));
  return (
    <Screen scroll footer={<>
      <Btn title={st.muscles.length ? `Continue · ${st.muscles.length} picked` : 'Continue'} onPress={() => next()} />
      <Btn title="Skip, no training for me" kind="ghost" onPress={() => { set({ muscles: [] }); next(); }} style={{ marginTop: 4 }} />
    </>}>
      <StepBar step={6} total={STEPS} onBack={nav.pop} />
      <Title over={`STEP 6 OF ${STEPS}`} title="Which muscles do you want to build?" sub="Pick any. We add short workouts for them. Skip if training isn't for you." />
      <Grid items={MUSCLES} render={(m) => {
        const on = st.muscles.includes(m.id);
        return (
          <Press onPress={() => tog(m.id)} accessibilityLabel={m.title} scale={0.97}>
            <View style={[styles.cardPad, { borderColor: on ? C.lime : C.border, borderWidth: on ? 2 : 1, height: 120 }]}>
              <Row style={{ justifyContent: 'space-between' }}>
                <View style={{ width: 40, height: 40, borderRadius: 12, backgroundColor: on ? C.limeDim : 'rgba(255,255,255,0.08)', alignItems: 'center', justifyContent: 'center' }}><Icon name={m.icon as IconName} size={20} color={on ? C.lime : C.text2} /></View>
                <CheckDot on={on} size={26} />
              </Row>
              <Text style={{ color: '#fff', fontSize: 17, fontWeight: '700', marginTop: 12 }}>{m.title}</Text>
              <Text style={{ color: C.text3, fontSize: 13, marginTop: 2 }}>{m.sub}</Text>
            </View>
          </Press>
        );
      }} />
      <T v="over" style={{ marginTop: 22, marginBottom: 10 }}>WHERE DO YOU TRAIN?</T>
      <Segmented options={[{ v: 'home', label: 'At home' }, { v: 'gym', label: 'At a gym' }]} value={st.trainAt} onChange={v => set({ trainAt: v as any })} />
    </Screen>
  );
}

/* ---------- Step 7: Your week ---------- */
const tagIcon = (t: string): IconName => (t.startsWith('Work') ? 'clock' : t.startsWith('Gym') ? 'bolt' : t === 'Free' ? 'sun' : t.startsWith('Shift') ? 'moon' : 'list');
export function Week() {
  const nav = useNav(); const next = useNext();
  const { st, set } = useStore();
  const todayIdx = (new Date().getDay() + 6) % 7;
  const cycle = (i: number) => set(s => { const w = [...s.week]; w[i] = (w[i] + 1) % DAY_PRESETS.length; return { week: w }; });
  return (
    <Screen scroll footer={<Btn title="Continue" onPress={() => next()} />}>
      <StepBar step={7} total={STEPS} onBack={nav.pop} />
      <Title over={`STEP 7 OF ${STEPS}`} title="What does your week look like?" sub="We fit quests around your days, so busy days get a lighter plan. Tap a day to change it." />
      <View style={[styles.card, { paddingVertical: 4 }]}>
        {DAYS.map((d, i) => (
          <Press key={d} onPress={() => cycle(i)} accessibilityLabel={`${d}: ${DAY_PRESETS[st.week[i]].join(', ')}. Tap to change`} scale={0.985}>
            <Row style={{ paddingVertical: 10, borderBottomWidth: i < 6 ? StyleSheet.hairlineWidth : 0, borderBottomColor: C.border }}>
              <View style={{ width: 48, height: 48, borderRadius: 12, backgroundColor: i === todayIdx ? C.lime : 'rgba(206,246,104,0.12)', alignItems: 'center', justifyContent: 'center' }}>
                <Text style={{ color: i === todayIdx ? C.limeText : C.lime, fontWeight: '800' }}>{d}</Text>
              </View>
              <Row gap={6} style={{ flex: 1, flexWrap: 'wrap' }}>
                {DAY_PRESETS[st.week[i]].map(t => (
                  <Row key={t} gap={5} style={{ borderWidth: 1, borderColor: C.borderHi, borderRadius: R.pill, paddingHorizontal: 10, height: 32 }}>
                    <Icon name={tagIcon(t)} size={13} color={C.text2} /><Text style={{ color: '#fff', fontSize: 14 }}>{t}</Text>
                  </Row>
                ))}
              </Row>
              <Icon name="chevron" size={16} color={C.text3} />
            </Row>
          </Press>
        ))}
      </View>
      <Row style={[styles.card, { marginTop: 14, justifyContent: 'space-between' }]}>
        <View style={{ flex: 1 }}><T v="h3">My weeks change a lot</T><T v="small">Shifts, rotations or on-call</T></View>
        <Toggle on={st.weekChanges} onChange={v => set({ weekChanges: v })} label="My weeks change a lot" />
      </Row>
    </Screen>
  );
}

/* ---------- Step 8: Daily goal ---------- */
export function DailyGoal() {
  const nav = useNav(); const next = useNext();
  const { st, set } = useStore();
  return (
    <Screen scroll footer={<Btn title="I'm in" onPress={() => next()} />}>
      <StepBar step={8} total={STEPS} onBack={nav.pop} />
      <Title over={`STEP 8 OF ${STEPS}`} title="Pick a daily goal" sub="Commit to your goal, not to the app. Every quest takes 3 minutes or less." />
      <View style={{ gap: 12 }}>
        {DAILY_GOALS.map((g, i) => {
          const on = st.dailyMin === g.min;
          return (
            <FadeUp key={g.min} delay={i * 70}>
              <Press onPress={() => set({ dailyMin: g.min })} accessibilityLabel={`${g.title}, ${g.sub}`}>
                <Row style={[styles.card, { borderColor: on ? C.lime : C.border, borderWidth: on ? 2 : 1, paddingVertical: 18 }]} gap={14}>
                  <Row gap={3} style={{ alignItems: 'flex-end', height: 22 }}>
                    {[1, 2, 3, 4].map(b => <View key={b} style={{ width: 4, height: 6 + b * 4, borderRadius: 2, backgroundColor: b <= g.bars ? (on ? C.lime : '#fff') : 'rgba(255,255,255,0.2)' }} />)}
                  </Row>
                  <View style={{ flex: 1 }}>
                    <Text style={{ color: '#fff', fontSize: 20, fontWeight: '800' }}>{g.title}</Text>
                    <Text style={{ color: C.text3, fontSize: 14 }}>{g.sub}</Text>
                  </View>
                  {g.badge ? <View style={{ backgroundColor: C.lime, borderRadius: R.pill, paddingHorizontal: 10, paddingVertical: 4 }}><Text style={{ color: C.limeText, fontSize: 12, fontWeight: '800' }}>{g.badge}</Text></View> : null}
                  <CheckDot on={on} size={26} />
                </Row>
              </Press>
            </FadeUp>
          );
        })}
      </View>
    </Screen>
  );
}

const styles = StyleSheet.create({
  field: { backgroundColor: 'rgba(255,255,255,0.06)', borderRadius: R.lg, borderWidth: 1.5, borderColor: C.border, paddingHorizontal: 18, paddingVertical: 12 },
  cardPad: { backgroundColor: C.card, borderRadius: R.lg, borderWidth: 1, borderColor: C.border, padding: 16 },
  card: { backgroundColor: C.card, borderRadius: R.lg, borderWidth: 1, borderColor: C.border, paddingHorizontal: 16, paddingVertical: 12 },
  pm: { width: 44, height: 44, borderRadius: 22, backgroundColor: 'rgba(255,255,255,0.08)', borderWidth: 1, borderColor: C.border, alignItems: 'center', justifyContent: 'center' },
  tile: { borderRadius: 20, overflow: 'hidden', borderWidth: 2.5, backgroundColor: '#111' },
  tileIcon: { position: 'absolute', top: 10, left: 10, width: 36, height: 36, borderRadius: 18, backgroundColor: 'rgba(0,0,0,0.45)', alignItems: 'center', justifyContent: 'center' },
});
