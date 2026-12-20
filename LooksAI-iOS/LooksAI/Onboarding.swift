import SwiftUI

// The Figma flow, screen for screen:
// 01 Splash, 02 What brings you (1/5), 03 Tap what looks like you (2/5), 04 Daily goal (3/5),
// 05 Building your plan (4/5), 06 First quest, 07 Day 1 streak, 07b Morning tip, 08 Save your plan, 09 Paywall.
enum OnbStep: Int, CaseIterable {
    case welcome, goals, looks, daily, building, firstQuest, streak, tip, save, paywall
}

struct OnboardingFlow: View {
    @EnvironmentObject var app: AppState
    @State private var step: OnbStep = Shot.name.flatMap { Shot.onboarding[$0] } ?? .welcome
    @State private var forward = true

    var body: some View {
        ZStack {
            Palette.bg.ignoresSafeArea()
            screen
                .id(step)
                .transition(.asymmetric(
                    insertion: .move(edge: forward ? .trailing : .leading).combined(with: .opacity),
                    removal: .move(edge: forward ? .leading : .trailing).combined(with: .opacity)))
        }
        .animation(.easeInOut(duration: 0.32), value: step)
    }

    @ViewBuilder private var screen: some View {
        switch step {
        case .welcome: WelcomeScreen(onStart: { go(.goals) })
        case .goals: GoalsScreen(next: { go(.looks) })
        case .looks: LooksScreen(back: { go(.goals, back: true) }, next: { go(.daily) })
        case .daily: DailyGoalScreen(back: { go(.looks, back: true) }, next: { go(.building) })
        case .building: BuildingScreen(back: { go(.daily, back: true) }, next: { go(.firstQuest) })
        case .firstQuest: FirstQuestScreen(next: { go(.streak) }, later: { go(.tip) })
        case .streak: StreakScreen(next: { go(.tip) })
        case .tip: MorningTipScreen(next: { go(.save) })
        case .save: SavePlanScreen(next: { go(.paywall) })
        case .paywall: PaywallScreen(close: finish, start: startTrial)
        }
    }

    private func go(_ s: OnbStep, back: Bool = false) {
        forward = !back
        withAnimation(.easeInOut(duration: 0.32)) { step = s }
    }

    /// "Start my glow-up": buys through the App Store, or starts a local trial until the products exist.
    private func startTrial() {
        Task { @MainActor in
            let store = Store()
            await store.load()
            let id = app.s.planPick == "monthly" ? "app.looksai.plus.monthly" : "app.looksai.plus.yearly"
            switch await store.buy(id) {
            case .bought, .local:
                app.s.plan = "trial"; app.s.trialStarted = AppState.dayKey()
                Haptic.success(); finish()
            case .failed, .cancelled: break
            }
        }
    }

    private func finish() {
        withAnimation(.easeInOut(duration: 0.35)) { app.s.onboarded = true }
    }
}

// MARK: - 01 Splash

struct SplashScreen: View {
    @State private var pop = false
    @State private var name = false
    var body: some View {
        ZStack {
            Palette.bg.ignoresSafeArea()
            VStack(spacing: 21) {
                Image("logo")
                    .resizable()
                    .frame(width: 114, height: 114)
                    .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                    // Splash motion board: .55 → 1.08 → 1 with a -8° turn, cubic-bezier(.2,.9,.3,1.2).
                    .scaleEffect(pop ? 1 : 0.55)
                    .rotationEffect(.degrees(pop ? 0 : -8))
                    .opacity(pop ? 1 : 0)
                Text("Looks AI")
                    .font(.system(size: 38, weight: .bold))
                    .tracking(-1)
                    .foregroundStyle(Palette.text)
                    .opacity(name ? 1 : 0)
                    .offset(y: name ? 0 : 14)
            }
            .offset(y: -24)
        }
        .onAppear {
            withAnimation(.timingCurve(0.2, 0.9, 0.3, 1.2, duration: 0.65)) { pop = true }
            // Wordmark rises 14 pt between 16% and 32% of the 3.6 s board.
            withAnimation(.timingCurve(0.2, 0.8, 0.3, 1, duration: 0.58).delay(0.58)) { name = true }
        }
    }
}

