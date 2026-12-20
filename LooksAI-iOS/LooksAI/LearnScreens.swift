import SwiftUI
import UIKit

// Design page, area 8 "Learn": Lesson player and Skin, routine by type.

// MARK: - Lesson player (AppLesson)

struct LessonScreen: View {
    let lessonId: String
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    @State private var i = 0
    @State private var t = 0.0
    @State private var liked = false
    @State private var saved = false
    @State private var captions = true
    @State private var timer: Timer?
    private var lesson: Lesson { Lessons.all.first { $0.id == lessonId } ?? Lessons.all[0] }
    private let stepLength = 25.0
    private var nextLesson: Lesson? {
        guard let k = Lessons.all.firstIndex(where: { $0.id == lessonId }) else { return nil }
        return k + 1 < Lessons.all.count ? Lessons.all[k + 1] : nil
    }

    var body: some View {
        let s = lesson.steps[i]
        GeometryReader { g in
            ZStack(alignment: .top) {
                Image(s.2).resizable().scaledToFill()
                    .frame(width: g.size.width, height: g.size.height + g.safeAreaInsets.top + g.safeAreaInsets.bottom).clipped()
                    .scaleEffect(1 + t / stepLength * 0.05)
                    .ignoresSafeArea()
                    .id(i).transition(.opacity)
                LinearGradient(colors: [.black.opacity(0.35), .clear, Color(hex: 0x05090A).opacity(0.92)],
                               startPoint: .top, endPoint: .bottom).ignoresSafeArea()
                VStack(alignment: .leading, spacing: 0) {
                    SegmentBars(count: lesson.steps.count, index: i, progress: t / stepLength)
                    HStack {
                        (Text("Looks AI").bold() + Text(" · Learn")).font(.system(size: 15)).foregroundStyle(.white.opacity(0.85))
                        Spacer()
                        CircleButton(icon: .xmark, size: 42) { timer?.invalidate(); router.back() }
                    }
                    .padding(.top, 10)
                    Spacer()
                    HStack(alignment: .bottom) {
                        VStack(alignment: .leading, spacing: 0) {
                            Text("STEP \(i + 1) OF \(lesson.steps.count)").font(.system(size: 12.5, weight: .heavy)).foregroundStyle(Color(hex: 0x0A1205))
                                .padding(.horizontal, 11).frame(height: 28).background(Capsule().fill(Color(hex: 0xCEF668)))
                            Text(s.0).font(.system(size: 34, weight: .bold)).tracking(-0.9).foregroundStyle(.white).padding(.top, 14)
                                .id("t\(i)").transition(.move(edge: .bottom).combined(with: .opacity))
                            if captions {
                                Text(s.1).font(.system(size: 17)).foregroundStyle(Color(hex: 0xD0D6D5)).lineSpacing(3).padding(.top, 8)
                                    .id("b\(i)").transition(.opacity)
                            }
                            HStack(spacing: 6) {
                                Image(systemName: "timer").font(.system(size: 13))
                                Text("\(Int(stepLength)) sec").font(.system(size: 14, weight: .semibold))
                            }
                            .foregroundStyle(.white).padding(.horizontal, 12).frame(height: 34)
                            .background(Capsule().fill(Color.white.opacity(0.12)))
                            .overlay(Capsule().strokeBorder(Color.white.opacity(0.2)))
                            .padding(.top, 14)
                        }
                        Spacer(minLength: 10)
                        VStack(spacing: 14) {
                            side(liked ? "heart.fill" : "heart") { liked.toggle() }
                            side(saved ? "bookmark.fill" : "bookmark") { saved.toggle() }
                            ShareLink(item: "\(lesson.title), a 2-minute lesson in Looks AI.") {
                                Image(systemName: "square.and.arrow.up").font(.system(size: 17)).foregroundStyle(.white)
                                    .frame(width: 46, height: 46).background(Circle().fill(Color.black.opacity(0.35)))
                                    .overlay(Circle().strokeBorder(Color.white.opacity(0.2)))
                            }
                        }
                        .padding(.bottom, 80)
                    }
                    // Scrubber
                    GeometryReader { b in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color.white.opacity(0.25)).frame(height: 4)
                            Capsule().fill(Color(hex: 0xCEF668)).frame(width: b.size.width * t / stepLength, height: 4)
                            Circle().fill(.white).frame(width: 14, height: 14).offset(x: b.size.width * t / stepLength - 7)
                        }
                        .frame(maxHeight: .infinity)
                        .contentShape(Rectangle())
                        .gesture(DragGesture(minimumDistance: 0).onChanged { v in t = min(stepLength, max(0, v.location.x / b.size.width * stepLength)) })
                    }
                    .frame(height: 20).padding(.top, 22)
                    HStack {
                        Text(String(format: "0:%02d", Int(t))).monospacedDigit()
                        Spacer()
                        Text(String(format: "0:%02d", Int(stepLength)))
                    }
                    .font(.system(size: 13)).foregroundStyle(.white.opacity(0.7))
                    PrimaryButton(title: app.s.lessonsDone.contains(lesson.id) ? "Watched" : "Mark as watched · +10 XP") {
                        Haptic.success(); app.finishLesson(lesson.id); timer?.invalidate(); router.back()
                    }
                    .padding(.top, 16)
                    HStack {
                        Button { Haptic.tap(); withAnimation { captions.toggle() } } label: {
                            HStack(spacing: 6) { Image(systemName: "captions.bubble"); Text(captions ? "Captions on" : "Captions off") }
                        }
                        Spacer()
                        if let n = nextLesson {
                            Button { router.replace(.lesson(n.id)) } label: {
                                HStack(spacing: 4) { Text("Next: \(n.title)").lineLimit(1); Image(systemName: "chevron.right") }
                            }
                        }
                    }
                    .font(.system(size: 14)).foregroundStyle(.white.opacity(0.8)).padding(.top, 12).padding(.bottom, Metrics.bottomGap)
                }
                .padding(.horizontal, Metrics.side)
                .animation(.spring(response: 0.45, dampingFraction: 0.85), value: i)
            }
        }
        .background(Color.black)
        .toolbar(.hidden, for: .navigationBar)
        .onAppear { play() }
        .onDisappear { timer?.invalidate() }
    }

    private func side(_ s: String, _ a: @escaping () -> Void) -> some View {
        Button { Haptic.tap(); withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) { a() } } label: {
            Image(systemName: s).font(.system(size: 17)).foregroundStyle(s.hasSuffix(".fill") ? Color(hex: 0xCEF668) : .white)
                .frame(width: 46, height: 46).background(Circle().fill(Color.black.opacity(0.35)))
                .overlay(Circle().strokeBorder(Color.white.opacity(0.2)))
        }
        .buttonStyle(PressStyle(scale: 0.88))
    }

    private func play() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            t += 0.1
            if t >= stepLength {
                if i < lesson.steps.count - 1 { withAnimation { i += 1 }; t = 0 } else { t = stepLength; timer?.invalidate() }
            }
        }
    }
}

