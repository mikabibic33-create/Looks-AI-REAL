import React, { useEffect, useRef, useState } from 'react';
import { Animated, Easing, Image, Platform, StyleSheet, Text, View, useWindowDimensions } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { C, R, font, native } from '../theme';
import { useNav } from '../nav';
import { useStore } from '../store';
import { IMG, LESSONS, NECK_CUES, NECK_MOVES, QUESTS, SKIN_STEPS, STAND_CUES } from '../data';
import { Btn, Card, Confetti, FadeUp, Icon, Pill, Press, Ring, Row, RoundBtn, T, Tag, XPFloat, haptic, isReduced, useTween } from '../ui';
import { WaterGlass } from './Onboarding2';

/** Counts down while running; calls onEnd once at zero. */
function useCountdown(secs: number, running: boolean, key: any, onEnd: () => void) {
  const [left, setLeft] = useState(secs);
  const end = useRef(onEnd); end.current = onEnd;
  useEffect(() => { setLeft(secs); }, [key, secs]);
  useEffect(() => {
    if (!running) return;
    const t = setInterval(() => setLeft(l => {
      if (l <= 1) { clearInterval(t); setTimeout(() => end.current(), 0); return 0; }
      return l - 1;
    }), 1000);
    return () => clearInterval(t);
  }, [running, key]);
  return left;
}
const mmss = (s: number) => `${Math.floor(s / 60)}:${String(s % 60).padStart(2, '0')}`;

function Segments({ n, i, p }: { n: number; i: number; p: number }) {
  return (
    <Row gap={6} style={{ marginTop: 14 }}>
      {Array.from({ length: n }, (_, k) => (
        <View key={k} style={{ flex: 1, height: 4, borderRadius: 2, backgroundColor: 'rgba(255,255,255,0.25)', overflow: 'hidden' }}>
          <View style={{ width: `${k < i ? 100 : k === i ? p * 100 : 0}%`, height: 4, backgroundColor: k < i ? C.lime : '#fff' }} />
        </View>
      ))}
    </Row>
  );
}

function useFinishQuest(questId?: string) {
  const nav = useNav();
  const { completeQuest, today } = useStore();
  return () => {
    if (!questId) { nav.pop(); return; }
    const r = today.done.includes(questId) ? { all: false } : completeQuest(questId);
    haptic('success');
    if (r.all) nav.replace('AllDone', {}, 'fade'); else nav.pop();
  };
}

/* ---------- Stand tall (1 min, 4 cues) ---------- */
export function StandTall({ params }: { params: { questId?: string } }) {
  const nav = useNav(); const ins = useSafeAreaInsets(); const { height } = useWindowDimensions();
  const [i, setI] = useState(0); const [run, setRun] = useState(true); const [xp, setXp] = useState(0);
  const per = 15;
  const left = useCountdown(per, run, i, () => { if (i < STAND_CUES.length - 1) { haptic(); setI(i + 1); } else setRun(false); });
  const finish = useFinishQuest(params?.questId);
  const total = STAND_CUES.length * per; const remaining = (STAND_CUES.length - 1 - i) * per + left;
  const cue = STAND_CUES[i];
  return (
    <View style={{ flex: 1, backgroundColor: C.bg }}>
      <Image source={IMG.standTall} style={[StyleSheet.absoluteFill as any, { height: height * 0.72 }]} resizeMode="cover" />
      <LinearGradient colors={['rgba(5,9,10,0.6)', 'rgba(5,9,10,0)', 'rgba(5,9,10,0.75)', C.bg]} locations={[0, 0.2, 0.5, 0.72]} style={StyleSheet.absoluteFill} />
      <View style={{ paddingTop: ins.top + 8, paddingHorizontal: 20 }}>
        <Row style={{ justifyContent: 'space-between' }}><Tag text="STAND TALL · 1 MIN" /><RoundBtn icon="close" onPress={nav.pop} label="Close" bg="rgba(0,0,0,0.35)" /></Row>
        <Segments n={STAND_CUES.length} i={i} p={1 - left / per} />
      </View>
      <View style={{ flex: 1, justifyContent: 'flex-end', paddingHorizontal: 20, paddingBottom: Math.max(ins.bottom, 14) + 8 }}>
        <FadeUp key={i} dy={12}>
          <T v="label">CUE {i + 1} OF {STAND_CUES.length}</T>
          <Text style={[font.h1, { fontSize: 34, marginTop: 6 }]}>{cue.title}</Text>
          <T v="body" style={{ marginTop: 6, fontSize: 17 }}>{cue.body}</T>
        </FadeUp>
        <Row style={{ justifyContent: 'center', marginVertical: 22 }} gap={28}>
          <RoundBtn icon="prev" onPress={() => i > 0 && setI(i - 1)} label="Previous cue" size={52} bg="rgba(0,0,0,0.35)" />
          <Ring value={1 - remaining / total} size={130} stroke={10} duration={900}>
            <Text style={{ color: '#fff', fontSize: 34, fontWeight: '800' }}>{mmss(remaining)}</Text><Text style={{ color: C.text3 }}>left</Text>
          </Ring>
          <RoundBtn icon="next" onPress={() => i < STAND_CUES.length - 1 && setI(i + 1)} label="Next cue" size={52} bg="rgba(0,0,0,0.35)" />
        </Row>
        <Row gap={12}>
          <Btn title={run ? 'Pause' : remaining === 0 ? 'Again' : 'Resume'} kind="secondary" onPress={() => { if (remaining === 0) { setI(0); setRun(true); } else setRun(r => !r); }} style={{ flex: 1 }} />
          <Btn title="Done  +10 XP" onPress={() => { setXp(1); setTimeout(finish, 650); }} style={{ flex: 1 }} />
        </Row>
      </View>
      <XPFloat trigger={xp} />
    </View>
  );
}

