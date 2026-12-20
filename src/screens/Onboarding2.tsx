import React, { useEffect, useMemo, useRef, useState } from 'react';
import { Animated, Easing, Image, PanResponder, Platform, StyleSheet, Text, View, useWindowDimensions } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { Camera as ExpoCamera, CameraView } from 'expo-camera';
import * as ImagePicker from 'expo-image-picker';
import Svg, { Circle, ClipPath, Defs, Ellipse, G, Line, LinearGradient as SvgLG, Path, Rect, Stop } from 'react-native-svg';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { C, R, font, native } from '../theme';
import { useNav } from '../nav';
import { addDays, dayKey, fmtShort, fmtTime, useStore } from '../store';
import { AREA_PLAN, AREAS, IMG, MUSCLES, photoSrc } from '../data';
import { keepPhoto, scheduleDaily } from '../device';
import {
  Btn, Card, CheckDot, Confetti, FadeUp, Icon, IconName, IconTile, LogoMark, Pill, Press, Ring, Row, RoundBtn, Screen, Spinner,
  StepBar, T, Toggle, XPFloat, haptic, isReduced, useTween,
} from '../ui';
import { STEPS, Title, useNext } from './Onboarding1';

/* ---------- How it works ---------- */
export function HowItWorks() {
  const nav = useNav(); const next = useNext();
  const items = [
    { n: 1, t: 'Take 1 photo', s: 'Face the camera in daylight. About 30 seconds.', img: IMG.handsPhone },
    { n: 2, t: 'Get your plan', s: 'Looks AI picks your first 3 wins: sleep, skin, food or posture.', img: IMG.serum },
    { n: 3, t: 'Do a little each day', s: 'A few minutes, a streak, and a Sunday photo to see it add up.', img: IMG.neckStretch },
  ];
  return (
    <Screen scroll footer={<Btn title="Take my photo" icon="cam" onPress={() => next()} />}>
      <Row style={{ height: 48, marginBottom: 8 }}><RoundBtn icon="back" onPress={nav.pop} label="Back" /></Row>
      <Title over="HOW LOOKS AI WORKS" title="3 steps, 6 weeks" />
      {items.map((it, i) => (
        <FadeUp key={it.n} delay={i * 120} style={{ marginBottom: 16 }}>
          <View style={{ height: 150, borderRadius: 22, overflow: 'hidden', backgroundColor: '#111' }}>
            <Image source={it.img} style={StyleSheet.absoluteFill as any} resizeMode="cover" />
            <LinearGradient colors={['rgba(5,9,10,0.1)', 'rgba(5,9,10,0.85)']} style={StyleSheet.absoluteFill} />
            <View style={styles.num}><Text style={{ color: C.limeText, fontWeight: '800' }}>{it.n}</Text></View>
            <Text style={[font.h2, { position: 'absolute', left: 18, bottom: 16 }]}>{it.t}</Text>
          </View>
          <T v="body" style={{ marginTop: 8, fontSize: 15 }}>{it.s}</T>
        </FadeUp>
      ))}
    </Screen>
  );
}

/* ---------- Photo tips ---------- */
export function PhotoTips() {
  const nav = useNav(); const next = useNext();
  const tips = [
    { t: 'Face a window', s: 'Soft daylight, no flash', img: IMG.tipWindow, ok: true },
    { t: 'Phone at eye level', s: 'Arm straight out', img: IMG.tipEye, ok: true },
    { t: 'Plain background', s: 'Hair off your face', img: IMG.tipPlain, ok: true },
    { t: 'No light behind you', s: 'It hides your features', img: IMG.tipBack, ok: false },
  ];
  return (
    <Screen scroll footer={<Btn title="Open the camera" icon="cam" onPress={() => next()} />}>
      <Row style={{ height: 48, marginBottom: 8 }}><RoundBtn icon="back" onPress={nav.pop} label="Back" /></Row>
      <Title over="BEFORE YOUR PHOTO" title="Get a clear photo" sub="Good light gives better tips. It takes 10 seconds to set up." />
      <View style={{ gap: 14 }}>
        {[0, 2].map(r => (
          <Row key={r} gap={12} style={{ alignItems: 'flex-start' }}>
            {tips.slice(r, r + 2).map((t, i) => (
              <FadeUp key={t.t} delay={(r + i) * 90} style={{ flex: 1 }}>
                <View style={{ aspectRatio: 0.83, borderRadius: 20, overflow: 'hidden', backgroundColor: '#222' }}>
                  <Image source={t.img} style={StyleSheet.absoluteFill as any} resizeMode="cover" />
                  <View style={{ position: 'absolute', top: 8, left: 8, width: 30, height: 30, borderRadius: 15, backgroundColor: t.ok ? C.lime : C.coral, alignItems: 'center', justifyContent: 'center' }}>
                    <Icon name={t.ok ? 'check' : 'close'} size={17} color={t.ok ? C.limeText : '#fff'} />
                  </View>
                </View>
                <Text style={{ color: '#fff', fontWeight: '700', fontSize: 16, marginTop: 8 }}>{t.t}</Text>
                <T v="small">{t.s}</T>
              </FadeUp>
            ))}
          </Row>
        ))}
      </View>
      <Row style={[styles.card, { marginTop: 18 }]} gap={12}>
        <IconTile name="lock" color={C.teal} />
        <View style={{ flex: 1 }}><T v="h3" style={{ fontSize: 16 }}>No filters, no makeup needed</T><T v="small">Your photos stay on your phone, just for you.</T></View>
      </Row>
    </Screen>
  );
}

type Perm = { granted: boolean; canAskAgain: boolean } | null;
/** Camera permission that never throws (some browsers have no permissions API). */
function useCamPerm(): [Perm, () => Promise<void>] {
  const [perm, setPerm] = useState<Perm>(null);
  const request = async () => {
    try { const r = await ExpoCamera.requestCameraPermissionsAsync(); setPerm({ granted: r.granted, canAskAgain: r.canAskAgain }); }
    catch { setPerm({ granted: false, canAskAgain: false }); }
  };
  useEffect(() => {
    (async () => {
      try {
        const r = await ExpoCamera.getCameraPermissionsAsync();
        if (r.granted) setPerm({ granted: true, canAskAgain: true });
        else if (r.canAskAgain) await request();
        else setPerm({ granted: false, canAskAgain: false });
      } catch { await request(); }
    })();
  }, []);
  return [perm, request];
}

