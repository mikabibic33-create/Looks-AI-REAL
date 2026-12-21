import SwiftUI
import UIKit

// Design page, area 3 "Face scan" (Face scan, Glow-up men and women, Your best version,
// Compare front) and area 7's photo screens (Progress photos, Compare two dates).

// MARK: - Before / after slider

struct BeforeAfter: View {
    let left: Image
    let right: Image
    var leftTag = "Now"
    var rightTag = "Your potential"
    var rightIcon: String? = "sparkles"
    var handle = "arrow.left.and.right"
    var height: CGFloat = 466
    var caption: (String, String)? = nil
    var pins: [(String, CGFloat, CGFloat)] = []
    /// Paywall motion board: divider sweeps 50% → 8% → 92% → 50% with cubic-bezier(.45,0,.25,1).
    var demo = true
    @State private var split: CGFloat = 0.5
    var body: some View {
        GeometryReader { g in
            let w = g.size.width
            ZStack(alignment: .topLeading) {
                left.resizable().scaledToFill().frame(width: w, height: height).clipped()
                right.resizable().scaledToFill().frame(width: w, height: height).clipped()
                    .mask(alignment: .leading) { Rectangle().frame(width: w * (1 - split)).offset(x: w * split) }
                if let caption {
                    LinearGradient(colors: [.clear, .black.opacity(0.7)], startPoint: UnitPoint(x: 0.5, y: 0.6), endPoint: .bottom)
                    VStack(alignment: .leading, spacing: 6) {
                        Spacer()
                        Text(caption.0).font(.system(size: 18, weight: .semibold)).foregroundStyle(.white)
                        Text(caption.1).font(.system(size: 14)).foregroundStyle(.white.opacity(0.8))
                    }
                    .padding(18)
                }
                ForEach(Array(pins.enumerated()), id: \.offset) { _, p in
                    HStack(spacing: 6) {
                        Text(p.0).font(.system(size: 13.5, weight: .medium)).foregroundStyle(.white)
                            .padding(.horizontal, 10).frame(height: 28).background(Capsule().fill(Color.black.opacity(0.55)))
                        Circle().fill(Color(hex: 0xE6F7A8)).frame(width: 9, height: 9)
                    }
                    .position(x: w * p.1, y: height * p.2)
                }
                Rectangle().fill(.white).frame(width: 2.5, height: height).offset(x: w * split - 1.25)
                ZStack {
                    Circle().fill(.white).frame(width: 50, height: 50).shadow(color: .black.opacity(0.25), radius: 8)
                    Image(systemName: handle).font(.system(size: 17, weight: .semibold)).foregroundStyle(.black)
                }
                .position(x: w * split, y: height * 0.45)
                HStack {
                    Text(leftTag).font(.system(size: 14.5, weight: .medium)).foregroundStyle(.white)
                        .padding(.horizontal, 12).frame(height: 32).background(Capsule().fill(Color.black.opacity(0.45)))
                    Spacer()
                    HStack(spacing: 5) {
                        if let rightIcon { Image(systemName: rightIcon).font(.system(size: 12)) }
                        Text(rightTag).font(.system(size: 14.5, weight: .semibold))
                    }
                    .foregroundStyle(Color(hex: 0x0A1205))
                    .padding(.horizontal, 12).frame(height: 32).background(Capsule().fill(Color(hex: 0xCEF668)))
                }
                .padding(14)
            }
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0).onChanged { v in split = min(0.97, max(0.03, v.location.x / w)) })
        }
        .frame(height: height)
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .onAppear {
            guard demo else { return }
            let curve = Animation.timingCurve(0.45, 0, 0.25, 1, duration: 1.2)
            withAnimation(curve.delay(0.6)) { split = 0.08 }
            withAnimation(curve.delay(1.9)) { split = 0.92 }
            withAnimation(curve.delay(3.2)) { split = 0.5 }
        }
        .accessibilityLabel("Before and after. Drag to compare.")
    }
}

// MARK: - Face scan (GU2): Apple Vision maps the face on the phone, then the glow-up preview is offered

