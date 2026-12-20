import SwiftUI
import UIKit

// Design page, area 6 "Meals": Snap a meal, Check the estimate, Type what you ate and Quick log.

private func mealSlotNow() -> String {
    let h = Calendar.current.component(.hour, from: Date())
    return h < 11 ? "breakfast" : (h < 16 ? "lunch" : "dinner")
}

// MARK: - Snap a meal (camera)

struct SnapMealScreen: View {
    @EnvironmentObject var router: Router
    @StateObject private var cam = Camera()
    @State private var mode = "Snap"
    @State private var corners = false
    @State private var flash = false
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            Group {
                if cam.available { CameraPreview(session: cam.session) } else { Image("meal_spaghetti").resizable().scaledToFill() }
            }
            .ignoresSafeArea()
            Color.black.opacity(0.15).ignoresSafeArea()
            // Corner brackets breathe in and out.
            CornerBrackets().frame(width: 340, height: 340).offset(y: -40)
                .scaleEffect(corners ? 1 : 1.04)
            VStack(spacing: 0) {
                ZStack {
                    Text("Log \(mealSlotNow())").font(.system(size: 18, weight: .semibold)).foregroundStyle(.white)
                    HStack {
                        CircleButton(icon: .xmark, size: 42) { cam.stop(); router.back() }
                        Spacer()
                        CircleButton(system: "bolt.fill", size: 42) {}
                    }
                }
                .padding(.horizontal, Metrics.side - 2)
                Spacer()
                HStack(spacing: 8) {
                    chip("Whole plate in frame"); chip("Good light")
                }
                Text("Hold above the plate, then tap").font(.system(size: 17)).foregroundStyle(.white).padding(.top, 14)
                HStack {
                    Image("meal_spaghetti").resizable().scaledToFill().frame(width: 52, height: 52)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    Spacer()
                    Button {
                        Haptic.medium()
                        withAnimation(.easeOut(duration: 0.08)) { flash = true }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                            withAnimation { flash = false }
                            cam.stop(); router.replace(.checkEstimate)
                        }
                    } label: {
                        ZStack {
                            Circle().strokeBorder(.white, lineWidth: 5).frame(width: 84, height: 84)
                            Circle().fill(.white).frame(width: 68, height: 68)
                        }
                    }
                    .buttonStyle(PressStyle(scale: 0.92))
                    Spacer()
                    Color.clear.frame(width: 52, height: 52)
                }
                .padding(.horizontal, 30).padding(.top, 50)
                PillPicker(options: ["Snap", "Type", "Barcode"], selection: $mode, height: 46)
                    .frame(width: 280).padding(.top, 18).padding(.bottom, 8)
                    .environment(\.colorScheme, .dark)
            }
            if flash { Color.white.ignoresSafeArea() }
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            cam.start(front: false)
            withAnimation(.easeInOut(duration: 1.3).repeatForever()) { corners = true }
        }
        .onDisappear { cam.stop() }
        .onChange(of: cam.denied) { _, d in if d { router.replace(.cameraOff) } }
        .onChange(of: mode) { _, m in if m == "Type" { cam.stop(); router.replace(.typeMeal) } }
    }
    private func chip(_ t: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: "checkmark.circle.fill").foregroundStyle(Color(hex: 0xCEF668))
            Text(t).font(.system(size: 14.5, weight: .medium)).foregroundStyle(.white)
        }
        .padding(.horizontal, 12).frame(height: 34).background(Capsule().fill(Color.black.opacity(0.45)))
    }
}

struct CornerBrackets: View {
    var body: some View {
        Canvas { ctx, s in
            let l: CGFloat = 34
            var p = Path()
            p.move(to: CGPoint(x: 0, y: l)); p.addLine(to: .zero); p.addLine(to: CGPoint(x: l, y: 0))
            p.move(to: CGPoint(x: s.width - l, y: 0)); p.addLine(to: CGPoint(x: s.width, y: 0)); p.addLine(to: CGPoint(x: s.width, y: l))
            p.move(to: CGPoint(x: 0, y: s.height - l)); p.addLine(to: CGPoint(x: 0, y: s.height)); p.addLine(to: CGPoint(x: l, y: s.height))
            p.move(to: CGPoint(x: s.width - l, y: s.height)); p.addLine(to: CGPoint(x: s.width, y: s.height)); p.addLine(to: CGPoint(x: s.width, y: s.height - l))
            ctx.stroke(p, with: .color(Color(hex: 0xCEF668)), style: StrokeStyle(lineWidth: 3.5, lineCap: .square))
        }
    }
}