/* ---------- Camera with face oval (front photo, also used for Sunday photos and meals) ---------- */
export function Camera({ params }: { params: { purpose?: 'onboarding' | 'sunday' | 'meal' } }) {
  const nav = useNav(); const next = useNext();
  const { st, addPhoto } = useStore();
  const purpose = params?.purpose ?? 'onboarding';
  const meal = purpose === 'meal';
  const ins = useSafeAreaInsets();
  const { width, height } = useWindowDimensions();
  const [perm, requestPerm] = useCamPerm();
  const cam = useRef<CameraView>(null);
  const [ready, setReady] = useState(false);
  const [checks, setChecks] = useState(0);
  const [facing, setFacing] = useState<'front' | 'back'>(meal ? 'back' : 'front');
  const flash = useRef(new Animated.Value(0)).current;
  const scan = useRef(new Animated.Value(0)).current;
  const [busy, setBusy] = useState(false);

  useEffect(() => {
    // Light, framing and angle checks tick in while the person lines up.
    if (!ready) return;
    const ts = [700, 1400, 2100].map((t, i) => setTimeout(() => { setChecks(i + 1); haptic(); }, t));
    const l = Animated.loop(Animated.timing(scan, { toValue: 1, duration: 1800, easing: Easing.inOut(Easing.quad), useNativeDriver: native }));
    if (!isReduced()) l.start();
    return () => { ts.forEach(clearTimeout); l.stop(); };
  }, [ready]);

  const finish = async (uri: string, demo?: boolean) => {
    const kept = demo ? uri : await keepPhoto(uri);
    if (meal) { nav.replace('MealCheck', { photo: kept }); return; }
    if (purpose === 'sunday') { addPhoto(kept, demo); nav.replace('PhotoSaved', {}); return; }
    nav.push('DayOne', { uri: kept, demo });
  };
  const shoot = async () => {
    if (busy) return; setBusy(true); haptic('medium');
    flash.setValue(1); Animated.timing(flash, { toValue: 0, duration: 450, useNativeDriver: native }).start();
    try {
      const pic: any = await (cam.current as any)?.takePictureAsync({ quality: 0.7 });
      if (pic?.uri) await finish(pic.uri);
    } catch { /* stay on screen */ }
    setBusy(false);
  };
  const pick = async () => {
    const r = await ImagePicker.launchImageLibraryAsync({ mediaTypes: ['images'] as any, quality: 0.7, allowsEditing: true, aspect: meal ? [1, 1] : [3, 4] });
    if (!r.canceled && r.assets?.[0]?.uri) await finish(r.assets[0].uri);
  };
  const sample = () => finish(meal ? 'sample:spaghetti' : 'sample:day1', true);

  if (perm && !perm.granted && !perm.canAskAgain) return <CameraOff onPick={pick} onSample={sample} onBack={nav.pop} meal={meal} />;
  if (perm && !perm.granted) return <CameraOff onPick={pick} onSample={sample} onBack={nav.pop} meal={meal} ask={requestPerm} />;

  const ow = Math.min(width * 0.72, 300); const oh = ow * 1.32;
  const oy = Math.min(height * 0.2, 170) + ins.top;
  const ghost = purpose === 'sunday' && st.ghost && st.photos.length ? st.photos[st.photos.length - 1] : null;
  const allOk = checks >= 3;
  return (
    <View style={{ flex: 1, backgroundColor: '#000' }}>
      {perm?.granted ? (
        <CameraView ref={cam} style={StyleSheet.absoluteFill} facing={facing} onCameraReady={() => setReady(true)} mirror={facing === 'front'} />
      ) : <View style={[StyleSheet.absoluteFill, { alignItems: 'center', justifyContent: 'center' }]}><Spinner /></View>}
      {ghost ? <Image source={photoSrc(ghost.uri)} style={[StyleSheet.absoluteFill as any, { opacity: 0.28 }]} resizeMode="cover" /> : null}
      {!meal ? (
        <Svg width={width} height={height} style={StyleSheet.absoluteFill as any} pointerEvents="none">
          <Defs><ClipPath id="o"><Ellipse cx={width / 2} cy={oy + oh / 2} rx={ow / 2} ry={oh / 2} /></ClipPath></Defs>
          <Path d={`M0 0H${width}V${height}H0Z M${width / 2 - ow / 2} ${oy + oh / 2} a${ow / 2} ${oh / 2} 0 1 0 ${ow} 0 a${ow / 2} ${oh / 2} 0 1 0 ${-ow} 0Z`} fill="rgba(5,9,10,0.55)" fillRule="evenodd" />
          <Ellipse cx={width / 2} cy={oy + oh / 2} rx={ow / 2} ry={oh / 2} stroke={allOk ? C.lime : 'rgba(255,255,255,0.7)'} strokeWidth={3} fill="none" strokeDasharray={allOk ? undefined : '10 8'} />
        </Svg>
      ) : (
        <View pointerEvents="none" style={{ position: 'absolute', left: 40, right: 40, top: height * 0.22, height: width - 80 }}>
          {[[0, 0], [1, 0], [0, 1], [1, 1]].map(([x, y], i) => (
            <View key={i} style={{ position: 'absolute', width: 40, height: 40, borderColor: C.lime, [x ? 'right' : 'left']: 0, [y ? 'bottom' : 'top']: 0, borderTopWidth: y ? 0 : 4, borderBottomWidth: y ? 4 : 0, borderLeftWidth: x ? 0 : 4, borderRightWidth: x ? 4 : 0 } as any} />
          ))}
        </View>
      )}
      {!meal && ready && !allOk ? (
        <Animated.View pointerEvents="none" style={{ position: 'absolute', left: width / 2 - ow / 2 + 10, width: ow - 20, height: 2, backgroundColor: C.lime, opacity: 0.8, top: oy, transform: [{ translateY: scan.interpolate({ inputRange: [0, 1], outputRange: [10, oh - 10] }) }] }} />
      ) : null}

      <Row style={{ position: 'absolute', top: ins.top + 10, left: 18, right: 18, justifyContent: 'space-between' }}>
        <RoundBtn icon="close" onPress={nav.pop} label="Close camera" bg="rgba(0,0,0,0.4)" />
        <Pill text={meal ? 'Log a meal' : 'Front photo'} icon="cam" bg="rgba(0,0,0,0.45)" />
        <RoundBtn icon="flip" onPress={() => setFacing(f => (f === 'front' ? 'back' : 'front'))} label="Switch camera" bg="rgba(0,0,0,0.4)" />
      </Row>

      <View style={{ position: 'absolute', left: 0, right: 0, bottom: Math.max(ins.bottom, 16) + 8, alignItems: 'center' }}>
        <Row gap={8} style={{ marginBottom: 14, flexWrap: 'wrap', justifyContent: 'center' }}>
          {(meal ? ['Whole plate in frame', 'Good light'] : ['Light', 'Face in frame', 'Looking straight']).map((c, i) => (
            checks > i ? <FadeUp key={c} dy={8} duration={250}><Pill text={c} icon="check" iconColor={C.lime} bg="rgba(0,0,0,0.55)" /></FadeUp> : <View key={c} />
          ))}
        </Row>
        <Text style={{ color: '#fff', fontSize: 22, fontWeight: '800' }}>{meal ? 'Hold above the plate, then tap' : allOk ? 'Hold still. Looks good.' : 'Line your face up with the oval'}</Text>
        <T v="small" style={{ color: 'rgba(255,255,255,0.75)', marginTop: 4 }}>{meal ? 'Only you see your meals.' : purpose === 'sunday' ? 'Line up with last week’s ghost.' : 'One photo sets up your plan. Only you can see it.'}</T>
        <Row style={{ marginTop: 18, width: '100%', justifyContent: 'space-around', alignItems: 'center' }}>
          <RoundBtn icon="gallery" onPress={pick} label="Choose from your photos" size={54} bg="rgba(0,0,0,0.45)" />
          <Press onPress={shoot} accessibilityLabel="Take photo" scale={0.92} disabled={!ready} hapticKind={null}>
            <View style={{ width: 82, height: 82, borderRadius: 41, borderWidth: 5, borderColor: '#fff', alignItems: 'center', justifyContent: 'center' }}>
              <View style={{ width: 64, height: 64, borderRadius: 32, backgroundColor: allOk || meal ? '#fff' : 'rgba(255,255,255,0.7)' }} />
            </View>
          </Press>
          <Press onPress={sample} accessibilityLabel="Use a sample photo" style={{ width: 54, alignItems: 'center' }}>
            <Text style={{ color: C.text2, fontSize: 11, textAlign: 'center', fontWeight: '600' }}>Use a{'\n'}sample</Text>
          </Press>
        </Row>
      </View>
      <Animated.View pointerEvents="none" style={[StyleSheet.absoluteFill, { backgroundColor: '#fff', opacity: flash }]} />
    </View>
  );
}

