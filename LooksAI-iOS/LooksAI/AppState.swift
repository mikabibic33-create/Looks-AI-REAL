import SwiftUI
import UserNotifications

// MARK: - Content

struct Goal: Identifiable { let id: String; let title: String; let image: String; let icon: IconKind }
struct Pick: Identifiable { let id: String; let title: String; let image: String }
struct DailyGoalOption: Identifiable { let id: Int; let title: String; let sub: String; let bars: Int; var badge: String? = nil }

enum QuestCategory: String, Codable, CaseIterable { case body = "Body", skin = "Skin", confidence = "Confidence" }
struct Quest: Identifiable { let id: String; let title: String; let mins: Int; let cat: QuestCategory }

enum Catalog {
    static let goals: [Goal] = [
        Goal(id: "skin", title: "Clearer skin", image: "goal_skin", icon: .bottle),
        Goal(id: "posture", title: "Better posture", image: "goal_posture", icon: .posture),
        Goal(id: "photos", title: "Look good in photos", image: "goal_photos", icon: .camera),
        Goal(id: "confidence", title: "More confidence", image: "goal_confidence", icon: .heart),
        Goal(id: "food", title: "Eat cleaner", image: "goal_food", icon: .leaf),
        Goal(id: "sleep", title: "Sleep better", image: "goal_sleep", icon: .moon),
    ]
    static let skins: [Pick] = [
        Pick(id: "oily", title: "Oily", image: "skin_oily"), Pick(id: "dry", title: "Dry", image: "skin_dry"),
        Pick(id: "combo", title: "Combo", image: "skin_combo"), Pick(id: "normal", title: "Normal", image: "skin_normal"),
    ]
    static let hairs: [Pick] = [
        Pick(id: "straight", title: "Straight", image: "hair_straight"), Pick(id: "wavy", title: "Wavy", image: "hair_wavy"),
        Pick(id: "curly", title: "Curly", image: "hair_curly"), Pick(id: "coily", title: "Coily", image: "hair_coily"),
    ]
    static let faces: [Pick] = [
        Pick(id: "oval", title: "Oval", image: "face_oval"), Pick(id: "round", title: "Round", image: "face_round"),
        Pick(id: "square", title: "Square", image: "face_square"), Pick(id: "heart", title: "Heart", image: "face_heart"),
    ]
    static let dailyGoals: [DailyGoalOption] = [
        DailyGoalOption(id: 5, title: "5 min", sub: "Easy", bars: 1),
        DailyGoalOption(id: 10, title: "10 min", sub: "Steady", bars: 2, badge: "Most picked"),
        DailyGoalOption(id: 15, title: "15 min", sub: "Serious", bars: 3),
        DailyGoalOption(id: 20, title: "20 min", sub: "All in", bars: 4),
    ]
    /// Today's 9 quests. The first four are the ones the Figma shows.
    static let quests: [Quest] = [
        Quest(id: "water", title: "Drink 2 litres of water", mins: 1, cat: .body),
        Quest(id: "skinam", title: "Morning skin routine", mins: 3, cat: .skin),
        Quest(id: "standtall", title: "Stand tall", mins: 1, cat: .body),
        Quest(id: "spf", title: "SPF before you go out", mins: 1, cat: .skin),
        Quest(id: "neck", title: "Neck reset", mins: 2, cat: .body),
        Quest(id: "lesson", title: "2-min skin lesson", mins: 2, cat: .skin),
        Quest(id: "voice", title: "Voice warm-up", mins: 2, cat: .confidence),
        Quest(id: "brave", title: "Say hi to one new person", mins: 1, cat: .confidence),
        Quest(id: "scroll", title: "Phone down by 10:30", mins: 1, cat: .confidence),
    ]
}

// MARK: - Saved state (kept on this phone in UserDefaults)

struct Saved: Codable {
    var onboarded = false
    var goals: [String] = ["skin", "posture"]
    var skin = "combo"
    var hair = "curly"
    var face = "oval"
    var dailyMin = 10
    var tipOn = false
    var tipHour = 8
    var tipMinute = 0
    var planPick = "yearly"
    var plan = "free"
    var xp = 0
    var streak = 0
    var lastActive: String? = nil
    var freezes = 1
    var done: [String: [String]] = [:]   // day key -> quest ids
    var meals: [String: [String]] = [:]  // day key -> meal ids eaten
    var lessonsDone: [String] = []
    // Look (Settings): "dark", "matcha", "white" or "system" (Match my phone).
    var look = "dark"
    // About you and your body (design page sign-up)
    var name = "Alex"
    var birthYear = 2001
    var women = false
    var metric = true
    var heightCm = 180
    var weightKg = 75
    var active = "Active"
    var workOn: [String] = ["sleep", "skin", "food"]
    var areas: [String] = ["jaw", "skin", "hair"]
    var muscles: [String] = ["chest", "shoulders", "back", "neck"]
    var trainAt = "Gym"
    var weekChangesALot = false
    // Photos, Glo, alarms and notifications
    var dayOnePhotos = false
    var photoDates: [String] = []
    var gloStyle = "Balanced"
    var alarmOn = true
    var alarmHour = 6
    var alarmMinute = 30
    var alarmDays: [Int] = [1, 2, 3, 4, 5]
    var notify: [String: Bool] = ["morning": true, "quests": true, "meals": true, "evening": true, "sunday": true, "streak": true]
    var trialStarted: String? = nil
    var checkIns: [String] = []
    var loggedMeals: [String: [LoggedMeal]] = [:]
}

