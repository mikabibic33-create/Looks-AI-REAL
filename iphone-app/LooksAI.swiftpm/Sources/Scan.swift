import SwiftUI
import UIKit

// MARK: - Photo storage (on this phone only)

enum PhotoVault {
    static var url: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("day-one.jpg")
    }
    static func save(_ image: UIImage) {
        if let d = image.jpegData(compressionQuality: 0.85) { try? d.write(to: url) }
    }
    static func load() -> UIImage? { UIImage(contentsOfFile: url.path) }

    /// Sunday check-in photos, named by date.
    static var weeklyDir: URL {
        let d = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("weekly", isDirectory: true)
        try? FileManager.default.createDirectory(at: d, withIntermediateDirectories: true)
        return d
    }
    static func saveWeekly(_ image: UIImage) {
        let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"
        let u = weeklyDir.appendingPathComponent(f.string(from: Date()) + ".jpg")
        if let d = image.jpegData(compressionQuality: 0.85) { try? d.write(to: u) }
    }
    static func weekly() -> [(Date, UIImage)] {
        let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"
        let files = (try? FileManager.default.contentsOfDirectory(at: weeklyDir, includingPropertiesForKeys: nil)) ?? []
        return files.compactMap { u in
            guard let d = f.date(from: u.deletingPathExtension().lastPathComponent), let img = UIImage(contentsOfFile: u.path) else { return nil }
            return (d, img)
        }
        .sorted { $0.0 < $1.0 }
    }
}

struct CameraPicker: UIViewControllerRepresentable {
    var source: UIImagePickerController.SourceType
    var onPick: (UIImage) -> Void
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let c = UIImagePickerController()
        c.sourceType = UIImagePickerController.isSourceTypeAvailable(source) ? source : .photoLibrary
        if c.sourceType == .camera { c.cameraDevice = .front }
        c.delegate = context.coordinator
        return c
    }
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    func makeCoordinator() -> Coord { Coord(self) }

    final class Coord: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraPicker
        init(_ p: CameraPicker) { parent = p }
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let img = info[.originalImage] as? UIImage { parent.onPick(img) }
            parent.dismiss()
        }
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { parent.dismiss() }
    }
}

/// The user's day-one photo, or the sample face when there isn't one yet.
struct FacePhoto: View {
    var radius: CGFloat = 22
    var after = false
    @State private var image: UIImage? = PhotoVault.load()
    var body: some View {
        Group {
            if let image, !after {
                Color.clear.overlay { Image(uiImage: image).resizable().scaledToFill() }
                    .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            } else {
                PhotoTile(image: after ? "face_after" : "face_before", symbol: "person.crop.square", radius: radius)
            }
        }
    }
}

// MARK: 019 Photo tips

struct PhotoTipsView: View {
    @Environment(\.palette) private var p
    let nav: OnbNav
    private let tips: [(String, String, String, String)] = [
        ("Face a window", "Soft daylight, no flash", "tip_light_good", "tip_light_bad"),
        ("Phone at eye level", "Arm straight out", "tip_eye_good", "tip_eye_bad"),
        ("Keep a neutral face", "Hair off your face", "tip_face_good", "tip_face_bad")
    ]
    var body: some View {
        VStack(spacing: 0) {
            TopBar(title: "Photo tips", onBack: nav.back)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Get a clear photo").font(.screenTitle).foregroundStyle(p.text).stagger(0)
                    Text("Good light gives better tips. It takes 10 seconds to set up.").font(.body15).foregroundStyle(p.secondary).stagger(1)
                    HStack {
                        Spacer()
                        Text("Try this").font(.inter(11, .semibold)).foregroundStyle(p.text).frame(width: 64)
                        Text("Avoid").font(.inter(11, .semibold)).foregroundStyle(p.secondary).frame(width: 64)
                    }
                    ForEach(Array(tips.enumerated()), id: \.offset) { i, t in
                        Card(padding: 10) {
                            HStack(spacing: 10) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(t.0).font(.inter(14, .semibold)).foregroundStyle(p.text)
                                    Text(t.1).font(.small).foregroundStyle(p.secondary)
                                }
                                Spacer()
                                tipPhoto(t.2, good: true)
                                tipPhoto(t.3, good: false)
                            }
                        }.stagger(2 + i)
                    }
                    Card(padding: 12) {
                        HStack(spacing: 10) {
                            Image(systemName: "checkmark.seal.fill").foregroundStyle(p.accentText)
                            VStack(alignment: .leading) {
                                Text("No filters, no makeup needed").font(.inter(14, .semibold)).foregroundStyle(p.text)
                                Text("Your photos stay on your phone, just for you.").font(.small).foregroundStyle(p.secondary)
                            }
                        }
                    }.stagger(6)
                }
                .padding(20)
            }
        }
        .safeAreaInset(edge: .bottom) { OnbFooter(title: "I'm ready", action: nav.next) }
    }

    private func tipPhoto(_ name: String, good: Bool) -> some View {
        ZStack(alignment: .bottomTrailing) {
            PhotoTile(image: name, symbol: "person.fill", radius: 12).frame(width: 64, height: 76)
                .saturation(good ? 1 : 0.6)
            Image(systemName: good ? "checkmark.circle.fill" : "xmark.circle.fill")
                .foregroundStyle(good ? p.accent : Color(hex: 0xE45C4B))
                .background(Circle().fill(.white).padding(2))
                .offset(x: 4, y: 4)
        }
    }
}

