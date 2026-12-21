import SwiftUI

// MARK: 001 Welcome

struct WelcomeView: View {
    @Environment(\.palette) private var p
    let nav: OnbNav
    @State private var float = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: "leaf.fill").foregroundStyle(p.onDeep)
                    .frame(width: 30, height: 30).background(RoundedRectangle(cornerRadius: 9).fill(p.deep))
                Text("Looks AI").font(.inter(18, .bold)).foregroundStyle(p.text)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 10)

            HStack(spacing: 10) {
                PhotoTile(image: "welcome_woman", symbol: "face.smiling", radius: 30)
                    .frame(height: 250)
                    .offset(y: float ? -6 : 6)
                PhotoTile(image: "welcome_man", symbol: "face.smiling", radius: 30)
                    .frame(height: 250)
                    .offset(y: float ? 8 : -8)
            }
            .padding(.top, 22)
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
                        Picker("Birth year", selection: $store.profile.birthYear) {
                            ForEach((1960...(Calendar.current.component(.year, from: Date()) - 12)).reversed(), id: \.self) { Text(String($0)).tag($0) }
                        }
                        .pickerStyle(.menu)
                        .tint(p.text)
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

    private func audienceTile(_ a: Profile.Audience, image: String) -> some View {
        let selected = store.profile.tipsFor == a
        return Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) { store.profile.tipsFor = a }
            Haptics.tap()
        } label: {
            VStack(spacing: 0) {
                PhotoTile(image: image, symbol: "person.fill", radius: 0).frame(height: 110)
                HStack {
                    Text(a.rawValue).font(.inter(14, .semibold)).foregroundStyle(p.text)
                    Spacer()
                    CheckCircle(done: selected, size: 20)
                }
                .padding(10)
            }
            .background(p.card)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(selected ? p.deep : p.cardStroke, lineWidth: selected ? 2 : 1))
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
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Your body.").font(.screenTitle).foregroundStyle(p.text)
                        Text("Height and weight set your food and water targets.").font(.body15).foregroundStyle(p.secondary)
                    }.stagger(0)
                    HStack {
                        Text("Units").font(.row).foregroundStyle(p.text)
                        Spacer()
                        Segmented(options: ["cm · kg", "ft · in"], selection: Binding(
                            get: { metric ? 0 : 1 }, set: { metric = $0 == 0 }))
                            .frame(width: 150)
                    }.stagger(1)
                    MeasureRow(title: "Height", value: $store.profile.heightCm, unit: metric ? "cm" : "in", range: 140...210).stagger(2)
                    MeasureRow(title: "Weight", value: $store.profile.weightKg, unit: metric ? "kg" : "lb", range: 40...150).stagger(3)
                    Text("How active are you?").font(.row).foregroundStyle(p.text)
                    Segmented(options: levels, selection: Binding(
                        get: { levels.firstIndex(of: store.profile.activity) ?? 2 },
                        set: { store.profile.activity = levels[$0] })).stagger(4)
                    Text("You train or walk 3–4 days a week.").font(.small).foregroundStyle(p.secondary)
                }
                .padding(20)
            }
        }
        .safeAreaInset(edge: .bottom) {
            OnbFooter(title: "Continue", link: "Skip for now", note: "General guidance, not medical advice",
                      action: nav.next, linkAction: nav.next)
        }
    }
}

struct Segmented: View {
    @Environment(\.palette) private var p
    let options: [String]
    @Binding var selection: Int
    @Namespace private var ns

