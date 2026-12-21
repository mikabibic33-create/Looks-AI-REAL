import SwiftUI

// MARK: 008–016 Build your week (A: quick questions, B: clock dials)

struct BuildWeekView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    let nav: OnbNav

    enum Mode { case pick, a, b }
    @State private var mode: Mode = .pick
    @State private var page = 0
    @State private var wake = 7
    @State private var bed = 11
    @State private var school = true
    @State private var hours = "9 to 5"
    @State private var days: Set<Int> = [0, 2, 4]
    @State private var sleepStart = 23.0
    @State private var sleepEnd = 7.0
    @State private var busyStart = 9.0
    @State private var busyEnd = 17.0

    var body: some View {
        VStack(spacing: 0) {
            header
            ZStack {
                pageView.id("\(mode)-\(page)")
                    .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity),
                                            removal: .move(edge: .leading).combined(with: .opacity)))
            }
            .animation(.spring(response: 0.45, dampingFraction: 0.88), value: page)
            .animation(.spring(response: 0.45, dampingFraction: 0.88), value: mode)
            .frame(maxHeight: .infinity)
        }
        .safeAreaInset(edge: .bottom) {
            if mode != .pick {
                OnbFooter(title: "Continue", action: advance)
            }
        }
    }

    private var total: Int { mode == .a ? 6 : 3 }

    private var header: some View {
        HStack {
            Button { if page > 0 { page -= 1 } else if mode != .pick { mode = .pick } else { nav.back() } } label: {
                Image(systemName: "arrow.left").font(.system(size: 17, weight: .semibold)).foregroundStyle(p.text)
            }
            if mode != .pick {
                Bar(progress: Double(page + 1) / Double(total), height: 4).frame(width: 120)
            }
            Spacer()
        }
        .padding(.horizontal, 20).padding(.top, 10)
    }

    private func advance() {
        Haptics.tap()
        if page < total - 1 { page += 1 } else {
            store.profile.wake = "\(wake):00 AM"
            store.profile.bed = "\(bed):00 PM"
            nav.next()
        }
    }

    @ViewBuilder private var pageView: some View {
        switch mode {
        case .pick: pickView
        case .a: aView
        case .b: bView
        }
    }

    private var pickView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Eyebrow(text: "Build your week")
            Text("How should we plan around you?").font(.screenTitle).foregroundStyle(p.text)
            Text("Two ways to tell us your day. Both take under a minute.").font(.body15).foregroundStyle(p.secondary)
            choice(title: "A few quick questions", sub: "Wake, bed, work hours and gym days", icon: "list.bullet") { mode = .a; page = 0 }
                .stagger(1)
            choice(title: "Draw it on a clock", sub: "Drag your sleep and busy hours", icon: "clock") { mode = .b; page = 0 }
                .stagger(2)
            Spacer()
        }
        .padding(20)
    }

    private func choice(title: String, sub: String, icon: String, _ act: @escaping () -> Void) -> some View {
        Button { Haptics.tap(); act() } label: {
            Card { RowItem(icon: icon, title: title, sub: sub) }
        }.buttonStyle(PressStyle())
    }

    @ViewBuilder private var aView: some View {
        VStack(alignment: .leading, spacing: 18) {
            switch page {
            case 0:
                Text("When do you\nwake up?").font(.screenTitle).foregroundStyle(p.text)
                WheelPicker(values: Array(4...11), selection: $wake, suffix: ":00 AM")
            case 1:
                Text("When do you\ngo to bed?").font(.screenTitle).foregroundStyle(p.text)
                WheelPicker(values: Array(8...12), selection: $bed, suffix: ":00 PM")
            case 2:
                Text("Do you work or\ngo to school?").font(.screenTitle).foregroundStyle(p.text)
                VStack(spacing: 10) {
                    bigOption("Yes", on: school) { school = true }
                    bigOption("No", on: !school) { school = false }
                }
            case 3:
                Text("What hours?").font(.screenTitle).foregroundStyle(p.text)
                VStack(spacing: 10) {
                    ForEach(["9 to 5", "8 to 4", "Evenings", "It changes"], id: \.self) { h in
                        bigOption(h, on: hours == h) { hours = h }
                    }
                }
            case 4:
                Text("Which days do\nyou train?").font(.screenTitle).foregroundStyle(p.text)
                DayPicker(days: $days)
            default:
                Text("Your week").font(.screenTitle).foregroundStyle(p.text)
                VStack(alignment: .leading, spacing: 8) {
                    Text("Up at \(wake), bed at \(bed).").font(.body15)
                    Text("Busy \(hours).").font(.body15)
                    Text("Gym \(dayNames).").font(.body15)
                }
                .foregroundStyle(p.text)
            }
            Spacer()
        }
        .padding(20)
    }

    @ViewBuilder private var bView: some View {
        VStack(spacing: 18) {
            switch page {
            case 0:
                Text("When do you sleep?").font(.screenTitle).foregroundStyle(p.text)
                ClockDial(start: $sleepStart, end: $sleepEnd, color: p.deep)
                HStack {
                    Text("Bed  \(fmt(sleepStart))").font(.inter(13, .semibold))
                    Spacer()
                    Text("Wake  \(fmt(sleepEnd))").font(.inter(13, .semibold))
                }.foregroundStyle(p.text).padding(.horizontal, 30)
            case 1:
                Text("Your busy hours").font(.screenTitle).foregroundStyle(p.text)
                ClockDial(start: $busyStart, end: $busyEnd, color: p.accent)
                DayPicker(days: $days)
            default:
                Text("Your week").font(.screenTitle).foregroundStyle(p.text)
                Ring(progress: 0.66, size: 150, line: 16)
                Text("Up at \(fmt(sleepEnd)), bed at \(fmt(sleepStart)).\nBusy \(fmt(busyStart)) to \(fmt(busyEnd)).\nGym \(dayNames).")
                    .multilineTextAlignment(.center).font(.body15).foregroundStyle(p.text)
            }
            Spacer()
        }
        .padding(20)
    }

    private var dayNames: String {
        let n = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
        return days.sorted().map { n[$0] }.joined(separator: ", ")
    }

    private func fmt(_ h: Double) -> String {
        let hh = Int(h) % 24
        let am = hh < 12
        let d = hh % 12 == 0 ? 12 : hh % 12
        return "\(d):00 \(am ? "AM" : "PM")"
    }

    private func bigOption(_ t: String, on: Bool, _ act: @escaping () -> Void) -> some View {
        Button { withAnimation(.spring(response: 0.3)) { act() }; Haptics.tap() } label: {
            Text(t).font(.inter(16, .semibold))
                .foregroundStyle(on ? (p.isDark ? p.onAccent : .white) : p.text)
                .frame(maxWidth: .infinity).frame(height: 54)
                .background(RoundedRectangle(cornerRadius: 14).fill(on ? p.deep : p.card))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(on ? .clear : p.cardStroke, lineWidth: 1))
        }.buttonStyle(PressStyle())
    }
}

