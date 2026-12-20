import SwiftUI

/// Debug-only launch arguments used by the screenshot check:
/// `-shot <screen> -look dark|matcha|white -women 1` opens that screen straight away.
/// Not compiled into release builds.
enum Shot {
    #if DEBUG
    static let args = ProcessInfo.processInfo.arguments
    #else
    static let args: [String] = []
    #endif
    static func value(_ k: String) -> String? {
        guard let i = args.firstIndex(of: "-" + k), i + 1 < args.count else { return nil }
        return args[i + 1]
    }
    static var name: String? { value("shot") }
    static var active: Bool { name != nil }

    static let onboarding: [String: OnbStep] = [
        "welcome": .welcome, "goals": .goals, "looks": .looks, "daily": .daily, "buildingFigma": .building,
        "firstQuest": .firstQuest, "streak": .streak, "tip": .tip, "save": .save, "paywallFigma": .paywall]
    static let tabs: [String: AppTab] = ["today": .today, "meals": .meals, "learn": .learn, "progress": .progress]
    static let routes: [String: Route] = [
        "profile": .profile, "settings": .settings, "notifications": .notifications, "alarmSettings": .alarmSettings,
        "goodMorning": .goodMorning, "morningAlarm": .morningAlarm, "eveningNotifications": .eveningNotifications,
        "paywall": .paywall, "freeTrial": .freeTrial, "trialStarted": .trialStarted, "planBilling": .planBilling,
        "cancelTrial": .cancelTrial, "restored": .restored, "paymentFailed": .paymentFailed,
        "aboutYou": .aboutYou, "yourBody": .yourBody, "workOn": .workOn, "lookAreas": .lookAreas, "muscles": .muscles,
        "planFromPicks": .planFromPicks, "yourWeek": .yourWeek, "photoTips": .photoTips, "howItWorks": .howItWorks,
        "frontPhoto": .frontPhoto, "dayOnePhotos": .dayOnePhotos, "analysing": .analysing, "building": .building,
        "planReady": .planReady, "firstWins": .firstWins, "yourPlan": .yourPlan, "glowUp": .glowUp, "faceScan": .faceScan,
        "bestVersion": .bestVersion, "compareFront": .compareFront, "standTall": .standTall, "routineReps": .routineReps,
        "skinStep": .skinStep, "allDone": .allDone, "checkIn": .checkIn, "snapMeal": .snapMeal,
        "checkEstimate": .checkEstimate, "typeMeal": .typeMeal, "progressPhotos": .progressPhotos,
        "compareDates": .compareDates, "ghostOverlay": .ghostOverlay, "addingUp": .addingUp, "weekIsIn": .weekIsIn,
        "weeklyReport": .weeklyReport, "skinByType": .skinByType, "lesson": .lesson("skin"),
        "cameraOff": .cameraOff, "offline": .offline]

    /// Sets the saved state for a screenshot run.
    static func prepare(_ app: AppState) {
        guard let n = name else { return }
        app.s.look = value("look") ?? "dark"
        app.s.women = value("women") == "1"
        app.s.onboarded = onboarding[n] == nil && n != "splash"
        if app.s.streak == 0 { app.s.streak = 3; app.s.lastActive = AppState.dayKey(); app.s.xp = 60 }
        if n == "allDone" { app.s.done[AppState.dayKey()] = Catalog.quests.map(\.id) }
        if app.s.plan == "free" && (n == "planBilling" || n == "restored") { app.s.plan = "trial"; app.s.trialStarted = AppState.dayKey() }
    }
}
