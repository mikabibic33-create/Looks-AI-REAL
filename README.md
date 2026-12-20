# Looks AI app

The Looks AI phone app, coded from the launch screens on the Looks AI design page.
Built with Expo (SDK 58) and React Native in TypeScript.

Everything is stored on the phone. There are no accounts, no server and no real payments.

## Run it on your phone with Expo Go

1. Install Node.js 20 or newer on your computer (https://nodejs.org).
2. Install **Expo Go** on your phone from the App Store or Google Play.
   It has to be a version that supports Expo SDK 58.
3. Open a terminal in this folder and run:

   ```
   npm install
   npx expo start
   ```

4. Scan the QR code that appears:
   - iPhone: scan it with the Camera app.
   - Android: scan it from inside Expo Go.

   Your phone and computer need to be on the same Wi-Fi. If that doesn't work, run
   `npx expo start --tunnel` instead.

To try it in a web browser instead, run `npx expo start --web`.
The camera, haptics and reminders only work on a real phone.

To start fresh, open Profile, tap the gear for Settings, then **Delete all my data**.

## What is in it

- **Onboarding:** welcome, name, age and body, goals, looks areas, skin, hair and face type,
  training, your week, daily goal, how it works, photo tips, the front photo (camera, gallery
  or a sample), Day 1 photo, building your plan, plan ready, first week, first quest, streak,
  morning tip and reminder time, saved on this phone, Day 1 vs Week 8 slider, paywall, free
  trial and trial started.
- **Today:** plan ring, streak flame, XP and level, 9 daily quests with ticks, Sunday photo,
  up next, first wins, quote of the day, and an all-done screen when every quest is ticked.
- **Quests:** stand tall, neck reset, skin routine, 2-minute lessons, water glasses.
- **Meals:** daily targets, snap a meal (pick the closest dish and adjust amounts), type a
  meal, quick log, meal ideas.
- **Learn:** lessons and skin routines by skin type.
- **Progress:** this week, glow-up example, your photos, face scan, best version, compare,
  weekly report.
- **Profile and settings:** notifications, alarm, plan and billing, cancel trial, payment
  failed, restored purchase, offline, reduce motion, delete all data.
- **All screens:** on Profile, All screens opens any screen directly.

Motions kept from the design: the plan ring filling, the streak flame, the quest tick pop,
gentle button presses (scale 0.98) and the Day 1 vs Week 8 slider on the paywall.
Turn on Reduce motion in Settings to calm them down.

Only one front photo is used. There is no side profile anywhere.

## What is not real yet

- **Payments:** the paywall and plan screens are a mock. Prices ($39.99 a year, $9.99 a
  month) are placeholders and nothing is charged.
- **Face scan and best version:** these show a mock scan over your photo and an example
  image, clearly labelled as an example. There is no face analysis.
- **Meal photos:** there is no food recognition. After a snap you pick the closest dish and
  adjust the amounts.
- **Typed meals:** a small built-in food list estimates protein and calories.
- **Alarm:** this uses a daily notification. Expo Go can't ring through silent mode.
- **No account:** the design's "Sign in with Apple" save screen became "Saved on this phone".

## Project layout

```
App.tsx                 screen list, error fallback, providers
src/theme.ts            colours, gradients, type sizes
src/data.ts             goals, quests, lessons, routines, foods and other content
src/store.tsx           saved state (AsyncStorage): answers, photos, XP, streak, meals
src/nav.tsx             small stack navigator with slide, modal and fade transitions
src/ui.tsx              buttons, cards, ring, toggles, motion helpers, icons
src/device.ts           saving photos and scheduling reminders
src/screens/Onboarding1.tsx   welcome to daily goal
src/screens/Onboarding2.tsx   how it works to trial started (camera, paywall, slider)
src/screens/Main.tsx          tabs: Today, Meals, Learn, Progress
src/screens/Players.tsx       stand tall, neck reset, skin routine, lesson, water
src/screens/More.tsx          meals, progress, profile, settings, billing and other screens
assets/img, assets/icons      photos and icons from the design
```

Check types with `npx tsc --noEmit`.
