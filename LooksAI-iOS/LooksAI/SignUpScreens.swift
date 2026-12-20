import SwiftUI

// Design page, area 1 "Sign up": Welcome (men and women), About you, Your body,
// Goals (men and women), Looks areas (men and women), Muscle groups,
// Plan from your picks and Your week.

// MARK: - Welcome (O0)

struct WelcomeScreen: View {
    @EnvironmentObject var app: AppState
    var onStart: () -> Void
    @State private var zoom = false
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                Palette.bg.ignoresSafeArea()
                VStack(spacing: 0) {
                    Image(app.s.women ? "welcome_hero_w" : "welcome_hero_m")
                        .resizable().scaledToFill()
                        .frame(width: geo.size.width, height: geo.size.height * 0.68 + geo.safeAreaInsets.top)
                        .scaleEffect(zoom ? 1.0 : 1.08)
                        .clipped()
                    Spacer(minLength: 0)
                }
                .ignoresSafeArea(edges: .top)
                LinearGradient(colors: [.clear, Color(hex: 0x05090A).opacity(0.85), Color(hex: 0x05090A)],
                               startPoint: UnitPoint(x: 0.5, y: 0.35), endPoint: UnitPoint(x: 0.5, y: 0.72))
                    .ignoresSafeArea()
                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: 10) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 9, style: .continuous).fill(Color(hex: 0x111615))
                            Image(systemName: "sparkle").font(.system(size: 17, weight: .bold)).foregroundStyle(Color(hex: 0xCEF668))
                        }
                        .frame(width: 36, height: 36)
                        Text("Looks AI").font(.system(size: 20, weight: .bold)).foregroundStyle(.white)
                    }
                    .stagger(0)
                    Spacer()
                    Text("NO FACE SCORES. EVER.")
                        .font(.system(size: 11.5, weight: .heavy)).tracking(0.2)
                        .foregroundStyle(Color(hex: 0x0A1205))
                        .padding(.horizontal, 11).frame(height: 26)
                        .background(Capsule().fill(Color(hex: 0xCEF668)))
                        .stagger(1)
                    Text("Small habits.\nA real glow-up.")
                        .font(.system(size: 40, weight: .bold)).tracking(-1.2)
                        .foregroundStyle(.white)
                        .padding(.top, 14)
                        .stagger(2)
                    Text("Sleep, skin, food, posture and confidence. A few minutes a day, planned around your week.")
                        .font(.system(size: 17)).foregroundStyle(Color(hex: 0xC5CCCB)).lineSpacing(3)
                        .padding(.top, 12)
                        .stagger(3)
                    PrimaryButton(title: "Get started") { onStart() }
                        .padding(.top, 34)
                        .stagger(4)
                    HStack(spacing: 7) {
                        LXIcon(kind: .lock, size: 13, color: Color(hex: 0x9AA3A2), weight: 2)
                        Text("No account needed. Saved on this phone only.").font(.lxSmall).foregroundStyle(Color(hex: 0x9AA3A2))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 14)
                    .padding(.bottom, Metrics.bottomGap)
                }
                .padding(.horizontal, Metrics.side)
                .padding(.top, 10)
            }
        }
        .onAppear { withAnimation(.easeOut(duration: 6)) { zoom = true } }
    }
}

// MARK: - About you (O1)

