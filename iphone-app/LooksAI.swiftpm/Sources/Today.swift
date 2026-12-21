import SwiftUI
import StoreKit

// MARK: - Today data

enum QuestBook {
    static let men: [Quest] = [
        Quest(title: "Stand tall", sub: "1 min, ears over shoulders", area: "Body"),
        Quest(title: "Posture check", sub: "30 sec at your desk", area: "Body"),
        Quest(title: "Voice warm-up", sub: "2 min, before your first call", area: "Confidence"),
        Quest(title: "Brave rep", sub: "Say hi to one new person", area: "Confidence"),
        Quest(title: "Morning skin routine", sub: "Cleanse, moisturiser, SPF", area: "Skin"),
        Quest(title: "Neck reset", sub: "4 moves · 2 min", area: "Body"),
        Quest(title: "2 litres of water", sub: "8 glasses through the day", area: "Skin"),
        Quest(title: "Night skin routine", sub: "Cleanse and moisturiser", area: "Skin"),
        Quest(title: "Scroll less tonight", sub: "Phone down by 10:30", area: "Confidence")
    ]
    static let women: [Quest] = [
        Quest(title: "Morning skin routine", sub: "Cleanse, moisturiser, SPF", area: "Skin"),
        Quest(title: "Posture check", sub: "30 sec at your desk", area: "Body"),
        Quest(title: "2 litres of water", sub: "8 glasses through the day", area: "Skin"),
        Quest(title: "Brave rep", sub: "Speak up once in a meeting", area: "Confidence"),
        Quest(title: "Screens off by 10:30", sub: "Phone on charge outside the bed", area: "Confidence"),
        Quest(title: "Neck reset", sub: "4 moves · 2 min", area: "Body"),
        Quest(title: "Stand tall", sub: "1 min, ears over shoulders", area: "Body"),
        Quest(title: "Night skin routine", sub: "Cleanse and moisturiser", area: "Skin"),
        Quest(title: "Voice warm-up", sub: "2 min, before your first call", area: "Confidence")
    ]
    static let light: [Quest] = [
        Quest(title: "Stand tall", sub: "1 min, ears over shoulders", area: "Body"),
        Quest(title: "Water at your desk", sub: "A full bottle before lunch", area: "Skin"),
        Quest(title: "2-min neck reset", sub: "Between study blocks", area: "Body")
    ]
    static func player(for q: Quest) -> PlayerKind? {
        switch q.title {
        case "Stand tall": return .standTall
        case "Morning skin routine", "Night skin routine": return .skin
        case "Neck reset", "2-min neck reset": return .neck
        default: return nil
        }
    }
}

// MARK: - Today

