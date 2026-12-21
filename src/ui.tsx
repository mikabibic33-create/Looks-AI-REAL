import React, { useEffect, useRef, useState } from 'react';
import {
  Animated, Easing, Image, ImageSourcePropType, Platform, Pressable, ScrollView, StyleProp, StyleSheet, Text,
  TextStyle, View, ViewStyle,
} from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import Svg, { Circle, Path, Line, Rect, Polyline } from 'react-native-svg';
import * as Haptics from 'expo-haptics';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { C, GLOW, R, font, native } from './theme';

export const haptic = (kind: 'light' | 'medium' | 'success' = 'light') => {
  if (Platform.OS === 'web') return;
  try {
    if (kind === 'success') Haptics.notificationAsync(Haptics.NotificationFeedbackType.Success);
    else Haptics.impactAsync(kind === 'medium' ? Haptics.ImpactFeedbackStyle.Medium : Haptics.ImpactFeedbackStyle.Light);
  } catch {}
};

/* ---------- motion helpers ---------- */

const reduceMotion = { current: false };
export const setReduceMotion = (v: boolean) => { reduceMotion.current = v; };
export const isReduced = () => reduceMotion.current;

/** Tweens a number on every frame; returns the current value (state). */
export function useTween(target: number, duration = 900, delay = 0, easing: (t: number) => number = easeOutCubic) {
  const [v, setV] = useState(reduceMotion.current ? target : 0);
  const from = useRef(reduceMotion.current ? target : 0);
  useEffect(() => {
    if (reduceMotion.current) { setV(target); from.current = target; return; }
    let raf = 0; let start = 0; const a = from.current; let alive = true;
    const t0 = setTimeout(() => {
      const step = (ts: number) => {
        if (!alive) return;
        if (!start) start = ts;
        const p = Math.min(1, (ts - start) / duration);
        const val = a + (target - a) * easing(p);
        from.current = val; setV(val);
        if (p < 1) raf = requestAnimationFrame(step);
      };
      raf = requestAnimationFrame(step);
    }, delay);
    return () => { alive = false; clearTimeout(t0); cancelAnimationFrame(raf); };
  }, [target]);
  return v;
}
export const easeOutCubic = (t: number) => 1 - Math.pow(1 - t, 3);
export const easeInOut = (t: number) => (t < 0.5 ? 4 * t * t * t : 1 - Math.pow(-2 * t + 2, 3) / 2);

/** Fades and lifts children in once. */
export function FadeUp({ delay = 0, dy = 16, style, children, duration = 450 }: { delay?: number; dy?: number; style?: StyleProp<ViewStyle>; children: React.ReactNode; duration?: number }) {
  const a = useRef(new Animated.Value(reduceMotion.current ? 1 : 0)).current;
  useEffect(() => {
    if (reduceMotion.current) return;
    Animated.timing(a, { toValue: 1, duration, delay, easing: Easing.out(Easing.cubic), useNativeDriver: native }).start();
  }, []);
  return (
    <Animated.View style={[style, { opacity: a, transform: [{ translateY: a.interpolate({ inputRange: [0, 1], outputRange: [dy, 0] }) }] }]}>
      {children}
    </Animated.View>
  );
}

const OUTER_KEYS = ['flex', 'flexGrow', 'flexShrink', 'flexBasis', 'alignSelf', 'width', 'minWidth', 'maxWidth',
  'margin', 'marginTop', 'marginBottom', 'marginLeft', 'marginRight', 'marginHorizontal', 'marginVertical',
  'position', 'top', 'left', 'right', 'bottom', 'zIndex'] as const;
/** Pressable that gives a gentle press (scale .98) and a light tap. */
export function Press({ onPress, style, children, scale = 0.98, disabled, hapticKind = 'light', accessibilityLabel, hitSlop }: {
  onPress?: () => void; style?: StyleProp<ViewStyle>; children: React.ReactNode; scale?: number; disabled?: boolean;
  hapticKind?: 'light' | 'medium' | 'success' | null; accessibilityLabel?: string; hitSlop?: number;
}) {
  const s = useRef(new Animated.Value(1)).current;
  const to = (v: number) => Animated.spring(s, { toValue: v, useNativeDriver: native, speed: 40, bounciness: v === 1 ? 6 : 0 }).start();
  // Layout props (flex, width, margins, position) must sit on the touchable itself,
  // or a Press inside a row shrinks to its content instead of stretching.
  const outer: any = {}; const inner: any = { ...(StyleSheet.flatten(style) ?? {}) };
  for (const k of OUTER_KEYS) if (inner[k] !== undefined) { outer[k] = inner[k]; delete inner[k]; }
  if (outer.flex !== undefined) inner.flexGrow = 1; // fill the stretched touchable without collapsing its height
  return (
    <Pressable style={outer}
      accessibilityRole="button" accessibilityLabel={accessibilityLabel} disabled={disabled} hitSlop={hitSlop}
      onPressIn={() => to(scale)} onPressOut={() => to(1)}
      onPress={() => { if (hapticKind) haptic(hapticKind); onPress?.(); }}
    >
      <Animated.View style={[inner, { transform: [{ scale: s }] }, disabled && { opacity: 0.45 }]}>{children}</Animated.View>
    </Pressable>
  );
}