/* ---------- Neck reset (routine reps) ---------- */
export function NeckReset({ params }: { params: { questId?: string } }) {
  const nav = useNav(); const ins = useSafeAreaInsets(); const { height } = useWindowDimensions();
  const [i, setI] = useState(0); const [holds, setHolds] = useState(0); const [run, setRun] = useState(true);
  const move = NECK_MOVES[i];
  useEffect(() => {
    if (!run) return;
    const t = setInterval(() => setHolds(h => {
      if (h + 1 >= move.holds) { clearInterval(t); haptic(); setTimeout(() => { if (i < NECK_MOVES.length - 1) { setI(i + 1); setHolds(0); } else setRun(false); }, 600); return move.holds; }
      haptic(); return h + 1;
    }), 3500);
    return () => clearInterval(t);
  }, [run, i]);
  const finish = useFinishQuest(params?.questId);
  return (
    <View style={{ flex: 1, backgroundColor: C.bg }}>
      <Image source={IMG.neckStretch} style={[StyleSheet.absoluteFill as any, { height: height * 0.62 }]} resizeMode="cover" />
      <LinearGradient colors={['rgba(5,9,10,0.5)', 'rgba(5,9,10,0)', 'rgba(5,9,10,0.85)', C.bg]} locations={[0, 0.2, 0.45, 0.62]} style={StyleSheet.absoluteFill} />
      <View style={{ paddingTop: ins.top + 8, paddingHorizontal: 20 }}>
        <Row style={{ justifyContent: 'space-between' }}><Tag text="NECK RESET · 2 MIN" /><RoundBtn icon="close" onPress={nav.pop} label="Close" bg="rgba(0,0,0,0.35)" /></Row>
        <Segments n={NECK_MOVES.length} i={i} p={holds / move.holds} />
      </View>
      <View style={{ flex: 1, justifyContent: 'flex-end', paddingHorizontal: 20, paddingBottom: Math.max(ins.bottom, 14) + 8 }}>
        <Row style={{ backgroundColor: 'rgba(20,26,26,0.8)', borderRadius: R.pill, borderWidth: 1, borderColor: C.border, paddingHorizontal: 14, paddingVertical: 10, marginBottom: 16 }} gap={10}>
          <Icon name="spark" size={18} color={C.teal} /><Text style={{ color: '#fff', fontSize: 15, flex: 1 }}>“{NECK_CUES[(i + holds) % NECK_CUES.length]}”</Text>
        </Row>
        <FadeUp key={i} dy={12}>
          <T v="label">MOVE {i + 1} OF {NECK_MOVES.length}</T>
          <Text style={[font.h1, { fontSize: 34, marginTop: 6 }]}>{move.title}</Text>
          <T v="body" style={{ marginTop: 6, fontSize: 17 }}>{move.body}</T>
        </FadeUp>
        <Row style={{ justifyContent: 'center', marginVertical: 20 }} gap={28}>
          <RoundBtn icon="prev" onPress={() => { if (i > 0) { setI(i - 1); setHolds(0); } }} label="Previous move" size={52} bg="rgba(0,0,0,0.35)" />
          <Ring value={holds / move.holds} size={130} stroke={10} duration={500}>
            <Text style={{ color: '#fff', fontSize: 40, fontWeight: '800' }}>{holds}</Text><Text style={{ color: C.text3 }}>of {move.holds} holds</Text>
          </Ring>
          <RoundBtn icon="next" onPress={() => { if (i < NECK_MOVES.length - 1) { setI(i + 1); setHolds(0); } }} label="Next move" size={52} bg="rgba(0,0,0,0.35)" />
        </Row>
        <Row gap={12}>
          <Btn title={run ? 'Pause' : 'Resume'} kind="secondary" onPress={() => setRun(r => !r)} style={{ flex: 1 }} />
          {i < NECK_MOVES.length - 1 ? <Btn title="Next move" onPress={() => { setI(i + 1); setHolds(0); setRun(true); }} style={{ flex: 1 }} /> : <Btn title="Done  +10 XP" onPress={finish} style={{ flex: 1 }} />}
        </Row>
      </View>
    </View>
  );
}