struct TodayView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    @State private var showDifferentWeek = false

    private var quests: [Quest] {
        if store.lightWeek { return QuestBook.light }
        return store.isWomen ? QuestBook.women : QuestBook.men
    }
    private var doneCount: Int { quests.filter { store.today.quests.contains($0.title) }.count }

    var body: some View {
        Screen {
            header
            if store.paused {
                NavigationLink(value: Route.paused) {
                    InlineNote(icon: "pause.circle", text: "Everything is paused. Tap to see what still runs.")
                }.buttonStyle(.plain)
            }
            planCard.stagger(1)
            if store.lightWeek {
                Button { showDifferentWeek = true } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "graduationcap").foregroundStyle(p.accentText)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Exam week · light plan").font(.inter(13, .semibold)).foregroundStyle(p.text)
                            Text("3 quests a day. Streak paused until \(PlanDates.weekday(PlanDates.day(4))).").font(.inter(11)).foregroundStyle(p.secondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(p.secondary)
                    }
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(p.chip))
                }
                .buttonStyle(.plain)
            }
            SectionHeader(title: "Quests", trailing: "\(doneCount * 10) of \(quests.count * 10) XP")
                .padding(.top, 4)
            questsCard.stagger(2)

            if doneCount == quests.count {
                NavigationLink(value: Route.allDone) {
                    InlineNote(icon: "checkmark.seal.fill", text: "All done for today. Tap to see tomorrow.")
                }.buttonStyle(.plain)
            }

            HStack {
                Text("Up next").font(.section).foregroundStyle(p.text)
                Spacer()
                Text("See all").font(.inter(13, .semibold)).foregroundStyle(p.accentText)
            }
            .padding(.top, 4)
            HStack(spacing: 10) {
                NavigationLink(value: Route.lesson("overnight-oats")) {
                    UpNextCard(image: "upnext_oats", tag: "Breakfast · 7:30", title: "Overnight oats", sub: "Cook-along · 0:26")
                }
                NavigationLink(value: store.isWomen ? Route.player(.neck) : Route.lessonPlayer) {
                    UpNextCard(image: store.isWomen ? "upnext_neck" : "upnext_skin",
                               tag: store.isWomen ? "Routine · 8:15" : "2-min lesson",
                               title: store.isWomen ? "Neck reset" : "Morning skin",
                               sub: store.isWomen ? "4 moves · 2 min" : "Video · 0:25")
                }
            }
            .buttonStyle(PressStyle())
            .stagger(3)

            Card {
                VStack(alignment: .leading, spacing: 10) {
                    Eyebrow(text: "Quote of the day")
                    Text(store.isWomen ? "You are allowed to take up space. Start with today."
                                       : "Small things, done daily, beat big plans done once.")
                        .font(.inter(19, .semibold)).foregroundStyle(p.text)
                    Text(store.profile.companion).font(.small).foregroundStyle(p.secondary)
                }
            }
            .stagger(4)

            HStack(spacing: 10) {
                NavigationLink(value: Route.checkIn) {
                    MiniLink(icon: "camera", title: "Sunday check-in")
                }
                Button { showDifferentWeek = true } label: {
                    MiniLink(icon: "calendar.badge.exclamationmark", title: "A different week?")
                }
            }
            .buttonStyle(PressStyle())
        }
        .sheet(isPresented: $showDifferentWeek) {
            DifferentWeekView()
                .environment(store)
                .environment(\.palette, p)
                .presentationDetents([.large])
                .presentationCornerRadius(28)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(Date().formatted(.dateTime.weekday(.wide).month(.abbreviated).day()).uppercased())
                    .font(.inter(12, .semibold)).kerning(0.5).foregroundStyle(p.secondary)
                Spacer()
                StreakPill()
                AvatarLink()
            }
            Text(greeting).font(.screenTitle).foregroundStyle(p.text)
        }
        .padding(.top, 8)
        .stagger(0)
    }

    private var greeting: String {
        let h = Calendar.current.component(.hour, from: Date())
        if h < 12 { return "Good morning" }
        if h < 18 { return "Good afternoon" }
        return "Good evening"
    }

    private var planCard: some View {
        let areas = store.isWomen ? ["Skin", "Body", "Confidence"] : ["Body", "Skin", "Confidence"]
        return Card {
            HStack(spacing: 20) {
                ZStack {
                    Ring(progress: Double(doneCount) / Double(max(quests.count, 1)), size: 100, line: 11)
                    VStack(spacing: 0) {
                        Text("\(doneCount)/\(quests.count)").font(.inter(26, .bold)).foregroundStyle(p.text)
                            .contentTransition(.numericText(value: Double(doneCount)))
                        Text("done").font(.inter(12)).foregroundStyle(p.secondary)
                    }
                }
                VStack(alignment: .leading, spacing: 10) {
                    Text("Today's plan").font(.cardTitle).foregroundStyle(p.text)
                    ForEach(areas, id: \.self) { a in
                        let qa = quests.filter { $0.area == a }
                        let d = qa.filter { store.today.quests.contains($0.title) }.count
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(a).font(.inter(13)).foregroundStyle(p.text)
                                Spacer()
                                Text("\(d)/\(qa.count)").font(.inter(12)).foregroundStyle(p.secondary)
                            }
                            Bar(progress: qa.isEmpty ? 0 : Double(d) / Double(qa.count))
                        }
                    }
                }
            }
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: doneCount)
    }

    private var questsCard: some View {
        Card(padding: 0) {
            VStack(spacing: 0) {
                ForEach(Array(quests.enumerated()), id: \.element.id) { i, q in
                    QuestRow(quest: q)
                    if i < quests.count - 1 { HairLine().padding(.leading, 56) }
                }
            }
        }
    }
}

struct QuestRow: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    let quest: Quest
    @State private var burst = false

    var body: some View {
        let done = store.today.quests.contains(quest.title)
        HStack(spacing: 14) {
            Button {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.55)) { store.toggleQuest(quest) }
                if !done { burst.toggle() }
            } label: {
                CheckCircle(done: done, size: 26)
                    .overlay {
                        Circle().stroke(p.accent, lineWidth: 2)
                            .scaleEffect(burst ? 1.9 : 1).opacity(burst ? 0 : 0.0001)
                            .animation(.easeOut(duration: 0.5), value: burst)
                    }
            }
            .buttonStyle(.plain)

            Group {
                if let k = QuestBook.player(for: quest) {
                    NavigationLink(value: Route.player(k)) { labels(done: done) }
                } else {
                    labels(done: done)
                }
            }
            .buttonStyle(.plain)
            Spacer()
            XPChip(xp: quest.xp)
                .opacity(done ? 0.5 : 1)
        }
        .padding(.horizontal, 16).padding(.vertical, 13)
    }

    private func labels(done: Bool) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(quest.title).font(.inter(15, .semibold)).foregroundStyle(p.text)
            Text(done ? "Done \(Date().formatted(date: .omitted, time: .shortened))" : quest.sub)
                .font(.inter(12)).foregroundStyle(p.secondary)
                .contentTransition(.opacity)
        }
        .contentShape(Rectangle())
    }
}