// MARK: - Skin, routine by type (LS1)

struct SkinByTypeScreen: View {
    @EnvironmentObject var app: AppState
    @State private var type = "Combo"
    @State private var saved = false

    private var name: String {
        ["Oily": "Oily", "Dry": "Dry", "Combo": "Combination", "Sensitive": "Sensitive"][type] ?? type
    }
    private var morning: [(String, String, String?)] {
        switch type {
        case "Oily": return [("Gel cleanser", "Lukewarm water", nil), ("Niacinamide serum", "Helps with shine", "Some evidence"), ("Oil-free moisturiser", "A thin layer", nil), ("SPF 30+", "Matte finish", "Good evidence")]
        case "Dry": return [("Cream cleanser", "Or just water", nil), ("Hyaluronic serum", "On damp skin", "Some evidence"), ("Rich moisturiser", "Press it in", nil), ("SPF 30+", "Every day", "Good evidence")]
        case "Sensitive": return [("Water rinse", "Skip cleanser in the morning", nil), ("Fragrance-free moisturiser", "Short ingredient list", nil), ("Mineral SPF 30+", "Zinc or titanium", "Good evidence")]
        default: return [("Gentle cleanser", "Lukewarm water", nil), ("Niacinamide serum", "Optional", "Some evidence"), ("Light moisturiser", "Gel is fine", nil), ("SPF 30+", "Every day", "Good evidence")]
        }
    }
    private var night: [(String, String, String?)] {
        [("Cleanse", "Take the day off", nil), (type == "Sensitive" ? "Moisturiser" : "Retinol, 3 nights", type == "Sensitive" ? "Same as morning" : "Start slow, Mon Wed Fri", type == "Sensitive" ? nil : "Good evidence")]
    }