// MARK: - 02 What brings you to Looks AI? (Step 1 of 5)

struct GoalsScreen: View {
    @EnvironmentObject var app: AppState
    let next: () -> Void
    private let cols = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        ScreenFrame {
            StepHeader(step: 1, total: 5, onBack: nil)
            VStack(alignment: .leading, spacing: 0) {
                TitleText(text: "What brings you\nto Looks AI?", size: 31)
                    .padding(.top, 6)
                Text("Pick all that fit.")
                    .font(.system(size: 15))
                    .foregroundStyle(Palette.text2)
                    .padding(.top, 9)
                LazyVGrid(columns: cols, spacing: 12) {
                    ForEach(Array(Catalog.goals.enumerated()), id: \.element.id) { i, g in
                        GoalTile(goal: g, on: app.s.goals.contains(g.id)) { toggle(g.id) }
                            .fadeUp(Double(i) * 0.05)
                    }
                }
                .padding(.top, 21)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } footer: {
            PrimaryButton(title: "Continue", enabled: !app.s.goals.isEmpty, action: next)
        }
    }

    private func toggle(_ id: String) {
        if let i = app.s.goals.firstIndex(of: id) { app.s.goals.remove(at: i) } else { app.s.goals.append(id) }
    }
}

struct GoalTile: View {
    let goal: Goal
    let on: Bool
    let tap: () -> Void
    @State private var bump = false
    @State private var ripple = false

    var body: some View {
        Button {
            Haptic.tap()
            bump = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) { bump = false }
            ripple = false
            withAnimation(.easeOut(duration: 0.6)) { ripple = true }
            withAnimation(.timingCurve(0.3, 1.6, 0.5, 1, duration: 0.4)) { tap() }
        } label: {
            ZStack {
                Image(goal.image)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .clipped()
                LinearGradient(colors: [.clear, .black.opacity(0.62)], startPoint: UnitPoint(x: 0.5, y: 0.45), endPoint: .bottom)
                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .top) {
                        ZStack {
                            Circle().fill(Color(hex: 0x101514, opacity: 0.72))
                            LXIcon(kind: goal.icon, size: 15.5, color: Color.white, weight: 1.9)
                        }
                        .frame(width: 30, height: 30)
                        Spacer()
                        if on {
                            ZStack {
                                // Ripple spreads .3 → 1.3 and fades from .6.
                                Circle().fill(Palette.lime).frame(width: 30, height: 30)
                                    .scaleEffect(ripple ? 1.3 : 0.3).opacity(ripple ? 0 : 0.6)
                                CheckBadge(size: 23)
                            }
                            .frame(width: 23, height: 23)
                            .transition(.scale(scale: 0.2).combined(with: .opacity))
                        }
                    }
                    Spacer()
                    Text(goal.title)
                        .font(.system(size: 14.5, weight: .semibold))
                        .tracking(-0.2)
                        .foregroundStyle(Color.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                        .shadow(color: .black.opacity(0.35), radius: 4, y: 1)
                }
                .padding(.leading, 11)
                .padding(.trailing, 11)
                .padding(.top, 10.5)
                .padding(.bottom, 12)
            }
            .frame(height: 116)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(Palette.selBorder, lineWidth: on ? 2 : 0)
            )
            // Goals motion board: tile 1 → .98 → 1.01 → 1.
            .scaleEffect(bump ? 0.98 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.45), value: bump)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: on)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(goal.title)
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}

// MARK: - 03 Tap what looks like you (Step 2 of 5)

struct LooksScreen: View {
    @EnvironmentObject var app: AppState
    let back: () -> Void
    let next: () -> Void

