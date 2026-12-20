import SwiftUI
import UIKit
import StoreKit

// Design page, area 4 "Paywall": Paywall (men and women), Free trial, Trial started,
// Plan and billing, Cancel trial, Purchases restored and Payment failed.

// MARK: - App Store purchases (StoreKit 2)

/// Product ids to create in App Store Connect: app.looksai.plus.yearly and app.looksai.plus.monthly,
/// both auto-renewing in one group, the yearly one with a 7-day free trial.
/// Until they exist, buying falls back to a local trial so the screens can be tried.
@MainActor
final class Store: ObservableObject {
    static let ids = ["app.looksai.plus.yearly", "app.looksai.plus.monthly"]
    @Published var products: [Product] = []
    @Published var busy = false

    func load() async {
        products = (try? await Product.products(for: Self.ids)) ?? []
    }

    func price(_ id: String, fallback: String) -> String {
        products.first { $0.id == id }?.displayPrice ?? fallback
    }

    enum Outcome { case bought, cancelled, failed, local }

    func buy(_ id: String) async -> Outcome {
        guard let p = products.first(where: { $0.id == id }) else { return .local }
        busy = true
        defer { busy = false }
        do {
            let r = try await p.purchase()
            switch r {
            case .success(let result):
                if case .verified(let t) = result { await t.finish(); return .bought }
                return .failed
            case .userCancelled: return .cancelled
            default: return .failed
            }
        } catch {
            return .failed
        }
    }

    /// Returns true when an active Looks AI Plus purchase is found.
    func restore() async -> Bool {
        try? await AppStore.sync()
        for await r in Transaction.currentEntitlements {
            if case .verified(let t) = r, Self.ids.contains(t.productID) { return true }
        }
        return false
    }
}

func dayLabel(_ offset: Int, _ fmt: String = "MMM d") -> String {
    let d = Calendar.current.date(byAdding: .day, value: offset, to: Date()) ?? Date()
    let f = DateFormatter(); f.dateFormat = fmt; return f.string(from: d)
}

// MARK: - Paywall (O5, P7)