// MARK: - Check the estimate (M3)

struct CheckEstimateScreen: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    @State private var amounts: [Double] = [1.5, 0.75, 1, 1]
    private let items: [(String, String, Double, Double, Double)] = [
        // name, unit, protein per unit, kcal per unit, step
        ("Spaghetti", "cups", 8, 220, 0.25), ("Beef and tomato sauce", "cup", 22, 300, 0.25),
        ("Parmesan", "tbsp", 2, 22, 1), ("Basil", "A few leaves", 0, 1, 1)]
    private var protein: Int { Int(zip(items, amounts).map { $0.0.2 * $0.1 }.reduce(0, +).rounded()) }
    private var kcal: Int { Int(zip(items, amounts).map { $0.0.3 * $0.1 }.reduce(0, +).rounded()) }

    var body: some View {
        GeometryReader { g in
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    ZStack(alignment: .bottomLeading) {
                        Image("est_hero").resizable().scaledToFill().frame(width: g.size.width, height: 330).clipped()
                        LinearGradient(colors: [.clear, Palette.bg], startPoint: UnitPoint(x: 0.5, y: 0.35), endPoint: .bottom)
                        VStack(alignment: .leading, spacing: 8) {
                            LimeTag(text: "\(mealSlotNow()) · \(shortDate("h:mm a"))")
                            Text("Spaghetti bolognese").font(.system(size: 30, weight: .bold)).tracking(-0.8).foregroundStyle(Palette.text)
                        }
                        .padding(.horizontal, Metrics.side).padding(.bottom, 4)
                    }
                    .overlay(alignment: .top) {
                        HStack {
                            CircleButton(icon: .arrowLeft, size: 42) { router.back() }
                            Spacer()
                            CircleButton(system: "arrow.clockwise", size: 42) { router.replace(.snapMeal) }
                        }
                        .padding(.horizontal, Metrics.side - 2).padding(.top, g.safeAreaInsets.top + 4)
                    }
                    HStack(spacing: 10) {
                        tile("\(protein) g", "protein"); tile("\(kcal)", "calories"); tile("1", "veg")
                    }
                    .padding(.horizontal, Metrics.side).padding(.top, 14)
                    HStack {
                        Text("Check the amounts").font(.system(size: 21, weight: .bold)).foregroundStyle(Palette.text)
                        Spacer()
                        Text("tap to fix").font(.system(size: 15.5)).foregroundStyle(Palette.text3)
                    }
                    .padding(.horizontal, Metrics.side).padding(.top, 26)
                    GlassCard {
                        VStack(spacing: 0) {
                            ForEach(Array(items.enumerated()), id: \.offset) { i, it in
                                HStack {
                                    Text(it.0).font(.system(size: 17, weight: .medium)).foregroundStyle(Palette.text)
                                    Spacer()
                                    HStack(spacing: 4) {
                                        stepBtn("minus") { amounts[i] = max(0, amounts[i] - it.4) }
                                        Text(label(i)).font(.system(size: 14.5, weight: .semibold)).foregroundStyle(Palette.text)
                                            .frame(minWidth: 60).contentTransition(.numericText())
                                        stepBtn("plus") { amounts[i] += it.4 }
                                    }
                                    .padding(4)
                                    .background(Capsule().fill(Palette.isLight ? Palette.card2 : Color.white.opacity(0.07)))
                                }
                                .padding(.horizontal, 18).frame(height: 68)
                                if i < items.count - 1 { RowDivider() }
                            }
                        }
                    }
                    .padding(.horizontal, Metrics.side).padding(.top, 12)
                    GlassCard {
                        HStack(alignment: .top, spacing: 14) {
                            IconChip(system: "info.circle", color: Palette.teal, size: 40)
                            VStack(alignment: .leading, spacing: 3) {
                                Text("Photo estimates can be off").font(.system(size: 16.5, weight: .semibold)).foregroundStyle(Palette.text)
                                Text("Usually by about a fifth. Fix any amount and Looks AI learns your portions.").font(.system(size: 14.5)).foregroundStyle(Palette.text2)
                            }
                        }
                        .padding(16)
                    }
                    .padding(.horizontal, Metrics.side).padding(.top, 14)
                    PrimaryButton(title: "Log it · +10 XP") {
                        Haptic.success()
                        app.logMeal(LoggedMeal(title: "Spaghetti bolognese", kcal: kcal, protein: protein))
                        router.back()
                    }
                    .padding(.horizontal, Metrics.side).padding(.top, 18).padding(.bottom, 30)
                }
            }
            .ignoresSafeArea(edges: .top)
        }
        .background(Palette.bg.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }
    private func label(_ i: Int) -> String {
        let a = amounts[i]
        if i == 3 { return a == 0 ? "None" : "A few leaves" }
        let whole = Int(a), frac = a - Double(whole)
        let f = frac == 0.25 ? "¼" : frac == 0.5 ? "½" : frac == 0.75 ? "¾" : ""
        let n = whole == 0 ? (f.isEmpty ? "0" : f) : "\(whole)\(f)"
        return "\(n) \(items[i].1)"
    }
    private func tile(_ v: String, _ l: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(v).font(.system(size: 25, weight: .bold)).foregroundStyle(Palette.accentText).contentTransition(.numericText())
            Text(l).font(.system(size: 13.5)).foregroundStyle(Palette.text2)
        }
        .frame(maxWidth: .infinity, alignment: .leading).padding(14)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Palette.isLight ? Palette.card : Color.white.opacity(0.06)))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(Palette.isLight ? Palette.outline : Color.white.opacity(0.1)))
    }
    private func stepBtn(_ s: String, _ a: @escaping () -> Void) -> some View {
        Button { Haptic.tap(); withAnimation(.snappy) { a() } } label: {
            Image(systemName: s).font(.system(size: 13, weight: .semibold)).foregroundStyle(Palette.text)
                .frame(width: 30, height: 30).background(Circle().fill(Palette.isLight ? Color.white : Color.white.opacity(0.1)))
        }
        .buttonStyle(PressStyle(scale: 0.88))
    }
}

