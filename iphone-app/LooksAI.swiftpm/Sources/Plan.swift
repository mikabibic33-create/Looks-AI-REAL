import SwiftUI
import UserNotifications

// MARK: - Dates used across the plan screens

enum PlanDates {
    static let cal = Calendar.current
    static var start: Date { cal.startOfDay(for: Date()) }
    static func day(_ offset: Int) -> Date { cal.date(byAdding: .day, value: offset, to: start) ?? start }
    static func short(_ d: Date) -> String { d.formatted(.dateTime.month(.abbreviated).day()) }
    static func weekday(_ d: Date) -> String { String(d.formatted(.dateTime.weekday(.abbreviated)).prefix(2)) }
    static func weekdayLong(_ d: Date) -> String { d.formatted(.dateTime.weekday(.wide)) }
    static func dayNum(_ d: Date) -> String { d.formatted(.dateTime.day()) }
    /// "Dec 13–19"
    static func range(_ a: Date, _ b: Date) -> String {
        let sameMonth = cal.component(.month, from: a) == cal.component(.month, from: b)
        return sameMonth ? "\(short(a))–\(dayNum(b))" : "\(short(a)) – \(short(b))"
    }
    /// Gym days: Mon, Wed and Fri by default.
    static func gymText(_ days: Int) -> String {
        switch days {
        case ..<3: return "Mon & Thu"
        case 3: return "Mon, Wed & Fri"
        case 4: return "Mon, Tue, Thu & Fri"
        default: return "Mon to Fri"
        }
    }

    static func isGymDay(_ d: Date, days: Int) -> Bool {
        let wd = cal.component(.weekday, from: d) // 1 = Sunday
        switch days {
        case ..<3: return wd == 2 || wd == 5
        case 3: return wd == 2 || wd == 4 || wd == 6
        case 4: return [2, 3, 5, 6].contains(wd)
        default: return [2, 3, 4, 5, 6].contains(wd)
        }
    }
}

/// Small three-dash header used on the three plan screens ("01 / 03").
struct PlanHeader: View {
    @Environment(\.palette) private var p
    let nav: OnbNav
    let index: Int
    var body: some View {
        HStack {
            Button(action: nav.back) {
                Image(systemName: "chevron.left").font(.system(size: 17, weight: .semibold)).foregroundStyle(p.text)
            }
            Spacer()
            HStack(spacing: 4) {
                ForEach(0..<3, id: \.self) { i in
                    Capsule().fill(i <= index ? p.deep : p.track).frame(width: 18, height: 4)
                }
            }
            .animation(.spring(response: 0.4, dampingFraction: 0.8), value: index)
            Spacer()
            HStack(spacing: 0) {
                Text(String(format: "%02d", index + 1)).foregroundStyle(p.accentText)
                Text(" / 03").foregroundStyle(p.secondary)
            }
            .font(.inter(11, .semibold))
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }
}

// MARK: 029-032 Zoom-out moment

/// One continuous shot: your face (week 0 against the 8-week preview), then the camera pulls back
/// through a wall of other people's transformations until you are one face in thousands.
struct ZoomOutView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    let nav: OnbNav
    @State private var split: CGFloat = 0.5
    @State private var zoom: CGFloat = 1        // 1 = your face fills the screen
    @State private var stage = 0                // 0 face, 1 grid, 2 crowd, 3 "You're next"
    @State private var tagPop = false

    private let cols = 25
    private let rows = 25

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let tile = w / 5
            ZStack {
                p.background.ignoresSafeArea()

                // The wall of faces. The middle tile is the user.
                crowd(tile: tile)
                    .scaleEffect(zoom, anchor: .center)
                    .frame(width: w, height: geo.size.height)
                    .clipped()
                    .blur(radius: stage == 3 ? 14 : 0)
                    .opacity(stage == 3 ? 0.55 : 1)

                // Stage 0: the split face fills the screen
                if stage == 0 {
                    splitFace(size: geo.size)
                        .transition(.opacity)
                }

                if stage == 3 {
                    nextCard
                        .transition(.scale(scale: 0.9).combined(with: .opacity))
                }

                VStack {
                    Spacer()
                    if stage == 0 {
                        HStack {
                            Text("Week 0").font(.inter(11, .semibold)).foregroundStyle(Color(hex: 0x111111))
                                .padding(.horizontal, 12).frame(height: 26).background(Capsule().fill(.white))
                            Spacer()
                            Text("8-week preview").font(.inter(11, .semibold)).foregroundStyle(Color(hex: 0x1B2418))
                                .padding(.horizontal, 12).frame(height: 26).background(Capsule().fill(Color(hex: 0xC8EE7A)))
                        }
                        .padding(.horizontal, 40)
                    } else {
                        Text("Example transformations").font(.inter(11, .semibold)).foregroundStyle(Color(hex: 0x111111))
                            .padding(.horizontal, 14).frame(height: 28).background(Capsule().fill(.white))
                    }
                }
                .padding(.bottom, 40)
            }
        }
        .ignoresSafeArea()
        .onAppear(perform: run)
    }

    private func splitFace(size: CGSize) -> some View {
        ZStack(alignment: .leading) {
            FacePhoto(radius: 0, after: true)
            FacePhoto(radius: 0)
                .mask(alignment: .leading) { Rectangle().frame(width: size.width * split) }
            Rectangle().fill(.white.opacity(0.8)).frame(width: 1.5).offset(x: size.width * split)
        }
        .frame(width: size.width, height: size.height)
        .clipped()
    }

    private func crowd(tile: CGFloat) -> some View {
        VStack(spacing: 1) {
            ForEach(0..<rows, id: \.self) { r in
                HStack(spacing: 1) {
                    ForEach(0..<cols, id: \.self) { c in
                        let me = r == rows / 2 && c == cols / 2
                        ZStack(alignment: .bottom) {
                            if me {
                                FacePhoto(radius: 0)
                            } else {
                                CrowdFace(seed: r * cols + c)
                            }
                            if me && stage >= 1 {
                                Text("You").font(.inter(9, .bold)).foregroundStyle(Color(hex: 0x1B2418))
                                    .padding(.horizontal, 8).frame(height: 18)
                                    .background(Capsule().fill(Color(hex: 0xC8EE7A)))
                                    .scaleEffect(tagPop ? 1 : 0.2)
                                    .offset(y: 9)
                            }
                        }
                        .frame(width: tile, height: tile * 1.4)
                        .overlay {
                            if me && stage >= 1 {
                                Rectangle().stroke(Color(hex: 0xC8EE7A), lineWidth: 2)
                                    .shadow(color: Color(hex: 0xC8EE7A), radius: 10)
                            }
                        }
                        .zIndex(me ? 1 : 0)
                    }
                }
            }
        }
        .fixedSize()
    }

    private var nextCard: some View {
        VStack(spacing: 22) {
            GloHead(size: 58)
            Text("You’re next,\n\(store.profile.name).")
                .font(.inter(34, .bold)).multilineTextAlignment(.center).foregroundStyle(p.text)
            PrimaryButton(title: "See my plan", style: .lime) { nav.next() }
                .padding(.horizontal, 20)
        }
    }

    private func run() {
        // Drag-free version of the split: the divider eases across once.
        withAnimation(.easeInOut(duration: 1.4)) { split = 0.62 }
        withAnimation(.easeInOut(duration: 0.9).delay(1.4)) { split = 0.5 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.6) {
            zoom = 5                       // the grid starts zoomed so your tile fills the screen
            withAnimation(.easeOut(duration: 0.35)) { stage = 1 }
            withAnimation(.easeInOut(duration: 1.6)) { zoom = 1 }
            withAnimation(.spring(response: 0.4, dampingFraction: 0.55).delay(1.4)) { tagPop = true }
            Haptics.tap()
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
            withAnimation(.easeInOut(duration: 2.2)) { zoom = 0.22; stage = 2 }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 7.8) {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.85)) { stage = 3 }
            Haptics.success()
        }
    }
}

