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

/** Schedules (or replaces) a daily local reminder. Returns false if not allowed or not possible. */
export async function scheduleDaily(id: string, hour: number, minute: number, title: string, body: string): Promise<boolean> {
  if (Platform.OS === 'web') return false;
  try {
    const perm = await Notifications.getPermissionsAsync();
    let ok = perm.granted;
    if (!ok) ok = (await Notifications.requestPermissionsAsync()).granted;
    if (!ok) return false;
    await Notifications.cancelScheduledNotificationAsync(id).catch(() => {});
    await Notifications.scheduleNotificationAsync({
      identifier: id,
      content: { title, body },
      trigger: { type: Notifications.SchedulableTriggerInputTypes.DAILY, hour, minute } as any,
    });
    return true;
  } catch {
    return false;
  }
}

export async function cancelReminder(id: string) {
  if (Platform.OS === 'web') return;
  try { await Notifications.cancelScheduledNotificationAsync(id); } catch {}
}
