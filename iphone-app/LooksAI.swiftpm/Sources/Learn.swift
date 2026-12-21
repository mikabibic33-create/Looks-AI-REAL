import SwiftUI

// MARK: - Lesson content

struct LessonStat { let value: String; let label: String }
struct LessonSection { let title: String; let items: [(String, String)] }

struct Lesson {
    let id: String
    let topic: String
    let image: String
    let symbol: String
    let tag: String
    let title: String
    let sub: String
    let stats: [LessonStat]
    let sections: [LessonSection]
    let note: String?
    let cta: String
}

enum LessonBook {
    static let all: [Lesson] = [
        Lesson(id: "skin-routine", topic: "Skin", image: "lesson_skin", symbol: "drop", tag: "Skin · 3 min",
               title: "Skin, routine by type", sub: "Your skin type: combination",
               stats: [LessonStat(value: "2 min", label: "Morning"), LessonStat(value: "2 min", label: "Night"), LessonStat(value: "4", label: "Products")],
               sections: [LessonSection(title: "Morning", items: [("Gentle cleanser", "Lukewarm water"), ("Niacinamide serum", "Optional · some evidence"), ("Light moisturiser", "Gel is fine"), ("SPF 30+", "Every day · good evidence")]),
                          LessonSection(title: "Night", items: [("Cleanser", "Wash off the day"), ("Retinol", "2 to 3 nights a week · good evidence"), ("Moisturiser", "More on dry patches")])],
               note: "Teens: retinol only with a doctor.", cta: "Add to my routine"),
        Lesson(id: "acne", topic: "Skin", image: "lesson_acne", symbol: "drop", tag: "Skin · 4 min",
               title: "Acne: what works", sub: "The steps with real evidence behind them.",
               stats: [LessonStat(value: "6-12 wks", label: "To see change"), LessonStat(value: "$10-25", label: "Cost"), LessonStat(value: "You", label: "Can start today")],
               sections: [LessonSection(title: "Start with one", items: [("Benzoyl peroxide wash", "2.5% is enough. Leave on 1 minute."), ("Adapalene gel at night", "Pea-sized amount, every other night at first."), ("Moisturiser and SPF", "Every morning, even with spots.")]),
                          LessonSection(title: "Skip these", items: [("Picking", "It leaves marks that last longer than the spot."), ("Toothpaste", "It irritates more than it helps.")])],
               note: "Deep, painful or scarring spots: see a doctor or pharmacist.", cta: "Add to my night routine"),
        Lesson(id: "tinted-moisturiser", topic: "Skin", image: "lesson_tinted", symbol: "paintbrush", tag: "New · 2 min",
               title: "Tinted moisturiser", sub: "Match your shade and look like you, on a good day.",
               stats: [LessonStat(value: "1 min", label: "To apply"), LessonStat(value: "$12-25", label: "Cost"), LessonStat(value: "SPF", label: "Look for 30+")],
               sections: [LessonSection(title: "How to apply it", items: [("Match your neck, not your hand", "Test on your jawline in daylight."), ("Pea-size, dot on forehead, cheeks, chin", "Less than you think."), ("Blend outward with clean fingers", "Warm it first."), ("Check it in daylight", "No line at the jaw.")])],
               note: nil, cta: "Add to my morning routine"),
        Lesson(id: "sleep-face", topic: "Sleep", image: "lesson_sleep", symbol: "moon", tag: "New · 2 min",
               title: "Sleep for your face", sub: "A simple routine for a more rested look.",
               stats: [LessonStat(value: "7-9 h", label: "A night"), LessonStat(value: "Less puffy", label: "By morning"), LessonStat(value: "Free", label: "Cost")],
               sections: [LessonSection(title: "Before bed", items: [("Same bedtime, even weekends", "Your body learns when to wind down."), ("Screens off 30 min before", "Dim the lights too."), ("Cool, dark room", "Around 18 °C."), ("Extra pillow if you wake puffy", "Fluid drains overnight.")])],
               note: "Snoring or always tired? See a doctor.", cta: "Set my wind-down"),
        Lesson(id: "water-skin", topic: "Skin", image: "lesson_water", symbol: "drop.fill", tag: "New · 2 min",
               title: "Water and your skin", sub: "What water does and doesn't do.",
               stats: [LessonStat(value: "2-3 L", label: "A day"), LessonStat(value: "Clearer energy", label: "Not clearer skin"), LessonStat(value: "Free", label: "Cost")],
               sections: [LessonSection(title: "The honest bit", items: [("Water won't erase spots or wrinkles", "But being low on water shows as tired, dull skin.")]),
                          LessonSection(title: "Daily habits", items: [("Bottle on your desk", "Refill it twice."), ("A glass with every meal", "Easy to remember."), ("More on gym days", "Add half a litre.")])],
               note: nil, cta: "Turn on water reminders"),
        Lesson(id: "get-lean", topic: "Body", image: "lesson_lean", symbol: "figure.run", tag: "New · 3 min",
               title: "Get lean the healthy way", sub: "Build strength and lose fat slowly.",
               stats: [LessonStat(value: "0.5-1%", label: "Of weight a week"), LessonStat(value: "300-500", label: "kcal under"), LessonStat(value: "8 to 12 wks", label: "To see it")],
               sections: [LessonSection(title: "Four habits to start", items: [("Protein at every meal", "A palm-sized portion."), ("Lift 3 times a week", "Keep your muscle while you lose fat."), ("8,000 steps a day", "Walk after meals."), ("Sleep 7+ hours", "Hunger is louder when you're tired.")])],
               note: "Under 18? Don't cut calories. Eat enough and train.", cta: "Set my targets"),
        Lesson(id: "creatine", topic: "Supplements", image: "lesson_creatine", symbol: "pills", tag: "Supplements · 2 min",
               title: "Creatine", sub: "One of the best-studied supplements. Take it daily, timing doesn't matter.",
               stats: [LessonStat(value: "3-5 g", label: "Daily amount"), LessonStat(value: "Any time", label: "When"), LessonStat(value: "Adults", label: "Only")],
               sections: [LessonSection(title: "How to take it", items: [("Water or a shake", "Mix it in."), ("Every day, rest days too", "It builds up over weeks."), ("Loading week", "Optional, not needed.")])],
               note: "Check with a doctor or pharmacist first. Adults only.", cta: "Remind me daily"),
        Lesson(id: "hair", topic: "Hair", image: "lesson_hair", symbol: "comb", tag: "Hair · 3 min",
               title: "Hair", sub: "A cut that suits you and two minutes of styling.",
               stats: [LessonStat(value: "4-6 wks", label: "Between cuts"), LessonStat(value: "2 min", label: "Styling"), LessonStat(value: "1", label: "Product")],
               sections: [LessonSection(title: "Barber script", items: [("Short on the sides, length on top", "Ask for a 3 on the sides."), ("Keep the neckline natural", "It grows out better.")]),
                          LessonSection(title: "Styling", items: [("Towel dry, then a pea of clay", "Warm it in your hands."), ("Push up and back", "Fingers, not a comb.")])],
               note: nil, cta: "Save my barber script"),
        Lesson(id: "brows-tint", topic: "Face", image: "lesson_brows", symbol: "eye", tag: "Face · 2 min",
               title: "Fuller brows, no dye", sub: "Fill and set them in a minute. No home dye.",
               stats: [LessonStat(value: "1 min", label: "A day"), LessonStat(value: "Pencil", label: "Or tinted gel"), LessonStat(value: "No", label: "Home dye")],
               sections: [LessonSection(title: "Fill and set", items: [("Brush brows up with a spoolie", "Then follow their shape."), ("Small strokes with a pencil", "One shade lighter than your hair."), ("Set with clear or tinted gel", "It holds all day.")])],
               note: "Don't dye brows or lashes at home. The FDA warns home lash and brow dyes can hurt your eyes. Want a tint? Adults only, at a salon, after a patch test.", cta: "Add to my morning"),
        Lesson(id: "face-neck", topic: "Body", image: "lesson_neck", symbol: "figure.mind.and.body", tag: "Body · 3 min",
               title: "Face and neck training", sub: "Posture first. It changes how your jaw and neck look.",
               stats: [LessonStat(value: "2 min", label: "A day"), LessonStat(value: "4", label: "Moves"), LessonStat(value: "Free", label: "Cost")],
               sections: [LessonSection(title: "The routine", items: [("Chin tucks", "6 slow reps"), ("Side neck stretch", "5 breaths each side"), ("Shoulder rolls", "8 backwards"), ("Wall angels", "6 slow reps")])],
               note: nil, cta: "Start the neck routine"),
        Lesson(id: "gua-sha", topic: "Face", image: "lesson_guasha", symbol: "hand.raised", tag: "Face · 2 min",
               title: "Gua sha and depuff", sub: "Mornings, lowest results. It's a nice ritual, not a jawline maker.",
               stats: [LessonStat(value: "2 min", label: "Morning"), LessonStat(value: "Light", label: "Pressure"), LessonStat(value: "Temporary", label: "Effect")],
               sections: [LessonSection(title: "How", items: [("Oil or moisturiser first", "The stone should glide."), ("Neck down, then jaw out to ears", "5 strokes each."), ("Under eyes, very light", "Out toward your temples.")])],
               note: nil, cta: "Add to my morning"),
        Lesson(id: "tongue-jaw", topic: "Face", image: "lesson_jaw", symbol: "mouth", tag: "Face · 2 min",
               title: "Tongue and jaw posture", sub: "Where your tongue rests changes how you hold your face.",
               stats: [LessonStat(value: "All day", label: "Habit"), LessonStat(value: "Teeth apart", label: "Lips closed"), LessonStat(value: "Free", label: "Cost")],
               sections: [LessonSection(title: "The rest position", items: [("Tongue up, on the roof of your mouth", "Tip behind your front teeth."), ("Lips closed, teeth slightly apart", "No clenching."), ("Breathe through your nose", "Check in when you sit down.")])],
               note: "Jaw pain or clicking: see a dentist.", cta: "Remind me 3 times a day"),
        Lesson(id: "puffy-eyes", topic: "Face", image: "face_after", symbol: "eye", tag: "Face · 2 min",
               title: "Puffy eyes after 8 hours?", sub: "Usually fluid, salt or sleep. Small fixes help by morning.",
               stats: [LessonStat(value: "7-9 h", label: "Sleep"), LessonStat(value: "Less", label: "Salt at night"), LessonStat(value: "2 min", label: "Cool press")],
               sections: [LessonSection(title: "Tonight and tomorrow", items: [("Less salt at dinner", "Salt holds water under the eyes."), ("Drink earlier in the day", "Not a big glass right before bed."), ("Head slightly raised", "An extra pillow helps."), ("Cool compress, sitting up", "A few minutes in the morning.")])],
               note: "Swelling that stays, hurts or is on one side only: see a doctor.", cta: "Add to my evening"),
        Lesson(id: "overnight-oats", topic: "Food", image: "upnext_oats", symbol: "fork.knife", tag: "Breakfast · 0:26",
               title: "Overnight oats", sub: "Breakfast is ready by morning. 22 g protein.",
               stats: [LessonStat(value: "5 min", label: "Prep"), LessonStat(value: "380", label: "kcal"), LessonStat(value: "22 g", label: "Protein")],
               sections: [LessonSection(title: "Steps", items: [("Half a cup of oats", "In a jar."), ("Greek yogurt and milk", "Equal parts, to cover."), ("Chia and blueberries", "A spoon of each."), ("Fridge overnight", "Kiwi on top in the morning.")])],
               note: nil, cta: "Mark eaten · +10 XP")
    ]