/// A face in the crowd. Uses bundled crowd photos when they exist, else a soft tinted silhouette.
struct CrowdFace: View {
    let seed: Int
    var body: some View {
        // Real people from the app's own photos, mixed so neighbours differ.
        let faces = ["tips_women", "face_after", "welcome_woman", "player_skin", "goal_skin", "win_posture",
                     "lesson_hair", "tip_light_good", "upnext_skin", "tip_face_good", "lesson_brows", "future_self",
                     "tip_light_bad", "player_stand", "lesson_acne", "welcome_man", "tips_men"]
        let name = faces[(seed * 7 + seed / 25 * 3) % faces.count]
        if let ui = UIImage(named: name, in: .module, with: nil) {
            Color.clear.overlay { Image(uiImage: ui).resizable().scaledToFill() }.clipped()
        } else {
            let tones: [UInt32] = [0x8D5A3B, 0xC68B63, 0xE2B48F, 0x6B4429, 0xF1CBA8, 0xA86F4C, 0x4E3020, 0xD9A27C]
            let bgs: [UInt32] = [0xDDE5D8, 0xCAD4CC, 0xE8E2D6, 0xD3DCE3, 0xE4DCD8]
            ZStack {
                Color(hex: bgs[seed % bgs.count])
                Image(systemName: "person.fill")
                    .resizable().scaledToFit().padding(6).offset(y: 6)
                    .foregroundStyle(Color(hex: tones[(seed * 7) % tones.count]))
            }
        }
    }
}

/// The Looks AI head with a sparkle, as on the zoom-out and plan screens.
struct GloHead: View {
    @Environment(\.palette) private var p
    var size: CGFloat = 56
    @State private var twinkle = false
    var body: some View {
        ZStack(alignment: .topTrailing) {
            Image(systemName: "person.fill")
                .resizable().scaledToFit()
                .frame(width: size, height: size)
                .foregroundStyle(p.deep)
            Image(systemName: "sparkle")
                .font(.system(size: size * 0.38, weight: .bold))
                .foregroundStyle(p.deep)
                .scaleEffect(twinkle ? 1.15 : 0.85)
                .rotationEffect(.degrees(twinkle ? 20 : 0))
                .offset(x: size * 0.18, y: -size * 0.12)
        }
        .onAppear { withAnimation(.easeInOut(duration: 1.3).repeatForever(autoreverses: true)) { twinkle = true } }
    }
}

// MARK: 033 Building your plan

struct BuildingPlanView: View {
    @Environment(\.palette) private var p
    let nav: OnbNav
    @State private var progress = 0.0
    @State private var shown = 0
    @State private var left = false
    @State private var done = 0
    private let rows: [(String, String, String)] = [
        ("moon", "Sleep", "Wind down at 10:30 pm"),
        ("drop", "Skin", "2 minutes, twice a day"),
        ("fork.knife", "Food", "3 simple meals"),
        ("figure.stand", "Posture", "1-minute resets")
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            PlanHeader(nav: nav, index: 0)
            VStack(alignment: .leading, spacing: 6) {
                Text("Building your plan").font(.screenTitle).foregroundStyle(p.text)
                Text("Fitting your plan around work,\ngym and bedtime.").font(.body15).foregroundStyle(p.secondary)
            }
            .padding(.horizontal, 20).padding(.top, 22)

            ZStack {
                Circle().fill(p.chip).frame(width: 150, height: 150)
                Circle().stroke(p.track, lineWidth: 6).frame(width: 176, height: 176)
                Circle().trim(from: 0, to: Double(shown) / 100)
                    .stroke(p.deep, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .frame(width: 176, height: 176)
                Circle().fill(p.accent).frame(width: 12, height: 12)
                    .overlay(Circle().stroke(p.deep, lineWidth: 2))
                    .offset(y: -88)
                    .rotationEffect(.degrees(360 * Double(shown) / 100))
                VStack(spacing: 6) {
                    GloHead(size: 46)
                    Text("\(shown)%").font(.inter(20, .bold)).foregroundStyle(p.text)
                        .contentTransition(.numericText(value: Double(shown)))
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 26)

            Text(shown < 100 ? "Reading your answers..." : "All set")
                .font(.inter(14, .semibold)).foregroundStyle(p.accentText)
                .frame(maxWidth: .infinity).padding(.top, 14)
                .contentTransition(.opacity)

            VStack(spacing: 0) {
                ForEach(rows.indices, id: \.self) { i in
                    HStack(spacing: 12) {
                        Image(systemName: rows[i].0).font(.system(size: 14)).foregroundStyle(p.text).frame(width: 18)
                        Text(rows[i].1).font(.inter(14, .semibold)).foregroundStyle(p.text).frame(width: 62, alignment: .leading)
                        Text(rows[i].2).font(.small).foregroundStyle(p.secondary)
                        Spacer()
                        if i < done {
                            CheckCircle(done: true, size: 20)
                        } else if i == done {
                            ProgressView().controlSize(.small).tint(p.deep)
                        } else {
                            Circle().stroke(p.cardStroke, lineWidth: 1.5).frame(width: 18, height: 18)
                        }
                    }
                    .padding(.vertical, 12)
                    if i < rows.count - 1 { HairLine() }
                }
            }
            .padding(.horizontal, 20).padding(.top, 20)

            Spacer()
            HStack(spacing: 6) { Image(systemName: "lock").font(.system(size: 11)); Text("Your photo stays on this phone.").font(.inter(12)) }
                .foregroundStyle(p.secondary).frame(maxWidth: .infinity).padding(.bottom, 20)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 4.2)) { progress = 1 }
            Task { @MainActor in
                // The number climbs with the ring, easing in and out like it.
                for step in 1...100 {
                    let x = Double(step) / 100
                    let eased = x < 0.5 ? 2 * x * x : 1 - pow(-2 * x + 2, 2) / 2
                    try? await Task.sleep(nanoseconds: UInt64(4.2 / 100 * 1_000_000_000))
                    withAnimation(.snappy(duration: 0.12)) { shown = Int((eased * 100).rounded()) }
                }
                shown = 100
                try? await Task.sleep(nanoseconds: 600_000_000)
                if !left { nav.next() }
            }
            for i in 1...4 {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0 * Double(i)) {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) { done = i }
                    Haptics.tap()
                }
            }
        }
        .onDisappear { left = true }
    }
}

// MARK: 034 Your plan is ready