struct PlusPaywallScreen: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    @StateObject private var store = Store()
    @State private var pick = "yearly"
    var body: some View {
        AuroraScreen {
            VStack(alignment: .leading, spacing: 0) {
                HStack { Spacer(); CircleButton(icon: .xmark, size: 42) { router.back() } }
                    .padding(.horizontal, Metrics.side - 2).padding(.top, 6)
                HeadBlock(eyebrow: "Looks AI Plus", title: app.s.women ? "Your full plan, every day." : "Unlock your full plan.", sub: "Here is what unlocks today.")
                    .padding(.horizontal, Metrics.side).padding(.top, 4)
                    .stagger(0)
                HStack(spacing: 10) {
                    card("pw_meals", "Meals", app.s.women ? "Cook-alongs" : "40+ recipes", 0)
                    card("pw_lessons", "Lessons", app.s.women ? "2-min guides" : "2-min videos", 1)
                    card("pw_routines", "Routines", "Quests + XP", 2)
                }
                .padding(.horizontal, Metrics.side).padding(.top, 20)
                VStack(alignment: .leading, spacing: 12) {
                    tick("Full results and weekly progress video")
                    tick("Ask Glo anything, any time")
                    tick("All meals, lessons and routines")
                }
                .padding(.horizontal, Metrics.side).padding(.top, 18)
                .stagger(2)
                VStack(spacing: 12) {
                    plan("yearly", "Yearly", "\(store.price("app.looksai.plus.yearly", fallback: "$39.99")) a year · $0.77 a week", badge: "Best value")
                    plan("monthly", "Monthly", "\(store.price("app.looksai.plus.monthly", fallback: "$9.99")) a month", badge: nil)
                }
                .padding(.horizontal, Metrics.side).padding(.top, 18)
                .stagger(3)
            }
        } footer: {
            VStack(spacing: 10) {
                ShineButton(title: "Continue") {
                    app.s.planPick = pick
                    if pick == "yearly" { router.go(.freeTrial) } else { buy() }
                }
                Text("Cancel in 2 taps in the app. No hidden fees.").font(.system(size: 13.5)).foregroundStyle(Palette.text3)
                HStack(spacing: 10) {
                    Button("Restore purchase") { restore() }
                    Text("·")
                    Link("Terms", destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!)
                    Text("·")
                    Link("Privacy", destination: URL(string: "https://www.apple.com/legal/privacy/")!)
                }
                .font(.system(size: 13.5)).foregroundStyle(Palette.text3).tint(Palette.text3)
            }
        }
        .task { await store.load() }
    }

    private func buy() {
        Task {
            switch await store.buy("app.looksai.plus.monthly") {
            case .bought, .local:
                app.s.plan = "plus"; app.s.trialStarted = AppState.dayKey(); router.replace(.trialStarted)
            case .failed: router.go(.paymentFailed)
            case .cancelled: break
            }
        }
    }
    private func restore() {
        Task {
            if await store.restore() { app.s.plan = "plus"; router.go(.restored) }
        }
    }

    private func card(_ img: String, _ t: String, _ s: String, _ i: Int) -> some View {
        ZStack(alignment: .bottomLeading) {
            Image(img + (app.s.women ? "_w" : "")).resizable().scaledToFill().frame(height: 160).frame(maxWidth: .infinity).clipped()
            LinearGradient(colors: [.clear, .black.opacity(0.75)], startPoint: .center, endPoint: .bottom)
            VStack(alignment: .leading, spacing: 0) {
                Text(t).font(.system(size: 18, weight: .bold)).foregroundStyle(.white)
                Text(s).font(.system(size: 12.5)).foregroundStyle(.white.opacity(0.8))
            }
            .padding(10)
        }
        .frame(height: 160)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        // Feature cards pop in one after another (Features motion board: .97 → 1.02 → 1).
        .stagger(1 + i)
    }
    private func tick(_ t: String) -> some View {
        HStack(spacing: 11) {
            CheckBadge(size: 22)
            Text(t).font(.system(size: 16.5)).foregroundStyle(Palette.text)
        }
    }
    private func plan(_ id: String, _ t: String, _ s: String, badge: String?) -> some View {
        let on = pick == id
        return Button { Haptic.tap(); withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) { pick = id } } label: {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 8) {
                        Text(t).font(.system(size: 19, weight: .bold)).foregroundStyle(Palette.text)
                        if let badge {
                            Text(badge).font(.system(size: 12, weight: .bold)).foregroundStyle(Palette.limeText)
                                .padding(.horizontal, 9).frame(height: 24).background(Capsule().fill(Palette.lime))
                        }
                    }
                    Text(s).font(.system(size: 14.5)).foregroundStyle(Palette.text2)
                }
                Spacer()
                RadioDot(on: on, size: 25)
            }
            .padding(.horizontal, 20).frame(height: 84)
            .background(RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(on ? Palette.limeDim.opacity(Palette.isLight ? 0.8 : 0.35) : (Palette.isLight ? Palette.card : Color.white.opacity(0.055))))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(on ? Palette.selBorder : (Palette.isLight ? Palette.outline : Color.white.opacity(0.1)), lineWidth: on ? 2 : 1))
            .scaleEffect(on ? 1 : 0.985)
        }
        .buttonStyle(PressStyle())
    }
}

// MARK: - Free trial (P1)

