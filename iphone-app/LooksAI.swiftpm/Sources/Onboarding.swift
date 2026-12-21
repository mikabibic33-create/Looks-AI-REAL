import SwiftUI

// MARK: 001 Welcome

struct WelcomeView: View {
    @Environment(\.palette) private var p
    let nav: OnbNav
    @State private var float = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            GlowWordmark(height: 38)
            .frame(maxWidth: .infinity)
            .padding(.top, 10)

            // Figma: unequal tops, big opposite corners (top-left on her, bottom-right on him).
            HStack(alignment: .top, spacing: 8) {
                PhotoTile(image: "welcome_woman", symbol: "face.smiling",
                          corners: RectangleCornerRadii(topLeading: 96, bottomLeading: 24, bottomTrailing: 24, topTrailing: 24))
                    .frame(height: 300)
                    .offset(y: float ? -4 : 4)
                PhotoTile(image: "welcome_man", symbol: "face.smiling",
                          corners: RectangleCornerRadii(topLeading: 24, bottomLeading: 24, bottomTrailing: 96, topTrailing: 24))
                    .frame(height: 300)
                    .padding(.top, 16)
                    .offset(y: float ? 5 : -5)
            }
            .padding(.top, 16)
            .stagger(0)

            Spacer(minLength: 20)
            Pill(text: "NO FACE SCORES. EVER.").stagger(1)
            Text("Small habits.\nA real glow-up.")
                .font(.inter(38, .bold)).foregroundStyle(p.text)
                .padding(.top, 12).stagger(2)
            Text("Sleep, skin, food, posture and confidence. A few minutes a day, planned around your week.")
                .font(.body15).foregroundStyle(p.secondary).padding(.top, 8).stagger(3)
            Spacer(minLength: 20)
        }
        .padding(.horizontal, 20)
        .safeAreaInset(edge: .bottom) {
            OnbFooter(title: "Get started", style: .lime, note: "No account needed. Saved on this phone only.", action: nav.next)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 3.2).repeatForever(autoreverses: true)) { float = true }
        }
    }
}

// MARK: 002 About you

struct AboutYouView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    let nav: OnbNav

    var body: some View {
        @Bindable var store = store
        VStack(alignment: .leading, spacing: 0) {
            OnbHeader(nav: nav, index: 0)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("A little about you.").font(.screenTitle).foregroundStyle(p.text)
                        Text("You can change these details in Settings.").font(.body15).foregroundStyle(p.secondary)
                    }.stagger(0)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("First name").font(.small).foregroundStyle(p.secondary)
                        HStack {
                            TextField("Your name", text: $store.profile.name)
                                .font(.inter(18, .medium)).foregroundStyle(p.text)
                            Image(systemName: "pencil").foregroundStyle(p.secondary)
                        }
                        HairLine()
                    }.stagger(1)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Birth year").font(.small).foregroundStyle(p.secondary)
                        Menu {
                            Picker("Birth year", selection: $store.profile.birthYear) {
                                ForEach((1960...(Calendar.current.component(.year, from: Date()) - 12)).reversed(), id: \.self) { Text(String($0)).tag($0) }
                            }
                        } label: {
                            HStack {
                                Text(String(store.profile.birthYear)).font(.inter(18, .medium)).foregroundStyle(p.text)
                                    .contentTransition(.numericText())
                                Spacer()
                                Image(systemName: "chevron.down").font(.system(size: 13, weight: .semibold)).foregroundStyle(p.secondary)
                            }
                            .contentShape(Rectangle())
                        }
                        .onChange(of: store.profile.birthYear) { _, y in
                            store.profile.teenMode = (Calendar.current.component(.year, from: Date()) - y) < 18
                        }
                        HairLine()
                    }.stagger(2)

                    Text("Show me tips for").font(.row).foregroundStyle(p.text).stagger(3)
                    HStack(spacing: 12) {
                        audienceTile(.men, image: "tips_men")
                        audienceTile(.women, image: "tips_women")
                    }.stagger(4)
                    Text("This changes the lessons, photos and portion sizes.")
                        .font(.small).foregroundStyle(p.secondary)
                }
                .padding(20)
            }
        }
        .safeAreaInset(edge: .bottom) {
            OnbFooter(title: "Continue", note: "Saved on this phone only", action: nav.next)
        }
    }

    static let tileCorners = RectangleCornerRadii(topLeading: 3, bottomLeading: 3, bottomTrailing: 3, topTrailing: 28)

    private func audienceTile(_ a: Profile.Audience, image: String) -> some View {
        let selected = store.profile.tipsFor == a
        return Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) { store.profile.tipsFor = a }
            Haptics.tap()
        } label: {
            VStack(spacing: 0) {
                PhotoTile(image: image, symbol: "person.fill", radius: 0).frame(height: 100)
                HStack {
                    Text(a.label).font(.inter(14, .semibold)).foregroundStyle(selected && !p.isDark ? p.deep : p.text)
                    Spacer()
                    CheckCircle(done: selected, size: 20)
                }
                .padding(10)
                .background(selected ? p.chip : .clear)
            }
            .background(p.card)
            .clipShape(UnevenRoundedRectangle(cornerRadii: Self.tileCorners, style: .continuous))
            .overlay(UnevenRoundedRectangle(cornerRadii: Self.tileCorners, style: .continuous)
                .strokeBorder(selected ? (p.isDark ? p.accent : p.deep) : p.cardStroke, lineWidth: selected ? 1.5 : 1))
            .scaleEffect(selected ? 1.0 : 0.97)
        }
        .buttonStyle(PressStyle())
    }
}

