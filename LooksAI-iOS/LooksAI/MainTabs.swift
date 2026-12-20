import SwiftUI

enum AppTab: String, CaseIterable {
    case today = "Today", meals = "Meals", learn = "Learn", progress = "Progress"
    var icon: IconKind {
        switch self { case .today: return .home; case .meals: return .soup; case .learn: return .book; case .progress: return .chart }
    }
}

struct MainView: View {
    @State private var tab: AppTab = Shot.name.flatMap { Shot.tabs[$0] } ?? .today
    @EnvironmentObject var router: Router
    @EnvironmentObject var net: NetworkWatch

    var body: some View {
        NavigationStack(path: $router.path) {
            ZStack(alignment: .bottom) {
                Palette.bg.ignoresSafeArea()
                Group {
                    switch tab {
                    case .today: TodayView()
                    case .meals: MealsView()
                    case .learn: LearnView()
                    case .progress: ProgressTab()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                // Motion: tab content cross-fades and rises a little on switch.
                .id(tab)
                .transition(.opacity.combined(with: .offset(y: 8)))
                TabBar(tab: $tab)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 2)
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Route.self) { r in
                RouteView(route: r)
                    .toolbar(.hidden, for: .navigationBar)
            }
        }
        .overlay {
            if !net.online { OfflineScreen().transition(.opacity) }
        }
        .onAppear {
            if let n = Shot.name, let r = Shot.routes[n], router.path.isEmpty {
                var t = Transaction(); t.disablesAnimations = true
                withTransaction(t) { router.path = [r] }
            }
        }
        .animation(.easeInOut(duration: 0.3), value: net.online)
    }
}

/// Floating pill tab bar from the Figma Today screen.
struct TabBar: View {
    @Binding var tab: AppTab
    @Namespace private var ns

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases, id: \.self) { t in
                let on = t == tab
                Button {
                    Haptic.tap()
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.8)) { tab = t }
                } label: {
                    VStack(spacing: 4) {
                        LXIcon(kind: t.icon, size: 23, color: on ? Palette.accentText : Palette.tabInactive, weight: 1.6)
                        Text(t.rawValue)
                            .font(.system(size: 11.5, weight: on ? .semibold : .medium))
                            .foregroundStyle(on ? Palette.accentText : Palette.tabInactive)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background {
                        if on {
                            Capsule().fill(Palette.tabActive).matchedGeometryEffect(id: "pill", in: ns)
                        }
                    }
                }
                .buttonStyle(PressStyle(scale: 0.95))
                .accessibilityLabel(t.rawValue)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        .padding(6)
        .frame(height: 66)
        .background(Capsule().fill(Palette.tabBar))
        .overlay(Capsule().strokeBorder(Palette.tabBorder, lineWidth: 1))
        .shadow(color: Palette.shadow, radius: 18, y: 8)
    }
}

// MARK: - Today (Figma screen 10)