struct FreeTrialScreen: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    @StateObject private var store = Store()
    @State private var line = false
    var body: some View {
        AuroraScreen {
            VStack(alignment: .leading, spacing: 0) {
                NavHeader()
                HeadBlock(eyebrow: "Looks AI Plus · Yearly", title: "How your free trial works",
                          sub: "7 days free, then \(store.price("app.looksai.plus.yearly", fallback: "$39.99")) a year. We remind you before you pay.")
                    .padding(.horizontal, Metrics.side).padding(.top, 18).stagger(0)
                GlassCard {
                    VStack(alignment: .leading, spacing: 0) {
                        step("lock.open.fill", true, "Today · \(dayLabel(0))", "Full access starts", "Every meal, lesson and routine, plus Glo.", 0)
                        step("bell.fill", false, dayLabel(5), "We remind you", "A notification 2 days before you pay.", 1)
                        step("star.fill", false, dayLabel(7), "Trial ends", "\(store.price("app.looksai.plus.yearly", fallback: "$39.99")) for the year. That is $0.77 a week.", 2)
                    }
                    .padding(20)
                }
                .padding(.horizontal, Metrics.side).padding(.top, 24).stagger(1)
            }
        } footer: {
            VStack(spacing: 8) {
                ShineButton(title: store.busy ? "One moment…" : "Start free trial") { start() }
                Text("No charge today. Cancel before \(dayLabel(7)) and you pay nothing.")
                    .font(.system(size: 14)).foregroundStyle(Palette.text2).multilineTextAlignment(.center)
                Text("Billed through the App Store").font(.system(size: 13)).foregroundStyle(Palette.text3)
            }
        }
        .task { await store.load() }
        .onAppear { withAnimation(.easeInOut(duration: 1.2).delay(0.4)) { line = true } }
    }

    private func start() {
        Task {
            switch await store.buy("app.looksai.plus.yearly") {
            case .bought, .local:
                Haptic.success()
                app.s.plan = "trial"; app.s.trialStarted = AppState.dayKey()
                app.setTip(on: true, hour: app.s.tipHour, minute: app.s.tipMinute)
                router.replace(.trialStarted)
            case .failed: router.go(.paymentFailed)
            case .cancelled: break
            }
        }
    }

    private func step(_ icon: String, _ first: Bool, _ when: String, _ t: String, _ s: String, _ i: Int) -> some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(spacing: 0) {
                ZStack {
                    Circle().fill(first ? Palette.lime : (Palette.isLight ? Palette.card2 : Color.white.opacity(0.1)))
                    Image(systemName: icon).font(.system(size: 15, weight: .semibold)).foregroundStyle(first ? Palette.limeText : Palette.text)
                }
                .frame(width: 42, height: 42)
                if i < 2 {
                    ZStack(alignment: .top) {
                        Rectangle().fill(Palette.isLight ? Palette.outline : Color.white.opacity(0.15)).frame(width: 2)
                        Rectangle().fill(Palette.lime).frame(width: 2).frame(maxHeight: line && i == 0 ? .infinity : 0)
                    }
                    .frame(height: 50)
                }
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(when.uppercased()).font(.system(size: 12.5, weight: .semibold)).tracking(0.5)
                    .foregroundStyle(first ? Palette.accentText : Palette.text3)
                Text(t).font(.system(size: 18, weight: .semibold)).foregroundStyle(Palette.text)
                Text(s).font(.system(size: 14.5)).foregroundStyle(Palette.text2).fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 2)
        }
    }
}

// MARK: - Trial started (P2)

