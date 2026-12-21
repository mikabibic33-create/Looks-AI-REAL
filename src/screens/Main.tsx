import React, { useEffect, useRef, useState } from 'react';
import { Animated, Easing, Image, ScrollView, StyleSheet, Text, View, useWindowDimensions } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { C, R, font, native } from '../theme';
import { useNav } from '../nav';
import { WD, MONTHS, addDays, dayKey, fmtShort, levelFor, liveStreak, parseKey, useStore, weekStart } from '../store';
import { GOALS, IMG, LESSONS, QUESTS, QUOTES, WORK_ON, AREAS, Quest, photoSrc } from '../data';
import { Bar, Btn, Card, CheckDot, FadeUp, Glow, Icon, IconName, IconTile, Pill, Press, Ring, Row, RoundBtn, Segmented, T, XPFloat, haptic, isReduced, useTween, FILL } from '../ui';
import { FaceSlider } from './Onboarding2';

/* ---------- tabs ---------- */
const TABS: { id: string; label: string; icon: IconName }[] = [
  { id: 'today', label: 'Today', icon: 'home' },
  { id: 'meals', label: 'Meals', icon: 'bowl' },
  { id: 'learn', label: 'Learn', icon: 'book' },
  { id: 'progress', label: 'Progress', icon: 'bars' },
];
export function MainTabs({ params }: { params: { tab?: string } }) {
  const [tab, setTab] = useState(params?.tab ?? 'today');
  const ins = useSafeAreaInsets();
  return (
    <View style={{ flex: 1, backgroundColor: C.bg }}>
      <View style={{ flex: 1 }}>
        {tab === 'today' && <Today />}
        {tab === 'meals' && <Meals />}
        {tab === 'learn' && <Learn />}
        {tab === 'progress' && <Progress />}
      </View>
      <View style={{ position: 'absolute', left: 16, right: 16, bottom: Math.max(ins.bottom, 10) + 4 }}>
        <Row style={{ backgroundColor: 'rgba(22,30,29,0.96)', borderRadius: 30, borderWidth: 1, borderColor: C.border, padding: 6 }} gap={4}>
          {TABS.map(t => {
            const on = t.id === tab;
            return (
              <Press key={t.id} onPress={() => setTab(t.id)} style={{ flex: 1 }} accessibilityLabel={t.label} scale={0.95}>
                <View style={{ height: 56, borderRadius: 24, alignItems: 'center', justifyContent: 'center', backgroundColor: on ? C.limeDim : 'transparent', gap: 3 }}>
                  <Icon name={t.icon} size={22} color={on ? C.lime : C.text2} />
                  <Text style={{ color: on ? C.lime : C.text2, fontSize: 11, fontWeight: '700' }}>{t.label}</Text>
                </View>
              </Press>
            );
          })}
        </Row>
      </View>
    </View>
  );
}

function TabScreen({ children }: { children: React.ReactNode }) {
  const ins = useSafeAreaInsets();
  return (
    <View style={{ flex: 1 }}>
      <Glow />
      <ScrollView contentContainerStyle={{ paddingTop: ins.top + 10, paddingHorizontal: 20, paddingBottom: ins.bottom + 120 }} showsVerticalScrollIndicator={false}>
        {children}
      </ScrollView>
    </View>
  );
}

export function Avatar({ size = 44, onPress }: { size?: number; onPress?: () => void }) {
  const { st } = useStore();
  const photo = st.photos[0];
  const inner = (
    <View style={{ width: size, height: size, borderRadius: size / 2, borderWidth: 2, borderColor: C.lime, overflow: 'hidden', backgroundColor: C.cardSolid, alignItems: 'center', justifyContent: 'center' }}>
      {photo ? <Image source={photoSrc(photo.uri)} style={{ width: size, height: size }} /> : <Text style={{ color: C.lime, fontWeight: '800', fontSize: size * 0.42 }}>{(st.name || 'L')[0].toUpperCase()}</Text>}
    </View>
  );
  return onPress ? <Press onPress={onPress} accessibilityLabel="Profile" scale={0.94}>{inner}</Press> : inner;
}