struct UpNextCard: View {
    let image: String
    let tag: String
    let title: String
    let sub: String
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            PhotoTile(image: image, symbol: "play.circle", radius: 22)
            LinearGradient(colors: [.clear, .black.opacity(0.85)], startPoint: .center, endPoint: .bottom)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.inter(15, .semibold)).foregroundStyle(.white)
                HStack(spacing: 4) {
                    Image(systemName: "play.circle.fill").font(.system(size: 11))
                    Text(sub).font(.inter(11))
                }.foregroundStyle(.white.opacity(0.85))
            }
            .padding(12)
            VStack {
                HStack {
                    Text(tag.uppercased()).font(.inter(10, .bold)).foregroundStyle(Color(hex: 0x1B2418))
                        .padding(.horizontal, 8).frame(height: 22).background(Capsule().fill(Color(hex: 0xC8EE7A)))
                    Spacer()
                }
                Spacer()
            }.padding(10)
        }
        .frame(height: 190)
    }
}

struct MiniLink: View {
    @Environment(\.palette) private var p
    let icon: String
    let title: String
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon).font(.system(size: 13, weight: .semibold)).foregroundStyle(p.accentText)
            Text(title).font(.inter(12, .semibold)).foregroundStyle(p.text).lineLimit(1)
            Spacer(minLength: 0)
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(p.card))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(p.cardStroke, lineWidth: 1))
    }
}

// MARK: - Guided players (Stand tall, skin routine, neck reset)

enum PlayerKind: String, Hashable {
    case standTall, skin, neck
}

struct PlayerStep {
    let eyebrow: String
    let title: String
    let body: String
    let seconds: Int
}