// MARK: 020 How it works

struct HowItWorksView: View {
    @Environment(\.palette) private var p
    let nav: OnbNav
    var body: some View {
        VStack(spacing: 0) {
            TopBar(title: "How it works", onBack: nav.back)
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("3 steps, 6 weeks").font(.screenTitle).foregroundStyle(p.text).stagger(0)
                    step("01", "Take 1 photo", "One front photo, in daylight. About a minute.", "face_before").stagger(1)
                    step("02", "Get your plan", "Glo picks your first 3 wins: sleep, skin, food or posture.", nil).stagger(2)
                    step("03", "Do a little each day", "Meals, 2-min lessons and quick routines. Check in on Sundays.", nil).stagger(3)
                    HStack(spacing: 6) {
                        Image(systemName: "lock").font(.system(size: 11))
                        Text("Your photo stays private. No face scores.").font(.inter(12))
                    }.foregroundStyle(p.secondary)
                }
                .padding(20)
            }
        }
        .safeAreaInset(edge: .bottom) { OnbFooter(title: "Get started", action: nav.next) }
    }

    private func step(_ n: String, _ t: String, _ s: String, _ img: String?) -> some View {
        Card {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(n).font(.inter(12, .bold)).foregroundStyle(p.accentText)
                    Text(t).font(.cardTitle).foregroundStyle(p.text)
                    Text(s).font(.small).foregroundStyle(p.secondary)
                }
                Spacer()
                if let img {
                    PhotoTile(image: img, symbol: "person.fill", radius: 12).frame(width: 64, height: 64)
                } else {
                    Image(systemName: n == "02" ? "checklist" : "sparkles")
                        .font(.system(size: 26)).foregroundStyle(p.accentText)
                        .frame(width: 64, height: 64).background(RoundedRectangle(cornerRadius: 12).fill(p.chip))
                }
            }
        }
    }
}

// MARK: 021 Front photo (camera)

struct FrontPhotoView: View {
    @Environment(\.palette) private var p
    let nav: OnbNav
    @State private var showCamera = false
    @State private var showLibrary = false
    @State private var scanLine = false
    @State private var checks = 0