/* ---------- Today ---------- */
export function useQuestOpen() {
  const nav = useNav();
  const { today, completeQuest, uncompleteQuest } = useStore();
  return (q: Quest, onTick?: () => void) => {
    const done = today.done.includes(q.id);
    if (q.kind === 'tick') {
      if (done) { uncompleteQuest(q.id); return; }
      const r = completeQuest(q.id); haptic('success'); onTick?.();
      if (r.all) setTimeout(() => nav.push('AllDone', {}, 'fade'), 900);
      return;
    }
    if (q.kind === 'water') { nav.push('Water'); return; }
    if (q.kind === 'standtall') { nav.push('StandTall', { questId: q.id }, 'modal'); return; }
    if (q.kind === 'neck') { nav.push('NeckReset', { questId: q.id }, 'modal'); return; }
    if (q.kind === 'skin') { nav.push('SkinRoutine', { questId: q.id }, 'modal'); return; }
    if (q.kind === 'lesson') { nav.push('Lesson', { id: 'cleanse', questId: q.id }, 'modal'); return; }
  };
}

function QuestRow({ q, done, onPress, last }: { q: Quest; done: boolean; onPress: () => void; last?: boolean }) {
  const { today } = useStore();
  const sub = q.kind === 'water' ? `${(today.water / 1000).toFixed(2).replace(/0$/, '')} of 2 litres` : q.sub;
  return (
    <Press onPress={onPress} accessibilityLabel={`${q.title}${done ? ', done' : ''}`} scale={0.985}>
      <Row style={{ paddingVertical: 13, borderBottomWidth: last ? 0 : StyleSheet.hairlineWidth, borderBottomColor: C.border }} gap={14}>
        <CheckDot on={done} size={28} />
        <View style={{ flex: 1 }}>
          <Text style={{ color: done ? C.text3 : '#fff', fontSize: 16, fontWeight: '700', textDecorationLine: done ? 'line-through' : 'none' }}>{q.title}</Text>
          <Text style={{ color: C.text3, fontSize: 13, marginTop: 2 }} numberOfLines={1}>{sub}</Text>
        </View>
        <Text style={{ color: C.text3, fontSize: 13 }}>{q.mins} min</Text>
        <View style={{ backgroundColor: C.limeDim, borderRadius: R.pill, paddingHorizontal: 9, paddingVertical: 5, flexDirection: 'row', alignItems: 'center', gap: 3 }}>
          <Icon name="bolt" size={12} color={C.lime} /><Text style={{ color: C.lime, fontWeight: '800', fontSize: 12 }}>+{q.xp} XP</Text>
        </View>
      </Row>
    </Press>
  );
}

function PopNumber({ value, style }: { value: string; style: any }) {
  const a = useRef(new Animated.Value(1)).current;
  const first = useRef(true);
  useEffect(() => {
    if (first.current) { first.current = false; return; }
    if (isReduced()) return;
    a.setValue(0.6);
    Animated.spring(a, { toValue: 1, useNativeDriver: native, speed: 10, bounciness: 16 }).start();
  }, [value]);
  return <Animated.Text style={[style, { transform: [{ scale: a }] }]}>{value}</Animated.Text>;
}

