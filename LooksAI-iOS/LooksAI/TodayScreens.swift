import SwiftUI
import UIKit

// Design page, area 5 "Today": Stand tall player, Routine reps (neck reset),
// Skin routine step, All done for today and the Sunday check-in.

extension Quest {
    /// The player a quest opens, if it has one.
    var route: Route? {
        switch id {
        case "standtall": return .standTall
        case "neck": return .routineReps
        case "skinam": return .skinStep
        case "lesson": return .lesson("skin")
        default: return nil
        }
    }
}

/// Thin segmented progress bars at the top of a player.
struct SegmentBars: View {
    let count: Int
    let index: Int
    let progress: Double
    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<count, id: \.self) { i in
                GeometryReader { g in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.white.opacity(0.25))
                        Capsule().fill(i < index ? Color(hex: 0xCEF668) : .white)
                            .frame(width: i < index ? g.size.width : (i == index ? g.size.width * progress : 0))
                    }
                }
                .frame(height: 3)
            }
        }
    }
}

/// Timer ring with the time left or the rep count in the middle.
struct TimerRing: View {
    let progress: Double
    let big: String
    let small: String
    var body: some View {
        ZStack {
            Circle().fill(Color.black.opacity(0.35))
            Circle().stroke(Color.white.opacity(0.18), lineWidth: 8)
            Circle().trim(from: 0, to: max(0.001, progress))
                .stroke(Color(hex: 0xCEF668), style: StrokeStyle(lineWidth: 8, lineCap: .round))
                .rotationEffect(.degrees(-90))
            VStack(spacing: 0) {
                Text(big).font(.system(size: 34, weight: .bold)).foregroundStyle(.white).monospacedDigit()
                    .contentTransition(.numericText())
                Text(small).font(.system(size: 13)).foregroundStyle(.white.opacity(0.7))
            }
        }
        .frame(width: 134, height: 134)
    }
}

struct RoundIcon: View {
    let system: String
    let action: () -> Void
    var body: some View {
        Button { Haptic.tap(); action() } label: {
            Image(systemName: system).font(.system(size: 15, weight: .semibold)).foregroundStyle(.white)
                .frame(width: 56, height: 56)
                .background(Circle().fill(Color.black.opacity(0.35)))
                .overlay(Circle().strokeBorder(Color.white.opacity(0.18)))
        }
        .buttonStyle(PressStyle(scale: 0.9))
    }
}

/// Shared full-photo player used by Stand tall and Neck reset.
struct CuePlayer: View {
    let tag: String
    let image: String
    let questId: String
    let kind: String          // "Cue" or "Move"
    let cues: [(String, String)]
    let seconds: Int           // per cue; 0 means count holds instead
    var holds = 6
    var quote: String? = nil
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    @State private var i = 0
    @State private var left = 0
    @State private var held = 0
    @State private var paused = false
    @State private var timer: Timer?
    @State private var done = false

    private var progress: Double {
        seconds > 0 ? 1 - Double(left) / Double(seconds) : Double(held) / Double(holds)
    }