struct WheelPicker: View {
    @Environment(\.palette) private var p
    let values: [Int]
    @Binding var selection: Int
    var suffix: String

    var body: some View {
        Picker("", selection: $selection) {
            ForEach(values, id: \.self) { v in
                Text("\(v)\(suffix)").font(.inter(24, .semibold)).foregroundStyle(p.text).tag(v)
            }
        }
        .pickerStyle(.wheel)
        .frame(height: 200)
        .onChange(of: selection) { _, _ in Haptics.tap() }
    }
}

struct DayPicker: View {
    @Environment(\.palette) private var p
    @Binding var days: Set<Int>
    private let letters = ["M", "T", "W", "T", "F", "S", "S"]
    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<7, id: \.self) { i in
                let on = days.contains(i)
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        if on { days.remove(i) } else { days.insert(i) }
                    }
                    Haptics.tap()
                } label: {
                    Text(letters[i]).font(.inter(14, .semibold))
                        .foregroundStyle(on ? (p.isDark ? p.onAccent : .white) : p.text)
                        .frame(width: 40, height: 40)
                        .background(Circle().fill(on ? p.deep : p.card))
                        .overlay(Circle().stroke(p.cardStroke, lineWidth: on ? 0 : 1))
                        .scaleEffect(on ? 1.08 : 1)
                }.buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

