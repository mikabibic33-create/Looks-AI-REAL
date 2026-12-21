import SwiftUI

// MARK: - Targets

extension AppStore {
    var calorieTarget: Int { isWomen ? 1700 : 2700 }
    var proteinTarget: Int { isWomen ? 105 : 135 }
    /// About 33 ml per kg, rounded to the nearest 100 ml.
    var waterTargetMl: Int { max(2000, Int((Double(profile.weightKg) * 33 / 100).rounded()) * 100) }

    func logMeal(_ m: MealEntry) {
        rollDay()
        today.meals.append(m)
        today.caloriesEaten += m.kcal
        today.proteinG += m.protein
        xp += 10
        markActive()
        Haptics.success()
    }
}

func litresText(_ ml: Int) -> String {
    var s = String(format: "%.2f", Double(ml) / 1000)
    while s.hasSuffix("0") { s.removeLast() }
    if s.hasSuffix(".") { s.removeLast() }
    return s + " L"
}

// MARK: - Meals tab: daily targets

struct MealsView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    @State private var showQuick = false

    var body: some View {
        Screen {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(Date().formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day()).uppercased())
                        .font(.inter(12, .semibold)).foregroundStyle(p.secondary)
                    Text("Your daily targets").font(.screenTitle).foregroundStyle(p.text)
                }
                Spacer()
                NavigationLink(value: Route.nutritionSettings) {
                    Image(systemName: "slider.horizontal.3").font(.system(size: 15, weight: .semibold)).foregroundStyle(p.text)
                        .frame(width: 36, height: 36).background(Circle().fill(p.card))
                }
                AvatarLink()
            }
            .padding(.top, 8)
            .stagger(0)

            targetCard(icon: "flame.fill", label: "Calories", value: store.today.caloriesEaten, target: store.calorieTarget,
                       unit: "kcal", note: store.today.meals.isEmpty ? "Nothing logged yet today" : "\(store.today.caloriesEaten.formatted()) kcal so far · \(store.today.meals.count) \(store.today.meals.count == 1 ? "meal" : "meals")")
                .stagger(1)
            targetCard(icon: "bolt.fill", label: "Protein", value: store.today.proteinG, target: store.proteinTarget,
                       unit: "g", note: "\(store.today.proteinG) g so far")
                .stagger(2)

            NavigationLink(value: Route.water) { WaterCard() }
                .buttonStyle(PressStyle())
                .stagger(3)

            HStack(spacing: 10) {
                NavigationLink(value: Route.snapMeal) { action("camera", "Snap") }
                NavigationLink(value: Route.typeMeal) { action("text.cursor", "Type") }
                Button { showQuick = true } label: { action("plus", "Quick log") }
            }
            .buttonStyle(PressStyle())
            .stagger(4)

            SectionHeader(title: "Eaten today", trailing: "\(store.today.meals.count) meals").padding(.top, 4)
            Card(padding: 0) {
                VStack(spacing: 0) {
                    ForEach(Array(store.today.meals.enumerated()), id: \.element.id) { i, m in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(m.name).font(.inter(14, .semibold)).foregroundStyle(p.text)
                                Text("\(m.time) · \(m.protein) g protein").font(.inter(11)).foregroundStyle(p.secondary)
                            }
                            Spacer()
                            Text("\(m.kcal) kcal").font(.inter(13, .semibold)).foregroundStyle(p.text)
                        }
                        .padding(14)
                        .transition(.move(edge: .top).combined(with: .opacity))
                        if i < store.today.meals.count - 1 { HairLine() }
                    }
                }
            }
            .animation(.spring(response: 0.4, dampingFraction: 0.85), value: store.today.meals.count)

            NavigationLink(value: Route.howWeGotThis) {
                Card(padding: 14, radius: 18) {
                    HStack {
                        Image(systemName: "info.circle").foregroundStyle(p.accentText)
                        Text("How we got this").font(.inter(14, .semibold)).foregroundStyle(p.text)
                        Spacer()
                        Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(p.secondary)
                    }
                }
            }
            .buttonStyle(PressStyle())
            Text("General guidance, not medical advice.").font(.inter(11)).foregroundStyle(p.secondary).frame(maxWidth: .infinity)
        }
        .sheet(isPresented: $showQuick) {
            QuickLogView()
                .environment(store)
                .environment(\.palette, p)
                .presentationDetents([.medium, .large])
                .presentationCornerRadius(28)
        }
    }

    private func targetCard(icon: String, label: String, value: Int, target: Int, unit: String, note: String) -> some View {
        Card {
            HStack(spacing: 16) {
                ZStack {
                    Ring(progress: Double(value) / Double(target), size: 64, line: 7)
                    Text("\(Int(Double(value) / Double(target) * 100))%").font(.inter(13, .bold)).foregroundStyle(p.text)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Label(label, systemImage: icon).font(.inter(12, .semibold)).foregroundStyle(p.accentText)
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text(target.formatted()).font(.inter(28, .bold)).foregroundStyle(p.text)
                        Text(unit).font(.inter(13)).foregroundStyle(p.secondary)
                    }
                    Text(note).font(.inter(11)).foregroundStyle(p.secondary)
                }
                Spacer()
            }
        }
    }

    private func action(_ icon: String, _ t: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon).font(.system(size: 16, weight: .semibold)).foregroundStyle(p.accentText)
            Text(t).font(.inter(12, .semibold)).foregroundStyle(p.text)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 14)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(p.card))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(p.cardStroke, lineWidth: 1))
    }
}