/* ---------- layout ---------- */

/** Fills the parent. Use for images: on web an Image without an explicit width/height
 *  falls back to the picture's own pixel size, so absoluteFill alone is not enough. */
export const FILL = { position: 'absolute', top: 0, left: 0, right: 0, bottom: 0, width: '100%', height: '100%' } as const;

export function Glow({ height = 340, colors = GLOW }: { height?: number; colors?: readonly [string, string, ...string[]] }) {
  return (
    <View pointerEvents="none" style={[StyleSheet.absoluteFill, { height }]}>
      <LinearGradient colors={colors as any} start={{ x: 0, y: 0 }} end={{ x: 0.6, y: 1 }} style={{ flex: 1 }} />
      {/* Fade the bottom edge into the page so the glow never ends in a hard line. */}
      <LinearGradient colors={['rgba(5,9,10,0)', C.bg]} style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: height * 0.55 }} />
    </View>
  );
}

export function Screen({ children, scroll = false, glow = true, pad = true, footer, style, bg = C.bg, contentStyle }: {
  children: React.ReactNode; scroll?: boolean; glow?: boolean; pad?: boolean; footer?: React.ReactNode;
  style?: StyleProp<ViewStyle>; bg?: string; contentStyle?: StyleProp<ViewStyle>;
}) {
  const ins = useSafeAreaInsets();
  const padH = pad ? 22 : 0;
  const body = scroll ? (
    <ScrollView style={{ flex: 1 }} contentContainerStyle={[{ paddingHorizontal: padH, paddingTop: ins.top + 8, paddingBottom: footer ? 24 : ins.bottom + 110 }, contentStyle]} showsVerticalScrollIndicator={false}>
      {children}
    </ScrollView>
  ) : (
    <View style={[{ flex: 1, paddingHorizontal: padH, paddingTop: ins.top + 8 }, contentStyle]}>{children}</View>
  );
  return (
    <View style={[{ flex: 1, backgroundColor: bg }, style]}>
      {glow && <Glow />}
      {body}
      {footer ? <View style={{ paddingHorizontal: 22, paddingBottom: Math.max(ins.bottom, 14) + 6, paddingTop: 8 }}>{footer}</View> : null}
    </View>
  );
}

export function Row({ children, style, gap = 10 }: { children: React.ReactNode; style?: StyleProp<ViewStyle>; gap?: number }) {
  return <View style={[{ flexDirection: 'row', alignItems: 'center', gap }, style]}>{children}</View>;
}

export function Card({ children, style, hi }: { children: React.ReactNode; style?: StyleProp<ViewStyle>; hi?: boolean }) {
  return <View style={[s.card, hi && { borderColor: C.lime, borderWidth: 1.5 }, style]}>{children}</View>;
}

export function T({ children, style, v = 'body', numberOfLines, center }: { children: React.ReactNode; style?: StyleProp<TextStyle>; v?: keyof typeof font; numberOfLines?: number; center?: boolean }) {
  return <Text numberOfLines={numberOfLines} style={[font[v], center && { textAlign: 'center' }, style]}>{children}</Text>;
}

/* ---------- buttons ---------- */