    var body: some View {
        GeometryReader { g in
            ZStack(alignment: .top) {
                Image(image).resizable().scaledToFill()
                    .frame(width: g.size.width, height: g.size.height + g.safeAreaInsets.top + g.safeAreaInsets.bottom).clipped()
                    .ignoresSafeArea()
                LinearGradient(colors: [.clear, Color(hex: 0x05090A).opacity(0.85), Color(hex: 0x05090A)],
                               startPoint: UnitPoint(x: 0.5, y: 0.35), endPoint: .bottom).ignoresSafeArea()
                VStack(alignment: .leading, spacing: 0) {
                    HStack {
                        Text(tag).font(.system(size: 12.5, weight: .heavy)).foregroundStyle(Color(hex: 0x0A1205))
                            .padding(.horizontal, 11).frame(height: 30).background(Capsule().fill(Color(hex: 0xCEF668)))
                        Spacer()
                        CircleButton(icon: .xmark, size: 42) { stop(); router.back() }
                    }
                    SegmentBars(count: cues.count, index: i, progress: progress).padding(.top, 16)
                    Spacer()
                    if let quote {
                        HStack(spacing: 10) {
                            Image(systemName: "sparkle").font(.system(size: 13, weight: .bold)).foregroundStyle(Color(hex: 0x0A1205))
                                .frame(width: 28, height: 28).background(Circle().fill(LinearGradient(colors: [Color(hex: 0xCEF668), Color(hex: 0x46D8BE)], startPoint: .topLeading, endPoint: .bottomTrailing)))
                            Text("“\(quote)”").font(.system(size: 16)).foregroundStyle(.white)
                            Spacer()
                        }
                        .padding(12)
                        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Color.black.opacity(0.45)))
                        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(Color.white.opacity(0.12)))
                        .padding(.bottom, 20)
                    }
                    Text("\(kind.uppercased()) \(i + 1) OF \(cues.count)").font(.system(size: 12.5, weight: .semibold)).tracking(0.6)
                        .foregroundStyle(Color(hex: 0xCEF668))
                    Text(cues[i].0).font(.system(size: 34, weight: .bold)).tracking(-0.9).foregroundStyle(.white).padding(.top, 8)
                        .id("t\(i)").transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .opacity))
                    Text(cues[i].1).font(.system(size: 16.5)).foregroundStyle(Color(hex: 0xC5CCCB)).lineSpacing(3).padding(.top, 8)
                        .id("s\(i)").transition(.opacity)
                    HStack {
                        RoundIcon(system: "backward.fill") { go(-1) }
                        Spacer()
                        TimerRing(progress: progress,
                                  big: seconds > 0 ? String(format: "%d:%02d", left / 60, left % 60) : "\(held)",
                                  small: seconds > 0 ? "left" : "of \(holds) holds")
                            .onTapGesture { if seconds == 0 { hold() } }
                            .animation(.linear(duration: 1), value: progress)
                        Spacer()
                        RoundIcon(system: "forward.fill") { go(1) }
                    }
                    .padding(.horizontal, 12).padding(.top, 22)
                    HStack(spacing: 12) {
                        Button { Haptic.tap(); paused.toggle() } label: {
                            Text(paused ? "Resume" : "Pause").font(.lxButton).foregroundStyle(.white)
                                .frame(maxWidth: .infinity).frame(height: 58)
                                .background(Capsule().fill(Color.white.opacity(0.1)))
                                .overlay(Capsule().strokeBorder(Color.white.opacity(0.15)))
                        }
                        .buttonStyle(PressStyle())
                        Button { finishOrNext() } label: {
                            Text(i == cues.count - 1 ? (done ? "Done" : "Done  +10 XP") : (kind == "Move" ? "Next move" : "Next"))
                                .font(.lxButton).foregroundStyle(Color(hex: 0x0A1205))
                                .frame(maxWidth: .infinity).frame(height: 58)
                                .background(Capsule().fill(Color(hex: 0xCEF668)))
                        }
                        .buttonStyle(PressStyle())
                    }
                    .padding(.top, 22).padding(.bottom, Metrics.bottomGap)
                }
                .padding(.horizontal, Metrics.side)
                .animation(.spring(response: 0.45, dampingFraction: 0.85), value: i)
            }
        }
        .background(Color.black)
        .toolbar(.hidden, for: .navigationBar)
        .onAppear { reset(); start() }
        .onDisappear { stop() }
    }

    private func reset() { left = seconds; held = 0 }
    private func start() {
        stop()
        guard seconds > 0 else { return }
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            guard !paused else { return }
            if left > 0 { left -= 1 } else { Haptic.medium(); if i < cues.count - 1 { go(1) } }
        }
    }
    private func stop() { timer?.invalidate(); timer = nil }
    private func hold() {
        Haptic.tap()
        withAnimation(.spring(response: 0.3)) { held = min(holds, held + 1) }
        if held == holds && i < cues.count - 1 { DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { go(1) } }
    }
    private func go(_ d: Int) {
        let n = min(cues.count - 1, max(0, i + d))
        guard n != i else { return }
        i = n; reset()
    }
    private func finishOrNext() {
        if i < cues.count - 1 { Haptic.tap(); go(1); return }
        stop()
        if !done { done = true; Haptic.success(); app.complete(questId) }
        router.back()
    }
}