export function CameraOff({ onPick, onSample, onBack, ask, meal }: { onPick: () => void; onSample: () => void; onBack: () => void; ask?: () => void; meal?: boolean }) {
  return (
    <Screen footer={<>
      {ask ? <Btn title="Allow camera" onPress={ask} /> : <Btn title="Open Settings" onPress={() => { const L = require('react-native').Linking; L.openSettings?.(); }} />}
      <Btn title="Choose a photo instead" kind="ghost" icon="gallery" onPress={onPick} style={{ marginTop: 4 }} />
      <Btn title="Use a sample photo for now" kind="ghost" onPress={onSample} small />
    </>}>
      <Row style={{ height: 48 }}><RoundBtn icon="back" onPress={onBack} label="Back" /></Row>
      <View style={{ flex: 1, alignItems: 'center', justifyContent: 'center' }}>
        <FadeUp>
          <View style={{ width: 96, height: 96, borderRadius: 26, backgroundColor: 'rgba(255,255,255,0.08)', borderWidth: 1, borderColor: C.borderHi, alignItems: 'center', justifyContent: 'center', alignSelf: 'center' }}>
            <Icon name="cam" size={44} />
            <View style={{ position: 'absolute', top: -8, right: -8, width: 30, height: 30, borderRadius: 15, backgroundColor: C.coral, alignItems: 'center', justifyContent: 'center', borderWidth: 3, borderColor: C.bg }}><Icon name="close" size={14} /></View>
          </View>
          <T v="h1" center style={{ marginTop: 26 }}>Camera is off</T>
          <T v="body" center style={{ marginTop: 8 }}>{meal ? 'Looks AI needs the camera to snap your meal.' : 'Looks AI needs the camera for your photo.'} It stays on this phone and only you see it.</T>
        </FadeUp>
        {!ask ? (
          <Card style={{ alignSelf: 'stretch', marginTop: 22, paddingVertical: 6 }}>
            {['Open Settings', 'Tap Looks AI (or Expo Go)', 'Turn on Camera'].map((t, i) => (
              <Row key={t} style={{ paddingVertical: 10 }} gap={12}>
                <View style={styles.numSm}><Text style={{ color: C.limeText, fontWeight: '800' }}>{i + 1}</Text></View>
                <Text style={{ color: '#fff', fontSize: 16, fontWeight: '600' }}>{t}</Text>
              </Row>
            ))}
          </Card>
        ) : null}
      </View>
    </Screen>
  );
}

/* ---------- Photo check: retake ---------- */
export function PhotoRetake() {
  const nav = useNav();
  return (
    <Screen footer={<>
      <Btn title="Retake photo" onPress={() => nav.replace('Camera', { purpose: 'onboarding' }, 'push')} />
      <Btn title="See photo tips" kind="ghost" icon="bulb" onPress={() => nav.push('PhotoTipsView')} style={{ marginTop: 4 }} />
    </>}>
      <Row style={{ height: 48 }}><RoundBtn icon="close" onPress={nav.pop} label="Close" /></Row>
      <Row style={[styles.card, { marginTop: 8 }]} gap={12}>
        <IconTile name="sun" color={C.coral} />
        <View style={{ flex: 1 }}><T v="h3" style={{ fontSize: 16 }}>Too dark to read your skin</T><T v="small">Face a window or turn on a lamp.</T></View>
      </Row>
      <View style={{ flex: 1, alignItems: 'center', justifyContent: 'center' }}>
        <View style={{ width: 230, height: 300, borderRadius: 150, borderWidth: 3, borderColor: C.coral, borderStyle: 'dashed', overflow: 'hidden' }}>
          <Image source={IMG.day1} style={{ width: '100%', height: '100%', opacity: 0.35 }} resizeMode="cover" />
        </View>
        <Row gap={8} style={{ marginTop: 20 }}>
          <Pill text="Light" icon="close" iconColor={C.coral} />
          <Pill text="Face in frame" icon="check" iconColor={C.lime} />
          <Pill text="Looking straight" icon="check" iconColor={C.lime} />
        </Row>
      </View>
    </Screen>
  );
}

/* ---------- Step 9: Your day-one photo ---------- */
export function DayOne({ params }: { params: { uri: string; demo?: boolean } }) {
  const nav = useNav();
  const { st, set, addPhoto } = useStore();
  const save = () => {
    addPhoto(params.uri, params.demo);
    nav.push('Building');
  };
  return (
    <Screen scroll footer={<>
      <Row style={{ justifyContent: 'center', marginBottom: 12 }} gap={6}><Icon name="lock" size={13} color={C.text3} /><T v="small">Photos stay on your phone. Only you can see them.</T></Row>
      <Btn title="Save and build my plan" onPress={save} />
    </>}>
      <StepBar step={9} total={STEPS} onBack={nav.pop} />
      <Title over={`STEP 9 OF ${STEPS}`} title="Your day-one photo" sub="One front photo. Retake it each Sunday to see what changes." />
      <FadeUp style={{ alignSelf: 'center' }}>
        <View style={{ width: 200, height: 260, borderRadius: 24, overflow: 'hidden', backgroundColor: '#222' }}>
          <Image source={photoSrc(params.uri)} style={StyleSheet.absoluteFill as any} resizeMode="cover" />
          <LinearGradient colors={['rgba(0,0,0,0)', 'rgba(0,0,0,0.7)']} style={StyleSheet.absoluteFill} />
          <View style={{ position: 'absolute', top: 10, left: 10 }}><CheckDot on size={30} ring={false} /></View>
          <Text style={{ position: 'absolute', left: 14, bottom: 12, color: '#fff', fontWeight: '700' }}>Front · {fmtShort(new Date())}</Text>
        </View>
        <Btn title="Retake" kind="ghost" small icon="retry" onPress={nav.pop} />
      </FadeUp>
      {params.demo ? <T v="small" center style={{ marginBottom: 8 }}>This is a sample photo. Take your own any time from Progress.</T> : null}
      <Card style={{ paddingVertical: 6 }}>
        <Row style={{ paddingVertical: 10 }} gap={12}>
          <IconTile name="cal" />
          <View style={{ flex: 1 }}><T v="h3" style={{ fontSize: 16 }}>Remind me every Sunday</T><T v="small">9:00 AM, same light as today</T></View>
          <Toggle on={st.photoReminder} onChange={v => { set({ photoReminder: v }); if (v) scheduleWeeklySunday(); }} label="Remind me every Sunday" />
        </Row>
        <View style={{ height: StyleSheet.hairlineWidth, backgroundColor: C.border }} />
        <Row style={{ paddingVertical: 10 }} gap={12}>
          <IconTile name="eye" color={C.teal} />
          <View style={{ flex: 1 }}><T v="h3" style={{ fontSize: 16 }}>Show a ghost of last week</T><T v="small">Helps you line up the same angle</T></View>
          <Toggle on={st.ghost} onChange={v => set({ ghost: v })} label="Show a ghost of last week" />
        </Row>
      </Card>
    </Screen>
  );
}
function scheduleWeeklySunday() { /* Weekly Sunday reminder is set up from Notifications in Profile. */ }

/* ---------- Building your plan: ring counts 0 to 100, steps tick ---------- */
export function Building() {
  const nav = useNav();
  const { st } = useStore();
  const [target, setTarget] = useState(0);
  useEffect(() => { const t = setTimeout(() => setTarget(100), 200); return () => clearTimeout(t); }, []);
  const v = useTween(target, isReduced() ? 300 : 5200, 0, t => t);
  useEffect(() => { if (v >= 100) { haptic('success'); const t = setTimeout(() => nav.replace('Ready', {}, 'fade'), 600); return () => clearTimeout(t); } }, [v >= 100]);
  const skin = { oily: 'oily', dry: 'dry', combo: 'combo', normal: 'normal' }[st.skin] ?? 'your';
  const steps = [
    { t: `Skin quests for ${skin} skin`, at: 25 },
    { t: `${st.hair ? st.hair[0].toUpperCase() + st.hair.slice(1) : 'Your'} hair care`, at: 50 },
    { t: `${st.dailyMin} min fitted to your mornings`, at: 75 },
    { t: 'Choosing your first quest', at: 99 },
  ];
  const word = v < 35 ? 'reading your answers' : v < 70 ? 'fitting it to your week' : v < 100 ? 'almost there' : 'done';
  return (
    <Screen footer={<Row style={{ justifyContent: 'center' }} gap={6}><Icon name="lock" size={13} color={C.text3} /><T v="small">Built from your answers. No face scores.</T></Row>}>
      <View style={{ flex: 1, alignItems: 'center', justifyContent: 'center' }}>
        <T v="h1" center style={{ marginBottom: 26 }}>Building your plan</T>
        <Ring value={v / 100} size={230} stroke={16} duration={1}>
          <Text style={{ color: '#fff', fontSize: 60, fontWeight: '800', letterSpacing: -2 }}>{Math.floor(v)}<Text style={{ fontSize: 30 }}>%</Text></Text>
          <Text style={{ color: C.text3, fontSize: 16 }}>{word}</Text>
        </Ring>
        <Card style={{ alignSelf: 'stretch', marginTop: 30, paddingVertical: 6 }}>
          {steps.map((s, i) => {
            const done = v >= s.at; const active = !done && (i === 0 || v >= steps[i - 1].at);
            return (
              <Row key={i} style={{ paddingVertical: 10, opacity: done || active ? 1 : 0.45 }} gap={12}>
                {done ? <CheckDot on size={26} ring={false} /> : active ? <Spinner size={24} /> : <View style={{ width: 26, height: 26, borderRadius: 13, borderWidth: 2, borderColor: C.border }} />}
                <Text style={{ color: '#fff', fontSize: 16, fontWeight: '600' }}>{s.t}</Text>
              </Row>
            );
          })}
        </Card>
      </View>
    </Screen>
  );
}