/* ---------- Skin routine (4 steps with timers) ---------- */
export function SkinRoutine({ params }: { params: { questId?: string } }) {
  const nav = useNav(); const ins = useSafeAreaInsets(); const { height } = useWindowDimensions();
  const [i, setI] = useState(0); const [run, setRun] = useState(true);
  const step = SKIN_STEPS[i];
  const left = useCountdown(step.secs, run, i, () => setRun(false));
  const finish = useFinishQuest(params?.questId);
  const next = () => { haptic(); if (i < SKIN_STEPS.length - 1) { setI(i + 1); setRun(true); } else finish(); };
  return (
    <View style={{ flex: 1, backgroundColor: C.bg }}>
      <FadeUp key={`img${i}`} dy={0} duration={500} style={StyleSheet.absoluteFill as any}>
        <Image source={step.img} style={{ width: '100%', height: height * 0.75 }} resizeMode="cover" />
      </FadeUp>
      <LinearGradient colors={['rgba(5,9,10,0.55)', 'rgba(5,9,10,0)', 'rgba(5,9,10,0.85)', C.bg]} locations={[0, 0.25, 0.55, 0.75]} style={StyleSheet.absoluteFill} />
      <View style={{ paddingTop: ins.top + 8, paddingHorizontal: 22 }}>
        <Row style={{ justifyContent: 'space-between', alignItems: 'flex-start' }}>
          <View>
            <T v="label">STEP</T>
            <Text style={{ color: '#fff', fontSize: 86, fontWeight: '900', letterSpacing: -4, lineHeight: 90 }}>{String(i + 1).padStart(2, '0')}</Text>
            <Text style={{ color: C.text2, fontSize: 18 }}>of {String(SKIN_STEPS.length).padStart(2, '0')}</Text>
          </View>
          <RoundBtn icon="close" onPress={nav.pop} label="Close" bg="rgba(0,0,0,0.35)" />
        </Row>
      </View>
      <View style={{ flex: 1, justifyContent: 'flex-end', paddingHorizontal: 22, paddingBottom: Math.max(ins.bottom, 14) + 8 }}>
        <Row gap={8} style={{ marginBottom: 16 }}>
          {SKIN_STEPS.map((s, k) => (
            <View key={s.title} style={{ flex: 1 }}>
              <View style={{ height: 3, borderRadius: 2, backgroundColor: k <= i ? C.lime : 'rgba(255,255,255,0.3)' }} />
              <Text style={{ color: k === i ? '#fff' : C.text3, fontSize: 12, fontWeight: k === i ? '800' : '500', marginTop: 6 }}>{s.title}</Text>
            </View>
          ))}
        </Row>
        <FadeUp key={i} dy={12}>
          <Text style={{ color: '#fff', fontSize: 46, fontStyle: 'italic', fontFamily: Platform.select({ ios: 'Georgia', android: 'serif', default: 'Georgia, serif' }) }}>{step.title}</Text>
          <T v="body" style={{ marginTop: 6, fontSize: 17 }}>{step.body}</T>
        </FadeUp>
        <Row style={{ marginTop: 18, backgroundColor: 'rgba(20,26,26,0.85)', borderRadius: R.lg, borderWidth: 1, borderColor: C.border, padding: 12 }} gap={14}>
          <Ring value={1 - left / step.secs} size={52} stroke={6} duration={900} />
          <View style={{ flex: 1 }}><Text style={{ color: '#fff', fontSize: 22, fontWeight: '800' }}>{mmss(left)}</Text><T v="small">{step.timer}</T></View>
          <Btn title={i < SKIN_STEPS.length - 1 ? 'Next' : 'Done +10 XP'} icon={i < SKIN_STEPS.length - 1 ? 'next' : 'check'} small onPress={next} style={{ paddingHorizontal: 18 }} />
        </Row>
      </View>
    </View>
  );
}

