import SwiftUI

@main
struct LooksAIApp: App {
    @StateObject private var app: AppState = {
        let a = AppState()
        Shot.prepare(a)
        return a
    }()
    @StateObject private var router = Router()
    @StateObject private var net = NetworkWatch()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(app)
                .environmentObject(router)
                .environmentObject(net)
                .preferredColorScheme(app.s.look == "system" ? nil : (app.s.look == "dark" ? .dark : .light))
        }
    }
}

struct RootView: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var net: NetworkWatch
    @Environment(\.colorScheme) private var scheme
    @State private var splash = !Shot.active || Shot.name == "splash"

    /// The colour set to draw with. "Match my phone" is Matcha Light by day and Aurora Lime at night.
    private var theme: AppTheme {
        switch app.s.look {
        case "matcha": return .matcha
        case "white": return .white
        case "system": return scheme == .dark ? .dark : .matcha
        default: return .dark
        }
    }

    var body: some View {
        Palette.current = theme
        return ZStack {
            Palette.bg.ignoresSafeArea()
            if splash {
                SplashScreen().transition(.opacity)
            } else if app.s.onboarded {
                MainView().transition(.opacity)
            } else {
                OnboardingFlow().transition(.opacity)
            }
        }
        .id(theme)
        .animation(.easeInOut(duration: 0.35), value: splash)
        .animation(.easeInOut(duration: 0.35), value: app.s.onboarded)
        .task {
            guard splash, !Shot.active else { return }
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            splash = false
        }
    }
}