export function Today() {
  const nav = useNav();
  const { st, today } = useStore();
  const open = useQuestOpen();
  const [xpT, setXpT] = useState(0);
  const now = new Date();
  const hr = now.getHours();
  const hello = hr < 12 ? 'Good morning' : hr < 18 ? 'Good afternoon' : 'Good evening';
  const done = today.done.filter(id => QUESTS.some(q => q.id === id)).length;
  const cats = (['Body', 'Skin', 'Confidence'] as const).map(c => {
    const qs = QUESTS.filter(q => q.cat === c); return { c, n: qs.filter(q => today.done.includes(q.id)).length, of: qs.length };
  });
  const goal = GOALS.find(g => g.id === st.goals[0]);
  const streak = liveStreak(st);
  const isSunday = now.getDay() === 0;
  const lastPhoto = st.photos[st.photos.length - 1];
  const photoDue = isSunday && (!lastPhoto || lastPhoto.date !== dayKey());
  const quote = QUOTES[now.getDate() % QUOTES.length];
  const nextLesson = LESSONS.find(l => !st.lessonsDone.includes(l.id)) ?? LESSONS[0];
  return (
    <TabScreen>
      <Row style={{ justifyContent: 'space-between', alignItems: 'flex-start' }}>
        <View style={{ flex: 1 }}>
          <T v="over">{WD[now.getDay()].toUpperCase()}, {MONTHS[now.getMonth()].toUpperCase()} {now.getDate()}</T>
          <Text style={[font.h1, { marginTop: 4 }]}>{hello}{st.name ? `, ${st.name}` : ''}</Text>
        </View>
        <Avatar onPress={() => nav.push('Profile')} />
      </Row>
      <Row gap={8} style={{ marginTop: 12, flexWrap: 'wrap' }}>
        {goal ? <Pill text={`Your goal: ${goal.title}`} icon={goal.icon as IconName} iconColor={C.text2} /> : null}
        <Pill text={`${streak} day`} icon="flame" color={C.lime} iconColor={C.lime} bg={C.limeDim} border="transparent" />
        <Pill text={`${st.freezes} freeze`} icon="snow" color={C.teal} iconColor={C.teal} bg={C.tealDim} border="transparent" />
      </Row>

      <Card style={{ marginTop: 16, padding: 18 }}>
        <Row gap={18}>
          <Ring value={done / QUESTS.length} size={112} stroke={11}>
            <PopNumber value={`${done}/${QUESTS.length}`} style={{ color: '#fff', fontSize: 30, fontWeight: '800', letterSpacing: -1 }} />
            <Text style={{ color: C.text3, fontSize: 12 }}>done</Text>
          </Ring>
          <View style={{ flex: 1, gap: 10 }}>
            <T v="h3">Today's plan</T>
            {cats.map((c, i) => (
              <View key={c.c}>
                <Row style={{ justifyContent: 'space-between', marginBottom: 5 }}><Text style={{ color: '#fff', fontSize: 14 }}>{c.c}</Text><Text style={{ color: C.text2, fontSize: 13 }}>{c.n}/{c.of}</Text></Row>
                <Bar value={c.n / c.of} color={[C.lime, C.teal, '#E4F7B0'][i]} />
              </View>
            ))}
          </View>
        </Row>
      </Card>

      {photoDue ? (
        <FadeUp>
          <Row style={[styles.cardRow, { marginTop: 12 }]} gap={12}>
            <IconTile name="cam" />
            <View style={{ flex: 1 }}><T v="h3" style={{ fontSize: 16 }}>Sunday photo is due</T><T v="small">Same spot, same light.</T></View>
            <Btn title="Take" small icon="cam" onPress={() => nav.push('Camera', { purpose: 'sunday' }, 'modal')} style={{ paddingHorizontal: 16 }} />
          </Row>
        </FadeUp>
      ) : null}

      <Row style={{ justifyContent: 'space-between', marginTop: 24, marginBottom: 10 }}>
        <T v="h2" style={{ fontSize: 22 }}>Quests</T>
        <T v="small" style={{ fontSize: 14 }}>{done * 10} of {QUESTS.length * 10} XP</T>
      </Row>
      <Card style={{ paddingVertical: 2 }}>
        {QUESTS.map((q, i) => <QuestRow key={q.id} q={q} done={today.done.includes(q.id)} onPress={() => open(q, () => setXpT(t => t + 1))} last={i === QUESTS.length - 1} />)}
      </Card>
      <Btn title="Quick log" kind="secondary" icon="plus" onPress={() => nav.push('QuickLog', {}, 'modal')} style={{ marginTop: 12 }} small />

      <Row style={{ justifyContent: 'space-between', marginTop: 26, marginBottom: 10 }}>
        <T v="h2" style={{ fontSize: 22 }}>Up next</T>
      </Row>
      <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={{ gap: 12, paddingRight: 20 }} style={{ marginHorizontal: -20, paddingLeft: 20 }}>
        <UpNext img={IMG.oatsJar} tag="BREAKFAST · 7:30" title="Overnight oats" sub="Log it when you eat" onPress={() => nav.push('MealType', { label: 'Breakfast' })} />
        <UpNext img={nextLesson.img} tag="2-MIN LESSON" title={nextLesson.title} sub={nextLesson.topic} onPress={() => nav.push('Lesson', { id: nextLesson.id }, 'modal')} />
        <UpNext img={IMG.bedroomDawn} tag="YOUR PLAN" title="Week 1 · Sleep and water" sub="See all 6 weeks" onPress={() => nav.push('PlanWeeks')} />
      </ScrollView>

      <Press onPress={() => nav.push('FirstWins')} accessibilityLabel="Your first 3 wins">
        <Row style={[styles.cardRow, { marginTop: 16, borderColor: 'rgba(61,217,193,0.45)' }]} gap={12}>
          <IconTile name="trophy" color={C.teal} />
          <View style={{ flex: 1 }}><T v="h3" style={{ fontSize: 16 }}>Your first 3 wins</T><T v="small">Sleep, skin and food first</T></View>
          <Icon name="chevron" size={16} color={C.text3} />
        </Row>
      </Press>

      <Card style={{ marginTop: 12, borderColor: 'rgba(206,246,104,0.3)' }}>
        <T v="label">QUOTE OF THE DAY</T>
        <Text style={{ color: '#fff', fontSize: 19, fontWeight: '700', marginTop: 8, lineHeight: 26 }}>“{quote}”</Text>
      </Card>
      <XPFloat trigger={xpT} />
    </TabScreen>
  );
}