struct AboutYouScreen: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    @FocusState private var focus: Field?
    enum Field { case name, year }
    @State private var yearText = ""

    var body: some View {
        AuroraScreen {
            VStack(alignment: .leading, spacing: 0) {
                DotHeader(index: 0, showBack: !router.path.isEmpty)
                HeadBlock(eyebrow: "Step 1 of 7", title: "About you", sub: "So your plan fits you. You can change this later in Settings.")
                    .padding(.horizontal, Metrics.side).padding(.top, 22)
                    .stagger(0)
                VStack(spacing: 14) {
                    field(label: "First name", on: focus == .name) {
                        TextField("", text: $app.s.name)
                            .textContentType(.givenName)
                            .focused($focus, equals: .name)
                    }
                    field(label: "Birth year", on: focus == .year) {
                        TextField("", text: $yearText)
                            .keyboardType(.numberPad)
                            .focused($focus, equals: .year)
                            .onChange(of: yearText) { _, v in
                                let digits = String(v.filter(\.isNumber).prefix(4))
                                if digits != v { yearText = digits }
                                if let y = Int(digits), digits.count == 4 { app.s.birthYear = y }
                            }
                    }
                }
                .padding(.horizontal, Metrics.side).padding(.top, 22)
                .stagger(1)
                SectionLabel(text: "Show me tips for")
                    .padding(.horizontal, Metrics.side).padding(.top, 26)
                    .stagger(2)
                PillPicker(options: ["Men", "Women"], selection: Binding(
                    get: { app.s.women ? "Women" : "Men" },
                    set: { app.s.women = $0 == "Women" }), height: 54)
                    .padding(.horizontal, Metrics.side).padding(.top, 10)
                    .stagger(2)
                Text("Changes the lessons, photos and food amounts. Everything else stays the same.")
                    .font(.system(size: 14)).foregroundStyle(Palette.text3).lineSpacing(2)
                    .padding(.horizontal, Metrics.side).padding(.top, 12)
                    .stagger(3)
            }
        } footer: {
            VStack(spacing: 12) {
                PrimaryButton(title: "Continue", enabled: !app.s.name.trimmingCharacters(in: .whitespaces).isEmpty) {
                    focus = nil; router.go(.yourBody)
                }
                LockNote(text: "Saved on this phone only")
            }
        }
        .onAppear { yearText = String(app.s.birthYear) }
    }

    private func field<C: View>(label: String, on: Bool, @ViewBuilder _ c: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label).font(.system(size: 13.5)).foregroundStyle(Palette.text3)
            c().font(.system(size: 21, weight: .semibold)).foregroundStyle(Palette.text).tint(Palette.lime)
        }
        .padding(.horizontal, 18)
        .frame(height: 76)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Palette.isLight ? Palette.card : Color.white.opacity(0.055)))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
            .strokeBorder(on ? Palette.selBorder : (Palette.isLight ? Palette.outline : Color.white.opacity(0.1)), lineWidth: on ? 1.8 : 1))
        .animation(.easeOut(duration: 0.2), value: on)
    }
}

// MARK: - Your body (O1b)