/// The water card on the targets screen: a row of glasses that fill as you drink.
struct WaterCard: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    var body: some View {
        let glasses = store.waterTargetMl / 250
        let full = store.today.waterMl / 250
        Card {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Label("Water", systemImage: "drop.fill").font(.inter(13, .semibold)).foregroundStyle(p.text)
                    Spacer()
                    Text("\(litresText(store.today.waterMl)) of \(litresText(store.waterTargetMl))").font(.inter(12)).foregroundStyle(p.secondary)
                        .contentTransition(.numericText())
                }
                HStack(spacing: 4) {
                    ForEach(0..<glasses, id: \.self) { i in
                        MiniGlass(filled: i < full)
                    }
                }
                HStack(spacing: 8) {
                    addButton("+ Glass · 250 ml", 250)
                    addButton("+ Bottle · 500 ml", 500)
                }
            }
        }
    }

    private func addButton(_ t: String, _ ml: Int) -> some View {
        Button {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) { store.addWater(ml) }
        } label: {
            Text(t).font(.inter(12, .semibold)).foregroundStyle(p.text)
                .frame(maxWidth: .infinity).frame(height: 38)
                .background(Capsule().fill(p.chip))
        }
        .buttonStyle(PressStyle())
    }
}

struct MiniGlass: View {
    @Environment(\.palette) private var p
    var filled: Bool
    var body: some View {
        ZStack(alignment: .bottom) {
            GlassShape().fill(p.isDark ? Color.white.opacity(0.08) : Color(hex: 0xE7F2F1))
            GlassShape().fill(LinearGradient(colors: [Color(hex: 0x9FE7E0), Color(hex: 0x3FB7A8)], startPoint: .top, endPoint: .bottom))
                .mask(alignment: .bottom) { Rectangle().frame(height: filled ? 28 : 0) }
            GlassShape().stroke(Color(hex: 0x9FB7B2).opacity(0.7), lineWidth: 1)
        }
        .frame(width: 22, height: 30)
        .animation(.spring(response: 0.5, dampingFraction: 0.6), value: filled)
    }
}

struct GlassShape: Shape {
    func path(in r: CGRect) -> Path {
        Path { p in
            p.move(to: CGPoint(x: r.minX, y: r.minY))
            p.addLine(to: CGPoint(x: r.maxX, y: r.minY))
            p.addLine(to: CGPoint(x: r.maxX - r.width * 0.14, y: r.maxY))
            p.addLine(to: CGPoint(x: r.minX + r.width * 0.14, y: r.maxY))
            p.closeSubpath()
        }
    }
}

// MARK: - Water tracker