struct PlayerView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppStore.self) private var store
    let kind: PlayerKind
    @State private var step = 0
    @State private var left: Int = 0
    @State private var running = true
    @State private var finished = false
    private let tick = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var tag: String {
        switch kind {
        case .standTall: return "Stand tall · 1 min"
        case .skin: return "Skin routine"
        case .neck: return "Neck reset · 2 min"
        }
    }
    private var image: String {
        switch kind {
        case .standTall: return "player_stand"
        case .skin: return "player_skin"
        case .neck: return "player_neck"
        }
    }
    private var steps: [PlayerStep] {
        switch kind {
        case .standTall: return [
            PlayerStep(eyebrow: "Cue 1 of 4", title: "Feet under hips", body: "Weight even on both feet. Soft knees.", seconds: 15),
            PlayerStep(eyebrow: "Cue 2 of 4", title: "Ears over shoulders", body: "Tuck your chin a little and grow tall through the top of your head.", seconds: 15),
            PlayerStep(eyebrow: "Cue 3 of 4", title: "Shoulders down and back", body: "Slide your shoulder blades into your back pockets.", seconds: 15),
            PlayerStep(eyebrow: "Cue 4 of 4", title: "Slow breath", body: "Breathe into your belly. Stay tall as you breathe out.", seconds: 15)]
        case .skin: return [
            PlayerStep(eyebrow: "Cleanse", title: "Cleanse", body: "Lukewarm water and a gentle cleanser. 30 seconds, then rinse.", seconds: 30),
            PlayerStep(eyebrow: "Pat dry", title: "Pat dry", body: "Press a clean towel to your face. Don't rub. Leave your skin a little damp for moisturiser.", seconds: 15),
            PlayerStep(eyebrow: "Moisturiser", title: "Moisturiser", body: "A pea-sized amount. Press it in, from the centre out.", seconds: 20),
            PlayerStep(eyebrow: "SPF", title: "SPF", body: "Two finger lengths for face and neck. Every morning, even when it's cloudy.", seconds: 20)]
        case .neck: return [
            PlayerStep(eyebrow: "Move 1 of 4", title: "Chin tucks", body: "Slide your chin straight back. Hold for 3 seconds. Repeat 6 times.", seconds: 30),
            PlayerStep(eyebrow: "Move 2 of 4", title: "Side neck stretch", body: "Ear toward your shoulder. Hold for 5 slow breaths, then switch sides.", seconds: 30),
            PlayerStep(eyebrow: "Move 3 of 4", title: "Shoulder rolls", body: "Big slow circles, backwards. 8 times.", seconds: 30),
            PlayerStep(eyebrow: "Move 4 of 4", title: "Wall angels", body: "Back to the wall. Slide your arms up and down slowly. 6 times.", seconds: 30)]
        }
    }

    var body: some View {
        let s = steps[step]
        ZStack {
            Color.black.ignoresSafeArea()
            PhotoTile(image: image, symbol: "figure.stand", radius: 0)
                .ignoresSafeArea()
                .scaleEffect(running ? 1.06 : 1.0)
                .animation(.easeInOut(duration: 8).repeatForever(autoreverses: true), value: running)
            LinearGradient(colors: [.black.opacity(0.35), .clear, .black.opacity(0.9)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text(tag.uppercased()).font(.inter(11, .bold)).foregroundStyle(Color(hex: 0x0C0C0E))
                        .padding(.horizontal, 10).frame(height: 24).background(Capsule().fill(Color(hex: 0xCEF668)))
                    Spacer()
                    Button { dismiss() } label: {
                        Image(systemName: "xmark").font(.system(size: 14, weight: .semibold)).foregroundStyle(.white)
                            .frame(width: 34, height: 34).background(Circle().fill(.white.opacity(0.15)))
                    }
                }
                HStack(spacing: 4) {
                    ForEach(steps.indices, id: \.self) { i in
                        Capsule().fill(i <= step ? Color(hex: 0xCEF668) : .white.opacity(0.25)).frame(height: 3)
                    }
                }
                .padding(.top, 14)
                .animation(.easeInOut, value: step)

                Spacer()

                Group {
                    Text(s.eyebrow.uppercased()).font(.inter(11, .bold)).foregroundStyle(Color(hex: 0xCEF668))
                    Text(s.title).font(.inter(28, .bold)).foregroundStyle(.white).padding(.top, 6)
                    Text(s.body).font(.inter(15)).foregroundStyle(.white.opacity(0.85)).padding(.top, 6)
                }
                .id(step)
                .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .opacity))

                HStack(spacing: 28) {
                    roundButton("backward.fill") { go(step - 1) }
                    ZStack {
                        Circle().stroke(.white.opacity(0.15), lineWidth: 7)
                        Circle().trim(from: 0, to: CGFloat(left) / CGFloat(max(s.seconds, 1)))
                            .stroke(Color(hex: 0xCEF668), style: StrokeStyle(lineWidth: 7, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                            .animation(.linear(duration: 1), value: left)
                        VStack(spacing: 0) {
                            Text(String(format: "0:%02d", left)).font(.inter(28, .bold)).foregroundStyle(.white)
                                .contentTransition(.numericText(countsDown: true))
                            Text("left").font(.inter(11)).foregroundStyle(.white.opacity(0.7))
                        }
                    }
                    .frame(width: 110, height: 110)
                    roundButton("forward.fill") { go(step + 1) }
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 22)

                HStack(spacing: 10) {
                    Button { running.toggle(); Haptics.tap() } label: {
                        Text(running ? "Pause" : "Resume").font(.inter(16, .semibold)).foregroundStyle(.white)
                            .frame(maxWidth: .infinity).frame(height: 54)
                            .background(Capsule().fill(.white.opacity(0.12)))
                    }
                    Button { finish() } label: {
                        Text(step == steps.count - 1 ? "Done +10 XP" : "Next").font(.inter(16, .semibold))
                            .foregroundStyle(Color(hex: 0x0C0C0E))
                            .frame(maxWidth: .infinity).frame(height: 54)
                            .background(Capsule().fill(Color(hex: 0xCEF668)))
                    }
                }
                .buttonStyle(PressStyle())
                .padding(.top, 22)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 12)

            if finished {
                VStack(spacing: 12) {
                    Image(systemName: "checkmark.circle.fill").font(.system(size: 64)).foregroundStyle(Color(hex: 0xCEF668))
                        .symbolEffect(.bounce, value: finished)
                    Text("+10 XP").font(.inter(22, .bold)).foregroundStyle(.white)
                }
                .transition(.scale.combined(with: .opacity))
            }
        }
        .onAppear { left = steps[0].seconds }
        .onReceive(tick) { _ in
            guard running, !finished else { return }
            if left > 0 { withAnimation { left -= 1 } } else { go(step + 1) }
        }
        .statusBarHidden(false)
        .preferredColorScheme(.dark)
    }

    private func roundButton(_ icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon).font(.system(size: 14)).foregroundStyle(.white)
                .frame(width: 48, height: 48).background(Circle().fill(.white.opacity(0.12)))
        }
    }

    private func go(_ i: Int) {
        if i >= steps.count { finish(); return }
        guard i >= 0 else { return }
        withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) { step = i; left = steps[i].seconds }
        Haptics.tap()
    }

    private func finish() {
        if step < steps.count - 1 { go(step + 1); return }
        let title: String = {
            switch kind {
            case .standTall: return "Stand tall"
            case .skin: return store.isWomen || Calendar.current.component(.hour, from: Date()) < 15 ? "Morning skin routine" : "Night skin routine"
            case .neck: return "Neck reset"
            }
        }()
        if !store.today.quests.contains(title) {
            store.toggleQuest(Quest(title: title, sub: "", area: ""))
        }
        withAnimation(.spring(response: 0.45, dampingFraction: 0.6)) { finished = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.3) { dismiss() }
    }
}

// MARK: - All done for today