    var body: some View {
        ZStack {
            Color(hex: 0x14201C).ignoresSafeArea()
            VStack(spacing: 18) {
                HStack {
                    Button(action: nav.back) { Image(systemName: "xmark").foregroundStyle(.white) }
                    Spacer()
                    Text("Front photo").font(.inter(16, .semibold)).foregroundStyle(.white)
                    Spacer()
                    Image(systemName: "info.circle").foregroundStyle(.white)
                }
                .padding(.horizontal, 20)
                ZStack {
                    FacePhoto(radius: 200).frame(width: 240, height: 320)
                        .clipShape(Ellipse())
                    Ellipse().stroke(Color(hex: 0xC8EE7A), lineWidth: 2).frame(width: 244, height: 324)
                    Rectangle().fill(LinearGradient(colors: [.clear, Color(hex: 0xC8EE7A).opacity(0.6), .clear], startPoint: .top, endPoint: .bottom))
                        .frame(width: 240, height: 40)
                        .offset(y: scanLine ? 150 : -150)
                        .mask(Ellipse().frame(width: 240, height: 320))
                    CornerBrackets().stroke(Color(hex: 0xC8EE7A), lineWidth: 3).frame(width: 300, height: 380)
                }
                HStack(spacing: 6) {
                    ForEach(Array(["Light", "Angle", "Distance", "Centred"].enumerated()), id: \.offset) { i, c in
                        HStack(spacing: 4) {
                            Image(systemName: i < checks ? "checkmark" : "circle.dotted").font(.system(size: 10, weight: .bold))
                            Text(c).font(.inter(11, .semibold))
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8).frame(height: 26)
                        .background(Capsule().fill(i < checks ? Color(hex: 0x3B6B2A) : .white.opacity(0.12)))
                    }
                }
                Text(checks >= 4 ? "Hold still. Looks good." : "Line up your face").font(.inter(24, .bold)).foregroundStyle(.white)
                    .contentTransition(.opacity)
                Text("One photo sets up your plan.").font(.body15).foregroundStyle(.white.opacity(0.7))
                Spacer()
                HStack(spacing: 50) {
                    Button { showLibrary = true } label: {
                        Image(systemName: "photo").foregroundStyle(.white).frame(width: 46, height: 46).background(Circle().fill(.white.opacity(0.12)))
                    }
                    Button { Haptics.success(); showCamera = true } label: {
                        Circle().fill(.white).frame(width: 74, height: 74)
                            .overlay(Circle().stroke(.white.opacity(0.4), lineWidth: 5).padding(-6))
                    }.buttonStyle(PressStyle())
                    Button { nav.next() } label: {
                        Image(systemName: "arrow.triangle.2.circlepath").foregroundStyle(.white).frame(width: 46, height: 46).background(Circle().fill(.white.opacity(0.12)))
                    }
                }
                HStack(spacing: 6) {
                    Image(systemName: "lock").font(.system(size: 11))
                    Text("Only you can see it.").font(.inter(12))
                }.foregroundStyle(.white.opacity(0.7)).padding(.bottom, 12)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true)) { scanLine = true }
            for i in 1...4 {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5 * Double(i)) {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) { checks = i }
                    Haptics.tap()
                }
            }
        }
        .sheet(isPresented: $showCamera) {
            CameraPicker(source: .camera) { PhotoVault.save($0); nav.next() }.ignoresSafeArea()
        }
        .sheet(isPresented: $showLibrary) {
            CameraPicker(source: .photoLibrary) { PhotoVault.save($0); nav.next() }.ignoresSafeArea()
        }
    }
}

struct CornerBrackets: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let l: CGFloat = 34
        p.move(to: CGPoint(x: r.minX, y: r.minY + l)); p.addLine(to: CGPoint(x: r.minX, y: r.minY)); p.addLine(to: CGPoint(x: r.minX + l, y: r.minY))
        p.move(to: CGPoint(x: r.maxX - l, y: r.minY)); p.addLine(to: CGPoint(x: r.maxX, y: r.minY)); p.addLine(to: CGPoint(x: r.maxX, y: r.minY + l))
        p.move(to: CGPoint(x: r.maxX, y: r.maxY - l)); p.addLine(to: CGPoint(x: r.maxX, y: r.maxY)); p.addLine(to: CGPoint(x: r.maxX - l, y: r.maxY))
        p.move(to: CGPoint(x: r.minX + l, y: r.maxY)); p.addLine(to: CGPoint(x: r.minX, y: r.maxY)); p.addLine(to: CGPoint(x: r.minX, y: r.maxY - l))
        return p
    }
}

// MARK: 022 Photo check

