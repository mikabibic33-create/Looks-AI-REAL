# Looks AI for iPhone (native SwiftUI)

The Looks AI app written in Swift and SwiftUI, built screen for screen from the Figma page
"Looks AI — new onboarding (Dec 19)", dark set. No web views and no extra packages.

## Open and run it

1. On your Mac, get the latest code:
   ```
   cd ~/Looks-AI-REAL
   git pull
   ```
2. Open `LooksAI-iOS/LooksAI.xcodeproj` in Xcode (double-click it, or run `open LooksAI-iOS/LooksAI.xcodeproj`).
3. At the top of Xcode, pick an iPhone simulator (for example iPhone 16 Pro), then press Run (⌘R).

You need **Xcode 16 or newer** (Xcode 16 runs on macOS Sonoma 14.5 or later). The app runs on iOS 17 and later.

To run it on your own iPhone: click the LooksAI project in Xcode, open **Signing & Capabilities**,
and pick your Apple ID under **Team**. The Simulator needs no account.

## Screens (Figma order)

1. Splash: L logo and "Looks AI"
2. What brings you to Looks AI? (Step 1 of 5): 6 photo tiles, pick all that fit
3. Tap what looks like you (Step 2 of 5): skin, hair and face shape
4. Pick a daily goal (Step 3 of 5): 3, 5, 10 or 15 minutes
5. Building your plan (Step 4 of 5): ring counts to 100%, rows tick off
6. Your first quest: drink a glass of water, +10 XP
7. 1 day streak!: flame, week strip, 1 streak freeze a week
8. Want one tip each morning?: reminder time, schedules a daily notification
9. Save your plan: Sign in with Apple or email
10. Become the after: Day 1 vs Week 8 slider, Yearly $39.99 or Monthly $9.99
11. Today: plan ring, Body / Skin / Confidence bars, 9 quests, floating tab bar

Meals, Learn and Progress (with Settings behind the gear) follow the earlier dark tab designs,
because the new Figma page only shows Today.

## Not wired up yet

- **Payments:** the paywall is a preview. "Start my glow-up" opens the app; nothing is charged.
  Real subscriptions need StoreKit and App Store Connect products.
- **Sign in with Apple:** the button asks Apple to sign in, but the app has no account server yet,
  so either button just moves on and everything stays saved on the phone. To turn it on fully, add the
  "Sign in with Apple" capability in Signing & Capabilities (needs a paid Apple developer account).
- **Quests** tick on tap. The guided players (stand tall, skin routine) from the Expo version are not in this build yet.

Everything is saved on the phone (UserDefaults). Progress › gear › "Start over and delete my data" resets it.