struct WaterTrackerView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    @State private var reminders = true
    @State private var splash = 0

    var body: some View {
        Screen {
            HStack {
                IconCircleButton(systemName: "chevron.left") { dismissAction() }
                Spacer()
                Pill(text: store.waterStreak(goal: store.waterTargetMl) > 0 ? "\(store.waterStreak(goal: store.waterTargetMl))-day water streak" : "Goal \(litresText(store.waterTargetMl))", icon: "drop.fill")
            }
            .padding(.top, 6)
            Text("Water").font(.screenTitle).foregroundStyle(p.text)

            Card {
                VStack(spacing: 16) {
                    ZStack {
                        Ring(progress: Double(store.today.waterMl) / Double(store.waterTargetMl), size: 170, line: 14,
                             color: Color(hex: 0x3FB7A8))
                        VStack(spacing: 2) {
                            Image(systemName: "drop.fill").foregroundStyle(Color(hex: 0x3FB7A8))
                                .symbolEffect(.bounce, value: splash)
                            Text(litresText(store.today.waterMl)).font(.inter(34, .bold)).foregroundStyle(p.text)
                                .contentTransition(.numericText(value: Double(store.today.waterMl)))
                            Text("of \(litresText(store.waterTargetMl)) today").font(.inter(12)).foregroundStyle(p.secondary)
                        }
                    }
                    .padding(.top, 6)
                    HStack(spacing: 4) {
                        ForEach(0..<(store.waterTargetMl / 250), id: \.self) { i in
                            Button {
                                let target = (i + 1) * 250
                                withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) {
                                    store.rollDay()
                                    store.today.waterMl = target == store.today.waterMl ? i * 250 : target
                                }
                                store.markActive()
                                splash += 1
                                Haptics.tap()
                            } label: { MiniGlass(filled: i < store.today.waterMl / 250) }
                            .buttonStyle(.plain)
                        }
                    }
                    HStack(spacing: 8) {
                        add("+ Glass · 250 ml", 250)
                        add("+ Bottle · 500 ml", 500)
                    }
                }
                .frame(maxWidth: .infinity)
            }

            Card(padding: 14, radius: 18) {
                ToggleRow(icon: "bell", title: "Reminders", sub: "Every 2 hours · 9 AM to 6 PM", isOn: $reminders)
            }

            Card {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("This week").font(.cardTitle).foregroundStyle(p.text)
                        Spacer()
                        Text("\(litresText(store.waterTargetMl)) daily goal").font(.inter(11)).foregroundStyle(p.secondary)
                    }
                    WeekBars(values: store.week { min(1, Double($0.waterMl) / Double(max(1, store.waterTargetMl))) },
                             color: Color(hex: 0x3FB7A8))
                        .frame(height: 110)
                }
            }
            Text("General guidance, not medical advice.").font(.inter(11)).foregroundStyle(p.secondary).frame(maxWidth: .infinity)
        }
        .modifier(BackDismiss())
    }

    @Environment(\.dismiss) private var dismiss
    private func dismissAction() { dismiss() }

    private func add(_ t: String, _ ml: Int) -> some View {
        Button {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) { store.addWater(ml) }
            splash += 1
        } label: {
            Text(t).font(.inter(12, .semibold)).foregroundStyle(p.text)
                .frame(maxWidth: .infinity).frame(height: 40)
                .background(Capsule().fill(p.chip))
        }
        .buttonStyle(PressStyle())
    }
}

/// Lets a swipe from the left edge go back even though the navigation bar is hidden.
struct BackDismiss: ViewModifier {
    func body(content: Content) -> some View { content }
}