function UpNext({ img, tag, title, sub, onPress }: { img: any; tag: string; title: string; sub: string; onPress: () => void }) {
  return (
    <Press onPress={onPress} accessibilityLabel={title}>
      <View style={{ width: 220, height: 200, borderRadius: 22, overflow: 'hidden', backgroundColor: '#111' }}>
        <Image source={img} style={FILL as any} resizeMode="cover" />
        <LinearGradient colors={['rgba(5,9,10,0.05)', 'rgba(5,9,10,0.9)']} style={StyleSheet.absoluteFill} />
        <View style={{ position: 'absolute', top: 12, left: 12, backgroundColor: C.lime, borderRadius: R.pill, paddingHorizontal: 10, paddingVertical: 5 }}><Text style={{ color: C.limeText, fontWeight: '800', fontSize: 11 }}>{tag}</Text></View>
        <View style={{ position: 'absolute', left: 14, right: 12, bottom: 12 }}>
          <Text style={{ color: '#fff', fontWeight: '800', fontSize: 17 }} numberOfLines={2}>{title}</Text>
          <Text style={{ color: C.text2, fontSize: 13, marginTop: 2 }}>{sub}</Text>
        </View>
      </View>
    </Press>
  );
}

/* ---------- Meals ---------- */
export function Meals() {
  const nav = useNav();
  const { st } = useStore();
  const k = dayKey();
  const todays = st.meals.filter(m => m.date === k);
  const protein = Math.round(todays.reduce((a, m) => a + m.items.reduce((b, i) => b + i.p, 0), 0));
  const cal = Math.round(todays.reduce((a, m) => a + m.items.reduce((b, i) => b + i.c, 0), 0));
  const veg = todays.reduce((a, m) => a + m.veg, 0);
  const proteinTarget = Math.round((st.bodySkipped ? 75 : st.weightKg) * 1.6);
  const calTarget = st.bodySkipped ? 2200 : Math.round((10 * st.weightKg + 6.25 * st.heightCm - 5 * (new Date().getFullYear() - st.birthYear) + (st.tips === 'men' ? 5 : -161)) * [1.3, 1.45, 1.6, 1.75][st.activity]);
  return (
    <TabScreen>
      <T v="over">{fmtShort(new Date()).toUpperCase()} · TODAY</T>
      <Text style={[font.h1, { marginTop: 4, marginBottom: 14 }]}>Meals</Text>
      <Row gap={10} style={{ alignItems: 'stretch' }}>
        {[{ v: `${protein} g`, l: `protein of ${proteinTarget}` }, { v: String(cal), l: `calories of ${calTarget}` }, { v: String(veg), l: 'veg of 3' }].map(x => (
          <Card key={x.l} style={{ flex: 1, padding: 14 }}>
            <Text style={{ color: C.lime, fontSize: 24, fontWeight: '800' }}>{x.v}</Text>
            <T v="small">{x.l}</T>
          </Card>
        ))}
      </Row>
      <Row gap={10} style={{ marginTop: 14 }}>
        <Btn title="Snap" icon="cam" onPress={() => nav.push('Camera', { purpose: 'meal' }, 'modal')} style={{ flex: 1 }} small />
        <Btn title="Type" icon="pencil" kind="secondary" onPress={() => nav.push('MealType', {})} style={{ flex: 1 }} small />
        <Btn title="Quick log" icon="plus" kind="secondary" onPress={() => nav.push('QuickLog', {}, 'modal')} style={{ flex: 1 }} small />
      </Row>
      <T v="h2" style={{ fontSize: 22, marginTop: 26, marginBottom: 10 }}>Logged today</T>
      {todays.length === 0 ? (
        <Card style={{ alignItems: 'center', paddingVertical: 26 }}>
          <Icon name="bowl" size={34} color={C.text3} />
          <T v="body" center style={{ marginTop: 10 }}>Nothing logged yet. Snap your next meal or type what you ate.</T>
        </Card>
      ) : (
        <Card style={{ paddingVertical: 4 }}>
          {todays.map((m, i) => (
            <Row key={m.id} style={{ paddingVertical: 12, borderBottomWidth: i < todays.length - 1 ? StyleSheet.hairlineWidth : 0, borderBottomColor: C.border }} gap={12}>
              {m.photo ? <Image source={photoSrc(m.photo)} style={{ width: 48, height: 48, borderRadius: 12 }} /> : <IconTile name="fork" size={48} />}
              <View style={{ flex: 1 }}>
                <T v="label" style={{ fontSize: 11 }}>{m.label.toUpperCase()} · {m.time}</T>
                <Text style={{ color: '#fff', fontWeight: '700', fontSize: 16 }} numberOfLines={1}>{m.name}</Text>
              </View>
              <Text style={{ color: C.lime, fontWeight: '800' }}>{Math.round(m.items.reduce((a, b) => a + b.p, 0))} g</Text>
            </Row>
          ))}
        </Card>
      )}
      <T v="h2" style={{ fontSize: 22, marginTop: 26, marginBottom: 10 }}>Ideas for today</T>
      <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={{ gap: 12, paddingRight: 20 }} style={{ marginHorizontal: -20, paddingLeft: 20 }}>
        <UpNext img={IMG.oatsJar} tag="BREAKFAST" title="Overnight oats" sub="25 g protein · 5 min" onPress={() => nav.push('MealType', { label: 'Breakfast', text: 'oats, berries, yogurt' })} />
        <UpNext img={IMG.chickenRice} tag="LUNCH" title="Chicken rice bowl" sub="38 g protein · 15 min" onPress={() => nav.push('MealType', { label: 'Lunch', text: 'chicken, rice, veg' })} />
        <UpNext img={IMG.salmon} tag="DINNER" title="Salmon, rice, greens" sub="32 g protein · 20 min" onPress={() => nav.push('MealType', { label: 'Dinner', text: 'salmon, rice, broccoli' })} />
      </ScrollView>
      <T v="small" style={{ marginTop: 14 }}>Targets are a general guide, not medical advice.</T>
    </TabScreen>
  );
}