// MARK: - Stand tall (A3c)

struct StandTallScreen: View {
    var body: some View {
        CuePlayer(tag: "STAND TALL · 1 MIN", image: "st_bg", questId: "standtall", kind: "Cue",
                  cues: [("Feet under hips", "Weight even on both feet. Soften your knees."),
                         ("Ears over shoulders", "Tuck your chin a little and grow tall through the top of your head."),
                         ("Shoulders down and back", "Slide your shoulder blades into your back pockets."),
                         ("Breathe low", "Three slow breaths into your belly. Keep the height.")],
                  seconds: 15)
    }
}

// MARK: - Routine reps, neck reset (L8)

struct RoutineRepsScreen: View {
    var body: some View {
        CuePlayer(tag: "NECK RESET · 2 MIN", image: "reps_bg", questId: "neck", kind: "Move",
                  cues: [("Chin tucks", "Pull your chin straight back. Hold for 3 seconds, then let go."),
                         ("Side neck stretch", "Ear toward your shoulder. Hold for 5 slow breaths, then switch sides."),
                         ("Shoulder rolls", "Big slow circles back. Let your arms hang."),
                         ("Look over each shoulder", "Turn slowly to one side, then the other. Keep your chin level.")],
                  seconds: 0, holds: 6, quote: "Drop your shoulder. Breathe slowly.")
    }
}

// MARK: - Skin routine step (AppSkinStep)

