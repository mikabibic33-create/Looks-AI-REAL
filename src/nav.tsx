import React, { createContext, useCallback, useContext, useEffect, useRef, useState } from 'react';
import { Animated, BackHandler, Dimensions, Easing, StyleSheet, View } from 'react-native';
import { C, native } from './theme';
import { isReduced } from './ui';

export type Route = { key: string; name: string; params?: any; mode?: 'push' | 'modal' | 'fade' };
type Nav = {
  push: (name: string, params?: any, mode?: Route['mode']) => void;
  pop: () => void;
  replace: (name: string, params?: any, mode?: Route['mode']) => void;
  reset: (name: string, params?: any) => void;
  popTo: (name: string) => void;
  route: Route;
};
const NavCtx = createContext<Nav>(null as any);
export const useNav = () => useContext(NavCtx);

let n = 0;
const mk = (name: string, params?: any, mode: Route['mode'] = 'push'): Route => ({ key: `${name}-${++n}`, name, params, mode });

function Scene({ route, top, leaving, onGone, children }: { route: Route; top: boolean; leaving: boolean; onGone: () => void; children: React.ReactNode }) {
  const a = useRef(new Animated.Value(0)).current;
  const first = useRef(true);
  useEffect(() => {
    if (first.current && route.key.endsWith('-1')) { a.setValue(1); first.current = false; return; }
    first.current = false;
    if (isReduced()) { a.setValue(1); return; }
    Animated.timing(a, { toValue: 1, duration: route.mode === 'fade' ? 320 : 340, easing: Easing.out(Easing.cubic), useNativeDriver: native }).start();
  }, []);
  useEffect(() => {
    if (!leaving) return;
    if (isReduced()) { onGone(); return; }
    Animated.timing(a, { toValue: 0, duration: 260, easing: Easing.in(Easing.cubic), useNativeDriver: native }).start(() => onGone());
  }, [leaving]);
  const W = Dimensions.get('window').width; const H = Dimensions.get('window').height;
  const tf = route.mode === 'modal'
    ? [{ translateY: a.interpolate({ inputRange: [0, 1], outputRange: [H, 0] }) }]
    : route.mode === 'fade'
      ? [{ scale: a.interpolate({ inputRange: [0, 1], outputRange: [1.03, 1] }) }]
      : [{ translateX: a.interpolate({ inputRange: [0, 1], outputRange: [W, 0] }) }];
  return (
    <Animated.View pointerEvents={top && !leaving ? 'auto' : 'none'} style={[StyleSheet.absoluteFill, { backgroundColor: C.bg, opacity: route.mode === 'fade' ? a : 1, transform: tf }]}>
      {children}
    </Animated.View>
  );
}

export function Navigator({ initial, screens }: { initial: { name: string; params?: any }; screens: Record<string, React.ComponentType<any>> }) {
  const [stack, setStack] = useState<Route[]>(() => [mk(initial.name, initial.params, 'fade')]);
  const [leaving, setLeaving] = useState<string[]>([]);
  const stackRef = useRef(stack); stackRef.current = stack;

  const push = useCallback((name: string, params?: any, mode: Route['mode'] = 'push') => setStack(s => [...s, mk(name, params, mode)]), []);
  const pop = useCallback(() => {
    const s = stackRef.current; if (s.length < 2) return;
    const top = s[s.length - 1]; setLeaving(l => [...l, top.key]);
  }, []);
  const replace = useCallback((name: string, params?: any, mode: Route['mode'] = 'fade') => {
    setStack(s => [...s, mk(name, params, mode)]);
    // drop the one underneath after the new one is in
    setTimeout(() => setStack(s => s.length >= 2 ? [...s.slice(0, s.length - 2), s[s.length - 1]] : s), 420);
  }, []);
  const reset = useCallback((name: string, params?: any) => {
    setStack(s => [...s, mk(name, params, 'fade')]);
    setTimeout(() => setStack(s => [s[s.length - 1]]), 420);
  }, []);
  const popTo = useCallback((name: string) => {
    const s = stackRef.current; const i = s.map(r => r.name).lastIndexOf(name);
    if (i < 0) return; const drop = s.slice(i + 1);
    if (drop.length > 1) setStack(x => [...x.slice(0, i + 1), x[x.length - 1]]);
    setLeaving(l => [...l, s[s.length - 1].key]);
  }, []);

  useEffect(() => {
    const sub = BackHandler.addEventListener('hardwareBackPress', () => {
      if (stackRef.current.length > 1) { pop(); return true; }
      return false;
    });
    return () => sub.remove();
  }, []);

  return (
    <View style={{ flex: 1, backgroundColor: C.bg }}>
      {stack.map((r, i) => {
        const Comp = screens[r.name];
        const isTop = i === stack.length - 1;
        const nav: Nav = { push, pop, replace, reset, popTo, route: r };
        return (
          <Scene key={r.key} route={r} top={isTop} leaving={leaving.includes(r.key)}
            onGone={() => { setStack(s => s.filter(x => x.key !== r.key)); setLeaving(l => l.filter(k => k !== r.key)); }}>
            <NavCtx.Provider value={nav}>{Comp ? <Comp params={r.params ?? {}} /> : null}</NavCtx.Provider>
          </Scene>
        );
      })}
    </View>
  );
}