/* ---------- Learn ---------- */
export function Learn() {
  const nav = useNav();
  const { st } = useStore();
  const skin = st.skin === 'normal' ? 'combo' : st.skin || 'combo';
  return (
    <TabScreen>
      <T v="over">2 MINUTES OR LESS</T>
      <Text style={[font.h1, { marginTop: 4, marginBottom: 14 }]}>Learn</Text>
      <Press onPress={() => nav.push('SkinType', { type: skin })} accessibilityLabel="Your skin routine">
        <View style={{ height: 190, borderRadius: 22, overflow: 'hidden', backgroundColor: '#111' }}>
          <Image source={IMG.moisturise} style={FILL as any} resizeMode="cover" />
          <LinearGradient colors={['rgba(5,9,10,0.1)', 'rgba(5,9,10,0.9)']} style={StyleSheet.absoluteFill} />
          <View style={{ position: 'absolute', top: 12, left: 12 }}><Pill text="From your answers" icon="spark" bg="rgba(0,0,0,0.45)" /></View>
          <View style={{ position: 'absolute', left: 16, bottom: 14 }}>
            <T v="small" style={{ color: C.text2 }}>Your skin type</T>
            <Text style={[font.h1, { fontSize: 30, textTransform: 'capitalize' } as any]}>{skin === 'combo' ? 'Combination' : skin}</Text>
          </View>
        </View>
      </Press>
      <T v="h2" style={{ fontSize: 22, marginTop: 24, marginBottom: 10 }}>Lessons</T>
      <View style={{ gap: 12 }}>
        {LESSONS.map(l => {
          const done = st.lessonsDone.includes(l.id);
          return (
            <Press key={l.id} onPress={() => nav.push('Lesson', { id: l.id }, 'modal')} accessibilityLabel={l.title}>
              <Row style={styles.cardRow} gap={14}>
                <Image source={l.img} style={{ width: 64, height: 64, borderRadius: 14 }} />
                <View style={{ flex: 1 }}>
                  <T v="label" style={{ fontSize: 11 }}>{l.topic.toUpperCase()} · {l.mins} MIN</T>
                  <Text style={{ color: '#fff', fontSize: 16, fontWeight: '700', marginTop: 2 }}>{l.title}</Text>
                  <T v="small">{done ? 'Watched' : `${l.steps.length} short steps · +10 XP`}</T>
                </View>
                {done ? <CheckDot on size={26} ring={false} /> : <View style={{ width: 36, height: 36, borderRadius: 18, backgroundColor: C.lime, alignItems: 'center', justifyContent: 'center' }}><Icon name="play" size={16} color={C.limeText} /></View>}
              </Row>
            </Press>
          );
        })}
      </View>
    </TabScreen>
  );
}