// MARK: 003 Your body

struct YourBodyView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    let nav: OnbNav
    @State private var metric = true
    private let levels = ["Low", "Some", "Active", "Very"]

    var body: some View {
        @Bindable var store = store
        VStack(spacing: 0) {
            OnbHeader(nav: nav, index: 1)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Your body.").font(.screenTitle).foregroundStyle(p.text)
                        Text("Height and weight set your food and water targets.").font(.body15).foregroundStyle(p.secondary)
                    }.stagger(0)
                    HStack {
                        Text("Units").font(.row).foregroundStyle(p.text)
                        Spacer()
                        Segmented(options: ["cm · kg", "ft · lb"], selection: Binding(
                            get: { metric ? 0 : 1 }, set: { metric = $0 == 0 }), compact: true)
                            .frame(width: 140)
                    }.stagger(1)
                    HairLine()
                    if metric {
                        MeasureRow(title: "Height", value: $store.profile.heightCm, unit: "cm", range: 140...215, labelEvery: 10)
                            .stagger(2)
                        MeasureRow(title: "Weight", value: $store.profile.weightKg, unit: "kg", range: 40...160, labelEvery: 10)
                            .stagger(3)
                    } else {
                        MeasureRow(title: "Height", value: Binding(
                            get: { Int((Double(store.profile.heightCm) / 2.54).rounded()) },
                            set: { store.profile.heightCm = Int((Double($0) * 2.54).rounded()) }),
                                   unit: "", range: 55...85, labelEvery: 12,
                                   display: { "\($0 / 12)′\($0 % 12)″" }, tickLabel: { "\($0 / 12) ft" })
                        MeasureRow(title: "Weight", value: Binding(
                            get: { Int((Double(store.profile.weightKg) * 2.20462).rounded()) },
                            set: { store.profile.weightKg = Int((Double($0) / 2.20462).rounded()) }),
                                   unit: "lb", range: 88...350, labelEvery: 10)
                    }
                    HairLine()
                    Text("How active are you?").font(.row).foregroundStyle(p.text)
                    Segmented(options: levels, selection: Binding(
                        get: { levels.firstIndex(of: store.profile.activity) ?? 2 },
                        set: { store.profile.activity = levels[$0] })).stagger(4)
                    Text(activityNote).font(.small).foregroundStyle(p.secondary)
                        .contentTransition(.opacity)
                }
                .padding(20)
                .animation(.snappy, value: metric)
            }
        }
        .safeAreaInset(edge: .bottom) {
            OnbFooter(title: "Continue", link: "Skip for now", note: "General guidance, not medical advice",
                      action: nav.next, linkAction: nav.next)
        }
    }

    private var activityNote: String {
        switch store.profile.activity {
        case "Low": return "You mostly sit during the day."
        case "Some": return "You train or walk 1–2 days a week."
        case "Very": return "You train or walk 5+ days a week."
        default: return "You train or walk 3–4 days a week."
        }
    }
}

struct Segmented: View {
    @Environment(\.palette) private var p
    let options: [String]
    @Binding var selection: Int
    var compact = false
    /// The older capsule look, used outside onboarding.
    var pill = false
    @Namespace private var ns