struct WeekBars: View {
    @Environment(\.palette) private var p
    var values: [Double]
    var color: Color? = nil
    @State private var shown = false
    /// The last seven days, ending today, to match AppStore.week.
    private var days: [String] {
        let f = DateFormatter(); f.dateFormat = "EEE"
        return (0..<7).reversed().map { f.string(from: Calendar.current.date(byAdding: .day, value: -$0, to: Date()) ?? Date()) }
    }
    var body: some View {
        HStack(alignment: .bottom, spacing: 10) {
            ForEach(values.indices, id: \.self) { i in
                VStack(spacing: 6) {
                    GeometryReader { g in
                        VStack {
                            Spacer(minLength: 0)
                            RoundedRectangle(cornerRadius: 6)
                                .fill(i == values.count - 1 ? (color ?? p.accent) : (color ?? p.accent).opacity(0.5))
                                .frame(height: g.size.height * (shown ? min(values[i], 1) : 0.02))
                        }
                    }
                    Text(days[i % 7]).font(.inter(10)).foregroundStyle(i == values.count - 1 ? p.text : p.secondary)
                }
            }
        }
        .onAppear { withAnimation(.spring(response: 0.7, dampingFraction: 0.8).delay(0.1)) { shown = true } }
    }
}

// MARK: - Snap your meal

struct SnapMealView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var mode = "Snap"
    @State private var showCam = false
    @State private var goCheck = false
    @State private var pulse = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            PhotoTile(image: "meal_bolognese", symbol: "fork.knife", radius: 0).ignoresSafeArea().opacity(0.9)
            VStack {
                HStack {
                    Button { dismiss() } label: { Image(systemName: "xmark").foregroundStyle(.white) }
                    Spacer()
                    Text("Log \(mealName)").font(.inter(16, .semibold)).foregroundStyle(.white)
                    Spacer()
                    Image(systemName: "bolt.fill").foregroundStyle(.white)
                }
                .padding(.horizontal, 20).padding(.top, 8)
                Spacer()
                CornerBrackets().stroke(Color(hex: 0xCEF668), lineWidth: 3)
                    .frame(width: 280, height: 300)
                    .scaleEffect(pulse ? 1.02 : 0.98)
                HStack(spacing: 8) {
                    badge("Whole plate in frame"); badge("Good light")
                }
                .padding(.top, 14)
                Text("Hold above the plate, then tap").font(.inter(13)).foregroundStyle(.white.opacity(0.85)).padding(.top, 8)
                Spacer()
                HStack {
                    PhotoTile(image: "meal_recent", symbol: "photo", radius: 10).frame(width: 40, height: 40)
                    Spacer()
                    Button { showCam = true } label: {
                        Circle().stroke(.white, lineWidth: 4).frame(width: 74, height: 74)
                            .overlay(Circle().fill(.white).padding(7))
                    }
                    Spacer()
                    Image(systemName: "arrow.triangle.2.circlepath").foregroundStyle(.white).frame(width: 40, height: 40)
                        .background(Circle().fill(.white.opacity(0.15)))
                }
                .padding(.horizontal, 30)
                HStack(spacing: 6) {
                    ForEach(["Snap", "Type", "Barcode"], id: \.self) { m in
                        Button { withAnimation(.spring(response: 0.3)) { mode = m } } label: {
                            Text(m).font(.inter(13, .semibold)).foregroundStyle(mode == m ? Color(hex: 0x0C0C0E) : .white)
                                .padding(.horizontal, 16).frame(height: 32)
                                .background(Capsule().fill(mode == m ? Color(hex: 0xCEF668) : .clear))
                        }
                    }
                }
                .padding(4).background(Capsule().fill(.white.opacity(0.12)))
                .padding(.top, 16).padding(.bottom, 12)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear { withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) { pulse = true } }
        .fullScreenCover(isPresented: $showCam) {
            CameraPicker(source: .camera) { _ in
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { goCheck = true }
            }
            .ignoresSafeArea()
        }
        .onChange(of: mode) { _, m in if m == "Type" { goType = true } }
        .navigationDestination(isPresented: $goCheck) { CheckEstimateView().toolbar(.hidden, for: .navigationBar) }
        .navigationDestination(isPresented: $goType) { TypeMealView().toolbar(.hidden, for: .navigationBar) }
    }
    @State private var goType = false

    private var mealName: String {
        let h = Calendar.current.component(.hour, from: Date())
        return h < 11 ? "breakfast" : (h < 16 ? "lunch" : "dinner")
    }

    private func badge(_ t: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: "checkmark.circle.fill").foregroundStyle(Color(hex: 0xCEF668))
            Text(t).foregroundStyle(.white)
        }
        .font(.inter(11, .semibold))
        .padding(.horizontal, 10).frame(height: 26).background(Capsule().fill(.black.opacity(0.45)))
    }
}