/// 24-hour clock dial with two draggable handles.
struct ClockDial: View {
    @Environment(\.palette) private var p
    @Binding var start: Double
    @Binding var end: Double
    var color: Color
    var size: CGFloat = 250

    var body: some View {
        ZStack {
            Circle().stroke(p.track, lineWidth: 26)
            arc.stroke(color, style: StrokeStyle(lineWidth: 26, lineCap: .round))
            ForEach([0, 6, 12, 18], id: \.self) { h in
                Text(h == 0 ? "12 AM" : h == 12 ? "12 PM" : "\(h % 12)")
                    .font(.inter(11, .semibold)).foregroundStyle(p.secondary)
                    .position(point(Double(h), r: size / 2 - 46))
            }
            handle(for: $start, icon: "moon.fill")
            handle(for: $end, icon: "sun.max.fill")
        }
        .frame(width: size, height: size)
        .animation(.interactiveSpring, value: start)
        .animation(.interactiveSpring, value: end)
    }

    private var arc: Path {
        var path = Path()
        let c = CGPoint(x: size / 2, y: size / 2)
        let a1 = Angle.degrees(start / 24 * 360 - 90)
        var e = end
        if e < start { e += 24 }
        let a2 = Angle.degrees(e / 24 * 360 - 90)
        path.addArc(center: c, radius: size / 2 - 13, startAngle: a1, endAngle: a2, clockwise: false)
        return path
    }

    private func point(_ h: Double, r: CGFloat) -> CGPoint {
        let a: Double = (h / 24 * 360 - 90) * Double.pi / 180
        let cx: Double = cos(a), sy: Double = sin(a)
        return CGPoint(x: size / 2 + r * CGFloat(cx), y: size / 2 + r * CGFloat(sy))
    }

    private func handle(for value: Binding<Double>, icon: String) -> some View {
        Image(systemName: icon)
            .font(.system(size: 11, weight: .bold))
            .foregroundStyle(p.text)
            .frame(width: 30, height: 30)
            .background(Circle().fill(p.isDark ? Color(hex: 0x1B2422) : .white))
            .overlay(Circle().stroke(color, lineWidth: 2))
            .position(point(value.wrappedValue, r: size / 2 - 13))
            .gesture(DragGesture().onChanged { g in
                let dx = g.location.x - size / 2, dy = g.location.y - size / 2
                var deg = Double(atan2(Double(dy), Double(dx))) * 180 / Double.pi + 90
                if deg < 0 { deg += 360 }
                let h = (deg / 360 * 24).rounded()
                if h != value.wrappedValue { Haptics.tap() }
                value.wrappedValue = h.truncatingRemainder(dividingBy: 24)
            })
    }
}

// MARK: 017 Pick your companion

