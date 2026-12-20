import SwiftUI

// Meals, Learn and Progress follow the earlier dark tab designs (the new Figma page only shows Today).

struct TabHeader: View {
    let over: String
    let title: String
    var right: AnyView? = nil
    var body: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 3) {
                Text(over.uppercased())
                    .font(.system(size: 12.5, weight: .semibold))
                    .tracking(0.6)
                    .foregroundStyle(Palette.text3)
                Text(title)
                    .font(.system(size: 32, weight: .bold))
                    .tracking(-1)
                    .foregroundStyle(Palette.text)
            }
            Spacer()
            if let right { right.padding(.bottom, 6) }
        }
        .padding(.top, 10)
    }
}

struct LimeTag: View {
    let text: String
    var body: some View {
        Text(text.uppercased())
            .font(.system(size: 11.5, weight: .bold))
            .foregroundStyle(Palette.limeText)
            .padding(.horizontal, 10)
            .frame(height: 24)
            .background(Capsule().fill(Palette.lime))
    }
}

func shortDate(_ fmt: String, _ d: Date = Date()) -> String {
    let f = DateFormatter(); f.dateFormat = fmt; return f.string(from: d)
}

// MARK: - Meals

struct Meal: Identifiable {
    let id: String; let slot: String; let time: String; let title: String; let kcal: Int; let image: String
    let mins: Int; let ingredients: [String]; let steps: [String]
}

enum Meals {
    static let today: [Meal] = [
        Meal(id: "oats", slot: "Breakfast", time: "7:15", title: "Oats + blueberries", kcal: 380, image: "oats_hero", mins: 5,
             ingredients: ["50 g rolled oats", "150 ml milk", "A handful of blueberries", "1 tsp chia seeds", "1 tsp honey"],
             steps: ["Stir the oats, milk and chia in a jar.", "Leave it in the fridge overnight.", "Top with blueberries and honey."]),
        Meal(id: "banana", slot: "Snack", time: "9:40", title: "Banana + coffee", kcal: 150, image: "banana_coffee", mins: 1,
             ingredients: ["1 banana", "1 coffee"], steps: ["Have it before 10, then switch to water."]),
        Meal(id: "chicken", slot: "Lunch", time: "12:30", title: "Chicken rice bowl", kcal: 540, image: "chicken_rice_alt", mins: 25,
             ingredients: ["1 chicken breast", "75 g rice", "1 head of broccoli", "1 garlic clove", "Thumb of ginger", "1 tbsp soy sauce"],
             steps: ["Cook the rice.", "Sear the chicken 6 minutes a side.", "Steam the broccoli for 4 minutes.", "Mix soy, garlic and ginger and glaze."]),
        Meal(id: "salmon", slot: "Dinner", time: "19:00", title: "Salmon + greens", kcal: 610, image: "salmon_hero", mins: 20,
             ingredients: ["1 salmon fillet", "Green beans", "75 g rice", "Lemon"],
             steps: ["Pat the salmon dry and salt it.", "Pan-sear skin side down for 5 minutes, then 2 on the other side.", "Serve with greens, rice and lemon."]),
    ]
}