struct FaceScanScreen: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    @ObservedObject private var agent = FaceAgent.shared
    @StateObject private var tick = Ticker()
    @State private var sweep = false
    @State private var scanned = false
    @State private var animated = false
    @State private var askConsent = false
    @State private var noFace = false
    private var photoKey: String { app.s.photoDates.last ?? "sample" }
    private var photo: UIImage {
        if let k = app.s.photoDates.last, let img = PhotoStore.load(k) { return img }
        return UIImage(named: "face_front_full") ?? UIImage(named: app.s.women ? "woman_before" : "man_before") ?? UIImage()
    }
    private var parts: [String] {
        ["Brows and eyes", "Skin and redness", "Light and angle", "Balance and proportions"]
    }

    var body: some View {
        GeometryReader { g in
            ZStack(alignment: .top) {
                if let map = agent.map, map.faceCount == 1, let img = agent.mappedImage, scanned {
                    MeshPhoto(image: img, map: map, progress: tick.value / 100)
                        .ignoresSafeArea()
                } else {
                    FullBleed(image: Image(uiImage: photo))
                    FaceMesh(progress: tick.value / 100)
                        .frame(width: 230, height: 330)
                        .position(x: g.size.width / 2, y: g.size.height * 0.36)
                        .opacity(0.5)
                }
                // Scan line
                Rectangle().fill(LinearGradient(colors: [.clear, Color(hex: 0xCEF668), .clear], startPoint: .leading, endPoint: .trailing))
                    .frame(height: 2).shadow(color: Color(hex: 0xCEF668), radius: 6)
                    .offset(y: sweep ? g.size.height * 0.62 : g.size.height * 0.12)
                    .animation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true), value: sweep)
                if Shot.active, let d = agent.map?.debug {
                    Text(d).font(.system(size: 10, design: .monospaced)).foregroundStyle(.yellow)
                        .padding(6).background(Color.black.opacity(0.75)).padding(.top, 100)
                }
                VStack(spacing: 0) {
                    ZStack {
                        Text("Scanning your face").font(.system(size: 18, weight: .semibold)).foregroundStyle(.white)
                        HStack {
                            CircleButton(icon: .xmark, size: 42) { router.back() }
                            Spacer()
                            CircleButton(system: "questionmark", size: 42) {}
                        }
                    }
                    .padding(.horizontal, Metrics.side - 2)
                    Spacer()
                    VStack(alignment: .leading, spacing: 0) {
                        HStack {
                            Text("Mapping \(agent.map?.allPoints.count ?? 76) points").font(.system(size: 18, weight: .semibold)).foregroundStyle(.white)
                            Spacer()
                            Text("\(Int(tick.value))%").font(.system(size: 18, weight: .bold)).foregroundStyle(Color(hex: 0xCEF668))
                                .monospacedDigit().contentTransition(.numericText(value: tick.value))
                        }
                        GeometryReader { b in
                            ZStack(alignment: .leading) {
                                Capsule().fill(Color.white.opacity(0.15))
                                Capsule().fill(Color(hex: 0xCEF668)).frame(width: b.size.width * tick.value / 100)
                            }
                        }
                        .frame(height: 6).padding(.top, 12)
                        VStack(alignment: .leading, spacing: 13) {
                            ForEach(Array(parts.enumerated()), id: \.offset) { i, p in
                                let done = tick.value >= Double(i + 1) * 25
                                HStack(spacing: 12) {
                                    ZStack {
                                        if done {
                                            Circle().fill(Color(hex: 0xCEF668))
                                            Image(systemName: "checkmark").font(.system(size: 11, weight: .heavy)).foregroundStyle(Color(hex: 0x0A1205))
                                        } else {
                                            Circle().trim(from: 0, to: 0.3).stroke(Color(hex: 0xCEF668), lineWidth: 2.4)
                                                .rotationEffect(.degrees(tick.value * 14))
                                        }
                                    }
                                    .frame(width: 22, height: 22)
                                    Text(p).font(.system(size: 16.5)).foregroundStyle(.white)
                                }
                                .animation(.spring(response: 0.35, dampingFraction: 0.65), value: done)
                            }
                        }
                        .padding(.top, 16)
                    }
                    .padding(20)
                    .background(RoundedRectangle(cornerRadius: 26, style: .continuous).fill(Color(hex: 0x141918).opacity(0.88)))
                    .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous).strokeBorder(Color.white.opacity(0.1)))
                    .padding(.horizontal, Metrics.side)
                    HStack(spacing: 6) {
                        Image(systemName: "lock.fill").font(.system(size: 11))
                        Text("The face map runs on your phone. Nothing is uploaded.").font(.system(size: 13.5))
                    }
                    .foregroundStyle(.white.opacity(0.8)).padding(.top, 14).padding(.bottom, 10)
                }
            }
        }
        .background(Color.black)
        .toolbar(.hidden, for: .navigationBar)
        .alert("Make your glow-up preview?", isPresented: $askConsent) {
            Button("Make my preview") { agent.settings.consent = true; router.replace(.analysing) }
            Button("Not now", role: .cancel) { agent.settings.consent = false; router.replace(.analysing) }
        } message: {
            Text("To make it, a square crop of this photo is sent to the Looks AI server and the AI services it uses (Anthropic checks the photo, OpenAI makes the picture). It is used only for your preview and Looks AI doesn't keep it; the preview is saved on this phone. You get one preview, so use a clear, straight-on photo.")
        }
        .alert("We couldn't map one clear face", isPresented: $noFace) {
            Button("Retake photo") { router.replace(.frontPhoto) }
            Button("Continue without it", role: .cancel) { router.replace(.analysing) }
        } message: {
            Text(agent.phase == .failed("Only one person should be in the photo.") ? "Only one person should be in the photo." : "Face the camera in good light, with nothing covering your face.")
        }
        .onAppear {
            sweep = true
            Task {
                await agent.scan(photo: photo, key: photoKey)
                scanned = true
                if animated { finish() }
            }
            tick.run(seconds: 6) {
                Haptic.success()
                animated = true
                if scanned { DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { finish() } }
            }
        }
    }

    private func finish() {
        guard agent.hasMap else { noFace = true; return }
        if agent.canOfferPreview(app) && agent.settings.consent == nil && !Shot.active {
            askConsent = true
        } else {
            router.replace(.analysing)
        }
    }
}