/* ---------- Lesson player ---------- */
export function Lesson({ params }: { params: { id: string; questId?: string } }) {
  const nav = useNav(); const ins = useSafeAreaInsets();
  const { st, set, addXP, completeQuest, today } = useStore();
  const lesson = LESSONS.find(l => l.id === params.id) ?? LESSONS[0];
  const [i, setI] = useState(0); const [run, setRun] = useState(true); const [liked, setLiked] = useState(false); const [saved, setSaved] = useState(false);
  const [xp, setXp] = useState(0);
  const step = lesson.steps[i];
  const left = useCountdown(step.secs, run, i, () => { if (i < lesson.steps.length - 1) setI(i + 1); else setRun(false); });
  const kb = useRef(new Animated.Value(0)).current;
  useEffect(() => {
    if (isReduced()) return;
    const l = Animated.loop(Animated.sequence([Animated.timing(kb, { toValue: 1, duration: 7000, easing: Easing.inOut(Easing.quad), useNativeDriver: native }), Animated.timing(kb, { toValue: 0, duration: 7000, easing: Easing.inOut(Easing.quad), useNativeDriver: native })]));
    l.start(); return () => l.stop();
  }, []);
  const watched = () => {
    if (!st.lessonsDone.includes(lesson.id)) { set(s => ({ lessonsDone: [...s.lessonsDone, lesson.id] })); addXP(10); }
    if (params.questId && !today.done.includes(params.questId)) { const r = completeQuest(params.questId); if (r.all) { nav.replace('AllDone', {}, 'fade'); return; } }
    setXp(1); haptic('success'); setTimeout(() => nav.pop(), 700);
  };
  const nextLesson = LESSONS[(LESSONS.indexOf(lesson) + 1) % LESSONS.length];
  return (
    <View style={{ flex: 1, backgroundColor: '#000' }}>
      <Animated.Image source={lesson.img} resizeMode="cover" style={[StyleSheet.absoluteFill as any, { transform: [{ scale: kb.interpolate({ inputRange: [0, 1], outputRange: [1.02, 1.12] }) }, { translateX: kb.interpolate({ inputRange: [0, 1], outputRange: [0, -14] }) }] }]} />
      <LinearGradient colors={['rgba(0,0,0,0.55)', 'rgba(0,0,0,0)', 'rgba(5,9,10,0.75)', 'rgba(5,9,10,0.97)']} locations={[0, 0.2, 0.55, 0.85]} style={StyleSheet.absoluteFill} />
      <View style={{ paddingTop: ins.top + 8, paddingHorizontal: 20 }}>
        <Row gap={6}>{lesson.steps.map((_, k) => <View key={k} style={{ flex: 1, height: 4, borderRadius: 2, backgroundColor: 'rgba(255,255,255,0.3)', overflow: 'hidden' }}><View style={{ height: 4, width: `${k < i ? 100 : k === i ? (1 - left / step.secs) * 100 : 0}%`, backgroundColor: C.lime }} /></View>)}</Row>
        <Row style={{ justifyContent: 'space-between', marginTop: 14 }}>
          <Text style={{ color: '#fff', fontWeight: '800', fontSize: 16 }}>Looks AI <Text style={{ color: C.text2, fontWeight: '500' }}>· Learn</Text></Text>
          <RoundBtn icon="close" onPress={nav.pop} label="Close" bg="rgba(0,0,0,0.35)" />
        </Row>
      </View>
      <View style={{ position: 'absolute', right: 16, top: '42%', gap: 14 }}>
        <RoundBtn icon="heart" onPress={() => setLiked(v => !v)} label="Like" bg={liked ? C.coral : 'rgba(0,0,0,0.35)'} />
        <RoundBtn icon="book" onPress={() => setSaved(v => !v)} label="Save" bg={saved ? C.teal : 'rgba(0,0,0,0.35)'} />
      </View>
      <View style={{ flex: 1, justifyContent: 'flex-end', paddingHorizontal: 20, paddingBottom: Math.max(ins.bottom, 14) + 8 }}>
        <FadeUp key={i} dy={10}>
          <Tag text={`STEP ${i + 1} OF ${lesson.steps.length}`} />
          <Text style={[font.h1, { fontSize: 34, marginTop: 12 }]}>{step.title}</Text>
          <T v="body" style={{ marginTop: 6, fontSize: 17, color: 'rgba(255,255,255,0.85)' }}>{step.body}</T>
        </FadeUp>
        <Row gap={10} style={{ marginTop: 14 }}>
          <Press onPress={() => setRun(r => !r)} accessibilityLabel={run ? 'Pause' : 'Play'}><Pill text={run ? `${step.secs} sec` : 'Paused'} icon={run ? 'pause' : 'play'} bg="rgba(0,0,0,0.35)" /></Press>
        </Row>
        <View style={{ marginTop: 14 }}>
          <View style={{ height: 4, borderRadius: 2, backgroundColor: 'rgba(255,255,255,0.25)' }}>
            <View style={{ height: 4, borderRadius: 2, width: `${(1 - left / step.secs) * 100}%`, backgroundColor: C.lime }} />
          </View>
          <Row style={{ justifyContent: 'space-between', marginTop: 6 }}><T v="small">{mmss(step.secs - left)}</T><T v="small">{mmss(step.secs)}</T></Row>
        </View>
        <Btn title={st.lessonsDone.includes(lesson.id) ? 'Watched · done' : 'Mark as watched · +10 XP'} onPress={watched} style={{ marginTop: 12 }} />
        <Press onPress={() => nav.replace('Lesson', { id: nextLesson.id }, 'fade')} accessibilityLabel={`Next: ${nextLesson.title}`}>
          <Row style={{ justifyContent: 'space-between', marginTop: 12 }}>
            <T v="small">Captions on</T>
            <Row gap={4}><T v="small" style={{ color: C.text2 }}>Next: {nextLesson.title}</T><Icon name="chevron" size={13} color={C.text2} /></Row>
          </Row>
        </Press>
      </View>
      <XPFloat trigger={xp} />
    </View>
  );
}

