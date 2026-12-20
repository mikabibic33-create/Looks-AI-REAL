import SwiftUI
import UIKit
import PhotosUI

// Design page, area 2 "Photos and plan": How it works, Photo tips, Front photo check,
// Photo check retake, Your day-one photo, Analysing, Building your plan (both steps),
// Plan ready, Your first 3 wins and Your plan.

// MARK: - How it works (LA2)

struct HowItWorksScreen: View {
    @EnvironmentObject var router: Router
    private let steps: [(String, String, String)] = [
        ("how1", "Take 1 photo", "Face the camera in daylight. About 30 seconds."),
        ("how2", "Get your plan", "Glo picks your first 3 wins: sleep, skin, food or posture."),
        ("how3", "Do a little each day", "A few small quests. Check in each Sunday to see what changed.")]
    var body: some View {
        AuroraScreen {
            VStack(alignment: .leading, spacing: 0) {
                NavHeader()
                HeadBlock(eyebrow: "How Looks AI works", title: "3 steps, 6 weeks", size: 32)
                    .padding(.horizontal, Metrics.side).padding(.top, 18)
                    .stagger(0)
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(Array(steps.enumerated()), id: \.offset) { i, s in
                        VStack(alignment: .leading, spacing: 12) {
                            ZStack(alignment: .bottomLeading) {
                                FillImage(name: s.0, height: 176)
                                LinearGradient(colors: [.clear, .black.opacity(0.7)], startPoint: .center, endPoint: .bottom)
                                Text(s.1).font(.system(size: 24, weight: .bold)).foregroundStyle(.white).padding(18)
                            }
                            .overlay(alignment: .topLeading) {
                                Text("\(i + 1)").font(.system(size: 15, weight: .bold)).foregroundStyle(Color(hex: 0x0A1205))
                                    .frame(width: 30, height: 30).background(Circle().fill(Color(hex: 0xCEF668))).padding(14)
                            }
                            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                            Text(s.2).font(.system(size: 15.5)).foregroundStyle(Palette.text2).padding(.horizontal, 2)
                        }
                        .stagger(1 + i)
                    }
                }
                .padding(.horizontal, Metrics.side).padding(.top, 18)
            }
        } footer: {
            PrimaryButton(title: "Get started") { router.go(.photoTips) }
        }
    }
}

// MARK: - Photo tips (LA1)

struct PhotoTipsScreen: View {
    @EnvironmentObject var router: Router
    private let tips: [(String, String, String, Bool)] = [
        ("tip_window", "Face a window", "Soft daylight, no flash", true),
        ("tip_eyelevel", "Phone at eye level", "Arm straight out", true),
        ("tip_plain", "Plain background", "Hair off your face", true),
        ("tip_backlight", "No light behind you", "It hides your features", false)]
    var body: some View {
        AuroraScreen {
            VStack(alignment: .leading, spacing: 0) {
                NavHeader()
                HeadBlock(eyebrow: "Before your scan", title: "Get a clear photo", sub: "Good light gives better tips. It takes 10 seconds to set up.")
                    .padding(.horizontal, Metrics.side).padding(.top, 18)
                    .stagger(0)
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 13), GridItem(.flexible(), spacing: 13)], spacing: 18) {
                    ForEach(Array(tips.enumerated()), id: \.offset) { i, t in
                        VStack(alignment: .leading, spacing: 3) {
                            FillImage(name: t.0, height: 204)
                                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                                .overlay(alignment: .topLeading) {
                                    ZStack {
                                        Circle().fill(t.3 ? Color(hex: 0xCEF668) : Color(hex: 0xF05A5A))
                                        Image(systemName: t.3 ? "checkmark" : "xmark").font(.system(size: 13, weight: .bold))
                                            .foregroundStyle(t.3 ? Color(hex: 0x0A1205) : .white)
                                    }
                                    .frame(width: 28, height: 28).padding(11)
                                }
                            Text(t.1).font(.system(size: 16.5, weight: .semibold)).foregroundStyle(Palette.text).padding(.top, 8)
                            Text(t.2).font(.system(size: 13.5)).foregroundStyle(Palette.text3)
                        }
                        .stagger(1 + i / 2)
                    }
                }
                .padding(.horizontal, Metrics.side).padding(.top, 20)
                GlassCard {
                    HStack(spacing: 14) {
                        IconChip(system: "lock.shield", color: Palette.teal)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("No filters, no makeup needed").font(.system(size: 16, weight: .semibold)).foregroundStyle(Palette.text)
                            Text("Your photos stay on your phone, just for you.").font(.system(size: 14)).foregroundStyle(Palette.text3)
                        }
                    }
                    .padding(16)
                }
                .padding(.horizontal, Metrics.side).padding(.top, 20)
                .stagger(3)
            }
        } footer: {
            PrimaryButton(title: "I’m ready") { router.go(.frontPhoto) }
        }
    }
}