/// Rings of dots that light up as the scan runs.
struct FaceMesh: View {
    let progress: Double
    var body: some View {
        Canvas { ctx, size in
            let c = CGPoint(x: size.width / 2, y: size.height / 2)
            let rings = 7
            var n = 0
            for r in 1...rings {
                let rx = size.width / 2 * CGFloat(r) / CGFloat(rings)
                let ry = size.height / 2 * CGFloat(r) / CGFloat(rings)
                var ring = Path()
                ring.addEllipse(in: CGRect(x: c.x - rx, y: c.y - ry, width: rx * 2, height: ry * 2))
                ctx.stroke(ring, with: .color(Color(hex: 0xCEF668).opacity(0.25)), lineWidth: 0.6)
                let count = 8 + r * 4
                for k in 0..<count {
                    n += 1
                    let a = Double(k) / Double(count) * 2 * .pi
                    let p = CGPoint(x: c.x + rx * CGFloat(cos(a)), y: c.y + ry * CGFloat(sin(a)))
                    let on = Double(n) / 200 < progress
                    ctx.fill(Path(ellipseIn: CGRect(x: p.x - 1.6, y: p.y - 1.6, width: 3.2, height: 3.2)),
                             with: .color(on ? Color(hex: 0xE6F7A8) : .white.opacity(0.25)))
                }
            }
        }
    }
}

// MARK: - Your glow-up (GU1, GU1w) with This week / Glow-up / Photos (PT1)