    var body: some View {
        AuroraScreen {
            VStack(alignment: .leading, spacing: 0) {
                NavHeader(title: "Skin", rightSystem: saved ? "bookmark.fill" : "bookmark", onRight: { saved.toggle() })
                ZStack(alignment: .bottomLeading) {
                    Image("skin_hero").resizable().scaledToFill().frame(height: 250).frame(maxWidth: .infinity).clipped()
                    LinearGradient(colors: [.clear, .black.opacity(0.65)], startPoint: .center, endPoint: .bottom)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Your skin type").font(.system(size: 15)).foregroundStyle(.white.opacity(0.85))
                        Text(name).font(.system(size: 30, weight: .bold)).foregroundStyle(.white)
                            .contentTransition(.opacity)
                    }
                    .padding(18)
                }
                .overlay(alignment: .topLeading) {
                    HStack(spacing: 6) { Image(systemName: "sparkles").font(.system(size: 11)); Text("From your scan").font(.system(size: 13.5, weight: .medium)) }
                        .foregroundStyle(.white).padding(.horizontal, 11).frame(height: 30)
                        .background(Capsule().fill(Color.black.opacity(0.45))).padding(14)
                }
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .padding(.horizontal, Metrics.side).padding(.top, 8).stagger(0)
                PillPicker(options: ["Oily", "Dry", "Combo", "Sensitive"], selection: $type, height: 50)
                    .padding(.horizontal, Metrics.side).padding(.top, 16).stagger(1)
                section("Morning", "\(morning.count) min", morning).stagger(2)
                section("Night", "\(night.count) min", night).stagger(3)
            }
            .animation(.spring(response: 0.4, dampingFraction: 0.85), value: type)
        }
        .onAppear {
            type = ["oily": "Oily", "dry": "Dry", "combo": "Combo", "normal": "Combo"][app.s.skin] ?? "Combo"
        }
    }

    private func section(_ t: String, _ m: String, _ rows: [(String, String, String?)]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(t).font(.system(size: 21, weight: .bold)).foregroundStyle(Palette.text)
                Spacer()
                Text(m).font(.system(size: 15.5)).foregroundStyle(Palette.text3)
            }
            GlassCard {
                VStack(spacing: 0) {
                    ForEach(Array(rows.enumerated()), id: \.offset) { i, r in
                        HStack(alignment: .top, spacing: 14) {
                            Text("\(i + 1)").font(.system(size: 14, weight: .bold)).foregroundStyle(Palette.limeText)
                                .frame(width: 27, height: 27).background(Circle().fill(Palette.lime))
                            VStack(alignment: .leading, spacing: 3) {
                                Text(r.0).font(.system(size: 17, weight: .semibold)).foregroundStyle(Palette.text)
                                Text(r.1).font(.system(size: 14)).foregroundStyle(Palette.text3)
                                if let e = r.2 {
                                    HStack(spacing: 5) { Circle().frame(width: 6, height: 6); Text(e).font(.system(size: 13, weight: .medium)) }
                                        .foregroundStyle(e.hasPrefix("Good") ? Palette.accentText : Palette.teal)
                                        .padding(.horizontal, 10).frame(height: 26)
                                        .background(Capsule().fill((e.hasPrefix("Good") ? Palette.lime : Palette.teal).opacity(0.14)))
                                        .padding(.top, 6)
                                }
                            }
                            Spacer()
                        }
                        .padding(.horizontal, 18).padding(.vertical, 15)
                        if i < rows.count - 1 { RowDivider() }
                    }
                }
            }
            .padding(.top, 12)
        }
        .padding(.horizontal, Metrics.side).padding(.top, 24)
    }
}