    var body: some View {
        HStack(spacing: 4) {
            ForEach(options.indices, id: \.self) { i in
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) { selection = i }
                    Haptics.tap()
                } label: {
                    Text(options[i])
                        .font(.inter(compact ? 12 : 13, .semibold))
                        .foregroundStyle(selection == i ? (pill || p.isDark ? p.onAccent : .white) : (pill ? p.text : p.secondary))
                        .frame(maxWidth: .infinity).frame(height: compact ? 28 : 34)
                        .background {
                            if selection == i {
                                RoundedRectangle(cornerRadius: pill ? 17 : (compact ? 7 : 9), style: .continuous)
                                    .fill(pill ? p.accent : (p.isDark ? p.accent : p.deep))
                                    .matchedGeometryEffect(id: "seg", in: ns)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(pill ? 4 : 3)
        .background(RoundedRectangle(cornerRadius: pill ? 21 : (compact ? 9 : 11), style: .continuous)
            .fill(pill ? p.card : (p.isDark ? p.card : p.track.opacity(0.7))))
        .overlay(RoundedRectangle(cornerRadius: pill ? 21 : (compact ? 9 : 11), style: .continuous)
            .stroke(pill ? p.cardStroke : .clear, lineWidth: 1))
    }
}

/// Height or weight: the big number, minus and plus, and a ruler you drag.
struct MeasureRow: View {
    @Environment(\.palette) private var p
    let title: String
    @Binding var value: Int
    let unit: String
    let range: ClosedRange<Int>
    var labelEvery = 10
    var display: (Int) -> String = { "\($0)" }
    var tickLabel: (Int) -> String = { "\($0)" }

    var body: some View {
        VStack(spacing: 8) {
            HStack(alignment: .center) {
                Text(title).font(.row).foregroundStyle(p.text).frame(width: 64, alignment: .leading)
                Spacer()
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(display(value)).font(.inter(30, .bold)).foregroundStyle(p.text)
                        .monospacedDigit()
                        .contentTransition(.numericText(value: Double(value)))
                    if !unit.isEmpty { Text(unit).font(.inter(12, .medium)).foregroundStyle(p.secondary) }
                }
                Spacer()
                HStack(spacing: 8) {
                    stepper("minus") { if value > range.lowerBound { value -= 1 } }
                    stepper("plus") { if value < range.upperBound { value += 1 } }
                }
            }
            ScrollRuler(value: $value, range: range, labelEvery: labelEvery, label: tickLabel)
        }
        .animation(.snappy, value: value)
    }

    private func stepper(_ icon: String, _ act: @escaping () -> Void) -> some View {
        Button { act(); Haptics.tick() } label: {
            Image(systemName: icon).font(.system(size: 12, weight: .bold)).foregroundStyle(p.text)
                .frame(width: 30, height: 30).overlay(Circle().stroke(p.cardStroke, lineWidth: 1.2))
                .contentShape(Circle())
        }.buttonStyle(PressStyle())
    }
}

/// A ruler that scrolls sideways and snaps to each mark; the centre mark is the value.
struct ScrollRuler: View {
    @Environment(\.palette) private var p
    @Binding var value: Int
    let range: ClosedRange<Int>
    var labelEvery = 10
    var label: (Int) -> String = { "\($0)" }
    @State private var pos: Int?
    private let gap: CGFloat = 9

    var body: some View {
        GeometryReader { geo in
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 0) {
                    ForEach(Array(range), id: \.self) { v in
                        let major = v % labelEvery == 0
                        let mid = !major && labelEvery % 2 == 0 && v % (labelEvery / 2) == 0
                        VStack(spacing: 5) {
                            Rectangle().fill(major ? p.text.opacity(0.55) : p.secondary.opacity(0.45))
                                .frame(width: 1, height: major ? 16 : (mid ? 11 : 7))
                            Text(major ? label(v) : " ")
                                .font(.inter(10, v == value ? .bold : .regular))
                                .foregroundStyle(v == value ? p.text : p.secondary)
                                .fixedSize()
                        }
                        .frame(width: gap, height: 40, alignment: .top)
                        .id(v)
                    }
                }
                .scrollTargetLayout()
            }
            .contentMargins(.horizontal, max(0, geo.size.width / 2 - gap / 2), for: .scrollContent)
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: $pos, anchor: .center)
            .overlay(alignment: .top) {
                VStack(spacing: 0) {
                    Circle().fill(Color(hex: 0xF07D5A)).frame(width: 6, height: 6)
                    Rectangle().fill(p.isDark ? p.accent : p.deep).frame(width: 2, height: 18)
                }
                .offset(y: -5)
                .allowsHitTesting(false)
            }
            .mask(LinearGradient(colors: [.clear, .black, .black, .clear], startPoint: .leading, endPoint: .trailing))
        }
        .frame(height: 42)
        .onAppear { pos = value }
        .onChange(of: pos) { _, n in
            if let n, n != value { value = n; Haptics.tick() }
        }
        .onChange(of: value) { _, n in
            if pos != n { withAnimation(.snappy) { pos = n } }
        }
    }
}