struct TrialStartedScreen: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    @State private var pop = false
    var body: some View {
        AuroraScreen(scroll: false) {
            VStack(spacing: 0) {
                ZStack {
                    Circle().fill(Palette.lime.opacity(0.14)).frame(width: 112, height: 112)
                        .overlay(Circle().strokeBorder(Palette.lime.opacity(0.45), lineWidth: 1.5))
                        .shadow(color: Palette.lime.opacity(0.4), radius: pop ? 30 : 0)
                    Image(systemName: "checkmark.seal.fill").font(.system(size: 48)).foregroundStyle(Palette.lime)
                        .scaleEffect(pop ? 1 : 0.2).rotationEffect(.degrees(pop ? 0 : -30))
                }
                .padding(.top, 70)
                Text("You're in, \(app.firstName)").font(.system(size: 32, weight: .bold)).tracking(-0.8).foregroundStyle(Palette.text)
                    .padding(.top, 30).stagger(1)
                Text("Your free trial has started. Here's what happens next.").font(.system(size: 16.5)).foregroundStyle(Palette.text2)
                    .multilineTextAlignment(.center).padding(.top, 8).padding(.horizontal, 40).stagger(2)
                GlassCard {
                    VStack(spacing: 0) {
                        row("lock.open.fill", Palette.accentText, "Full access", "Today", true)
                        RowDivider()
                        row("bell.fill", Palette.teal, "Reminder", dayLabel(5, "EEE, MMM d"), false)
                        RowDivider()
                        row("creditcard.fill", Palette.orange, "First charge", dayLabel(7, "EEE, MMM d"), false)
                    }
                }
                .padding(.horizontal, Metrics.side).padding(.top, 26).stagger(3)
            }
        } footer: {
            VStack(spacing: 12) {
                PrimaryButton(title: "Start my day") { if app.s.onboarded { router.home() } else { app.s.onboarded = true } }
                HStack(spacing: 6) {
                    Image(systemName: "info.circle").font(.system(size: 13))
                    Text("Manage it any time in Profile › Plan and billing").font(.system(size: 13.5))
                }
                .foregroundStyle(Palette.text3)
            }
        }
        .onAppear {
            Haptic.success()
            withAnimation(.timingCurve(0.3, 1.6, 0.5, 1, duration: 0.6).delay(0.15)) { pop = true }
        }
    }
    private func row(_ i: String, _ c: Color, _ t: String, _ v: String, _ hi: Bool) -> some View {
        HStack(spacing: 14) {
            IconChip(system: i, color: c, size: 36)
            Text(t).font(.system(size: 17, weight: .medium)).foregroundStyle(Palette.text)
            Spacer()
            Text(v).font(.system(size: 15.5, weight: hi ? .semibold : .regular)).foregroundStyle(hi ? Palette.accentText : Palette.text3)
        }
        .padding(.horizontal, 18).frame(height: 64)
    }
}

// MARK: - Plan and billing (P3)