    var body: some View {
        ScreenFrame {
            StepHeader(step: 2, total: 5, onBack: back)
            VStack(alignment: .leading, spacing: 0) {
                TitleText(text: "Tap what looks like you", size: 31)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .padding(.top, 6)
                section("Your skin", items: Catalog.skins, value: app.s.skin) { app.s.skin = $0 }
                    .padding(.top, 14)
                section("Your hair", items: Catalog.hairs, value: app.s.hair) { app.s.hair = $0 }
                    .padding(.top, 17)
                section("Your face shape", items: Catalog.faces, value: app.s.face) { app.s.face = $0 }
                    .padding(.top, 17)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Spacer(minLength: 16)
            LockNote(text: "Only you pick these. Never guessed from a photo.")
        } footer: {
            PrimaryButton(title: "Continue", action: next)
                .padding(.top, 22)
        }
    }

    private func section(_ title: String, items: [Pick], value: String, pick: @escaping (String) -> Void) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Palette.text)
            HStack(spacing: 8) {
                ForEach(items) { it in
                    PickTile(item: it, on: value == it.id) { pick(it.id) }
                }
            }
        }
    }
}

struct PickTile: View {
    let item: Pick
    let on: Bool
    let tap: () -> Void
    @State private var bump = false

    var body: some View {
        Button {
            Haptic.tap()
            bump = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { bump = false }
            tap()
        } label: {
            VStack(spacing: 0) {
                Image(Palette.img(item.image))
                    .resizable()
                    .scaledToFit()
                    .frame(height: 60)
                    .padding(.top, 4)
                Text(item.title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(on ? (Palette.isLight ? Palette.text : Palette.lime) : Palette.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .padding(.top, 2)
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 89)
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Palette.card))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(Palette.selBorder, lineWidth: on ? 2 : 0)
            )
            .overlay(alignment: .topTrailing) {
                if on {
                    CheckBadge(size: 17)
                        .offset(x: -3.5, y: 3.5)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .scaleEffect(bump ? 0.92 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.5), value: bump)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: on)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(item.title)
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}

// MARK: - 04 Pick a daily goal (Step 3 of 5)

struct DailyGoalScreen: View {
    @EnvironmentObject var app: AppState
    let back: () -> Void
    let next: () -> Void

    var body: some View {
        ScreenFrame {
            StepHeader(step: 3, total: 5, onBack: back)
            VStack(alignment: .leading, spacing: 0) {
                TitleText(text: "Pick a daily goal", size: 31)
                    .padding(.top, 24)
                Text("Commit to your goal, not to the app.")
                    .font(.system(size: 15))
                    .foregroundStyle(Palette.text2)
                    .padding(.top, 13)
                Text("Every quest takes 3 minutes or less.")
                    .font(.system(size: 13))
                    .foregroundStyle(Palette.text2)
                    .padding(.top, 5)
                VStack(spacing: 12) {
                    ForEach(Array(Catalog.dailyGoals.enumerated()), id: \.element.id) { i, g in
                        DailyGoalCard(goal: g, on: app.s.dailyMin == g.id) { app.s.dailyMin = g.id }
                            .fadeUp(Double(i) * 0.06)
                    }
                }
                .padding(.top, 18)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } footer: {
            PrimaryButton(title: "I'm in", action: next)
        }
    }
}

struct DailyGoalCard: View {
    let goal: DailyGoalOption
    let on: Bool
    let tap: () -> Void

