import SwiftUI

enum AppTab: String, CaseIterable {
    case today = "Today", meals = "Meals", learn = "Learn", progress = "Progress"
    var icon: IconKind {
        switch self { case .today: return .home; case .meals: return .soup; case .learn: return .book; case .progress: return .chart }
    }
}

struct MainView: View {
    @State private var tab: AppTab = .today

    var body: some View {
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
            TabBar(tab: $tab)
                .padding(.horizontal, 20)
                .padding(.bottom, 2)
        }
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
                        LXIcon(kind: t.icon, size: 23, color: on ? Palette.lime : Palette.tabInactive, weight: 1.6)
                        Text(t.rawValue)
                            .font(.system(size: 11.5, weight: on ? .semibold : .medium))
                            .foregroundStyle(on ? Palette.lime : Palette.tabInactive)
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
        .shadow(color: .black.opacity(0.45), radius: 18, y: 8)
    }
}

// MARK: - Today (Figma screen 10)

struct TodayView: View {
    @EnvironmentObject var app: AppState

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
                Text(hello)
                    .font(.system(size: 32, weight: .bold))
                    .tracking(-1)
                    .foregroundStyle(.white)
                    .padding(.top, 4)
                pills
                    .padding(.top, 13)
                planCard
                    .padding(.top, 14)
                Text("Quests")
                    .font(.system(size: 21, weight: .bold))
                    .tracking(-0.4)
                    .foregroundStyle(.white)
                    .padding(.top, 18)
                VStack(spacing: 8) {
                    ForEach(Catalog.quests) { q in
                        QuestRow(quest: q, done: app.isDone(q.id)) {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { app.toggle(q.id) }
                        }
                    }
                }
                .padding(.top, 12)
            }
            .padding(.horizontal, Metrics.side)
            .padding(.bottom, 110)
        }
        .background(Palette.bg.ignoresSafeArea())
    }

    private var pills: some View {
        HStack(spacing: 8) {
            HStack(spacing: 7) {
                LXIcon(kind: app.goalIcon, size: 15, color: Palette.text2, weight: 1.8)
                (Text("Your goal: ").foregroundColor(Palette.text2) + Text(app.goalTitle).bold().foregroundColor(.white))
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
                    .foregroundStyle(Palette.lime)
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
                ProgressRing(value: Double(done) / Double(Catalog.quests.count), lineWidth: 7, track: Color(hex: 0x1C2222))
                VStack(spacing: 0) {
                    Text("\(done)/\(Catalog.quests.count)")
                        .font(.system(size: 27, weight: .bold))
                        .tracking(-0.8)
                        .foregroundStyle(.white)
                        .contentTransition(.numericText())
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
                            .foregroundStyle(Color(hex: 0xDDE2E1))
                        GeometryReader { g in
                            ZStack(alignment: .leading) {
                                Capsule().fill(Palette.barTrack)
                                Capsule().fill(Palette.teal)
                                    .frame(width: g.size.width * CGFloat(n) / CGFloat(max(1, qs.count)))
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
    let tap: () -> Void

    var body: some View {
        Button {
            if done { Haptic.tap() } else { Haptic.success() }
            tap()
        } label: {
            HStack(spacing: 0) {
                ZStack {
                    if done {
                        CheckBadge(size: 21).transition(.scale.combined(with: .opacity))
                    } else {
                        Circle().stroke(Palette.radio, lineWidth: 1.3).frame(width: 21, height: 21)
                    }
                }
                .frame(width: 21, height: 21)
                .padding(.leading, 14)
                Text(quest.title)
                    .font(.system(size: 15.5))
                    .foregroundStyle(done ? Color(hex: 0x767F7E) : .white)
                    .strikethrough(done, color: Color(hex: 0x767F7E))
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                    .padding(.leading, 10)
                Spacer(minLength: 8)
                Text("\(quest.mins) min")
                    .font(.system(size: 12.5))
                    .foregroundStyle(Palette.text3)
                XPPill(big: false)
                    .padding(.leading, 11)
                    .padding(.trailing, 14)
            }
            .frame(height: 53)
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Palette.card))
        }
        .buttonStyle(PressStyle(scale: 0.985))
        .accessibilityLabel("\(quest.title)\(done ? ", done" : "")")
    }
}