struct GlowUpScreen: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    @State var tab = "Glow-up"
    @State private var askConsent = false

    private var areas: [(String, String, String, String)] {
        app.s.women
        ? [("eye", "Brows", "Sparse at the tails", "Week 1"), ("drop.fill", "Skin", "Some redness, a bit dull", "In Today"),
           ("scissors", "Hair", "Shape and shine", "Week 2"), ("face.smiling", "Puffiness", "Mostly mornings", "Week 1"),
           ("figure.stand", "Posture", "Neck forward a little", "Week 4"), ("tshirt", "Style", "Colours that suit you", "Week 5")]
        : [("eye", "Brows", "Thin and uneven", "Week 1"), ("drop.fill", "Skin", "Redness on the cheeks", "In Today"),
           ("scissors", "Hair", "Grown out, no shape", "Week 2"), ("face.smiling", "Puffiness", "Under the eyes", "Week 1"),
           ("figure.stand", "Posture", "Neck forward a little", "Week 4"), ("mustache", "Beard", "Patchy stubble", "Week 3")]
    }

    var body: some View {
        AuroraScreen {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 6) {
                        if !router.path.isEmpty && router.path.count > 0 {
                            Button { router.back() } label: {
                                Text("PROGRESS").font(.system(size: 12.5, weight: .semibold)).tracking(0.6).foregroundStyle(Palette.text3)
                            }
                        }
                        TitleText(text: "Your glow-up", size: 32)
                    }
                    Spacer()
                    ShareLink(item: "My Looks AI glow-up plan: 6 small changes, about 90 days.") {
                        Image(systemName: "square.and.arrow.up").font(.system(size: 16, weight: .semibold)).foregroundStyle(Palette.text)
                            .frame(width: 44, height: 44)
                            .background(Circle().fill(Palette.isLight ? Color.white : Color.white.opacity(0.07)))
                            .overlay(Circle().strokeBorder(Palette.isLight ? Palette.outline : Color.white.opacity(0.12)))
                    }
                }
                .padding(.horizontal, Metrics.side).padding(.top, 16)
                PillPicker(options: ["This week", "Glow-up", "Photos"], selection: $tab, height: 50)
                    .padding(.horizontal, Metrics.side).padding(.top, 18)
                Group {
                    switch tab {
                    case "Photos": PhotosPane()
                    case "This week": WeekPane()
                    default: glow
                    }
                }
                .id(tab)
                .transition(.opacity.combined(with: .offset(y: 10)))
                .animation(.easeOut(duration: 0.3), value: tab)
            }
        }
        .task {
            // Screenshot runs: map the sample face so the face map shows.
            guard Shot.active, !agent.hasMap, let sample = UIImage(named: "face_front_full") else { return }
            await agent.scan(photo: sample, key: "sample")
        }
    }

    @ObservedObject private var agent = FaceAgent.shared

    /// Rows for "What to work on": from the face map and photo check when there is one, else the samples.
    private var rows: [(String, String, String, String)] {
        let mine = agent.workOn
        guard !mine.isEmpty else { return areas }
        return mine.map { r in
            let week = r.quest.flatMap { q in Catalog.quests.first { $0.id == q } }.map { _ in "In Today" } ?? "Tip"
            return (r.icon, r.title, r.seen, week)
        }
    }

    private var glow: some View {
        VStack(alignment: .leading, spacing: 0) {
            Group {
                if let before = agent.before, let after = agent.preview {
                    BeforeAfter(left: Image(uiImage: before), right: Image(uiImage: after),
                                leftTag: "Now", rightTag: "Week 8",
                                caption: ("Same face. Only the changes that build it.", "\(agent.changes.count) changes · about 8 weeks · no surgery"))
                        .onTapGesture(count: 2) { router.go(.bestVersion) }
                } else if agent.hasMap, let img = agent.mappedImage, let map = agent.map {
                    MeshPhoto(image: img, map: map, focus: map.faceRect.insetBy(dx: -map.faceRect.width * 0.25, dy: -map.faceRect.height * 0.3))
                        .frame(height: 380)
                        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                        .overlay(alignment: .bottomLeading) { previewStatus.padding(16) }
                } else {
                    BeforeAfter(left: Image(app.s.women ? "woman_before" : "man_before"),
                                right: Image(app.s.women ? "woman_best" : "man_best"),
                                caption: ("Same face. Only the changes that build it.", "6 changes · about 90 days · no surgery"))
                        .onTapGesture(count: 2) { router.go(.bestVersion) }
                }
            }
            .padding(.top, 18)
            .stagger(1)
            HStack {
                Text("What to work on").font(.system(size: 21, weight: .bold)).foregroundStyle(Palette.text)
                Spacer()
                Text("\(rows.count) areas").font(.system(size: 15.5)).foregroundStyle(Palette.text3)
            }
            .padding(.top, 26)
            GlassCard {
                VStack(spacing: 0) {
                    ForEach(Array(rows.enumerated()), id: \.offset) { i, a in
                        HStack(spacing: 14) {
                            IconChip(system: a.0, color: Palette.accentText, size: 42)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(a.1).font(.system(size: 17, weight: .semibold)).foregroundStyle(Palette.text)
                                Text(a.2).font(.system(size: 14)).foregroundStyle(Palette.text3).lineLimit(2)
                            }
                            Spacer()
                            Text(a.3).font(.system(size: 13.5, weight: .medium)).foregroundStyle(Palette.text)
                                .padding(.horizontal, 10).frame(height: 28)
                                .background(Capsule().fill(Palette.isLight ? Palette.card2 : Color.white.opacity(0.07)))
                                .overlay(Capsule().strokeBorder(Palette.isLight ? Palette.outline : Color.white.opacity(0.14)))
                        }
                        .padding(.horizontal, 18).frame(minHeight: 70)
                        if i < rows.count - 1 { RowDivider() }
                    }
                }
            }
            .padding(.top, 14)
            FaceMapSection()
            if agent.preview != nil || !agent.hasMap {
                PrimaryButton(title: "See your best version") { router.go(.bestVersion) }.padding(.top, 18)
            } else if agent.canOfferPreview(app) {
                PrimaryButton(title: agent.phase == .uploading ? "Making your preview…" : "Make my glow-up preview") {
                    if agent.settings.consent != true { askConsent = true } else { agent.startPreview(app) }
                }
                .padding(.top, 18)
                .disabled(agent.phase == .uploading)
            }
            GhostButton(title: "Scan again") { router.go(.faceScan) }.padding(.top, 10)
        }
        .padding(.horizontal, Metrics.side)
        .padding(.bottom, 20)
        .alert("Make your glow-up preview?", isPresented: $askConsent) {
            Button("Make my preview") { agent.settings.consent = true; agent.startPreview(app) }
            Button("Not now", role: .cancel) {}
        } message: {
            Text("A square crop of your photo is sent to the Looks AI server and the AI services it uses (Anthropic checks the photo, OpenAI makes the picture). It is used only for your preview and Looks AI doesn't keep it; the preview is saved on this phone. You get one preview.")
        }
    }

    @ViewBuilder private var previewStatus: some View {
        let text: String? = {
            switch agent.phase {
            case .uploading: return "Making your glow-up preview…"
            case .failed(let m), .skipped(let m): return m
            default: return nil
            }
        }()
        if let text {
            HStack(spacing: 8) {
                if agent.phase == .uploading { ProgressView().tint(.white) }
                Text(text).font(.system(size: 14, weight: .medium)).foregroundStyle(.white).lineLimit(3)
            }
            .padding(.horizontal, 12).padding(.vertical, 8)
            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.black.opacity(0.6)))
        }
    }
}

