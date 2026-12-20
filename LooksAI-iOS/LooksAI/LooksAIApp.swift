import SwiftUI

@main
struct LooksAIApp: App {
    @StateObject private var app = AppState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(app)
                .preferredColorScheme(.dark)
        }
    }
}

struct RootView: View {
    @EnvironmentObject var app: AppState
    @State private var splash = true

    var body: some View {
        ZStack {
            Palette.bg.ignoresSafeArea()
            if splash {
                SplashScreen().transition(.opacity)
            } else if app.s.onboarded {
                MainView().transition(.opacity)
            } else {
                OnboardingFlow().transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.35), value: splash)
        .animation(.easeInOut(duration: 0.35), value: app.s.onboarded)
        .task {
            try? await Task.sleep(nanoseconds: 1_700_000_000)
            splash = false
        }
    }
}