export function Btn({ title, onPress, kind = 'primary', icon, style, disabled, shine, small }: {
  title: string; onPress?: () => void; kind?: 'primary' | 'secondary' | 'ghost' | 'danger' | 'white' | 'outline';
  icon?: IconName; style?: StyleProp<ViewStyle>; disabled?: boolean; shine?: boolean; small?: boolean;
}) {
  const bg = kind === 'primary' ? C.lime : kind === 'secondary' ? 'rgba(255,255,255,0.08)' : kind === 'danger' ? 'rgba(242,114,107,0.12)' : kind === 'white' ? '#fff' : 'transparent';
  const fg = kind === 'primary' || kind === 'white' ? C.limeText : kind === 'danger' ? C.danger : kind === 'ghost' ? C.text2 : C.text;
  const border = kind === 'secondary' ? C.border : kind === 'danger' ? 'rgba(242,114,107,0.35)' : kind === 'outline' ? C.borderHi : 'transparent';
  return (
    <Press onPress={onPress} disabled={disabled} accessibilityLabel={title} hapticKind={kind === 'primary' ? 'medium' : 'light'}
      style={[{ height: small ? 44 : 58, borderRadius: R.pill, backgroundColor: bg, borderWidth: 1, borderColor: border, alignItems: 'center', justifyContent: 'center', flexDirection: 'row', gap: 8, overflow: 'hidden' }, style]}>
      {icon ? <Icon name={icon} size={18} color={fg} /> : null}
      <Text style={{ color: fg, fontSize: small ? 15 : 17, fontWeight: kind === 'ghost' ? '600' : '700' }}>{title}</Text>
      {shine ? <Shine /> : null}
    </Press>
  );
}

function Shine() {
  const x = useRef(new Animated.Value(0)).current;
  useEffect(() => {
    if (reduceMotion.current) return;
    const loop = Animated.loop(Animated.sequence([
      Animated.delay(1400),
      Animated.timing(x, { toValue: 1, duration: 1100, easing: Easing.inOut(Easing.quad), useNativeDriver: native }),
      Animated.timing(x, { toValue: 0, duration: 0, useNativeDriver: native }),
    ]));
    loop.start(); return () => loop.stop();
  }, []);
  return (
    <Animated.View pointerEvents="none" style={{ position: 'absolute', top: 0, bottom: 0, width: 80, left: 0, transform: [{ translateX: x.interpolate({ inputRange: [0, 1], outputRange: [-120, 420] }) }, { skewX: '-20deg' }] }}>
      <LinearGradient colors={['rgba(255,255,255,0)', 'rgba(255,255,255,0.55)', 'rgba(255,255,255,0)']} start={{ x: 0, y: 0.5 }} end={{ x: 1, y: 0.5 }} style={{ flex: 1 }} />
    </Animated.View>
  );
}

export function RoundBtn({ icon, onPress, size = 44, label, bg = 'rgba(255,255,255,0.10)', color = C.text }: { icon: IconName; onPress?: () => void; size?: number; label: string; bg?: string; color?: string }) {
  return (
    <Press onPress={onPress} accessibilityLabel={label} scale={0.94} hitSlop={6}
      style={{ width: size, height: size, borderRadius: size / 2, backgroundColor: bg, borderWidth: 1, borderColor: C.border, alignItems: 'center', justifyContent: 'center' }}>
      <Icon name={icon} size={size * 0.45} color={color} />
    </Press>
  );
}

/* ---------- top bars ---------- */

export function StepBar({ step, total, onBack, label = true }: { step: number; total: number; onBack?: () => void; label?: boolean }) {
  const p = useTween(step / total, 500);
  return (
    <Row style={{ height: 48, marginBottom: 10 }} gap={14}>
      {onBack ? <RoundBtn icon="back" onPress={onBack} label="Back" /> : <View style={{ width: 44 }} />}
      <View style={{ flex: 1, height: 6, borderRadius: 3, backgroundColor: 'rgba(255,255,255,0.10)', overflow: 'hidden' }}>
        <View style={{ width: `${p * 100}%`, height: 6, borderRadius: 3, backgroundColor: C.lime }} />
      </View>
      {label ? <Text style={{ color: C.text3, fontSize: 13, fontWeight: '600', minWidth: 72, textAlign: 'right' }}>Step {step} of {total}</Text> : null}
    </Row>
  );
}

export function NavBar({ title, onBack, right, close }: { title?: string; onBack?: () => void; right?: React.ReactNode; close?: boolean }) {
  return (
    <Row style={{ height: 48, marginBottom: 8, justifyContent: 'space-between' }}>
      {onBack ? <RoundBtn icon={close ? 'close' : 'back'} onPress={onBack} label={close ? 'Close' : 'Back'} /> : <View style={{ width: 44 }} />}
      {title ? <Text style={{ color: C.text, fontSize: 17, fontWeight: '700' }} numberOfLines={1}>{title}</Text> : <View />}
      {right ?? <View style={{ width: 44 }} />}
    </Row>
  );
}

/* ---------- small pieces ---------- */