// MARK: - Front photo check (AppPhoto) and retake (O4)

struct FrontPhotoScreen: View {
    /// "front" for the day-one photo, "sunday" for the weekly photo with the ghost overlay (PT3).
    var mode = "front"
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    @StateObject private var cam = Camera()
    @State private var checks = [false, false, false]
    @State private var tooDark = false
    @State private var shot: UIImage? = nil
    @State private var picker: PhotosPickerItem? = nil
    @State private var flash = false
    @State private var ghostOn = true

    private var allGood: Bool { checks.allSatisfy { $0 } }
    private var ghost: UIImage? { app.s.photoDates.first.flatMap { PhotoStore.load($0) } }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            // Camera feed, or a sample face where there is no camera (Simulator).
            Group {
                if cam.available {
                    CameraPreview(session: cam.session)
                } else {
                    FullBleed(image: Image(mode == "sunday" ? "ghost_full" : "face_front_full"))
                }
            }
            .ignoresSafeArea()
            if mode == "sunday" && ghostOn {
                FullBleed(image: ghost.map { Image(uiImage: $0) } ?? Image("ghost_full"))
                    .opacity(0.28).allowsHitTesting(false)
            }
            if tooDark { Color.black.opacity(0.55).ignoresSafeArea() }
            // Face oval
            Ellipse()
                .stroke(tooDark ? Color(hex: 0xF07870) : Color(hex: 0xCEF668),
                        style: StrokeStyle(lineWidth: 2.5, dash: tooDark ? [9, 6] : []))
                .frame(width: 270, height: 350)
                .offset(y: -40)
                .scaleEffect(allGood && !tooDark ? 1.0 : 0.97)
                .animation(.spring(response: 0.5, dampingFraction: 0.7), value: checks)
            VStack(spacing: 0) {
                HStack {
                    CircleButton(icon: .xmark, size: 42) { cam.stop(); router.back() }
                    Spacer()
                    HStack(spacing: 7) {
                        Image(systemName: "camera.fill").font(.system(size: 12))
                        Text(mode == "sunday" ? "Week \(max(1, app.s.photoDates.count)) photo" : "Front photo").font(.system(size: 15, weight: .medium))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 13).frame(height: 34)
                    .background(Capsule().fill(Color.black.opacity(0.4)))
                    Spacer()
                    if mode == "sunday" {
                        Button { Haptic.tap(); withAnimation { ghostOn.toggle() } } label: {
                            Image(systemName: "square.on.square").font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(ghostOn ? Color(hex: 0x0A1205) : .white)
                                .frame(width: 42, height: 42)
                                .background(Circle().fill(ghostOn ? Color(hex: 0xCEF668) : Color.black.opacity(0.4)))
                        }
                    } else {
                        CircleButton(system: "camera.rotate", size: 42) {}
                            .opacity(0.9)
                    }
                }
                .padding(.horizontal, Metrics.side - 2)
                if mode == "sunday" && ghostOn {
                    HStack(spacing: 6) {
                        Image(systemName: "square.on.square").font(.system(size: 12))
                        Text("Ghost of \(app.s.photoDates.first.map(prettyDay) ?? "day one") is on").font(.system(size: 14, weight: .medium))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12).frame(height: 32)
                    .background(Capsule().fill(Color.black.opacity(0.45)))
                    .padding(.top, 12)
                    .transition(.opacity)
                }
                if tooDark {
                    HStack(spacing: 13) {
                        IconChip(system: "sun.max", color: Color(hex: 0xF07870), fill: Color(hex: 0x3A1E1C), size: 40)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Too dark to read your skin").font(.system(size: 16.5, weight: .semibold)).foregroundStyle(.white)
                            Text("Face a window or turn on a lamp.").font(.system(size: 14)).foregroundStyle(Color(hex: 0xB9C0BF))
                        }
                        Spacer()
                    }
                    .padding(14)
                    .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Color(hex: 0x161B1A).opacity(0.92)))
                    .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(Color.white.opacity(0.1)))
                    .padding(.horizontal, Metrics.side).padding(.top, 14)
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
                Spacer()
                HStack(spacing: 8) {
                    chip(mode == "sunday" ? "Same light" : "Light", ok: checks[0] && !tooDark, bad: tooDark)
                    chip(mode == "sunday" ? "Eye level" : "Face in frame", ok: checks[1], bad: false)
                    chip(mode == "sunday" ? "Lined up" : "Looking straight", ok: checks[2], bad: false)
                }
                if !tooDark {
                    Text(mode == "sunday" ? "Match your eyes and chin to the ghost,\nthen hold still." : (allGood ? "Hold still. Looks good." : "Line your face up with the oval."))
                        .font(.system(size: mode == "sunday" ? 17 : 24, weight: mode == "sunday" ? .medium : .bold))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.white).padding(.top, 18)
                        .animation(.easeOut, value: checks)
                    if mode != "sunday" {
                        Text("One photo sets up your plan. Only you can see it.").font(.system(size: 15)).foregroundStyle(.white.opacity(0.8)).padding(.top, 4)
                    }
                    HStack {
                        PhotosPicker(selection: $picker, matching: .images) {
                            Image(systemName: "photo.on.rectangle").font(.system(size: 17)).foregroundStyle(.white)
                                .frame(width: 50, height: 50).background(Circle().fill(Color.black.opacity(0.35)))
                        }
                        Spacer()
                        Button { take() } label: {
                            ZStack {
                                Circle().strokeBorder(.white, lineWidth: 5).frame(width: 84, height: 84)
                                Circle().fill(.white).frame(width: 68, height: 68)
                            }
                        }
                        .buttonStyle(PressStyle(scale: 0.92))
                        .accessibilityLabel("Take photo")
                        Spacer()
                        Button { Haptic.tap(); restartChecks() } label: {
                            Image(systemName: "arrow.counterclockwise").font(.system(size: 17)).foregroundStyle(.white)
                                .frame(width: 50, height: 50).background(Circle().fill(Color.black.opacity(0.35)))
                        }
                    }
                    .padding(.horizontal, 40).padding(.top, 24).padding(.bottom, 14)
                } else {
                    VStack(spacing: 6) {
                        PrimaryButton(title: "Retake photo") { withAnimation { tooDark = false }; shot = nil; restartChecks() }
                        Button { router.go(.photoTips) } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "lightbulb.fill").font(.system(size: 13))
                                Text("See photo tips").font(.system(size: 16, weight: .semibold))
                            }
                            .foregroundStyle(Color(hex: 0xCEF668)).frame(height: 40)
                        }
                    }
                    .padding(.horizontal, Metrics.side).padding(.top, 24).padding(.bottom, Metrics.bottomGap)
                }
            }
            if flash { Color.white.ignoresSafeArea().transition(.opacity) }
        }
        .toolbar(.hidden, for: .navigationBar)
        .statusBarHidden(false)
        .onAppear { cam.start(front: true); restartChecks() }
        .onDisappear { cam.stop() }
        .onChange(of: cam.denied) { _, d in if d { router.replace(.cameraOff) } }
        .onChange(of: picker) { _, item in
            guard let item else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self), let img = UIImage(data: data) {
                    await MainActor.run { use(img) }
                }
            }
        }
    }

    private func chip(_ t: String, ok: Bool, bad: Bool) -> some View {
        HStack(spacing: 6) {
            ZStack {
                Circle().fill(bad ? Color(hex: 0xF05A5A) : (ok ? Color(hex: 0xCEF668) : Color.white.opacity(0.25)))
                Image(systemName: bad ? "xmark" : "checkmark").font(.system(size: 8, weight: .heavy))
                    .foregroundStyle(bad ? .white : Color(hex: 0x0A1205)).opacity(ok || bad ? 1 : 0)
            }
            .frame(width: 16, height: 16)
            Text(t).font(.system(size: 14.5, weight: .medium)).foregroundStyle(.white)
        }
        .padding(.horizontal, 11).frame(height: 34)
        .background(Capsule().fill(Color.black.opacity(0.42)))
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: ok)
    }

    private func restartChecks() {
        checks = [false, false, false]
        for i in 0..<3 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6 + Double(i) * 0.45) { checks[i] = true; Haptic.tap() }
        }
    }

    private func take() {
        Haptic.medium()
        withAnimation(.easeOut(duration: 0.08)) { flash = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) { withAnimation(.easeOut(duration: 0.3)) { flash = false } }
        if cam.available {
            cam.shoot { use($0) }
        } else {
            use(UIImage(named: mode == "sunday" ? "ghost_full" : "face_front_full") ?? UIImage())
        }
    }

    /// Checks the light, saves the photo and moves on.
    private func use(_ img: UIImage) {
        if img.brightness < 0.18 {
            Haptic.medium()
            withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) { tooDark = true }
            return
        }
        let key = AppState.dayKey()
        PhotoStore.save(img, key: key)
        if !app.s.photoDates.contains(key) { app.s.photoDates.append(key) }
        app.s.dayOnePhotos = true
        Haptic.success()
        cam.stop()
        if mode == "sunday" {
            app.s.checkIns.append(key)
            app.complete("checkin")
            router.replace(.addingUp)
        } else {
            router.replace(.dayOnePhotos)
        }
    }
}