    var body: some View {
        HStack(spacing: 4) {
            ForEach(options.indices, id: \.self) { i in
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) { selection = i }
                    Haptics.tap()
                } label: {
                    Text(options[i])
                        .font(.inter(13, .semibold))
                        .foregroundStyle(selection == i ? (p.isDark ? p.onAccent : .white) : p.text)
                        .frame(maxWidth: .infinity).frame(height: 34)
                        .background {
                            if selection == i {
                                Capsule().fill(p.deep).matchedGeometryEffect(id: "seg", in: ns)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(Capsule().fill(p.card))
        .overlay(Capsule().stroke(p.cardStroke, lineWidth: 1))
    }
}

struct MeasureRow: View {
    @Environment(\.palette) private var p
    let title: String
    @Binding var value: Int
    let unit: String
    let range: ClosedRange<Int>

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Text(title).font(.row).foregroundStyle(p.text)
                Spacer()
                Text("\(value)").font(.inter(30, .bold)).foregroundStyle(p.text)
                    .contentTransition(.numericText(value: Double(value)))
                Text(unit).font(.small).foregroundStyle(p.secondary)
                Spacer().frame(width: 12)
                stepper("minus") { if value > range.lowerBound { value -= 1 } }
                stepper("plus") { if value < range.upperBound { value += 1 } }
            }
            Ruler(value: value)
        }
        .animation(.snappy, value: value)
    }

    private func stepper(_ icon: String, _ act: @escaping () -> Void) -> some View {
        Button { act(); Haptics.tap() } label: {
            Image(systemName: icon).font(.system(size: 13, weight: .bold)).foregroundStyle(p.text)
                .frame(width: 32, height: 32).overlay(Circle().stroke(p.cardStroke, lineWidth: 1))
        }.buttonStyle(PressStyle())
    }
}

struct Ruler: View {
    @Environment(\.palette) private var p
    let value: Int
    var body: some View {
        GeometryReader { geo in
            let mid = geo.size.width / 2
            ZStack(alignment: .topLeading) {
                ForEach(-30...30, id: \.self) { i in
                    let v = value + i
                    Rectangle().fill(i == 0 ? p.deep : p.secondary.opacity(0.4))
                        .frame(width: i == 0 ? 2 : 1, height: v % 10 == 0 ? 22 : (v % 5 == 0 ? 16 : 10))
                        .offset(x: mid + CGFloat(i) * 8)
                    if v % 10 == 0 && i != 0 {
                        Text("\(v)").font(.inter(10)).foregroundStyle(p.secondary)
                            .offset(x: mid + CGFloat(i) * 8 - 9, y: 26)
                    }
                }
            }
        }
        .frame(height: 40)
        .clipped()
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
        ("Confidence", "Take up space", "bubble.left.fill"),
        ("Water", "2 litres, easy", "drop.fill")
    ]