    static func lesson(_ id: String) -> Lesson { all.first { $0.id == id } ?? all[0] }

    static let feed: [(String, String, String, String)] = [
        // id, title, topic · time, image
        ("tinted-moisturiser", "Tinted moisturiser in 1 minute", "Skin · 2 min", "lesson_tinted"),
        ("sleep-face", "Sleep for your face", "Sleep · 2 min", "lesson_sleep"),
        ("water-skin", "Water and your skin", "Skin · 2 min", "lesson_water"),
        ("get-lean", "Get lean the healthy way", "Body · 3 min", "lesson_lean")
    ]
}

// MARK: - Learn tab

struct LearnView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    @State private var filter = "All"
    private let filters = ["All", "Skin", "Sleep", "Water", "Lean", "Hair", "Face", "Posture", "Supplements"]

    var body: some View {
        Screen {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("LESSON \(min(store.lessonsDone.count + 1, 12)) OF 12").font(.inter(12, .semibold)).foregroundStyle(p.secondary)
                    Text("Learn").font(.screenTitle).foregroundStyle(p.text)
                }
                Spacer()
                StreakPill()
                AvatarLink()
            }
            .padding(.top, 8)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(filters, id: \.self) { f in
                        Button { withAnimation(.spring(response: 0.3)) { filter = f }; Haptics.tap() } label: {
                            Chip(text: f, selected: filter == f)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            NavigationLink(value: Route.lessonPlayer) {
                ZStack(alignment: .bottomLeading) {
                    PhotoTile(image: store.isWomen ? "learn_hero_women" : "learn_hero", symbol: "play.circle", radius: 24)
                    LinearGradient(colors: [.clear, .black.opacity(0.85)], startPoint: .center, endPoint: .bottom)
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Morning skin routine").font(.inter(20, .bold)).foregroundStyle(.white)
                        Text("3 steps · about 2 minutes · any skin type").font(.inter(12)).foregroundStyle(.white.opacity(0.8))
                        HStack(spacing: 8) {
                            Label("Watch now", systemImage: "play.fill").font(.inter(12, .semibold)).foregroundStyle(Color(hex: 0x1B2418))
                                .padding(.horizontal, 12).frame(height: 30).background(Capsule().fill(Color(hex: 0xC8EE7A)))
                            Label("Save", systemImage: "bookmark").font(.inter(12, .semibold)).foregroundStyle(.white)
                                .padding(.horizontal, 12).frame(height: 30).background(Capsule().stroke(.white.opacity(0.6)))
                        }
                    }
                    .padding(16)
                    VStack {
                        HStack {
                            Text("TODAY'S 2-MIN LESSON").font(.inter(10, .bold)).foregroundStyle(Color(hex: 0x1B2418))
                                .padding(.horizontal, 8).frame(height: 22).background(Capsule().fill(Color(hex: 0xC8EE7A)))
                            Spacer()
                        }
                        Spacer()
                    }.padding(12)
                }
                .frame(height: 300)
            }
            .buttonStyle(PressStyle())
            .stagger(1)

            SectionHeader(title: "Up next", trailing: "\(filtered.count) lessons")
            Card(padding: 0) {
                VStack(spacing: 0) {
                    ForEach(Array(filtered.enumerated()), id: \.offset) { i, f in
                        NavigationLink(value: Route.lesson(f.0)) {
                            HStack(spacing: 12) {
                                PhotoTile(image: f.3, symbol: "book", radius: 10).frame(width: 44, height: 44)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(f.1).font(.inter(14, .semibold)).foregroundStyle(p.text)
                                    Text(f.2).font(.inter(11)).foregroundStyle(p.secondary)
                                }
                                Spacer()
                                Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(p.secondary)
                            }
                            .padding(12)
                        }
                        .buttonStyle(.plain)
                        if i < filtered.count - 1 { HairLine() }
                    }
                }
            }
            .animation(.spring(response: 0.35, dampingFraction: 0.85), value: filter)
            .stagger(2)

            NavigationLink(value: Route.learnHub) {
                Card(padding: 14, radius: 18) {
                    HStack {
                        Image(systemName: "square.grid.2x2").foregroundStyle(p.accentText)
                        Text("All sections").font(.inter(14, .semibold)).foregroundStyle(p.text)
                        Spacer()
                        Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(p.secondary)
                    }
                }
            }
            .buttonStyle(PressStyle())

            SectionHeader(title: "Done this week", trailing: "+20 XP")
            Card(padding: 0) {
                VStack(spacing: 0) {
                    ForEach(Array(store.lessonsDone.sorted().enumerated()), id: \.element) { i, l in
                        HStack {
                            CheckCircle(done: true, size: 20)
                            Text(l).font(.inter(13)).foregroundStyle(p.text)
                            Spacer()
                            XPChip(xp: 10)
                        }
                        .padding(12)
                        if i < store.lessonsDone.count - 1 { HairLine() }
                    }
                }
            }
        }
    }

    private var filtered: [(String, String, String, String)] {
        let extra: [(String, String, String, String)] = [
            ("skin-routine", "Skin routine by type", "Skin · 3 min", "lesson_skin"),
            ("acne", "Acne: what works", "Skin · 4 min", "lesson_acne"),
            ("hair", "Hair: a cut that suits you", "Hair · 3 min", "lesson_hair"),
            ("face-neck", "Face and neck training", "Posture · 3 min", "lesson_neck"),
            ("creatine", "Creatine", "Supplements · 2 min", "lesson_creatine")
        ]
        let all = LessonBook.feed + extra
        if filter == "All" { return Array(all.prefix(6)) }
        let key = filter == "Lean" ? "lean" : filter.lowercased()
        return all.filter { $0.1.lowercased().contains(key) || $0.2.lowercased().contains(key) }
    }
}