/// "Photos" pane (PT1): Sunday photo due, the front photos, Compare two dates.
struct PhotosPane: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    private var photos: [(String, String, UIImage?)] {
        let mine = app.s.photoDates.enumerated().map { (i, k) in ("Week \(i * 3)", prettyDay(k), PhotoStore.load(k)) }
        if !mine.isEmpty { return mine }
        return [("Week 0", "Day one", nil), ("Week 3", "Sample", nil), ("Week 6", "Sample", nil)]
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            GlassCard {
                HStack(spacing: 14) {
                    IconChip(system: "camera", color: Palette.accentText, size: 50)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Sunday photo is due").font(.system(size: 17, weight: .semibold)).foregroundStyle(Palette.text)
                        Text("Same spot, same light.").font(.system(size: 14)).foregroundStyle(Palette.text3)
                    }
                    Spacer()
                    Button { router.go(.ghostOverlay) } label: {
                        HStack(spacing: 6) { Image(systemName: "camera.fill").font(.system(size: 13)); Text("Take").font(.system(size: 16, weight: .semibold)) }
                            .foregroundStyle(Palette.limeText).padding(.horizontal, 14).frame(height: 40)
                            .background(Capsule().fill(Palette.lime))
                    }
                    .buttonStyle(PressStyle(scale: 0.95))
                }
                .padding(16)
            }
            .padding(.top, 18).stagger(1)
            HStack {
                Text("Front").font(.system(size: 20, weight: .bold)).foregroundStyle(Palette.text)
                Spacer()
                Text("\(photos.count) photos").font(.system(size: 15.5)).foregroundStyle(Palette.text3)
            }
            .padding(.top, 24)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(Array(photos.enumerated()), id: \.offset) { i, p in
                        ZStack(alignment: .bottomLeading) {
                            Group {
                                if let img = p.2 { Image(uiImage: img).resizable().scaledToFill() }
                                else { Image(["pp0", "pp3", "pp6"][min(i, 2)]).resizable().scaledToFill() }
                            }
                            .frame(width: 120, height: 160).clipped()
                            LinearGradient(colors: [.clear, .black.opacity(0.65)], startPoint: .center, endPoint: .bottom)
                            VStack(alignment: .leading, spacing: 0) {
                                Text(p.0).font(.system(size: 14.5, weight: .semibold)).foregroundStyle(.white)
                                Text(p.1).font(.system(size: 12.5)).foregroundStyle(.white.opacity(0.8))
                            }
                            .padding(10)
                        }
                        .frame(width: 120, height: 160)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .strokeBorder(i == photos.count - 1 ? Palette.selBorder : .clear, lineWidth: 2))
                        .stagger(2 + i)
                    }
                }
            }
            .padding(.top, 12)
            GhostButton(title: "Compare two dates") { router.go(.compareDates) }.padding(.top, 18)
            LockNote(text: "Only you can see these. Nothing is posted.").padding(.top, 14)
        }
        .padding(.horizontal, Metrics.side)
    }
}

/// "This week" pane: the week's habits, a link to the report.
struct WeekPane: View {
    @EnvironmentObject var router: Router
    var body: some View {
        VStack(spacing: 14) {
            ReportTiles().padding(.top, 18)
            PrimaryButton(title: "See my weekly report") { router.go(.weeklyReport) }
        }
        .padding(.horizontal, Metrics.side)
    }
}

// MARK: - Your best version (GU3)