struct PlanReadyView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    let nav: OnbNav

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            PlanHeader(nav: nav, index: 1)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("\(store.profile.name), your plan\nis ready.").font(.screenTitle).foregroundStyle(p.text)
                        Text("Three habits to start your first week.").font(.body15).foregroundStyle(p.secondary)
                    }.stagger(0)

                    HabitTile(image: "habit_sleep", symbol: "bed.double", title: "Sleep", sub: "Lights out by 11", wide: true)
                        .stagger(1)
                    HStack(spacing: 8) {
                        HabitTile(image: "habit_skin", symbol: "drop", title: "Skin", sub: "2 minutes, twice a day")
                        HabitTile(image: "habit_food", symbol: "fork.knife", title: "Food", sub: "Easy protein breakfasts")
                    }.stagger(2)

                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Your first week").font(.inter(15, .semibold)).foregroundStyle(p.text)
                            Spacer()
                            Text(PlanDates.range(PlanDates.day(0), PlanDates.day(6))).font(.small).foregroundStyle(p.secondary)
                        }
                        WeekStrip(selected: 0, gymDays: store.profile.trainDays)
                        HairLine()
                        HStack {
                            Text("9 quests a day").font(.inter(13, .semibold)).foregroundStyle(p.text)
                            Spacer()
                            Image(systemName: "dumbbell").font(.system(size: 12)).foregroundStyle(p.text)
                            Text(gymText).font(.inter(13, .semibold)).foregroundStyle(p.text)
                        }
                    }.stagger(3)
                }
                .padding(.horizontal, 20).padding(.top, 20).padding(.bottom, 20)
            }
            PrimaryButton(title: "Start my plan", style: .deep, action: nav.next)
                .padding(.horizontal, 20).padding(.bottom, 12)
        }
    }

    private var gymText: String {
        PlanDates.gymText(store.profile.trainDays)
    }
}

struct HabitTile: View {
    @Environment(\.palette) private var p
    let image: String
    let symbol: String
    let title: String
    let sub: String
    var wide = false
    @State private var ticked = false

    var body: some View {
        Group {
            if wide {
                HStack(spacing: 0) {
                    PhotoTile(image: image, symbol: symbol, radius: 0).frame(width: 150, height: 120).clipped()
                    VStack(alignment: .leading, spacing: 4) {
                        Text(title).font(.inter(15, .semibold)).foregroundStyle(p.text)
                        Text(sub).font(.small).foregroundStyle(p.secondary)
                    }
                    .padding(14)
                    Spacer()
                    CheckCircle(done: ticked, size: 22).padding(.trailing, 14)
                }
            } else {
                VStack(alignment: .leading, spacing: 0) {
                    ZStack(alignment: .topTrailing) {
                        PhotoTile(image: image, symbol: symbol, radius: 0).frame(height: 84).clipped()
                        CheckCircle(done: ticked, size: 20).padding(8)
                    }
                    VStack(alignment: .leading, spacing: 3) {
                        Text(title).font(.inter(14, .semibold)).foregroundStyle(p.text)
                        Text(sub).font(.inter(11)).foregroundStyle(p.secondary)
                    }
                    .padding(10)
                }
            }
        }
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(p.chip))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .onAppear {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.6).delay(0.5 + Double.random(in: 0...0.4))) { ticked = true }
        }
    }
}

/// Seven days from today with the training days marked.
struct WeekStrip: View {
    @Environment(\.palette) private var p
    @State var selected: Int
    var gymDays: Int
    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<7, id: \.self) { i in
                let d = PlanDates.day(i)
                let on = i == selected
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) { selected = i }
                    Haptics.tap()
                } label: {
                    VStack(spacing: 4) {
                        Text(PlanDates.weekday(d)).font(.inter(10, .semibold))
                        Text(PlanDates.dayNum(d)).font(.inter(15, .bold))
                        if PlanDates.isGymDay(d, days: gymDays) {
                            Image(systemName: "dumbbell.fill").font(.system(size: 8))
                        } else {
                            Circle().frame(width: 3, height: 3)
                        }
                    }
                    .foregroundStyle(on ? p.onDeep : p.text)
                    .frame(maxWidth: .infinity).padding(.vertical, 8)
                    .background {
                        if on {
                            RoundedRectangle(cornerRadius: 10, style: .continuous).fill(p.deep)
                                .matchedGeometryEffect(id: "sel", in: ns)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }
    @Namespace private var ns
}

// MARK: 035 Your first 3 wins

struct FirstWinsView: View {
    @Environment(\.palette) private var p
    let nav: OnbNav
    @State private var done: Set<Int> = []
    private let wins: [(String, String, String, String, String)] = [
        ("win_skin", "drop", "Skin · 2 min", "Cleanse & apply SPF", "Protect your skin from the sun."),
        ("win_food", "fork.knife", "Food · 5 min", "Prep overnight oats", "Breakfast is ready by morning."),
        ("win_sleep", "moon", "Sleep · 1 min", "Lights out by 11", "Wind down before bed.")
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            PlanHeader(nav: nav, index: 2)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 12) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Your first 3 wins").font(.screenTitle).foregroundStyle(p.text)
                        Text("Tap the circle when you finish a quest.").font(.body15).foregroundStyle(p.secondary)
                    }.padding(.bottom, 8)
                    HStack {
                        Eyebrow(text: "Day one")
                        Spacer()
                        Text("\(done.count) of 3 complete").font(.inter(12, .semibold)).foregroundStyle(p.text)
                            .contentTransition(.numericText(value: Double(done.count)))
                    }
                    ForEach(wins.indices, id: \.self) { i in
                        let w = wins[i]
                        Button {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) {
                                if done.contains(i) { done.remove(i) } else { done.insert(i); Haptics.success() }
                            }
                        } label: {
                            HStack(spacing: 0) {
                                PhotoTile(image: w.0, symbol: w.1, radius: 0).frame(width: 96, height: 92).clipped()
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(w.2.uppercased()).font(.inter(10, .bold)).foregroundStyle(p.accentText)
                                    Text(w.3).font(.inter(15, .semibold)).foregroundStyle(p.text)
                                        .strikethrough(done.contains(i), color: p.secondary)
                                    Text(w.4).font(.inter(11)).foregroundStyle(p.secondary)
                                }
                                .padding(.horizontal, 12)
                                Spacer()
                                CheckCircle(done: done.contains(i), size: 22).padding(.trailing, 12)
                            }
                            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(p.chip))
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .scaleEffect(done.contains(i) ? 0.98 : 1)
                        }
                        .buttonStyle(.plain)
                        .stagger(i + 1)
                    }
                    HStack(spacing: 12) {
                        Image(systemName: "calendar").foregroundStyle(p.text)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Your full 6-week plan is ready").font(.inter(14, .semibold)).foregroundStyle(p.text)
                            Text("Meals, lessons and daily routines").font(.inter(11)).foregroundStyle(p.secondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(p.secondary)
                    }
                    .padding(.vertical, 14)
                    .overlay(alignment: .top) { HairLine() }
                    .overlay(alignment: .bottom) { HairLine() }
                    .padding(.top, 6)
                }
                .padding(.horizontal, 20).padding(.top, 20)
            }
            VStack(spacing: 10) {
                Text("Free · No card needed").font(.inter(12)).foregroundStyle(p.secondary)
                PrimaryButton(title: "Start my first win", style: .deep, action: nav.next)
            }
            .padding(.horizontal, 20).padding(.bottom, 12)
        }
    }
}

// MARK: First quest: the glass of water (brought back from the first signup)