struct PhotoCheckView: View {
    let nav: OnbNav
    @State private var shake = false
    var body: some View {
        ZStack {
            Color(hex: 0x14201C).ignoresSafeArea()
            VStack(spacing: 16) {
                HStack {
                    Button(action: nav.back) { Image(systemName: "xmark").foregroundStyle(.white) }
                    Spacer()
                    Text("Photo check").font(.inter(16, .semibold)).foregroundStyle(.white)
                    Spacer()
                    Image(systemName: "info.circle").foregroundStyle(.white)
                }.padding(.horizontal, 20)
                ZStack(alignment: .bottom) {
                    FacePhoto(radius: 200).frame(width: 240, height: 320).clipShape(Ellipse()).brightness(-0.35)
                    HStack(spacing: 6) {
                        Image(systemName: "sun.max")
                        Text("Too dark").font(.inter(13, .semibold))
                    }
                    .foregroundStyle(Color(hex: 0x1B2418))
                    .padding(.horizontal, 12).frame(height: 30)
                    .background(Capsule().fill(Color(hex: 0xF29B78)))
                    .offset(x: shake ? 4 : -4, y: 12)
                }
                Text("Too dark to read\nyour skin").multilineTextAlignment(.center).font(.inter(24, .bold)).foregroundStyle(.white)
                Text("Face a window or turn on a lamp.").font(.body15).foregroundStyle(.white.opacity(0.7))
                Spacer()
                Button { nav.back() } label: {
                    HStack { Text("Retake photo").font(.inter(16, .semibold)); Spacer(); Image(systemName: "camera") }
                        .foregroundStyle(Color(hex: 0x1B2418)).padding(.horizontal, 18).frame(height: 52)
                        .background(RoundedRectangle(cornerRadius: 14).fill(.white))
                }.buttonStyle(PressStyle()).padding(.horizontal, 20)
                Button("Use it anyway", action: nav.next).font(.inter(14, .medium)).foregroundStyle(.white.opacity(0.7)).padding(.bottom, 12)
            }
        }
        .onAppear { withAnimation(.default.repeatCount(5, autoreverses: true).speed(4)) { shake = true } }
    }
}

// MARK: 023 Your day-one photo

struct DayOnePhotoView: View {
    @Environment(\.palette) private var p
    let nav: OnbNav
    @State private var remind = true
    @State private var ghost = true
    @State private var pop = false
    var body: some View {
        VStack(spacing: 0) {
            TopBar(title: "Your photo", onBack: nav.back)
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Your day-one photo").font(.screenTitle).foregroundStyle(p.text)
                    Text("One front photo. Retake it each Sunday to see what changes.").font(.body15).foregroundStyle(p.secondary)
                    ZStack(alignment: .topLeading) {
                        FacePhoto(radius: 24).frame(width: 190, height: 230)
                        Image(systemName: "checkmark.circle.fill").font(.system(size: 26)).foregroundStyle(p.accent)
                            .background(Circle().fill(.white)).padding(8)
                            .scaleEffect(pop ? 1 : 0.1)
                        VStack { Spacer(); HStack { Text("Front · \(PlanDates.short(PlanDates.day(0)))").font(.inter(11, .semibold)).foregroundStyle(.white).padding(8); Spacer() } }
                    }
                    .frame(maxWidth: .infinity)
                    .scaleEffect(pop ? 1 : 0.92)
                    Card(padding: 12) {
                        VStack(spacing: 12) {
                            ToggleRow(icon: "bell", title: "Remind me every Sunday", sub: "9:00 AM, same light as today", isOn: $remind)
                            HairLine()
                            ToggleRow(icon: "square.on.square", title: "Show a ghost of last week", sub: "Helps you line up the same angle", isOn: $ghost)
                        }
                    }
                    HStack(spacing: 6) {
                        Image(systemName: "lock").font(.system(size: 11))
                        Text("Photos stay on your phone. Only you can see them.").font(.inter(12))
                    }.foregroundStyle(p.secondary)
                }
                .padding(20)
            }
        }
        .safeAreaInset(edge: .bottom) { OnbFooter(title: "Save and build my plan", action: nav.next) }
        .onAppear { withAnimation(.spring(response: 0.5, dampingFraction: 0.55).delay(0.15)) { pop = true }; Haptics.success() }
    }
}

// MARK: 024 Analysing

struct AnalysingView: View {
    @Environment(\.palette) private var p
    let nav: OnbNav
    @State private var progress = 0.0
    @State private var shown = 0
    @State private var left = false
    @State private var done = 0
    @State private var sweep = false
    private let steps = [("Checking light and angle", "Your photo looks clear"),
                         ("Reading skin, hair and posture", "Your front photo"),
                         ("Picking your first 3 wins", "Sleep, skin and food first")]