struct YourBodyScreen: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router

    private var activeNote: String {
        switch app.s.active {
        case "Low": return "Low: mostly sitting, little walking."
        case "Some": return "Some: you walk most days, train now and then."
        case "Very": return "Very: you train hard 5 or more days a week."
        default: return "Active: you train or walk a lot, 3 to 4 days a week."
        }
    }

    var body: some View {
        AuroraScreen {
            VStack(alignment: .leading, spacing: 0) {
                DotHeader(index: 1)
                HeadBlock(eyebrow: "Step 2 of 7", title: "Your body", sub: "Sets your daily food and water targets. Skip it and we use a general guide.")
                    .padding(.horizontal, Metrics.side).padding(.top, 22)
                    .stagger(0)
                HStack {
                    Spacer()
                    PillPicker(options: ["cm · kg", "ft · lb"], selection: Binding(
                        get: { app.s.metric ? "cm · kg" : "ft · lb" },
                        set: { app.s.metric = $0 == "cm · kg" }), height: 46)
                        .frame(width: 156)
                }
                .padding(.horizontal, Metrics.side).padding(.top, 20)
                .stagger(1)
                HStack(spacing: 13) {
                    Stepper2(icon: "ruler", label: "Height",
                             value: app.s.metric ? "\(app.s.heightCm)" : feet(app.s.heightCm),
                             unit: app.s.metric ? "cm" : "",
                             minus: { app.s.heightCm = max(120, app.s.heightCm - 1) },
                             plus: { app.s.heightCm = min(230, app.s.heightCm + 1) })
                    Stepper2(icon: "scalemass", label: "Weight",
                             value: app.s.metric ? "\(app.s.weightKg)" : "\(Int(Double(app.s.weightKg) * 2.2046))",
                             unit: app.s.metric ? "kg" : "lb",
                             minus: { app.s.weightKg = max(35, app.s.weightKg - 1) },
                             plus: { app.s.weightKg = min(250, app.s.weightKg + 1) })
                }
                .padding(.horizontal, Metrics.side).padding(.top, 14)
                .stagger(2)
                SectionLabel(text: "How active are you?")
                    .padding(.horizontal, Metrics.side).padding(.top, 26)
                    .stagger(3)
                PillPicker(options: ["Low", "Some", "Active", "Very"], selection: $app.s.active, height: 50)
                    .padding(.horizontal, Metrics.side).padding(.top, 10)
                    .stagger(3)
                Text(activeNote)
                    .font(.system(size: 14)).foregroundStyle(Palette.text3)
                    .padding(.horizontal, Metrics.side).padding(.top, 12)
                    .animation(.easeOut, value: app.s.active)
            }
        } footer: {
            VStack(spacing: 4) {
                PrimaryButton(title: "Continue") { router.go(.workOn) }
                TextLinkButton(title: "Skip for now") { router.go(.workOn) }
                HStack(spacing: 6) {
                    Image(systemName: "info.circle").font(.system(size: 13)).foregroundStyle(Palette.text3)
                    Text("General guidance, not medical advice").font(.lxSmall).foregroundStyle(Palette.text3)
                }
            }
        }
    }

    private func feet(_ cm: Int) -> String {
        let inches = Int((Double(cm) / 2.54).rounded())
        return "\(inches / 12)′\(inches % 12)″"
    }
}

/// Big number with − and + under it (Height and Weight cards).
struct Stepper2: View {
    let icon: String
    let label: String
    let value: String
    let unit: String
    let minus: () -> Void
    let plus: () -> Void
    var body: some View {
        GlassCard(radius: 22) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 7) {
                    Image(systemName: icon).font(.system(size: 13, weight: .semibold)).foregroundStyle(Palette.accentText)
                    Text(label).font(.system(size: 15)).foregroundStyle(Palette.text2)
                }
                HStack(alignment: .firstTextBaseline, spacing: 5) {
                    Text(value).font(.system(size: 46, weight: .bold)).tracking(-1.5).foregroundStyle(Palette.text)
                        .contentTransition(.numericText()).monospacedDigit()
                    Text(unit).font(.system(size: 18, weight: .medium)).foregroundStyle(Palette.text2)
                }
                .padding(.top, 6)
                HStack {
                    round("minus", minus)
                    Spacer()
                    round("plus", plus)
                }
                .padding(.top, 12)
            }
            .padding(18)
        }
    }
    private func round(_ s: String, _ a: @escaping () -> Void) -> some View {
        Button { Haptic.tap(); withAnimation(.snappy(duration: 0.2)) { a() } } label: {
            Image(systemName: s).font(.system(size: 16, weight: .medium)).foregroundStyle(Palette.text)
                .frame(width: 40, height: 40)
                .background(Circle().fill(Palette.isLight ? Palette.card2 : Color.white.opacity(0.06)))
                .overlay(Circle().strokeBorder(Palette.isLight ? Palette.outline : Color.white.opacity(0.14), lineWidth: 1))
        }
        .buttonStyle(PressStyle(scale: 0.9))
    }
}

// MARK: - Goals (O2): "What do you want to work on?"