// MARK: 004 Goals

struct GoalsView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    let nav: OnbNav

    private let tiles: [(String, String, String)] = [
        ("Sleep", "Rested, less puffy", "goal_sleep"),
        ("Skin", "Clear, calm skin", "goal_skin"),
        ("Food", "Energy that lasts", "goal_food")
    ]
    private let rows: [(String, String, String)] = [
        ("Posture", "Neck and shoulders", "figure.stand"),
        ("Confidence", "Take up space", "bubble.left"),
        ("Water", "2 litres, easy", "drop")
    ]

    var body: some View {
        VStack(spacing: 0) {
            EditorialHeader(nav: nav, current: 2, total: 7)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    Eyebrow(text: "Step 3 of 7").stagger(0)
                    Text("What do you want to work on?").font(.screenTitle).foregroundStyle(p.text).stagger(1)
                    Text("Pick any. We start with 3 small wins and add more as they stick.")
                        .font(.body15).foregroundStyle(p.secondary).stagger(2)
                    // Bento, as in Figma: Sleep tall on the left, Skin and Food stacked on the right.
                    GeometryReader { geo in
                        let left = (geo.size.width - 12) * 156 / 341
                        HStack(spacing: 12) {
                            goalTile(tiles[0].0, tiles[0].1, tiles[0].2, height: 242).frame(width: left).stagger(3)
                            VStack(spacing: 12) {
                                goalTile(tiles[1].0, tiles[1].1, tiles[1].2, height: 116).stagger(4)
                                goalTile(tiles[2].0, tiles[2].1, tiles[2].2, height: 114).stagger(5)
                            }
                        }
                    }
                    .frame(height: 242)
                    Card(padding: 4) {
                        VStack(spacing: 0) {
                            ForEach(rows, id: \.0) { r in
                                Button { toggle(r.0) } label: {
                                    HStack(spacing: 12) {
                                        Image(systemName: r.2).font(.system(size: 15)).foregroundStyle(p.secondary).frame(width: 24)
                                        Text(r.0).font(.row).foregroundStyle(p.text)
                                        Spacer()
                                        Text(r.1).font(.small).foregroundStyle(p.secondary)
                                        CheckCircle(done: store.profile.goals.contains(r.0), size: 22)
                                    }
                                    .padding(12)
                                }.buttonStyle(.plain)
                            }
                        }
                    }.stagger(7)
                }
                .padding(20)
            }
        }
        .safeAreaInset(edge: .bottom) {
            OnbFooter(title: "Continue · \(store.profile.goals.count) picked", style: .lime, action: nav.next)
        }
    }

    private func toggle(_ g: String) {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
            if store.profile.goals.contains(g) { store.profile.goals.remove(g) } else { store.profile.goals.insert(g) }
        }
        Haptics.tap()
    }

    private func goalTile(_ title: String, _ sub: String, _ img: String, height: CGFloat) -> some View {
        let on = store.profile.goals.contains(title)
        return Button { toggle(title) } label: {
            ZStack(alignment: .bottomLeading) {
                PhotoTile(image: img, symbol: "sparkles", radius: 20)
                LinearGradient(stops: [.init(color: .clear, location: 0.28), .init(color: Color(hex: 0x08110B).opacity(0.8), location: 1)],
                               startPoint: .top, endPoint: .bottom)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.inter(18, .bold)).foregroundStyle(.white)
                    Text(sub).font(.inter(13)).foregroundStyle(.white.opacity(0.9))
                }.padding(.leading, 14).padding(.bottom, 14)
                VStack { HStack { Spacer(); CheckCircle(done: on, size: 24) }; Spacer() }.padding(12)
            }
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(on ? Color(hex: 0x91C72A) : .clear, lineWidth: 3))
            .scaleEffect(on ? 1 : 0.97)
        }
        .buttonStyle(PressStyle())
    }
}