    var body: some View {
        VStack(spacing: 18) {
            HStack(spacing: 8) {
                GloOrb(size: 26)
                Text("Looks AI").font(.inter(16, .bold)).foregroundStyle(p.text)
            }.padding(.top, 10)
            ZStack {
                FacePhoto(radius: 22).frame(width: 200, height: 220)
                Rectangle().fill(LinearGradient(colors: [.clear, p.accent.opacity(0.7), .clear], startPoint: .top, endPoint: .bottom))
                    .frame(width: 200, height: 4).offset(y: sweep ? 100 : -100)
                CornerBrackets().stroke(p.text.opacity(0.6), lineWidth: 2).frame(width: 220, height: 240)
            }
            HStack(alignment: .lastTextBaseline) {
                Text("Building\nyour plan").font(.inter(26, .bold)).foregroundStyle(p.text)
                Spacer()
                Text("\(shown)%").font(.inter(40, .bold)).foregroundStyle(p.text)
                    .contentTransition(.numericText(value: Double(shown)))
            }.padding(.horizontal, 30)
            Bar(progress: Double(shown) / 100, height: 6).padding(.horizontal, 30)
            Text("This takes about 20 seconds.").font(.small).foregroundStyle(p.secondary)
            VStack(alignment: .leading, spacing: 14) {
                ForEach(steps.indices, id: \.self) { i in
                    HStack(alignment: .top, spacing: 10) {
                        if i < done { CheckCircle(done: true, size: 22) } else { ProgressView().tint(p.accent).frame(width: 22, height: 22) }
                        VStack(alignment: .leading) {
                            Text(steps[i].0).font(.inter(14, .semibold)).foregroundStyle(p.text)
                            Text(steps[i].1).font(.small).foregroundStyle(p.secondary)
                        }
                    }
                    .opacity(i <= done ? 1 : 0.4)
                }
            }
            .padding(.horizontal, 30)
            Spacer()
            HStack(spacing: 6) { Image(systemName: "lock").font(.system(size: 11)); Text("Your photos stay on this phone").font(.inter(12)) }
                .foregroundStyle(p.secondary).padding(.bottom, 16)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) { sweep = true }
            withAnimation(.easeInOut(duration: 4.5)) { progress = 1 }
            Task { @MainActor in
                // The number climbs with the ring, easing in and out like it.
                for step in 1...100 {
                    let x = Double(step) / 100
                    let eased = x < 0.5 ? 2 * x * x : 1 - pow(-2 * x + 2, 2) / 2
                    try? await Task.sleep(nanoseconds: UInt64(4.5 / 100 * 1_000_000_000))
                    withAnimation(.snappy(duration: 0.12)) { shown = Int((eased * 100).rounded()) }
                }
                shown = 100
                try? await Task.sleep(nanoseconds: 500_000_000)
                if !left { nav.next() }
            }
            for i in 1...3 {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.4 * Double(i)) {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) { done = i }
                    Haptics.tap()
                }
            }
        }
        .onDisappear { left = true }
    }
}

// MARK: 025 Face scan

struct FaceScanView: View {
    @Environment(\.palette) private var p
    let nav: OnbNav
    @State private var points = 0
    @State private var reveal = 0.0
    @State private var areas = 0
    private let mesh: [CGPoint] = (0..<60).map { i in
        let a = Double(i) * 2.399963
        let r = sqrt(Double(i) / 60.0)
        let c: Double = cos(a), s: Double = sin(a)
        return CGPoint(x: CGFloat(0.5 + 0.36 * r * c), y: CGFloat(0.52 + 0.42 * r * s))
    }
    private let list = ["Brows and eyes", "Skin and redness", "Hair and hairline", "Jaw and puffiness"]

