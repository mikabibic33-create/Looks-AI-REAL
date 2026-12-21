import SwiftUI

// MARK: - Tabs and navigation

enum MainTab: String, CaseIterable, Identifiable {
    case today = "Today", meals = "Meals", learn = "Learn", progress = "Progress"
    var id: String { rawValue }
    var icon: String {
        switch self {
        case .today: return "house.fill"
        case .meals: return "fork.knife"
        case .learn: return "book.fill"
        case .progress: return "chart.bar.fill"
        }
    }
}

/// Every screen you can push to from a tab.
enum Route: Hashable {
    // Today
    case player(PlayerKind), allDone, checkIn, checkInResult, differentWeek, examWeek, lossGrief, paused
    // Meals
    case water, snapMeal, checkEstimate, typeMeal, quickLog, howWeGotThis, nutritionSettings
    // Learn
    case learnHub, lessonPlayer, lesson(String), treatments, lipFiller, treatmentsSurgical, noseSurgery, treatmentsTeen,
         browShape, browTint, neckPlayer
    // Progress
    case progressPhotos, weeklyReport, compare
    // Profile
    case profile, settings, gloSettings, notifications, alarm, lockAlarm, notifPreviews, widgets,
         planBilling, cancelTrial, restored, paymentFailed, yourPlan
}

struct MainTabs: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    @State private var tab: MainTab = Shot.tab
    @State private var paths: [MainTab: NavigationPath] = Shot.paths
    @State private var showGlo = false

    var body: some View {
        ZStack(alignment: .bottom) {
            ForEach(MainTab.allCases) { t in
                NavigationStack(path: binding(for: t)) {
                    root(for: t)
                        .navigationDestination(for: Route.self) { r in
                            RouteView(route: r)
                                .toolbar(.hidden, for: .navigationBar)
                        }
                        .toolbar(.hidden, for: .navigationBar)
                }
                .opacity(tab == t ? 1 : 0)
                .allowsHitTesting(tab == t)
            }

            if (paths[tab]?.isEmpty ?? true) {
                TabBar(tab: $tab, onGlo: { showGlo = true })
                    .padding(.horizontal, 16)
                    .padding(.bottom, 4)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: paths[tab]?.isEmpty ?? true)
        .sheet(isPresented: $showGlo) {
            GloChatView()
                .environment(store)
                .environment(\.palette, p)
                .presentationDetents([.large])
                .presentationCornerRadius(28)
        }
    }

    private func binding(for t: MainTab) -> Binding<NavigationPath> {
        Binding(get: { paths[t] ?? NavigationPath() }, set: { paths[t] = $0 })
    }

    @ViewBuilder private func root(for t: MainTab) -> some View {
        switch t {
        case .today: TodayView()
        case .meals: MealsView()
        case .learn: LearnView()
        case .progress: ProgressTabView()
        }
    }
}

struct TabBar: View {
    @Environment(\.palette) private var p
    @Binding var tab: MainTab
    var onGlo: () -> Void
    @Namespace private var ns