/* ---------- Plan ready: photos orbit in, text rises ---------- */
export const ORBIT = [IMG.bedroomDawn, IMG.salmon, IMG.cleanse, IMG.standTall, IMG.bedSunrise, IMG.oatsJar, IMG.patDry, IMG.park, IMG.checkin, IMG.chickenRice, IMG.serum, IMG.bowlHero];
export function Orbit({ size = 300, center }: { size?: number; center?: React.ReactNode }) {
  const rot = useRef(new Animated.Value(0)).current;
  const pops = useRef(ORBIT.map(() => new Animated.Value(isReduced() ? 1 : 0))).current;
  useEffect(() => {
    if (isReduced()) return;
    Animated.stagger(70, pops.map(p => Animated.spring(p, { toValue: 1, useNativeDriver: native, speed: 10, bounciness: 10 }))).start();
    const l = Animated.loop(Animated.timing(rot, { toValue: 1, duration: 40000, easing: Easing.linear, useNativeDriver: native }));
    l.start(); return () => l.stop();
  }, []);
  const r = size / 2 - 34; const d = 62;
  const spin = rot.interpolate({ inputRange: [0, 1], outputRange: ['0deg', '360deg'] });
  const unspin = rot.interpolate({ inputRange: [0, 1], outputRange: ['0deg', '-360deg'] });
  return (
    <View style={{ width: size, height: size, alignItems: 'center', justifyContent: 'center' }}>
      <View style={{ position: 'absolute', width: size * 0.78, height: size * 0.78, borderRadius: size, backgroundColor: 'rgba(61,217,193,0.10)' }} />
      <Animated.View style={{ position: 'absolute', width: size, height: size, transform: [{ rotate: spin }] }}>
        {ORBIT.map((src, i) => {
          const a = (i / ORBIT.length) * Math.PI * 2 - Math.PI / 2;
          return (
            <Animated.View key={i} style={{
              position: 'absolute', left: size / 2 + r * Math.cos(a) - d / 2, top: size / 2 + r * Math.sin(a) - d / 2, width: d, height: d,
              opacity: pops[i], transform: [{ rotate: unspin }, { scale: pops[i].interpolate({ inputRange: [0, 1], outputRange: [0.3, 1] }) }],
              shadowColor: i % 2 ? C.teal : C.lime, shadowOpacity: 0.7, shadowRadius: 14, shadowOffset: { width: 0, height: 0 },
            }}>
              <Image source={src} style={{ width: d, height: d, borderRadius: d / 2, borderWidth: 2, borderColor: 'rgba(255,255,255,0.25)' }} />
            </Animated.View>
          );
        })}
      </Animated.View>
      {center}
    </View>
  );
}
export function Sparkle({ size = 56, color = C.lime }: { size?: number; color?: string }) {
  const p = useRef(new Animated.Value(0)).current;
  useEffect(() => { if (isReduced()) return; const l = Animated.loop(Animated.sequence([Animated.timing(p, { toValue: 1, duration: 1100, useNativeDriver: native }), Animated.timing(p, { toValue: 0, duration: 1100, useNativeDriver: native })])); l.start(); return () => l.stop(); }, []);
  return (
    <Animated.View style={{ transform: [{ scale: p.interpolate({ inputRange: [0, 1], outputRange: [0.92, 1.1] }) }] }}>
      <Svg width={size} height={size} viewBox="0 0 24 24"><Path d="M12 1.5c.6 5.6 4.9 9.9 10.5 10.5-5.6.6-9.9 4.9-10.5 10.5C11.4 16.9 7.1 12.6 1.5 12 7.1 11.4 11.4 7.1 12 1.5z" fill={color} /></Svg>
    </Animated.View>
  );
}
export function Ready() {
  const nav = useNav();
  const { width } = useWindowDimensions();
  return (
    <Screen footer={<Btn title="See my plan" onPress={() => nav.push('FirstWeek')} />}>
      <View style={{ alignItems: 'center', marginTop: 10 }}><Orbit size={Math.min(width - 40, 330)} center={<Sparkle />} /></View>
      <View style={{ flex: 1, justifyContent: 'flex-end', paddingBottom: 10 }}>
        <FadeUp delay={900}><T v="over">YOUR PLAN IS READY</T></FadeUp>
        <FadeUp delay={1050}><Text style={[font.h2, { fontSize: 28, lineHeight: 34, marginTop: 8 }]}>A calm first week of earlier nights, simple home meals and two-minute habits.</Text></FadeUp>
        <FadeUp delay={1250}><Row gap={8} style={{ marginTop: 14 }}><Pill text="9 quests a day" icon="list" iconColor={C.lime} /><Pill text="Starts today" icon="cal" iconColor={C.lime} /></Row></FadeUp>
      </View>
    </Screen>
  );
}

/* ---------- Built from your answers: first week ---------- */
export function FirstWeek() {
  const nav = useNav(); const next = useNext();
  const { st } = useStore();
  const areas = (st.areas.length ? st.areas : ['skin', 'neck']).map(id => AREAS.find(a => a.id === id)!).filter(Boolean);
  const musc = MUSCLES.filter(m => st.muscles.includes(m.id)).map(m => m.title.toLowerCase());
  return (
    <Screen scroll footer={<Btn title="Start my first quest" onPress={() => next()} />}>
      <Row style={{ height: 48, marginBottom: 8 }}><RoundBtn icon="back" onPress={nav.pop} label="Back" /></Row>
      <Title over="BUILT FROM YOUR ANSWERS" title="Here’s your first week" sub="Every quest comes from something you picked. Change anything later." />
      {areas.map((a, i) => (
        <FadeUp key={a.id} delay={i * 90} style={{ marginBottom: 12 }}>
          <Card>
            <Row gap={12} style={{ marginBottom: 10 }}>
              <Image source={a.img} style={{ width: 46, height: 46, borderRadius: 12 }} />
              <View><T v="label">YOU PICKED</T><T v="h3">{a.title}</T></View>
            </Row>
            {(AREA_PLAN[a.id] ?? []).map(p => (
              <Row key={p.t} style={{ justifyContent: 'space-between', paddingVertical: 5 }}><Text style={{ color: '#fff', fontSize: 15 }}>{p.t}</Text><T v="small">{p.s}</T></Row>
            ))}
          </Card>
        </FadeUp>
      ))}
      {musc.length ? (
        <FadeUp delay={areas.length * 90}>
          <Card>
            <Row gap={12} style={{ marginBottom: 10 }}>
              <IconTile name="bolt" size={46} />
              <View style={{ flex: 1 }}><T v="label">MUSCLES</T><T v="h3" style={{ textTransform: 'capitalize' } as any}>{musc.join(', ')}</T></View>
            </Row>
            {[['Upper body A', 'Mon · 40 min'], ['Upper body B', 'Wed · 40 min'], ['Lower body and core', 'Fri · 35 min']].map(([a, b]) => (
              <Row key={a} style={{ justifyContent: 'space-between', paddingVertical: 5 }}><Text style={{ color: '#fff', fontSize: 15 }}>{a}</Text><T v="small">{st.trainAt === 'home' ? b.replace('40', '25').replace('35', '25') : b}</T></Row>
            ))}
          </Card>
        </FadeUp>
      ) : null}
    </Screen>
  );
}