struct MealsView: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    @State private var recipe: Meal?
    @State private var quickLog = false

    var body: some View {
        let eaten = Meals.today.filter { app.mealEaten($0.id) }
        let next = Meals.today.first { !app.mealEaten($0.id) } ?? Meals.today[2]
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                TabHeader(over: shortDate("EEEE · MMM d"), title: "Meals", right: AnyView(
                    HStack(spacing: 8) {
                        CircleButton(system: "camera.fill", size: 40) { router.go(.snapMeal) }
                        CircleButton(system: "plus", size: 40) { quickLog = true }
                    }))
                HStack(spacing: 8) {
                    logChip("camera.fill", "Snap") { router.go(.snapMeal) }
                    logChip("keyboard", "Type") { router.go(.typeMeal) }
                    logChip("bolt.fill", "Quick log") { quickLog = true }
                }
                .padding(.top, 14)
                hero(next).padding(.top, 16)
                eatenCard(eaten).padding(.top, 12)
                Text("TODAY'S PLAN")
                    .font(.system(size: 12.5, weight: .semibold)).tracking(0.6)
                    .foregroundStyle(Palette.text3)
                    .padding(.top, 22)
                VStack(spacing: 10) {
                    ForEach(Meals.today) { m in mealRow(m) }
                }
                .padding(.top, 10)
            }
            .padding(.horizontal, Metrics.side)
            .padding(.bottom, 110)
        }
        .sheet(item: $recipe) { RecipeSheet(meal: $0) }
        .sheet(isPresented: $quickLog) { QuickLogSheet() }
    }

    private func logChip(_ i: String, _ t: String, _ a: @escaping () -> Void) -> some View {
        Button { Haptic.tap(); a() } label: {
            HStack(spacing: 6) { Image(systemName: i).font(.system(size: 13)); Text(t).font(.system(size: 15, weight: .semibold)) }
                .foregroundStyle(Palette.text).frame(maxWidth: .infinity).frame(height: 42)
                .background(Capsule().fill(Palette.card))
                .overlay(Capsule().strokeBorder(Palette.outline))
        }
        .buttonStyle(PressStyle(scale: 0.96))
    }

    private func hero(_ m: Meal) -> some View {
        ZStack(alignment: .bottomLeading) {
            Image(m.image).resizable().scaledToFill()
                .frame(height: 300).frame(maxWidth: .infinity).clipped()
            LinearGradient(colors: [.clear, .black.opacity(0.8)], startPoint: .center, endPoint: .bottom)
            VStack(alignment: .leading, spacing: 0) {
                LimeTag(text: "Up next · \(m.slot) \(m.time)")
                Spacer()
                Text(m.title).font(.system(size: 25, weight: .bold)).tracking(-0.6).foregroundStyle(Color.white)
                Text("\(m.mins) min · \(m.kcal) kcal").font(.system(size: 14)).foregroundStyle(Palette.link).padding(.top, 2)
                Button { Haptic.tap(); recipe = m } label: {
                    Text("See recipe").font(.system(size: 15, weight: .semibold)).foregroundStyle(Palette.limeText)
                        .padding(.horizontal, 28).frame(height: 44).background(Capsule().fill(Palette.lime))
                }
                .buttonStyle(PressStyle())
                .padding(.top, 12)
            }
            .padding(16)
        }
        .frame(height: 300)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private func eatenCard(_ eaten: [Meal]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Eaten today").font(.system(size: 16, weight: .semibold)).foregroundStyle(Palette.text)
                Spacer()
                Text("\(eaten.count) of \(Meals.today.count)").font(.system(size: 16, weight: .semibold)).foregroundStyle(Palette.accentText)
            }
            HStack(spacing: 6) {
                ForEach(Meals.today) { m in
                    Capsule().fill(app.mealEaten(m.id) ? Palette.lime : Palette.barTrack).frame(height: 6)
                }
            }
            Text("\(eaten.reduce(0) { $0 + $1.kcal }) kcal so far · +10 XP for each meal you log")
                .font(.system(size: 12.5)).foregroundStyle(Palette.text3)
        }
        .padding(16)
        .background(CardBackground())
    }

    private func mealRow(_ m: Meal) -> some View {
        let on = app.mealEaten(m.id)
        return Button {
            if on { Haptic.tap() } else { Haptic.success() }
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { app.toggleMeal(m.id) }
        } label: {
            HStack(spacing: 13) {
                Image(m.image).resizable().scaledToFill().frame(width: 64, height: 64)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(m.slot.uppercased()) · \(m.time)").font(.system(size: 11.5, weight: .semibold)).tracking(0.5).foregroundStyle(Palette.text3)
                    Text(m.title).font(.system(size: 16.5, weight: .semibold)).foregroundStyle(Palette.text)
                    Text(on ? "Eaten · \(m.kcal) kcal" : "\(m.kcal) kcal").font(.system(size: 13)).foregroundStyle(on ? Palette.accentText : Palette.text2)
                }
                Spacer()
                RadioDot(on: on, size: 24)
            }
            .padding(10)
            .padding(.trailing, 6)
            .background(CardBackground())
        }
        .buttonStyle(PressStyle(scale: 0.985))
    }
}