struct WorkOnScreen: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router

    private var tiles: [(String, String, String)] {
        let w = app.s.women
        return [("sleep", "Sleep", "Rested, less puffy"),
                ("skin", "Skin", w ? "Clear, calm skin" : "Clear, even skin"),
                ("food", "Food", w ? "Energy that lasts" : "Protein, no fuss"),
                ("posture", "Posture", w ? "Neck and shoulders" : "Stand taller"),
                ("confidence", "Confidence", w ? "Take up space" : "Speak up more"),
                ("water", "Water", w ? "2 litres, easy" : "3 litres, easy")]
    }

    var body: some View {
        AuroraScreen {
            VStack(alignment: .leading, spacing: 0) {
                DotHeader(index: 2)
                HeadBlock(eyebrow: "Step 3 of 7", title: "What do you want to work on?", sub: "Pick any. We start with 3 small wins and add more as they stick.")
                    .padding(.horizontal, Metrics.side).padding(.top, 22)
                    .stagger(0)
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 13), GridItem(.flexible(), spacing: 13)], spacing: 13) {
                    ForEach(Array(tiles.enumerated()), id: \.offset) { i, t in
                        PhotoTile(image: "wo_\(t.0)" + (app.s.women ? "_w" : ""), title: t.1, sub: t.2, on: app.s.workOn.contains(t.0)) {
                            toggle(t.0)
                        }
                        .stagger(1 + i / 2)
                    }
                }
                .padding(.horizontal, Metrics.side).padding(.top, 22)
            }
        } footer: {
            PrimaryButton(title: "Continue · \(app.s.workOn.count) picked", enabled: !app.s.workOn.isEmpty) { router.go(.lookAreas) }
        }
    }

    private func toggle(_ id: String) {
        if let i = app.s.workOn.firstIndex(of: id) { app.s.workOn.remove(at: i) } else { app.s.workOn.append(id) }
    }
}

// MARK: - Looks areas (O2b)

struct LookAreasScreen: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    @State private var full = false

    private var tiles: [(String, String, String)] {
        app.s.women
        ? [("skin", "Skin", "Clear, calm, glowing"), ("brows", "Brows", "Fuller, shaped"),
           ("jaw", "Jaw and face", "Less puffy, defined"), ("hair", "Hair", "Shape and shine"),
           ("leaner", "Get leaner", "Lighter face"), ("style", "Style", "Colours that suit you")]
        : [("jaw", "Jaw and face", "Defined, less puffy"), ("skin", "Skin", "Clear, even skin"),
           ("hair", "Hair", "A cut that suits you"), ("brows", "Brows and beard", "Neat lines"),
           ("neck", "Neck and posture", "Stand taller"), ("style", "Style", "Outfits that work")]
    }

    var body: some View {
        AuroraScreen {
            VStack(alignment: .leading, spacing: 0) {
                DotHeader(index: 3)
                HeadBlock(eyebrow: "Step 4 of 7", title: "Which looks do you want to work on?", sub: "Pick up to 4. Your plan and your Glow-up start here.")
                    .padding(.horizontal, Metrics.side).padding(.top, 22)
                    .stagger(0)
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 13), GridItem(.flexible(), spacing: 13)], spacing: 13) {
                    ForEach(Array(tiles.enumerated()), id: \.offset) { i, t in
                        PhotoTile(image: "ar_\(t.0)" + (app.s.women ? "_w" : ""), title: t.1, sub: t.2, on: app.s.areas.contains(t.0)) {
                            toggle(t.0)
                        }
                        .stagger(1 + i / 2)
                    }
                }
                .padding(.horizontal, Metrics.side).padding(.top, 22)
            }
        } footer: {
            PrimaryButton(title: "Continue · \(app.s.areas.count) picked", enabled: !app.s.areas.isEmpty) { router.go(.muscles) }
        }
        .toast(Binding(get: { full ? "You can pick up to 4" : nil }, set: { if $0 == nil { full = false } }))
    }

    private func toggle(_ id: String) {
        if let i = app.s.areas.firstIndex(of: id) { app.s.areas.remove(at: i) }
        else if app.s.areas.count < 4 { app.s.areas.append(id) }
        else { Haptic.medium(); full = true }
    }
}

// MARK: - Muscle groups (O2c)

