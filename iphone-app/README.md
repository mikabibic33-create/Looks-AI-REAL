# Looks AI for iPhone (SwiftUI)

Every screen from the Figma file "Looks AI — full app flow, v11 look", built in SwiftUI with its animations.
It runs on iOS 17 or later.

## Put it on your iPhone

You need a Mac with Xcode 15 or later (free from the Mac App Store) and your Apple ID.

1. Download this branch: on GitHub open the `swiftui-app` branch, press **Code**, then **Download ZIP**, and unzip it.
2. Open Xcode, choose **File › Open…** and pick the `iphone-app/LooksAI.swiftpm` folder. Xcode opens it as an app project.
3. In Xcode, click **Looks AI** at the top of the left sidebar, then **Signing & Capabilities**.
   Pick your Apple ID under **Team**. If none shows, use **Add Account…** and sign in. A free Apple ID works.
4. Plug your iPhone into the Mac with a cable and unlock it. Tap **Trust** on the phone if it asks.
5. On the iPhone, turn on **Settings › Privacy & Security › Developer Mode**, then restart when asked.
6. In Xcode, choose your iPhone in the device menu at the top, then press **Run** (the play button).
7. The first time, the phone may say the developer isn't trusted. Open
   **Settings › General › VPN & Device Management**, tap your Apple ID and tap **Trust**.

With a free Apple ID the app works for 7 days, then you press Run again to refresh it.

You can also open `LooksAI.swiftpm` in the **Swift Playgrounds** app on an iPad or Mac and press Run.

## What's in it

- **Sign-up**: welcome, about you, your body, goals, looks areas, training, first week, build your week,
  companion, teen mode, photo tips, front photo with the camera, photo check, day-one photo, analysing,
  face scan, glow-up slider, best version, compare.
- **Zoom-out moment**: your face, then the camera pulls back through thousands of faces to "You're next".
- **Your plan**: building your plan, plan ready, first 3 wins, then the hands-on part from the first sign-up:
  the glass of water that fills and empties when you drink it, the Day 1 streak flame, and the morning tip with a
  real daily reminder. Then your plan, paywall, free trial and trial started.
- **Today**: quests you tick off, plan ring, up next, quote, guided players (stand tall, skin routine, neck reset),
  all done, Sunday check-in with the camera, "A different week?" (now with the light-week preview inside it),
  exam week, loss or grief, paused.
- **Meals**: calorie and protein targets, water tracker with glasses you tap, snap your meal, check the estimate,
  type what you ate, quick log, how we got this, food settings.
- **Learn**: feed with filters, learn hub, lesson player, a lesson page for every lesson (skin by type, acne,
  tinted moisturiser, sleep, water, get lean, supplements, creatine, hair, brows, face and neck, gua sha,
  tongue and jaw, puffy eyes, fuller brows with no dye), treatments 18+ and the teen view, chat with Glo.
- **Progress**: week ring and bars, wins, week recap slideshow, glow-up photos, week report, compare two dates.
- **Profile**: settings with the three colour sets (Matcha Light, Aurora Lime dark, Clean White), rename Glo and
  reset all progress as rows, Glo settings, notifications, morning alarm and its lock screen, the three
  notification previews on one screen, widgets preview, plan and billing, cancel trial, purchases restored,
  payment failed.

Offline and camera-off don't have their own screens. The camera falls back to your photo library and
everything works offline, because all data stays on the phone.

## Checked in the iPhone Simulator

Every push to this branch builds the app on a cloud Mac and walks through every screen in the iPhone 16 Pro
Simulator (the `iPhone app preview` workflow). Screenshots and animation frames land on the
`app-preview-shots` branch.

## Things to know

- Nothing is sent anywhere. Progress and photos are saved on the phone only.
- Payments are not connected. "Start free trial" only records the trial on the phone. Real billing needs
  App Store Connect and StoreKit, which is a step for later.
- Glo's chat answers from a small set of built-in replies, since there is no server yet.
- Home-screen widgets need a widget extension target in Xcode; the widgets screen shows how they will look.
- Days roll over at midnight: quests, water and meals start fresh, the week charts and streak use what you did.
- Photos without a matching picture show a soft gradient with an icon. Drop more pictures into
  `Sources/Resources/Images.xcassets` with the same names to replace them.