struct CompanionView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    let nav: OnbNav
    @State private var glow = false

    var body: some View {
        @Bindable var store = store
        VStack(spacing: 0) {
            TopBar(title: "Your companion", onBack: nav.back)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Who keeps you on track?").font(.screenTitle).foregroundStyle(p.text).stagger(0)
                    Text("Pick a face for your check-ins. You can switch any time.").font(.body15).foregroundStyle(p.secondary).stagger(1)
                    HStack(spacing: 12) {
                        companionTile(name: "Your future self", sub: "18+", image: "future_self", isGlo: false)
                        companionTile(name: "Glo", sub: "", image: nil, isGlo: true)
                    }.stagger(2)
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Companion's name").font(.small).foregroundStyle(p.secondary)
                        HStack {
                            TextField("Glo", text: $store.profile.companion).font(.inter(17, .medium))
                            Image(systemName: "pencil").foregroundStyle(p.secondary)
                        }
                        HairLine()
                    }.stagger(3)
                    Text("How chatty?").font(.row).foregroundStyle(p.text)
                    Segmented(options: ["Quiet", "Balanced", "Chatty"], selection: Binding(
                        get: { ["Quiet", "Balanced", "Chatty"].firstIndex(of: store.profile.companionStyle) ?? 1 },
                        set: { store.profile.companionStyle = ["Quiet", "Balanced", "Chatty"][$0] }))
                    Card(padding: 12) {
                        HStack(alignment: .top, spacing: 10) {
                            GloOrb(size: 32)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Morning, \(store.profile.name)").font(.inter(14, .semibold)).foregroundStyle(p.text)
                                Text("Chin tucks and SPF today. Two minutes and you are set.").font(.small).foregroundStyle(p.secondary)
                            }
                        }
                    }.stagger(5)
                }
                .padding(20)
            }
        }
        .safeAreaInset(edge: .bottom) {
            OnbFooter(title: "Save", note: "Teen mode uses Glo only.", action: nav.next)
        }
    }

    private func companionTile(name: String, sub: String, image: String?, isGlo: Bool) -> some View {
        let on = isGlo == (store.profile.companion != "Your future self")
        return Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                store.profile.companion = isGlo ? "Glo" : "Your future self"
            }
            Haptics.tap()
        } label: { VStack(spacing: 8) {
            ZStack {
                if isGlo {
                    RoundedRectangle(cornerRadius: 18).fill(p.chip)
                    GloOrb(size: 64)
                } else {
                    PhotoTile(image: image, symbol: "person.fill", radius: 18)
                }
            }
            .frame(height: 120)
            HStack {
                Text(name).font(.inter(12, .semibold)).foregroundStyle(p.text)
                Spacer()
                if !sub.isEmpty { Text(sub).font(.inter(10)).foregroundStyle(p.secondary) }
            }
        }
        .padding(8)
        .background(RoundedRectangle(cornerRadius: 22).fill(p.card))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(on ? p.accent : p.cardStroke, lineWidth: on ? 2 : 1))
        .scaleEffect(on ? 1 : 0.97)
        }
        .buttonStyle(PressStyle())
    }
}

/// Glo, the round glowing companion.
struct GloOrb: View {
    @Environment(\.palette) private var p
    var size: CGFloat = 44
    @State private var breathe = false
    var body: some View {
        ZStack {
            Circle().fill(RadialGradient(colors: [p.accent, Color(hex: 0x28C8B4)], center: .center, startRadius: 1, endRadius: size / 1.4))
                .shadow(color: p.accent.opacity(0.6), radius: breathe ? size / 3 : size / 6)
            Image(systemName: "sparkle").font(.system(size: size * 0.42, weight: .bold)).foregroundStyle(Color(hex: 0x0B1208))
                .rotationEffect(.degrees(breathe ? 8 : -8))
        }
        .frame(width: size, height: size)
        .scaleEffect(breathe ? 1.04 : 0.97)
        .onAppear { withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) { breathe = true } }
    }
}

// MARK: 018 Teen mode

struct TeenModeView: View {
    @Environment(\.palette) private var p
    let nav: OnbNav
    var body: some View {
        VStack(spacing: 0) {
            TopBar(title: "Teen mode", onBack: nav.back)
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    PhotoTile(image: "teen_banner", symbol: "sun.horizon.fill", radius: 22).frame(height: 150).stagger(0)
                    Text("Teen mode is on").font(.screenTitle).foregroundStyle(p.text).stagger(1)
                    Text("Because you're under 18, a few things work differently.").font(.body15).foregroundStyle(p.secondary)
                    ForEach(Array([
                        ("Simple streaks", "No pressure, no leaderboards", "flame"),
                        ("Healthy routines", "Sleep, skin, posture and sport", "heart"),
                        ("Private progress photos", "Only on your phone, never shared", "lock")
                    ].enumerated()), id: \.offset) { i, r in
                        Card(padding: 12) { RowItem(icon: r.2, title: r.0, sub: r.1, chevron: false) }.stagger(2 + i)
                    }
                    Card(padding: 12) {
                        Text("No treatments, calorie cutting or body scores. Eat enough and train.")
                            .font(.small).foregroundStyle(p.text)
                    }.stagger(6)
                }
                .padding(20)
            }
        }
        .safeAreaInset(edge: .bottom) { OnbFooter(title: "Continue", action: nav.next) }
    }
}