struct PlanBillingScreen: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    @StateObject private var store = Store()
    @State private var remind = true
    private var dayN: Int {
        guard let k = app.s.trialStarted else { return 1 }
        let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"
        guard let d = f.date(from: k) else { return 1 }
        return min(7, (Calendar.current.dateComponents([.day], from: d, to: Date()).day ?? 0) + 1)
    }
    var body: some View {
        AuroraScreen {
            VStack(alignment: .leading, spacing: 0) {
                NavHeader(title: "Plan and billing")
                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Looks AI Plus").font(.system(size: 22, weight: .bold)).foregroundStyle(Palette.text)
                            Text(app.s.plan == "free" ? "Not started" : "\(app.s.planPick.capitalized) · \(app.s.plan == "trial" ? "free trial" : "active")")
                                .font(.system(size: 15)).foregroundStyle(Palette.text2)
                        }
                        Spacer()
                        HStack(spacing: 6) {
                            Image(systemName: "hourglass").font(.system(size: 12)).foregroundStyle(Palette.accentText)
                            Text("Day \(dayN) of 7").font(.system(size: 14.5, weight: .semibold)).foregroundStyle(Palette.text)
                        }
                        .padding(.horizontal, 12).frame(height: 32)
                        .background(Capsule().fill(Palette.isLight ? Palette.card2 : Color.white.opacity(0.08)))
                    }
                    HStack(spacing: 6) {
                        ForEach(0..<7, id: \.self) { i in
                            Capsule().fill(i < dayN ? Palette.lime : (Palette.isLight ? Palette.track : Color.white.opacity(0.15))).frame(height: 4)
                        }
                    }
                    .padding(.top, 16)
                    HStack {
                        Text("Started \(app.s.trialStarted.map(prettyDay) ?? dayLabel(0))").font(.system(size: 14)).foregroundStyle(Palette.text3)
                        Spacer()
                        Text("\(store.price("app.looksai.plus.yearly", fallback: "$39.99")) on \(dayLabel(8 - dayN))").font(.system(size: 14, weight: .semibold)).foregroundStyle(Palette.text)
                    }
                    .padding(.top, 12)
                }
                .padding(20)
                .background(RoundedRectangle(cornerRadius: 24, style: .continuous).fill(Palette.limeDim.opacity(Palette.isLight ? 0.6 : 0.25)))
                .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).strokeBorder(Palette.selBorder.opacity(0.6), lineWidth: 1.2))
                .padding(.horizontal, Metrics.side).padding(.top, 10).stagger(0)
                GlassCard {
                    VStack(spacing: 0) {
                        HStack(spacing: 14) {
                            IconChip(system: "bell.fill", color: Palette.teal)
                            Text("Remind me before I pay").font(.system(size: 17, weight: .medium)).foregroundStyle(Palette.text)
                            Spacer()
                            Toggle("", isOn: $remind).labelsHidden().tint(Palette.lime)
                        }
                        .padding(.horizontal, 18).frame(height: 64)
                        RowDivider()
                        ListRow(system: "calendar", tint: Palette.blue, title: "Reminder date", value: dayLabel(6 - dayN, "EEE, MMM d"), chevron: false)
                    }
                }
                .padding(.horizontal, Metrics.side).padding(.top, 14).stagger(1)
                SectionLabel(text: "Change plan").padding(.horizontal, Metrics.side + 4).padding(.top, 22)
                HStack(spacing: 10) {
                    planCard("yearly", "Yearly", "\(store.price("app.looksai.plus.yearly", fallback: "$39.99")) a year")
                    planCard("monthly", "Monthly", "\(store.price("app.looksai.plus.monthly", fallback: "$9.99")) a month")
                }
                .padding(.horizontal, Metrics.side).padding(.top, 10).stagger(2)
                GlassCard {
                    VStack(spacing: 0) {
                        ListRow(system: "arrow.clockwise", tint: Palette.accentText, title: "Restore purchases") {
                            Task { if await store.restore() { app.s.plan = "plus" }; router.go(.restored) }
                        }
                        RowDivider()
                        ListRow(system: "list.bullet", tint: Palette.violet, title: "Payment history") {
                            if let u = URL(string: "https://reportaproblem.apple.com") { UIApplication.shared.open(u) }
                        }
                    }
                }
                .padding(.horizontal, Metrics.side).padding(.top, 14).stagger(3)
                Button { Haptic.tap(); router.go(.cancelTrial) } label: {
                    Text(app.s.plan == "trial" ? "Cancel free trial" : "Cancel plan").font(.lxButton).foregroundStyle(Palette.danger)
                        .frame(maxWidth: .infinity).frame(height: 56)
                        .background(Capsule().fill(Palette.dangerDim.opacity(Palette.isLight ? 1 : 0.5)))
                        .overlay(Capsule().strokeBorder(Palette.danger.opacity(0.35)))
                }
                .buttonStyle(PressStyle())
                .padding(.horizontal, Metrics.side).padding(.top, 18)
                HStack(spacing: 6) {
                    Image(systemName: "info.circle")
                    Text("Billing runs through your phone's app store.")
                }
                .font(.system(size: 13.5)).foregroundStyle(Palette.text3).frame(maxWidth: .infinity).padding(.top, 12)
            }
        }
        .task { await store.load() }
    }
    private func planCard(_ id: String, _ t: String, _ s: String) -> some View {
        let on = app.s.planPick == id
        return Button {
            Haptic.tap(); withAnimation(.spring(response: 0.3)) { app.s.planPick = id }
            if let u = URL(string: "https://apps.apple.com/account/subscriptions"), app.s.plan != "free" { UIApplication.shared.open(u) }
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(t).font(.system(size: 17, weight: .semibold)).foregroundStyle(Palette.text)
                    Text(s).font(.system(size: 13.5)).foregroundStyle(Palette.text3)
                }
                Spacer(minLength: 4)
                RadioDot(on: on, size: 24)
            }
            .padding(.horizontal, 16).frame(height: 72)
            .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Palette.isLight ? Palette.card : Color.white.opacity(0.055)))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(on ? Palette.selBorder : (Palette.isLight ? Palette.outline : Color.white.opacity(0.1)), lineWidth: on ? 2 : 1))
        }
        .buttonStyle(PressStyle())
    }
}