    var body: some View {
        VStack(spacing: 0) {
            OnbHeader(nav: nav, index: 2)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    Eyebrow(text: "Step 3 of 7").stagger(0)
                    Text("What do you want to work on?").font(.screenTitle).foregroundStyle(p.text).stagger(1)
                    Text("Pick any. We start with 3 small wins and add more as they stick.")
                        .font(.body15).foregroundStyle(p.secondary).stagger(2)
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible())], spacing: 10) {
                        ForEach(Array(tiles.enumerated()), id: \.offset) { i, t in
                            goalTile(t.0, t.1, t.2).stagger(3 + i)
                        }
                    }
                    Card(padding: 4) {
                        VStack(spacing: 0) {
                            ForEach(rows, id: \.0) { r in
                                Button { toggle(r.0) } label: {
                                    HStack(spacing: 12) {
                                        Image(systemName: r.2).foregroundStyle(p.accentText).frame(width: 24)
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

    private func goalTile(_ title: String, _ sub: String, _ img: String) -> some View {
        let on = store.profile.goals.contains(title)
        return Button { toggle(title) } label: {
            ZStack(alignment: .bottomLeading) {
                PhotoTile(image: img, symbol: "sparkles", radius: 20)
                LinearGradient(colors: [.clear, .black.opacity(0.7)], startPoint: .center, endPoint: .bottom)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.inter(16, .bold)).foregroundStyle(.white)
                    Text(sub).font(.inter(11)).foregroundStyle(.white.opacity(0.85))
                }.padding(12)
                VStack { HStack { Spacer(); CheckCircle(done: on, size: 24) }; Spacer() }.padding(10)
            }
            .frame(height: 130)
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(on ? p.accent : .clear, lineWidth: 3))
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
        ("Neck & posture", "Stand taller"), ("Under the eyes", "Look less tired")
    ]
    private let pins: [(String, CGFloat, CGFloat)] = [
        ("Hair", 0.30, 0.16), ("Brows", 0.78, 0.30), ("Skin", 0.22, 0.46),
        ("Jaw", 0.78, 0.58), ("Posture", 0.24, 0.80), ("Eyes", 0.82, 0.88)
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
                        ZStack {
                            PhotoTile(image: "areas_man", symbol: "person.crop.square", radius: 26)
                            ForEach(pins, id: \.0) { pin in
                                Text(pin.0).font(.inter(11, .semibold))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 8).frame(height: 24)
                                    .background(Capsule().fill(p.deep.opacity(p.isDark ? 0.4 : 0.85)))
                                    .scaleEffect(pulse ? 1.04 : 0.98)
                                    .position(x: geo.size.width * pin.1, y: geo.size.height * pin.2)
                            }
                        }
                    }
                    .frame(height: 230)
                    .stagger(2)
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible())], spacing: 8) {
                        ForEach(Array(areas.enumerated()), id: \.offset) { i, a in
                            let on = store.profile.looksAreas.contains(a.0)
                            Button {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                    if on { store.profile.looksAreas.remove(a.0) }
                                    else if store.profile.looksAreas.count < 4 { store.profile.looksAreas.insert(a.0) }
                                }
                                Haptics.tap()
                            } label: {
                                HStack(alignment: .top, spacing: 8) {
                                    CheckCircle(done: on, size: 20)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(a.0).font(.inter(14, .semibold)).foregroundStyle(p.text)
                                        Text(a.1).font(.inter(11)).foregroundStyle(p.secondary)
                                    }
                                    Spacer(minLength: 0)
                                }
                                .padding(10)
                                .background(RoundedRectangle(cornerRadius: 14).fill(on ? p.chip : p.card))
                                .overlay(RoundedRectangle(cornerRadius: 14).stroke(on ? p.accent : p.cardStroke, lineWidth: 1))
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
        .onAppear { withAnimation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true)) { pulse = true } }
    }
}

// MARK: 006 What will you train?

struct TrainView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    let nav: OnbNav
    private let groups: [(String, String)] = [
        ("Chest", "Push-ups"), ("Shoulders", "Wider frame"), ("Arms", "Biceps, triceps"), ("Back", "Posture"),
        ("Core", "Abs, obliques"), ("Legs & glutes", "Balance"), ("Neck", "Stability"), ("Mobility", "Hips, ankles")
    ]

    var body: some View {
        VStack(spacing: 0) {
            OnbHeader(nav: nav, index: 4)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 14) {
                    Text("What will you train?").font(.screenTitle).foregroundStyle(p.text).stagger(0)
                    Text("Tap a muscle group to add short workouts.").font(.body15).foregroundStyle(p.secondary).stagger(1)
                    BodyFigure(selected: store.profile.trainGroups).frame(height: 170).stagger(2)
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 4), spacing: 6) {
                        ForEach(groups, id: \.0) { g in
                            let on = store.profile.trainGroups.contains(g.0)
                            Button {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    if on { store.profile.trainGroups.remove(g.0) } else { store.profile.trainGroups.insert(g.0) }
                                }
                                Haptics.tap()
                            } label: {
                                VStack(spacing: 2) {
                                    Text(g.0).font(.inter(12, .semibold)).foregroundStyle(p.text).lineLimit(1).minimumScaleFactor(0.7)
                                    Text(g.1).font(.inter(9)).foregroundStyle(p.secondary).lineLimit(1)
                                }
                                .frame(maxWidth: .infinity).padding(.vertical, 8)
                                .background(RoundedRectangle(cornerRadius: 10).fill(on ? p.chip : p.card))
                                .overlay(RoundedRectangle(cornerRadius: 10).stroke(on ? p.accent : p.cardStroke, lineWidth: 1))
                            }.buttonStyle(PressStyle())
                        }
                    }.stagger(3)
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