// MARK: - Type what you ate (M4)

/// Turns typed food into lines with rough protein and calories, on the phone.
enum FoodGuess {
    static let table: [(String, String, Int, Int)] = [
        ("egg", "eggs, scrambled", 6, 78), ("toast", "slice toast, butter", 3, 130), ("latte", "Latte, small", 6, 120),
        ("oat", "Oats with milk", 10, 300), ("banana", "Banana", 1, 105), ("coffee", "Coffee", 0, 5),
        ("chicken", "Chicken breast", 31, 165), ("rice", "Rice, 1 cup", 4, 205), ("salmon", "Salmon fillet", 25, 280),
        ("yogurt", "Greek yogurt", 17, 130), ("yoghurt", "Greek yoghurt", 17, 130), ("burrito", "Burrito bowl", 32, 650),
        ("salad", "Salad", 3, 120), ("apple", "Apple", 0, 95), ("protein", "Protein shake", 25, 140),
        ("pasta", "Pasta, 1 cup", 8, 220), ("spaghetti", "Spaghetti, 1 cup", 8, 220), ("milk", "Milk, 1 glass", 8, 120)]
    static func parse(_ text: String) -> [(String, Int, Int)] {
        let parts = text.lowercased().replacingOccurrences(of: " and ", with: ",").split(separator: ",")
        return parts.compactMap { (raw) -> (String, Int, Int)? in
            let p = raw.trimmingCharacters(in: .whitespaces)
            guard !p.isEmpty else { return nil }
            let n = Int(p.split(separator: " ").first.map(String.init) ?? "") ?? (p.hasPrefix("two") ? 2 : 1)
            if let hit = table.first(where: { p.contains($0.0) }) {
                let title = hit.0 == "egg" ? "\(n) \(hit.1)" : (hit.0 == "toast" ? "\(n) \(hit.1)" : hit.1)
                let k = (hit.0 == "egg" || hit.0 == "toast") ? n : 1
                return (title, hit.2 * k, hit.3 * k)
            }
            return (p.capitalizedFirst, 5, 150)
        }
    }
}