struct FirstQuestView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    let nav: OnbNav
    @State private var level: Double = 0
    @State private var drunk = false
    @State private var xpFloat = false

    var body: some View {
        VStack(spacing: 0) {
            OnbHeader(nav: nav, index: 2, total: 3).padding(.horizontal, -20)
            Spacer()
            Text("Your first quest · free").font(.inter(13, .semibold)).foregroundStyle(p.accentText)
            Text("Drink a glass of water").font(.inter(28, .bold)).foregroundStyle(p.text).padding(.top, 8)
                .multilineTextAlignment(.center)
            Text("30 seconds, and your streak starts.").font(.body15).foregroundStyle(p.secondary).padding(.top, 6)

            ZStack {
                WaterGlass(level: level)
                    .frame(width: 170, height: 210)
                    .onTapGesture { if level >= 0.95 { drink() } }
                Text("+10 XP")
                    .font(.inter(16, .bold)).foregroundStyle(p.accentText)
                    .offset(y: xpFloat ? -150 : -40)
                    .opacity(xpFloat ? 0 : (drunk ? 1 : 0))
            }
            .padding(.top, 30)

            Pill(text: "+10 XP", icon: "bolt").padding(.top, 18)
            Spacer()

            VStack(spacing: 12) {
                PrimaryButton(title: drunk ? "Nice. +10 XP" : "I drank it", icon: drunk ? "checkmark" : "arrow.right", style: .reward) { drink() }
                    .opacity(level < 0.9 && !drunk ? 0.5 : 1)
                    .disabled(level < 0.9 || drunk)
                TextLinkButton(title: "Do it later") { nav.jump(.morningTip) }
            }
            .padding(.bottom, 12)
        }
        .padding(.horizontal, 20)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.6).delay(0.4)) { level = 1 }
        }
    }

    private func drink() {
        guard !drunk, level >= 0.9 else { return }
        drunk = true
        Haptics.success()
        store.addWater(250)
        store.xp += 10
        withAnimation(.easeIn(duration: 1.3)) { level = 0 }
        withAnimation(.easeOut(duration: 1.1)) { xpFloat = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.7) { nav.next() }
    }
}

/// A glass with water that sloshes, fills and drains.
struct WaterGlass: View {
    var level: Double
    var body: some View {
        TimelineView(.animation) { tl in
            let t = tl.date.timeIntervalSinceReferenceDate
            Canvas { ctx, size in
                let w = size.width, h = size.height
                let top: CGFloat = h * 0.04, bot = h * 0.96
                let glass = Path { pth in
                    pth.move(to: CGPoint(x: w * 0.06, y: top))
                    pth.addLine(to: CGPoint(x: w * 0.94, y: top))
                    pth.addLine(to: CGPoint(x: w * 0.82, y: bot - 8))
                    pth.addQuadCurve(to: CGPoint(x: w * 0.74, y: bot), control: CGPoint(x: w * 0.81, y: bot))
                    pth.addLine(to: CGPoint(x: w * 0.26, y: bot))
                    pth.addQuadCurve(to: CGPoint(x: w * 0.18, y: bot - 8), control: CGPoint(x: w * 0.19, y: bot))
                    pth.closeSubpath()
                }
                // Glass body
                ctx.fill(glass, with: .linearGradient(Gradient(colors: [.white.opacity(0.55), .white.opacity(0.15), .white.opacity(0.45)]),
                                                     startPoint: CGPoint(x: 0, y: 0), endPoint: CGPoint(x: w, y: 0)))
                // Water
                let fill: CGFloat = CGFloat(level) * 0.87
                let y: CGFloat = bot - (bot - top - 10) * fill
                let amp: CGFloat = (level > 0.02 && level < 0.99) ? 5 : 2
                var wave = Path()
                wave.move(to: CGPoint(x: 0, y: y))
                var x: CGFloat = 0
                while x <= w {
                    wave.addLine(to: CGPoint(x: x, y: y + CGFloat(sin(Double(x) / 18 + Double(t) * 3)) * amp))
                    x += 6
                }
                wave.addLine(to: CGPoint(x: w, y: h)); wave.addLine(to: CGPoint(x: 0, y: h)); wave.closeSubpath()
                ctx.drawLayer { l in
                    l.clip(to: glass)
                    l.fill(wave, with: .linearGradient(Gradient(colors: [Color(hex: 0xD4F7F2), Color(hex: 0x7FDCD4)]),
                                                       startPoint: CGPoint(x: 0, y: y), endPoint: CGPoint(x: 0, y: bot)))
                    if level > 0.1 {
                        for i in 0..<4 {
                            let span = max(bot - y, 1)
                            let by = bot - CGFloat((t * 28 + Double(i) * 41).truncatingRemainder(dividingBy: Double(span)))
                            let bx = w * (0.32 + 0.12 * CGFloat(i))
                            l.fill(Path(ellipseIn: CGRect(x: bx, y: by, width: 4, height: 4)), with: .color(.white.opacity(0.6)))
                        }
                    }
                }
                // Heavy glass base and rim, like the Figma tumbler
                ctx.drawLayer { l in
                    l.clip(to: glass)
                    l.fill(Path(CGRect(x: 0, y: bot - 18, width: w, height: 18)),
                           with: .linearGradient(Gradient(colors: [.white.opacity(0.35), .white.opacity(0.85)]),
                                                 startPoint: CGPoint(x: 0, y: bot - 18), endPoint: CGPoint(x: 0, y: bot)))
                }
                ctx.stroke(glass, with: .color(Color(hex: 0x9FB7B2).opacity(0.8)), lineWidth: 2.5)
                ctx.stroke(Path(ellipseIn: CGRect(x: w * 0.06, y: top - 6, width: w * 0.88, height: 12)),
                           with: .color(.white.opacity(0.95)), lineWidth: 2)
                // Shine
                var shine = Path()
                shine.move(to: CGPoint(x: w * 0.17, y: top + 16))
                shine.addLine(to: CGPoint(x: w * 0.27, y: bot - 22))
                ctx.stroke(shine, with: .color(.white.opacity(0.7)), style: StrokeStyle(lineWidth: 4, lineCap: .round))
            }
        }
        .shadow(color: Color(hex: 0x3FB7A8).opacity(0.25), radius: 20, y: 14)
    }
}

// MARK: Day 1 streak