// MARK: - Learn hub (all sections)

struct LearnHubView: View {
    @Environment(\.palette) private var p
    @Environment(\.dismiss) private var dismiss
    @Environment(AppStore.self) private var store
    private let sections: [(String, String, String, Route)] = [
        ("Skin", "Routine by skin type, acne, SPF", "lesson_skin", .lesson("skin-routine")),
        ("Hair", "Barber script, styling", "lesson_hair", .lesson("hair")),
        ("Sleep", "Sleep for your face", "lesson_sleep", .lesson("sleep-face")),
        ("Water", "Water and your skin", "lesson_water", .lesson("water-skin")),
        ("Brows", "Shape and fill, no dye", "lesson_brows", .browShape),
        ("Get lean", "Healthy fat loss", "lesson_lean", .lesson("get-lean")),
        ("Gua sha", "Mornings, lowest results", "lesson_guasha", .lesson("gua-sha")),
        ("Face and neck", "Neck training, posture", "lesson_neck", .lesson("face-neck")),
        ("Tongue and jaw", "Rest position", "lesson_jaw", .lesson("tongue-jaw")),
        ("Supplements", "Optional. Food comes first.", "lesson_creatine", .lesson("supplements")),
        ("Tinted moisturiser", "Match your shade", "lesson_tinted", .lesson("tinted-moisturiser")),
        ("Puffy eyes", "Why you look tired after 8 hours", "face_after", .lesson("puffy-eyes"))
    ]

