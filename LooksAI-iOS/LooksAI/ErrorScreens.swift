import SwiftUI
import UIKit
import Network

// Design page, area 10 "Errors": Camera off and Offline.

/// Watches the network so the Offline screen can show when the phone loses its connection.
final class NetworkWatch: ObservableObject {
    @Published var online = true
    private let monitor = NWPathMonitor()
    init() {
        monitor.pathUpdateHandler = { [weak self] path in
            DispatchQueue.main.async { self?.online = path.status == .satisfied }
        }
        monitor.start(queue: DispatchQueue(label: "looksai.network"))
    }
    func retry() {
        online = monitor.currentPath.status == .satisfied
    }
    deinit { monitor.cancel() }
}

// MARK: - Camera off (X5)

struct CameraOffScreen: View {
    @EnvironmentObject var router: Router
    @State private var shake = false
    var body: some View {
        AuroraScreen(scroll: false) {
            VStack(spacing: 0) {
                DotHeader(index: 3, count: 5)
                ZStack(alignment: .topTrailing) {
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .fill(Palette.isLight ? Palette.card : Color.white.opacity(0.08))
                        .overlay(RoundedRectangle(cornerRadius: 28, style: .continuous).strokeBorder(Palette.isLight ? Palette.outline : Color.white.opacity(0.14)))
                        .frame(width: 104, height: 104)
                        .overlay(Image(systemName: "camera").font(.system(size: 36, weight: .medium)).foregroundStyle(Palette.text))
                    ZStack {
                        Circle().fill(Color(hex: 0xF07870)).frame(width: 34, height: 34)
                        Image(systemName: "xmark").font(.system(size: 13, weight: .bold)).foregroundStyle(.white)
                    }
                    .offset(x: 12, y: -12)
                    .rotationEffect(.degrees(shake ? 0 : -14))
                }
                .padding(.top, 70)
                Text("Camera is off").font(.system(size: 32, weight: .bold)).tracking(-0.8).foregroundStyle(Palette.text).padding(.top, 34).stagger(1)
                Text("Looks AI needs the camera for your photo. It stays on this phone and only you see it.")
                    .font(.system(size: 16.5)).foregroundStyle(Palette.text2).multilineTextAlignment(.center).padding(.horizontal, 36).padding(.top, 8).stagger(2)
                GlassCard {
                    VStack(spacing: 0) {
                        step(1, "Open Settings"); RowDivider(); step(2, "Tap Looks AI"); RowDivider(); step(3, "Turn on Camera")
                    }
                }
                .padding(.horizontal, Metrics.side).padding(.top, 26).stagger(3)
            }
        } footer: {
            VStack(spacing: 2) {
                PrimaryButton(title: "Open Settings") {
                    if let u = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(u) }
                }
                Button { router.replace(.dayOnePhotos) } label: {
                    HStack(spacing: 6) { Image(systemName: "photo.on.rectangle"); Text("Choose a photo instead").font(.system(size: 16, weight: .semibold)) }
                        .foregroundStyle(Palette.accentText).frame(height: 44)
                }
                TextLinkButton(title: "Not now") { router.back() }
            }
        }
        .onAppear { withAnimation(.spring(response: 0.3, dampingFraction: 0.2).delay(0.3)) { shake = true } }
    }
    private func step(_ n: Int, _ t: String) -> some View {
        HStack(spacing: 14) {
            Text("\(n)").font(.system(size: 14, weight: .bold)).foregroundStyle(Palette.limeText).frame(width: 27, height: 27).background(Circle().fill(Palette.lime))
            Text(t).font(.system(size: 17, weight: .semibold)).foregroundStyle(Palette.text)
            Spacer()
        }
        .padding(.horizontal, 18).frame(height: 62)
    }
}

// MARK: - Offline

struct OfflineScreen: View {
    @EnvironmentObject var net: NetworkWatch
    var body: some View {
        VStack(spacing: 0) {
            Spacer().frame(height: 120)
            ZStack {
                // Time-driven pulse: no repeatForever, so the circle can't drift while the screen slides in.
                TimelineView(.animation) { tl in
                    let t = tl.date.timeIntervalSinceReferenceDate
                    Circle().fill(Palette.isLight ? Palette.card : Color.white.opacity(0.07)).frame(width: 112, height: 112)
                        .overlay(Circle().strokeBorder(Palette.isLight ? Palette.outline : Color.white.opacity(0.14)))
                        .scaleEffect(1 + 0.025 * (1 - cos(t * .pi / 1.2)))
                }
                .frame(width: 118, height: 118)
                Image(systemName: "wifi.slash").font(.system(size: 36, weight: .medium)).foregroundStyle(Palette.text2)
            }
            Text("You're offline").font(.system(size: 32, weight: .bold)).tracking(-0.8).foregroundStyle(Palette.text).padding(.top, 34)
            Text("Your quests still work. We will catch up when you are back online.")
                .font(.system(size: 16.5)).foregroundStyle(Palette.text2).multilineTextAlignment(.center).padding(.horizontal, 40).padding(.top, 8)
            GlassCard {
                VStack(spacing: 0) {
                    row(true, "Quests and your streak"); RowDivider(); row(true, "Recipes you have opened"); RowDivider(); row(false, "Lesson videos need internet")
                }
            }
            .padding(.horizontal, Metrics.side).padding(.top, 26)
            Spacer()
            GhostButton(title: "Retry") { net.retry() }.padding(.horizontal, Metrics.side).padding(.bottom, Metrics.bottomGap)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AuroraBackground())
    }
    private func row(_ ok: Bool, _ t: String) -> some View {
        HStack(spacing: 12) {
            if ok { CheckBadge(size: 22) } else {
                ZStack { Circle().fill(Palette.text3.opacity(0.4)); Image(systemName: "xmark").font(.system(size: 10, weight: .bold)).foregroundStyle(Palette.text) }.frame(width: 22, height: 22)
            }
            Text(t).font(.system(size: 16.5)).foregroundStyle(ok ? Palette.text : Palette.text3)
            Spacer()
        }
        .padding(.horizontal, 18).frame(height: 56)
    }
}
