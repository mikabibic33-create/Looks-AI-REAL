import React, { useEffect } from 'react';
import { AccessibilityInfo, Pressable, Text, View } from 'react-native';
import { StatusBar } from 'expo-status-bar';
import { SafeAreaProvider } from 'react-native-safe-area-context';
import { StoreProvider, useStore } from './src/store';
import { Navigator, useNav } from './src/nav';
import { C } from './src/theme';
import { setReduceMotion, Spinner } from './src/ui';
import { IMG } from './src/data';
import { Image } from 'react-native';
import * as O1 from './src/screens/Onboarding1';
import * as O2 from './src/screens/Onboarding2';
import * as P from './src/screens/Players';
import * as M from './src/screens/More';
import { MainTabs } from './src/screens/Main';

function CameraOffDemo() {
  const nav = useNav();
  return <O2.CameraOff onBack={nav.pop} onPick={nav.pop} onSample={() => nav.replace('DayOne', { uri: 'sample:day1', demo: true }, 'push')} />;
}

const SCREENS: Record<string, React.ComponentType<any>> = {
  Splash: O1.Splash, Welcome: O1.Welcome, About: O1.About, Body: O1.Body, Goals: O1.Goals, Areas: O1.Areas, Features: O1.Features,
  Muscles: O1.Muscles, Week: O1.Week, DailyGoal: O1.DailyGoal,
  HowItWorks: O2.HowItWorks, PhotoTips: O2.PhotoTips, Camera: O2.Camera, PhotoRetake: O2.PhotoRetake, CameraOffDemo, DayOne: O2.DayOne,
  Building: O2.Building, Ready: O2.Ready, FirstWeek: O2.FirstWeek, FirstQuest: O2.FirstQuest, Streak: O2.Streak, MorningTip: O2.MorningTip,
  Saved: O2.Saved, Paywall: O2.Paywall, FreeTrial: O2.FreeTrial, TrialStarted: O2.TrialStarted,
  Main: MainTabs,
  StandTall: P.StandTall, NeckReset: P.NeckReset, SkinRoutine: P.SkinRoutine, Lesson: P.Lesson, Water: P.Water, AllDone: P.AllDone,
  CheckIn: M.CheckIn, PhotoSaved: M.PhotoSaved, QuickLog: M.QuickLog, MealType: M.MealType, MealCheck: M.MealCheck, SkinType: M.SkinType,
  PlanWeeks: M.PlanWeeks, FirstWins: M.FirstWins, FaceScan: M.FaceScan, BestVersion: M.BestVersion, Compare: M.Compare,
  WeekAdding: M.WeekAdding, WeekReport: M.WeekReport, Profile: M.Profile, Settings: M.Settings, Notifications: M.Notifications,
  AlarmSettings: M.AlarmSettings, AlarmPreview: M.AlarmPreview, GoodMorning: M.GoodMorning, PlanBilling: M.PlanBilling,
  CancelTrial: M.CancelTrial, Restored: M.Restored, PaymentFailed: M.PaymentFailed, Offline: M.Offline, PhotoTipsView: M.PhotoTipsView,
  Gallery: M.Gallery,
};

class Boundary extends React.Component<{ children: React.ReactNode }, { err: boolean }> {
  state = { err: false };
  static getDerivedStateFromError() { return { err: true }; }
  render() {
    if (!this.state.err) return this.props.children;
    return (
      <View style={{ flex: 1, backgroundColor: C.bg, alignItems: 'center', justifyContent: 'center', padding: 30 }}>
        <Text style={{ color: '#fff', fontSize: 22, fontWeight: '800', textAlign: 'center' }}>Something went wrong on this screen</Text>
        <Text style={{ color: C.text2, fontSize: 15, textAlign: 'center', marginTop: 8 }}>Your plan and streak are safe on this phone.</Text>
        <Pressable onPress={() => this.setState({ err: false })} style={{ marginTop: 20, backgroundColor: C.lime, borderRadius: 999, paddingHorizontal: 24, paddingVertical: 14 }}>
          <Text style={{ color: C.limeText, fontWeight: '800' }}>Try again</Text>
        </Pressable>
      </View>
    );
  }
}

function Root() {
  const { ready, st } = useStore();
  useEffect(() => {
    AccessibilityInfo.isReduceMotionEnabled().then(v => setReduceMotion(v || st.reduceMotion)).catch(() => {});
  }, [ready]);
  if (!ready) return <View style={{ flex: 1, backgroundColor: C.bg, alignItems: 'center', justifyContent: 'center' }}><Spinner /></View>;
  return <Navigator initial={{ name: 'Splash' }} screens={SCREENS} />;
}

export default function App() {
  return (
    <SafeAreaProvider>
      <StoreProvider>
        <StatusBar style="light" />
        <Boundary><Root /></Boundary>
      </StoreProvider>
    </SafeAreaProvider>
  );
}
