import SwiftUI
import UIKit

// Design page, area 7 "Progress": Progress tab, Adding up your week (both steps),
// Your week is in and the Weekly report. The Sunday photo with the ghost overlay
// is FrontPhotoScreen(mode: "sunday"); Progress photos and Compare two dates are in FaceScreens.

/// This week's days with how many quests were kept on each.
func weekDays(_ app: AppState) -> [(String, Int, Bool)] {
    let cal = Calendar.current
    let today = Date()
    let start = cal.date(byAdding: .day, value: -(cal.component(.weekday, from: today) - 1), to: today) ?? today
    let f = DateFormatter(); f.dateFormat = "EEEEE"
    return (0..<7).map { k in
        let d = cal.date(byAdding: .day, value: k, to: start) ?? today
        let n = (app.s.done[AppState.dayKey(d)] ?? []).count
        return (f.string(from: d), n, cal.isDateInToday(d))
    }
}

struct StreakPill: View {
    let days: Int
    var body: some View {
        HStack(spacing: 6) {
            MiniFlame(size: 15)
            Text("\(days)-day streak").font(.system(size: 14.5, weight: .semibold)).foregroundStyle(Palette.text)
        }
        .padding(.horizontal, 13).frame(height: 36)
        .background(Capsule().fill(Palette.isLight ? Palette.card : Color.white.opacity(0.08)))
        .overlay(Capsule().strokeBorder(Palette.isLight ? Palette.outline : Color.white.opacity(0.14)))
    }
}

// MARK: - Progress tab (AppProgress)