// MARK: - Cancel trial (P4)

struct CancelTrialScreen: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    @State private var reason = "Not using it"
    var body: some View {
        AuroraScreen {
            VStack(alignment: .leading, spacing: 0) {
                HStack { CircleButton(icon: .xmark) { router.back() }; Spacer() }
                    .padding(.horizontal, Metrics.side - 2).padding(.top, 6)
                HeadBlock(title: "Before you go", sub: "You keep full access until \(dayLabel(7)), and nothing is charged.")
                    .padding(.horizontal, Metrics.side).padding(.top, 16).stagger(0)
                GlassCard {
                    VStack(alignment: .leading, spacing: 14) {
                        SectionLabel(text: "You would lose")
                        lose("flame.fill", Palette.danger, "Your \(app.liveStreak)-day streak")
                        lose("fork.knife", Palette.accentText, "12 recipes and cook-alongs")
                        lose("book.fill", Palette.teal, "All 2-min lessons")
                        lose("sparkle", Palette.violet, "Glo, your daily coach")
                    }
                    .padding(18)
                }
                .padding(.horizontal, Metrics.side).padding(.top, 20).stagger(1)
                SectionLabel(text: "Why are you leaving?").padding(.horizontal, Metrics.side + 2).padding(.top, 22)
                WrapLayout(spacing: 9) {
                    ForEach(["Too expensive", "Not using it", "No results yet", "Something else"], id: \.self) { r in
                        Button { Haptic.tap(); withAnimation(.spring(response: 0.3)) { reason = r } } label: {
                            Text(r).font(.system(size: 15.5, weight: .medium))
                                .foregroundStyle(reason == r ? Palette.limeText : Palette.text)
                                .padding(.horizontal, 15).frame(height: 42)
                                .background(Capsule().fill(reason == r ? Palette.lime : (Palette.isLight ? Palette.card : Color.white.opacity(0.06))))
                                .overlay(Capsule().strokeBorder(reason == r ? .clear : (Palette.isLight ? Palette.outline : Color.white.opacity(0.14))))
                        }
                        .buttonStyle(PressStyle(scale: 0.95))
                    }
                }
                .padding(.horizontal, Metrics.side).padding(.top, 10).stagger(2)
                GlassCard {
                    HStack(spacing: 14) {
                        IconChip(system: "lightbulb.fill", color: Palette.orange, size: 42)
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Busy week?").font(.system(size: 17, weight: .semibold)).foregroundStyle(Palette.text)
                            Text("Switch to a light week instead. 3 quests a day, streak paused.").font(.system(size: 14)).foregroundStyle(Palette.text3)
                        }
                    }
                    .padding(16)
                }
                .padding(.horizontal, Metrics.side).padding(.top, 18).stagger(3)
            }
        } footer: {
            VStack(spacing: 2) {
                PrimaryButton(title: "Keep my plan") { router.back() }
                Button {
                    if let u = URL(string: "https://apps.apple.com/account/subscriptions") { UIApplication.shared.open(u) }
                } label: {
                    Text("Cancel in App Store").font(.system(size: 16, weight: .semibold)).foregroundStyle(Palette.danger).frame(height: 44)
                }
            }
        }
    }
    private func lose(_ i: String, _ c: Color, _ t: String) -> some View {
        HStack(spacing: 13) {
            IconChip(system: i, color: c, size: 34)
            Text(t).font(.system(size: 16.5)).foregroundStyle(Palette.text)
        }
    }
}

// MARK: - Purchases restored (P5) and Payment failed (P6)