struct TodayView: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    @State private var quickLog = false
    // Quest tick motion: the count flashes lime and grows, a "+1" floats up, the ring pulses.
    @State private var bump = false
    @State private var plusOne = false

    private var hello: String {
        let h = Calendar.current.component(.hour, from: Date())
        return h < 12 ? "Good morning" : h < 18 ? "Good afternoon" : "Good evening"
    }
    private var dateLine: String {
        let f = DateFormatter(); f.dateFormat = "EEEE, MMM d"
        return f.string(from: Date())
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                Text(dateLine)
                    .font(.system(size: 14.5))
                    .foregroundStyle(Palette.text2)
                    .padding(.top, 10)
                HStack(alignment: .center) {
                    Text(hello)
                        .font(.system(size: 32, weight: .bold))
                        .tracking(-1)
                        .foregroundStyle(Palette.text)
                    Spacer()
                    Button { router.go(.profile) } label: {
                        Image(app.s.women ? "avatar_w" : "avatar_m").resizable().scaledToFill()
                            .frame(width: 40, height: 40).clipShape(Circle())
                            .overlay(Circle().strokeBorder(Palette.lime, lineWidth: 2).padding(-3))
                    }
                    .buttonStyle(PressStyle(scale: 0.92))
                    .accessibilityLabel("Profile")
                }
                .padding(.top, 4)
                .stagger(0)
                pills
                    .padding(.top, 13)
                    .stagger(1)
                planCard
                    .padding(.top, 14)
                    .stagger(2)
                Text("Quests")
                    .font(.system(size: 21, weight: .bold))
                    .tracking(-0.4)
                    .foregroundStyle(Palette.text)
                    .padding(.top, 18)
                VStack(spacing: 8) {
                    ForEach(Array(Catalog.quests.enumerated()), id: \.element.id) { k, q in
                        QuestRow(quest: q, done: app.isDone(q.id), open: q.route.map { r in { router.go(r) } }) {
                            let was = app.isDone(q.id)
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { app.toggle(q.id) }
                            if !was { celebrate() }
                        }
                        .stagger(3 + k / 3)
                    }
                }
                .padding(.top, 12)
                extras
            }
            .padding(.horizontal, Metrics.side)
            .padding(.bottom, 110)
        }
        .background(Palette.bg.ignoresSafeArea())
        .sheet(isPresented: $quickLog) { QuickLogSheet() }
    }

    private func celebrate() {
        withAnimation(.timingCurve(0.3, 1.5, 0.5, 1, duration: 0.35)) { bump = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { withAnimation(.easeOut(duration: 0.3)) { bump = false } }
        plusOne = false
        withAnimation(.easeOut(duration: 0.9)) { plusOne = true }
        let done = Catalog.quests.filter { app.isDone($0.id) }.count
        if done == Catalog.quests.count {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { router.go(.allDone) }
        }
    }

    /// Up next, the Sunday check-in, quick log and the glow-up (design page "Today").
    private var extras: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("Up next").font(.system(size: 21, weight: .bold)).tracking(-0.4).foregroundStyle(Palette.text)
                Spacer()
                Button("Quick log") { Haptic.tap(); quickLog = true }
                    .font(.system(size: 15.5, weight: .medium)).foregroundStyle(Palette.accentText)
            }
            .padding(.top, 24)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    upNext("oats_jar_chia", "Breakfast · 7:30", "Overnight oats") { router.go(.typeMeal) }
                    upNext("skinstep_bg", "Routine · 8:15", "2-min skin routine") { router.go(.skinStep) }
                    upNext("learn_cleanse", "2-min lesson", "Rinse and cleanse") { router.go(.lesson("skin")) }
                    upNext("salmon_hero", "Dinner · 7:00", "Snap your plate") { router.go(.snapMeal) }
                }
            }
            .padding(.top, 12)
            Button { router.go(app.s.dayOnePhotos ? .checkIn : .howItWorks) } label: {
                HStack(spacing: 14) {
                    IconChip(system: "camera.fill", color: Palette.teal, size: 46)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(app.s.dayOnePhotos ? "Sunday check-in" : "Take your day-one photo").font(.system(size: 17, weight: .semibold)).foregroundStyle(Palette.text)
                        Text(app.s.dayOnePhotos ? "One photo, same window, same angle" : "30 seconds. Sets up your Glow-up.").font(.system(size: 14)).foregroundStyle(Palette.text3)
                    }
                    Spacer()
                    Image(systemName: "chevron.right").font(.system(size: 14, weight: .semibold)).foregroundStyle(Palette.text3)
                }
                .padding(16)
                .background(CardBackground())
            }
            .buttonStyle(PressStyle(scale: 0.985))
            .padding(.top, 14)
        }
    }

    private func upNext(_ img: String, _ tag: String, _ title: String, _ go: @escaping () -> Void) -> some View {
        Button { Haptic.tap(); go() } label: {
            ZStack(alignment: .bottomLeading) {
                Image(img).resizable().scaledToFill().frame(width: 188, height: 200).clipped()
                LinearGradient(colors: [.clear, .black.opacity(0.7)], startPoint: .center, endPoint: .bottom)
                Text(title).font(.system(size: 17, weight: .semibold)).foregroundStyle(.white).padding(14)
            }
            .frame(width: 188, height: 200)
            .overlay(alignment: .topLeading) { LimeTag(text: tag).padding(12) }
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
        .buttonStyle(PressStyle())
    }

    private var pills: some View {
        HStack(spacing: 8) {
            HStack(spacing: 7) {
                LXIcon(kind: app.goalIcon, size: 15, color: Palette.text2, weight: 1.8)
                (Text("Your goal: ").foregroundColor(Palette.text2) + Text(app.goalTitle).bold().foregroundColor(Palette.text))
                    .font(.system(size: 13))
                    .lineLimit(1)
            }
            .padding(.horizontal, 12)
            .frame(height: 30)
            .background(Capsule().fill(Palette.card))
            .layoutPriority(1)
            Spacer(minLength: 0)
            HStack(spacing: 5) {
                MiniFlame(size: 17)
                Text("\(app.liveStreak) day")
                    .font(.system(size: 13.5, weight: .bold))
                    .foregroundStyle(Palette.accentText)
            }
            .padding(.horizontal, 11)
            .frame(height: 30)
            .background(Capsule().fill(Palette.limeDim))
            HStack(spacing: 5) {
                LXIcon(kind: .snowflake, size: 15, color: Palette.teal, weight: 2)
                Text("\(app.s.freezes) freeze")
                    .font(.system(size: 13.5, weight: .bold))
                    .foregroundStyle(Palette.teal)
            }
            .padding(.horizontal, 11)
            .frame(height: 30)
            .background(Capsule().fill(Palette.tealDim))
        }
    }

    private var planCard: some View {
        let done = Catalog.quests.filter { app.isDone($0.id) }.count
        return HStack(spacing: 0) {
            ZStack {
                ProgressRing(value: Double(done) / Double(Catalog.quests.count), lineWidth: 7, track: Palette.track)
                    .scaleEffect(bump ? 1.06 : 1)
                    .animation(.timingCurve(0.2, 0.8, 0.3, 1, duration: 0.6), value: done)
                VStack(spacing: 0) {
                    Text("\(done)/\(Catalog.quests.count)")
                        .font(.system(size: 27, weight: .bold))
                        .tracking(-0.8)
                        .foregroundStyle(bump ? Palette.accentText : Palette.text)
                        .contentTransition(.numericText(value: Double(done)))
                        .scaleEffect(bump ? 1.18 : 1)
                        .overlay(alignment: .topTrailing) {
                            Text("+1").font(.system(size: 14, weight: .bold)).foregroundStyle(Palette.accentText)
                                .offset(x: 14, y: plusOne ? -22 : -6)
                                .opacity(plusOne ? 0 : (bump ? 1 : 0))
                        }
                    Text("done")
                        .font(.system(size: 12.5))
                        .foregroundStyle(Palette.text3)
                }
            }
            .frame(width: 97, height: 97)
            .padding(.leading, 21)
            VStack(alignment: .leading, spacing: 0) {
                ForEach(QuestCategory.allCases, id: \.self) { c in
                    let qs = Catalog.quests.filter { $0.cat == c }
                    let n = qs.filter { app.isDone($0.id) }.count
                    VStack(alignment: .leading, spacing: 9) {
                        Text(c.rawValue)
                            .font(.system(size: 14.5))
                            .foregroundStyle(Palette.text2)
                        GeometryReader { g in
                            ZStack(alignment: .leading) {
                                Capsule().fill(Palette.barTrack)
                                Capsule().fill(c == .body ? Palette.lime : (c == .skin ? Palette.teal : Palette.text2))
                                    .frame(width: g.size.width * CGFloat(n) / CGFloat(max(1, qs.count)))
                                    .animation(.timingCurve(0.2, 0.8, 0.3, 1, duration: 0.6), value: n)
                            }
                        }
                        .frame(height: 4)
                    }
                    .frame(height: 34, alignment: .top)
                }
            }
            .padding(.leading, 30)
            .padding(.trailing, 21)
            .padding(.top, 8)
        }
        .frame(height: 127)
        .background(CardBackground())
    }
}

