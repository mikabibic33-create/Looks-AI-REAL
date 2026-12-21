import SwiftUI

@main
struct LooksAIApp: App {
    @State private var store = AppStore()

    init() { Fonts.register() }

    var body: some Scene {
        WindowGroup {
            if Tour.on {
                TourView()
            } else {
                mainRoot
            }
        }
    }

    private var mainRoot: some View {
        Group {
            RootView()
                .environment(store)
                .environment(\.palette, store.palette)
                .preferredColorScheme(store.palette.isDark ? .dark : .light)
                .tint(store.palette.accent)
        }
    }
}

struct RootView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.scenePhase) private var scenePhase
    @State private var splash = !Shot.active || Shot.name == "splash"

    var body: some View {
        ZStack {
            if store.onboarded {
                MainTabs()
                    .transition(.asymmetric(insertion: .opacity.combined(with: .scale(scale: 1.04)),
                                            removal: .opacity))
            } else {
                OnboardingFlow()
                    .transition(.opacity)
            }
        }
        .overlay {
            if splash {
                SplashView { withAnimation(.easeOut(duration: 0.45)) { splash = false } }
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.6), value: store.onboarded)
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { store.rollDay() }
        }
    }
}

/// Opening animation: the mark draws in, the leaf pops, the name slides up.
struct SplashView: View {
    @Environment(\.palette) private var p
    var done: () -> Void
    @State private var ring: CGFloat = 0
    @State private var leaf = false
    @State private var name = false

    var body: some View {
        ZStack {
            GlowBackground()
            VStack(spacing: 18) {
                ZStack {
                    RoundedRectangle(cornerRadius: 26, style: .continuous).fill(p.deep)
                        .frame(width: 96, height: 96)
                    Circle().trim(from: 0, to: ring)
                        .stroke(p.onDeep.opacity(0.85), style: StrokeStyle(lineWidth: 5, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .frame(width: 66, height: 66)
                    Image(systemName: "leaf.fill").font(.system(size: 30, weight: .semibold)).foregroundStyle(p.onDeep)
                        .scaleEffect(leaf ? 1 : 0.2).opacity(leaf ? 1 : 0)
                }
                Text("Looks AI").font(.inter(30, .bold)).foregroundStyle(p.text)
                    .offset(y: name ? 0 : 14).opacity(name ? 1 : 0)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.7)) { ring = 1 }
            withAnimation(.spring(response: 0.45, dampingFraction: 0.55).delay(0.45)) { leaf = true }
            withAnimation(.easeOut(duration: 0.4).delay(0.65)) { name = true }
            if Shot.name != "splash" { DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) { done() } }
        }
    }
}

// MARK: - Onboarding flow, in the order of the full app flow file

enum OnbStep: Int, CaseIterable {
    // 1 · Welcome and onboarding
    case welcome, aboutYou, yourBody, goals, looksAreas, train, firstWeek
    // 2 · Build your week
    case buildWeek
    // 3 · Companion and teen mode
    case companion, teenMode
    // 4 · Photo, face scan and glow-up
    case photoTips, howItWorks, frontPhoto, photoCheck, dayOne, analysing, faceScan, glowUp, bestVersion, compare
    // 5 · Zoom-out moment
    case zoomOut
    // 6 · Your plan
    case buildingPlan, planReady, firstWins, firstQuest, streak, morningTip, yourPlan
    // 7 · Paywall
    case paywall, freeTrial, trialStarted

    /// Steps 2 to 7 of the "About you" questions show the dots.
    var questionIndex: Int? {
        switch self {
        case .aboutYou: return 0
        case .yourBody: return 1
        case .goals: return 2
        case .looksAreas: return 3
        case .train: return 4
        case .firstWeek: return 5
        default: return nil
        }
    }
}

struct OnboardingFlow: View {
    @Environment(AppStore.self) private var store
    @State private var step: OnbStep = Shot.onbStep ?? .welcome
    @State private var forward = true