struct BestVersionScreen: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    @ObservedObject private var agent = FaceAgent.shared
    @State private var zoom = false
    private var bestImage: Image {
        if let p = agent.preview { return Image(uiImage: p) }
        return Image(app.s.women ? "woman_best" : "man_best")
    }
    private var chips: [(String, String)] {
        if agent.preview != nil, !agent.changes.isEmpty {
            return agent.changes.map { (FaceAgent.changeIcon($0.id), $0.label) }
        }
        return app.s.women
        ? [("scissors", "Soft layers"), ("eye", "Fuller brows"), ("drop", "Clear skin"), ("face.smiling", "Less puffy"), ("sparkles", "Healthy shine")]
        : [("scissors", "Textured crop + fade"), ("eye", "Fuller brows"), ("drop", "Clear skin"), ("face.smiling", "Less puffy"), ("mustache", "Short stubble")]
    }
    var body: some View {
        GeometryReader { g in
            ZStack(alignment: .bottom) {
                Color(hex: 0x05090A).ignoresSafeArea()
                VStack {
                    bestImage.resizable().scaledToFill()
                        .frame(width: g.size.width, height: g.size.height * 0.62 + g.safeAreaInsets.top)
                        .scaleEffect(zoom ? 1 : 1.06)
                        .clipped()
                    Spacer()
                }
                .ignoresSafeArea(edges: .top)
                LinearGradient(colors: [.clear, Color(hex: 0x05090A)], startPoint: UnitPoint(x: 0.5, y: 0.35), endPoint: UnitPoint(x: 0.5, y: 0.6))
                    .ignoresSafeArea()
                VStack(alignment: .leading, spacing: 0) {
                    HStack {
                        CircleButton(icon: .arrowLeft, size: 42) { router.back() }
                        Spacer()
                        ShareLink(item: "Same face, better habits. Looks AI.") {
                            Image(systemName: "square.and.arrow.up").font(.system(size: 15, weight: .semibold)).foregroundStyle(.white)
                                .frame(width: 42, height: 42).background(Circle().fill(Color.black.opacity(0.3)))
                        }
                    }
                    Spacer()
                    Text("YOUR BEST VERSION").font(.system(size: 12.5, weight: .heavy)).foregroundStyle(Color(hex: 0xCEF668))
                        .padding(.horizontal, 10).frame(height: 26).background(Capsule().fill(Color(hex: 0x2B3A12).opacity(0.85)))
                        .stagger(0)
                    Text("\(app.firstName), this is still you.").font(.system(size: 31, weight: .bold)).tracking(-0.8).foregroundStyle(.white)
                        .padding(.top, 12).stagger(1)
                    Text(agent.preview != nil ? "Same face and bones. Your plan's habits, about 8 weeks in." : "Same face and bones. Just the habits from your plan, done for about 90 days.")
                        .font(.system(size: 16.5)).foregroundStyle(Color(hex: 0xABB4B3)).lineSpacing(3).padding(.top, 10).stagger(2)
                    FlowChips(items: chips).padding(.top, 14).stagger(3)
                    HStack(spacing: 7) {
                        Image(systemName: "checkmark.seal.fill").foregroundStyle(Color(hex: 0xCEF668))
                        Text("No surgery, no filters. A preview, not a promise.").font(.system(size: 14)).foregroundStyle(Color(hex: 0xABB4B3))
                    }
                    .padding(.top, 14)
                    HStack(spacing: 12) {
                        Button { Haptic.tap(); router.go(.compareFront) } label: {
                            Text("Compare").font(.lxButton).foregroundStyle(.white).frame(maxWidth: .infinity).frame(height: 58)
                                .background(Capsule().fill(Color.white.opacity(0.08)))
                                .overlay(Capsule().strokeBorder(Color.white.opacity(0.15)))
                        }
                        .buttonStyle(PressStyle())
                        Button { Haptic.tap(); router.go(.yourPlan) } label: {
                            Text("See the plan").font(.lxButton).foregroundStyle(Color(hex: 0x0A1205)).frame(maxWidth: .infinity).frame(height: 58)
                                .background(Capsule().fill(Color(hex: 0xCEF668)))
                        }
                        .buttonStyle(PressStyle())
                    }
                    .padding(.top, 20).padding(.bottom, Metrics.bottomGap)
                }
                .padding(.horizontal, Metrics.side)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear { withAnimation(.easeOut(duration: 5)) { zoom = true } }
    }
}

/// Wrapping row of small outlined chips.
struct FlowChips: View {
    let items: [(String, String)]
    var dark = true
    var body: some View {
        WrapLayout(spacing: 8) {
            ForEach(Array(items.enumerated()), id: \.offset) { _, c in
                HStack(spacing: 6) {
                    Image(systemName: c.0).font(.system(size: 12))
                    Text(c.1).font(.system(size: 14.5, weight: .medium))
                }
                .foregroundStyle(dark ? .white : Palette.text)
                .padding(.horizontal, 12).frame(height: 36)
                .background(Capsule().fill(dark ? Color.white.opacity(0.07) : Palette.card))
                .overlay(Capsule().strokeBorder(dark ? Color.white.opacity(0.15) : Palette.outline))
            }
        }
    }
}

/// Simple flow layout: items left to right, wrapping to the next line.
struct WrapLayout: Layout {
    var spacing: CGFloat = 8
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxW = proposal.width ?? 360
        var x: CGFloat = 0, y: CGFloat = 0, rowH: CGFloat = 0
        for s in subviews {
            let sz = s.sizeThatFits(.unspecified)
            if x + sz.width > maxW && x > 0 { x = 0; y += rowH + spacing; rowH = 0 }
            x += sz.width + spacing
            rowH = max(rowH, sz.height)
        }
        return CGSize(width: maxW, height: y + rowH)
    }
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, rowH: CGFloat = 0
        for s in subviews {
            let sz = s.sizeThatFits(.unspecified)
            if x + sz.width > bounds.maxX && x > bounds.minX { x = bounds.minX; y += rowH + spacing; rowH = 0 }
            s.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(sz))
            x += sz.width + spacing
            rowH = max(rowH, sz.height)
        }
    }
}