/* ---------- Progress ---------- */
export function Progress() {
  const nav = useNav();
  const { st } = useStore();
  const [seg, setSeg] = useState<'week' | 'glow' | 'photos'>('week');
  const ws = weekStart();
  const weekNo = st.photos[0] ? Math.min(6, Math.floor((Date.now() - parseKey(st.photos[0].date).getTime()) / (7 * 86400000)) + 1) : 1;
  return (
    <TabScreen>
      <Row style={{ justifyContent: 'space-between' }}>
        <View><T v="over">WEEK {weekNo} OF 6 · {fmtShort(ws).toUpperCase()} TO {fmtShort(addDays(ws, 6)).toUpperCase()}</T><Text style={[font.h1, { marginTop: 4 }]}>Progress</Text></View>
        <Pill text={`${liveStreak(st)}-day streak`} icon="flame" color={C.lime} iconColor={C.lime} bg={C.limeDim} border="transparent" />
      </Row>
      <Segmented style={{ marginTop: 14, marginBottom: 16 }} options={[{ v: 'week', label: 'This week' }, { v: 'glow', label: 'Glow-up' }, { v: 'photos', label: 'Photos' }]} value={seg} onChange={v => setSeg(v as any)} />
      {seg === 'week' && <ThisWeek />}
      {seg === 'glow' && <GlowUpTab />}
      {seg === 'photos' && <PhotosTab />}
    </TabScreen>
  );
}

export function weekStats(st: ReturnType<typeof useStore>['st']) {
  const ws = weekStart();
  const days = Array.from({ length: 7 }, (_, i) => { const k = dayKey(addDays(ws, i)); return (st.days[k]?.done ?? []).filter(id => QUESTS.some(q => q.id === id)).length; });
  const today = new Date().getDay();
  const possible = (today + 1) * QUESTS.length;
  const kept = days.reduce((a, b) => a + b, 0);
  const wsKey = dayKey(ws);
  const meals = st.meals.filter(m => m.date >= wsKey).length;
  const best = days.indexOf(Math.max(...days));
  return { days, kept, possible, meals, best, today };
}