    var body: some View {
        VStack(spacing: 14) {
            TopBar(title: "", onBack: nav.back)
            Text("Scanning your face").font(.screenTitle).foregroundStyle(p.text).frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 20)
            GeometryReader { geo in
                ZStack {
                    FacePhoto(radius: 24)
                    Path { path in
                        for i in 0..<min(points, mesh.count) {
                            let a = mesh[i]
                            let b = mesh[(i * 7 + 3) % mesh.count]
                            path.move(to: CGPoint(x: a.x * geo.size.width, y: a.y * geo.size.height))
                            path.addLine(to: CGPoint(x: b.x * geo.size.width, y: b.y * geo.size.height))
                        }
                    }
                    .stroke(.white.opacity(0.55), lineWidth: 0.8)
                    ForEach(0..<min(points, mesh.count), id: \.self) { i in
                        Circle().fill(.white).frame(width: 4, height: 4)
                            .position(x: mesh[i].x * geo.size.width, y: mesh[i].y * geo.size.height)
                            .transition(.scale)
                    }
                    VStack { HStack(spacing: 4) { ForEach(["Brows", "Under eyes", "Skin", "Jaw line"], id: \.self) { Text($0).font(.inter(10, .semibold)).foregroundStyle(.white).padding(.horizontal, 6).frame(height: 20).background(Capsule().fill(.black.opacity(0.45))) } }; Spacer() }.padding(10)
                }
            }
            .frame(height: 300)
            .padding(.horizontal, 20)
            Card(padding: 14) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("Mapping \(points * 8) points").font(.inter(14, .semibold)).foregroundStyle(p.text)
                            .monospacedDigit()
                        Spacer()
                        Text("\(Int(reveal * 100))%").font(.inter(14, .semibold)).foregroundStyle(p.text)
                    }
                    Bar(progress: reveal)
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], alignment: .leading, spacing: 8) {
                        ForEach(list.indices, id: \.self) { i in
                            HStack(spacing: 6) { CheckCircle(done: i < areas, size: 18); Text(list[i]).font(.inter(12)).foregroundStyle(p.text) }
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            HStack(spacing: 6) { Image(systemName: "lock").font(.system(size: 11)); Text("Runs on your phone. Nothing is uploaded.").font(.inter(12)) }
                .foregroundStyle(p.secondary)
            Spacer()
        }
        .onAppear {
            Timer.scheduledTimer(withTimeInterval: 0.06, repeats: true) { t in
                withAnimation(.easeOut(duration: 0.2)) { points += 1 }
                if points >= mesh.count { t.invalidate() }
            }
            withAnimation(.easeInOut(duration: 4)) { reveal = 1 }
            for i in 1...4 {
                DispatchQueue.main.asyncAfter(deadline: .now() + Double(i)) {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) { areas = i }
                }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 4.6) { Haptics.success(); nav.next() }
        }
    }
}

// MARK: 026 Glow-up (drag to compare now and potential)

struct GlowUpView: View {
    @Environment(\.palette) private var p
    let nav: OnbNav
    @State private var split: CGFloat = 0.5
    @State private var intro = false
    var body: some View {
        VStack(spacing: 0) {
            TopBar(title: "Progress", onBack: nav.back)
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Your glow-up").font(.screenTitle).foregroundStyle(p.text)
                    Segmented(options: ["This week", "Glow-up", "Photos"], selection: .constant(1), pill: true)
                    BeforeAfter(split: $split, height: 300)
                    Card(padding: 12) {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack { Text("What to work on").font(.inter(14, .semibold)); Spacer(); Text("6 areas").font(.small).foregroundStyle(p.secondary) }
                                .foregroundStyle(p.text)
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], alignment: .leading, spacing: 8) {
                                ForEach(["Brows", "Skin", "Under the eyes", "Hair", "Jaw and posture", "Facial hair"], id: \.self) { a in
                                    HStack(spacing: 6) { Image(systemName: "sparkle").font(.system(size: 10)).foregroundStyle(p.accentText); Text(a).font(.inter(12)).foregroundStyle(p.text) }
                                }
                            }
                        }
                    }
                }
                .padding(20)
            }
        }
        .safeAreaInset(edge: .bottom) { OnbFooter(title: "See my best version", style: .lime, action: nav.next) }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.9).delay(0.3)) { split = 0.15 }
            withAnimation(.easeInOut(duration: 1.1).delay(1.2)) { split = 0.85 }
            withAnimation(.spring(response: 0.8, dampingFraction: 0.8).delay(2.4)) { split = 0.5 }
        }
    }
}

struct BeforeAfter: View {
    @Environment(\.palette) private var p
    @Binding var split: CGFloat
    var height: CGFloat = 300
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                FacePhoto(radius: 24, after: true)
                FacePhoto(radius: 24)
                    .mask(HStack(spacing: 0) { Rectangle().frame(width: geo.size.width * split); Spacer(minLength: 0) })
                Rectangle().fill(.white).frame(width: 2).offset(x: geo.size.width * split - 1)
                Circle().fill(.white).frame(width: 34, height: 34)
                    .overlay(Image(systemName: "arrow.left.and.right").font(.system(size: 13, weight: .bold)).foregroundStyle(Color(hex: 0x1B2418)))
                    .offset(x: geo.size.width * split - 17)
                VStack {
                    HStack {
                        Text("Now").font(.inter(11, .semibold)).padding(.horizontal, 8).frame(height: 22).background(Capsule().fill(.white)).foregroundStyle(Color(hex: 0x1B2418))
                        Spacer()
                        Text("Your potential").font(.inter(11, .semibold)).padding(.horizontal, 8).frame(height: 22).background(Capsule().fill(Color(hex: 0xC8EE7A))).foregroundStyle(Color(hex: 0x1B2418))
                    }
                    Spacer()
                }.padding(10)
            }
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0).onChanged { g in
                split = min(1, max(0, g.location.x / geo.size.width))
            })
        }
        .frame(height: height)
    }
}