    var body: some View {
        Screen {
            HStack { IconCircleButton(systemName: "chevron.left") { dismiss() }; Spacer() }.padding(.top, 6)
            Text("\(store.lessonsDone.count) LESSONS DONE").font(.inter(12, .semibold)).foregroundStyle(p.secondary)
            Text("Learn").font(.screenTitle).foregroundStyle(p.text)
            NavigationLink(value: Route.lesson("gua-sha")) {
                UpNextCard(image: "lesson_guasha", tag: "Today's 2-min lesson", title: "Gua sha for morning puffiness", sub: "5 steps · light pressure")
                    .frame(height: 230)
            }
            .buttonStyle(PressStyle())
            SectionHeader(title: "Sections", trailing: "\(sections.count)")
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible())], spacing: 10) {
                ForEach(sections.indices, id: \.self) { i in
                    let s = sections[i]
                    NavigationLink(value: s.3) {
                        HStack(spacing: 10) {
                            PhotoTile(image: s.2, symbol: "book", radius: 10).frame(width: 40, height: 40)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(s.0).font(.inter(13, .semibold)).foregroundStyle(p.text)
                                Text(s.1).font(.inter(10)).foregroundStyle(p.secondary).lineLimit(2)
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(10)
                        .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
                        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(p.card))
                        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(p.cardStroke, lineWidth: 1))
                    }
                    .buttonStyle(PressStyle())
                    .stagger(i)
                }
            }
            NavigationLink(value: Route.treatments) {
                RowItem(icon: "cross.case", title: "Treatments 18+", sub: "What clinics offer, risks and recovery")
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(p.card))
            }
            .buttonStyle(.plain)
        }
    }
}

// MARK: - Lesson detail (shared by every lesson)

