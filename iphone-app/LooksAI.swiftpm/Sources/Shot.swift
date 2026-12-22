import SwiftUI
import UIKit

/// Opens the app straight on one screen, for Simulator screenshots.
/// Launch with `-shot <name>` and optionally `-look aurora|matcha|clean`.
/// Without those launch arguments nothing here changes the app.
enum Shot {
    /// Set by the screenshot tour, one screen at a time.
    static var tourItem: (look: String, name: String)?
    /// The raw name; a "Women" ending shows the same screen with tips for women.
    static var rawName: String? { tourItem?.name ?? UserDefaults.standard.string(forKey: "shot") }
    static var women: Bool { rawName?.hasSuffix("Women") ?? false }
    static var name: String? {
        guard let r = rawName else { return nil }
        return r.hasSuffix("Women") ? String(r.dropLast(5)) : r
    }
    static var active: Bool { name != nil }
    static var look: LookTheme {
        (tourItem?.look ?? UserDefaults.standard.string(forKey: "look")).flatMap(LookTheme.init(rawValue:)) ?? .aurora
    }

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
        "planBilling": (.today, .planBilling),
        "skinPlayer": (.today, .player(.skin)), "neckPlayer": (.today, .player(.neck)),
        "checkInResult": (.today, .checkInResult), "examWeek": (.today, .examWeek), "lossGrief": (.today, .lossGrief),
        "checkEstimate": (.meals, .checkEstimate), "quickLog": (.meals, .quickLog), "howWeGotThis": (.meals, .howWeGotThis),
        "nutritionSettings": (.meals, .nutritionSettings),
        "lessonPlayer": (.learn, .lessonPlayer), "acne": (.learn, .lesson("acne")), "tinted": (.learn, .lesson("tinted-moisturiser")),
        "sleepFace": (.learn, .lesson("sleep-face")), "waterSkin": (.learn, .lesson("water-skin")), "getLean": (.learn, .lesson("get-lean")),
        "creatine": (.learn, .lesson("creatine")), "hair": (.learn, .lesson("hair")), "browTint": (.learn, .browTint),
        "faceNeck": (.learn, .lesson("face-neck")), "guaSha": (.learn, .lesson("gua-sha")), "tongueJaw": (.learn, .lesson("tongue-jaw")),
        "puffyEyes": (.learn, .lesson("puffy-eyes")), "lipFiller": (.learn, .lipFiller), "treatmentsSurgical": (.learn, .treatmentsSurgical),
        "noseSurgery": (.learn, .noseSurgery), "treatmentsTeen": (.learn, .treatmentsTeen), "neckRoutine": (.learn, .neckPlayer),
        "gloSettings": (.today, .gloSettings), "alarm": (.today, .alarm), "cancelTrial": (.today, .cancelTrial),
        "restored": (.today, .restored), "paymentFailed": (.today, .paymentFailed)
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

/// Screenshot tour for the Simulator: launch once with `-tour "aurora:welcome aurora:today ..."`.
/// Each screen is shown fresh, then the app writes its name to Documents/tour.txt and waits
/// until the script creates Documents/next.txt. Nothing here runs in normal use.
enum Tour {
    static var items: [(look: String, name: String)] {
        (UserDefaults.standard.string(forKey: "tour") ?? "").split(separator: " ").compactMap { part in
            let bits = part.split(separator: ":").map(String.init)
            return bits.count == 2 ? (bits[0], bits[1]) : nil
        }
    }
    static var on: Bool { !items.isEmpty }
    static var docs: URL { FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0] }
}

struct TourView: View {
    @State private var index = 0
    @State private var store: AppStore
    private let items = Tour.items
    /// Screens recorded as short frame sequences, to show their animation.
    private let motion: Set<String> = ["splash", "zoomOut", "firstQuest", "streak", "morningTip", "paywall",
                                       "trialStarted", "analysing", "buildingPlan", "today", "water", "allDone"]

    init() {
        Shot.tourItem = Tour.items.first
        _store = State(initialValue: AppStore())
    }

    var body: some View {
        RootView()
            .environment(store)
            .environment(\.palette, store.palette)
            .preferredColorScheme(store.palette.isDark ? .dark : .light)
            .tint(store.palette.accent)
            .id(index)
            .task(id: index) { await capture() }
    }

    @MainActor private func capture() async {
        guard index < items.count else { return }
        let item = items[index]
        let tag = String(format: "%03d-%@-%@", index, item.look, item.name)
        let fm = FileManager.default
        let shots = Tour.docs.appendingPathComponent("shots")
        try? fm.createDirectory(at: shots, withIntermediateDirectories: true)
        if motion.contains(item.name) && item.look == "aurora" {
            let dir = Tour.docs.appendingPathComponent("frames/\(item.name)")
            try? fm.createDirectory(at: dir, withIntermediateDirectories: true)
            for f in 0..<60 {
                if let d = Tour.snapshot(scale: 1) { try? d.write(to: dir.appendingPathComponent(String(format: "%04d.jpg", f))) }
                try? await Task.sleep(nanoseconds: 100_000_000)
            }
        } else {
            try? await Task.sleep(nanoseconds: 2_800_000_000)
        }
        if let d = Tour.snapshot(scale: 2.5) { try? d.write(to: shots.appendingPathComponent(tag + ".jpg")) }
        try? "\(index)".write(to: Tour.docs.appendingPathComponent("tour.txt"), atomically: true, encoding: .utf8)
        let n = index + 1
        guard n < items.count else {
            try? "done".write(to: Tour.docs.appendingPathComponent("done.txt"), atomically: true, encoding: .utf8)
            return
        }
        Shot.tourItem = items[n]
        store = AppStore()
        index = n
    }
}

extension Tour {
    /// Draws the app's window into a JPEG.
    @MainActor static func snapshot(scale: CGFloat) -> Data? {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        guard let win = scenes.flatMap({ $0.windows }).first(where: { $0.isKeyWindow }) ?? scenes.first?.windows.first else { return nil }
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        let image = UIGraphicsImageRenderer(bounds: win.bounds, format: format).image { _ in
            win.drawHierarchy(in: win.bounds, afterScreenUpdates: false)
        }
        return image.jpegData(compressionQuality: 0.72)
    }
}