struct StreakView: View {
    @Environment(\.palette) private var p
    let nav: OnbNav
    @State private var burst = false
    @State private var flicker = false
    @State private var confetti = false
    @State private var ticked = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 20)
            ZStack {
                ForEach(0..<16, id: \.self) { i in
                    let a = Double(i) / 16 * 2 * .pi
                    Capsule()
                        .fill(i % 3 == 0 ? p.deep : (i % 3 == 1 ? p.accent : Color(hex: 0x9FB7B2)))
                        .frame(width: 3, height: 9)
                        .rotationEffect(.radians(a))
                        .offset(x: confetti ? CGFloat(cos(a)) * 130 : 0, y: confetti ? CGFloat(sin(a)) * 110 - 10 : 0)
                        .opacity(confetti ? 0.9 : 0)
                }
                Flame()
                    .frame(width: 130, height: 160)
                    .scaleEffect(burst ? 1 : 0.2)
                    .scaleEffect(x: 1, y: flicker ? 1.04 : 0.98, anchor: .bottom)
            }
            .frame(height: 200)

            Text("1 day streak!").font(.inter(34, .bold)).foregroundStyle(p.text).padding(.top, 10)
            Text("First quest done before paying a cent.").font(.body15).foregroundStyle(p.secondary).padding(.top, 6)
            Pill(text: "+10 XP", icon: "bolt").padding(.top, 12)

            VStack {
                HStack(spacing: 0) {
                    ForEach(0..<7, id: \.self) { i in
                        let d = PlanDates.day(i)
                        VStack(spacing: 8) {
                            Text(String(PlanDates.weekdayLong(d).prefix(3)))
                                .font(.inter(11, i == 0 ? .bold : .regular))
                                .foregroundStyle(i == 0 ? p.text : p.secondary)
                            if i == 0 {
                                CheckCircle(done: ticked, size: 26)
                            } else {
                                Circle().stroke(style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                                    .foregroundStyle(p.secondary.opacity(0.6)).frame(width: 26, height: 26)
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
            .padding(.vertical, 16).padding(.horizontal, 8)
            .background(UnevenRoundedRectangle(cornerRadii: RectangleCornerRadii(topLeading: 3, bottomLeading: 3, bottomTrailing: 3, topTrailing: 26), style: .continuous).fill(p.chip))
            .padding(.top, 22)

            VStack(spacing: 0) {
                HairLine()
                HStack(spacing: 12) {
                    Image(systemName: "snowflake").font(.system(size: 22, weight: .regular)).foregroundStyle(p.isDark ? p.accent : p.deep)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("1 streak freeze a week.").font(.inter(13, .semibold)).foregroundStyle(p.text)
                        Text("Miss a day, keep your streak.").font(.inter(12)).foregroundStyle(p.secondary)
                    }
                    Spacer()
                }
                .padding(.vertical, 16)
                HairLine()
            }
            .padding(.top, 14)
            Spacer()
            PrimaryButton(title: "Keep it going", style: .reward, action: nav.next).padding(.bottom, 12)
        }
        .padding(.horizontal, 20)
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.5)) { burst = true }
            withAnimation(.easeOut(duration: 0.9).delay(0.15)) { confetti = true }
            withAnimation(.easeInOut(duration: 0.45).repeatForever(autoreverses: true)) { flicker = true }
            withAnimation(.spring(response: 0.4, dampingFraction: 0.55).delay(0.7)) { ticked = true }
            Haptics.success()
        }
    }
}

struct Flame: View {
    @Environment(\.palette) private var p
    var body: some View {
        TimelineView(.animation) { tl in
            let t = tl.date.timeIntervalSinceReferenceDate
            Canvas { ctx, size in
                let w = size.width, h = size.height
                // The tip sways and the sides breathe, so the flame looks alive.
                let sway = CGFloat(sin(t * 5.3) * 3 + sin(t * 8.9) * 1.5)
                let breathe = CGFloat(sin(t * 7.1) * 1.8)
                func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x / 100 * w, y: y / 110 * h) }
                var outer = Path()
                outer.move(to: pt(50 + sway, 4 - breathe))
                outer.addCurve(to: pt(82 + breathe * 0.4, 62), control1: pt(58 + sway * 0.6, 22), control2: pt(80, 34))
                outer.addCurve(to: pt(50, 106), control1: pt(84, 88), control2: pt(68, 106))
                outer.addCurve(to: pt(18 - breathe * 0.4, 62), control1: pt(32, 106), control2: pt(16, 88))
                outer.addCurve(to: pt(34 + sway * 0.3, 26), control1: pt(19, 46), control2: pt(28, 36))
                outer.addCurve(to: pt(46, 46), control1: pt(36, 38), control2: pt(40, 44))
                outer.addCurve(to: pt(50 + sway, 4 - breathe), control1: pt(44, 30), control2: pt(44 + sway * 0.5, 18))
                outer.closeSubpath()
                ctx.fill(outer, with: .linearGradient(Gradient(colors: [Color(hex: 0xC8EE7A), Color(hex: 0x8ACB2E)]),
                                                      startPoint: pt(50, 0), endPoint: pt(50, 110)))
                var inner = Path()
                inner.move(to: pt(50 + sway * 0.5, 56 - breathe))
                inner.addCurve(to: pt(64, 84), control1: pt(56, 66), control2: pt(64, 72))
                inner.addCurve(to: pt(50, 101), control1: pt(64, 95), control2: pt(58, 101))
                inner.addCurve(to: pt(36, 84), control1: pt(42, 101), control2: pt(36, 95))
                inner.addCurve(to: pt(50 + sway * 0.5, 56 - breathe), control1: pt(36, 74), control2: pt(44, 68))
                ctx.fill(inner, with: .color(p.background))
                // Sparks rising off the tip
                for i in 0..<6 {
                    let phase = (t * 0.9 + Double(i) / 6).truncatingRemainder(dividingBy: 1)
                    let x = 50 + (i % 2 == 0 ? 1 : -1) * (26 + CGFloat(sin(Double(i) * 2.1 + t * 2)) * 6)
                    let y = 50 - CGFloat(phase) * 46
                    let r = CGFloat(2.4 * (1 - phase))
                    let c = pt(x, y)
                    ctx.fill(Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: r * 2, height: r * 2)),
                             with: .color(Color(hex: 0xCEF668).opacity(1 - phase)))
                }
            }
        }
        .shadow(color: Color(hex: 0x9ED634).opacity(0.45), radius: 24, y: 8)
    }
}

// MARK: Morning tip

struct MorningTipView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    let nav: OnbNav
    @State private var time = Calendar.current.date(bySettingHour: 8, minute: 0, second: 0, of: Date()) ?? Date()
    @State private var rise = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            SunRise(up: rise).frame(width: 110, height: 90)
            Text("Want one tip\neach morning?").font(.inter(28, .bold)).multilineTextAlignment(.center)
                .foregroundStyle(p.text).padding(.top, 30)
            Text("One short tip and today’s quests.\nNothing else.").font(.body15).multilineTextAlignment(.center)
                .foregroundStyle(p.secondary).padding(.top, 10)
            HStack {
                Image(systemName: "clock").font(.system(size: 18)).foregroundStyle(p.isDark ? p.accent : p.deep)
                Text("Reminder time").font(.inter(15, .semibold)).foregroundStyle(p.isDark ? p.text : p.deep)
                Spacer()
                DatePicker("", selection: $time, displayedComponents: .hourAndMinute)
                    .labelsHidden()
            }
            .padding(.horizontal, 14).frame(height: 78)
            .background(UnevenRoundedRectangle(cornerRadii: RectangleCornerRadii(topLeading: 3, bottomLeading: 3, bottomTrailing: 3, topTrailing: 24), style: .continuous).fill(p.chip))
            .padding(.top, 28)
            Spacer()
            VStack(spacing: 12) {
                PrimaryButton(title: "Yes, remind me", style: .reward) { remind() }
                TextLinkButton(title: "Not now") {
                    store.profile.tipsOn = false
                    nav.next()
                }
            }
            .padding(.bottom, 12)
        }
        .padding(.horizontal, 20)
        .onAppear { withAnimation(.easeOut(duration: 1.4)) { rise = true } }
    }

    private func remind() {
        let f = DateFormatter(); f.dateFormat = "h:mm a"
        store.profile.tipTime = f.string(from: time)
        store.profile.tipsOn = true
        MorningTips.schedule(at: time)
        nav.next()
    }
}