// MARK: 005 Looks areas

struct LooksAreasView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    let nav: OnbNav
    private let areas: [(String, String)] = [
        ("Jaw & face", "More definition"), ("Skin", "Clear, even skin"),
        ("Hair", "A cut that suits you"), ("Brows & beard", "Clean lines"),
        ("Neck & posture", "Stand taller")
    ]
    /// Label, the area it picks, label position and the point on the face it marks.
    private let pins: [(String, String, CGPoint, CGPoint)] = [
        ("Hair", "Hair", CGPoint(x: 0.17, y: 0.13), CGPoint(x: 0.42, y: 0.11)),
        ("Brows", "Brows & beard", CGPoint(x: 0.85, y: 0.35), CGPoint(x: 0.61, y: 0.44)),
        ("Skin", "Skin", CGPoint(x: 0.15, y: 0.58), CGPoint(x: 0.37, y: 0.66)),
        ("Jaw", "Jaw & face", CGPoint(x: 0.15, y: 0.80), CGPoint(x: 0.34, y: 0.84)),
        ("Posture", "Neck & posture", CGPoint(x: 0.84, y: 0.91), CGPoint(x: 0.56, y: 0.97))
    ]
    @State private var pulse = false

    var body: some View {
        VStack(spacing: 0) {
            OnbHeader(nav: nav, index: 3)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Refine your look.").font(.screenTitle).foregroundStyle(p.text).stagger(0)
                    Text("Pick up to four areas. Tap the photo or choose below.")
                        .font(.body15).foregroundStyle(p.secondary).stagger(1)
                    GeometryReader { geo in
                        let w = geo.size.width, h = geo.size.height
                        ZStack {
                            PhotoTile(image: "face_after", symbol: "person.crop.square",
                                      corners: RectangleCornerRadii(topLeading: 3, bottomLeading: 50, bottomTrailing: 3, topTrailing: 50))
                            ForEach(pins, id: \.0) { pin in
                                let on = store.profile.looksAreas.contains(pin.1)
                                Path { line in
                                    line.move(to: CGPoint(x: w * pin.2.x, y: h * pin.2.y))
                                    line.addLine(to: CGPoint(x: w * pin.3.x, y: h * pin.3.y))
                                }
                                .stroke(Color.white.opacity(0.75), lineWidth: 1)
                                Circle().fill(on ? p.accent : .white)
                                    .frame(width: 8, height: 8)
                                    .overlay(Circle().stroke(Color.white.opacity(0.5), lineWidth: 3).scaleEffect(pulse ? 2.2 : 1).opacity(pulse ? 0 : 1))
                                    .position(x: w * pin.3.x, y: h * pin.3.y)
                                Button { toggle(pin.1) } label: {
                                    Text(pin.0).font(.inter(11, .semibold))
                                        .foregroundStyle(on ? .white : Color(hex: 0x1B2418))
                                        .padding(.horizontal, 9).frame(height: 24)
                                        .background(RoundedRectangle(cornerRadius: 7, style: .continuous).fill(on ? p.deep : .white))
                                        .scaleEffect(on ? 1.04 : 1)
                                }
                                .buttonStyle(PressStyle())
                                .position(x: w * pin.2.x, y: h * pin.2.y)
                            }
                        }
                    }
                    .frame(height: 262)
                    .stagger(2)
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible())], spacing: 8) {
                        ForEach(Array(areas.enumerated()), id: \.offset) { i, a in
                            let on = store.profile.looksAreas.contains(a.0)
                            Button { toggle(a.0) } label: {
                                HStack(alignment: .top, spacing: 8) {
                                    CheckCircle(done: on, size: 20)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(a.0).font(.inter(14, .semibold)).foregroundStyle(p.text)
                                        Text(a.1).font(.inter(11)).foregroundStyle(p.secondary)
                                    }
                                    Spacer(minLength: 0)
                                }
                                .padding(10)
                                .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(on ? p.chip : p.card))
                                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(on ? (p.isDark ? p.accent : p.deep.opacity(0.6)) : p.cardStroke, lineWidth: 1))
                            }
                            .buttonStyle(PressStyle())
                            .stagger(3 + i)
                        }
                    }
                }
                .padding(20)
            }
        }
        .safeAreaInset(edge: .bottom) {
            OnbFooter(title: "Continue · \(store.profile.looksAreas.count) of 4 picked", action: nav.next)
        }
        .onAppear { withAnimation(.easeOut(duration: 1.6).repeatForever(autoreverses: false)) { pulse = true } }
    }

    private func toggle(_ a: String) {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
            if store.profile.looksAreas.contains(a) { store.profile.looksAreas.remove(a) }
            else if store.profile.looksAreas.count < 4 { store.profile.looksAreas.insert(a) }
        }
        Haptics.tap()
    }
}