// MARK: - Compare, front (GU4)

struct CompareFrontScreen: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    @ObservedObject private var agent = FaceAgent.shared
    private var mine: Bool { agent.preview != nil && agent.before != nil }
    private var changes: [(String, String, String, String)] {
        if mine, !agent.changes.isEmpty {
            return agent.changes.map { c in (FaceAgent.changeIcon(c.id), c.label, Self.how[c.id] ?? "Part of your plan", c.id.hasPrefix("hair") ? "+40 XP" : "+10 XP") }
        }
        return app.s.women
        ? [("scissors", "Soft layers, face-framing", "Hair · one salon visit", "+40 XP"), ("eye", "Brow serum at night", "Brows · 1 min a day", "+10 XP"),
           ("drop", "Retinol 3 nights a week", "Skin · 1 min", "+10 XP"), ("face.smiling", "Less salt after 6 PM", "Puffiness · every day", "+10 XP")]
        : [("scissors", "Textured crop + low fade", "Hair · one barber visit", "+40 XP"), ("eye", "Brush up, trim the strays", "Brows · 2 min, once a week", "+10 XP"),
           ("drop", "Retinol 3 nights a week", "Skin · 1 min", "+10 XP"), ("face.smiling", "Less salt after 6 PM", "Puffiness · every day", "+10 XP"),
           ("mustache", "Keep stubble at 3 mm", "Beard · twice a week", "+10 XP")]
    }
    static let how: [String: String] = [
        "hair": "Hair · one barber or salon visit", "hair-colour": "Hair · one salon visit", "beard-shape": "Beard · trim twice a week",
        "beard-clean": "Shave · every other day", "brows-fuller": "Brows · 2 min, once a week", "brows-tidy": "Brows · 2 min, once a week",
        "skin": "Skin · 2 min, twice a day", "skin-redness": "Skin · gentle cleanser, SPF", "skin-shine": "Skin · light gel moisturiser",
        "skin-blemishes": "Skin · same routine every day", "skin-dry": "Skin · moisturise twice a day", "under-eyes": "Sleep · phone down by 10:30",
        "fitter-lean": "Food and training · every day", "fitter-neck": "Training · neck and upper back, 3 times a week",
        "posture": "Posture · Stand tall and Neck reset", "colour": "Sleep, water and daylight", "tan": "Daylight with SPF, or a gradual tan",
        "makeup": "Makeup · 5 min", "no-makeup": "Nothing to do", "hair-same-colour": "Nothing to do"]

    var body: some View {
        AuroraScreen {
            VStack(alignment: .leading, spacing: 0) {
                NavHeader(title: "Compare", rightSystem: "square.and.arrow.up", onRight: {})
                BeforeAfter(left: mine ? Image(uiImage: agent.before!) : Image(app.s.women ? "woman_before" : "man_before"),
                            right: mine ? Image(uiImage: agent.preview!) : Image(app.s.women ? "woman_best" : "man_best"),
                            leftTag: "Now · \(shortDate("MMM d"))", rightTag: mine ? "Week 8" : "Potential", rightIcon: nil,
                            handle: "drop.fill", height: 476,
                            pins: mine ? [] : [("Hair", 0.72, 0.16), ("Brows", 0.4, 0.34), ("Puffiness", 0.26, 0.46), ("Skin", 0.84, 0.53)])
                    .padding(.horizontal, Metrics.side).padding(.top, 10)
                    .overlay(alignment: .bottom) {
                        HStack(spacing: 6) { Image(systemName: "hand.draw"); Text("Drag to compare") }
                            .font(.system(size: 14)).foregroundStyle(.white.opacity(0.9)).padding(.bottom, 16)
                    }
                HStack {
                    Text("What gets you there").font(.system(size: 21, weight: .bold)).foregroundStyle(Palette.text)
                    Spacer()
                    Text("\(changes.count) changes").font(.system(size: 15.5)).foregroundStyle(Palette.text3)
                }
                .padding(.horizontal, Metrics.side).padding(.top, 26)
                GlassCard {
                    VStack(spacing: 0) {
                        ForEach(Array(changes.enumerated()), id: \.offset) { i, c in
                            HStack(spacing: 14) {
                                IconChip(system: c.0, color: Palette.accentText, size: 42)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(c.1).font(.system(size: 17, weight: .semibold)).foregroundStyle(Palette.text)
                                    Text(c.2).font(.system(size: 14)).foregroundStyle(Palette.text3)
                                }
                                Spacer()
                                XPPill(text: c.3, big: false)
                            }
                            .padding(.horizontal, 18).frame(height: 72)
                            if i < changes.count - 1 { RowDivider() }
                        }
                    }
                }
                .padding(.horizontal, Metrics.side).padding(.top, 14)
            }
        }
    }
}