enum MorningTips {
    static let tips = [
        "Water first, coffee second. Your skin notices.",
        "Two minutes of SPF now saves years later.",
        "Stand tall when you brush your teeth.",
        "Protein at breakfast keeps you full till lunch.",
        "Lights out at the same time tonight."
    ]
    static func schedule(at time: Date) {
        let c = UNUserNotificationCenter.current()
        c.requestAuthorization(options: [.alert, .sound]) { ok, _ in
            guard ok else { return }
            c.removePendingNotificationRequests(withIdentifiers: ["morning-tip"])
            let content = UNMutableNotificationContent()
            content.title = "Good morning"
            content.body = tips.randomElement() ?? tips[0]
            var comps = Calendar.current.dateComponents([.hour, .minute], from: time)
            comps.second = 0
            let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
            c.add(UNNotificationRequest(identifier: "morning-tip", content: content, trigger: trigger))
        }
    }
}

struct SunRise: View {
    @Environment(\.palette) private var p
    var up: Bool
    var body: some View {
        ZStack {
            ForEach(0..<5, id: \.self) { i in
                let a = Double(i - 2) * 38
                Capsule().fill(p.accent).frame(width: 5, height: 16)
                    .offset(y: -50)
                    .rotationEffect(.degrees(a))
                    .opacity(up ? 1 : 0)
                    .scaleEffect(up ? 1 : 0.4)
                    .offset(y: 12)
            }
            Circle()
                .trim(from: 0.5, to: 1)
                .stroke(p.accent, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                .frame(width: 60, height: 60)
                .offset(y: up ? 14 : 40)
                .mask(Rectangle().frame(height: 60).offset(y: -14))
            VStack(spacing: 6) {
                Capsule().fill(p.text).frame(width: 96, height: 4)
                Capsule().fill(p.text).frame(width: 64, height: 4)
                Capsule().fill(p.text).frame(width: 30, height: 4)
            }
            .offset(y: 30)
        }
    }
}

// MARK: 036 Your plan

struct YourPlanView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    let nav: OnbNav
    @State private var selected = 0
    private let parts: [(String, String, String, String)] = [
        ("sun.max", "Morning", "Skin, breakfast & posture", "0 / 4"),
        ("clock", "Afternoon", "Posture & confidence", "0 / 2"),
        ("moon", "Evening", "Skincare & wind-down", "0 / 3")
    ]
    private let coming = ["Skin routine", "Protein at every meal", "Posture and neck", "Confidence reps", "Lock it in"]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Button(action: nav.back) {
                    Image(systemName: "chevron.left").font(.system(size: 17, weight: .semibold)).foregroundStyle(p.text)
                }
                Spacer()
                Label("Edit", systemImage: "pencil").font(.inter(13, .semibold)).foregroundStyle(p.text)
            }
            .padding(.horizontal, 20).padding(.top, 8)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(alignment: .firstTextBaseline) {
                        Text("Your plan").font(.screenTitle).foregroundStyle(p.text)
                        Spacer()
                        Text("\(PlanDates.short(PlanDates.day(0))) – \(PlanDates.short(PlanDates.day(41)))")
                            .font(.small).foregroundStyle(p.secondary)
                    }
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Eyebrow(text: "Week 1 of 6")
                            Spacer()
                            Text("Day \(selected + 1) of 7").font(.inter(12, .semibold)).foregroundStyle(p.text)
                                .contentTransition(.numericText())
                        }
                        Text("Sleep and water").font(.inter(16, .semibold)).foregroundStyle(p.text)
                        Text("Lights out by 11 · 2 litres a day").font(.small).foregroundStyle(p.secondary)
                        WeekStrip(selected: selected, gymDays: store.profile.trainDays)
                        HStack(spacing: 6) {
                            Image(systemName: "dumbbell").font(.system(size: 11))
                            Text("Gym on \(PlanDates.gymText(store.profile.trainDays))").font(.inter(11))
                        }.foregroundStyle(p.text)
                    }
                    .padding(14)
                    .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(p.chip))
                    .stagger(0)

                    HStack {
                        Text("\(PlanDates.weekdayLong(PlanDates.day(selected)))’s quests").font(.inter(15, .semibold)).foregroundStyle(p.text)
                        Spacer()
                        Text("Starts today").font(.small).foregroundStyle(p.secondary)
                    }
                    VStack(spacing: 0) {
                        ForEach(parts.indices, id: \.self) { i in
                            HStack(spacing: 10) {
                                Image(systemName: parts[i].0).font(.system(size: 13)).foregroundStyle(p.text).frame(width: 18)
                                Text(parts[i].1).font(.inter(13, .semibold)).foregroundStyle(p.text).frame(width: 72, alignment: .leading)
                                Text(parts[i].2).font(.inter(12)).foregroundStyle(p.secondary)
                                Spacer()
                                Text(parts[i].3).font(.inter(12, .semibold)).foregroundStyle(p.text)
                            }
                            .padding(.vertical, 10)
                            if i < parts.count - 1 { HairLine() }
                        }
                    }
                    .stagger(1)

                    HStack {
                        Text("Coming up").font(.inter(15, .semibold)).foregroundStyle(p.text)
                        Spacer()
                        Text("Weeks 2–6").font(.small).foregroundStyle(p.secondary)
                    }
                    VStack(spacing: 0) {
                        ForEach(coming.indices, id: \.self) { i in
                            HStack(spacing: 10) {
                                Text("\(i + 2)").font(.inter(10, .bold)).foregroundStyle(p.accentText)
                                    .frame(width: 18, height: 18).background(Circle().fill(p.chip))
                                Text(PlanDates.short(PlanDates.day(7 * (i + 1)))).font(.inter(12)).foregroundStyle(p.secondary)
                                    .frame(width: 50, alignment: .leading)
                                Text(coming[i]).font(.inter(13, .semibold)).foregroundStyle(p.text)
                                Spacer()
                                Image(systemName: i == 0 ? "chevron.right" : "lock")
                                    .font(.system(size: 11)).foregroundStyle(p.secondary)
                            }
                            .padding(.vertical, 9)
                            .stagger(i + 2)
                        }
                    }
                }
                .padding(.horizontal, 20).padding(.top, 14).padding(.bottom, 20)
            }
            PrimaryButton(title: store.onboarded ? "Back to today" : "Continue", style: .deep, action: nav.next)
                .padding(.horizontal, 20).padding(.bottom, 12)
        }
    }
}

// MARK: 037 Paywall

enum PlanChoice { case yearly, monthly }