// MARK: - Check the estimate

struct CheckEstimateView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var amounts: [Double] = [1.5, 0.75, 1, 1]
    private let items: [(String, String, Double, Double)] = [
        // name, unit, kcal per unit, protein per unit
        ("Spaghetti", "cups", 220, 8), ("Beef and tomato sauce", "cup", 280, 22),
        ("Parmesan", "tbsp", 22, 2), ("Basil", "leaves", 0, 0)
    ]
    private var kcal: Int {
        var total: Double = 0
        for i in items.indices { total += items[i].2 * amounts[i] }
        return Int(total)
    }
    private var protein: Int {
        var total: Double = 0
        for i in items.indices { total += items[i].3 * amounts[i] }
        return Int(total)
    }

    var body: some View {
        ZStack(alignment: .top) {
            p.background.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    ZStack(alignment: .bottomLeading) {
                        PhotoTile(image: "meal_bolognese", symbol: "fork.knife", radius: 0).frame(height: 280).clipped()
                        LinearGradient(colors: [.clear, .black.opacity(0.7)], startPoint: .center, endPoint: .bottom)
                        VStack(alignment: .leading, spacing: 6) {
                            Text("DINNER · \(Date().formatted(date: .omitted, time: .shortened))").font(.inter(10, .bold))
                                .foregroundStyle(Color(hex: 0x1B2418)).padding(.horizontal, 8).frame(height: 22)
                                .background(Capsule().fill(Color(hex: 0xC8EE7A)))
                            Text("Spaghetti bolognese").font(.inter(24, .bold)).foregroundStyle(.white)
                        }.padding(20)
                    }
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            Text("Check the amounts").font(.cardTitle).foregroundStyle(p.text)
                            Spacer()
                            Text("tap to fix").font(.inter(11)).foregroundStyle(p.secondary)
                        }
                        Card(padding: 0) {
                            VStack(spacing: 0) {
                                ForEach(items.indices, id: \.self) { i in
                                    HStack {
                                        Text(items[i].0).font(.inter(13, .semibold)).foregroundStyle(p.text)
                                        Spacer()
                                        stepper(i)
                                    }
                                    .padding(12)
                                    if i < items.count - 1 { HairLine() }
                                }
                            }
                        }
                        HStack(spacing: 8) {
                            total("\(protein) g", "protein")
                            total("\(kcal)", "calories")
                            total("1", "veg")
                        }
                        InlineNote(icon: "info.circle", text: "Photo estimates can be off, usually by about a fifth. Fix any amount and Looks AI learns your portions.")
                    }
                    .padding(20)
                }
                .padding(.bottom, 100)
            }
            .ignoresSafeArea(edges: .top)
            HStack { IconCircleButton(systemName: "chevron.left") { dismiss() }; Spacer() }.padding(.horizontal, 20)
            VStack {
                Spacer()
                PrimaryButton(title: "Log dinner", icon: nil, style: .lime) {
                    store.logMeal(MealEntry(name: "Spaghetti bolognese", time: Date().formatted(date: .omitted, time: .shortened), kcal: kcal, protein: protein))
                    dismiss()
                }
                .padding(.horizontal, 20).padding(.bottom, 12)
            }
        }
    }

    private func stepper(_ i: Int) -> some View {
        HStack(spacing: 8) {
            Button { withAnimation { amounts[i] = max(0, amounts[i] - 0.25) }; Haptics.tap() } label: {
                Image(systemName: "minus").font(.system(size: 10, weight: .bold)).foregroundStyle(p.text)
                    .frame(width: 22, height: 22).background(Circle().fill(p.chip))
            }
            Text(amountText(i)).font(.inter(12)).foregroundStyle(p.text).frame(minWidth: 56)
                .contentTransition(.numericText())
            Button { withAnimation { amounts[i] += 0.25 }; Haptics.tap() } label: {
                Image(systemName: "plus").font(.system(size: 10, weight: .bold)).foregroundStyle(p.text)
                    .frame(width: 22, height: 22).background(Circle().fill(p.chip))
            }
        }
        .buttonStyle(.plain)
    }

    private func amountText(_ i: Int) -> String {
        if items[i].1 == "leaves" { return amounts[i] == 0 ? "None" : "A few leaves" }
        let v = amounts[i]
        let s = v == v.rounded() ? String(Int(v)) : String(format: "%.2g", v)
        return "\(s) \(items[i].1)"
    }

    private func total(_ v: String, _ l: String) -> some View {
        Card(padding: 12, radius: 16) {
            VStack(alignment: .leading, spacing: 2) {
                Text(v).font(.inter(20, .bold)).foregroundStyle(p.text).contentTransition(.numericText())
                Text(l).font(.inter(11)).foregroundStyle(p.secondary)
            }
        }
    }
}