export function Pill({ text, icon, color = C.text, bg = 'rgba(255,255,255,0.08)', border = C.border, style, iconColor }: { text: string; icon?: IconName; color?: string; bg?: string; border?: string; style?: StyleProp<ViewStyle>; iconColor?: string }) {
  return (
    <View style={[{ flexDirection: 'row', alignItems: 'center', gap: 6, paddingHorizontal: 12, height: 32, borderRadius: R.pill, backgroundColor: bg, borderWidth: 1, borderColor: border, alignSelf: 'flex-start' }, style]}>
      {icon ? <Icon name={icon} size={15} color={iconColor ?? color} /> : null}
      <Text style={{ color, fontSize: 13, fontWeight: '700' }}>{text}</Text>
    </View>
  );
}

export function Tag({ text, style }: { text: string; style?: StyleProp<ViewStyle> }) {
  return (
    <View style={[{ backgroundColor: C.lime, borderRadius: R.pill, paddingHorizontal: 12, height: 28, justifyContent: 'center', alignSelf: 'flex-start' }, style]}>
      <Text style={{ color: C.limeText, fontWeight: '800', fontSize: 12, letterSpacing: 0.6 }}>{text}</Text>
    </View>
  );
}

export function CheckDot({ on, size = 28, ring = true }: { on: boolean; size?: number; ring?: boolean }) {
  const a = useRef(new Animated.Value(on ? 1 : 0)).current;
  useEffect(() => {
    Animated.spring(a, { toValue: on ? 1 : 0, useNativeDriver: native, speed: 18, bounciness: 12 }).start();
  }, [on]);
  return (
    <View style={{ width: size, height: size, borderRadius: size / 2, borderWidth: ring ? 2 : 0, borderColor: on ? C.lime : 'rgba(255,255,255,0.45)', backgroundColor: 'rgba(0,0,0,0.25)', alignItems: 'center', justifyContent: 'center' }}>
      <Animated.View style={{ position: 'absolute', width: size, height: size, borderRadius: size / 2, backgroundColor: C.lime, alignItems: 'center', justifyContent: 'center', opacity: a, transform: [{ scale: a.interpolate({ inputRange: [0, 1], outputRange: [0.4, 1] }) }] }}>
        <Icon name="check" size={size * 0.58} color={C.limeText} />
      </Animated.View>
    </View>
  );
}

export function Toggle({ on, onChange, label }: { on: boolean; onChange: (v: boolean) => void; label: string }) {
  const a = useRef(new Animated.Value(on ? 1 : 0)).current;
  useEffect(() => { Animated.spring(a, { toValue: on ? 1 : 0, useNativeDriver: false, speed: 20, bounciness: 6 }).start(); }, [on]);
  return (
    <Pressable accessibilityRole="switch" accessibilityState={{ checked: on }} accessibilityLabel={label} onPress={() => { haptic(); onChange(!on); }} hitSlop={8}>
      <Animated.View style={{ width: 56, height: 34, borderRadius: 17, padding: 3, backgroundColor: a.interpolate({ inputRange: [0, 1], outputRange: ['rgba(255,255,255,0.16)', C.lime] }) as any }}>
        <Animated.View style={{ width: 28, height: 28, borderRadius: 14, backgroundColor: '#fff', transform: [{ translateX: a.interpolate({ inputRange: [0, 1], outputRange: [0, 22] }) }] }} />
      </Animated.View>
    </Pressable>
  );
}

export function Segmented<V extends string | number>({ options, value, onChange, style }: { options: { v: V; label: string }[]; value: V; onChange: (v: V) => void; style?: StyleProp<ViewStyle> }) {
  return (
    <View style={[{ flexDirection: 'row', backgroundColor: 'rgba(255,255,255,0.06)', borderRadius: R.pill, borderWidth: 1, borderColor: C.border, padding: 4 }, style]}>
      {options.map(o => {
        const on = o.v === value;
        return (
          <Press key={String(o.v)} onPress={() => onChange(o.v)} style={{ flex: 1 }} accessibilityLabel={o.label} scale={0.97}>
            <View style={{ height: 40, borderRadius: R.pill, backgroundColor: on ? C.lime : 'transparent', alignItems: 'center', justifyContent: 'center' }}>
              <Text style={{ color: on ? C.limeText : C.text, fontWeight: '700', fontSize: 15 }}>{o.label}</Text>
            </View>
          </Press>
        );
      })}
    </View>
  );
}

export function Bar({ value, color = C.lime, height = 6, style }: { value: number; color?: string; height?: number; style?: StyleProp<ViewStyle> }) {
  const v = useTween(Math.max(0, Math.min(1, value)), 700);
  return (
    <View style={[{ height, borderRadius: height / 2, backgroundColor: 'rgba(255,255,255,0.10)', overflow: 'hidden' }, style]}>
      <View style={{ width: `${v * 100}%`, height, borderRadius: height / 2, backgroundColor: color }} />
    </View>
  );
}