struct RecipeSheet: View {
    let meal: Meal
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Image(meal.image).resizable().scaledToFill().frame(height: 240).frame(maxWidth: .infinity).clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                Text(meal.title).font(.system(size: 28, weight: .bold)).tracking(-0.8).foregroundStyle(Palette.text).padding(.top, 18)
                Text("\(meal.mins) min · \(meal.kcal) kcal").font(.lxSub).foregroundStyle(Palette.text2).padding(.top, 4)
                Text("Ingredients").font(.system(size: 19, weight: .bold)).foregroundStyle(Palette.text).padding(.top, 22)
                ForEach(meal.ingredients, id: \.self) { i in
                    HStack(spacing: 10) { Circle().fill(Palette.lime).frame(width: 6, height: 6); Text(i).font(.lxBody).foregroundStyle(Palette.text) }
                        .padding(.top, 10)
                }
                Text("Steps").font(.system(size: 19, weight: .bold)).foregroundStyle(Palette.text).padding(.top, 22)
                ForEach(Array(meal.steps.enumerated()), id: \.offset) { n, st in
                    HStack(alignment: .top, spacing: 12) {
                        Text("\(n + 1)").font(.system(size: 14, weight: .bold)).foregroundStyle(Palette.limeText)
                            .frame(width: 26, height: 26).background(Circle().fill(Palette.lime))
                        Text(st).font(.lxBody).foregroundStyle(Palette.text).fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.top, 12)
                }
                PrimaryButton(title: "Done") { dismiss() }.padding(.top, 28)
            }
            .padding(Metrics.side)
        }
        .background(Palette.bg.ignoresSafeArea())
        .presentationDragIndicator(.visible)
        .preferredColorScheme(.dark)
    }
}

// MARK: - Learn

struct Lesson: Identifiable {
    let id: String; let title: String; let topic: String; let mins: Int; let image: String
    let steps: [(String, String, String)]  // title, body, image
}

enum Lessons {
    static let all: [Lesson] = [
        Lesson(id: "skin", title: "Morning skin routine", topic: "3 steps · about 2 minutes · any skin type", mins: 2, image: "learn_cleanse", steps: [
            ("Cleanse", "Lukewarm water and a gentle cleanser. Massage for 20 seconds.", "learn_cleanse"),
            ("Pat dry", "Press a clean towel to your face. Don't rub.", "skin_patdry"),
            ("Moisturise", "A pea-sized amount. Dot it on, then spread it upward.", "learn_moisturise"),
            ("SPF", "Two finger lengths, every morning, even when it's cloudy.", "learn_serum"),
        ]),
        Lesson(id: "posture", title: "Stand tall in 1 minute", topic: "Posture · 1 min", mins: 1, image: "standtall", steps: [
            ("Feet under hips", "Weight even on both feet. Soft knees.", "standtall"),
            ("Ears over shoulders", "Tuck your chin a little and grow tall.", "standtall"),
            ("Shoulders down and back", "Slide your shoulder blades into your back pockets.", "standtall"),
            ("Breathe low", "Three slow breaths into your belly. Stay tall.", "standtall"),
        ]),
        Lesson(id: "neck", title: "The 2-minute neck reset", topic: "Posture · 2 min", mins: 2, image: "w_neck_stretch", steps: [
            ("Chin tucks", "Pull your chin straight back, hold 2 seconds, release. Six times.", "w_neck_stretch"),
            ("Side stretch", "Ear toward your shoulder for 5 slow breaths, then switch.", "w_neck_stretch"),
            ("Shoulder rolls", "Big slow circles, backwards.", "w_neck_stretch"),
        ]),
        Lesson(id: "food", title: "Breakfast that keeps you full", topic: "Food · 2 min", mins: 2, image: "oats_jar_chia", steps: [
            ("Protein first", "Eggs, yoghurt or milk in your oats keeps you full until lunch.", "oats_jar_chia"),
            ("Add fibre", "Oats, chia and fruit slow everything down.", "oats_hero"),
            ("Prep it the night before", "Overnight oats take two minutes.", "oats_jar_chia"),
        ]),
    ]
}