struct LessonDetailView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let id: String
    @State private var checked: Set<String> = []
    @State private var added = false

    var body: some View {
        if id == "supplements" {
            SupplementsView()
        } else {
            detail(LessonBook.lesson(id))
        }
    }

    private func detail(_ l: Lesson) -> some View {
        ZStack(alignment: .top) {
            p.background.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    GeometryReader { g in
                        let y = g.frame(in: .global).minY
                        ZStack(alignment: .bottomLeading) {
                            PhotoTile(image: l.image, symbol: l.symbol, radius: 0)
                            LinearGradient(colors: [.clear, .black.opacity(0.75)], startPoint: .center, endPoint: .bottom)
                            VStack(alignment: .leading, spacing: 6) {
                                Text(l.tag.uppercased()).font(.inter(10, .bold)).foregroundStyle(Color(hex: 0x1B2418))
                                    .padding(.horizontal, 8).frame(height: 22).background(Capsule().fill(Color(hex: 0xC8EE7A)))
                                Text(l.title).font(.inter(26, .bold)).foregroundStyle(.white)
                                Text(l.sub).font(.inter(13)).foregroundStyle(.white.opacity(0.85))
                            }
                            .padding(20)
                        }
                        .frame(width: g.size.width, height: 320 + max(y, 0))
                        .offset(y: -max(y, 0))
                    }
                    .frame(height: 320)

                    VStack(alignment: .leading, spacing: 14) {
                        HStack(spacing: 8) {
                            ForEach(l.stats.indices, id: \.self) { i in
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(l.stats[i].value).font(.inter(16, .bold)).foregroundStyle(p.text).minimumScaleFactor(0.7).lineLimit(1)
                                    Text(l.stats[i].label).font(.inter(10)).foregroundStyle(p.secondary)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(10)
                                .background(RoundedRectangle(cornerRadius: 14).fill(p.card))
                                .overlay(RoundedRectangle(cornerRadius: 14).stroke(p.cardStroke, lineWidth: 1))
                                .stagger(i)
                            }
                        }
                        ForEach(l.sections.indices, id: \.self) { si in
                            let s = l.sections[si]
                            Text(s.title).font(.cardTitle).foregroundStyle(p.text).padding(.top, 4)
                            Card(padding: 0) {
                                VStack(spacing: 0) {
                                    ForEach(s.items.indices, id: \.self) { ii in
                                        let key = "\(si)-\(ii)"
                                        Button {
                                            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                                                if checked.contains(key) { checked.remove(key) } else { checked.insert(key); Haptics.tap() }
                                            }
                                        } label: {
                                            HStack(alignment: .top, spacing: 12) {
                                                ZStack {
                                                    Circle().fill(p.chip).frame(width: 24, height: 24)
                                                    if checked.contains(key) {
                                                        Image(systemName: "checkmark").font(.system(size: 11, weight: .bold)).foregroundStyle(p.accentText)
                                                            .transition(.scale)
                                                    } else {
                                                        Text("\(ii + 1)").font(.inter(11, .bold)).foregroundStyle(p.accentText)
                                                    }
                                                }
                                                VStack(alignment: .leading, spacing: 2) {
                                                    Text(s.items[ii].0).font(.inter(14, .semibold)).foregroundStyle(p.text)
                                                    Text(s.items[ii].1).font(.inter(12)).foregroundStyle(p.secondary)
                                                }
                                                Spacer()
                                            }
                                            .padding(12)
                                            .contentShape(Rectangle())
                                        }
                                        .buttonStyle(.plain)
                                        if ii < s.items.count - 1 { HairLine().padding(.leading, 48) }
                                    }
                                }
                            }
                        }
                        if let n = l.note { InlineNote(icon: "exclamationmark.triangle", text: n) }
                    }
                    .padding(20)
                }
                .padding(.bottom, 110)
            }
            .ignoresSafeArea(edges: .top)

            HStack {
                IconCircleButton(systemName: "chevron.left") { dismiss() }
                Spacer()
                IconCircleButton(systemName: "bookmark") { Haptics.tap() }
            }
            .padding(.horizontal, 20)

            VStack {
                Spacer()
                PrimaryButton(title: added ? "Added" : l.cta, icon: added ? "checkmark" : "arrow.right", style: .lime) {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) { added = true }
                    store.lessonsDone.insert(l.title)
                    store.xp += 10
                    Haptics.success()
                }
                .padding(.horizontal, 20).padding(.bottom, 12)
            }
        }
    }
}

// MARK: - Supplements

struct SupplementsView: View {
    @Environment(\.palette) private var p
    @Environment(\.dismiss) private var dismiss
    @State private var on: Set<String> = ["Creatine", "Vitamin D3"]
    private let items: [(String, String)] = [
        ("Creatine", "5 g · any time"), ("Whey protein", "1 scoop · after the gym"),
        ("Vitamin D3", "1,000 IU · with breakfast"), ("Omega-3", "250 mg · with dinner")
    ]

    var body: some View {
        Screen {
            HStack {
                IconCircleButton(systemName: "chevron.left") { dismiss() }
                Spacer()
                Text("Supplements").font(.inter(16, .semibold)).foregroundStyle(p.text)
                Spacer()
                Color.clear.frame(width: 36, height: 36)
            }
            .padding(.top, 6)
            ZStack(alignment: .bottomLeading) {
                PhotoTile(image: "lesson_supplements", symbol: "pills", radius: 22).frame(height: 160)
                LinearGradient(colors: [.clear, .black.opacity(0.7)], startPoint: .center, endPoint: .bottom)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                Text("Optional. Food comes first.").font(.inter(17, .bold)).foregroundStyle(.white).padding(16)
            }
            Card(padding: 0) {
                VStack(spacing: 0) {
                    ForEach(items.indices, id: \.self) { i in
                        HStack {
                            if items[i].0 == "Creatine" {
                                NavigationLink(value: Route.lesson("creatine")) { label(i) }.buttonStyle(.plain)
                            } else { label(i) }
                            Spacer()
                            Toggle("", isOn: Binding(get: { on.contains(items[i].0) }, set: { v in
                                withAnimation { if v { on.insert(items[i].0) } else { on.remove(items[i].0) } }
                            }))
                            .labelsHidden().tint(p.accent)
                        }
                        .padding(12)
                        if i < items.count - 1 { HairLine() }
                    }
                }
            }
            RowItem(icon: "bell", title: "Remind me", value: "With breakfast")
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(p.card))
            InlineNote(icon: "exclamationmark.triangle", text: "Check with a doctor or pharmacist first. Adults only.")
        }
    }

    private func label(_ i: Int) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(items[i].0).font(.inter(14, .semibold)).foregroundStyle(p.text)
            Text(items[i].1).font(.inter(11)).foregroundStyle(p.secondary)
        }
    }
}

// MARK: - Lesson player