struct ProgressTab: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    @State private var bars = false

    var body: some View {
        let w = weekDays(app)
        let kept = w.reduce(0) { $0 + $1.1 }
        let target = max(27, Catalog.quests.count * 3)
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("WEEK \(max(1, app.s.checkIns.count + 1)) OF 6 · \(dayLabel(-(Calendar.current.component(.weekday, from: Date()) - 1)).uppercased()) TO \(dayLabel(7 - Calendar.current.component(.weekday, from: Date())).uppercased())")
                            .font(.system(size: 12.5, weight: .semibold)).tracking(0.5).foregroundStyle(Palette.text3)
                        TitleText(text: "Progress", size: 33)
                    }
                    Spacer()
                    HStack(spacing: 8) {
                        StreakPill(days: app.liveStreak)
                        CircleButton(system: "person.fill", size: 38) { router.go(.profile) }
                            .accessibilityLabel("Profile")
                    }
                    .padding(.bottom, 4)
                }
                .padding(.top, 10).stagger(0)
                // Week card: ring and day bars that grow (Charts motion).
                GlassCard {
                    HStack(spacing: 20) {
                        ZStack {
                            ProgressRing(value: bars ? Double(kept) / Double(target) : 0, lineWidth: 11, track: Palette.track)
                                .animation(.timingCurve(0.2, 0.8, 0.3, 1, duration: 1.2), value: bars)
                            VStack(spacing: 0) {
                                Text("\(kept)/\(target)").font(.system(size: 27, weight: .bold)).tracking(-0.8).foregroundStyle(Palette.text)
                                Text("habits kept").font(.system(size: 12.5)).foregroundStyle(Palette.text3)
                            }
                        }
                        .frame(width: 118, height: 118)
                        VStack(alignment: .leading, spacing: 10) {
                            Text("This week").font(.system(size: 18, weight: .semibold)).foregroundStyle(Palette.text)
                            HStack(alignment: .bottom, spacing: 8) {
                                ForEach(Array(w.enumerated()), id: \.offset) { k, d in
                                    VStack(spacing: 7) {
                                        ZStack(alignment: .bottom) {
                                            Capsule().fill(Palette.isLight ? Palette.track : Color.white.opacity(0.08))
                                            Capsule().fill(Palette.lime)
                                                .frame(height: bars ? max(d.1 > 0 ? 10 : 0, 74 * CGFloat(d.1) / CGFloat(Catalog.quests.count)) : 0)
                                                .animation(.timingCurve(0.2, 0.8, 0.3, 1, duration: 0.8).delay(Double(k) * 0.07), value: bars)
                                        }
                                        .frame(width: 18, height: 74)
                                        Text(d.0).font(.system(size: 12, weight: d.2 ? .bold : .regular)).foregroundStyle(d.2 ? Palette.text : Palette.text3)
                                    }
                                }
                            }
                        }
                    }
                    .padding(20)
                }
                .padding(.top, 16).stagger(1)
                HStack {
                    Text("Your week in 30 seconds").font(.system(size: 20, weight: .bold)).foregroundStyle(Palette.text)
                    Spacer()
                    Text("Sunday").font(.system(size: 15.5)).foregroundStyle(Palette.text3)
                }
                .padding(.top, 26)
                Button { router.go(.weekIsIn) } label: {
                    HStack(spacing: 10) {
                        Image("oats_jar_chia").resizable().scaledToFill().frame(width: 140, height: 324).clipped()
                            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                        VStack(spacing: 10) {
                            HStack(spacing: 10) {
                                FillImage(name: "pw_meals", height: 156)
                                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                                FillImage(name: "rp_skin", height: 156)
                                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                            }
                            ZStack(alignment: .bottom) {
                                FillImage(name: "salmon_hero", height: 158)
                                ZStack {
                                    Circle().fill(Color(hex: 0xCEF668)).frame(width: 54, height: 54)
                                    Image(systemName: "play.fill").font(.system(size: 20)).foregroundStyle(Color(hex: 0x0A1205)).offset(x: 2)
                                }
                                .frame(maxHeight: .infinity)
                                Text("Week \(max(1, app.s.checkIns.count + 1)) recap · ready Sunday").font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(Color(hex: 0x0A1205)).padding(.horizontal, 11).frame(height: 28)
                                    .background(Capsule().fill(Color(hex: 0xCEF668))).padding(.bottom, 10)
                            }
                            .frame(height: 158)
                            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                        }
                    }
                }
                .buttonStyle(PressStyle(scale: 0.985))
                .padding(.top, 12).stagger(2)
                HStack(spacing: 10) {
                    stat(app.loggedToday.count + Meals.today.filter { app.mealEaten($0.id) }.count, "meals logged")
                    stat(app.s.lessonsDone.count, "lessons")
                    stat(kept, "quests")
                }
                .padding(.top, 12).stagger(3)
                VStack(spacing: 10) {
                    link("sparkles", Palette.accentText, "Your glow-up", "Now and your potential") { router.go(.glowUp) }
                    link("camera.fill", Palette.teal, app.s.dayOnePhotos ? "Sunday photo" : "Take your day-one photo", app.s.dayOnePhotos ? "Same spot, same light" : "Sets up your Glow-up") {
                        router.go(app.s.dayOnePhotos ? .checkIn : .howItWorks)
                    }
                    link("chart.bar.doc.horizontal", Palette.violet, "Weekly report", "Habits kept and next week") { router.go(.addingUp) }
                }
                .padding(.top, 14).stagger(4)
                Text("Wins this week").font(.system(size: 20, weight: .bold)).foregroundStyle(Palette.text).padding(.top, 26)
                GlassCard {
                    VStack(spacing: 0) {
                        let wins = winLines(kept)
                        ForEach(Array(wins.enumerated()), id: \.offset) { k, line in
                            HStack(spacing: 12) {
                                CheckBadge(size: 22)
                                Text(line).font(.system(size: 16)).foregroundStyle(Palette.text)
                                Spacer()
                            }
                            .padding(.horizontal, 18).frame(height: 54)
                            if k < wins.count - 1 { RowDivider() }
                        }
                    }
                }
                .padding(.top, 12)
            }
            .padding(.horizontal, Metrics.side)
            .padding(.bottom, 110)
        }
        .background(AuroraBackground())
        .onAppear { bars = true }
    }

    private func winLines(_ kept: Int) -> [String] {
        var out: [String] = []
        if app.liveStreak > 0 { out.append("\(app.liveStreak)-day streak going") }
        if kept > 0 { out.append("\(kept) quests done this week") }
        if !app.s.lessonsDone.isEmpty { out.append("\(app.s.lessonsDone.count) lessons finished") }
        if out.isEmpty { out.append("Tick your first quest to start") }
        return out
    }
    private func stat(_ n: Int, _ l: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            CountUp(to: n, duration: 0.9, font: .system(size: 32, weight: .bold), color: Palette.accentText)
            Text(l).font(.system(size: 13.5)).foregroundStyle(Palette.text2)
        }
        .frame(maxWidth: .infinity, alignment: .leading).padding(16)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Palette.isLight ? Palette.card : Color.white.opacity(0.055)))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(Palette.isLight ? Palette.outline.opacity(0.6) : Color.white.opacity(0.09)))
    }
    private func link(_ i: String, _ c: Color, _ t: String, _ s: String, _ a: @escaping () -> Void) -> some View {
        GlassCard { ListRow(system: i, tint: c, title: t, sub: s, action: a) }
    }
}