function ThisWeek() {
  const nav = useNav();
  const { st } = useStore();
  const w = weekStats(st);
  const max = QUESTS.length;
  return (
    <View>
      <Card style={{ padding: 18 }}>
        <Row gap={18}>
          <Ring value={w.kept / Math.max(1, w.possible)} size={120} stroke={11}>
            <Text style={{ color: '#fff', fontSize: 26, fontWeight: '800' }}>{w.kept}/{w.possible}</Text>
            <Text style={{ color: C.text3, fontSize: 12 }}>habits kept</Text>
          </Ring>
          <View style={{ flex: 1 }}>
            <T v="h3" style={{ marginBottom: 10 }}>This week</T>
            <Row style={{ alignItems: 'flex-end', height: 90, justifyContent: 'space-between' }}>
              {w.days.map((d, i) => <DayBar key={i} v={d / max} i={i} today={i === w.today} />)}
            </Row>
            <Row style={{ justifyContent: 'space-between', marginTop: 6 }}>
              {'SMTWTFS'.split('').map((l, i) => <Text key={i} style={{ width: 16, textAlign: 'center', color: i === w.today ? '#fff' : C.text3, fontWeight: i === w.today ? '800' : '500', fontSize: 12 }}>{l}</Text>)}
            </Row>
          </View>
        </Row>
      </Card>
      <Row gap={10} style={{ marginTop: 12, alignItems: 'stretch' }}>
        {[{ v: w.meals, l: 'meals logged' }, { v: st.lessonsDone.length, l: 'lessons' }, { v: w.kept, l: 'quests' }].map(x => (
          <Card key={x.l} style={{ flex: 1, padding: 14 }}><Text style={{ color: C.lime, fontSize: 30, fontWeight: '800' }}>{x.v}</Text><T v="small">{x.l}</T></Card>
        ))}
      </Row>
      <Press onPress={() => nav.push('WeekAdding', {}, 'fade')} accessibilityLabel="See your week report">
        <Row style={[styles.cardRow, { marginTop: 12 }]} gap={12}>
          <IconTile name="bars" />
          <View style={{ flex: 1 }}><T v="h3" style={{ fontSize: 16 }}>Your week in review</T><T v="small">{new Date().getDay() === 0 ? 'Ready now' : 'Full report on Sunday. Peek now.'}</T></View>
          <Icon name="chevron" size={16} color={C.text3} />
        </Row>
      </Press>
      <Press onPress={() => nav.push('CheckIn', {}, 'modal')} accessibilityLabel="Sunday check-in">
        <Row style={[styles.cardRow, { marginTop: 12 }]} gap={12}>
          <IconTile name="cam" color={C.teal} />
          <View style={{ flex: 1 }}><T v="h3" style={{ fontSize: 16 }}>Sunday check-in</T><T v="small">One photo a week, same window, same angle</T></View>
          <Icon name="chevron" size={16} color={C.text3} />
        </Row>
      </Press>
    </View>
  );
}
function DayBar({ v, i, today }: { v: number; i: number; today: boolean }) {
  const h = useTween(Math.max(0.06, v), 700, i * 70);
  return <View style={{ width: 16, height: 90, borderRadius: 8, backgroundColor: 'rgba(255,255,255,0.08)', justifyContent: 'flex-end' }}><View style={{ height: `${h * 100}%`, borderRadius: 8, backgroundColor: v > 0 ? C.lime : 'transparent' }} /></View>;
}