/* ---------- First quest: glass fills, tap, drink, +10 XP ---------- */
export function WaterGlass({ level, width = 190 }: { level: number; width?: number }) {
  const [ph, setPh] = useState(0);
  useEffect(() => {
    if (isReduced()) return;
    let raf = 0; const step = (t: number) => { setPh(t / 600); raf = requestAnimationFrame(step); };
    raf = requestAnimationFrame(step); return () => cancelAnimationFrame(raf);
  }, []);
  const W = 200, H = 240;
  const top = 18, bot = 228; const lx = 20, rx = 180, blx = 42, brx = 158;
  const y = bot - (bot - top - 14) * level;
  let wave = `M0 ${y}`;
  for (let x = 0; x <= W; x += 10) wave += ` L${x} ${y + Math.sin(x / 22 + ph) * (level > 0.02 && level < 0.99 ? 4 : 2)}`;
  wave += ` L${W} ${H} L0 ${H} Z`;
  const glass = `M${lx} ${top} L${rx} ${top} L${brx} ${bot} Q${brx - 2} ${bot + 8} ${brx - 12} ${bot + 8} L${blx + 12} ${bot + 8} Q${blx + 2} ${bot + 8} ${blx} ${bot} Z`;
  return (
    <Svg width={width} height={width * 1.2} viewBox={`0 0 ${W} ${H}`}>
      <Defs>
        <ClipPath id="g"><Path d={glass} /></ClipPath>
        <SvgLG id="w" x1="0" y1="0" x2="0" y2="1"><Stop offset="0" stopColor="#5FF0D6" /><Stop offset="1" stopColor="#14957F" /></SvgLG>
        <SvgLG id="gl" x1="0" y1="0" x2="1" y2="0"><Stop offset="0" stopColor="#fff" stopOpacity={0.18} /><Stop offset="0.5" stopColor="#fff" stopOpacity={0.04} /><Stop offset="1" stopColor="#fff" stopOpacity={0.14} /></SvgLG>
      </Defs>
      <Path d={glass} fill="url(#gl)" />
      <G clipPath="url(#g)">
        <Path d={wave} fill="url(#w)" opacity={0.92} />
        {level > 0.1 ? [0, 1, 2].map(i => <Circle key={i} cx={70 + i * 30} cy={bot - ((ph * 30 + i * 50) % ((bot - y) || 1))} r={2.5} fill="#fff" opacity={0.5} />) : null}
      </G>
      <Path d={glass} stroke="rgba(255,255,255,0.75)" strokeWidth={3} fill="none" />
      <Line x1={lx + 14} y1={top + 18} x2={blx + 12} y2={bot - 20} stroke="#fff" strokeOpacity={0.35} strokeWidth={4} strokeLinecap="round" />
    </Svg>
  );
}
export function FirstQuest() {
  const nav = useNav();
  const { set, addWater } = useStore();
  const [fill, setFill] = useState(0);
  const [drunk, setDrunk] = useState(false);
  const [xp, setXp] = useState(0);
  useEffect(() => { const t = setTimeout(() => setFill(1), 400); return () => clearTimeout(t); }, []);
  const level = useTween(drunk ? 0 : fill, drunk ? 1300 : 1600);
  const drink = () => {
    if (drunk) return;
    setDrunk(true); setXp(1); haptic('success');
    addWater(250);
    set(s => ({ xp: s.xp + 10, streak: s.lastActive === dayKey() ? s.streak : Math.max(1, s.streak), lastActive: dayKey() }));
    setTimeout(() => nav.push('Streak'), 1700);
  };
  return (
    <Screen footer={<>
      <Btn title={drunk ? 'Nice. +10 XP' : 'I drank it'} onPress={drink} disabled={!drunk && level < 0.9} />
      <Btn title="Do it later" kind="ghost" onPress={() => nav.push('MorningTip')} style={{ marginTop: 4 }} />
    </>}>
      <View style={{ flex: 1, alignItems: 'center', justifyContent: 'center' }}>
        <FadeUp><T v="label" center>YOUR FIRST QUEST · FREE</T></FadeUp>
        <FadeUp delay={120}><T v="h1" center style={{ marginTop: 8 }}>Drink a glass of water</T></FadeUp>
        <FadeUp delay={240}><T v="body" center style={{ marginTop: 6 }}>30 seconds, and your streak starts.</T></FadeUp>
        <View style={{ marginTop: 26 }}><WaterGlass level={level} /></View>
        <Pill text="+10 XP" icon="bolt" color={C.lime} bg={C.limeDim} border="transparent" style={{ alignSelf: 'center', marginTop: 18 }} />
      </View>
      <XPFloat trigger={xp} />
    </Screen>
  );
}