struct AllDoneView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.requestReview) private var requestReview
    @State private var pop = false

    var body: some View {
        ZStack {
            GlowBackground()
            VStack(spacing: 0) {
                HStack {
                    IconCircleButton(systemName: "xmark") { dismiss() }
                    Spacer()
                    ShareLink(item: "I finished all my Looks AI quests today.") {
                        Image(systemName: "square.and.arrow.up").font(.system(size: 14, weight: .semibold)).foregroundStyle(p.text)
                            .frame(width: 36, height: 36).background(Circle().fill(p.card))
                    }
                }
                .padding(.top, 6)
                ZStack {
                    Ring(progress: 1, size: 150, line: 12)
                    VStack(spacing: 2) {
                        Image(systemName: "leaf.fill").font(.system(size: 26)).foregroundStyle(p.accentText)
                        Text("9/9").font(.inter(28, .bold)).foregroundStyle(p.text)
                        Text("done").font(.inter(12)).foregroundStyle(p.secondary)
                    }
                }
                .scaleEffect(pop ? 1 : 0.6)
                .padding(.top, 30)
                Text("All done for today").font(.inter(28, .bold)).foregroundStyle(p.text).padding(.top, 30)
                Text("Go enjoy your evening, \(store.profile.name).").font(.body15).foregroundStyle(p.secondary).padding(.top, 6)
                HStack(spacing: 10) {
                    statCard(icon: "bolt.fill", label: "XP today", value: "+\(store.today.quests.count * 10 + store.today.meals.count * 10)")
                    statCard(icon: "flame.fill", label: "Day streak", value: "\(store.streak)")
                }
                .padding(.top, 24)
                Card {
                    VStack(alignment: .leading, spacing: 10) {
                        Eyebrow(text: "Tomorrow · \(PlanDates.weekday(PlanDates.day(1)))", color: p.secondary)
                        Label("Wake up at \(store.profile.wake)", systemImage: "alarm")
                        Label("Overnight oats at 7:30", systemImage: "fork.knife")
                        Label("Stand tall, 1 min", systemImage: "figure.stand")
                    }
                    .font(.inter(13)).foregroundStyle(p.text)
                }
                .padding(.top, 10)
                Spacer()
                PrimaryButton(title: "Done", icon: nil, style: .lime) { dismiss() }.padding(.bottom, 12)
            }
            .padding(.horizontal, 20)
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.55)) { pop = true }
            Haptics.success()
            // Ask for a rating once, after the first full day of quests.
            if !Shot.active && !UserDefaults.standard.bool(forKey: "looksai.askedReview") {
                UserDefaults.standard.set(true, forKey: "looksai.askedReview")
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { requestReview() }
            }
        }
    }

    private func statCard(icon: String, label: String, value: String) -> some View {
        Card(padding: 14, radius: 18) {
            VStack(alignment: .leading, spacing: 6) {
                Label(label, systemImage: icon).font(.inter(11)).foregroundStyle(p.secondary)
                Text(value).font(.inter(24, .bold)).foregroundStyle(p.text)
            }
        }
    }
}

// MARK: - Sunday check-in

struct CheckInView: View {
    @Environment(\.palette) private var p
    @Environment(\.dismiss) private var dismiss
    @State private var showCam = false
    @State private var scan = false
    @State private var goResult = false

    var body: some View {
        ZStack {
            GlowBackground()
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Eyebrow(text: "Every Sunday · next \(PlanDates.short(nextSunday))")
                    Spacer()
                    IconCircleButton(systemName: "xmark") { dismiss() }
                }
                .padding(.top, 6)
                Text("Sunday check-in").font(.screenTitle).foregroundStyle(p.text)
                Text("Once a week, take one photo by the same window at the same angle. Over six weeks you'll see how rest, food and routine show up.")
                    .font(.inter(13)).foregroundStyle(p.secondary)
                ZStack {
                    FacePhoto(radius: 22)
                    Ellipse().stroke(style: StrokeStyle(lineWidth: 2, dash: [6, 5])).foregroundStyle(.white.opacity(0.9))
                        .frame(width: 150, height: 200)
                        .scaleEffect(scan ? 1.03 : 0.97)
                    CornerBrackets().stroke(.white.opacity(0.9), lineWidth: 2).padding(24)
                }
                .frame(height: 260)
                Card(padding: 0) {
                    VStack(spacing: 0) {
                        tip("sun.max", "Face a window for soft, even light")
                        HairLine()
                        tip("iphone", "Same spot, same time of day")
                        HairLine()
                        tip("lock", "Your photos stay on your phone")
                        HairLine()
                        tip("heart", "Looks AI never scores or rates faces")
                    }
                }
                Spacer()
                PrimaryButton(title: "Got it", icon: nil, style: .lime) { showCam = true }.padding(.bottom, 12)
            }
            .padding(.horizontal, 20)
        }
        .onAppear { withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) { scan = true } }
        .fullScreenCover(isPresented: $showCam) {
            CameraPicker(source: .camera) { img in
                PhotoVault.saveWeekly(img)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { goResult = true }
            }
            .ignoresSafeArea()
        }
        .navigationDestination(isPresented: $goResult) {
            CheckInResultView().toolbar(.hidden, for: .navigationBar)
        }
    }

    private var nextSunday: Date {
        let cal = Calendar.current
        return cal.nextDate(after: Date(), matching: DateComponents(weekday: 1), matchingPolicy: .nextTime) ?? Date()
    }

    private func tip(_ icon: String, _ t: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon).font(.system(size: 13)).foregroundStyle(p.accentText).frame(width: 22)
            Text(t).font(.inter(13)).foregroundStyle(p.text)
            Spacer()
        }
        .padding(.horizontal, 14).padding(.vertical, 12)
    }
}