func prettyDay(_ key: String) -> String {
    let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"
    guard let d = f.date(from: key) else { return key }
    let o = DateFormatter(); o.dateFormat = "MMM d"
    return o.string(from: d)
}

// MARK: - Your day-one photo (O3t)

struct DayOnePhotoScreen: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    @State private var remind = true
    @State private var ghost = true
    var body: some View {
        AuroraScreen {
            VStack(alignment: .leading, spacing: 0) {
                DotHeader(index: 6)
                HeadBlock(eyebrow: "Step 7 of 7", title: "Your day-one photo", sub: "One front photo. Retake it each Sunday to see what changes.")
                    .padding(.horizontal, Metrics.side).padding(.top, 22)
                    .stagger(0)
                ZStack(alignment: .bottomLeading) {
                    Group {
                        if let key = app.s.photoDates.last, let img = PhotoStore.load(key) {
                            Image(uiImage: img).resizable().scaledToFill()
                        } else {
                            Image("dayone").resizable().scaledToFill()
                        }
                    }
                    .frame(width: 186, height: 246).clipped()
                    LinearGradient(colors: [.clear, .black.opacity(0.6)], startPoint: .center, endPoint: .bottom)
                    Text("Front · \(shortDate("MMM d"))").font(.system(size: 15, weight: .semibold)).foregroundStyle(.white).padding(14)
                }
                .frame(width: 186, height: 246)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(alignment: .topLeading) { CheckBadge(size: 28).padding(12) }
                .frame(maxWidth: .infinity)
                .padding(.top, 26)
                .stagger(1)
                GlassCard {
                    VStack(spacing: 0) {
                        toggleRow("calendar.badge.clock", "Remind me every Sunday", "9:00 AM, same light as today", $remind, Palette.accentText)
                        RowDivider()
                        toggleRow("square.on.square", "Show a ghost of last week", "Helps you line up the same angle", $ghost, Palette.teal)
                    }
                }
                .padding(.horizontal, Metrics.side).padding(.top, 22)
                .stagger(2)
                LockNote(text: "Photos stay on your phone. The glow-up preview asks first.").padding(.top, 14)
            }
        } footer: {
            PrimaryButton(title: "Save and build my plan") {
                app.s.notify["sunday"] = remind
                router.go(.faceScan)
            }
        }
    }

    private func toggleRow(_ icon: String, _ t: String, _ s: String, _ b: Binding<Bool>, _ c: Color) -> some View {
        HStack(spacing: 13) {
            IconChip(system: icon, color: c, size: 38)
            VStack(alignment: .leading, spacing: 2) {
                Text(t).font(.system(size: 16.5, weight: .semibold)).foregroundStyle(Palette.text)
                Text(s).font(.system(size: 13.5)).foregroundStyle(Palette.text3)
            }
            Spacer()
            Toggle("", isOn: b).labelsHidden().tint(Palette.lime)
        }
        .padding(.horizontal, 16).frame(height: 70)
    }
}