/* ---------- Day 1 streak: flame bursts, flickers and sparks ---------- */
export function Flame({ size = 170, lit = true }: { size?: number; lit?: boolean }) {
  const burst = useRef(new Animated.Value(isReduced() ? 1 : 0)).current;
  const fl = useRef(new Animated.Value(0)).current;
  const sparks = useRef([0, 1, 2, 3, 4].map(() => new Animated.Value(0))).current;
  useEffect(() => {
    if (isReduced()) return;
    Animated.spring(burst, { toValue: 1, useNativeDriver: native, speed: 6, bounciness: 14 }).start();
    const l = Animated.loop(Animated.sequence([
      Animated.timing(fl, { toValue: 1, duration: 380, easing: Easing.inOut(Easing.sin), useNativeDriver: native }),
      Animated.timing(fl, { toValue: -1, duration: 460, easing: Easing.inOut(Easing.sin), useNativeDriver: native }),
      Animated.timing(fl, { toValue: 0, duration: 340, easing: Easing.inOut(Easing.sin), useNativeDriver: native }),
    ]));
    const sl = sparks.map((s, i) => Animated.loop(Animated.sequence([Animated.delay(i * 300), Animated.timing(s, { toValue: 1, duration: 1400, easing: Easing.out(Easing.quad), useNativeDriver: native }), Animated.timing(s, { toValue: 0, duration: 0, useNativeDriver: native })])));
    l.start(); sl.forEach(x => x.start());
    return () => { l.stop(); sl.forEach(x => x.stop()); };
  }, []);
  return (
    <View style={{ width: size, height: size * 1.15, alignItems: 'center', justifyContent: 'flex-end' }}>
      <Animated.View style={{ position: 'absolute', bottom: size * 0.05, width: size * 0.9, height: size * 0.9, borderRadius: size, backgroundColor: lit ? 'rgba(61,217,193,0.18)' : 'transparent', transform: [{ scale: fl.interpolate({ inputRange: [-1, 0, 1], outputRange: [0.95, 1, 1.06] }) }] }} />
      <Animated.View style={{ transform: [{ scale: burst.interpolate({ inputRange: [0, 1], outputRange: [0.2, 1] }) }, { scaleY: fl.interpolate({ inputRange: [-1, 0, 1], outputRange: [0.97, 1, 1.05] }) }, { skewX: fl.interpolate({ inputRange: [-1, 1], outputRange: ['-3deg', '3deg'] }) }] }}>
        <Svg width={size} height={size * 1.1} viewBox="0 0 100 110">
          <Defs>
            <SvgLG id="f" x1="0" y1="0" x2="0" y2="1"><Stop offset="0" stopColor={lit ? C.lime : '#555'} /><Stop offset="1" stopColor={lit ? '#22C7A9' : '#333'} /></SvgLG>
          </Defs>
          <Path d="M50 4 C58 22 80 34 82 62 C84 88 68 106 50 106 C32 106 16 88 18 62 C19 46 28 36 34 26 C36 38 40 44 46 46 C44 30 44 18 50 4 Z" fill="url(#f)" />
          <Path d="M50 56 C56 66 64 72 64 84 C64 95 58 101 50 101 C42 101 36 95 36 84 C36 74 44 68 50 56 Z" fill={C.bg} />
        </Svg>
      </Animated.View>
      {lit ? sparks.map((s, i) => (
        <Animated.View key={i} style={{ position: 'absolute', bottom: size * 0.6, left: size * (0.28 + i * 0.11), width: 4, height: 10, borderRadius: 2, backgroundColor: i % 2 ? C.lime : C.teal, opacity: s.interpolate({ inputRange: [0, 0.2, 1], outputRange: [0, 1, 0] }), transform: [{ translateY: s.interpolate({ inputRange: [0, 1], outputRange: [0, -size * 0.6] }) }, { rotate: `${(i - 2) * 14}deg` }] }} />
      )) : null}
    </View>
  );
}
export function WeekStrip({ doneDays }: { doneDays: boolean[] }) {
  const today = new Date();
  return (
    <Row style={[styles.card, { justifyContent: 'space-between', paddingVertical: 14 }]}>
      {Array.from({ length: 7 }, (_, i) => {
        const d = addDays(today, i); const on = doneDays[i];
        return (
          <View key={i} style={{ alignItems: 'center', gap: 8 }}>
            <Text style={{ color: i === 0 ? C.lime : C.text3, fontSize: 13, fontWeight: '700' }}>{['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'][d.getDay()]}</Text>
            {on ? <FadeUp delay={600} dy={0}><CheckDot on size={32} ring={false} /></FadeUp> : <View style={{ width: 32, height: 32, borderRadius: 16, borderWidth: 1.5, borderColor: C.borderHi, borderStyle: 'dashed' }} />}
          </View>
        );
      })}
    </Row>
  );
}
export function Streak() {
  const nav = useNav();
  const { st } = useStore();
  const n = Math.max(1, st.streak);
  const num = useRef(new Animated.Value(isReduced() ? 1 : 0)).current;
  useEffect(() => { haptic('success'); if (!isReduced()) Animated.sequence([Animated.delay(450), Animated.spring(num, { toValue: 1, useNativeDriver: native, speed: 8, bounciness: 18 })]).start(); }, []);
  return (
    <Screen footer={<Btn title="Keep it going" onPress={() => nav.push('MorningTip')} />}>
      <View style={{ flex: 1, alignItems: 'center', justifyContent: 'center' }}>
        <Confetti />
        <Flame />
        <Animated.Text style={[font.h1, { fontSize: 40, marginTop: 10, transform: [{ scale: num.interpolate({ inputRange: [0, 1], outputRange: [0.3, 1] }) }], opacity: num }]}>{n} day streak!</Animated.Text>
        <T v="body" center style={{ marginTop: 6 }}>First quest done before paying a cent.</T>
        <Pill text="+10 XP" icon="bolt" color={C.lime} bg={C.limeDim} border="transparent" style={{ alignSelf: 'center', marginTop: 14 }} />
        <View style={{ alignSelf: 'stretch', marginTop: 22 }}><WeekStrip doneDays={[true, false, false, false, false, false, false]} /></View>
        <Row style={[styles.card, { alignSelf: 'stretch', marginTop: 12 }]} gap={12}>
          <Icon name="snow" size={26} color={C.teal} />
          <View style={{ flex: 1 }}><T v="h3" style={{ fontSize: 16 }}>1 streak freeze a week.</T><T v="small">Miss a day, keep your streak.</T></View>
        </Row>
      </View>
    </Screen>
  );
}

/* ---------- Morning tip: sun rises, time pill glows ---------- */
export function SunRise({ size = 150 }: { size?: number }) {
  const a = useRef(new Animated.Value(isReduced() ? 1 : 0)).current;
  useEffect(() => { if (!isReduced()) Animated.timing(a, { toValue: 1, duration: 1600, easing: Easing.out(Easing.cubic), useNativeDriver: native }).start(); }, []);
  return (
    <View style={{ width: size, height: size * 0.75, alignItems: 'center', overflow: 'hidden' }}>
      <Animated.View style={{ position: 'absolute', top: 0, opacity: a.interpolate({ inputRange: [0, 0.6, 1], outputRange: [0, 0, 1] }), transform: [{ scale: a.interpolate({ inputRange: [0, 1], outputRange: [0.7, 1] }) }] }}>
        <Svg width={size} height={size * 0.6} viewBox="0 0 100 60">
          {[-60, -30, 0, 30, 60].map(d => <Line key={d} x1={50 + Math.sin((d * Math.PI) / 180) * 32} y1={52 - Math.cos((d * Math.PI) / 180) * 32} x2={50 + Math.sin((d * Math.PI) / 180) * 42} y2={52 - Math.cos((d * Math.PI) / 180) * 42} stroke={C.lime} strokeWidth={4} strokeLinecap="round" />)}
        </Svg>
      </Animated.View>
      <Animated.View style={{ position: 'absolute', top: size * 0.22, transform: [{ translateY: a.interpolate({ inputRange: [0, 1], outputRange: [size * 0.35, 0] }) }] }}>
        <Svg width={size * 0.5} height={size * 0.25} viewBox="0 0 50 25"><Path d="M3 25 A22 22 0 0 1 47 25 Z" fill="none" stroke={C.lime} strokeWidth={4} /></Svg>
      </Animated.View>
      <View style={{ position: 'absolute', top: size * 0.47, width: size * 0.84, height: 4, borderRadius: 2, backgroundColor: C.lime }} />
      <View style={{ position: 'absolute', top: size * 0.57, width: size * 0.5, height: 4, borderRadius: 2, backgroundColor: C.lime }} />
      <View style={{ position: 'absolute', top: size * 0.67, width: size * 0.22, height: 4, borderRadius: 2, backgroundColor: C.lime }} />
    </View>
  );
}
export function TimePill({ h, m, onChange }: { h: number; m: number; onChange: (h: number, m: number) => void }) {
  const step = (d: number) => { let t = h * 60 + m + d; t = (t + 1440) % 1440; onChange(Math.floor(t / 60), t % 60); };
  return (
    <Row gap={6} style={{ backgroundColor: C.limeDim, borderRadius: 14, paddingLeft: 14, paddingRight: 4, height: 46 }}>
      <Text style={{ color: C.lime, fontSize: 20, fontWeight: '800', minWidth: 92 }}>{fmtTime(h, m)}</Text>
      <View>
        <Press onPress={() => step(15)} accessibilityLabel="15 minutes later" style={{ padding: 2 }}><View style={{ transform: [{ rotate: '-90deg' }] }}><Icon name="chevron" size={16} color={C.lime} /></View></Press>
        <Press onPress={() => step(-15)} accessibilityLabel="15 minutes earlier" style={{ padding: 2 }}><View style={{ transform: [{ rotate: '90deg' }] }}><Icon name="chevron" size={16} color={C.lime} /></View></Press>
      </View>
    </Row>
  );
}
export function MorningTip() {
  const nav = useNav();
  const { st, set } = useStore();
  const [h, setH] = useState(st.tip.h); const [m, setM] = useState(st.tip.m);
  const yes = async () => {
    set({ tip: { on: true, h, m } });
    await scheduleDaily('morning-tip', h, m, 'Good morning from Looks AI', 'One short tip and today’s quests are ready.');
    nav.push('Saved');
  };
  return (
    <Screen footer={<>
      <Btn title="Yes, remind me" onPress={yes} />
      <Btn title="Not now" kind="ghost" onPress={() => { set({ tip: { on: false, h, m } }); nav.push('Saved'); }} style={{ marginTop: 4 }} />
    </>}>
      <View style={{ flex: 1, alignItems: 'center', justifyContent: 'center' }}>
        <SunRise />
        <FadeUp delay={600}><T v="h1" center style={{ marginTop: 18, fontSize: 34 }}>Want one tip{'\n'}each morning?</T></FadeUp>
        <FadeUp delay={750}><T v="body" center style={{ marginTop: 10 }}>One short tip and today’s quests.{'\n'}Nothing else.</T></FadeUp>
        <FadeUp delay={900} style={{ alignSelf: 'stretch' }}>
          <Row style={[styles.card, { marginTop: 28, justifyContent: 'space-between', paddingVertical: 14 }]}>
            <Row gap={10}><Icon name="clock" size={20} color={C.text2} /><Text style={{ color: '#fff', fontSize: 17, fontWeight: '700' }}>Reminder time</Text></Row>
            <TimePill h={h} m={m} onChange={(a, b) => { setH(a); setM(b); }} />
          </Row>
        </FadeUp>
      </View>
    </Screen>
  );
}