/// "Adding up your week" then "Your week is in".
struct CheckInResultView: View {
    @Environment(\.palette) private var p
    @Environment(\.dismiss) private var dismiss
    @State private var progress = 0.0
    @State private var done = false
    @State private var spin = false

    var body: some View {
        ZStack {
            GlowBackground()
            VStack(spacing: 18) {
                Spacer()
                ZStack {
                    ForEach(0..<10, id: \.self) { i in
                        let a = Double(i) / 10 * 2 * .pi
                        PhotoTile(image: "week_\(i)", symbol: "photo", radius: 30)
                            .frame(width: 46, height: 46).clipShape(Circle())
                            .overlay(Circle().stroke(.white, lineWidth: 2))
                            .shadow(color: p.accent.opacity(done ? 0.7 : 0), radius: 10)
                            .offset(x: CGFloat(cos(a)) * 115, y: CGFloat(sin(a)) * 115)
                            .scaleEffect(progress > Double(i) / 10 ? 1 : 0.3)
                            .opacity(progress > Double(i) / 10 ? 1 : 0.2)
                    }
                    .rotationEffect(.degrees(spin ? 20 : 0))
                    Ring(progress: progress * 0.78, size: 120, line: 10)
                    Text("\(Int(progress * 78))%").font(.inter(26, .bold)).foregroundStyle(p.text)
                        .contentTransition(.numericText(value: progress))
                }
                .frame(height: 300)
                if done {
                    VStack(alignment: .leading, spacing: 10) {
                        Eyebrow(text: "Week 1 · \(PlanDates.range(PlanDates.day(-6), PlanDates.day(0)))", color: p.secondary)
                        Text("You kept 21 of 27 habits.\nSleep was your best area\nthis week.").font(.inter(24, .bold)).foregroundStyle(p.text)
                        HStack {
                            Pill(text: "+340 XP", icon: "bolt.fill")
                            Pill(text: "Best day Thursday", icon: "star")
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                } else {
                    Text("Adding up your week").font(.inter(22, .bold)).foregroundStyle(p.text)
                }
                Spacer()
                if done {
                    NavigationLink(value: Route.weeklyReport) {
                        Text("See my report").font(.inter(16, .semibold)).foregroundStyle(p.onAccent)
                            .frame(maxWidth: .infinity).frame(height: 54).background(Capsule().fill(p.accent))
                    }
                    .buttonStyle(PressStyle())
                    .padding(.bottom, 12)
                }
            }
            .padding(.horizontal, 20)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 3)) { progress = 1 }
            withAnimation(.easeInOut(duration: 6).repeatForever(autoreverses: true)) { spin = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.1) {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) { done = true }
                Haptics.success()
            }
        }
    }
}

// MARK: - A different week? (merged with the light-week preview)