struct TypeMealScreen: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    @State private var text = "2 eggs, toast and butter, latte"
    @State private var mode = "Type"
    @FocusState private var focus: Bool
    private var lines: [(String, Int, Int)] { FoodGuess.parse(text) }
    var body: some View {
        AuroraScreen {
            VStack(alignment: .leading, spacing: 0) {
                NavHeader(title: "Log \(mealSlotNow())")
                PillPicker(options: ["Snap", "Type", "Barcode"], selection: $mode, height: 50)
                    .padding(.horizontal, Metrics.side).padding(.top, 10)
                VStack(alignment: .leading, spacing: 4) {
                    Text("What did you eat?").font(.system(size: 13.5)).foregroundStyle(Palette.text3)
                    TextField("", text: $text, axis: .vertical).font(.system(size: 19, weight: .semibold)).foregroundStyle(Palette.text)
                        .tint(Palette.lime).focused($focus)
                }
                .padding(18)
                .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Palette.isLight ? Palette.card : Color.white.opacity(0.055)))
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(Palette.selBorder, lineWidth: 1.8))
                .padding(.horizontal, Metrics.side).padding(.top, 16)
                HStack {
                    Text("Here's what I got").font(.system(size: 20, weight: .bold)).foregroundStyle(Palette.text)
                    Spacer()
                    Text("edit any line").font(.system(size: 15.5)).foregroundStyle(Palette.text3)
                }
                .padding(.horizontal, Metrics.side).padding(.top, 24)
                GlassCard {
                    VStack(spacing: 0) {
                        ForEach(Array(lines.enumerated()), id: \.offset) { i, l in
                            HStack(spacing: 14) {
                                CheckBadge(size: 26)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(l.0).font(.system(size: 17, weight: .semibold)).foregroundStyle(Palette.text)
                                    Text("\(l.1) g protein").font(.system(size: 14)).foregroundStyle(Palette.text3)
                                }
                                Spacer()
                                Image(systemName: "pencil").foregroundStyle(Palette.text3).onTapGesture { focus = true }
                            }
                            .padding(.horizontal, 18).frame(height: 68)
                            .transition(.move(edge: .leading).combined(with: .opacity))
                            if i < lines.count - 1 { RowDivider() }
                        }
                    }
                }
                .padding(.horizontal, Metrics.side).padding(.top, 12)
                .animation(.spring(response: 0.4, dampingFraction: 0.8), value: lines.count)
                HStack {
                    Text("\(mealSlotNow().capitalizedFirst) total").font(.system(size: 16.5, weight: .semibold)).foregroundStyle(Palette.text)
                    Spacer()
                    Text("\(lines.map { $0.1 }.reduce(0, +)) g protein · \(lines.map { $0.2 }.reduce(0, +)) cal")
                        .font(.system(size: 16.5, weight: .semibold)).foregroundStyle(Palette.accentText).contentTransition(.numericText())
                }
                .padding(.horizontal, 18).frame(height: 58)
                .background(Capsule().fill(Palette.isLight ? Palette.card : Color.white.opacity(0.055)))
                .overlay(Capsule().strokeBorder(Palette.isLight ? Palette.outline : Color.white.opacity(0.09)))
                .padding(.horizontal, Metrics.side).padding(.top, 12)
                Text("Recent").font(.system(size: 20, weight: .bold)).foregroundStyle(Palette.text)
                    .padding(.horizontal, Metrics.side).padding(.top, 24)
                HStack(spacing: 8) {
                    ForEach(["Oats with blueberries", "Burrito bowl"], id: \.self) { r in
                        Button { Haptic.tap(); text = r } label: {
                            HStack(spacing: 6) { Image(systemName: "clock").font(.system(size: 12)); Text(r).font(.system(size: 14.5)) }
                                .foregroundStyle(Palette.text).padding(.horizontal, 12).frame(height: 36)
                                .background(Capsule().fill(Palette.isLight ? Palette.card : Color.white.opacity(0.07)))
                                .overlay(Capsule().strokeBorder(Palette.isLight ? Palette.outline : Color.white.opacity(0.12)))
                        }
                    }
                }
                .padding(.horizontal, Metrics.side).padding(.top, 10)
            }
        } footer: {
            PrimaryButton(title: "Log \(mealSlotNow())", enabled: !lines.isEmpty) {
                Haptic.success()
                app.logMeal(LoggedMeal(title: text, kcal: lines.map { $0.2 }.reduce(0, +), protein: lines.map { $0.1 }.reduce(0, +)))
                router.back()
            }
        }
        .onChange(of: mode) { _, m in if m == "Snap" { router.replace(.snapMeal) } }
    }
}