/* ---------- Plan saved on this phone (no account) ---------- */
export function Saved() {
  const nav = useNav();
  const { st } = useStore();
  const rows: { icon: IconName; t: string; s: string }[] = [
    { icon: 'drop', t: 'Skin', s: '2 quests a day' },
    { icon: 'stand', t: 'Posture', s: '2 resets a day' },
    { icon: 'smile', t: 'Confidence', s: '3 reps a day' },
    { icon: 'glass', t: 'Water', s: `${st.bodySkipped ? 2 : Math.round((st.weightKg * 0.033) * 10) / 10} litres a day` },
  ];
  return (
    <Screen footer={<>
      <Btn title="Keep going" onPress={() => nav.push('Paywall', { onboarding: true }, 'modal')} />
      <T v="small" center style={{ marginTop: 12 }}>No account, no name needed. Delete it any time in Settings.</T>
    </>}>
      <View style={{ flex: 1, justifyContent: 'center' }}>
        <FadeUp style={{ alignItems: 'center' }}><LogoMark size={76} /></FadeUp>
        <FadeUp delay={120}><T v="h1" center style={{ marginTop: 20 }}>Your plan is saved</T></FadeUp>
        <FadeUp delay={220}><T v="body" center style={{ marginTop: 8 }}>It lives on this phone. Your streak and quests are safe here.</T></FadeUp>
        <FadeUp delay={340}>
          <Card style={{ marginTop: 26, paddingVertical: 4 }}>
            {rows.map((r, i) => (
              <Row key={r.t} style={{ paddingVertical: 13, borderBottomWidth: i < rows.length - 1 ? StyleSheet.hairlineWidth : 0, borderBottomColor: C.border }} gap={12}>
                <Icon name={r.icon} size={20} color={C.lime} />
                <Text style={{ color: '#fff', fontSize: 16, fontWeight: '700', flex: 1 }}>{r.t}</Text>
                <T v="small" style={{ fontSize: 14 }}>{r.s}</T>
              </Row>
            ))}
          </Card>
        </FadeUp>
      </View>
    </Screen>
  );
}

/* ---------- Paywall: Day 1 vs Week 8 slider (mock, no real payments) ---------- */
export function FaceSlider({ height = 300, left = IMG.day1, right = IMG.week8, leftLabel = 'Day 1', rightLabel = 'Week 8', demo = true, radius = 0 }: {
  height?: number; left?: any; right?: any; leftLabel?: string; rightLabel?: string; demo?: boolean; radius?: number;
}) {
  const { width } = useWindowDimensions();
  const [w, setW] = useState(width);
  const p = useRef(new Animated.Value(0.5)).current;
  const pv = useRef(0.5);
  const touched = useRef(false);
  useEffect(() => {
    const id = p.addListener(({ value }) => { pv.current = value; });
    if (demo && !isReduced()) {
      Animated.sequence([
        Animated.delay(500),
        Animated.timing(p, { toValue: 0.1, duration: 1100, easing: Easing.inOut(Easing.cubic), useNativeDriver: false }),
        Animated.delay(300),
        Animated.timing(p, { toValue: 0.9, duration: 1500, easing: Easing.inOut(Easing.cubic), useNativeDriver: false }),
        Animated.delay(300),
        Animated.timing(p, { toValue: 0.5, duration: 1000, easing: Easing.inOut(Easing.cubic), useNativeDriver: false }),
      ]).start();
    }
    return () => p.removeListener(id);
  }, []);
  const pan = useMemo(() => PanResponder.create({
    onStartShouldSetPanResponder: () => true,
    onMoveShouldSetPanResponder: (_, g) => Math.abs(g.dx) > 4,
    onPanResponderGrant: (e) => { touched.current = true; p.stopAnimation(); p.setValue(Math.max(0.02, Math.min(0.98, e.nativeEvent.locationX / w))); },
    onPanResponderMove: (e, g) => { p.setValue(Math.max(0.02, Math.min(0.98, (g.moveX - (width - w) / 2) / w))); },
    onPanResponderTerminationRequest: () => false,
  }), [w, width]);
  const x = p.interpolate({ inputRange: [0, 1], outputRange: [0, w] });
  return (
    <View onLayout={e => setW(e.nativeEvent.layout.width)} style={{ height, overflow: 'hidden', borderRadius: radius, backgroundColor: '#000' }} {...pan.panHandlers}
      accessible accessibilityLabel={`Slide to compare ${leftLabel} and ${rightLabel}`} accessibilityRole="adjustable">
      <Image source={left} style={StyleSheet.absoluteFill as any} resizeMode="cover" />
      <Animated.View style={{ position: 'absolute', top: 0, bottom: 0, right: 0, left: x, overflow: 'hidden' }}>
        <Animated.Image source={right} resizeMode="cover" style={{ position: 'absolute', top: 0, bottom: 0, width: w, right: 0 }} />
      </Animated.View>
      <Animated.View pointerEvents="none" style={{ position: 'absolute', top: 0, bottom: 0, width: 2, marginLeft: -1, backgroundColor: '#fff', transform: [{ translateX: x }] }}>
        <View style={{ position: 'absolute', top: height / 2 - 20, left: -19, width: 40, height: 40, borderRadius: 20, backgroundColor: '#fff', alignItems: 'center', justifyContent: 'center' }}>
          <Icon name="swap" size={20} color={C.bg} />
        </View>
      </Animated.View>
      <View pointerEvents="none" style={{ position: 'absolute', bottom: 14, left: 14 }}><Pill text={leftLabel} bg="rgba(20,26,26,0.65)" /></View>
      <View pointerEvents="none" style={{ position: 'absolute', bottom: 14, right: 14 }}><Pill text={rightLabel} color={C.lime} bg="rgba(20,26,26,0.65)" border="rgba(206,246,104,0.45)" /></View>
    </View>
  );
}