// MARK: - Ring with a counting number (Building / Analysing / Adding up)

/// The plan ring from the "Building" motion board: the stroke fills over about 3.5 s,
/// slowing at the end, and the number rolls up with it.
struct CountRing: View {
    let progress: Double
    var size: CGFloat = 262
    var line: CGFloat = 14
    var dot = true
    var body: some View {
        ZStack {
            Circle().stroke(Palette.track, lineWidth: line)
            Circle().trim(from: 0, to: max(0.001, progress))
                .stroke(Palette.lime, style: StrokeStyle(lineWidth: line, lineCap: .round))
                .rotationEffect(.degrees(-90))
            if dot && progress > 0.02 && progress < 0.999 {
                Circle().fill(Palette.lime).frame(width: line * 1.45, height: line * 1.45)
                    .offset(y: -size / 2)
                    .rotationEffect(.degrees(360 * progress))
            }
        }
        .frame(width: size, height: size)
    }
}

struct LoadRow: View {
    let title: String
    let sub: String
    /// 0 waiting, 1 working, 2 done
    let state: Int
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.system(size: 17, weight: .semibold)).foregroundStyle(Palette.text)
                Text(sub).font(.system(size: 14)).foregroundStyle(Palette.text3)
            }
            Spacer()
            ZStack {
                if state == 2 {
                    CheckBadge(size: 26).transition(.scale(scale: 0.3).combined(with: .opacity))
                } else if state == 1 {
                    Spinner2()
                } else {
                    Circle().stroke(Palette.radio, lineWidth: 1.4).frame(width: 25, height: 25)
                }
            }
            .frame(width: 28, height: 28)
        }
        .padding(.horizontal, 20).frame(height: 70)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Palette.card))
        .opacity(state == 0 ? 0.5 : 1)
        .animation(.spring(response: 0.35, dampingFraction: 0.65), value: state)
    }
}