struct MusclesScreen: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    private let items: [(String, String, String, String)] = [
        ("chest", "Chest", "Push-ups to bench", "figure.strengthtraining.traditional"),
        ("shoulders", "Shoulders", "Wider frame", "figure.arms.open"),
        ("arms", "Arms", "Biceps and triceps", "dumbbell"),
        ("back", "Back", "Posture and width", "figure.rower"),
        ("core", "Core", "Abs and obliques", "figure.core.training"),
        ("legs", "Legs and glutes", "Strength and balance", "figure.step.training"),
        ("neck", "Neck", "Thicker, steadier", "figure.mind.and.body"),
        ("mobility", "Mobility", "Hips and shoulders", "figure.flexibility")]

    var body: some View {
        AuroraScreen {
            VStack(alignment: .leading, spacing: 0) {
                DotHeader(index: 4)
                HeadBlock(eyebrow: "Step 5 of 7", title: "Which muscles do you want to build?", sub: "Pick any. We add short workouts for them. Skip if training isn’t for you.")
                    .padding(.horizontal, Metrics.side).padding(.top, 22)
                    .stagger(0)
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 13), GridItem(.flexible(), spacing: 13)], spacing: 13) {
                    ForEach(Array(items.enumerated()), id: \.offset) { i, m in
                        MuscleTile(title: m.1, sub: m.2, symbol: m.3, on: app.s.muscles.contains(m.0)) {
                            if let k = app.s.muscles.firstIndex(of: m.0) { app.s.muscles.remove(at: k) } else { app.s.muscles.append(m.0) }
                        }
                        .stagger(1 + i / 2)
                    }
                }
                .padding(.horizontal, Metrics.side).padding(.top, 20)
                SectionLabel(text: "Where do you train?")
                    .padding(.horizontal, Metrics.side).padding(.top, 24)
                PillPicker(options: ["Gym", "Home", "Both"], selection: $app.s.trainAt, height: 50)
                    .padding(.horizontal, Metrics.side).padding(.top, 10)
            }
        } footer: {
            VStack(spacing: 2) {
                PrimaryButton(title: app.s.muscles.isEmpty ? "Continue" : "Continue · \(app.s.muscles.count) picked") { router.go(.planFromPicks) }
                TextLinkButton(title: "Skip, no workouts") { app.s.muscles = []; router.go(.planFromPicks) }
            }
        }
    }
}

struct MuscleTile: View {
    let title: String
    let sub: String
    let symbol: String
    let on: Bool
    let action: () -> Void
    @State private var pop = false
    var body: some View {
        Button {
            Haptic.tap()
            withAnimation(.timingCurve(0.3, 1.6, 0.5, 1, duration: 0.3)) { pop = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { withAnimation(.spring(response: 0.3)) { pop = false } }
            action()
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top) {
                    IconChip(system: symbol, color: on ? Palette.accentText : Palette.text2, size: 42)
                    Spacer()
                    RadioDot(on: on, size: 25).scaleEffect(pop && on ? 1.15 : 1)
                }
                Spacer(minLength: 10)
                Text(title).font(.system(size: 18, weight: .semibold)).foregroundStyle(Palette.text)
                Text(sub).font(.system(size: 13.5)).foregroundStyle(Palette.text3).padding(.top, 6)
            }
            .padding(16)
            .frame(height: 134)
            .background(RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(on ? Palette.limeDim.opacity(Palette.isLight ? 1 : 0.55) : (Palette.isLight ? Palette.card : Color.white.opacity(0.05))))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(on ? Palette.selBorder : (Palette.isLight ? Palette.outline : Color.white.opacity(0.09)), lineWidth: on ? 2 : 1))
            .scaleEffect(pop ? 0.98 : 1)
        }
        .buttonStyle(PressStyle(scale: 0.98))
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: on)
    }
}

// MARK: - Plan from your picks (O2d): "Here's your first week"