export function Ring({ value, size = 120, stroke = 12, color = C.lime, track = 'rgba(255,255,255,0.10)', children, duration = 900, delay = 0 }: {
  value: number; size?: number; stroke?: number; color?: string; track?: string; children?: React.ReactNode; duration?: number; delay?: number;
}) {
  const v = useTween(Math.max(0, Math.min(1, value)), duration, delay);
  const r = (size - stroke) / 2; const c = 2 * Math.PI * r;
  return (
    <View style={{ width: size, height: size, alignItems: 'center', justifyContent: 'center' }}>
      <Svg width={size} height={size} style={StyleSheet.absoluteFill as any}>
        <Circle cx={size / 2} cy={size / 2} r={r} stroke={track} strokeWidth={stroke} fill="none" />
        <Circle cx={size / 2} cy={size / 2} r={r} stroke={color} strokeWidth={stroke} fill="none" strokeLinecap="round"
          strokeDasharray={`${c} ${c}`} strokeDashoffset={c * (1 - v)} transform={`rotate(-90 ${size / 2} ${size / 2})`} />
      </Svg>
      {children}
    </View>
  );
}

export function Spinner({ size = 22, color = C.lime }: { size?: number; color?: string }) {
  const a = useRef(new Animated.Value(0)).current;
  useEffect(() => { const l = Animated.loop(Animated.timing(a, { toValue: 1, duration: 900, easing: Easing.linear, useNativeDriver: native })); l.start(); return () => l.stop(); }, []);
  return (
    <Animated.View style={{ width: size, height: size, transform: [{ rotate: a.interpolate({ inputRange: [0, 1], outputRange: ['0deg', '360deg'] }) }] }}>
      <Svg width={size} height={size}><Circle cx={size / 2} cy={size / 2} r={size / 2 - 2} stroke={color} strokeWidth={2.5} fill="none" strokeDasharray={`${size * 2} ${size * 4}`} strokeLinecap="round" /></Svg>
    </Animated.View>
  );
}

export function Stepper({ value, onMinus, onPlus, label }: { value: string; onMinus: () => void; onPlus: () => void; label: string }) {
  return (
    <Row gap={6} style={{ backgroundColor: 'rgba(255,255,255,0.06)', borderRadius: R.pill, borderWidth: 1, borderColor: C.border, padding: 3 }}>
      <RoundBtn icon="minus" size={32} onPress={onMinus} label={`Less ${label}`} />
      <Text style={{ color: C.text, fontWeight: '700', fontSize: 14, minWidth: 72, textAlign: 'center' }}>{value}</Text>
      <RoundBtn icon="plus" size={32} onPress={onPlus} label={`More ${label}`} />
    </Row>
  );
}

export function IconTile({ name, color = C.lime, bg, size = 40 }: { name: IconName; color?: string; bg?: string; size?: number }) {
  return (
    <View style={{ width: size, height: size, borderRadius: 12, backgroundColor: bg ?? color + '22', alignItems: 'center', justifyContent: 'center' }}>
      <Icon name={name} size={size * 0.5} color={color} />
    </View>
  );
}

export function ListRow({ icon, iconColor, title, sub, right, onPress, last }: { icon?: IconName; iconColor?: string; title: string; sub?: string; right?: React.ReactNode; onPress?: () => void; last?: boolean }) {
  const inner = (
    <Row style={{ paddingVertical: 14, borderBottomWidth: last ? 0 : StyleSheet.hairlineWidth, borderBottomColor: C.border }} gap={14}>
      {icon ? <IconTile name={icon} color={iconColor} /> : null}
      <View style={{ flex: 1 }}>
        <Text style={{ color: C.text, fontSize: 16, fontWeight: '600' }}>{title}</Text>
        {sub ? <Text style={{ color: C.text3, fontSize: 13, marginTop: 2 }}>{sub}</Text> : null}
      </View>
      {right}
      {onPress && !right ? <Icon name="chevron" size={16} color={C.text3} /> : null}
    </Row>
  );
  return onPress ? <Press onPress={onPress} accessibilityLabel={title}>{inner}</Press> : inner;
}