struct Spinner2: View {
    @State private var spin = false
    var body: some View {
        ZStack {
            Circle().stroke(Palette.track, lineWidth: 2.6)
            Circle().trim(from: 0, to: 0.3)
                .stroke(Palette.lime, style: StrokeStyle(lineWidth: 2.6, lineCap: .round))
                .rotationEffect(.degrees(spin ? 360 : 0))
                // Scoped to the turn only, so the spinner never drifts while the screen slides in.
                .animation(.linear(duration: 0.9).repeatForever(autoreverses: false), value: spin)
        }
        .frame(width: 22, height: 22)
        .onAppear { spin = true }
    }
}

/// Runs a value from 0 to 100 over `seconds`, easing out like the motion board.
final class Ticker: ObservableObject {
    @Published var value = 0.0
    private var timer: Timer?
    func run(seconds: Double, done: @escaping () -> Void) {
        let start = Date()
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0 / 30, repeats: true) { [weak self] t in
            let p = min(1, Date().timeIntervalSince(start) / seconds)
            let eased = 1 - pow(1 - p, 2.2)
            self?.value = eased * 100
            if p >= 1 { t.invalidate(); done() }
        }
    }
    deinit { timer?.invalidate() }
}

// MARK: - Building your plan (LD1, LD2)

struct BuildingPlanScreen: View {
    var title = "Building your plan"
    var rows: [(String, String)] = [("Sleep", "Bed by 10:30"), ("Skin", "2 min, twice a day"), ("Food", "3 simple meals"), ("Posture", "1-min resets")]
    var captions: [String] = ["Reading your answers", "Picking your quests", "Fitting it around your week", "Done"]
    var next: Route = .planReady
    @EnvironmentObject var router: Router
    @StateObject private var tick = Ticker()

    private var pct: Int { Int(tick.value.rounded()) }
    private func state(_ i: Int) -> Int {
        let seg = 100.0 / Double(rows.count)
        let lo = Double(i) * seg
        if tick.value >= lo + seg - 1 { return 2 }
        if tick.value >= lo { return 1 }
        return 0
    }

    var body: some View {
        VStack(spacing: 0) {
            Text(title).font(.system(size: 18, weight: .semibold)).foregroundStyle(Palette.text).padding(.top, 14)
            ZStack {
                CountRing(progress: tick.value / 100)
                VStack(spacing: 4) {
                    Text("\(pct)%").font(.system(size: 66, weight: .bold)).tracking(-2).foregroundStyle(Palette.text)
                        .monospacedDigit().contentTransition(.numericText(value: Double(pct)))
                    Text(captions[min(captions.count - 1, Int(tick.value / 100 * Double(captions.count - 1)))])
                        .font(.system(size: 15)).foregroundStyle(Palette.text2)
                        .contentTransition(.opacity)
                }
            }
            .padding(.top, 50)
            VStack(spacing: 12) {
                ForEach(Array(rows.enumerated()), id: \.offset) { i, r in
                    LoadRow(title: r.0, sub: r.1, state: state(i)).stagger(i)
                }
            }
            .padding(.horizontal, Metrics.side).padding(.top, 54)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Palette.bg.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            tick.run(seconds: 4.2) {
                Haptic.success()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { router.replace(next) }
            }
        }
    }
}

// MARK: - Analysing (AppAnalysing)

