import { Platform } from 'react-native';
import * as FileSystem from 'expo-file-system/legacy';
import * as Notifications from 'expo-notifications';

/** Copies a photo into the app's own folder so it survives cache clears. Web keeps the data URL. */
export async function keepPhoto(uri: string): Promise<string> {
  if (Platform.OS === 'web' || !FileSystem.documentDirectory) return uri;
  try {
    const dir = FileSystem.documentDirectory + 'photos/';
    await FileSystem.makeDirectoryAsync(dir, { intermediates: true }).catch(() => {});
    const to = dir + `photo-${Date.now()}.jpg`;
    await FileSystem.copyAsync({ from: uri, to });
    return to;
  } catch {
    return uri;
  }
}

if (Platform.OS !== 'web') {
  try {
    Notifications.setNotificationHandler({
      handleNotification: async () => ({ shouldShowBanner: true, shouldShowList: true, shouldPlaySound: true, shouldSetBadge: false } as any),
    });
  } catch {}
}


/* ---------- all reminders, rebuilt from saved settings ---------- */

type ReminderState = {
  onboarded: boolean;
  tip: { on: boolean; h: number; m: number };
  alarm: { on: boolean; h: number; m: number; days: boolean[]; lightsOut: boolean };
  notif: Record<string, boolean>;
  quiet: { on: boolean; from: number; to: number };
};

type Plan = { id: string; title: string; body: string; hour: number; minute: number; weekday?: number; loud?: boolean };

const inQuiet = (q: ReminderState['quiet'], h: number) =>
  q.on && (q.from <= q.to ? h >= q.from && h < q.to : h >= q.from || h < q.to);

/** What should be scheduled for these settings. weekday: 1 = Sunday … 7 = Saturday. */
export function plannedReminders(s: ReminderState): Plan[] {
  if (!s.onboarded) return [];
  const out: Plan[] = [];
  if (s.tip.on) out.push({ id: 'morning-tip', hour: s.tip.h, minute: s.tip.m, title: 'Good morning from Looks AI', body: 'One short tip and today’s quests are ready.' });
  if (s.notif.meals) {
    out.push({ id: 'meal-breakfast', hour: 7, minute: 30, title: 'Breakfast', body: 'Log it in two taps. Aim for some protein.' });
    out.push({ id: 'meal-lunch', hour: 12, minute: 30, title: 'Lunch', body: 'What’s on your plate? Snap it or type it.' });
    out.push({ id: 'meal-dinner', hour: 18, minute: 30, title: 'Dinner', body: 'Log dinner and see how today added up.' });
  }
  if (s.notif.lesson) out.push({ id: 'lesson-nudge', hour: 12, minute: 0, title: 'Your 2-min lesson', body: 'One short lesson, +10 XP.' });
  if (s.notif.streak) out.push({ id: 'streak-saver', hour: 20, minute: 0, title: 'Keep your streak', body: 'One quick quest keeps your streak going.' });
  if (s.notif.checkin) out.push({ id: 'sunday-checkin', weekday: 1, hour: 9, minute: 0, title: 'Sunday check-in', body: 'Same window, same angle. One photo.' });
  if (s.notif.report) out.push({ id: 'weekly-report', weekday: 1, hour: 18, minute: 0, title: 'Your week in review', body: 'See what you kept this week.' });
  if (s.alarm.on) {
    // alarm.days is Monday-first; the notification weekday is Sunday = 1.
    s.alarm.days.forEach((on, i) => {
      if (on) out.push({ id: `morning-alarm-${i}`, weekday: ((i + 1) % 7) + 1, hour: s.alarm.h, minute: s.alarm.m, title: 'Good morning', body: 'Up first: 2-min skin routine', loud: true });
    });
    if (s.alarm.lightsOut) {
      const lh = (s.alarm.h + 16) % 24; // 8 hours before the alarm
      out.push({ id: 'lights-out', hour: lh, minute: s.alarm.m, title: 'Lights out soon', body: 'Phone down now and you get 8 hours.', loud: true });
    }
  }
  // Quiet hours hold back everything except the alarm and the lights-out reminder.
  return out.filter(p => p.loud || !inQuiet(s.quiet, p.hour));
}

/** Asks for notification permission. Call it from a tap, never on its own. */
export async function askNotifications(): Promise<boolean> {
  if (Platform.OS === 'web') return false;
  try {
    const perm = await Notifications.getPermissionsAsync();
    if (perm.granted) return true;
    if (!perm.canAskAgain) return false;
    return (await Notifications.requestPermissionsAsync()).granted;
  } catch {
    return false;
  }
}

/** Replaces every scheduled reminder with the ones these settings ask for. Never prompts. */
export async function syncReminders(s: ReminderState): Promise<void> {
  if (Platform.OS === 'web') return;
  try {
    const perm = await Notifications.getPermissionsAsync();
    if (!perm.granted) return;
    await Notifications.cancelAllScheduledNotificationsAsync();
    for (const p of plannedReminders(s)) {
      await Notifications.scheduleNotificationAsync({
        identifier: p.id,
        content: { title: p.title, body: p.body },
        trigger: p.weekday
          ? { type: Notifications.SchedulableTriggerInputTypes.WEEKLY, weekday: p.weekday, hour: p.hour, minute: p.minute }
          : { type: Notifications.SchedulableTriggerInputTypes.DAILY, hour: p.hour, minute: p.minute },
      });
    }
  } catch {}
}