export function Paywall({ params }: { params: { onboarding?: boolean } }) {
  const nav = useNav();
  const { st, set } = useStore();
  const ins = useSafeAreaInsets();
  const { height } = useWindowDimensions();
  const pick = st.planPick;
  const close = () => { if (params?.onboarding) { set({ onboarded: true }); nav.reset('Main'); } else nav.pop(); };
  const PlanRow = ({ id, title, sub, price, badge }: { id: 'yearly' | 'monthly'; title: string; sub?: string; price: string; badge?: string }) => {
    const on = pick === id;
    return (
      <Press onPress={() => set({ planPick: id })} accessibilityLabel={`${title} ${price}`}>
        <Row style={[styles.card, { borderWidth: on ? 2 : 1, borderColor: on ? C.lime : C.border, paddingVertical: 14, marginBottom: 10 }]} gap={12}>
          <CheckDot on={on} size={26} />
          <View style={{ flex: 1 }}>
            <Row gap={8}><Text style={{ color: '#fff', fontSize: 18, fontWeight: '800' }}>{title}</Text>{badge ? <View style={{ backgroundColor: C.lime, borderRadius: R.pill, paddingHorizontal: 8, paddingVertical: 3 }}><Text style={{ color: C.limeText, fontWeight: '800', fontSize: 11 }}>{badge}</Text></View> : null}</Row>
            {sub ? <T v="small">{sub}</T> : null}
          </View>
          <Text style={{ color: '#fff', fontSize: 18, fontWeight: '800' }}>{price}</Text>
        </Row>
      </Press>
    );
  };
  return (
    <View style={{ flex: 1, backgroundColor: C.bg }}>
      <FaceSlider height={Math.min(340, height * 0.4)} />
      <LinearGradient pointerEvents="none" colors={['rgba(5,9,10,0)', C.bg]} style={{ position: 'absolute', left: 0, right: 0, top: Math.min(340, height * 0.4) - 60, height: 60 }} />
      <View style={{ position: 'absolute', top: ins.top + 8, right: 16 }}><RoundBtn icon="close" onPress={close} label="Close" bg="rgba(0,0,0,0.45)" /></View>
      <View style={{ flex: 1, paddingHorizontal: 22, paddingTop: 8, paddingBottom: Math.max(ins.bottom, 14) }}>
        <Row gap={6} style={{ justifyContent: 'center' }}><LogoMark size={20} /><Text style={{ color: C.lime, fontWeight: '800' }}>Looks AI Plus</Text></Row>
        <T v="h1" center style={{ marginTop: 6, marginBottom: 14 }}>Become the after</T>
        <PlanRow id="yearly" title="Yearly" sub="$0.77 a week" price="$39.99" badge="Best value" />
        <PlanRow id="monthly" title="Monthly" price="$9.99" />
        <View style={{ flex: 1 }} />
        <Btn title="Start my glow-up" shine onPress={() => nav.push('FreeTrial', { onboarding: params?.onboarding })} />
        <T v="small" center style={{ marginTop: 10 }}>Cancel in 2 taps. No hidden fees.</T>
        <Row style={{ justifyContent: 'center', marginTop: 6 }} gap={14}>
          <Press onPress={() => nav.push('Restored')} accessibilityLabel="Restore purchase"><T v="small" style={{ color: C.text2 }}>Restore</T></Press>
          <T v="small">·</T><T v="small" style={{ color: C.text2 }}>Terms</T><T v="small">·</T><T v="small" style={{ color: C.text2 }}>Privacy</T>
        </Row>
        <T v="small" center style={{ marginTop: 6, fontSize: 11 }}>Preview prices. This build takes no payments.</T>
      </View>
    </View>
  );
}

export function FreeTrial({ params }: { params: { onboarding?: boolean } }) {
  const nav = useNav();
  const { st, set } = useStore();
  const yearly = st.planPick === 'yearly';
  const today = new Date(); const remind = addDays(today, 5); const ends = addDays(today, 7);
  const price = yearly ? '$39.99 a year' : '$9.99 a month';
  const steps = [
    { icon: 'unlock' as IconName, over: `TODAY · ${fmtShort(today).toUpperCase()}`, t: 'Full access starts', s: 'Every quest, lesson and routine, plus your weekly report.', on: true },
    { icon: 'bell' as IconName, over: fmtShort(remind).toUpperCase(), t: 'We remind you', s: 'A notification 2 days before you pay.' },
    { icon: 'star' as IconName, over: fmtShort(ends).toUpperCase(), t: 'Trial ends', s: yearly ? '$39.99 for the year. That is $0.77 a week.' : '$9.99 a month after that.' },
  ];
  return (
    <Screen footer={<>
      <Btn title="Start free trial" onPress={() => { set({ plan: 'trial', trialStart: dayKey() }); nav.push('TrialStarted', params); }} />
      <T v="small" center style={{ marginTop: 10 }}>No charge today. Cancel before {fmtShort(ends)} and you pay nothing.</T>
      <T v="small" center style={{ fontSize: 11, marginTop: 4 }}>Mock checkout: nothing is charged in this build.</T>
    </>}>
      <Row style={{ height: 48, marginBottom: 8 }}><RoundBtn icon="back" onPress={nav.pop} label="Back" /></Row>
      <Title over={`LOOKS AI PLUS · ${yearly ? 'YEARLY' : 'MONTHLY'}`} title="How your free trial works" sub={`7 days free, then ${price}. We remind you before you pay.`} />
      <Card style={{ paddingVertical: 18 }}>
        {steps.map((s, i) => (
          <FadeUp key={i} delay={i * 150}>
            <Row style={{ alignItems: 'flex-start' }} gap={14}>
              <View style={{ alignItems: 'center' }}>
                <View style={{ width: 40, height: 40, borderRadius: 20, backgroundColor: s.on ? C.lime : 'rgba(255,255,255,0.1)', alignItems: 'center', justifyContent: 'center' }}><Icon name={s.icon} size={18} color={s.on ? C.limeText : '#fff'} /></View>
                {i < steps.length - 1 ? <View style={{ width: 2, height: 46, backgroundColor: i === 0 ? C.lime : C.border }} /> : null}
              </View>
              <View style={{ flex: 1, paddingBottom: 12 }}>
                <Text style={{ color: s.on ? C.lime : C.text3, fontSize: 12, fontWeight: '800', letterSpacing: 1 }}>{s.over}</Text>
                <T v="h3" style={{ marginTop: 2 }}>{s.t}</T>
                <T v="small" style={{ fontSize: 14, marginTop: 2 }}>{s.s}</T>
              </View>
            </Row>
          </FadeUp>
        ))}
      </Card>
    </Screen>
  );
}

export function TrialStarted() {
  const nav = useNav();
  const { st, set } = useStore();
  const today = new Date();
  const rows: [IconName, string, string, string][] = [['unlock', 'Full access', 'Today', C.lime], ['bell', 'Reminder', fmtShort(addDays(today, 5)), C.teal], ['card', 'First charge', fmtShort(addDays(today, 7)), C.amber]];
  return (
    <Screen footer={<>
      <Btn title="Start my day" onPress={() => { set({ onboarded: true }); nav.reset('Main'); }} />
      <Row style={{ justifyContent: 'center', marginTop: 12 }} gap={6}><Icon name="info" size={13} color={C.text3} /><T v="small">Manage it any time in Profile › Plan and billing</T></Row>
    </>}>
      <View style={{ flex: 1, justifyContent: 'center' }}>
        <Confetti />
        <FadeUp style={{ alignItems: 'center' }}>
          <View style={{ width: 110, height: 110, borderRadius: 55, backgroundColor: C.limeDim, borderWidth: 1, borderColor: 'rgba(206,246,104,0.4)', alignItems: 'center', justifyContent: 'center' }}>
            <Sparkle size={64} />
          </View>
        </FadeUp>
        <FadeUp delay={150}><T v="h1" center style={{ marginTop: 22 }}>You're in{st.name ? `, ${st.name}` : ''}</T></FadeUp>
        <FadeUp delay={250}><T v="body" center style={{ marginTop: 8 }}>Your free trial has started. Here's what happens next.</T></FadeUp>
        <FadeUp delay={400}>
          <Card style={{ marginTop: 24, paddingVertical: 4 }}>
            {rows.map(([ic, t, d, col], i) => (
              <Row key={t} style={{ paddingVertical: 13, borderBottomWidth: i < 2 ? StyleSheet.hairlineWidth : 0, borderBottomColor: C.border }} gap={12}>
                <IconTile name={ic} color={col} size={34} />
                <Text style={{ color: '#fff', fontSize: 16, flex: 1 }}>{t}</Text>
                <Text style={{ color: i === 0 ? C.lime : C.text2, fontWeight: i === 0 ? '800' : '500' }}>{d}</Text>
              </Row>
            ))}
          </Card>
        </FadeUp>
      </View>
    </Screen>
  );
}

const styles = StyleSheet.create({
  card: { backgroundColor: C.card, borderRadius: R.lg, borderWidth: 1, borderColor: C.border, paddingHorizontal: 16, paddingVertical: 12 },
  num: { position: 'absolute', top: 12, left: 12, width: 32, height: 32, borderRadius: 16, backgroundColor: C.lime, alignItems: 'center', justifyContent: 'center' },
  numSm: { width: 28, height: 28, borderRadius: 14, backgroundColor: C.lime, alignItems: 'center', justifyContent: 'center' },
});