// MARK: 027 Your best version

struct BestVersionView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    let nav: OnbNav
    @State private var shown = false
    var body: some View {
        VStack(spacing: 0) {
            TopBar(title: "Glow-up", trailing: "square.and.arrow.up", onBack: nav.back)
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Your best version").font(.screenTitle).foregroundStyle(p.text)
                    Text("\(store.profile.name), here's how 8 weeks could look.").font(.body15).foregroundStyle(p.secondary)
                    ZStack(alignment: .bottomLeading) {
                        FacePhoto(radius: 24, after: true).frame(height: 300)
                            .blur(radius: shown ? 0 : 24).scaleEffect(shown ? 1 : 1.08)
                        Pill(text: "AI preview", icon: "sparkles").padding(10)
                    }
                    Text("Habits behind the look").font(.inter(14, .semibold)).foregroundStyle(p.text)
                    Card(padding: 12) {
                        VStack(alignment: .leading, spacing: 10) {
                            ForEach(Array([("Skin", "Cleanse and moisturise daily."), ("Sleep", "Lights out by 11."),
                                           ("Hair", "Style your waves while damp."), ("Brows", "Brush and trim stray hairs weekly.")].enumerated()), id: \.offset) { i, h in
                                HStack(alignment: .top) {
                                    Text(h.0).font(.inter(13, .semibold)).foregroundStyle(p.text).frame(width: 54, alignment: .leading)
                                    Text(h.1).font(.small).foregroundStyle(p.secondary)
                                }.stagger(i)
                            }
                        }
                    }
                }
                .padding(20)
            }
        }
        .safeAreaInset(edge: .bottom) {
            HStack(spacing: 10) {
                PrimaryButton(title: "Compare", icon: nil, style: .plain, action: nav.next)
                PrimaryButton(title: "See the plan", style: .deep) { nav.jump(.zoomOut) }
            }.padding(.horizontal, 20).padding(.bottom, 12)
        }
        .onAppear { withAnimation(.easeOut(duration: 1.4)) { shown = true } }
    }
}

// MARK: 028 Compare photos

struct ComparePhotosView: View {
    @Environment(\.palette) private var p
    let nav: OnbNav
    private let changes = [("Hair swept off your forehead", "Style after washing."),
                           ("Tidier brows", "Brush and trim stray hairs weekly."),
                           ("Less redness on your cheeks", "Moisturise morning and night."),
                           ("Softer shadows under your eyes", "Wind down at 10:30 pm."),
                           ("More even stubble", "Trim to 2 mm every few days.")]
    var body: some View {
        VStack(spacing: 0) {
            TopBar(title: "Progress photos", trailing: "square.and.arrow.up", onBack: nav.back)
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Compare photos").font(.screenTitle).foregroundStyle(p.text)
                    Text("Same angle, same light.").font(.body15).foregroundStyle(p.secondary)
                    HStack(spacing: 8) {
                        VStack(alignment: .leading) { FacePhoto(radius: 16).frame(height: 180); Text("Week 0").font(.inter(12, .semibold)).foregroundStyle(p.text) }
                        VStack(alignment: .leading) { FacePhoto(radius: 16, after: true).frame(height: 180); Text("Now").font(.inter(12, .semibold)).foregroundStyle(p.accentText) }
                    }
                    HStack { Text("What changed").font(.inter(14, .semibold)).foregroundStyle(p.text); Spacer(); Text("6 weeks apart").font(.small).foregroundStyle(p.secondary) }
                    ForEach(Array(changes.enumerated()), id: \.offset) { i, c in
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "sparkle").foregroundStyle(p.accentText)
                            VStack(alignment: .leading) {
                                Text(c.0).font(.inter(13, .semibold)).foregroundStyle(p.text)
                                Text(c.1).font(.inter(12)).foregroundStyle(p.secondary)
                            }
                            Spacer()
                            XPChip(xp: 10)
                        }.stagger(i)
                    }
                }
                .padding(20)
            }
        }
        .safeAreaInset(edge: .bottom) { OnbFooter(title: "Add all 5 habits", action: nav.next) }
    }
}