// MARK: 006 What will you train?

struct TrainView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    let nav: OnbNav
    private let groups: [(String, String)] = [
        ("Chest", "Push-ups"), ("Shoulders", "Wider frame"), ("Arms", "Biceps, triceps"), ("Back", "Posture"),
        ("Core", "Abs, sides"), ("Legs & glutes", "Balance"), ("Neck", "Stability"), ("Mobility", "Hips, delts")
    ]

    private func toggle(_ g: String) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            if store.profile.trainGroups.contains(g) { store.profile.trainGroups.remove(g) } else { store.profile.trainGroups.insert(g) }
        }
        Haptics.tick()
    }

    private func chip(_ g: (String, String)) -> some View {
        let on = store.profile.trainGroups.contains(g.0)
        return Button { toggle(g.0) } label: {
            VStack(spacing: 1) {
                Text(g.0).font(.inter(12, .semibold)).foregroundStyle(on && !p.isDark ? p.deep : p.text)
                    .lineLimit(1).minimumScaleFactor(0.75)
                Text(g.1).font(.inter(10.5)).foregroundStyle(p.secondary).lineLimit(1).minimumScaleFactor(0.75)
            }
            .frame(maxWidth: .infinity).frame(height: 43)
            .background(RoundedRectangle(cornerRadius: 7, style: .continuous).fill(on ? p.chip : p.card))
            .overlay(RoundedRectangle(cornerRadius: 7, style: .continuous)
                .strokeBorder(on ? (p.isDark ? p.accent : p.deep) : p.cardStroke, lineWidth: on ? 1.5 : 1))
            .overlay(alignment: .topTrailing) {
                if on {
                    Image(systemName: "checkmark").font(.system(size: 7, weight: .heavy)).foregroundStyle(p.onDeep)
                        .frame(width: 14, height: 14)
                        .background(Circle().fill(p.isDark ? p.accent : p.deep))
                        .offset(x: 2, y: -5)
                        .transition(.scale(scale: 0.78).combined(with: .opacity))
                }
            }
        }
        .buttonStyle(PressStyle())
    }

    var body: some View {
        VStack(spacing: 0) {
            OnbHeader(nav: nav, index: 4)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 14) {
                    Text("What will you train?").font(.screenTitle).foregroundStyle(p.text).stagger(0)
                    Text("Tap a muscle group to add short workouts.").font(.body15).foregroundStyle(p.secondary).stagger(1)
                    BodyFigure(selected: store.profile.trainGroups, onTap: toggle)
                        .frame(height: 214).padding(.vertical, 2).stagger(2)
                    // Two rows of four with Figma's column widths (69, 95, 88, 78).
                    GeometryReader { geo in
                        let widths: [CGFloat] = [69, 95, 88, 78].map { ($0 / 330) * (geo.size.width - 15) }
                        VStack(spacing: 5) {
                            ForEach(0..<2, id: \.self) { row in
                                HStack(spacing: 5) {
                                    ForEach(0..<4, id: \.self) { col in
                                        chip(groups[row * 4 + col]).frame(width: widths[col])
                                    }
                                }
                            }
                        }
                    }
                    .frame(height: 91)
                    .stagger(3)
                    HairLine().padding(.vertical, 2)
                    Text("Where do you train?").font(.row).foregroundStyle(p.text)
                    Segmented(options: ["Gym", "Home", "Not yet"], selection: Binding(
                        get: { ["Gym", "Home", "Not yet"].firstIndex(of: store.profile.trainWhere) ?? 0 },
                        set: { store.profile.trainWhere = ["Gym", "Home", "Not yet"][$0] }))
                    Text("Days a week").font(.row).foregroundStyle(p.text)
                    Segmented(options: ["2", "3", "4", "5"], selection: Binding(
                        get: { max(0, store.profile.trainDays - 2) }, set: { store.profile.trainDays = $0 + 2 }))
                }
                .padding(20)
            }
        }
        .safeAreaInset(edge: .bottom) {
            OnbFooter(title: "Continue · \(store.profile.trainGroups.count) picked", link: "Skip training for now",
                      action: nav.next, linkAction: nav.next)
        }
    }
}