struct LessonPlayerView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppStore.self) private var store
    @State private var t: Double = 0
    @State private var playing = true
    @State private var liked = false
    @State private var done = false
    private let length: Double = 25
    private let tick = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            PhotoTile(image: "player_rinse", symbol: "drop.fill", radius: 0).ignoresSafeArea()
                .scaleEffect(1 + t / length * 0.08)
            LinearGradient(colors: [.black.opacity(0.4), .clear, .black.opacity(0.9)], startPoint: .top, endPoint: .bottom).ignoresSafeArea()
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text("Looks AI · Learn").font(.inter(14, .semibold)).foregroundStyle(.white)
                    Spacer()
                    Button { dismiss() } label: {
                        Image(systemName: "xmark").foregroundStyle(.white).frame(width: 34, height: 34).background(Circle().fill(.white.opacity(0.15)))
                    }
                }
                HStack(spacing: 4) {
                    ForEach(0..<3, id: \.self) { i in
                        Capsule().fill(i == 0 ? Color(hex: 0xCEF668) : .white.opacity(0.25)).frame(height: 3)
                    }
                }.padding(.top, 12)
                Spacer()
                HStack {
                    Spacer()
                    VStack(spacing: 14) {
                        side(liked ? "heart.fill" : "heart") { liked.toggle() }
                        side("bookmark") {}
                        ShareLink(item: "Rinse and cleanse, a 25-second lesson from Looks AI") {
                            Image(systemName: "square.and.arrow.up").foregroundStyle(.white).frame(width: 44, height: 44).background(Circle().fill(.white.opacity(0.15)))
                        }
                    }
                }
                HStack {
                    Text("STEP 1 OF 3").font(.inter(10, .bold)).foregroundStyle(Color(hex: 0x0C0C0E))
                        .padding(.horizontal, 8).frame(height: 22).background(Capsule().fill(Color(hex: 0xCEF668)))
                    Spacer()
                    Label("30 sec", systemImage: "clock").font(.inter(11)).foregroundStyle(.white)
                        .padding(.horizontal, 8).frame(height: 24).background(Capsule().stroke(.white.opacity(0.5)))
                }
                Text("Rinse and cleanse").font(.inter(28, .bold)).foregroundStyle(.white).padding(.top, 10)
                Text("Lukewarm water and a gentle cleanser.\nPat dry, don't rub.").font(.inter(14)).foregroundStyle(.white.opacity(0.85)).padding(.top, 4)
                Slider(value: $t, in: 0...length).tint(Color(hex: 0xCEF668)).padding(.top, 14)
                HStack {
                    Text(String(format: "0:%02d", Int(t))); Spacer(); Text("0:25")
                }.font(.inter(11)).foregroundStyle(.white.opacity(0.7))
                Button {
                    if !done { store.xp += 10; store.lessonsDone.insert("Morning skin routine") }
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) { done = true }
                    Haptics.success()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) { dismiss() }
                } label: {
                    Text(done ? "Watched · +10 XP" : "Mark as watched · +10 XP").font(.inter(16, .semibold)).foregroundStyle(Color(hex: 0x0C0C0E))
                        .frame(maxWidth: .infinity).frame(height: 54).background(Capsule().fill(Color(hex: 0xCEF668)))
                }
                .buttonStyle(PressStyle())
                .padding(.top, 14)
                HStack {
                    Label("Captions on", systemImage: "captions.bubble").font(.inter(11)).foregroundStyle(.white.opacity(0.8))
                    Spacer()
                    Text("Next: Breakfast that keeps you full ›").font(.inter(11)).foregroundStyle(.white.opacity(0.8))
                }
                .padding(.top, 10)
            }
            .padding(.horizontal, 20).padding(.bottom, 12)
        }
        .preferredColorScheme(.dark)
        .onTapGesture(count: 2) { liked = true; Haptics.tap() }
        .onReceive(tick) { _ in
            guard playing, t < length else { return }
            t = min(length, t + 0.1)
        }
    }

    private func side(_ icon: String, action: @escaping () -> Void) -> some View {
        Button { action(); Haptics.tap() } label: {
            Image(systemName: icon).foregroundStyle(.white).frame(width: 44, height: 44).background(Circle().fill(.white.opacity(0.15)))
                .symbolEffect(.bounce, value: liked)
        }
    }
}

// MARK: - Find your brow shape

struct BrowShapeView: View {
    @Environment(\.palette) private var p
    @Environment(\.dismiss) private var dismiss
    @State private var shape = "Soft angle"
    @State private var tab = "Brows"

    var body: some View {
        Screen {
            HStack { IconCircleButton(systemName: "chevron.left") { dismiss() }; Spacer() }.padding(.top, 6)
            Picker("", selection: $tab) { Text("Brows").tag("Brows"); Text("Beard").tag("Beard") }
                .pickerStyle(.segmented)
            Text("Find your brow shape").font(.screenTitle).foregroundStyle(p.text)
            ZStack {
                FacePhoto(radius: 22).frame(height: 260)
                BrowGuide(shape: shape).stroke(Color(hex: 0xC8EE7A), style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .frame(width: 200, height: 40).offset(y: -40)
                    .animation(.spring(response: 0.5, dampingFraction: 0.7), value: shape)
            }
            HStack(spacing: 8) {
                ForEach(["Straight", "Soft angle", "Rounded"], id: \.self) { s in
                    Button { withAnimation { shape = s }; Haptics.tap() } label: { Chip(text: s, selected: shape == s) }
                        .buttonStyle(.plain)
                }
            }
            InlineNote(icon: "info.circle", text: "Only you pick this. We never guess from a photo.")
            NavigationLink(value: Route.browTint) {
                RowItem(icon: "pencil.tip", title: "Fuller brows, no dye", sub: "Pencil or tinted gel")
                    .padding(12).background(RoundedRectangle(cornerRadius: 16).fill(p.card))
            }
            .buttonStyle(.plain)
        }
    }
}

struct BrowGuide: Shape {
    var shape: String
    func path(in r: CGRect) -> Path {
        let lift: CGFloat = shape == "Straight" ? 0.15 : (shape == "Rounded" ? 0.7 : 0.9)
        let peak: CGFloat = shape == "Rounded" ? 0.5 : 0.65
        var p = Path()
        // Left brow: inner end on the right
        let l0 = CGPoint(x: r.minX + r.width * 0.40, y: r.maxY)
        let l1 = CGPoint(x: r.minX, y: r.maxY * 0.85)
        p.move(to: l0)
        p.addQuadCurve(to: l1, control: CGPoint(x: r.minX + r.width * 0.40 * (1 - peak), y: r.maxY - r.height * lift * 1.6))
        // Right brow: mirror image
        let r0 = CGPoint(x: r.minX + r.width * 0.60, y: r.maxY)
        let r1 = CGPoint(x: r.maxX, y: r.maxY * 0.85)
        p.move(to: r0)
        p.addQuadCurve(to: r1, control: CGPoint(x: r.maxX - r.width * 0.40 * (1 - peak), y: r.maxY - r.height * lift * 1.6))
        return p
    }
}

// MARK: - Treatments 18+

enum TreatmentKind { case lipFiller, nose }

struct TreatmentsHubView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        if store.profile.teenMode { TreatmentsTeenView() } else {
            Screen {
                HStack { IconCircleButton(systemName: "chevron.left") { dismiss() }; Spacer() }.padding(.top, 6)
                UpNextCard(image: "treat_clinic", tag: "18+", title: "Treatments", sub: "What clinics offer, the risks and the recovery")
                    .frame(height: 220)
                InlineNote(icon: "info.circle", text: "Information only. Looks AI doesn't recommend treatments. Talk to a qualified clinician.")
                SectionHeader(title: "Non-surgical")
                NavigationLink(value: Route.lipFiller) { row("Lip filler", "Lasts 6 to 12 months · from $500") }.buttonStyle(.plain)
                row("Anti-wrinkle injections", "Lasts 3 to 4 months")
                row("Laser for acne scars", "3 to 5 sessions")
                SectionHeader(title: "Surgical")
                NavigationLink(value: Route.treatmentsSurgical) { row("See surgical options", "Nose, eyelids, chin") }.buttonStyle(.plain)
            }
        }
    }

    private func row(_ t: String, _ s: String) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(t).font(.inter(14, .semibold)).foregroundStyle(p.text)
                Text(s).font(.inter(11)).foregroundStyle(p.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(p.secondary)
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(p.card))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(p.cardStroke, lineWidth: 1))
    }
}