/** Floating "+10 XP" that rises and fades. */
export function XPFloat({ text = '+10 XP', trigger }: { text?: string; trigger: number }) {
  const a = useRef(new Animated.Value(0)).current;
  useEffect(() => {
    if (!trigger) return;
    a.setValue(0);
    Animated.timing(a, { toValue: 1, duration: 1100, easing: Easing.out(Easing.cubic), useNativeDriver: native }).start();
  }, [trigger]);
  if (!trigger) return null;
  return (
    <Animated.View pointerEvents="none" style={{ position: 'absolute', alignSelf: 'center', top: '40%', opacity: a.interpolate({ inputRange: [0, 0.15, 0.75, 1], outputRange: [0, 1, 1, 0] }), transform: [{ translateY: a.interpolate({ inputRange: [0, 1], outputRange: [10, -60] }) }, { scale: a.interpolate({ inputRange: [0, 0.2, 1], outputRange: [0.6, 1.1, 1] }) }] }}>
      <Pill text={text} icon="bolt" color={C.limeText} bg={C.lime} border={C.lime} />
    </Animated.View>
  );
}

/** Simple confetti burst from a point. */
export function Confetti({ count = 26, trigger = 1, colors = [C.lime, C.teal, '#fff', C.amber] }: { count?: number; trigger?: number; colors?: string[] }) {
  const parts = useRef(Array.from({ length: count }, (_, i) => ({
    a: new Animated.Value(0), dx: (Math.random() - 0.5) * 320, dy: -80 - Math.random() * 220, rot: Math.random() * 720 - 360,
    c: colors[i % colors.length], w: 5 + Math.random() * 5, h: 10 + Math.random() * 8,
  }))).current;
  useEffect(() => {
    if (!trigger || reduceMotion.current) return;
    parts.forEach((p, i) => { p.a.setValue(0); Animated.timing(p.a, { toValue: 1, duration: 1400 + Math.random() * 600, delay: i * 12, easing: Easing.out(Easing.quad), useNativeDriver: native }).start(); });
  }, [trigger]);
  return (
    <View pointerEvents="none" style={{ position: 'absolute', left: '50%', top: '30%' }}>
      {parts.map((p, i) => (
        <Animated.View key={i} style={{
          position: 'absolute', width: p.w, height: p.h, borderRadius: 2, backgroundColor: p.c,
          opacity: p.a.interpolate({ inputRange: [0, 0.1, 0.8, 1], outputRange: [0, 1, 1, 0] }),
          transform: [
            { translateX: p.a.interpolate({ inputRange: [0, 1], outputRange: [0, p.dx] }) },
            { translateY: p.a.interpolate({ inputRange: [0, 0.5, 1], outputRange: [0, p.dy, p.dy + 260] }) },
            { rotate: p.a.interpolate({ inputRange: [0, 1], outputRange: ['0deg', `${p.rot}deg`] }) },
          ],
        }} />
      ))}
    </View>
  );
}

/* ---------- icons ---------- */

const PNG: Record<string, ImageSourcePropType> = {
  bars: require('../assets/icons/bars.png'), bolt: require('../assets/icons/bolt.png'), book: require('../assets/icons/book.png'),
  bowl: require('../assets/icons/bowl.png'), bust: require('../assets/icons/bust.png'), cal: require('../assets/icons/cal.png'),
  cam: require('../assets/icons/cam.png'), drop: require('../assets/icons/drop.png'), flame: require('../assets/icons/flame.png'),
  glass: require('../assets/icons/glass.png'), home: require('../assets/icons/home.png'), leaf: require('../assets/icons/leaf.png'),
  lock: require('../assets/icons/lock.png'), mail: require('../assets/icons/mail.png'), moon: require('../assets/icons/moon.png'),
  rocket: require('../assets/icons/rocket.png'), smile: require('../assets/icons/smile.png'), spark: require('../assets/icons/spark.png'),
  stand: require('../assets/icons/stand.png'), sun: require('../assets/icons/sun.png'), timer: require('../assets/icons/timer.png'),
  trophy: require('../assets/icons/trophy.png'),
};

export type IconName =
  | 'bars' | 'bolt' | 'book' | 'bowl' | 'bust' | 'cal' | 'cam' | 'drop' | 'flame' | 'glass' | 'home' | 'leaf' | 'lock' | 'mail'
  | 'moon' | 'rocket' | 'smile' | 'spark' | 'stand' | 'sun' | 'timer' | 'trophy'
  | 'back' | 'close' | 'check' | 'chevron' | 'plus' | 'minus' | 'snow' | 'gear' | 'play' | 'pause' | 'share' | 'pencil' | 'flip'
  | 'gallery' | 'wifioff' | 'heart' | 'bell' | 'card' | 'eye' | 'scissors' | 'info' | 'retry' | 'list' | 'next' | 'prev' | 'swap'
  | 'alert' | 'user' | 'fork' | 'unlock' | 'star' | 'clock' | 'x' | 'bulb';

