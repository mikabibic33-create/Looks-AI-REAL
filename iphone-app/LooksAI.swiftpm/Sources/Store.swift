import SwiftUI
import Observation

/// Everything the app remembers. Saved on this phone only.
struct Profile: Codable, Equatable {
    var name = "Alex"
    var birthYear = 2001
    var tipsFor: Audience = .men
    var heightCm = 180
    var weightKg = 75
    var activity = "Active"
    var goals: Set<String> = ["Sleep", "Skin", "Food"]
    var looksAreas: Set<String> = ["Jaw & face", "Skin", "Hair"]
    var trainGroups: Set<String> = ["Chest", "Shoulders", "Back", "Neck"]
    var trainWhere = "Gym"
    var trainDays = 3
    var wake = "7:00 AM"
    var bed = "11:00 PM"
    var companion = "Glo"
    var companionStyle = "Balanced"
    var teenMode = false
    var plan: Plan = .none
    var theme: LookTheme = .matcha
    var tipTime: String? = "8:00 AM"
    var tipsOn: Bool? = true
    var trialStart: Date? = nil

    enum Audience: String, Codable {
        case men = "Men", women = "Women"
        /// What the tile says: one person, as the owner asked.
        var label: String { self == .men ? "Man" : "Woman" }
    }
    enum Plan: String, Codable { case none, trial, yearly, monthly }
}

struct DayLog: Codable, Equatable {
    var day: String? = DayKey.today
    var quests: Set<String> = []
    var waterMl = 0
    var caloriesEaten = 0
    var proteinG = 0
    var meals: [MealEntry] = []

    /// Sample day, only for Simulator screenshots.
    static var demo: DayLog {
        var d = DayLog()
        d.waterMl = 1250; d.caloriesEaten = 1130; d.proteinG = 68
        d.quests = ["Stand tall", "Morning skin routine", "Posture check"]
        d.meals = [MealEntry(name: "Oats with blueberries", time: "8:10 AM", kcal: 380, protein: 22),
                   MealEntry(name: "Burrito bowl", time: "12:40 PM", kcal: 750, protein: 38)]
        return d
    }
}

/// What is kept of a past day, for the week charts.
struct DayStat: Codable, Equatable {
    var quests = 0
    var waterMl = 0
    var meals = 0
    var areas: [String: Int]? = nil
}

enum DayKey {
    static func key(_ d: Date) -> String {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: d)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }
    static var today: String { key(Date()) }
    static func daysAgo(_ n: Int) -> String {
        key(Calendar.current.date(byAdding: .day, value: -n, to: Date()) ?? Date())
    }
}

struct MealEntry: Codable, Equatable, Identifiable {
    var id = UUID()
    var name: String
    var time: String
    var kcal: Int
    var protein: Int
}

@Observable
final class AppStore {
    var profile: Profile { didSet { save() } }
    var today: DayLog { didSet { save() } }
    var onboarded: Bool { didSet { save() } }
    var xp: Int { didSet { save() } }
    var streak: Int { didSet { save() } }
    var lessonsDone: Set<String> { didSet { save() } }
    var paused: Bool { didSet { save() } }
    var lightWeek: Bool { didSet { save() } }
    var lightWeekReason: String { didSet { save() } }
    var history: [String: DayStat] { didSet { save() } }
    var lastActiveDay: String? { didSet { save() } }

    private static let key = "looksai.state.v1"

    private struct Saved: Codable {
        var profile: Profile
        var today: DayLog
        var onboarded: Bool
        var xp: Int
        var streak: Int
        var lessonsDone: Set<String>
        var paused: Bool
        var lightWeek: Bool?
        var lightWeekReason: String?
        var history: [String: DayStat]?
        var lastActiveDay: String?
    }

    init() {
        if Shot.active {
            var p = Profile(); p.theme = Shot.look
            if Shot.women { p.tipsFor = .women; p.name = "Maya" }
            profile = p; today = DayLog.demo; onboarded = Shot.onbStep == nil
            xp = 60; streak = 3; lessonsDone = ["Sleep and your skin", "How much water you need"]; paused = false
            lightWeek = false; lightWeekReason = ""
            history = [DayKey.daysAgo(1): DayStat(quests: 6, waterMl: 2250, meals: 3, areas: ["Body": 2, "Skin": 2, "Confidence": 2]),
                       DayKey.daysAgo(2): DayStat(quests: 5, waterMl: 2500, meals: 3, areas: ["Body": 2, "Skin": 2, "Confidence": 1]),
                       DayKey.daysAgo(3): DayStat(quests: 4, waterMl: 1750, meals: 2, areas: ["Body": 2, "Skin": 1, "Confidence": 1])]
            lastActiveDay = DayKey.today
            return
        }
        if let data = UserDefaults.standard.data(forKey: Self.key),
           let s = try? JSONDecoder().decode(Saved.self, from: data) {
            profile = s.profile; today = s.today; onboarded = s.onboarded
            xp = s.xp; streak = s.streak; lessonsDone = s.lessonsDone; paused = s.paused
            lightWeek = s.lightWeek ?? false; lightWeekReason = s.lightWeekReason ?? ""
            history = s.history ?? [:]; lastActiveDay = s.lastActiveDay
        } else {
            profile = Profile(); today = DayLog(); onboarded = false
            xp = 0; streak = 0; lessonsDone = []; paused = false
            lightWeek = false; lightWeekReason = ""
            history = [:]; lastActiveDay = nil
        }
        rollDay()
    }