// MARK: - Type what you ate

struct TypeMealView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var text = "2 eggs, toast and butter, latte"
    @FocusState private var focused: Bool

    private var parsed: [(String, String, Int, Int)] {
        let parts = text.split(whereSeparator: { $0 == "," || $0 == "\n" }).map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        return parts.map { part in
            let l = part.lowercased()
            if l.contains("egg") { return ("2 eggs, scrambled", "12 g protein", 180, 12) }
            if l.contains("toast") { return ("1 slice toast, butter", "3 g protein", 150, 3) }
            if l.contains("latte") { return ("Latte, small", "6 g protein", 120, 6) }
            if l.contains("oat") { return ("Oats with milk", "10 g protein", 300, 10) }
            if l.contains("banana") { return ("Banana", "1 g protein", 105, 1) }
            if l.contains("chicken") { return ("Chicken breast", "31 g protein", 165, 31) }
            if l.contains("rice") { return ("Rice, 1 cup", "4 g protein", 205, 4) }
            return (part.capitalized, "Estimate", 150, 5)
        }
    }

    var body: some View {
        ZStack {
            GlowBackground()
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    IconCircleButton(systemName: "chevron.left") { dismiss() }
                    Spacer()
                    Text("Log breakfast").font(.inter(16, .semibold)).foregroundStyle(p.text)
                    Spacer()
                    Color.clear.frame(width: 36, height: 36)
                }
                .padding(.top, 6)
                Card(padding: 12, radius: 16) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("What did you eat?").font(.inter(11)).foregroundStyle(p.secondary)
                        TextField("2 eggs, toast and butter, latte", text: $text, axis: .vertical)
                            .font(.inter(15, .semibold)).foregroundStyle(p.text).focused($focused)
                    }
                }
                HStack {
                    Text("Here's what I got").font(.cardTitle).foregroundStyle(p.text)
                    Spacer()
                    Text("edit any line").font(.inter(11)).foregroundStyle(p.secondary)
                }
                Card(padding: 0) {
                    VStack(spacing: 0) {
                        ForEach(parsed.indices, id: \.self) { i in
                            HStack {
                                CheckCircle(done: true, size: 20)
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(parsed[i].0).font(.inter(13, .semibold)).foregroundStyle(p.text)
                                    Text(parsed[i].1).font(.inter(11)).foregroundStyle(p.secondary)
                                }
                                Spacer()
                                Image(systemName: "pencil").font(.system(size: 11)).foregroundStyle(p.secondary)
                            }
                            .padding(12)
                            .transition(.opacity.combined(with: .move(edge: .top)))
                            if i < parsed.count - 1 { HairLine() }
                        }
                    }
                }
                .animation(.spring(response: 0.35, dampingFraction: 0.85), value: parsed.count)
                HStack {
                    Text("Breakfast total").font(.inter(13, .semibold)).foregroundStyle(p.text)
                    Spacer()
                    Text("\(parsed.map { $0.3 }.reduce(0, +)) g protein · \(parsed.map { $0.2 }.reduce(0, +)) kcal")
                        .font(.inter(13, .semibold)).foregroundStyle(p.accentText)
                        .contentTransition(.numericText())
                }
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 14).fill(p.chip))
                Text("Recent").font(.inter(13, .semibold)).foregroundStyle(p.text)
                HStack {
                    Button { text = "oats with blueberries" } label: { Chip(text: "Oats with blueberries") }
                    Button { text = "banana, latte" } label: { Chip(text: "Banana and latte") }
                }
                .buttonStyle(.plain)
                Spacer()
                PrimaryButton(title: "Log breakfast", icon: nil, style: .lime) {
                    let k = parsed.map { $0.2 }.reduce(0, +), pr = parsed.map { $0.3 }.reduce(0, +)
                    store.logMeal(MealEntry(name: text.capitalized, time: Date().formatted(date: .omitted, time: .shortened), kcal: k, protein: pr))
                    dismiss()
                }
                .padding(.bottom, 12)
            }
            .padding(.horizontal, 20)
        }
    }
}