struct AnalysingScreen: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    @ObservedObject private var agent = FaceAgent.shared
    @StateObject private var tick = Ticker()
    @State private var waitedFor = 0.0
    @State private var left = false

    private var lightRow: String {
        guard let map = agent.map, map.faceCount == 1 else { return "Your photo looks clear" }
        let light = map.balance.first { $0.label == "Light" }?.value ?? "Even"
        if light == "Too dark" { return "A bit dark, but we can read it" }
        if light == "From one side" { return "Light from one side, noted" }
        return abs(map.roll) > 7 ? "Head tilted a little, noted" : "Your photo looks clear"
    }
    private var mapRow: String {
        guard let map = agent.map, map.faceCount == 1 else { return "From your front photo" }
        return "\(map.allPoints.count) points, on your phone"
    }
    private var previewRow: (String, String) {
        switch agent.phase {
        case .uploading: return ("Making your glow-up preview", "Same face, 8 weeks of habits")
        case .done: return ("Your glow-up preview is ready", "Saved on this phone")
        case .failed(let m), .skipped(let m): return ("Glow-up preview", m)
        default: return ("Picking your first 3 wins", "Sleep, skin and food first")
        }
    }
    private var rows: [(String, String)] { [("Checking light and angle", lightRow), ("Mapping your face", mapRow), previewRow] }
    private var waiting: Bool { agent.phase == .uploading }

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                CountRing(progress: tick.value / 100, size: 232, line: 13, dot: false)
                VStack(spacing: 2) {
                    Text("\(Int(tick.value))%").font(.system(size: 58, weight: .bold)).tracking(-1.5).foregroundStyle(Palette.text)
                        .monospacedDigit().contentTransition(.numericText(value: tick.value))
                    Text(tick.value > 60 ? "almost there" : "reading your photo").font(.system(size: 21)).foregroundStyle(Palette.text3)
                }
            }
            .padding(.top, 70)
            Text("Building your plan").font(.system(size: 29, weight: .bold)).tracking(-0.6).foregroundStyle(Palette.text).padding(.top, 42)
            Text(waiting ? "The preview takes up to a minute." : "This takes about 20 seconds.").font(.system(size: 16)).foregroundStyle(Palette.text2).padding(.top, 6)
            GlassCard {
                VStack(spacing: 0) {
                    ForEach(Array(rows.enumerated()), id: \.offset) { i, r in
                        let reached = tick.value >= Double(i) * 33
                        let finished = tick.value >= Double(i + 1) * 33 && !(i == 2 && waiting)
                        let st = finished ? 2 : (reached ? 1 : 0)
                        HStack(spacing: 16) {
                            ZStack {
                                if st == 2 { CheckBadge(size: 27) }
                                else if st == 1 { Spinner2() }
                                else { Circle().stroke(Palette.radio, lineWidth: 1.4).frame(width: 25, height: 25) }
                            }
                            .frame(width: 28, height: 28)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(r.0).font(.system(size: 17, weight: .semibold)).foregroundStyle(Palette.text)
                                Text(r.1).font(.system(size: 14)).foregroundStyle(Palette.text3).lineLimit(2)
                            }
                            Spacer()
                        }
                        .padding(.horizontal, 18).frame(minHeight: 67)
                        .opacity(st == 0 ? 0.5 : 1)
                        if i < rows.count - 1 { RowDivider() }
                    }
                }
            }
            .padding(.horizontal, Metrics.side).padding(.top, 40)
            Spacer()
            LockNote(text: agent.phase == .uploading || agent.phase == .done
                     ? "Your photo isn't kept by Looks AI. The preview stays on your phone."
                     : "Your photos stay on your phone.").padding(.bottom, 20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AuroraBackground())
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            if agent.settings.consent == true && agent.preview == nil && !Shot.active { agent.startPreview(app) }
            tick.run(seconds: 5) { leaveWhenReady() }
        }
    }

    /// Waits for the preview up to 75 seconds; after that it keeps going in the background
    /// and lands on Your glow-up when it is done.
    private func leaveWhenReady() {
        guard !left else { return }
        if waiting && waitedFor < 75 {
            waitedFor += 0.5
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { leaveWhenReady() }
            return
        }
        left = true
        Haptic.success()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { router.replace(.planReady) }
    }
}

// MARK: - Plan ready (AppReady): orbit of 12 photos around a sparkle

struct PhotoOrbit: View {
    var centre: AnyView = AnyView(Image(systemName: "sparkle").font(.system(size: 40, weight: .bold)).foregroundStyle(Palette.lime))
    private let photos = ["oats_hero", "wk1", "salmon_hero", "rp_skin", "st_bg", "bedroom_dawn", "oats_jar_chia", "ar_skin", "alldone_bg", "bed_sunrise", "bowl_hero", "pw_routines_w"]
    @State private var spin = false
    @State private var shown = false
    var body: some View {
        ZStack {
            Circle().fill(RadialGradient(colors: [Palette.lime.opacity(0.18), .clear], center: .center, startRadius: 0, endRadius: 90))
                .frame(width: 180, height: 180)
            ZStack {
                ForEach(0..<photos.count, id: \.self) { i in
                    OrbitPhoto(name: photos[i], index: i, count: photos.count, spin: spin, shown: shown)
                }
            }
            .rotationEffect(.degrees(spin ? 360 : 0))
            .animation(.linear(duration: 60).repeatForever(autoreverses: false), value: spin)
            centre
        }
        .frame(width: 300, height: 300)
        .onAppear {
            shown = true
            spin = true
        }
    }
}

/// One photo on the orbit, kept upright while the ring turns.
struct OrbitPhoto: View {
    let name: String
    let index: Int
    let count: Int
    let spin: Bool
    let shown: Bool
    private var angle: Double { Double(index) / Double(count) * 2 * Double.pi - Double.pi / 2 }
    private var glow: Color { index % 2 == 0 ? Palette.lime : Palette.teal }
    var body: some View {
        let x = CGFloat(cos(angle) * 118)
        let y = CGFloat(sin(angle) * 118)
        return Image(name).resizable().scaledToFill()
            .frame(width: 56, height: 56)
            .clipShape(Circle())
            .overlay(Circle().strokeBorder(Color.white.opacity(0.25), lineWidth: 1))
            .shadow(color: glow.opacity(0.7), radius: 14)
            .rotationEffect(.degrees(spin ? -360 : 0))
            .animation(.linear(duration: 60).repeatForever(autoreverses: false), value: spin)
            .offset(x: x, y: y)
            .scaleEffect(shown ? 1 : 0.2)
            .opacity(shown ? 1 : 0)
            .animation(.spring(response: 0.5, dampingFraction: 0.6).delay(Double(index) * 0.06), value: shown)
    }
}