    var body: some View {
        ZStack {
            GlowBackground()
            content
                .id(step)
                .transition(.asymmetric(
                    insertion: .move(edge: forward ? .trailing : .leading).combined(with: .opacity),
                    removal: .move(edge: forward ? .leading : .trailing).combined(with: .opacity)))
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.88), value: step)
    }

    func next() {
        forward = true
        if step == .trialStarted || step == .yourPlan && store.profile.plan != .none {
            store.onboarded = true
            return
        }
        if step == .companion && !store.profile.teenMode {
            step = .photoTips; return
        }
        if let n = OnbStep(rawValue: step.rawValue + 1) { step = n }
    }

    func back() {
        forward = false
        if step == .photoTips && !store.profile.teenMode { step = .companion; return }
        if let b = OnbStep(rawValue: step.rawValue - 1) { step = b }
    }

    func jump(_ s: OnbStep) { forward = s.rawValue > step.rawValue; step = s }

    @ViewBuilder
    private var content: some View {
        let nav = OnbNav(next: next, back: back, jump: jump)
        switch step {
        case .welcome: WelcomeView(nav: nav)
        case .aboutYou: AboutYouView(nav: nav)
        case .yourBody: YourBodyView(nav: nav)
        case .goals: GoalsView(nav: nav)
        case .looksAreas: LooksAreasView(nav: nav)
        case .train: TrainView(nav: nav)
        case .firstWeek: FirstWeekView(nav: nav)
        case .buildWeek: BuildWeekView(nav: nav)
        case .companion: CompanionView(nav: nav)
        case .teenMode: TeenModeView(nav: nav)
        case .photoTips: PhotoTipsView(nav: nav)
        case .howItWorks: HowItWorksView(nav: nav)
        case .frontPhoto: FrontPhotoView(nav: nav)
        case .photoCheck: PhotoCheckView(nav: nav)
        case .dayOne: DayOnePhotoView(nav: nav)
        case .analysing: AnalysingView(nav: nav)
        case .faceScan: FaceScanView(nav: nav)
        case .glowUp: GlowUpView(nav: nav)
        case .bestVersion: BestVersionView(nav: nav)
        case .compare: ComparePhotosView(nav: nav)
        case .zoomOut: ZoomOutView(nav: nav)
        case .buildingPlan: BuildingPlanView(nav: nav)
        case .planReady: PlanReadyView(nav: nav)
        case .firstWins: FirstWinsView(nav: nav)
        case .firstQuest: FirstQuestView(nav: nav)
        case .streak: StreakView(nav: nav)
        case .morningTip: MorningTipView(nav: nav)
        case .yourPlan: YourPlanView(nav: nav)
        case .paywall: PaywallView(nav: nav)
        case .freeTrial: FreeTrialView(nav: nav)
        case .trialStarted: TrialStartedView(nav: nav)
        }
    }
}

struct OnbNav {
    var next: () -> Void
    var back: () -> Void
    var jump: (OnbStep) -> Void
}

/// Header used on the question screens: back arrow, step dots and "02 / 07".
struct OnbHeader: View {
    @Environment(\.palette) private var p
    let nav: OnbNav
    let index: Int
    var total = 7

    var body: some View {
        HStack {
            Button(action: nav.back) {
                Image(systemName: "chevron.left").font(.system(size: 17, weight: .semibold)).foregroundStyle(p.text)
            }
            Spacer()
            StepDots(count: total, current: index + 1)
            Spacer()
            Text(String(format: "%02d / %02d", index + 1, total))
                .font(.inter(12, .semibold)).foregroundStyle(p.accentText)
                .contentTransition(.numericText())
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }
}

/// Bottom area of an onboarding screen: main button and an optional link under it.
struct OnbFooter: View {
    let title: String
    var style: PrimaryButton.Kind = .deep
    var link: String? = nil
    var note: String? = nil
    var action: () -> Void
    var linkAction: () -> Void = {}
    @Environment(\.palette) private var p

    var body: some View {
        VStack(spacing: 12) {
            PrimaryButton(title: title, style: style, action: action)
            if let link { TextLinkButton(title: link, action: linkAction) }
            if let note {
                HStack(spacing: 6) {
                    Image(systemName: "lock").font(.system(size: 11))
                    Text(note).font(.inter(12))
                }
                .foregroundStyle(p.secondary)
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 12)
    }
}