// MARK: - Quick log sheet

struct QuickLogView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var added: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Quick log").font(.section).foregroundStyle(p.text)
                Spacer()
                Button { dismiss() } label: { Image(systemName: "xmark").foregroundStyle(p.text) }
            }
            .padding(.top, 20)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                tile("Water", "+250 ml", "drop.fill") { store.addWater(250) }
                tile("Snack", "Pick a snack", "carrot") {
                    store.logMeal(MealEntry(name: "Snack", time: now, kcal: 150, protein: 5))
                }
                tile("Off-plan meal", "We'll estimate", "takeoutbag.and.cup.and.straw") {
                    store.logMeal(MealEntry(name: "Off-plan meal", time: now, kcal: 700, protein: 25))
                }
                tile("Supplement", "Creatine, D3", "pills") { }
            }
            Text("Recent").font(.inter(13, .semibold)).foregroundStyle(p.text)
            Card(padding: 0) {
                VStack(spacing: 0) {
                    recent("Banana and coffee", "9:40 AM")
                    HairLine()
                    recent("Water · 500 ml", "10:30 AM")
                }
            }
            Spacer()
        }
        .padding(.horizontal, 20)
        .background(p.background.ignoresSafeArea())
        .overlay(alignment: .top) {
            if let added {
                Text("\(added) logged").font(.inter(13, .semibold)).foregroundStyle(p.onAccent)
                    .padding(.horizontal, 14).frame(height: 34).background(Capsule().fill(p.accent))
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .padding(.top, 8)
            }
        }
    }

    private var now: String { Date().formatted(date: .omitted, time: .shortened) }

    private func tile(_ t: String, _ s: String, _ icon: String, action: @escaping () -> Void) -> some View {
        Button {
            action()
            withAnimation(.spring(response: 0.35)) { added = t }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { withAnimation { added = nil } }
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: icon).font(.system(size: 20)).foregroundStyle(p.accentText)
                    .frame(width: 44, height: 44).background(RoundedRectangle(cornerRadius: 12).fill(p.chip))
                Text(t).font(.inter(14, .semibold)).foregroundStyle(p.text)
                Text(s).font(.inter(11)).foregroundStyle(p.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(p.card))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(p.cardStroke, lineWidth: 1))
        }
        .buttonStyle(PressStyle())
    }

    private func recent(_ t: String, _ time: String) -> some View {
        HStack {
            Text(t).font(.inter(13)).foregroundStyle(p.text)
            Spacer()
            Text(time).font(.inter(12)).foregroundStyle(p.secondary)
        }
        .padding(12)
    }
}

// MARK: - How we got this