/* ---------- Water tracker ---------- */
export function Water() {
  const nav = useNav();
  const { today, addWater } = useStore();
  const ins = useSafeAreaInsets();
  const [xp, setXp] = useState(0);
  const level = useTween(Math.min(1, today.water / 2000), 900);
  const glasses = Math.round(today.water / 250);
  return (
    <View style={{ flex: 1, backgroundColor: C.bg, paddingTop: ins.top + 8, paddingHorizontal: 22, paddingBottom: Math.max(ins.bottom, 14) + 8 }}>
      <Row style={{ height: 48 }}><RoundBtn icon="back" onPress={nav.pop} label="Back" /></Row>
      <View style={{ flex: 1, alignItems: 'center', justifyContent: 'center' }}>
        <T v="label">BODY · 1 MIN</T>
        <T v="h1" center style={{ marginTop: 6 }}>Drink 2 litres of water</T>
        <T v="body" center style={{ marginTop: 6 }}>{(today.water / 1000).toFixed(2)} of 2 litres · {glasses} glass{glasses === 1 ? '' : 'es'}</T>
        <View style={{ marginTop: 20 }}><WaterGlass level={level} width={180} /></View>
        <Row gap={6} style={{ marginTop: 16, flexWrap: 'wrap', justifyContent: 'center' }}>
          {Array.from({ length: 8 }, (_, k) => <View key={k} style={{ width: 22, height: 22, borderRadius: 6, backgroundColor: k < glasses ? C.teal : 'rgba(255,255,255,0.1)' }} />)}
        </Row>
      </View>
      <Btn title="I drank a glass (250 ml)" icon="glass" onPress={() => { const before = today.water; addWater(250); haptic('success'); if (before < 2000 && before + 250 >= 2000) setXp(x => x + 1); }} />
      <Btn title="Done" kind="ghost" onPress={nav.pop} style={{ marginTop: 4 }} />
      <XPFloat trigger={xp} />
    </View>
  );
}