struct LearnView: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    @State private var open: Lesson?

    var body: some View {
        let hero = Lessons.all.first { !app.s.lessonsDone.contains($0.id) } ?? Lessons.all[0]
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                TabHeader(over: "Lesson \(min(Lessons.all.count, app.s.lessonsDone.count + 1)) of \(Lessons.all.count)", title: "Learn")
                Button { Haptic.tap(); open = hero } label: {
                    ZStack(alignment: .bottomLeading) {
                        Image(hero.image).resizable().scaledToFill().frame(height: 320).frame(maxWidth: .infinity).clipped()
                        LinearGradient(colors: [.clear, .black.opacity(0.8)], startPoint: .center, endPoint: .bottom)
                        ZStack {
                            Circle().fill(Palette.lime).frame(width: 64, height: 64)
                            Image(systemName: "play.fill").font(.system(size: 24)).foregroundStyle(Palette.limeText).offset(x: 2)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        VStack(alignment: .leading, spacing: 4) {
                            LimeTag(text: "Today's 2-min lesson")
                            Spacer()
                            Text(hero.title).font(.system(size: 25, weight: .bold)).tracking(-0.6).foregroundStyle(Color.white)
                            Text(hero.topic).font(.system(size: 14)).foregroundStyle(Palette.link)
                        }
                        .padding(16)
                    }
                    .frame(height: 320)
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                }
                .buttonStyle(PressStyle())
                .padding(.top, 16)
                Button { router.go(.skinByType) } label: {
                    HStack(spacing: 14) {
                        Image("skin_hero").resizable().scaledToFill().frame(width: 64, height: 64)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Skin, routine by type").font(.system(size: 16.5, weight: .semibold)).foregroundStyle(Palette.text)
                            Text("Morning and night for your skin").font(.system(size: 13)).foregroundStyle(Palette.text2)
                        }
                        Spacer()
                        Image(systemName: "chevron.right").font(.system(size: 14, weight: .semibold)).foregroundStyle(Palette.text3)
                    }
                    .padding(10).padding(.trailing, 8)
                    .background(CardBackground())
                }
                .buttonStyle(PressStyle(scale: 0.985))
                .padding(.top, 12)
                Text("UP NEXT")
                    .font(.system(size: 12.5, weight: .semibold)).tracking(0.6).foregroundStyle(Palette.text3)
                    .padding(.top, 22)
                VStack(spacing: 10) {
                    ForEach(Lessons.all.filter { $0.id != hero.id }) { l in
                        Button { Haptic.tap(); open = l } label: {
                            HStack(spacing: 14) {
                                Image(l.image).resizable().scaledToFill().frame(width: 64, height: 64)
                                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(l.title).font(.system(size: 16.5, weight: .semibold)).foregroundStyle(Palette.text)
                                    Text(l.topic).font(.system(size: 13)).foregroundStyle(Palette.text2)
                                }
                                Spacer()
                                if app.s.lessonsDone.contains(l.id) { CheckBadge(size: 22) } else {
                                    Image(systemName: "chevron.right").font(.system(size: 14, weight: .semibold)).foregroundStyle(Palette.text3)
                                }
                            }
                            .padding(10).padding(.trailing, 8)
                            .background(CardBackground())
                        }
                        .buttonStyle(PressStyle(scale: 0.985))
                    }
                }
                .padding(.top, 10)
            }
            .padding(.horizontal, Metrics.side)
            .padding(.bottom, 110)
        }
        .onChange(of: open?.id) { _, id in if let id { router.go(.lesson(id)); open = nil } }
    }
}