struct TreatmentsSurgicalView: View {
    @Environment(\.palette) private var p
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        Screen {
            HStack { IconCircleButton(systemName: "chevron.left") { dismiss() }; Spacer() }.padding(.top, 6)
            UpNextCard(image: "treat_surgery", tag: "18+ · Surgical", title: "Surgery", sub: "Big decisions. Take your time.").frame(height: 220)
            NavigationLink(value: Route.noseSurgery) {
                RowItem(icon: "nose", title: "Nose surgery", sub: "Recovery 1 to 2 weeks, final look at 12 months")
                    .padding(12).background(RoundedRectangle(cornerRadius: 16).fill(p.card))
            }.buttonStyle(.plain)
            RowItem(icon: "eye", title: "Eyelid surgery", sub: "Recovery about 2 weeks", chevron: false)
                .padding(12).background(RoundedRectangle(cornerRadius: 16).fill(p.card))
            RowItem(icon: "face.smiling", title: "Chin implant", sub: "Recovery 1 to 2 weeks", chevron: false)
                .padding(12).background(RoundedRectangle(cornerRadius: 16).fill(p.card))
            InlineNote(icon: "heart", text: "Wait at least 3 months between deciding and booking. Feelings about your face change.")
        }
    }
}

struct TreatmentDetailView: View {
    @Environment(\.palette) private var p
    @Environment(\.dismiss) private var dismiss
    let kind: TreatmentKind
    var body: some View {
        let lip = kind == .lipFiller
        Screen {
            HStack { IconCircleButton(systemName: "chevron.left") { dismiss() }; Spacer() }.padding(.top, 6)
            UpNextCard(image: lip ? "treat_lip" : "treat_nose", tag: "18+", title: lip ? "Lip filler" : "Nose surgery",
                       sub: lip ? "Hyaluronic acid · reversible" : "Rhinoplasty · permanent").frame(height: 220)
            HStack(spacing: 8) {
                stat(lip ? "6-12 mo" : "Permanent", "Lasts")
                stat(lip ? "1-3 days" : "1-2 wks", "Swelling")
                stat(lip ? "From $500" : "From $7,000", "Cost")
            }
            Card {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Risks to know").font(.cardTitle).foregroundStyle(p.text)
                    ForEach(lip ? ["Bruising and swelling", "Lumps, usually fixable", "Rare: blocked blood vessel. Choose a medical clinic."]
                                : ["Swelling for months", "Breathing changes", "About 1 in 10 people want a second surgery"], id: \.self) {
                        Label($0, systemImage: "exclamationmark.circle").font(.inter(13)).foregroundStyle(p.text)
                    }
                }
            }
            Card {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Questions to ask the clinic").font(.cardTitle).foregroundStyle(p.text)
                    ForEach(["Are you a doctor or nurse? What training?", "How many of these do you do a month?", "What happens if I don't like it?"], id: \.self) {
                        Label($0, systemImage: "questionmark.circle").font(.inter(13)).foregroundStyle(p.text)
                    }
                }
            }
        }
    }

    private func stat(_ v: String, _ l: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(v).font(.inter(14, .bold)).foregroundStyle(p.text).lineLimit(1).minimumScaleFactor(0.7)
            Text(l).font(.inter(10)).foregroundStyle(p.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 14).fill(p.card))
    }
}