struct SkinStepScreen: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    private let steps: [(String, String, String, Int)] = [
        ("Cleanse", "Lukewarm water and a gentle cleanser. Thirty seconds, then rinse.", "Small circles", 30),
        ("Pat dry", "Press a clean towel to your face. Don't rub. Leave your skin a little damp for moisturiser.", "Gentle presses", 15),
        ("Moisturise", "A pea-sized amount. Press it in from the centre out.", "Press, don't rub", 20),
        ("SPF", "Two finger-lengths for face and neck, every morning.", "Even layer", 20)]
    @State private var i = 1
    @State private var left = 15
    @State private var timer: Timer?
    var body: some View {
        GeometryReader { g in
            ZStack(alignment: .topLeading) {
                Image(i == 1 ? "skinstep_bg" : (i == 0 ? "learn_cleanse" : (i == 2 ? "learn_moisturise" : "learn_serum"))).resizable().scaledToFill()
                    .frame(width: g.size.width, height: g.size.height + g.safeAreaInsets.top + g.safeAreaInsets.bottom).clipped().ignoresSafeArea()
                    .id(i).transition(.opacity)
                LinearGradient(colors: [.clear, Color(hex: 0x05090A).opacity(0.9)], startPoint: UnitPoint(x: 0.5, y: 0.45), endPoint: .bottom).ignoresSafeArea()
                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 0) {
                            Text("STEP").font(.system(size: 13, weight: .heavy)).tracking(2).foregroundStyle(Color(hex: 0xCEF668))
                            Text(String(format: "%02d", i + 1)).font(.system(size: 88, weight: .heavy)).tracking(-3).foregroundStyle(.white)
                                .contentTransition(.numericText()).frame(height: 84)
                            Text("of 04").font(.system(size: 15)).foregroundStyle(.white.opacity(0.7))
                        }
                        Spacer()
                        CircleButton(icon: .xmark, size: 42) { timer?.invalidate(); router.back() }
                    }
                    Spacer()
                    HStack(spacing: 6) {
                        ForEach(0..<steps.count, id: \.self) { k in
                            VStack(alignment: .leading, spacing: 6) {
                                Capsule().fill(k <= i ? Color(hex: 0xCEF668) : Color.white.opacity(0.3)).frame(height: 3)
                                Text(steps[k].0).font(.system(size: 12.5, weight: k == i ? .semibold : .regular))
                                    .foregroundStyle(k == i ? .white : .white.opacity(0.6))
                            }
                        }
                    }
                    Text(steps[i].0).font(.custom("Georgia-Italic", size: 46)).foregroundStyle(.white).padding(.top, 22)
                        .id("n\(i)").transition(.move(edge: .trailing).combined(with: .opacity))
                    Text(steps[i].1).font(.system(size: 16.5)).foregroundStyle(Color(hex: 0xD0D6D5)).lineSpacing(3).padding(.top, 10)
                    HStack(spacing: 14) {
                        ZStack {
                            Circle().stroke(Color.white.opacity(0.2), lineWidth: 4)
                            Circle().trim(from: 0, to: 1 - Double(left) / Double(steps[i].3))
                                .stroke(Color(hex: 0xCEF668), style: StrokeStyle(lineWidth: 4, lineCap: .round)).rotationEffect(.degrees(-90))
                                .animation(.linear(duration: 1), value: left)
                        }
                        .frame(width: 42, height: 42)
                        VStack(alignment: .leading, spacing: 0) {
                            Text(String(format: "0:%02d", left)).font(.system(size: 20, weight: .bold)).foregroundStyle(.white).monospacedDigit()
                            Text(steps[i].2).font(.system(size: 13.5)).foregroundStyle(.white.opacity(0.7))
                        }
                        Spacer()
                        Button { next() } label: {
                            HStack(spacing: 6) {
                                Image(systemName: i == steps.count - 1 ? "checkmark" : "forward.fill").font(.system(size: 12))
                                Text(i == steps.count - 1 ? "Done" : "Next").font(.system(size: 17, weight: .semibold))
                            }
                            .foregroundStyle(Color(hex: 0x0A1205)).padding(.horizontal, 18).frame(height: 48)
                            .background(Capsule().fill(Color(hex: 0xCEF668)))
                        }
                        .buttonStyle(PressStyle(scale: 0.95))
                    }
                    .padding(14)
                    .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Color.black.opacity(0.5)))
                    .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(Color.white.opacity(0.12)))
                    .padding(.top, 18).padding(.bottom, Metrics.bottomGap)
                }
                .padding(.horizontal, Metrics.side)
                .animation(.spring(response: 0.45, dampingFraction: 0.85), value: i)
            }
        }
        .background(Color.black)
        .toolbar(.hidden, for: .navigationBar)
        .onAppear { i = 0; left = steps[0].3; run() }
        .onDisappear { timer?.invalidate() }
    }
    private func run() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if left > 0 { left -= 1 } else { Haptic.medium(); if i < steps.count - 1 { next() } }
        }
    }
    private func next() {
        Haptic.tap()
        if i < steps.count - 1 { i += 1; left = steps[i].3; run() }
        else { timer?.invalidate(); Haptic.success(); app.complete("skinam"); router.back() }
    }
}

// MARK: - All done for today