struct DifferentWeekView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var pick = "Exams"
    @State private var pauseStreak = true
    @State private var from = PlanDates.day(1)
    @State private var to = PlanDates.day(4)

    private let options: [(String, String, String)] = [
        ("graduationcap", "Exams", "Study-friendly quests"),
        ("clock", "Shift work", "Quests move to your hours"),
        ("airplane", "Travelling", "No cooking, easy wins"),
        ("waveform.path.ecg", "Feeling unwell", "Rest first"),
        ("heart.fill", "Loss or grief", "Everything can pause"),
        ("ellipsis", "Something else", "")
    ]

    var body: some View {
        ZStack {
            p.background.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Text("A different week?").font(.inter(26, .bold)).foregroundStyle(p.text)
                        Spacer()
                        IconCircleButton(systemName: "xmark") { dismiss() }
                    }
                    .padding(.top, 20)
                    Text("Tell us what is going on and we will make the plan lighter. Nothing is lost.")
                        .font(.inter(13)).foregroundStyle(p.secondary)

                    Card(padding: 0) {
                        VStack(spacing: 0) {
                            ForEach(options.indices, id: \.self) { i in
                                let o = options[i]
                                Button {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) { pick = o.1 }
                                    Haptics.tap()
                                } label: {
                                    HStack(spacing: 12) {
                                        Image(systemName: o.0).font(.system(size: 13))
                                            .foregroundStyle(o.1 == "Loss or grief" ? Color(hex: 0xE5484D) : p.accentText)
                                            .frame(width: 30, height: 30)
                                            .background(RoundedRectangle(cornerRadius: 9).fill(p.chip))
                                        VStack(alignment: .leading, spacing: 1) {
                                            Text(o.1).font(.inter(14, .semibold)).foregroundStyle(p.text)
                                            if !o.2.isEmpty { Text(o.2).font(.inter(11)).foregroundStyle(p.secondary) }
                                        }
                                        Spacer()
                                        CheckCircle(done: pick == o.1, size: 20)
                                    }
                                    .padding(.horizontal, 12).padding(.vertical, 9)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                if i < options.count - 1 { HairLine().padding(.leading, 54) }
                            }
                        }
                    }

                    HStack(spacing: 10) {
                        dateCard("From", $from)
                        dateCard("To", $to)
                    }

                    Card(padding: 12, radius: 16) {
                        Toggle(isOn: $pauseStreak) {
                            Label("Pause my streak", systemImage: "flame").font(.inter(14, .semibold)).foregroundStyle(p.text)
                        }
                        .tint(p.accent)
                    }

                    // The light-week preview that used to be its own screen
                    VStack(alignment: .leading, spacing: 8) {
                        Eyebrow(text: "Your light week", color: p.secondary)
                        Card(padding: 0) {
                            VStack(spacing: 0) {
                                ForEach(lightQuests.indices, id: \.self) { i in
                                    HStack {
                                        Image(systemName: "circle").foregroundStyle(p.cardStroke)
                                        VStack(alignment: .leading, spacing: 1) {
                                            Text(lightQuests[i].0).font(.inter(13, .semibold)).foregroundStyle(p.text)
                                            Text(lightQuests[i].1).font(.inter(11)).foregroundStyle(p.secondary)
                                        }
                                        Spacer()
                                        XPChip(xp: 10)
                                    }
                                    .padding(.horizontal, 12).padding(.vertical, 9)
                                    .transition(.opacity)
                                    if i < lightQuests.count - 1 { HairLine() }
                                }
                            }
                        }
                        .animation(.easeInOut, value: pick)
                        Text(summary).font(.inter(11)).foregroundStyle(p.secondary)
                    }
                }
                .padding(.horizontal, 20).padding(.bottom, 100)
            }
            VStack {
                Spacer()
                PrimaryButton(title: "Adjust my plan", icon: nil, style: .lime) { apply() }
                    .padding(.horizontal, 20).padding(.bottom, 12)
            }
        }
    }

    private var lightQuests: [(String, String)] {
        switch pick {
        case "Exams": return [("Water at your desk", "A full bottle before lunch"), ("2-min neck reset", "Between study blocks"), ("Bed by 11", "Sleep locks in what you learned")]
        case "Shift work": return [("Stand tall", "Whenever your shift starts"), ("Water with every break", "Small sips count"), ("Wind down after work", "10 minutes, no screens")]
        case "Travelling": return [("Water on the move", "Refill at every stop"), ("Stand tall", "In every queue"), ("SPF before you leave", "Two finger lengths")]
        case "Feeling unwell": return [("Rest", "That is the quest today"), ("Water", "Little and often")]
        case "Loss or grief": return [("Nothing today", "Everything can wait")]
        default: return [("Stand tall", "1 min"), ("Water", "2 litres"), ("Bed on time", "Same time as usual")]
        }
    }

    private var summary: String {
        pick == "Loss or grief" ? "We pause everything. Come back when you're ready."
            : "\(lightQuests.count) quests a day. \(pauseStreak ? "Streak paused until \(PlanDates.short(to))." : "Your streak keeps going.")"
    }

    private func dateCard(_ label: String, _ d: Binding<Date>) -> some View {
        Card(padding: 12, radius: 16) {
            VStack(alignment: .leading, spacing: 2) {
                Text(label).font(.inter(11)).foregroundStyle(p.secondary)
                DatePicker("", selection: d, displayedComponents: .date).labelsHidden()
            }
        }
    }

    private func apply() {
        Haptics.success()
        if pick == "Loss or grief" {
            store.paused = true
        } else {
            store.lightWeek = true
            store.lightWeekReason = pick
        }
        dismiss()
    }
}

// MARK: - Exam week plan

struct ExamWeekView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack(alignment: .top) {
            p.background.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    PhotoTile(image: "exam_desk", symbol: "book", radius: 0).frame(height: 260).clipped()
                    VStack(alignment: .leading, spacing: 14) {
                        Eyebrow(text: "\(PlanDates.short(PlanDates.day(1))) to \(PlanDates.short(PlanDates.day(4)))")
                        Text("Exam week plan").font(.inter(26, .bold)).foregroundStyle(p.text)
                        HStack(spacing: 10) {
                            stat("Quests a day", "3", "list.bullet")
                            stat("Streak", "Paused", "flame")
                        }
                        Text("Study-friendly quests").font(.section).foregroundStyle(p.text)
                        Card(padding: 0) {
                            VStack(spacing: 0) {
                                ForEach(QuestBook.light) { q in
                                    HStack {
                                        Text(q.title).font(.inter(14, .semibold)).foregroundStyle(p.text)
                                        Spacer()
                                        XPChip(xp: 10)
                                    }
                                    .padding(14)
                                }
                            }
                        }
                        RowItem(icon: "bell", title: "Reminders", value: "After 5 PM only")
                    }
                    .padding(20)
                    .background(RoundedRectangle(cornerRadius: 28, style: .continuous).fill(p.background))
                    .offset(y: -24)
                }
                .padding(.bottom, 100)
            }
            .ignoresSafeArea(edges: .top)
            HStack { IconCircleButton(systemName: "chevron.left") { dismiss() }; Spacer() }.padding(.horizontal, 20)
            VStack {
                Spacer()
                PrimaryButton(title: "Start light week", icon: nil, style: .lime) {
                    store.lightWeek = true; store.lightWeekReason = "Exams"; dismiss()
                }
                .padding(.horizontal, 20).padding(.bottom, 12)
            }
        }
    }

    private func stat(_ label: String, _ v: String, _ icon: String) -> some View {
        Card(padding: 12, radius: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Label(label, systemImage: icon).font(.inter(11)).foregroundStyle(p.secondary)
                Text(v).font(.inter(22, .bold)).foregroundStyle(p.text)
            }
        }
    }
}