struct PaywallView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    let nav: OnbNav
    @State private var choice: PlanChoice = .yearly
    @State private var shimmer = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                LooksAIBadge()
                Spacer()
                IconCircleButton(systemName: "xmark") { store.onboarded = true }
            }
            .padding(.horizontal, 20).padding(.top, 8)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Unlock your full plan.").font(.inter(26, .bold)).foregroundStyle(p.text).stagger(0)

                    ZStack(alignment: .leading) {
                        PhotoTile(image: "paywall_bowl", symbol: "fork.knife", radius: 18).frame(height: 150)
                        LinearGradient(colors: [Color(hex: 0x1F3D2B).opacity(0.85), .clear], startPoint: .leading, endPoint: .trailing)
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        VStack(alignment: .leading, spacing: 10) {
                            feature("drop.fill", "Calories and water", "Quick tracking")
                            feature("book", "Lessons", "2-min videos")
                            feature("sun.max", "Routines", "Quests + XP")
                        }
                        .padding(14)
                    }
                    .stagger(1)

                    VStack(alignment: .leading, spacing: 6) {
                        check("Full results and weekly progress video")
                        check("Ask \(store.profile.companion) anything, any time")
                    }.stagger(2)

                    planRow(.yearly, title: "Yearly", price: "$39.99 a year · $0.77 a week", badge: "Best value").stagger(3)
                    planRow(.monthly, title: "Monthly", price: "$9.99 a month", badge: nil).stagger(4)

                    TrialTimeline(choice: choice).padding(.top, 4).stagger(5)

                    Text(choice == .yearly ? "7 days free. No charge today." : "Billed monthly. Cancel any time.")
                        .font(.inter(13, .semibold)).foregroundStyle(p.text)
                        .frame(maxWidth: .infinity).contentTransition(.opacity)
                }
                .padding(.horizontal, 20).padding(.top, 10).padding(.bottom, 10)
            }

            VStack(spacing: 10) {
                PrimaryButton(title: "Continue", style: .lime) { nav.next() }
                    .overlay {
                        LinearGradient(colors: [.clear, .white.opacity(0.45), .clear], startPoint: .leading, endPoint: .trailing)
                            .frame(width: 80).offset(x: shimmer ? 220 : -220)
                            .allowsHitTesting(false)
                            .mask(Capsule())
                    }
                Text("Cancel in 2 taps in the app. No hidden fees.").font(.inter(11)).foregroundStyle(p.secondary)
                HStack(spacing: 10) {
                    Text("Restore purchase"); Text("·"); Text("Terms"); Text("·"); Text("Privacy")
                }
                .font(.inter(11, .semibold)).foregroundStyle(p.text)
            }
            .padding(.horizontal, 20).padding(.bottom, 10)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: false).delay(1)) { shimmer = true }
        }
    }

    private func feature(_ icon: String, _ t: String, _ s: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon).font(.system(size: 13)).foregroundStyle(Color(hex: 0xC8EE7A)).frame(width: 18)
            VStack(alignment: .leading, spacing: 0) {
                Text(t).font(.inter(14, .semibold)).foregroundStyle(.white)
                Text(s).font(.inter(10)).foregroundStyle(.white.opacity(0.75))
            }
        }
    }

    private func check(_ t: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill").font(.system(size: 14)).foregroundStyle(p.deep)
            Text(t).font(.inter(12)).foregroundStyle(p.text)
        }
    }

    private func planRow(_ c: PlanChoice, title: String, price: String, badge: String?) -> some View {
        let on = choice == c
        return Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) { choice = c }
            Haptics.tap()
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(title).font(.inter(15, .semibold)).foregroundStyle(p.text)
                        if let badge {
                            Text(badge).font(.inter(10, .bold)).foregroundStyle(Color(hex: 0x1B2418))
                                .padding(.horizontal, 7).frame(height: 18).background(Capsule().fill(Color(hex: 0xC8EE7A)))
                        }
                    }
                    Text(price).font(.inter(12)).foregroundStyle(p.text)
                }
                Spacer()
                CheckCircle(done: on, size: 22)
            }
            .padding(14)
            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(on ? p.chip : p.card))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(on ? p.deep : p.cardStroke, lineWidth: on ? 1.5 : 1))
            .scaleEffect(on ? 1 : 0.985)
        }
        .buttonStyle(.plain)
    }
}

struct LooksAIBadge: View {
    @Environment(\.palette) private var p
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "person.crop.circle.fill").font(.system(size: 18)).foregroundStyle(p.deep)
            Text("Looks AI").font(.inter(16, .bold)).foregroundStyle(p.text)
            Text("Plus").font(.inter(9, .bold)).foregroundStyle(p.accentText)
                .padding(.horizontal, 6).frame(height: 16).background(Capsule().fill(p.chip))
        }
    }
}

/// Today · Day 5 · Day 7 dots under the plans.
struct TrialTimeline: View {
    @Environment(\.palette) private var p
    var choice: PlanChoice
    @State private var fill: CGFloat = 0
    var body: some View {
        let items: [(String, String, String)] = choice == .yearly
            ? [("lock.open", "Today", "Full access"), ("bell", "Day 5", "Reminder"), ("creditcard", "Day 7", "$39.99 billed")]
            : [("lock.open", "Today", "Full access"), ("bell", "Day 27", "Reminder"), ("creditcard", "Day 30", "$9.99 billed")]
        ZStack(alignment: .top) {
            GeometryReader { g in
                Capsule().fill(p.track).frame(height: 2).offset(y: 12)
                    .padding(.horizontal, g.size.width / 6)
                Capsule().fill(p.deep).frame(width: (g.size.width * 2 / 3) * fill, height: 2).offset(x: g.size.width / 6, y: 12)
            }
            HStack {
                ForEach(items.indices, id: \.self) { i in
                    VStack(spacing: 3) {
                        Image(systemName: items[i].0).font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(i == 0 ? p.onAccent : p.deep)
                            .frame(width: 24, height: 24)
                            .background(Circle().fill(i == 0 ? p.accent : p.chip))
                        Text(items[i].1).font(.inter(12, .semibold)).foregroundStyle(p.text)
                        Text(items[i].2).font(.inter(10)).foregroundStyle(p.secondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .frame(height: 64)
        .onAppear { withAnimation(.easeInOut(duration: 1.2).delay(0.4)) { fill = 1 } }
    }
}

// MARK: 038 How your free trial works

struct FreeTrialView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    let nav: OnbNav
    @State private var shown = false
    @State private var starting = false

    var body: some View {
        ZStack(alignment: .bottom) {
            PaywallView(nav: nav).blur(radius: 3).allowsHitTesting(false)
            Color.black.opacity(shown ? 0.35 : 0).ignoresSafeArea()
                .onTapGesture { nav.back() }

            VStack(alignment: .leading, spacing: 14) {
                Capsule().fill(p.track).frame(width: 36, height: 5).frame(maxWidth: .infinity)
                HStack {
                    HStack(spacing: 6) {
                        Image(systemName: "person.crop.circle.fill").foregroundStyle(p.deep)
                        Text("Looks AI Plus").font(.inter(13, .semibold)).foregroundStyle(p.text)
                        Text("· Yearly").font(.inter(13)).foregroundStyle(p.secondary)
                    }
                    Spacer()
                    Button(action: nav.back) { Image(systemName: "xmark").foregroundStyle(p.text) }
                }
                Text("How your free trial\nworks").font(.inter(24, .bold)).foregroundStyle(p.text)
                Text("7 days free, then $39.99 a year.").font(.body15).foregroundStyle(p.secondary)

                VStack(alignment: .leading, spacing: 12) {
                    step("lock.open", "Today · \(PlanDates.short(PlanDates.day(0)))", "Full access starts", "Every meal, lesson and routine, plus \(store.profile.companion).", 0)
                    step("bell", "Day 5 · \(PlanDates.weekday(PlanDates.day(5))), \(PlanDates.short(PlanDates.day(5)))", "We remind you", "A notification 2 days before you pay.", 1)
                    step("creditcard", "Day 7 · \(PlanDates.weekday(PlanDates.day(7))), \(PlanDates.short(PlanDates.day(7)))", "Trial ends", "$39.99 for the year. That is $0.77 a week.", 2)
                }

                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "info.circle").font(.system(size: 12)).foregroundStyle(p.text)
                    (Text("No charge today. ").font(.inter(12, .semibold)) +
                     Text("Cancel before \(PlanDates.short(PlanDates.day(7))) and you pay nothing.").font(.inter(12)))
                        .foregroundStyle(p.text)
                }
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 12).fill(p.chip))

                PrimaryButton(title: starting ? "Starting..." : "Start free trial", style: .deep) { start() }
                HStack(spacing: 6) {
                    Image(systemName: "lock").font(.system(size: 10))
                    Text("Billed through the App Store").font(.inter(11))
                }
                .foregroundStyle(p.secondary).frame(maxWidth: .infinity)
            }
            .padding(20)
            .padding(.bottom, 10)
            .background(UnevenRoundedRectangle(topLeadingRadius: 28, topTrailingRadius: 28).fill(p.background).ignoresSafeArea())
            .offset(y: shown ? 0 : 700)
        }
        .onAppear { withAnimation(.spring(response: 0.55, dampingFraction: 0.86)) { shown = true } }
    }

