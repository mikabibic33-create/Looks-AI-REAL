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
    var trainGroups: Set<String> = ["Neck", "Shoulders"]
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

    enum Audience: String, Codable { case men = "Men", women = "Women" }
    enum Plan: String, Codable { case none, trial, yearly, monthly }
}

struct DayLog: Codable, Equatable {
    var quests: Set<String> = []
    var waterMl = 1250
    var caloriesEaten = 1130
    var proteinG = 68
    var meals: [MealEntry] = [
        MealEntry(name: "Oats with blueberries", time: "8:10 AM", kcal: 380, protein: 22),
        MealEntry(name: "Burrito bowl", time: "12:40 PM", kcal: 750, protein: 38)
    ]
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
    }

    init() {
        if Shot.active {
            var p = Profile(); p.theme = Shot.look
            profile = p; today = DayLog(); onboarded = Shot.onbStep == nil
            xp = 60; streak = 3; lessonsDone = ["Sleep and your skin", "How much water you need"]; paused = false
            lightWeek = false; lightWeekReason = ""
            return
        }
        if let data = UserDefaults.standard.data(forKey: Self.key),
           let s = try? JSONDecoder().decode(Saved.self, from: data) {
            profile = s.profile; today = s.today; onboarded = s.onboarded
            xp = s.xp; streak = s.streak; lessonsDone = s.lessonsDone; paused = s.paused
            lightWeek = s.lightWeek ?? false; lightWeekReason = s.lightWeekReason ?? ""
        } else {
            profile = Profile(); today = DayLog(); onboarded = false
            xp = 60; streak = 3; lessonsDone = ["Sleep and your skin", "How much water you need"]; paused = false
            lightWeek = false; lightWeekReason = ""
        }
    }

    private func save() {
        let s = Saved(profile: profile, today: today, onboarded: onboarded, xp: xp,
                      streak: streak, lessonsDone: lessonsDone, paused: paused,
                      lightWeek: lightWeek, lightWeekReason: lightWeekReason)
        if let data = try? JSONEncoder().encode(s) {
            UserDefaults.standard.set(data, forKey: Self.key)
        }
    }

    func toggleQuest(_ q: Quest) {
        if today.quests.contains(q.title) {
            today.quests.remove(q.title); xp -= q.xp
        } else {
            today.quests.insert(q.title); xp += q.xp
            Haptics.success()
        }
    }

    func addWater(_ ml: Int) {
        today.waterMl = min(5000, today.waterMl + ml)
        Haptics.tap()
    }

    func resetAll() {
        UserDefaults.standard.removeObject(forKey: Self.key)
        profile = Profile(); today = DayLog(); onboarded = false
        xp = 0; streak = 0; lessonsDone = []; paused = false
        lightWeek = false; lightWeekReason = ""
    }

    var level: Int { 1 + xp / 50 }
    var palette: Palette { Palette.of(profile.theme) }
    var isWomen: Bool { profile.tipsFor == .women }
}

struct Quest: Identifiable, Hashable {
    var id: String { title }
    let title: String
    let sub: String
    let area: String
    var xp = 10
}