struct AllDoneScreen: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    @State private var ring = 0.0
    @State private var confetti = false
    private var done: Int { Catalog.quests.filter { app.isDone($0.id) }.count }
    var body: some View {
        GeometryReader { g in
            ZStack(alignment: .top) {
                Color(hex: 0x05090A).ignoresSafeArea()
                VStack {
                    Image("alldone_bg").resizable().scaledToFill().frame(width: g.size.width, height: 330 + g.safeAreaInsets.top).clipped()
                    Spacer()
                }
                .ignoresSafeArea(edges: .top)
                LinearGradient(colors: [.clear, Color(hex: 0x05090A)], startPoint: UnitPoint(x: 0.5, y: 0.2), endPoint: UnitPoint(x: 0.5, y: 0.42)).ignoresSafeArea()
                VStack(spacing: 0) {
                    HStack {
                        CircleButton(icon: .xmark, size: 42) { router.back() }
                        Spacer()
                        ShareLink(item: "\(done)/9 quests done today with Looks AI.") {
                            Image(systemName: "square.and.arrow.up").font(.system(size: 15, weight: .semibold)).foregroundStyle(.white)
                                .frame(width: 42, height: 42).background(Circle().fill(Color.black.opacity(0.35)))
                        }
                    }
                    .padding(.horizontal, Metrics.side - 2)
                    ZStack {
                        Circle().fill(Color.black.opacity(0.55)).frame(width: 140, height: 140)
                        Circle().stroke(Color.white.opacity(0.15), lineWidth: 9).frame(width: 140, height: 140)
                        Circle().trim(from: 0, to: ring).stroke(Color(hex: 0xCEF668), style: StrokeStyle(lineWidth: 9, lineCap: .round))
                            .rotationEffect(.degrees(-90)).frame(width: 140, height: 140)
                        VStack(spacing: 0) {
                            Text("\(done)/9").font(.system(size: 38, weight: .bold)).foregroundStyle(.white)
                            Text("done").font(.system(size: 14)).foregroundStyle(.white.opacity(0.7))
                        }
                        Confetti(on: confetti)
                    }
                    .padding(.top, 150)
                    Text(done >= 9 ? "All done for today" : "\(9 - done) quests left today").font(.system(size: 32, weight: .bold)).tracking(-0.8).foregroundStyle(.white)
                        .padding(.top, 26).stagger(1)
                    Text("Go enjoy your evening, \(app.firstName).").font(.system(size: 17)).foregroundStyle(Color(hex: 0xABB4B3)).padding(.top, 10).stagger(2)
                    HStack(spacing: 12) {
                        stat("bolt.fill", Color(hex: 0xCEF668), "XP today", "+\(done * 10)")
                        stat("flame.fill", Color(hex: 0xF6A845), "Day streak", "\(app.liveStreak)")
                    }
                    .padding(.top, 26).stagger(3)
                    VStack(alignment: .leading, spacing: 11) {
                        Text("TOMORROW · \(dayLabel(1, "EEE").uppercased())").font(.system(size: 12.5, weight: .semibold)).tracking(0.6).foregroundStyle(Color(hex: 0x8D9696))
                        tomorrow("alarm.fill", Color(hex: 0xF6A845), "Wake up at \(timeText(app.s.alarmHour, app.s.alarmMinute))")
                        tomorrow("fork.knife", Color(hex: 0xCEF668), "Overnight oats at 7:30")
                        tomorrow("figure.stand", Color(hex: 0x46D8BE), "Stand tall, 1 min")
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(18)
                    .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Color(hex: 0x131718)))
                    .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(Color.white.opacity(0.08)))
                    .padding(.top, 12).stagger(4)
                    Spacer()
                    PrimaryButton(title: "Done") { router.back() }.padding(.bottom, Metrics.bottomGap)
                }
                .padding(.horizontal, Metrics.side)
            }
        }
        .environment(\.colorScheme, .dark)
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            Haptic.success()
            withAnimation(.timingCurve(0.2, 0.8, 0.3, 1, duration: 1.4).delay(0.3)) { ring = Double(done) / 9 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { confetti = true }
        }
    }
    private func stat(_ i: String, _ c: Color, _ t: String, _ v: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) { Image(systemName: i).font(.system(size: 13)).foregroundStyle(c); Text(t).font(.system(size: 14)).foregroundStyle(Color(hex: 0xABB4B3)) }
            Text(v).font(.system(size: 30, weight: .bold)).foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity, alignment: .leading).padding(16)
        .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Color(hex: 0x131718)))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(Color.white.opacity(0.08)))
    }
    private func tomorrow(_ i: String, _ c: Color, _ t: String) -> some View {
        HStack(spacing: 10) { Image(systemName: i).font(.system(size: 14)).foregroundStyle(c).frame(width: 20); Text(t).font(.system(size: 16.5)).foregroundStyle(.white) }
    }
}