/* ---------- All done for today ---------- */
export function AllDone() {
  const nav = useNav();
  const { st, today } = useStore();
  const ins = useSafeAreaInsets(); const { height } = useWindowDimensions();
  const tomorrow = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][new Date().getDay() % 7];
  useEffect(() => { haptic('success'); }, []);
  return (
    <View style={{ flex: 1, backgroundColor: C.bg }}>
      <Image source={IMG.park} style={{ position: 'absolute', top: 0, left: 0, right: 0, height: height * 0.45, width: '100%' }} resizeMode="cover" />
      <LinearGradient colors={['rgba(5,9,10,0.3)', 'rgba(5,9,10,0)', C.bg]} locations={[0, 0.4, 1]} style={{ position: 'absolute', top: 0, left: 0, right: 0, height: height * 0.46 }} />
      <Row style={{ paddingTop: ins.top + 8, paddingHorizontal: 20, justifyContent: 'space-between' }}><RoundBtn icon="close" onPress={() => nav.pop()} label="Close" bg="rgba(0,0,0,0.35)" /></Row>
      <View style={{ flex: 1, justifyContent: 'flex-end', paddingHorizontal: 22, paddingBottom: Math.max(ins.bottom, 14) + 8 }}>
        <View style={{ alignItems: 'center' }}>
          <View style={{ backgroundColor: 'rgba(5,9,10,0.6)', borderRadius: 100 }}>
            <Ring value={1} size={150} stroke={13} duration={1400}>
              <Text style={{ color: '#fff', fontSize: 44, fontWeight: '800' }}>{today.done.length}/{QUESTS.length}</Text><Text style={{ color: C.text3 }}>done</Text>
            </Ring>
          </View>
          <FadeUp delay={600}><T v="h1" center style={{ marginTop: 18 }}>All done for today</T></FadeUp>
          <FadeUp delay={750}><T v="body" center style={{ marginTop: 6 }}>Go enjoy your evening{st.name ? `, ${st.name}` : ''}.</T></FadeUp>
        </View>
        <FadeUp delay={900}>
          <Row gap={10} style={{ marginTop: 20 }}>
            <Card style={{ flex: 1 }}><Row gap={6}><Icon name="bolt" size={15} color={C.lime} /><T v="small">XP today</T></Row><Text style={{ color: '#fff', fontSize: 30, fontWeight: '800', marginTop: 4 }}>+{today.done.length * 10}</Text></Card>
            <Card style={{ flex: 1 }}><Row gap={6}><Icon name="flame" size={15} color={C.amber} /><T v="small">Day streak</T></Row><Text style={{ color: '#fff', fontSize: 30, fontWeight: '800', marginTop: 4 }}>{st.streak}</Text></Card>
          </Row>
          <Card style={{ marginTop: 10 }}>
            <T v="over">TOMORROW · {tomorrow.toUpperCase()}</T>
            {[['clock', st.alarm.on ? `Wake up at ${st.alarm.h}:${String(st.alarm.m).padStart(2, '0')}` : 'Lights out by 11 tonight'], ['fork', 'Overnight oats at 7:30'], ['stand', 'Stand tall, 1 min']].map(([ic, t]) => (
              <Row key={t} gap={10} style={{ marginTop: 10 }}><Icon name={ic as any} size={18} color={C.lime} /><Text style={{ color: '#fff', fontSize: 16 }}>{t}</Text></Row>
            ))}
          </Card>
        </FadeUp>
        <Btn title="Done" onPress={() => nav.pop()} style={{ marginTop: 14 }} />
      </View>
      <Confetti count={34} />
    </View>
  );
}