    var body: some View {
        HStack(spacing: 10) {
            HStack(spacing: 0) {
                ForEach(MainTab.allCases) { t in
                    let on = tab == t
                    Button {
                        if tab != t { Haptics.tap() }
                        withAnimation(.spring(response: 0.38, dampingFraction: 0.78)) { tab = t }
                    } label: {
                        VStack(spacing: 3) {
                            Image(systemName: t.icon).font(.system(size: 17, weight: .semibold))
                                .symbolEffect(.bounce, value: on)
                            Text(t.rawValue).font(.inter(10, .semibold))
                        }
                        .foregroundStyle(on ? p.accentText : p.text)
                        .frame(maxWidth: .infinity).frame(height: 54)
                        .background {
                            if on {
                                Capsule().fill(p.chip).matchedGeometryEffect(id: "tab", in: ns)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(6)
            .background(Capsule().fill(.ultraThinMaterial))
            .background(Capsule().fill(p.isDark ? Color.white.opacity(0.06) : Color.white.opacity(0.72)))
            .overlay(Capsule().stroke(p.isDark ? Color.white.opacity(0.1) : Color.white.opacity(0.55), lineWidth: 1))
            .shadow(color: .black.opacity(p.isDark ? 0.4 : 0.08), radius: 18, y: 8)

            Button(action: { Haptics.tap(); onGlo() }) {
                Image(systemName: "face.smiling")
                    .font(.system(size: 26, weight: .medium))
                    .foregroundStyle(p.accentText)
                    .frame(width: 66, height: 66)
                    .background(Circle().fill(.ultraThinMaterial))
                    .background(Circle().fill(p.isDark ? Color.white.opacity(0.06) : Color.white.opacity(0.72)))
                    .overlay(Circle().stroke(p.isDark ? Color.white.opacity(0.1) : Color.white.opacity(0.55), lineWidth: 1))
                    .shadow(color: .black.opacity(p.isDark ? 0.4 : 0.08), radius: 18, y: 8)
            }
            .buttonStyle(PressStyle())
        }
    }
}

/// Builds the screen for a route.
struct RouteView: View {
    let route: Route
    var body: some View {
        switch route {
        case .player(let k): PlayerView(kind: k)
        case .allDone: AllDoneView()
        case .checkIn: CheckInView()
        case .checkInResult: CheckInResultView()
        case .differentWeek: DifferentWeekView()
        case .examWeek: ExamWeekView()
        case .lossGrief: LossGriefView()
        case .paused: PausedView()
        case .water: WaterTrackerView()
        case .snapMeal: SnapMealView()
        case .checkEstimate: CheckEstimateView()
        case .typeMeal: TypeMealView()
        case .quickLog: QuickLogView()
        case .howWeGotThis: HowWeGotThisView()
        case .nutritionSettings: NutritionSettingsView()
        case .learnHub: LearnHubView()
        case .lessonPlayer: LessonPlayerView()
        case .lesson(let id): LessonDetailView(id: id)
        case .treatments: TreatmentsHubView()
        case .lipFiller: TreatmentDetailView(kind: .lipFiller)
        case .treatmentsSurgical: TreatmentsSurgicalView()
        case .noseSurgery: TreatmentDetailView(kind: .nose)
        case .treatmentsTeen: TreatmentsTeenView()
        case .browShape: BrowShapeView()
        case .browTint: LessonDetailView(id: "brows-tint")
        case .neckPlayer: PlayerView(kind: .neck)
        case .progressPhotos: ProgressPhotosView()
        case .weeklyReport: WeeklyReportView()
        case .compare: CompareDatesView()
        case .profile: ProfileView()
        case .settings: SettingsView()
        case .gloSettings: GloSettingsView()
        case .notifications: NotificationsView()
        case .alarm: AlarmSettingsView()
        case .lockAlarm: LockAlarmView()
        case .notifPreviews: NotificationPreviewsView()
        case .widgets: WidgetsPreviewView()
        case .planBilling: PlanBillingView()
        case .cancelTrial: CancelTrialView()
        case .restored: PurchasesRestoredView()
        case .paymentFailed: PaymentFailedView()
        case .yourPlan: YourPlanView(nav: OnbNav(next: {}, back: {}, jump: { _ in }))
        }
    }
}

/// A small inline note used for things that don't need their own screen (offline, camera off).
struct InlineNote: View {
    @Environment(\.palette) private var p
    let icon: String
    let text: String
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon).font(.system(size: 13, weight: .semibold)).foregroundStyle(p.accentText)
            Text(text).font(.inter(12)).foregroundStyle(p.text)
            Spacer()
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(p.chip))
    }
}

/// Avatar button used on the top right of the tab screens. Opens Profile.
struct AvatarLink: View {
    @Environment(\.palette) private var p
    var body: some View {
        NavigationLink(value: Route.profile) {
            FacePhoto(radius: 20).frame(width: 36, height: 36)
                .clipShape(Circle())
                .overlay(Circle().stroke(.white, lineWidth: 2))
        }
        .buttonStyle(PressStyle())
    }
}

struct StreakPill: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: store.paused ? "pause.fill" : "flame.fill").font(.system(size: 11)).foregroundStyle(p.accentText)
            Text(store.paused ? "Streak paused" : "\(store.streak)-day streak").font(.inter(12, .semibold)).foregroundStyle(p.text)
        }
        .padding(.horizontal, 12).frame(height: 30)
        .background(Capsule().fill(p.isDark ? Color.white.opacity(0.08) : Color.white.opacity(0.72)))
        .overlay(Capsule().stroke(p.isDark ? Color.white.opacity(0.1) : Color.white.opacity(0.55), lineWidth: 1))
    }
}