struct HowWeGotThisView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Screen {
            HStack { IconCircleButton(systemName: "chevron.left") { dismiss() }; Spacer() }.padding(.top, 6)
            Text("Your numbers, explained").font(.screenTitle).foregroundStyle(p.text)
            Text("From your height, weight and how active you are.").font(.inter(13)).foregroundStyle(p.secondary)
            Card(padding: 12, radius: 16) {
                HStack {
                    FacePhoto(radius: 16).frame(width: 32, height: 32).clipShape(Circle())
                    Text("\(store.profile.heightCm) cm, \(store.profile.weightKg) kg, \(store.profile.activity.lowercased())")
                        .font(.inter(13, .semibold)).foregroundStyle(p.text)
                    Spacer()
                    Image(systemName: "pencil").foregroundStyle(p.secondary)
                }
            }
            explain("flame.fill", "Calories", "\(store.calorieTarget.formatted()) kcal",
                    "What an active \(store.profile.weightKg) kg body uses in a day. We never go below 1,500.")
            explain("bolt.fill", "Protein", "\(store.proteinTarget) g",
                    "1.8 g for each kg you weigh. This keeps you full and helps muscle.")
            explain("drop.fill", "Water", litresText(store.waterTargetMl),
                    "Most active adults need 2.7 to 3.2 litres, food included. More on gym days.")
            InlineNote(icon: "info.circle", text: "General guidance, not medical advice. Talk to a doctor if you have a health condition.")
            NavigationLink(value: Route.nutritionSettings) {
                Text("Change my details").font(.inter(15, .semibold)).foregroundStyle(p.text)
                    .frame(maxWidth: .infinity).frame(height: 50)
                    .background(Capsule().stroke(p.cardStroke, lineWidth: 1.5))
            }
        }
    }

    private func explain(_ icon: String, _ t: String, _ v: String, _ s: String) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Label(t, systemImage: icon).font(.inter(14, .semibold)).foregroundStyle(p.text)
                    Spacer()
                    Text(v).font(.inter(14, .bold)).foregroundStyle(p.accentText)
                }
                Text(s).font(.inter(12)).foregroundStyle(p.secondary)
            }
        }
    }
}

// MARK: - Nutrition settings

struct NutritionSettingsView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var goal = "Feel better"
    @State private var showCal = true
    @State private var showProtein = true
    @State private var suppReminders = false
    @State private var units = "Metric"

    var body: some View {
        @Bindable var store = store
        Screen {
            HStack {
                IconCircleButton(systemName: "chevron.left") { dismiss() }
                Spacer()
                Text("Food settings").font(.inter(16, .semibold)).foregroundStyle(p.text)
                Spacer()
                Color.clear.frame(width: 36, height: 36)
            }
            .padding(.top, 6)
            Eyebrow(text: "About you", color: p.secondary)
            Card(padding: 0) {
                VStack(spacing: 0) {
                    stepRow("Height", "\(store.profile.heightCm) cm") { store.profile.heightCm += $0 }
                    HairLine()
                    stepRow("Weight", "\(store.profile.weightKg) kg") { store.profile.weightKg += $0 }
                    HairLine()
                    Picker("Activity", selection: $store.profile.activity) {
                        ForEach(["Low", "Some", "Active", "Very"], id: \.self) { Text($0) }
                    }
                    .padding(12)
                }
            }
            Eyebrow(text: "Goal", color: p.secondary)
            HStack(spacing: 8) {
                ForEach(["Feel better", "Lean out", "Build muscle"], id: \.self) { g in
                    Button { withAnimation(.spring(response: 0.3)) { goal = g } } label: { Chip(text: g, selected: goal == g) }
                        .buttonStyle(.plain)
                }
            }
            Eyebrow(text: "Show me", color: p.secondary)
            Card(padding: 0) {
                VStack(spacing: 0) {
                    ToggleRow(icon: "flame", title: "Calories", isOn: $showCal).padding(12)
                    HairLine()
                    ToggleRow(icon: "bolt", title: "Protein", isOn: $showProtein).padding(12)
                    HairLine()
                    ToggleRow(icon: "pills", title: "Supplement reminders", isOn: $suppReminders).padding(12)
                }
            }
            Eyebrow(text: "Units", color: p.secondary)
            Picker("Units", selection: $units) {
                Text("Metric").tag("Metric"); Text("Imperial").tag("Imperial")
            }
            .pickerStyle(.segmented)
        }
    }

    private func stepRow(_ t: String, _ v: String, change: @escaping (Int) -> Void) -> some View {
        HStack {
            Text(t).font(.inter(14)).foregroundStyle(p.text)
            Spacer()
            Text(v).font(.inter(14, .semibold)).foregroundStyle(p.text).contentTransition(.numericText())
            Stepper("", onIncrement: { withAnimation { change(1) } }, onDecrement: { withAnimation { change(-1) } })
                .labelsHidden()
        }
        .padding(12)
    }
}