// MARK: - Compare two dates (PT2)

struct CompareDatesScreen: View {
    @EnvironmentObject var app: AppState
    private var first: Image {
        if let k = app.s.photoDates.first, let i = PhotoStore.load(k) { return Image(uiImage: i) }
        return Image(app.s.women ? "woman_before" : "man_before")
    }
    private var last: Image {
        if app.s.photoDates.count > 1, let k = app.s.photoDates.last, let i = PhotoStore.load(k) { return Image(uiImage: i) }
        return Image(app.s.women ? "woman_best" : "man_best")
    }
    private var a: String { app.s.photoDates.first.map(prettyDay) ?? "Day one" }
    private var b: String { app.s.photoDates.count > 1 ? prettyDay(app.s.photoDates.last ?? "") : "Week 3" }
    static let how: [String: String] = [
        "hair": "Hair · one barber or salon visit", "hair-colour": "Hair · one salon visit", "beard-shape": "Beard · trim twice a week",
        "beard-clean": "Shave · every other day", "brows-fuller": "Brows · 2 min, once a week", "brows-tidy": "Brows · 2 min, once a week",
        "skin": "Skin · 2 min, twice a day", "skin-redness": "Skin · gentle cleanser, SPF", "skin-shine": "Skin · light gel moisturiser",
        "skin-blemishes": "Skin · same routine every day", "skin-dry": "Skin · moisturise twice a day", "under-eyes": "Sleep · phone down by 10:30",
        "fitter-lean": "Food and training · every day", "fitter-neck": "Training · neck and upper back, 3 times a week",
        "posture": "Posture · Stand tall and Neck reset", "colour": "Sleep, water and daylight", "tan": "Daylight with SPF, or a gradual tan",
        "makeup": "Makeup · 5 min", "no-makeup": "Nothing to do", "hair-same-colour": "Nothing to do"]

    var body: some View {
        AuroraScreen {
            VStack(alignment: .leading, spacing: 0) {
                NavHeader(title: "Compare", rightSystem: "square.and.arrow.up", onRight: {})
                HStack(spacing: 10) {
                    datePill("\(a) · Week 0")
                    Image(systemName: "arrow.left.arrow.right").font(.system(size: 14)).foregroundStyle(Palette.text3)
                    datePill("\(b) · Week \(max(1, app.s.photoDates.count - 1) * 3)")
                }
                .frame(maxWidth: .infinity).padding(.top, 10)
                BeforeAfter(left: first, right: last, leftTag: a, rightTag: b, rightIcon: nil, height: 486)
                    .padding(.horizontal, Metrics.side).padding(.top, 14)
                HStack {
                    Text("What changed").font(.system(size: 21, weight: .bold)).foregroundStyle(Palette.text)
                    Spacer()
                    Text("from your photos").font(.system(size: 15.5)).foregroundStyle(Palette.text3)
                }
                .padding(.horizontal, Metrics.side).padding(.top, 26)
                GlassCard {
                    VStack(spacing: 0) {
                        row("eye", "Brows look tidier", "You brushed and trimmed them 3 times")
                        RowDivider()
                        row("drop.fill", "Less redness on the cheeks", "Retinol nights: 8 of 9 done")
                        RowDivider()
                        row("scissors", "Hair is shorter", "Barber visit on week 2")
                    }
                }
                .padding(.horizontal, Metrics.side).padding(.top, 14)
            }
        }
    }
    private func datePill(_ t: String) -> some View {
        HStack(spacing: 7) {
            Image(systemName: "calendar").font(.system(size: 13)).foregroundStyle(Palette.accentText)
            Text(t).font(.system(size: 15, weight: .semibold)).foregroundStyle(Palette.text)
        }
        .padding(.horizontal, 13).frame(height: 40)
        .background(Capsule().fill(Palette.isLight ? Palette.card : Color.white.opacity(0.07)))
        .overlay(Capsule().strokeBorder(Palette.isLight ? Palette.outline : Color.white.opacity(0.12)))
    }
    private func row(_ i: String, _ t: String, _ s: String) -> some View {
        HStack(spacing: 14) {
            IconChip(system: i, color: Palette.accentText, size: 42)
            VStack(alignment: .leading, spacing: 2) {
                Text(t).font(.system(size: 17, weight: .semibold)).foregroundStyle(Palette.text)
                Text(s).font(.system(size: 14)).foregroundStyle(Palette.text3)
            }
            Spacer()
        }
        .padding(.horizontal, 18).frame(height: 70)
    }
}