struct TreatmentsTeenView: View {
    @Environment(\.palette) private var p
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        Screen {
            HStack {
                IconCircleButton(systemName: "chevron.left") { dismiss() }
                Spacer()
                Text("Treatments").font(.inter(16, .semibold)).foregroundStyle(p.text)
                Spacer()
                Color.clear.frame(width: 36, height: 36)
            }
            .padding(.top, 6)
            Spacer(minLength: 60)
            Image(systemName: "lock.fill").font(.system(size: 40)).foregroundStyle(p.accentText).frame(maxWidth: .infinity)
            Text("This section opens at 18").font(.inter(24, .bold)).foregroundStyle(p.text).frame(maxWidth: .infinity)
            Text("Your face is still changing. Sleep, skin care and training do the most right now.")
                .font(.body15).foregroundStyle(p.secondary).multilineTextAlignment(.center).frame(maxWidth: .infinity)
            NavigationLink(value: Route.lesson("skin-routine")) {
                Text("See my skin routine").font(.inter(16, .semibold)).foregroundStyle(p.onAccent)
                    .frame(maxWidth: .infinity).frame(height: 54).background(Capsule().fill(p.accent))
            }
            .buttonStyle(PressStyle())
        }
    }
}

// MARK: - Glo chat

struct GloChatView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var messages: [(Bool, String)] = [
        (false, "Hey! I moved dinner to 6 PM in your plan. Bring water to the gym."),
        (true, "What should I eat before the gym tonight?"),
        (false, "Something light with protein, about 60 to 90 minutes before. Greek yogurt with a banana works well.")
    ]
    @State private var draft = ""
    @State private var typing = false

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button { dismiss() } label: { Image(systemName: "chevron.down").foregroundStyle(p.text) }
                Spacer()
                VStack(spacing: 2) {
                    GloOrb(size: 30)
                    Text(store.profile.companion).font(.inter(14, .semibold)).foregroundStyle(p.text)
                }
                Spacer()
                Color.clear.frame(width: 20, height: 20)
            }
            .padding(.horizontal, 20).padding(.vertical, 12)

            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 10) {
                        ForEach(messages.indices, id: \.self) { i in
                            let m = messages[i]
                            HStack {
                                if m.0 { Spacer(minLength: 50) }
                                Text(m.1).font(.inter(14)).foregroundStyle(m.0 ? p.onAccent : p.text)
                                    .padding(12)
                                    .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(m.0 ? p.accent : p.card))
                                    .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(m.0 ? .clear : p.cardStroke, lineWidth: 1))
                                if !m.0 { Spacer(minLength: 50) }
                            }
                            .id(i)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                        }
                        if typing {
                            HStack {
                                TypingDots().padding(14).background(RoundedRectangle(cornerRadius: 18).fill(p.card))
                                Spacer()
                            }
                            .id("typing")
                        }
                    }
                    .padding(.horizontal, 16)
                }
                .onChange(of: messages.count) { _, _ in
                    withAnimation { proxy.scrollTo(messages.count - 1, anchor: .bottom) }
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(["Swap tonight's dinner", "I missed a day", "Make tomorrow lighter"], id: \.self) { s in
                        Button { send(s) } label: { Chip(text: s) }.buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
            }
            .padding(.vertical, 8)

            HStack(spacing: 8) {
                TextField("Ask \(store.profile.companion) anything", text: $draft)
                    .font(.inter(14)).padding(.horizontal, 16).frame(height: 46)
                    .background(Capsule().fill(p.card))
                    .overlay(Capsule().stroke(p.cardStroke, lineWidth: 1))
                    .onSubmit { send(draft) }
                Button { send(draft) } label: {
                    Image(systemName: "arrow.up").font(.system(size: 16, weight: .bold)).foregroundStyle(p.onAccent)
                        .frame(width: 46, height: 46).background(Circle().fill(p.accent))
                }
                .disabled(draft.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            .padding(.horizontal, 16).padding(.bottom, 12)
            Text("\(store.profile.companion) is always kind. It never comments on how you look.")
                .font(.inter(10)).foregroundStyle(p.secondary).padding(.bottom, 8)
        }
        .background(GlowBackground())
    }

    private func send(_ text: String) {
        let t = text.trimmingCharacters(in: .whitespaces)
        guard !t.isEmpty else { return }
        draft = ""
        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) { messages.append((true, t)) }
        withAnimation { typing = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                typing = false
                messages.append((false, GloBrain.reply(to: t, name: store.profile.name)))
            }
            Haptics.tap()
        }
    }
}

/// Offline replies. There is no server in this build, so Glo answers from a small set of kind, practical tips.
enum GloBrain {
    static func reply(to t: String, name: String) -> String {
        let l = t.lowercased()
        if l.contains("missed") { return "That's fine, \(name). One missed day doesn't undo anything. Your streak freeze covered it. Let's pick up with one easy quest." }
        if l.contains("dinner") || l.contains("eat") || l.contains("food") { return "Chicken and veg stir-fry tonight? 20 minutes, 580 kcal, 42 g protein. I can swap it into your plan." }
        if l.contains("lighter") || l.contains("tired") || l.contains("busy") { return "Done. Tomorrow is 3 quests: stand tall, a glass of water with each meal, and bed by 11." }
        if l.contains("water") { return "You're at a good pace. Two more glasses before dinner gets you to your goal." }
        if l.contains("skin") || l.contains("spot") || l.contains("acne") { return "Keep it simple: gentle cleanser, moisturiser, SPF in the morning. Give anything new 6 weeks before judging it." }
        if l.contains("sleep") { return "Same bedtime every night is the biggest win. Screens off 30 minutes before. Want me to set a wind-down reminder?" }
        return "Good question. Small things, done daily, beat big plans done once. Want me to add this to tomorrow?"
    }
}

struct TypingDots: View {
    @Environment(\.palette) private var p
    @State private var on = false
    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<3, id: \.self) { i in
                Circle().fill(p.secondary).frame(width: 6, height: 6)
                    .offset(y: on ? -3 : 3)
                    .animation(.easeInOut(duration: 0.4).repeatForever().delay(Double(i) * 0.15), value: on)
            }
        }
        .onAppear { on = true }
    }
}