    /// Starts a fresh day after midnight and keeps a short summary of the old one.
    func rollDay() {
        let now = DayKey.today
        guard (today.day ?? now) != now else { return }
        if let old = today.day {
            history[old] = todayStat
            let keep = Set((0..<35).map { DayKey.daysAgo($0) })
            history = history.filter { keep.contains($0.key) }
        }
        today = DayLog()
        // A missed day ends the streak, unless the streak is paused for a hard week.
        if let last = lastActiveDay, last != DayKey.daysAgo(1), last != now, !paused, !lightWeek {
            streak = 0
        }
    }

    /// Called when something counts for the day: a quest, a meal or water.
    func markActive() {
        let now = DayKey.today
        guard lastActiveDay != now else { return }
        streak = streak > 0 ? streak + 1 : 1
        lastActiveDay = now
    }

    /// The last 7 days, oldest first, today last.
    func week(_ value: (DayStat) -> Double) -> [Double] {
        (0..<7).reversed().map { n in
            if n == 0 { return value(todayStat) }
            return history[DayKey.daysAgo(n)].map(value) ?? 0
        }
    }
    var todayStat: DayStat {
        var areas: [String: Int] = [:]
        for t in today.quests {
            let a = (QuestBook.men + QuestBook.women + QuestBook.light).first { $0.title == t }?.area ?? "Other"
            areas[a, default: 0] += 1
        }
        return DayStat(quests: today.quests.count, waterMl: today.waterMl, meals: today.meals.count, areas: areas)
    }
    /// Days this week with at least one quest in an area.
    func weekDays(area: String) -> Int { week { Double(($0.areas?[area] ?? 0) > 0 ? 1 : 0) }.reduce(0, +).asInt }
    var weekXP: Int { weekQuests * 10 }
    /// Days in a row, up to today, that hit the water goal (today counts once it is reached).
    func waterStreak(goal: Int) -> Int {
        var n = today.waterMl >= goal ? 1 : 0
        var d = 1
        while let h = history[DayKey.daysAgo(d)], h.waterMl >= goal { n += 1; d += 1 }
        return n
    }
    var weekMeals: Int { week { Double($0.meals) }.reduce(0, +).asInt }
    var weekQuests: Int { week { Double($0.quests) }.reduce(0, +).asInt }

    private func save() {
        let s = Saved(profile: profile, today: today, onboarded: onboarded, xp: xp,
                      streak: streak, lessonsDone: lessonsDone, paused: paused,
                      lightWeek: lightWeek, lightWeekReason: lightWeekReason,
                      history: history, lastActiveDay: lastActiveDay)
        if let data = try? JSONEncoder().encode(s) {
            UserDefaults.standard.set(data, forKey: Self.key)
        }
    }

    func toggleQuest(_ q: Quest) {
        rollDay()
        if today.quests.contains(q.title) {
            today.quests.remove(q.title); xp -= q.xp
        } else {
            today.quests.insert(q.title); xp += q.xp
            markActive()
            Haptics.success()
        }
    }

    func addWater(_ ml: Int) {
        rollDay()
        today.waterMl = min(5000, today.waterMl + ml)
        markActive()
        Haptics.tap()
    }

    func resetAll() {
        UserDefaults.standard.removeObject(forKey: Self.key)
        profile = Profile(); today = DayLog(); onboarded = false
        xp = 0; streak = 0; lessonsDone = []; paused = false
        lightWeek = false; lightWeekReason = ""
        history = [:]; lastActiveDay = nil
    }

    var level: Int { 1 + xp / 50 }
    var palette: Palette { Palette.of(profile.theme) }
    var isWomen: Bool { profile.tipsFor == .women }
}

extension Double { var asInt: Int { Int(self.rounded()) } }

struct Quest: Identifiable, Hashable {
    var id: String { title }
    let title: String
    let sub: String
    let area: String
    var xp = 10
}