struct PlanFromPicksScreen: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router

    private struct Block: Identifiable { let id: String; let eyebrow: String; let title: String; let image: String; let rows: [(String, String)] }

    private var blocks: [Block] {
        let w = app.s.women ? "_w" : ""
        var out: [Block] = []
        let areaRows: [String: (String, [(String, String)])] = [
            "jaw": ("Jaw and face", [("Chin tucks", "2 min a day"), ("Less salt after 6 PM", "Every day"), ("Gua sha", "3 min, 3 days")]),
            "skin": ("Skin", [("Morning: cleanse, SPF", "2 min"), ("Night: retinol", "Mon, Wed, Fri")]),
            "hair": ("Hair", [(app.s.women ? "Trim and shape" : "Barber: crop + low fade", "Week 2"), ("Styling lesson", "4 min")]),
            "brows": (app.s.women ? "Brows" : "Brows and beard", [(app.s.women ? "Brow serum at night" : "Beard line every 3 days", "1 min"), ("Shaping lesson", "3 min")]),
            "neck": ("Neck and posture", [("Wall angels", "2 min a day"), ("Desk check", "30 sec")]),
            "style": ("Style", [("Your colours lesson", "5 min"), ("Three outfits that work", "Week 3")]),
            "leaner": ("Get leaner", [("Daily walk", "20 min"), ("Protein at breakfast", "Every day")])]
        for a in app.s.areas {
            if let r = areaRows[a] {
                out.append(Block(id: a, eyebrow: "You picked", title: r.0, image: "ar_\(a)\(w)", rows: r.1))
            }
        }
        if !app.s.muscles.isEmpty {
            let names = app.s.muscles.map { $0.capitalized }.joined(separator: ", ").lowercased().capitalizedFirst
            out.append(Block(id: "muscles", eyebrow: "Muscles", title: names, image: "standtall",
                             rows: [("Upper body A", "Mon · 40 min"), ("Upper body B", "Wed · 40 min"), ("Mobility", "Sat · 15 min")]))
        }
        return out
    }

    var body: some View {
        AuroraScreen {
            VStack(alignment: .leading, spacing: 0) {
                DotHeader(index: 5)
                HeadBlock(eyebrow: "Built from your answers", title: "Here’s your first week", sub: "Every quest comes from something you picked. Change anything later.")
                    .padding(.horizontal, Metrics.side).padding(.top, 22)
                    .stagger(0)
                VStack(spacing: 14) {
                    ForEach(Array(blocks.enumerated()), id: \.element.id) { i, b in
                        GlassCard {
                            VStack(alignment: .leading, spacing: 0) {
                                HStack(spacing: 13) {
                                    Image(b.image).resizable().scaledToFill().frame(width: 48, height: 48)
                                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    VStack(alignment: .leading, spacing: 2) {
                                        Eyebrow(text: b.eyebrow)
                                        Text(b.title).font(.system(size: 18, weight: .bold)).foregroundStyle(Palette.text).lineLimit(1).minimumScaleFactor(0.8)
                                    }
                                }
                                VStack(spacing: 11) {
                                    ForEach(Array(b.rows.enumerated()), id: \.offset) { _, r in
                                        HStack {
                                            Text(r.0).font(.system(size: 16)).foregroundStyle(Palette.text)
                                            Spacer()
                                            Text(r.1).font(.system(size: 14)).foregroundStyle(Palette.text3)
                                        }
                                    }
                                }
                                .padding(.top, 14)
                            }
                            .padding(18)
                        }
                        .stagger(1 + i)
                    }
                }
                .padding(.horizontal, Metrics.side).padding(.top, 20)
            }
        } footer: {
            PrimaryButton(title: "Looks good") { router.go(.yourWeek) }
        }
    }
}

extension String {
    var capitalizedFirst: String { String(self.prefix(1)).uppercased() + String(self.dropFirst()) }
}

// MARK: - Your week (L1)