struct PlanReadyScreen: View {
    @EnvironmentObject var router: Router
    @State private var pulse = false
    var body: some View {
        AuroraScreen(scroll: false) {
            VStack(alignment: .leading, spacing: 0) {
                PhotoOrbit(centre: AnyView(
                    Image(systemName: "sparkle").font(.system(size: 42, weight: .bold)).foregroundStyle(Palette.lime)
                        .scaleEffect(pulse ? 1.12 : 0.92)
                        .animation(.easeInOut(duration: 1.2).repeatForever(), value: pulse)
                        .onAppear { pulse = true }))
                    .frame(maxWidth: .infinity)
                    .padding(.top, 50)
                Spacer()
                Eyebrow(text: "Your plan is ready", color: Palette.text3).stagger(2)
                TitleText(text: "A calm first week of earlier nights, simple home meals and two-minute habits.", size: 28)
                    .padding(.top, 10).stagger(3)
                HStack(spacing: 8) {
                    chip("list.bullet", "9 quests a day")
                    chip("calendar", "Starts today")
                }
                .padding(.top, 14).stagger(4)
            }
            .padding(.horizontal, Metrics.side)
        } footer: {
            PrimaryButton(title: "See my plan") { router.replace(.firstWins) }
                .padding(.top, 30)
        }
    }
    private func chip(_ s: String, _ t: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: s).font(.system(size: 12)).foregroundStyle(Palette.accentText)
            Text(t).font(.system(size: 14, weight: .semibold)).foregroundStyle(Palette.text)
        }
        .padding(.horizontal, 12).frame(height: 34)
        .background(Capsule().fill(Palette.isLight ? Palette.card : Color.white.opacity(0.07)))
        .overlay(Capsule().strokeBorder(Palette.isLight ? Palette.outline : Color.white.opacity(0.12)))
    }
}

// MARK: - Your first 3 wins (O4c)

struct FirstWinsScreen: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    private let wins: [(String, String, String, String, String)] = [
        ("fw_sleep", "Sleep", "Lights out by 11", "Good sleep shows on your skin.", "scroll"),
        ("fw_skin", "Skin", "2-min skin routine", "Cleanse, moisturise, SPF.", "skinam"),
        ("fw_food", "Food", "A protein breakfast", "Overnight oats, made ahead.", "water")]
    var body: some View {
        AuroraScreen {
            VStack(alignment: .leading, spacing: 0) {
                DotSteps(index: 4, count: 5).frame(maxWidth: .infinity).padding(.top, 16)
                Text("FREE · NO CARD NEEDED").font(.system(size: 12.5, weight: .heavy)).foregroundStyle(Palette.limeText)
                    .padding(.horizontal, 11).frame(height: 28).background(Capsule().fill(Palette.lime))
                    .padding(.top, 16).stagger(0)
                HeadBlock(title: "Your first 3 wins", sub: "Start with these this week. Each one takes under 10 minutes a day.")
                    .padding(.top, 14).stagger(0)
                VStack(spacing: 14) {
                    ForEach(Array(wins.enumerated()), id: \.offset) { i, w in
                        GlassCard(radius: 22) {
                            HStack(spacing: 0) {
                                Image(w.0).resizable().scaledToFill().frame(width: 133, height: 138).clipped()
                                    .overlay(alignment: .topLeading) {
                                        Text("\(i + 1)").font(.system(size: 14, weight: .bold)).foregroundStyle(Color(hex: 0x0A1205))
                                            .frame(width: 27, height: 27).background(Circle().fill(Color(hex: 0xCEF668))).padding(12)
                                    }
                                VStack(alignment: .leading, spacing: 3) {
                                    Eyebrow(text: w.1)
                                    Text(w.2).font(.system(size: 19, weight: .bold)).foregroundStyle(Palette.text).lineLimit(1).minimumScaleFactor(0.85)
                                    Text(w.3).font(.system(size: 14)).foregroundStyle(Palette.text2)
                                    Button { Haptic.success(); app.complete(w.4) } label: {
                                        Text(app.isDone(w.4) ? "Done today" : "Start today")
                                            .font(.system(size: 13.5, weight: .semibold)).foregroundStyle(Palette.accentText)
                                            .padding(.horizontal, 11).frame(height: 28)
                                            .background(Capsule().fill(Palette.limeDim))
                                    }
                                    .buttonStyle(PressStyle(scale: 0.95))
                                    .padding(.top, 8)
                                }
                                .padding(.horizontal, 17)
                                Spacer(minLength: 0)
                            }
                            .frame(height: 138)
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                        .stagger(1 + i)
                    }
                    Button { router.go(.yourPlan) } label: {
                        HStack(spacing: 14) {
                            IconChip(system: "calendar", color: Palette.teal, size: 46)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Your full 6-week plan is ready").font(.system(size: 16.5, weight: .semibold)).foregroundStyle(Palette.text)
                                Text("Meals, lessons and daily routines").font(.system(size: 14)).foregroundStyle(Palette.text3)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").foregroundStyle(Palette.text3)
                        }
                        .padding(17)
                        .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Palette.tealDim.opacity(Palette.isLight ? 1 : 0.5)))
                        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(Palette.teal.opacity(0.6), lineWidth: 1.5))
                    }
                    .buttonStyle(PressStyle()).stagger(4)
                }
                .padding(.top, 18)
            }
            .padding(.horizontal, Metrics.side)
        } footer: {
            PrimaryButton(title: "Start my first win") { router.home() }
        }
    }
}