    private func step(_ icon: String, _ when: String, _ title: String, _ sub: String, _ i: Int) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon).font(.system(size: 12, weight: .semibold))
                .foregroundStyle(i == 0 ? p.onDeep : p.deep)
                .frame(width: 28, height: 28)
                .background(Circle().fill(i == 0 ? p.deep : p.chip))
            VStack(alignment: .leading, spacing: 2) {
                Text(when.uppercased()).font(.inter(10, .bold)).foregroundStyle(p.accentText)
                Text(title).font(.inter(15, .semibold)).foregroundStyle(p.text)
                Text(sub).font(.inter(11)).foregroundStyle(p.secondary)
            }
        }
        .stagger(i + 2)
    }

    /// This build has no App Store billing connected, so the trial is recorded on this phone only.
    private func start() {
        starting = true
        Haptics.success()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            store.profile.plan = .trial
            store.profile.trialStart = Date()
            nav.next()
        }
    }
}

// MARK: 039 Trial started

struct TrialStartedView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    let nav: OnbNav
    @State private var sun = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            LooksAIBadge().frame(maxWidth: .infinity).padding(.top, 8)
            Hills(sunUp: sun)
                .frame(height: 170)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .padding(.top, 18)
            Text("You’re in, \(store.profile.name)").font(.inter(26, .bold)).foregroundStyle(p.text).padding(.top, 24)
            Text("Your free trial has started. Here’s what\nhappens next.").font(.body15).foregroundStyle(p.secondary).padding(.top, 8)
            VStack(spacing: 0) {
                row("lock.open", "Full access", "Today", accent: true)
                row("bell", "Reminder", "\(PlanDates.weekday(PlanDates.day(5))), \(PlanDates.short(PlanDates.day(5)))")
                row("creditcard", "First charge", "\(PlanDates.weekday(PlanDates.day(7))), \(PlanDates.short(PlanDates.day(7)))")
            }
            .padding(.top, 18)
            (Text("Your plan renews at ") + Text("$39.99 a year").bold() + Text(" unless you cancel before \(PlanDates.short(PlanDates.day(7)))."))
                .font(.inter(12)).foregroundStyle(p.secondary).padding(.top, 14)
            Spacer()
            PrimaryButton(title: "Start my day", style: .deep) { store.onboarded = true }
            (Text("Manage it any time in ") + Text("Profile › Plan and billing").bold())
                .font(.inter(11)).foregroundStyle(p.secondary).frame(maxWidth: .infinity).padding(.top, 10).padding(.bottom, 8)
        }
        .padding(.horizontal, 20)
        .onAppear { withAnimation(.easeOut(duration: 1.6)) { sun = true }; Haptics.success() }
    }

    private func row(_ icon: String, _ t: String, _ v: String, accent: Bool = false) -> some View {
        HStack {
            Image(systemName: icon).font(.system(size: 13)).foregroundStyle(p.text).frame(width: 20)
            Text(t).font(.inter(13, .semibold)).foregroundStyle(p.text)
            Spacer()
            Text(v).font(.inter(13, .semibold)).foregroundStyle(accent ? p.accentText : p.text)
        }
        .padding(.vertical, 12)
        .overlay(alignment: .top) { HairLine() }
    }
}

/// Green hills with the sun coming up, drawn in code so it follows the colour set.
struct Hills: View {
    @Environment(\.palette) private var p
    var sunUp: Bool
    var body: some View {
        GeometryReader { g in
            let w = g.size.width, h = g.size.height
            ZStack {
                LinearGradient(colors: [Color(hex: 0xEAF3DC), Color(hex: 0xD7EBC0)], startPoint: .top, endPoint: .bottom)
                Circle().fill(Color(hex: 0xF0A07A)).frame(width: 70, height: 70)
                    .position(x: w * 0.58, y: sunUp ? h * 0.42 : h * 0.8)
                Path { pth in
                    pth.move(to: CGPoint(x: 0, y: h * 0.55))
                    pth.addCurve(to: CGPoint(x: w, y: h * 0.5), control1: CGPoint(x: w * 0.3, y: h * 0.35), control2: CGPoint(x: w * 0.6, y: h * 0.7))
                    pth.addLine(to: CGPoint(x: w, y: h)); pth.addLine(to: CGPoint(x: 0, y: h)); pth.closeSubpath()
                }.fill(Color(hex: 0x9CC77A))
                Path { pth in
                    pth.move(to: CGPoint(x: 0, y: h * 0.72))
                    pth.addCurve(to: CGPoint(x: w, y: h * 0.66), control1: CGPoint(x: w * 0.35, y: h * 0.58), control2: CGPoint(x: w * 0.7, y: h * 0.86))
                    pth.addLine(to: CGPoint(x: w, y: h)); pth.addLine(to: CGPoint(x: 0, y: h)); pth.closeSubpath()
                }.fill(Color(hex: 0x4E8E5A))
                Path { pth in
                    pth.move(to: CGPoint(x: w * 0.58, y: h * 0.62))
                    pth.addCurve(to: CGPoint(x: w * 0.42, y: h), control1: CGPoint(x: w * 0.5, y: h * 0.75), control2: CGPoint(x: w * 0.62, y: h * 0.85))
                }.stroke(Color(hex: 0xF4F1E6), style: StrokeStyle(lineWidth: 7, lineCap: .round))
                Path { pth in
                    pth.move(to: CGPoint(x: 0, y: h * 0.86))
                    pth.addCurve(to: CGPoint(x: w, y: h * 0.84), control1: CGPoint(x: w * 0.3, y: h * 0.78), control2: CGPoint(x: w * 0.7, y: h * 0.95))
                    pth.addLine(to: CGPoint(x: w, y: h)); pth.addLine(to: CGPoint(x: 0, y: h)); pth.closeSubpath()
                }.fill(Color(hex: 0x1F4D33))
            }
        }
    }
}