    var body: some View {
        Button {
            Haptic.tap(); tap()
        } label: {
            HStack(spacing: 0) {
                HStack(alignment: .bottom, spacing: 3) {
                    ForEach(1...4, id: \.self) { b in
                        RoundedRectangle(cornerRadius: 2)
                            .fill(b <= goal.bars ? (on ? Palette.lime : Palette.text2) : Palette.barTrack)
                            .frame(width: 4.5, height: CGFloat(6 + b * 4))
                    }
                }
                .frame(width: 28, height: 22, alignment: .bottomLeading)
                .padding(.leading, 19)
                VStack(alignment: .leading, spacing: 3) {
                    Text(goal.title)
                        .font(.system(size: 18.5, weight: .bold))
                        .tracking(-0.3)
                        .foregroundStyle(Palette.text)
                    Text(goal.sub)
                        .font(.system(size: 13.5))
                        .foregroundStyle(Palette.text2)
                }
                .padding(.leading, 17)
                Spacer()
                if let b = goal.badge {
                    Text(b)
                        .font(.system(size: 11.5, weight: .bold))
                        .foregroundStyle(Palette.limeText)
                        .padding(.horizontal, 10)
                        .frame(height: 24)
                        .background(Capsule().fill(Palette.lime))
                        .padding(.trailing, 15)
                }
                RadioDot(on: on, size: 23)
                    .padding(.trailing, 18)
            }
            .frame(height: 83)
            .background(CardBackground(selected: on))
            .animation(.easeOut(duration: 0.2), value: on)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("\(goal.title), \(goal.sub)")
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}

// MARK: - 05 Building your plan (Step 4 of 5)

struct BuildingScreen: View {
    @EnvironmentObject var app: AppState
    let back: () -> Void
    let next: () -> Void
    @State private var pct: Double = 0
    @State private var timer: Timer?

    private var rows: [(String, Double)] {
        let skin = Catalog.skins.first { $0.id == app.s.skin }?.title.lowercased() ?? "your"
        let hair = Catalog.hairs.first { $0.id == app.s.hair }?.title ?? "Your"
        return [
            ("Skin quests for \(skin) skin", 25),
            ("\(hair) hair care", 50),
            ("\(app.s.dailyMin) min fitted to your mornings", 75),
            ("Choosing your first quest", 100),
        ]
    }

    var body: some View {
        ScreenFrame {
            StepHeader(step: 4, total: 5, onBack: back)
            VStack(spacing: 0) {
                TitleText(text: "Building your plan", size: 31, align: .center)
                    .padding(.top, 28)
                ZStack {
                    ProgressRing(value: pct / 100, lineWidth: 9)
                    HStack(alignment: .firstTextBaseline, spacing: 1) {
                        Text("\(Int(pct))")
                            .font(.system(size: 48, weight: .bold))
                            .tracking(-1.5)
                            .monospacedDigit()
                            .contentTransition(.numericText(value: pct))
                        Text("%")
                            .font(.system(size: 27, weight: .bold))
                    }
                    .foregroundStyle(Palette.text)
                }
                .frame(width: 181, height: 181)
                .padding(.top, 36)
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(rows.enumerated()), id: \.offset) { i, r in
                        let done = pct >= r.1 && !(i == rows.count - 1 && pct < 100)
                        let active = !done && (i == 0 || pct >= rows[i - 1].1)
                        HStack(spacing: 13) {
                            ZStack {
                                if done {
                                    Circle().fill(Palette.tealDim)
                                    LXIcon(kind: .check, size: 12, color: Palette.teal, weight: 3)
                                } else if active {
                                    Spinner(size: 20)
                                } else {
                                    Circle().stroke(Palette.radio, lineWidth: 1.3)
                                }
                            }
                            .frame(width: 20, height: 20)
                            Text(r.0)
                                .font(.system(size: 15.5))
                                .foregroundStyle(done ? Palette.text : Palette.text2)
                        }
                        .frame(height: 45.5)
                        .opacity(done || active ? 1 : 0.5)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 7)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(CardBackground())
                .padding(.top, 40)
            }
        } footer: {
            LockNote(text: "Built from your answers. No face scores.")
                .padding(.bottom, 12)
        }
        .onAppear(perform: run)
        .onDisappear { timer?.invalidate() }
    }

    private func run() {
        pct = 0
        let start = Date()
        // Building motion board: the ring fills over about 3.5 s, slowing at the end.
        let total: TimeInterval = 3.5
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0 / 30.0, repeats: true) { t in
            let p = min(1, Date().timeIntervalSince(start) / total)
            let eased = 1 - pow(1 - p, 2.4)
            Task { @MainActor in
                pct = (eased * 100).rounded(.down)
                if p >= 1 {
                    t.invalidate()
                    Haptic.success()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { next() }
                }
            }
        }
    }
}

struct Spinner: View {
    var size: CGFloat = 20
    @State private var spin = false
    var body: some View {
        ZStack {
            Circle().stroke(Palette.radio, lineWidth: 2)
            Circle().trim(from: 0, to: 0.3)
                .stroke(Palette.lime, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                .rotationEffect(.degrees(spin ? 360 : 0))
        }
        .frame(width: size, height: size)
        .onAppear {
            withAnimation(.linear(duration: 0.9).repeatForever(autoreverses: false)) { spin = true }
        }
    }
}