// MARK: 007 Your first week

struct FirstWeekView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    let nav: OnbNav
    @State private var shown = 0

    private typealias Section = (title: String, rows: [(String, String)])

    /// What each pick adds to the first week, in the order of the Figma frame.
    private var sections: [Section] {
        let prof = store.profile
        var out: [Section] = []
        let areaRows: [String: [(String, String)]] = [
            "Jaw & face": [("Chin tucks", "2 min a day"), ("Less salt after 6 PM", "Every day"), ("Gua sha", "3 min, 3 days")],
            "Skin": [("Morning: cleanse, SPF", "2 min"), ("Night: gentle moisturiser", "1 min")],
            "Hair": [("Barber: ask for a cut that suits your face", "Week 2"), ("Styling lesson", "4 min")],
            "Brows & beard": [("Tidy brows, no dye", "Week 1"), ("Beard line-up", "5 min, Sundays")],
            "Neck & posture": [("Wall angels", "1 min a day"), ("Posture check", "30 sec at your desk")],
            "Under the eyes": [("Cold spoon or cool rinse", "1 min, mornings"), ("Lights out by 11", "Every night")]
        ]
        for a in ["Jaw & face", "Skin", "Hair", "Brows & beard", "Neck & posture", "Under the eyes"] where prof.looksAreas.contains(a) {
            out.append((a == "Jaw & face" ? "Jaw and face" : a, areaRows[a] ?? []))
        }
        let muscles = ["Chest", "Shoulders", "Back", "Neck", "Arms", "Core", "Legs & glutes", "Mobility"].filter { prof.trainGroups.contains($0) }
        if !muscles.isEmpty && prof.trainWhere != "Not yet" {
            let days = trainDayNames(prof.trainDays)
            var rows: [(String, String)] = []
            let upper = muscles.filter { ["Chest", "Shoulders", "Back", "Arms"].contains($0) }
            let lower = muscles.filter { ["Core", "Legs & glutes"].contains($0) }
            if !upper.isEmpty { rows.append(("Upper body A", "\(days[0]) · 40 min")) }
            if !upper.isEmpty && days.count > 1 { rows.append(("Upper body B", "\(days[1]) · 40 min")) }
            if !lower.isEmpty { rows.append(("Legs and core", "\(days[min(days.count - 1, 1)]) · 35 min")) }
            if muscles.contains("Neck") { rows.append(("Neck & posture", "\(days.last ?? "Fri") · 15 min")) }
            if muscles.contains("Mobility") { rows.append(("Hips and ankles", "Daily · 5 min")) }
            out.append((muscles.prefix(4).map { $0.lowercased() }.joined(separator: ", ").capitalizedFirst, rows))
        }
        return out
    }

    private func trainDayNames(_ n: Int) -> [String] {
        switch n {
        case 2: return ["Mon", "Thu"]
        case 4: return ["Mon", "Tue", "Thu", "Fri"]
        case 5: return ["Mon", "Tue", "Wed", "Thu", "Fri"]
        default: return ["Mon", "Wed", "Fri"]
        }
    }

    private var goalsLine: String {
        let g = ["Sleep", "Skin", "Food", "Posture", "Confidence", "Water"].filter { store.profile.goals.contains($0) }
        if g.isEmpty { return "Pick any time" }
        let low = g.map { $0.lowercased() }
        if low.count == 1 { return low[0].capitalizedFirst }
        return (low.dropLast().joined(separator: ", ") + " & " + low.last!).capitalizedFirst
    }

    var body: some View {
        VStack(spacing: 0) {
            OnbHeader(nav: nav, index: 5)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Here’s your first week").font(.screenTitle).foregroundStyle(p.text).stagger(0)
                    Text("Every quest comes from something you picked. Change anything later.")
                        .font(.body15).foregroundStyle(p.secondary).stagger(1)
                    HStack(spacing: 12) {
                        GlowGlyph(alone: true).fill(p.isDark ? p.accent : p.deep).frame(width: 22, height: 23)
                        VStack(alignment: .leading, spacing: 1) {
                            Text("Your goals").font(.inter(12, .semibold)).foregroundStyle(p.isDark ? p.text : p.deep)
                            Text(goalsLine).font(.inter(10.5)).foregroundStyle(p.secondary).lineLimit(1)
                        }
                        Spacer(minLength: 6)
                        Rectangle().fill(p.cardStroke).frame(width: 1, height: 30)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(store.profile.trainWhere == "Not yet" ? "No gym yet" : "\(store.profile.trainDays) \(store.profile.trainWhere == "Home" ? "home" : "gym") days")
                                .font(.inter(12, .semibold)).foregroundStyle(p.isDark ? p.text : p.deep)
                            Text(trainDayNames(store.profile.trainDays).joined(separator: ", "))
                                .font(.inter(10.5)).foregroundStyle(p.secondary)
                        }
                    }
                    .padding(.horizontal, 14).frame(height: 68)
                    .background(UnevenRoundedRectangle(cornerRadii: RectangleCornerRadii(topLeading: 3, bottomLeading: 3, bottomTrailing: 3, topTrailing: 24), style: .continuous).fill(p.chip))
                    .stagger(2)

                    VStack(spacing: 0) {
                        ForEach(Array(sections.enumerated()), id: \.offset) { i, sec in
                            VStack(alignment: .leading, spacing: 6) {
                                HStack(spacing: 10) {
                                    Text(String(format: "%02d", i + 1)).font(.inter(10, .semibold)).foregroundStyle(p.accentText)
                                    Text(sec.title).font(.inter(17, .semibold)).foregroundStyle(p.isDark ? p.text : p.deep)
                                    Spacer()
                                    Image(systemName: "checkmark").font(.system(size: 12, weight: .semibold))
                                        .foregroundStyle(p.isDark ? p.accent : p.deep)
                                        .scaleEffect(shown > i ? 1 : 0.2).opacity(shown > i ? 1 : 0)
                                }
                                ForEach(sec.rows, id: \.0) { r in
                                    HStack {
                                        Text(r.0).font(.inter(14, .medium)).foregroundStyle(p.text)
                                        Spacer()
                                        Text(r.1).font(.inter(13)).foregroundStyle(p.secondary)
                                    }
                                    .padding(.leading, 24)
                                }
                            }
                            .padding(.vertical, 11)
                            .opacity(shown > i ? 1 : 0.35)
                            .offset(y: shown > i ? 0 : 8)
                            if i < sections.count - 1 { HairLine() }
                        }
                    }
                    .stagger(3)
                }
                .padding(20)
            }
        }
        .safeAreaInset(edge: .bottom) {
            OnbFooter(title: "Looks right", link: "Change my picks", action: nav.next, linkAction: { nav.jump(.goals) })
        }
        .task {
            shown = 0
            for i in 1...max(1, sections.count) {
                try? await Task.sleep(nanoseconds: 260_000_000)
                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) { shown = i }
                Haptics.tick()
            }
        }
    }
}

extension String {
    var capitalizedFirst: String { self.prefix(1).uppercased() + String(self.dropFirst()) }
}


/// Figma's editorial header (goals screen): round back button and lime dots.
struct EditorialHeader: View {
    @Environment(\.palette) private var p
    let nav: OnbNav
    let current: Int
    var total = 7

    var body: some View {
        ZStack {
            HStack(spacing: 6) {
                ForEach(0..<total, id: \.self) { i in
                    Capsule().fill(i <= current ? (p.isDark ? p.accent : Color(hex: 0x9ED634)) : p.track)
                        .frame(width: i == current ? 22 : 8, height: 8)
                }
            }
            .animation(.spring(response: 0.4, dampingFraction: 0.75), value: current)
            HStack {
                Button(action: nav.back) {
                    Image(systemName: "chevron.left").font(.system(size: 15, weight: .semibold)).foregroundStyle(p.text)
                        .frame(width: 40, height: 40).background(Circle().fill(p.isDark ? p.card : .white))
                        .shadow(color: .black.opacity(p.isDark ? 0 : 0.06), radius: 6, y: 2)
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(PressStyle())
                Spacer()
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 6)
    }
}