// MARK: - Your plan, 6 weeks (L0)

struct YourPlanScreen: View {
    @EnvironmentObject var router: Router
    private let weeks: [(String, String, String)] = [
        ("wk1", "Sleep and water", "Lights out by 11 · 2 litres a day"),
        ("wk2", "Skin routine", "Morning and night, 2 minutes each"),
        ("wk3", "Protein at every meal", "Easy bowls, oats and salmon"),
        ("wk4", "Posture and neck", "2-minute stretches, twice a day"),
        ("wk5", "Confidence reps", "Small brave things, one a day"),
        ("oats_hero", "Lock it in", "Keep what worked, drop the rest")]
    private func dateFor(_ w: Int) -> String {
        let d = Calendar.current.date(byAdding: .day, value: 7 * w, to: Date()) ?? Date()
        let f = DateFormatter(); f.dateFormat = "MMM d"; return f.string(from: d).uppercased()
    }
    var body: some View {
        AuroraScreen {
            VStack(alignment: .leading, spacing: 0) {
                NavHeader()
                HeadBlock(eyebrow: "6 weeks · \(dateFor(0)) to \(dateFor(6))", title: "Your plan", sub: "One theme a week. Each week builds on the last, so nothing feels like too much.")
                    .padding(.horizontal, Metrics.side).padding(.top, 18)
                    .stagger(0)
                VStack(spacing: 12) {
                    ForEach(Array(weeks.enumerated()), id: \.offset) { i, w in
                        HStack(spacing: 15) {
                            Image(w.0).resizable().scaledToFill().frame(width: 78, height: i == 0 ? 88 : 76)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            VStack(alignment: .leading, spacing: 3) {
                                Text("WEEK \(i + 1) · \(i == 0 ? "NOW" : dateFor(i))").font(.system(size: 12.5, weight: .semibold)).tracking(0.5)
                                    .foregroundStyle(i == 0 ? Palette.accentText : Palette.text3)
                                Text(w.1).font(.system(size: 18, weight: .bold)).foregroundStyle(Palette.text)
                                Text(w.2).font(.system(size: 14)).foregroundStyle(Palette.text3).lineLimit(1).minimumScaleFactor(0.85)
                                if i == 0 {
                                    HStack(spacing: 10) {
                                        GeometryReader { g in
                                            ZStack(alignment: .leading) {
                                                Capsule().fill(Palette.barTrack)
                                                Capsule().fill(Palette.lime).frame(width: g.size.width * 3 / 7)
                                            }
                                        }
                                        .frame(height: 5)
                                        Text("3 of 7 days").font(.system(size: 13)).foregroundStyle(Palette.text3).fixedSize()
                                    }
                                    .padding(.top, 6)
                                }
                            }
                            Spacer(minLength: 0)
                            if i == 1 { Image(systemName: "chevron.right").foregroundStyle(Palette.text3) }
                            if i > 1 { Image(systemName: "lock.fill").font(.system(size: 13)).foregroundStyle(Palette.text3) }
                        }
                        .padding(14)
                        .background(RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .fill(i == 0 ? Palette.limeDim.opacity(Palette.isLight ? 0.8 : 0.35) : (Palette.isLight ? Palette.card : Color.white.opacity(0.055))))
                        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .strokeBorder(i == 0 ? Palette.selBorder : (Palette.isLight ? Palette.outline.opacity(0.6) : Color.white.opacity(0.09)), lineWidth: i == 0 ? 1.8 : 1))
                        .onTapGesture { if i > 1 { router.go(.paywall) } }
                        .stagger(1 + i)
                    }
                }
                .padding(.horizontal, Metrics.side).padding(.top, 18)
            }
        } footer: {
            PrimaryButton(title: "Start week 1") { router.home() }
        }
    }
}