// MARK: - Loss or grief, and paused

struct LossGriefView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var choice = "1 week"

    var body: some View {
        ZStack(alignment: .top) {
            p.background.ignoresSafeArea()
            VStack(alignment: .leading, spacing: 0) {
                ZStack(alignment: .bottomLeading) {
                    PhotoTile(image: "grief_tea", symbol: "cup.and.saucer", radius: 0).frame(height: 300).clipped()
                    LinearGradient(colors: [.clear, .black.opacity(0.7)], startPoint: .center, endPoint: .bottom)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("We're so sorry.").font(.inter(28, .bold)).foregroundStyle(.white)
                        Text("Take all the time you need.").font(.inter(14)).foregroundStyle(.white.opacity(0.85))
                    }.padding(20)
                }
                VStack(alignment: .leading, spacing: 14) {
                    Eyebrow(text: "Pause for", color: p.secondary)
                    HStack(spacing: 8) {
                        ForEach(["1 week", "2 weeks", "Until I'm back"], id: \.self) { c in
                            Button { withAnimation(.spring(response: 0.3)) { choice = c } } label: {
                                Chip(text: c, selected: choice == c)
                            }.buttonStyle(.plain)
                        }
                    }
                    Card(padding: 0) {
                        VStack(spacing: 0) {
                            ToggleRow(icon: "heart", title: "Keep one gentle check-in", sub: "A kind note once a day", isOn: .constant(true)).padding(12)
                            HairLine()
                            ToggleRow(icon: "bell.slash", title: "Mute everything else", isOn: .constant(true)).padding(12)
                        }
                    }
                    Card(padding: 12, radius: 16) {
                        HStack(spacing: 10) {
                            Image(systemName: "person.2").foregroundStyle(p.accentText)
                            Text("If things feel too heavy, talking to someone you trust can help.").font(.inter(12)).foregroundStyle(p.text)
                        }
                    }
                }
                .padding(20)
                Spacer()
                PrimaryButton(title: "Pause everything", icon: nil, style: .lime) {
                    store.paused = true; Haptics.success(); dismiss()
                }
                .padding(.horizontal, 20).padding(.bottom, 12)
            }
            .ignoresSafeArea(edges: .top)
            HStack { Spacer(); IconCircleButton(systemName: "xmark") { dismiss() } }.padding(.horizontal, 20)
        }
    }
}

struct PausedView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var breathe = false

    var body: some View {
        ZStack {
            GlowBackground()
            VStack(spacing: 16) {
                HStack { IconCircleButton(systemName: "chevron.left") { dismiss() }; Spacer() }
                Spacer()
                Image(systemName: "pause.circle.fill").font(.system(size: 70)).foregroundStyle(p.accent)
                    .scaleEffect(breathe ? 1.06 : 0.94)
                Text("Everything is paused").font(.inter(26, .bold)).foregroundStyle(p.text)
                Text("No quests, no reminders, no streak to keep. We'll be here.")
                    .font(.body15).multilineTextAlignment(.center).foregroundStyle(p.secondary)
                Card(padding: 0) {
                    VStack(spacing: 0) {
                        row("Your progress and photos", "Kept")
                        HairLine()
                        row("Your streak", "Frozen at \(store.streak)")
                        HairLine()
                        row("Your plan", "Waiting")
                    }
                }
                Spacer()
                PrimaryButton(title: "I'm ready to come back", icon: nil, style: .lime) {
                    store.paused = false; Haptics.success(); dismiss()
                }
                .padding(.bottom, 12)
            }
            .padding(.horizontal, 20)
        }
        .onAppear { withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) { breathe = true } }
    }

    private func row(_ a: String, _ b: String) -> some View {
        HStack {
            Text(a).font(.inter(14)).foregroundStyle(p.text)
            Spacer()
            Text(b).font(.inter(13, .semibold)).foregroundStyle(p.secondary)
        }
        .padding(14)
    }
}