function GlowUpTab() {
  const nav = useNav();
  const { st } = useStore();
  const two = st.photos.length >= 2;
  const first = st.photos[0], last = st.photos[st.photos.length - 1];
  const picks = st.areas.length ? WORK_ON.filter(w => st.areas.includes(w.id) || (w.id === 'jaw' && st.areas.includes('jaw'))) : WORK_ON.slice(0, 3);
  return (
    <View>
      <View style={{ borderRadius: 22, overflow: 'hidden' }}>
        {two ? (
          <FaceSlider height={340} left={photoSrc(first.uri)} right={photoSrc(last.uri)} leftLabel={fmtShort(parseKey(first.date))} rightLabel={fmtShort(parseKey(last.date))} demo={false} />
        ) : (
          <FaceSlider height={340} leftLabel="Day 1" rightLabel="Week 8" />
        )}
      </View>
      <T v="h3" style={{ marginTop: 12 }}>{two ? 'Your photos, side by side' : 'Same face. Only the changes that build it.'}</T>
      <T v="small" style={{ marginTop: 2 }}>{two ? 'Drag to compare your first and latest photo.' : 'Example only: a sample of what 8 weeks of habits can look like. No surgery, no filters. Your own compare shows up after your second Sunday photo.'}</T>
      <Row gap={10} style={{ marginTop: 14 }}>
        <Btn title="Face scan" icon="spark" small onPress={() => nav.push('FaceScan', {}, 'fade')} style={{ flex: 1 }} />
        <Btn title="Compare dates" icon="swap" kind="secondary" small onPress={() => nav.push('Compare')} style={{ flex: 1 }} />
      </Row>
      <Row style={{ justifyContent: 'space-between', marginTop: 24, marginBottom: 10 }}>
        <T v="h2" style={{ fontSize: 22 }}>What to work on</T><T v="small" style={{ fontSize: 14 }}>{picks.length} areas</T>
      </Row>
      <Card style={{ paddingVertical: 4 }}>
        {picks.map((w, i) => (
          <Row key={w.id} style={{ paddingVertical: 12, borderBottomWidth: i < picks.length - 1 ? StyleSheet.hairlineWidth : 0, borderBottomColor: C.border }} gap={12}>
            <IconTile name={w.icon as IconName} />
            <View style={{ flex: 1 }}><Text style={{ color: '#fff', fontSize: 16, fontWeight: '700' }}>{w.t}</Text><T v="small">{w.s}</T></View>
            <Pill text={w.tag} />
          </Row>
        ))}
      </Card>
    </View>
  );
}

function PhotosTab() {
  const nav = useNav();
  const { st } = useStore();
  const due = new Date().getDay() === 0 && !st.photos.some(p => p.date === dayKey());
  const takenToday = st.photos.some(p => p.date === dayKey());
  return (
    <View>
      <Row style={styles.cardRow} gap={12}>
        <IconTile name="cam" />
        <View style={{ flex: 1 }}><T v="h3" style={{ fontSize: 16 }}>{due ? 'Sunday photo is due' : takenToday ? 'Photo taken today' : 'Next photo on Sunday'}</T><T v="small">Same spot, same light.</T></View>
        <Btn title="Take" small icon="cam" onPress={() => nav.push('Camera', { purpose: 'sunday' }, 'modal')} style={{ paddingHorizontal: 16 }} />
      </Row>
      <Row style={{ justifyContent: 'space-between', marginTop: 22, marginBottom: 10 }}>
        <T v="h2" style={{ fontSize: 22 }}>Front</T><T v="small" style={{ fontSize: 14 }}>{st.photos.length} photo{st.photos.length === 1 ? '' : 's'}</T>
      </Row>
      {st.photos.length === 0 ? <Card><T v="body">No photos yet. Take your first one above.</T></Card> : (
        <Row gap={10} style={{ flexWrap: 'wrap' }}>
          {st.photos.map((p, i) => (
            <View key={i} style={{ width: '31%', aspectRatio: 0.75, borderRadius: 16, overflow: 'hidden', borderWidth: i === st.photos.length - 1 ? 2 : 0, borderColor: C.lime }}>
              <Image source={photoSrc(p.uri)} style={FILL as any} />
              <LinearGradient colors={['rgba(0,0,0,0)', 'rgba(0,0,0,0.75)']} style={StyleSheet.absoluteFill} />
              <View style={{ position: 'absolute', left: 8, bottom: 6 }}>
                <Text style={{ color: '#fff', fontWeight: '800', fontSize: 13 }}>Week {i}</Text>
                <Text style={{ color: C.text2, fontSize: 11 }}>{fmtShort(parseKey(p.date))}{p.demo ? ' · sample' : ''}</Text>
              </View>
            </View>
          ))}
        </Row>
      )}
      <Btn title="Compare two dates" kind="secondary" onPress={() => nav.push('Compare')} style={{ marginTop: 16 }} disabled={st.photos.length < 2} />
      <Row style={{ justifyContent: 'center', marginTop: 12 }} gap={6}><Icon name="lock" size={13} color={C.text3} /><T v="small">Only you can see these. Nothing is posted.</T></Row>
    </View>
  );
}

const styles = StyleSheet.create({
  cardRow: { backgroundColor: C.card, borderRadius: R.lg, borderWidth: 1, borderColor: C.border, paddingHorizontal: 14, paddingVertical: 12 },
});