struct QuestRow: View {
    let quest: Quest
    let done: Bool
    var open: (() -> Void)? = nil
    let tap: () -> Void
    @State private var pop = false

    var body: some View {
        HStack(spacing: 0) {
            Button {
                if done { Haptic.tap() } else { Haptic.success() }
                if !done {
                    // Today motion board: check pops with cubic-bezier(.3,1.6,.5,1) to 1.2, then settles.
                    withAnimation(.timingCurve(0.3, 1.6, 0.5, 1, duration: 0.3)) { pop = true }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { withAnimation(.spring(response: 0.3)) { pop = false } }
                }
                tap()
            } label: {
                ZStack {
                    if done {
                        CheckBadge(size: 21).transition(.scale(scale: 0.2).combined(with: .opacity))
                    } else {
                        Circle().stroke(Palette.radio, lineWidth: 1.3).frame(width: 21, height: 21)
                    }
                }
                .frame(width: 44, height: 53)
                .scaleEffect(pop ? 1.2 : 1)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.leading, 2)
            .accessibilityLabel("\(quest.title)\(done ? ", done" : "")")
            Button {
                if let open { Haptic.tap(); open() } else { tap() }
            } label: {
                HStack(spacing: 0) {
                    Text(quest.title)
                        .font(.system(size: 15.5))
                        .foregroundStyle(done ? Palette.textDone : Palette.text)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                        // Strikethrough draws from left to right.
                        .overlay(alignment: .leading) {
                            Rectangle().fill(Palette.textDone).frame(height: 1.3)
                                .scaleEffect(x: done ? 1 : 0, anchor: .leading)
                                .animation(.timingCurve(0.2, 0.8, 0.3, 1, duration: 0.35), value: done)
                        }
                        .opacity(done ? 0.75 : 1)
                    Spacer(minLength: 8)
                    if open != nil && !done {
                        Image(systemName: "play.circle.fill").font(.system(size: 17)).foregroundStyle(Palette.accentText).padding(.trailing, 8)
                    }
                    Text("\(quest.mins) min")
                        .font(.system(size: 12.5))
                        .foregroundStyle(Palette.text3)
                    XPPill(big: false)
                        .padding(.leading, 11)
                        .padding(.trailing, 14)
                }
                .frame(height: 53)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Palette.card))
        .scaleEffect(pop ? 0.985 : 1)
    }
}
