import SwiftUI

/// Opens the app straight on one screen, for Simulator screenshots.
/// Launch with `-shot <name>` and optionally `-look aurora|matcha|clean`.
/// Without those launch arguments nothing here changes the app.
enum Shot {
    static var name: String? { UserDefaults.standard.string(forKey: "shot") }
    static var active: Bool { name != nil }
    static var look: LookTheme { UserDefaults.standard.string(forKey: "look").flatMap(LookTheme.init(rawValue:)) ?? .aurora }

    static var onbStep: OnbStep? {
        guard let n = name else { return nil }
        return OnbStep.allCases.first { "\($0)" == n }
    }

    private static let routes: [String: (MainTab, Route)] = [
        "standTall": (.today, .player(.standTall)), "allDone": (.today, .allDone), "checkIn": (.today, .checkIn),
        "differentWeek": (.today, .differentWeek), "paused": (.today, .paused),
        "water": (.meals, .water), "snapMeal": (.meals, .snapMeal), "typeMeal": (.meals, .typeMeal),
        "learnHub": (.learn, .learnHub), "supplements": (.learn, .lesson("supplements")),
        "skinRoutine": (.learn, .lesson("skin-routine")), "browShape": (.learn, .browShape), "treatments": (.learn, .treatments),
        "progressPhotos": (.progress, .progressPhotos), "weeklyReport": (.progress, .weeklyReport), "compareDates": (.progress, .compare),
        "profile": (.today, .profile), "settings": (.today, .settings), "notifications": (.today, .notifications),
        "notifPreviews": (.today, .notifPreviews), "lockAlarm": (.today, .lockAlarm), "widgets": (.today, .widgets),
        "planBilling": (.today, .planBilling)
    ]

    static var tab: MainTab {
        guard let n = name else { return .today }
        if let r = routes[n] { return r.0 }
        return MainTab.allCases.first { $0.rawValue.lowercased() == n.lowercased() } ?? .today
    }

    static var paths: [MainTab: NavigationPath] {
        guard let n = name, let r = routes[n] else { return [:] }
        var p = NavigationPath()
        p.append(r.1)
        return [r.0: p]
    }
}