/// Simple front and back body outline whose muscle areas light up.
struct BodyFigure: View {
    @Environment(\.palette) private var p
    let selected: Set<String>
    var body: some View {
        HStack(spacing: 40) {
            figure(front: true)
            figure(front: false)
        }
        .frame(maxWidth: .infinity)
    }

    private func on(_ g: String) -> Color { selected.contains(g) ? p.accent : p.track }

    private func figure(front: Bool) -> some View {
        VStack(spacing: 3) {
            Circle().fill(p.track).frame(width: 26, height: 26)
            RoundedRectangle(cornerRadius: 4).fill(on("Neck")).frame(width: 14, height: 8)
            HStack(spacing: 3) {
                Capsule().fill(on("Arms")).frame(width: 12, height: 60)
                VStack(spacing: 3) {
                    HStack(spacing: 3) {
                        RoundedRectangle(cornerRadius: 6).fill(on("Shoulders")).frame(width: 18, height: 14)
                        RoundedRectangle(cornerRadius: 6).fill(on("Shoulders")).frame(width: 18, height: 14)
                    }
                    RoundedRectangle(cornerRadius: 8).fill(on(front ? "Chest" : "Back")).frame(width: 40, height: 22)
                    RoundedRectangle(cornerRadius: 8).fill(on("Core")).frame(width: 34, height: 24)
                }
                Capsule().fill(on("Arms")).frame(width: 12, height: 60)
            }
            HStack(spacing: 4) {
                Capsule().fill(on("Legs & glutes")).frame(width: 16, height: 58)
                Capsule().fill(on("Legs & glutes")).frame(width: 16, height: 58)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: selected)
    }
}

// MARK: 007 Your first week

struct FirstWeekView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    let nav: OnbNav

    private var items: [(String, String, String)] {
        [("Sleep and water", "Lights out by 11 · 2 litres a day", "moon.fill"),
         ("Skin", "Cleanse, SPF, moisturise · 2 min", "drop.fill"),
         ("Food", "3 simple meals, protein first", "fork.knife"),
         ("Posture", "Chin tuck and wall angels · 1 min", "figure.stand"),
         ("Train", "\(store.profile.trainDays) short sessions · \(store.profile.trainWhere)", "dumbbell.fill"),
         ("Check-in", "Sunday front photo", "camera.fill")]
    }

    var body: some View {
        VStack(spacing: 0) {
            OnbHeader(nav: nav, index: 5)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Here's your first week").font(.screenTitle).foregroundStyle(p.text).stagger(0)
                    Text("Built from your answers. You can change any of it.").font(.body15).foregroundStyle(p.secondary).stagger(1)
                    Card {
                        HStack {
                            Ring(progress: 0.0, size: 44, line: 6)
                            VStack(alignment: .leading) {
                                Text("First goal").font(.small).foregroundStyle(p.secondary)
                                Text("Sleep and skin, 7 days").font(.row).foregroundStyle(p.text)
                            }
                            Spacer()
                            Pill(text: "9 quests a day")
                        }
                    }.stagger(2)
                    ForEach(Array(items.enumerated()), id: \.offset) { i, it in
                        Card(padding: 12) { RowItem(icon: it.2, title: it.0, sub: it.1, chevron: false) }.stagger(3 + i)
                    }
                }
                .padding(20)
            }
        }
        .safeAreaInset(edge: .bottom) {
            OnbFooter(title: "Looks right", link: "Change something", action: nav.next, linkAction: nav.back)
        }
    }
}