// MARK: - Adding up your week (LD4, LD5)

struct AddingUpScreen: View {
    var body: some View {
        BuildingPlanScreen(title: "Adding up your week",
                           rows: [("Sleep", "6 of 7 nights"), ("Food", "9 of 14 meals"), ("Skin", "5 of 7 days"), ("Posture", "2 of 7 days")],
                           captions: ["Week 1 · counting your habits", "Finding your best area", "Finding your best day", "Done"],
                           next: .weekIsIn)
    }
}

// MARK: - Your week is in (LD6)

struct WeekIsInScreen: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    @State private var p = 0.0
    var body: some View {
        AuroraScreen(scroll: false) {
            VStack(alignment: .leading, spacing: 0) {
                PhotoOrbit(centre: AnyView(
                    ZStack {
                        Circle().stroke(Palette.track, lineWidth: 8).frame(width: 104, height: 104)
                        Circle().trim(from: 0, to: p).stroke(Palette.lime, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                            .rotationEffect(.degrees(-90)).frame(width: 104, height: 104)
                        Text("\(Int(p * 100))%").font(.system(size: 26, weight: .bold)).foregroundStyle(Palette.text)
                            .contentTransition(.numericText(value: p))
                    }))
                    .frame(maxWidth: .infinity).padding(.top, 60)
                Spacer()
                Eyebrow(text: "Week 1 · \(dayLabel(-6).uppercased()) to \(dayLabel(0).uppercased())", color: Palette.text3).stagger(2)
                TitleText(text: "You kept 21 of 27 habits. Sleep was your best area this week.", size: 27).padding(.top, 10).stagger(3)
                HStack(spacing: 8) {
                    chip("bolt.fill", "+340 XP"); chip("star.fill", "Best day Thursday")
                }
                .padding(.top, 14).stagger(4)
            }
            .padding(.horizontal, Metrics.side)
        } footer: {
            PrimaryButton(title: "See my report") { router.replace(.weeklyReport) }.padding(.top, 30)
        }
        .onAppear { withAnimation(.timingCurve(0.2, 0.8, 0.3, 1, duration: 1.6).delay(0.4)) { p = 0.78 } }
    }
    private func chip(_ s: String, _ t: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: s).font(.system(size: 12)).foregroundStyle(Palette.accentText)
            Text(t).font(.system(size: 14.5, weight: .semibold)).foregroundStyle(Palette.text)
        }
        .padding(.horizontal, 12).frame(height: 36)
        .background(Capsule().fill(Palette.isLight ? Palette.card : Color.white.opacity(0.07)))
        .overlay(Capsule().strokeBorder(Palette.isLight ? Palette.outline : Color.white.opacity(0.12)))
    }
}

// MARK: - Weekly report (LA3)

