# Looks AI for iPhone (native SwiftUI)

The Looks AI app written in Swift and SwiftUI. It has the 11 screens of the Figma page
"Looks AI — new onboarding (Dec 19)" and every screen on the Looks AI design page, in three
colour sets. No web views and no extra packages.

## Open and run it

1. On your Mac, get the latest code:
   ```
   cd ~/Looks-AI-REAL
   git fetch origin
   git checkout claude/project-thread-l3woja
   git pull
   open LooksAI-iOS/LooksAI.xcodeproj
   ```
2. At the top of Xcode, pick an iPhone simulator (for example iPhone 16 Pro), then press Run (⌘R).

You need **Xcode 16 or newer**. The app runs on iOS 17 and later. This is a Swift app, so it runs
in Xcode and the Simulator, not in Expo Go.

To run it on your own iPhone: click the LooksAI project in Xcode, open **Signing & Capabilities**,
and pick your Apple ID under **Team**. The camera only works on a real iPhone; the Simulator shows a
sample photo instead.

## Colour sets

Profile › Settings › Look: **Aurora Lime** (dark), **Matcha Light**, **Clean White**, or
**Match my phone** (Matcha Light by day, Aurora Lime at night). Every screen redraws in the set you pick.

## Where each screen is

- **First open:** Splash › Welcome › the 11 Figma screens (goals, looks, daily goal, building,
  first quest, streak, morning tip, save your plan, paywall) › Today.
- **Today:** tap a quest's circle to tick it; tap Stand tall, Neck reset, Morning skin routine or the
  skin lesson to open its player. Tick all 9 for All done. Your photo (top right) opens Profile.
  Up next, Quick log and the day-one photo / Sunday check-in card are under the quests.
- **Photos and plan:** Today › Take your day-one photo › How it works › Photo tips › Front photo
  (too dark shows the retake screen) › Your day-one photo › Face scan › Analysing › Plan ready ›
  Your first 3 wins › Your plan.
- **Sign-up answers:** Profile › Your answers › About you › Your body › Goals › Looks areas ›
  Muscle groups › Your first week › Your week.
- **Glow-up:** Progress › Your glow-up (This week, Glow-up, Photos) › See your best version › Compare.
- **Progress:** Weekly report runs Adding up your week › Your week is in › Week report.
  Photos › Take is the Sunday photo with the ghost of day one; Compare two dates is under it.
- **Meals:** Snap (camera) › Check the estimate; Type; Quick log.
- **Learn:** lesson player, and Skin, routine by type.
- **Profile:** Plan and billing (free trial, cancel, restore, payment failed), Notifications,
  Morning alarm (preview the alarm › Good morning), evening notifications preview, Settings.
- **Errors:** Camera is off shows when camera access is denied; You're offline shows when the phone
  loses its connection.

Men and women versions (photos and wording) follow "Show me tips for" on About you.

## App Store pieces

- **Subscriptions** use StoreKit 2 with the product ids `app.looksai.plus.yearly` and
  `app.looksai.plus.monthly`. Create them in App Store Connect (one group, the yearly one with a
  7-day free trial). Until they exist, the buttons start a local trial so you can try the screens.
- **Sign in with Apple** asks Apple to sign in but there is no account server; add the capability
  in Signing & Capabilities to turn it on fully.
- **Camera** permission text is in the build settings (NSCameraUsageDescription).

Everything is saved on the phone (UserDefaults, and photos in the app's Documents folder).
Settings › Reset all progress deletes it.

## Build check

`.github/workflows/ios-build.yml` builds the app with Xcode on GitHub's Mac runners on every push
to this branch.