struct ResultBadge: View {
    let system: String
    let color: Color
    var spin = false
    @State private var on = false
    var body: some View {
        ZStack {
            Circle().fill(color.opacity(0.14)).frame(width: 112, height: 112)
                .overlay(Circle().strokeBorder(color.opacity(0.5), lineWidth: 1.5))
                .shadow(color: color.opacity(0.35), radius: on ? 30 : 0)
            Image(systemName: system).font(.system(size: 42, weight: .semibold)).foregroundStyle(color)
                .rotationEffect(.degrees(spin && on ? 360 : 0))
                .scaleEffect(on ? 1 : 0.3)
        }
        .onAppear { withAnimation(.timingCurve(0.3, 1.4, 0.5, 1, duration: 0.8).delay(0.1)) { on = true } }
    }
}

struct RestoredScreen: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    var body: some View {
        AuroraScreen(scroll: false) {
            VStack(spacing: 0) {
                ResultBadge(system: "arrow.clockwise", color: Palette.teal, spin: true).padding(.top, 90)
                Text(app.s.plan == "free" ? "Nothing to restore" : "Purchases restored").font(.system(size: 32, weight: .bold)).tracking(-0.8).foregroundStyle(Palette.text).padding(.top, 34).stagger(1)
                Text(app.s.plan == "free" ? "We couldn't find Looks AI Plus on this Apple ID." : "Looks AI Plus · \(app.s.planPick.capitalized) is active on this phone again.")
                    .font(.system(size: 16.5)).foregroundStyle(Palette.text2).multilineTextAlignment(.center).padding(.horizontal, 40).padding(.top, 8).stagger(2)
                if app.s.plan != "free" {
                    GlassCard {
                        VStack(spacing: 0) {
                            ListRow(system: "crown.fill", tint: Palette.orange, title: "Plan", value: app.s.planPick.capitalized, chevron: false)
                            RowDivider()
                            ListRow(system: "calendar", tint: Palette.blue, title: "Renews", value: dayLabel(372, "MMM d, yyyy"), chevron: false)
                        }
                    }
                    .padding(.horizontal, Metrics.side).padding(.top, 26).stagger(3)
                }
            }
        } footer: {
            PrimaryButton(title: "Done") { router.back() }
        }
    }
}

struct PaymentFailedScreen: View {
    @EnvironmentObject var router: Router
    var body: some View {
        AuroraScreen(scroll: false) {
            VStack(spacing: 0) {
                HStack { CircleButton(icon: .xmark) { router.back() }; Spacer() }.padding(.horizontal, Metrics.side - 2).padding(.top, 6)
                ResultBadge(system: "exclamationmark.circle.fill", color: Palette.orange).padding(.top, 40)
                Text("Your payment didn't go through").font(.system(size: 32, weight: .bold)).tracking(-0.8).foregroundStyle(Palette.text)
                    .multilineTextAlignment(.center).padding(.horizontal, 30).padding(.top, 34).stagger(1)
                Text("Your app store couldn't charge you. Nothing was taken, and you keep full access while you sort it out.")
                    .font(.system(size: 16.5)).foregroundStyle(Palette.text2).multilineTextAlignment(.center).padding(.horizontal, 36).padding(.top, 10).stagger(2)
                GlassCard {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 10) { CheckBadge(size: 20); Text("Your streak and XP are safe").font(.system(size: 16)).foregroundStyle(Palette.text) }
                        HStack(spacing: 10) { CheckBadge(size: 20); Text("Meals, lessons and Glo still work").font(.system(size: 16)).foregroundStyle(Palette.text) }
                    }
                    .padding(18)
                }
                .padding(.horizontal, Metrics.side).padding(.top, 26).stagger(3)
            }
        } footer: {
            VStack(spacing: 2) {
                PrimaryButton(title: "Update payment") {
                    if let u = URL(string: "https://apps.apple.com/account/billing") { UIApplication.shared.open(u) }
                }
                TextLinkButton(title: "Not now") { router.back() }
            }
        }
    }
}