/// Little bits of lime and teal that burst out and fall (Streak motion board confetti).
struct Confetti: View {
    let on: Bool
    var count = 26
    var body: some View {
        ZStack {
            ForEach(0..<count, id: \.self) { k in
                ConfettiBit(k: k, count: count, on: on)
            }
        }
        .allowsHitTesting(false)
        .opacity(on ? 1 : 0)
    }
}

struct ConfettiBit: View {
    let k: Int
    let count: Int
    let on: Bool
    private var angle: Double { Double(k) / Double(count) * 2 * Double.pi + Double(k % 3) * 0.3 }
    private var dist: Double { 110 + Double((k * 37) % 70) }
    private var colour: Color {
        switch k % 3 { case 0: return Color(hex: 0xCEF668); case 1: return Color(hex: 0x46D8BE); default: return Color.white }
    }
    var body: some View {
        let x: CGFloat = on ? CGFloat(cos(angle) * dist) : 0
        let y: CGFloat = on ? CGFloat(sin(angle) * dist + 40) : 0
        return RoundedRectangle(cornerRadius: 1.5)
            .fill(colour)
            .frame(width: 4, height: 10)
            .rotationEffect(.degrees(on ? Double(k * 47) : 0))
            .offset(x: x, y: y)
            .opacity(on ? 0 : 1)
            .animation(.easeOut(duration: 1.6).delay(Double(k % 5) * 0.03), value: on)
    }
}

// MARK: - Sunday check-in intro (CI)

struct CheckInScreen: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    private var nextSunday: String {
        let wd = Calendar.current.component(.weekday, from: Date())
        return dayLabel((8 - wd) % 7)
    }
    var body: some View {
        GeometryReader { g in
            ZStack(alignment: .bottom) {
                Palette.bg.ignoresSafeArea()
                VStack {
                    Image(app.s.women ? "welcome_hero_w" : "welcome_hero_m").resizable().scaledToFill()
                        .frame(width: g.size.width, height: g.size.height * 0.48 + g.safeAreaInsets.top).clipped()
                    Spacer()
                }
                .ignoresSafeArea(edges: .top)
                VStack {
                    HStack { CircleButton(icon: .xmark, size: 42) { router.back() }; Spacer() }.padding(.horizontal, Metrics.side - 2)
                    Spacer()
                }
                VStack(alignment: .leading, spacing: 0) {
                    Eyebrow(text: "Every Sunday · next \(nextSunday)").stagger(0)
                    TitleText(text: "Sunday check-in", size: 32).padding(.top, 10).stagger(1)
                    Text("Once a week, take one photo by the same window at the same angle. Over six weeks you'll see how rest, food and routine show up.")
                        .font(.system(size: 16)).foregroundStyle(Palette.text2).lineSpacing(3).padding(.top, 8).stagger(2)
                    GlassCard {
                        VStack(spacing: 0) {
                            row("sun.max.fill", Palette.orange, "Face a window for soft, even light")
                            RowDivider()
                            row("iphone", Palette.teal, "Same spot, same time of day")
                            RowDivider()
                            row("lock.fill", Palette.text2, "Your photos stay on your phone")
                            RowDivider()
                            row("heart.fill", Palette.danger, "Looks AI never scores or rates faces")
                        }
                    }
                    .padding(.top, 18).stagger(3)
                    PrimaryButton(title: "Got it") { router.replace(.ghostOverlay) }
                        .padding(.top, 20).padding(.bottom, Metrics.bottomGap)
                }
                .padding(.horizontal, Metrics.side).padding(.top, 26)
                .background(
                    UnevenRoundedRectangle(topLeadingRadius: 30, topTrailingRadius: 30, style: .continuous)
                        .fill(Palette.bg).ignoresSafeArea(edges: .bottom)
                )
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }
    private func row(_ i: String, _ c: Color, _ t: String) -> some View {
        HStack(spacing: 14) {
            IconChip(system: i, color: c, size: 36)
            Text(t).font(.system(size: 16.5)).foregroundStyle(Palette.text)
            Spacer()
        }
        .padding(.horizontal, 18).frame(height: 62)
    }
}