// MARK: - Quick log sheet (F6)

struct QuickLogSheet: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    @Environment(\.dismiss) private var dismiss
    @State private var water = 0
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("Quick log").font(.system(size: 25, weight: .bold)).foregroundStyle(Palette.text)
                Spacer()
                CircleButton(icon: .xmark, size: 38) { dismiss() }
            }
            .padding(.top, 26)
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                tile("drop.fill", Palette.blue, "Water", water > 0 ? "+\(water * 250) ml today" : "+250 ml") {
                    water += 1; if water >= 8 { app.complete("water") }
                }
                tile("carrot.fill", Palette.orange, "Snack", "Pick or type") { dismiss(); router.go(.typeMeal) }
                tile("fork.knife", Palette.accentText, "Off-plan meal", "Ate out?") { dismiss(); router.go(.snapMeal) }
                tile("pills.fill", Palette.violet, "Supplement", "Creatine, D3") {
                    app.logMeal(LoggedMeal(title: "Supplement", kcal: 0, protein: 0)); dismiss()
                }
            }
            .padding(.top, 20)
            SectionLabel(text: "Recent").padding(.top, 22)
            GlassCard {
                VStack(spacing: 0) {
                    let recent = app.loggedToday.isEmpty ? [("Banana and coffee", "8:10 AM"), ("Greek yogurt", "10:30 AM")] : app.loggedToday.suffix(3).map { ($0.title, "Today") }
                    ForEach(Array(recent.enumerated()), id: \.offset) { i, r in
                        HStack {
                            Text(r.0).font(.system(size: 17)).foregroundStyle(Palette.text).lineLimit(1)
                            Spacer()
                            Text(r.1).font(.system(size: 15)).foregroundStyle(Palette.text3)
                        }
                        .padding(.horizontal, 18).frame(height: 56)
                        if i < recent.count - 1 { RowDivider() }
                    }
                }
            }
            .padding(.top, 10)
            Spacer()
        }
        .padding(.horizontal, Metrics.side)
        .background(Palette.bg.ignoresSafeArea())
        .presentationDetents([.fraction(0.72), .large])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(30)
    }
    private func tile(_ i: String, _ c: Color, _ t: String, _ s: String, _ a: @escaping () -> Void) -> some View {
        Button { Haptic.success(); withAnimation(.spring(response: 0.3)) { a() } } label: {
            VStack(alignment: .leading, spacing: 0) {
                IconChip(system: i, color: c, size: 44)
                Spacer()
                Text(t).font(.system(size: 18, weight: .semibold)).foregroundStyle(Palette.text)
                Text(s).font(.system(size: 13.5)).foregroundStyle(Palette.text3).padding(.top, 4).contentTransition(.numericText())
            }
            .padding(16).frame(height: 136, alignment: .topLeading).frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Palette.isLight ? Palette.card : Color.white.opacity(0.055)))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(Palette.isLight ? Palette.outline.opacity(0.6) : Color.white.opacity(0.09)))
        }
        .buttonStyle(PressStyle())
    }
}