export function Icon({ name, size = 20, color = C.text }: { name: IconName; size?: number; color?: string }) {
  if (PNG[name]) return <Image source={PNG[name]} style={{ width: size, height: size, tintColor: color }} resizeMode="contain" />;
  const sw = 2;
  const p = { stroke: color, strokeWidth: sw, fill: 'none', strokeLinecap: 'round' as const, strokeLinejoin: 'round' as const };
  let el: React.ReactNode = null;
  switch (name) {
    case 'back': el = <Polyline points="15,5 8,12 15,19" {...p} />; break;
    case 'chevron': el = <Polyline points="9,5 16,12 9,19" {...p} />; break;
    case 'close': case 'x': el = <><Line x1="6" y1="6" x2="18" y2="18" {...p} /><Line x1="18" y1="6" x2="6" y2="18" {...p} /></>; break;
    case 'check': el = <Polyline points="5,12.5 10,17 19,7.5" {...p} strokeWidth={2.6} />; break;
    case 'plus': el = <><Line x1="12" y1="5" x2="12" y2="19" {...p} /><Line x1="5" y1="12" x2="19" y2="12" {...p} /></>; break;
    case 'minus': el = <Line x1="5" y1="12" x2="19" y2="12" {...p} />; break;
    case 'snow': el = <><Line x1="12" y1="3" x2="12" y2="21" {...p} /><Line x1="4.2" y1="7.5" x2="19.8" y2="16.5" {...p} /><Line x1="4.2" y1="16.5" x2="19.8" y2="7.5" {...p} /><Polyline points="9.5,4.5 12,7 14.5,4.5" {...p} /><Polyline points="9.5,19.5 12,17 14.5,19.5" {...p} /></>; break;
    case 'gear': el = <><Circle cx="12" cy="12" r="3.2" {...p} /><Path d="M12 2.8v2.4M12 18.8v2.4M2.8 12h2.4M18.8 12h2.4M5.5 5.5l1.7 1.7M16.8 16.8l1.7 1.7M5.5 18.5l1.7-1.7M16.8 7.2l1.7-1.7" {...p} /></>; break;
    case 'play': el = <Path d="M8 5.5v13l10.5-6.5z" fill={color} stroke={color} strokeWidth={1.5} strokeLinejoin="round" />; break;
    case 'pause': el = <><Rect x="7" y="5.5" width="3.5" height="13" rx="1" fill={color} /><Rect x="13.5" y="5.5" width="3.5" height="13" rx="1" fill={color} /></>; break;
    case 'next': el = <><Path d="M5 6.5v11l7-5.5z" fill={color} /><Path d="M12 6.5v11l7-5.5z" fill={color} /></>; break;
    case 'prev': el = <><Path d="M19 6.5v11l-7-5.5z" fill={color} /><Path d="M12 6.5v11l-7-5.5z" fill={color} /></>; break;
    case 'share': el = <><Path d="M12 3v12" {...p} /><Polyline points="7.5,7.5 12,3 16.5,7.5" {...p} /><Path d="M5 12v7a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2v-7" {...p} /></>; break;
    case 'pencil': el = <Path d="M4 20l4.2-1 10.6-10.6a2 2 0 0 0-3.2-3.2L5 15.8z" {...p} />; break;
    case 'flip': case 'retry': el = <><Path d="M20 12a8 8 0 1 1-2.4-5.7" {...p} /><Polyline points="20,4 20,9 15,9" {...p} /></>; break;
    case 'swap': el = <><Polyline points="7,4 4,7 7,10" {...p} /><Line x1="4" y1="7" x2="17" y2="7" {...p} /><Polyline points="17,14 20,17 17,20" {...p} /><Line x1="20" y1="17" x2="7" y2="17" {...p} /></>; break;
    case 'gallery': el = <><Rect x="3.5" y="5" width="17" height="14" rx="3" {...p} /><Circle cx="9" cy="10" r="1.6" {...p} /><Polyline points="5,17 10,12.5 13,15 15.5,13 20,17" {...p} /></>; break;
    case 'wifioff': el = <><Path d="M2.5 9a14 14 0 0 1 19 0M5.5 12.3a9.5 9.5 0 0 1 13 0M8.6 15.5a5 5 0 0 1 6.8 0" {...p} /><Circle cx="12" cy="19" r="1" fill={color} /><Line x1="4" y1="3.5" x2="20" y2="20.5" {...p} /></>; break;
    case 'heart': el = <Path d="M12 20s-7.5-4.6-7.5-10.2A4.3 4.3 0 0 1 12 7.2a4.3 4.3 0 0 1 7.5 2.6C19.5 15.4 12 20 12 20z" {...p} />; break;
    case 'bell': el = <><Path d="M6 16V11a6 6 0 0 1 12 0v5l1.5 2h-15z" {...p} /><Path d="M10 20.5a2 2 0 0 0 4 0" {...p} /></>; break;
    case 'card': el = <><Rect x="3" y="5.5" width="18" height="13" rx="2.5" {...p} /><Line x1="3" y1="10" x2="21" y2="10" {...p} /></>; break;
    case 'eye': el = <><Path d="M2.5 12s3.5-6.5 9.5-6.5S21.5 12 21.5 12 18 18.5 12 18.5 2.5 12 2.5 12z" {...p} /><Circle cx="12" cy="12" r="2.8" {...p} /></>; break;
    case 'scissors': el = <><Circle cx="6.5" cy="7" r="2.6" {...p} /><Circle cx="6.5" cy="17" r="2.6" {...p} /><Line x1="8.6" y1="8.6" x2="20" y2="17" {...p} /><Line x1="8.6" y1="15.4" x2="20" y2="7" {...p} /></>; break;
    case 'info': el = <><Circle cx="12" cy="12" r="9" {...p} /><Line x1="12" y1="11" x2="12" y2="16.5" {...p} /><Circle cx="12" cy="7.8" r="0.9" fill={color} /></>; break;
    case 'alert': el = <><Line x1="12" y1="6" x2="12" y2="13.5" {...p} strokeWidth={2.6} /><Circle cx="12" cy="17.8" r="1.4" fill={color} /></>; break;
    case 'list': el = <><Line x1="9" y1="7" x2="20" y2="7" {...p} /><Line x1="9" y1="12" x2="20" y2="12" {...p} /><Line x1="9" y1="17" x2="20" y2="17" {...p} /><Circle cx="4.8" cy="7" r="1.1" fill={color} /><Circle cx="4.8" cy="12" r="1.1" fill={color} /><Circle cx="4.8" cy="17" r="1.1" fill={color} /></>; break;
    case 'user': el = <><Circle cx="12" cy="8.5" r="4" {...p} /><Path d="M4.5 20.5a7.5 7.5 0 0 1 15 0" {...p} /></>; break;
    case 'fork': el = <><Path d="M7 3v7a2.5 2.5 0 0 0 5 0V3M9.5 3v18" {...p} /><Path d="M17 21V3c-2 1.2-3 3.8-3 7h3" {...p} /></>; break;
    case 'unlock': el = <><Rect x="4.5" y="10.5" width="15" height="10" rx="2.5" {...p} /><Path d="M8 10.5V7.5a4 4 0 0 1 7.6-1.7" {...p} /></>; break;
    case 'star': el = <Path d="M12 3.5l2.6 5.4 5.9.8-4.3 4.1 1 5.8L12 16.9l-5.2 2.7 1-5.8L3.5 9.7l5.9-.8z" fill={color} stroke={color} strokeWidth={1} strokeLinejoin="round" />; break;
    case 'clock': el = <><Circle cx="12" cy="12" r="9" {...p} /><Polyline points="12,7 12,12 15.5,14" {...p} /></>; break;
    case 'bulb': el = <><Path d="M9 17h6M10 20.5h4M12 3a6 6 0 0 0-3.5 10.9c.6.5 1 1.2 1 2.1h5c0-.9.4-1.6 1-2.1A6 6 0 0 0 12 3z" {...p} /></>; break;
    default: el = <Circle cx="12" cy="12" r="4" fill={color} />;
  }
  return <Svg width={size} height={size} viewBox="0 0 24 24">{el}</Svg>;
}

/* ---------- the Looks AI mark ---------- */
export function LogoMark({ size = 96 }: { size?: number }) {
  return (
    <View style={{ width: size, height: size, borderRadius: size * 0.24, overflow: 'hidden' }}>
      <LinearGradient colors={['#20402F', '#0E1E19']} style={StyleSheet.absoluteFill} />
      <Svg width={size} height={size} viewBox="0 0 200 200">
        <Path d="M56 43 L98 43 L78 128 Q76 138 88 137 Q130 134 162 110 Q156 142 138 152 Q126 158 108 158 L52 158 Q34 158 38 140 Z" fill={C.lime} />
      </Svg>
    </View>
  );
}

export const s = StyleSheet.create({
  card: { backgroundColor: C.card, borderRadius: R.lg, borderWidth: 1, borderColor: C.border, padding: 16 },
  photoLabel: { position: 'absolute', left: 12, bottom: 10, right: 10 },
  center: { alignItems: 'center', justifyContent: 'center' },
});