struct YourWeekScreen: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    @State private var openDay: String? = nil
    private let days: [(String, [(String, String)])] = [
        ("Mon", [("clock", "Work 9 to 5"), ("dumbbell", "Gym 6 PM")]),
        ("Tue", [("clock", "Work 9 to 5")]),
        ("Wed", [("clock", "Work 9 to 5"), ("dumbbell", "Gym 6 PM")]),
        ("Thu", [("clock", "Work 9 to 5")]),
        ("Fri", [("clock", "Work 9 to 3"), ("dumbbell", "Gym 4 PM")]),
        ("Sat", [("sun.max", "Free")]),
        ("Sun", [("sun.max", "Free"), ("list.clipboard", "Prep + check-in")])]

    private var today: String {
        let f = DateFormatter(); f.dateFormat = "EEE"; return f.string(from: Date())
    }

    var body: some View {
        AuroraScreen {
            VStack(alignment: .leading, spacing: 0) {
                DotHeader(index: 2, count: 5)
                HeadBlock(eyebrow: "Step 3 of 5", title: "What does your week look like?", sub: "We fit quests around your days, so busy days get a lighter plan.")
                    .padding(.horizontal, Metrics.side).padding(.top, 22)
                    .stagger(0)
                GlassCard {
                    VStack(spacing: 0) {
                        ForEach(Array(days.enumerated()), id: \.offset) { i, d in
                            Button { Haptic.tap(); withAnimation(.spring(response: 0.35)) { openDay = openDay == d.0 ? nil : d.0 } } label: {
                                HStack(spacing: 8) {
                                    Text(d.0).font(.system(size: 15, weight: .bold))
                                        .foregroundStyle(d.0 == today ? Palette.limeText : Palette.accentText)
                                        .frame(width: 44, height: 44)
                                        .background(RoundedRectangle(cornerRadius: 13, style: .continuous)
                                            .fill(d.0 == today ? Palette.lime : Palette.limeDim.opacity(Palette.isLight ? 1 : 0.6)))
                                    ForEach(Array(d.1.enumerated()), id: \.offset) { _, c in
                                        HStack(spacing: 5) {
                                            Image(systemName: c.0).font(.system(size: 11))
                                            Text(c.1).font(.system(size: 13.5)).lineLimit(1)
                                        }
                                        .fixedSize()
                                        .foregroundStyle(Palette.text)
                                        .padding(.horizontal, 9).frame(height: 30)
                                        .background(Capsule().fill(Palette.isLight ? Palette.card2 : Color.white.opacity(0.07)))
                                        .overlay(Capsule().strokeBorder(Palette.isLight ? Palette.outline : Color.white.opacity(0.12), lineWidth: 1))
                                    }
                                    Spacer(minLength: 0)
                                    Image(systemName: "chevron.right").font(.system(size: 14, weight: .semibold)).foregroundStyle(Palette.text3)
                                        .rotationEffect(.degrees(openDay == d.0 ? 90 : 0))
                                }
                                .padding(.horizontal, 16).frame(height: 72)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            if openDay == d.0 {
                                Text(d.1.contains { $0.1.hasPrefix("Gym") } ? "Busy day. You get 3 short quests and your workout." : "Lighter day. You get 4 quests, about 12 minutes.")
                                    .font(.system(size: 14)).foregroundStyle(Palette.text2)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.horizontal, 16).padding(.bottom, 14)
                                    .transition(.opacity.combined(with: .move(edge: .top)))
                            }
                            if i < days.count - 1 { RowDivider(inset: 16) }
                        }
                    }
                }
                .padding(.horizontal, Metrics.side).padding(.top, 20)
                .stagger(1)
                GlassCard {
                    ToggleRow(title: "My weeks change a lot", sub: "Shifts, rotations or on-call", on: $app.s.weekChangesALot)
                }
                .padding(.horizontal, Metrics.side).padding(.top, 14)
                .stagger(2)
            }
        } footer: {
            PrimaryButton(title: "Save my week") { Haptic.success(); router.home() }
        }
    }
}