struct LoggedMeal: Codable, Hashable, Identifiable {
    var id = UUID().uuidString
    var title: String
    var kcal: Int
    var protein: Int
}

final class AppState: ObservableObject {
    @Published var s: Saved { didSet { save() } }
    private static let key = "looksai.saved.v2"

    init() {
        if let data = UserDefaults.standard.data(forKey: Self.key),
           let v = try? JSONDecoder().decode(Saved.self, from: data) {
            s = v
        } else {
            s = Saved()
        }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(s) { UserDefaults.standard.set(data, forKey: Self.key) }
    }

    static func dayKey(_ d: Date = Date()) -> String {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: d)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    var todayDone: [String] { s.done[Self.dayKey()] ?? [] }
    func isDone(_ id: String) -> Bool { todayDone.contains(id) }

    /// Streak as it stands today (a missed day is covered by a freeze).
    var liveStreak: Int {
        guard let last = s.lastActive else { return 0 }
        let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"
        guard let d = f.date(from: last) else { return 0 }
        let gap = Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: d), to: Calendar.current.startOfDay(for: Date())).day ?? 0
        if gap <= 1 { return s.streak }
        if gap == 2 && s.freezes > 0 { return s.streak }
        return 0
    }

    func toggle(_ id: String) {
        let k = Self.dayKey()
        var list = s.done[k] ?? []
        if let i = list.firstIndex(of: id) {
            list.remove(at: i)
            s.xp = max(0, s.xp - 10)
        } else {
            list.append(id)
            s.xp += 10
            markActive()
        }
        s.done[k] = list
    }

    func complete(_ id: String) { if !isDone(id) { toggle(id) } }

    func mealEaten(_ id: String) -> Bool { (s.meals[Self.dayKey()] ?? []).contains(id) }
    func toggleMeal(_ id: String) {
        let k = Self.dayKey()
        var list = s.meals[k] ?? []
        if let i = list.firstIndex(of: id) { list.remove(at: i); s.xp = max(0, s.xp - 10) } else { list.append(id); s.xp += 10; markActive() }
        s.meals[k] = list
    }
    func finishLesson(_ id: String) {
        if !s.lessonsDone.contains(id) { s.lessonsDone.append(id); s.xp += 10 }
        if id == "skin" { complete("lesson") }
    }

    private func markActive() {
        let today = Self.dayKey()
        if s.lastActive == today { return }
        s.streak = liveStreak + 1
        s.lastActive = today
    }

    var goalTitle: String { Catalog.goals.first { $0.id == s.goals.first }?.title ?? "Clearer skin" }
    var goalIcon: IconKind { Catalog.goals.first { $0.id == s.goals.first }?.icon ?? .bottle }

    func setTip(on: Bool, hour: Int, minute: Int) {
        s.tipOn = on; s.tipHour = hour; s.tipMinute = minute
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["morning-tip"])
        guard on else { return }
        center.requestAuthorization(options: [.alert, .sound, .badge]) { ok, _ in
            guard ok else { return }
            let content = UNMutableNotificationContent()
            content.title = "Good morning from Looks AI"
            content.body = "One short tip and today's quests are ready."
            var dc = DateComponents()
            dc.hour = hour
            dc.minute = minute
            let trigger = UNCalendarNotificationTrigger(dateMatching: dc, repeats: true)
            UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: "morning-tip", content: content, trigger: trigger))
        }
    }

    /// Untick today's quests and meals only.
    func untickToday() {
        let k = Self.dayKey()
        s.xp = max(0, s.xp - 10 * ((s.done[k] ?? []).count + (s.meals[k] ?? []).count))
        s.done[k] = []; s.meals[k] = []
    }
    var firstName: String { s.name.isEmpty ? (s.women ? "Maya" : "Alex") : s.name }
    var level: Int { s.xp / 50 + 1 }
    var levelXP: Int { s.xp % 50 }
    func logMeal(_ m: LoggedMeal) {
        let k = Self.dayKey()
        s.loggedMeals[k, default: []].append(m)
        s.xp += 10; markActive()
    }
    var loggedToday: [LoggedMeal] { s.loggedMeals[Self.dayKey()] ?? [] }

    func resetAll() { let look = s.look; s = Saved(); s.look = look; UNUserNotificationCenter.current().removeAllPendingNotificationRequests() }
}

func timeText(_ h: Int, _ m: Int) -> String {
    let hh = ((h + 11) % 12) + 1
    return String(format: "%d:%02d %@", hh, m, h < 12 ? "AM" : "PM")
}