/// The four photo tiles with a bar each (Sleep, Skin, Food, Posture).
struct ReportTiles: View {
    @State private var grow = false
    private let tiles: [(String, String, String, Double, Bool)] = [
        ("rp_sleep", "Sleep", "6 of 7 nights", 6.0 / 7, true), ("rp_skin", "Skin", "5 of 7 days", 5.0 / 7, true),
        ("rp_food", "Food", "9 of 14 meals", 9.0 / 14, true), ("rp_posture", "Posture", "2 of 7 days", 2.0 / 7, false)]
    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
            ForEach(Array(tiles.enumerated()), id: \.offset) { i, t in
                VStack(alignment: .leading, spacing: 0) {
                    FillImage(name: t.0, height: 104)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(t.1).font(.system(size: 18, weight: .semibold)).foregroundStyle(Palette.text)
                        Text(t.2).font(.system(size: 14)).foregroundStyle(Palette.text3)
                        GeometryReader { g in
                            ZStack(alignment: .leading) {
                                Capsule().fill(Palette.isLight ? Palette.track : Color.white.opacity(0.1))
                                Capsule().fill(t.4 ? Palette.lime : Palette.teal).frame(width: grow ? g.size.width * t.3 : 0)
                                    .animation(.timingCurve(0.2, 0.8, 0.3, 1, duration: 0.9).delay(0.2 + Double(i) * 0.1), value: grow)
                            }
                        }
                        .frame(height: 5).padding(.top, 10)
                    }
                    .padding(14)
                }
                .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Palette.isLight ? Palette.card : Color.white.opacity(0.055)))
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(Palette.isLight ? Palette.outline.opacity(0.6) : Color.white.opacity(0.09)))
            }
        }
        .onAppear { grow = true }
    }
}

struct WeeklyReportScreen: View {
    @EnvironmentObject var router: Router
    @State private var ring = 0.0
    var body: some View {
        AuroraScreen {
            VStack(alignment: .leading, spacing: 0) {
                NavHeader(onBack: { router.home() })
                HeadBlock(eyebrow: "\(dayLabel(0, "EEEE, MMM d")) · Week 1 done", title: "Week 1 report", sub: "You kept 21 of 27 habits. Sleep was your best area this week.")
                    .padding(.horizontal, Metrics.side).padding(.top, 18).stagger(0)
                GlassCard {
                    HStack(spacing: 16) {
                        ZStack {
                            Circle().stroke(Palette.track, lineWidth: 8)
                            Circle().trim(from: 0, to: ring).stroke(Palette.lime, style: StrokeStyle(lineWidth: 8, lineCap: .round)).rotationEffect(.degrees(-90))
                            Text("\(Int(ring * 100))%").font(.system(size: 18, weight: .bold)).foregroundStyle(Palette.text).contentTransition(.numericText(value: ring))
                        }
                        .frame(width: 66, height: 66)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Habits kept").font(.system(size: 18, weight: .semibold)).foregroundStyle(Palette.text)
                            Text("Best day was Thursday").font(.system(size: 14)).foregroundStyle(Palette.text3)
                        }
                        Spacer()
                        XPPill(text: "+340 XP", big: false)
                    }
                    .padding(18)
                }
                .padding(.horizontal, Metrics.side).padding(.top, 20).stagger(1)
                ReportTiles().padding(.horizontal, Metrics.side).padding(.top, 14).stagger(2)
                Text("Next week").font(.system(size: 21, weight: .bold)).foregroundStyle(Palette.text)
                    .padding(.horizontal, Metrics.side).padding(.top, 26)
                VStack(alignment: .leading, spacing: 6) {
                    Eyebrow(text: "Week 2 · Skin routine")
                    Text("Add a 2-minute night routine").font(.system(size: 19, weight: .bold)).foregroundStyle(Palette.text)
                    Text("Cleanse, then retinol three nights a week. Posture stays as a 1-minute reset.").font(.system(size: 14.5)).foregroundStyle(Palette.text2)
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Palette.limeDim.opacity(Palette.isLight ? 0.7 : 0.3)))
                .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(Palette.selBorder, lineWidth: 1.5))
                .padding(.horizontal, Metrics.side).padding(.top, 12)
            }
        } footer: {
            PrimaryButton(title: "Start week 2") { router.home() }
        }
        .onAppear { withAnimation(.timingCurve(0.2, 0.8, 0.3, 1, duration: 1.2).delay(0.3)) { ring = 0.78 } }
    }
}
