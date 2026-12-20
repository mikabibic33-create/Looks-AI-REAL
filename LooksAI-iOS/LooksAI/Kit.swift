import SwiftUI
import UIKit

// Shared pieces for the screens on the Looks AI design page.

// MARK: - Navigation

/// Every screen that is pushed on top of the tabs.
enum Route: Hashable {
    // Profile and settings
    case profile, settings, notifications, alarmSettings, goodMorning, morningAlarm, eveningNotifications
    // Paywall
    case paywall, freeTrial, trialStarted, planBilling, cancelTrial, restored, paymentFailed
    // Your answers (sign-up screens)
    case aboutYou, yourBody, workOn, lookAreas, muscles, planFromPicks, yourWeek
    // Photos and plan
    case photoTips, howItWorks, frontPhoto, retake, dayOnePhotos, analysing, building, planReady, firstWins, yourPlan
    // Face scan
    case glowUp, faceScan, bestVersion, compareFront
    // Today
    case standTall, routineReps, skinStep, allDone, checkIn
    // Meals
    case snapMeal, checkEstimate, typeMeal
    // Progress
    case progressPhotos, compareDates, ghostOverlay, addingUp, weekIsIn, weeklyReport
    // Learn
    case skinByType, lesson(String)
    // Errors
    case cameraOff, offline
}

final class Router: ObservableObject {
    @Published var path: [Route] = []
    func go(_ r: Route) { Haptic.tap(); path.append(r) }
    func back() { if !path.isEmpty { path.removeLast() } }
    func home() { path.removeAll() }
    /// Swap the top screen for another (for flows that should not stack up).
    func replace(_ r: Route) { if !path.isEmpty { path.removeLast() }; path.append(r) }
}

// MARK: - Aurora background (green glow top left, teal glow top right)

struct AuroraBackground: View {
    var strength: Double = 1
    var body: some View {
        GeometryReader { geo in
            ZStack {
                Palette.bg
                if Palette.isLight {
                    RadialGradient(colors: [Palette.lime.opacity(0.22 * strength), .clear],
                                   center: UnitPoint(x: 0.1, y: 0), startRadius: 0, endRadius: geo.size.width * 0.95)
                    RadialGradient(colors: [Palette.teal.opacity(0.12 * strength), .clear],
                                   center: UnitPoint(x: 0.95, y: 0.05), startRadius: 0, endRadius: geo.size.width * 0.8)
                } else {
                    RadialGradient(colors: [Color(hex: 0x3D5A22).opacity(0.85 * strength), .clear],
                                   center: UnitPoint(x: 0.05, y: 0), startRadius: 0, endRadius: geo.size.width * 0.95)
                    RadialGradient(colors: [Color(hex: 0x0F4A42).opacity(0.9 * strength), .clear],
                                   center: UnitPoint(x: 1, y: 0.06), startRadius: 0, endRadius: geo.size.width * 0.9)
                }
            }
        }
        .ignoresSafeArea()
    }
}

// MARK: - Headers

/// Round glass back button.
struct CircleButton: View {
    var icon: IconKind = .arrowLeft
    var system: String? = nil
    var size: CGFloat = 44
    let action: () -> Void
    var body: some View {
        Button { Haptic.tap(); action() } label: {
            ZStack {
                Circle().fill(Palette.isLight ? Color.white.opacity(0.8) : Color.white.opacity(0.07))
                Circle().strokeBorder(Palette.isLight ? Palette.outline : Color.white.opacity(0.12), lineWidth: 1)
                if let system {
                    Image(systemName: system).font(.system(size: size * 0.38, weight: .semibold)).foregroundStyle(Palette.text)
                } else {
                    LXIcon(kind: icon, size: size * 0.45, color: Palette.text, weight: 2)
                }
            }
            .frame(width: size, height: size)
        }
        .buttonStyle(PressStyle(scale: 0.9))
    }
}

/// Back button, centred title and an optional right button.
struct NavHeader: View {
    var title: String = ""
    var onBack: (() -> Void)? = nil
    var rightSystem: String? = nil
    var onRight: (() -> Void)? = nil
    @EnvironmentObject var router: Router
    var body: some View {
        ZStack {
            Text(title)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Palette.text)
            HStack {
                CircleButton(icon: .arrowLeft) { if let onBack { onBack() } else { router.back() } }
                Spacer()
                if let rightSystem, let onRight {
                    CircleButton(system: rightSystem, action: onRight)
                }
            }
        }
        .frame(height: 50)
        .padding(.horizontal, Metrics.side - 3)
    }
}

/// Seven dots with the current one stretched into a lime pill.
struct DotSteps: View {
    let index: Int
    var count: Int = 7
    var body: some View {
        HStack(spacing: 7) {
            ForEach(0..<count, id: \.self) { i in
                Capsule()
                    .fill(i <= index ? Palette.lime : Palette.text3.opacity(0.45))
                    .frame(width: i == index ? 22 : 7, height: 7)
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: index)
    }
}

/// Back button with dots in the middle (the sign-up steps).
struct DotHeader: View {
    let index: Int
    var count: Int = 7
    var showBack = true
    @EnvironmentObject var router: Router
    var body: some View {
        ZStack {
            DotSteps(index: index, count: count)
            HStack {
                if showBack { CircleButton { router.back() } }
                Spacer()
            }
        }
        .frame(height: 50)
        .padding(.horizontal, Metrics.side - 2)
    }
}

/// Small lime caps line above a title, like "STEP 1 OF 7".
struct Eyebrow: View {
    let text: String
    var color: Color? = nil
    var body: some View {
        Text(text.uppercased())
            .font(.system(size: 12.5, weight: .semibold))
            .tracking(0.6)
            .foregroundStyle(color ?? Palette.accentText)
    }
}

/// Grey caps section label, like "HOW ACTIVE ARE YOU?".
struct SectionLabel: View {
    let text: String
    var body: some View {
        Text(text.uppercased())
            .font(.system(size: 12.5, weight: .semibold))
            .tracking(0.7)
            .foregroundStyle(Palette.text3)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Title and subtitle block used at the top of most design-page screens.
struct HeadBlock: View {
    var eyebrow: String? = nil
    let title: String
    var sub: String? = nil
    var size: CGFloat = 32
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let eyebrow { Eyebrow(text: eyebrow).padding(.bottom, 10) }
            TitleText(text: title, size: size)
            if let sub {
                Text(sub)
                    .font(.system(size: 16))
                    .foregroundStyle(Palette.text2)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Glass cards

struct GlassCard<Content: View>: View {
    var radius: CGFloat = 24
    var padding: CGFloat = 0
    @ViewBuilder var content: () -> Content
    var body: some View {
        content()
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(Palette.isLight ? Palette.card : Color.white.opacity(0.055))
            )
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(Palette.isLight ? Palette.outline.opacity(0.6) : Color.white.opacity(0.09), lineWidth: 1)
            )
    }
}

/// Coloured rounded square holding a symbol, used in list rows.
struct IconChip: View {
    let system: String
    var color: Color = Palette.accentText
    var fill: Color? = nil
    var size: CGFloat = 36
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.3, style: .continuous).fill(fill ?? color.opacity(Palette.isLight ? 0.14 : 0.16))
            Image(systemName: system).font(.system(size: size * 0.44, weight: .semibold)).foregroundStyle(color)
        }
        .frame(width: size, height: size)
    }
}

/// One row in a grouped list: icon, title, optional value, chevron.
struct ListRow: View {
    let system: String
    var tint: Color = Palette.accentText
    let title: String
    var sub: String? = nil
    var value: String? = nil
    var titleColor: Color? = nil
    var chevron = true
    var action: () -> Void = {}
    var body: some View {
        Button { Haptic.tap(); action() } label: {
            HStack(spacing: 14) {
                IconChip(system: system, color: tint)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.system(size: 17, weight: .medium)).foregroundStyle(titleColor ?? Palette.text)
                        .lineLimit(1).minimumScaleFactor(0.82)
                    if let sub { Text(sub).font(.system(size: 13.5)).foregroundStyle(Palette.text3) }
                }
                Spacer(minLength: 6)
                if let value { Text(value).font(.system(size: 16)).foregroundStyle(Palette.text3) }
                if chevron { Image(systemName: "chevron.right").font(.system(size: 14, weight: .semibold)).foregroundStyle(Palette.text3) }
            }
            .padding(.horizontal, 18)
            .frame(minHeight: 64)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle(scale: 0.99))
    }
}

/// Thin line between rows inside a card.
struct RowDivider: View {
    var inset: CGFloat = 18
    var body: some View {
        Rectangle().fill(Palette.isLight ? Palette.divider : Color.white.opacity(0.08)).frame(height: 1).padding(.horizontal, inset)
    }
}

/// A switch row with a title and a note.
struct ToggleRow: View {
    let title: String
    var sub: String? = nil
    @Binding var on: Bool
    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.system(size: 17, weight: .medium)).foregroundStyle(Palette.text)
                if let sub { Text(sub).font(.system(size: 13.5)).foregroundStyle(Palette.text3) }
            }
            Spacer()
            Toggle("", isOn: $on).labelsHidden().tint(Palette.lime)
        }
        .padding(.horizontal, 18)
        .frame(minHeight: 66)
    }
}

// MARK: - Segmented pill picker ("Men | Women", "Low Some Active Very")

struct PillPicker: View {
    let options: [String]
    @Binding var selection: String
    var height: CGFloat = 48
    @Namespace private var ns
    var body: some View {
        HStack(spacing: 0) {
            ForEach(options, id: \.self) { o in
                let on = o == selection
                Button {
                    Haptic.tap()
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.8)) { selection = o }
                } label: {
                    Text(o)
                        .font(.system(size: 16, weight: on ? .semibold : .medium))
                        .foregroundStyle(on ? Palette.limeText : Palette.text)
                        .frame(maxWidth: .infinity)
                        .frame(height: height - 10)
                        .background {
                            if on { Capsule().fill(Palette.lime).matchedGeometryEffect(id: "pill", in: ns) }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(5)
        .frame(height: height)
        .background(Capsule().fill(Palette.isLight ? Palette.card : Color.white.opacity(0.06)))
        .overlay(Capsule().strokeBorder(Palette.isLight ? Palette.outline.opacity(0.6) : Color.white.opacity(0.09), lineWidth: 1))
    }
}

// MARK: - Photo tile (Goals and Looks areas)

struct PhotoTile: View {
    let image: String
    let title: String
    let sub: String
    let on: Bool
    var height: CGFloat = 160
    var action: () -> Void
    @State private var bump = false
    @State private var ripple = false
    var body: some View {
        Button {
            Haptic.tap()
            // Motion board "Goals": tile 1 → .98 → 1.01 → 1, badge pops, ripple spreads.
            withAnimation(.timingCurve(0.3, 1.6, 0.5, 1, duration: 0.35)) { bump = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { bump = false }
            }
            ripple = false
            withAnimation(.easeOut(duration: 0.6)) { ripple = true }
            action()
        } label: {
            ZStack(alignment: .bottomLeading) {
                FillImage(name: image, height: height)
                LinearGradient(colors: [.clear, .black.opacity(0.72)], startPoint: UnitPoint(x: 0.5, y: 0.35), endPoint: .bottom)
                VStack(alignment: .leading, spacing: 1) {
                    Text(title).font(.system(size: 18.5, weight: .bold)).foregroundStyle(.white).lineLimit(1).minimumScaleFactor(0.8)
                    Text(sub).font(.system(size: 13)).foregroundStyle(.white.opacity(0.85)).lineLimit(1).minimumScaleFactor(0.8)
                }
                .padding(.horizontal, 13).padding(.bottom, 12)
            }
            .overlay(alignment: .topTrailing) {
                ZStack {
                    if on {
                        Circle().fill(Palette.lime).frame(width: 34, height: 34)
                            .scaleEffect(ripple ? 1.3 : 0.3).opacity(ripple ? 0 : 0.6)
                        CheckBadge(size: 26).transition(.scale(scale: 0.2).combined(with: .opacity))
                    } else {
                        Circle().strokeBorder(.white.opacity(0.85), lineWidth: 1.6).frame(width: 26, height: 26)
                    }
                }
                .padding(12)
            }
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(on ? Palette.lime : Color.white.opacity(0.12), lineWidth: on ? 2.5 : 1))
            .scaleEffect(bump ? 0.98 : 1)
        }
        .buttonStyle(PressStyle(scale: 0.98))
        .animation(.spring(response: 0.3, dampingFraction: 0.65), value: on)
        .accessibilityLabel("\(title), \(sub)\(on ? ", picked" : "")")
    }
}

// MARK: - Buttons

/// Secondary outlined capsule button.
struct GhostButton: View {
    let title: String
    var color: Color? = nil
    let action: () -> Void
    var body: some View {
        Button { Haptic.tap(); action() } label: {
            Text(title)
                .font(.lxButton)
                .foregroundStyle(color ?? Palette.text)
                .frame(maxWidth: .infinity)
                .frame(height: Metrics.buttonHeight)
                .background(Capsule().fill(Palette.isLight ? Palette.card : Color.white.opacity(0.06)))
                .overlay(Capsule().strokeBorder(Palette.isLight ? Palette.outline : Color.white.opacity(0.14), lineWidth: 1))
        }
        .buttonStyle(PressStyle())
    }
}

/// Lime button with a light sweeping across it (Paywall motion board).
struct ShineButton: View {
    let title: String
    let action: () -> Void
    @State private var sweep = false
    var body: some View {
        Button { Haptic.medium(); action() } label: {
            Text(title)
                .font(.lxButton)
                .foregroundStyle(Palette.limeText)
                .frame(maxWidth: .infinity)
                .frame(height: Metrics.buttonHeight)
                .background(Capsule().fill(Palette.lime))
                .overlay {
                    GeometryReader { g in
                        LinearGradient(colors: [.clear, .white.opacity(0.55), .clear], startPoint: .leading, endPoint: .trailing)
                            .frame(width: 70)
                            .rotationEffect(.degrees(18))
                            .offset(x: sweep ? g.size.width + 70 : -140)
                            .animation(.easeInOut(duration: 1.4).delay(0.8).repeatForever(autoreverses: false), value: sweep)
                    }
                    .clipShape(Capsule())
                    .allowsHitTesting(false)
                }
        }
        .buttonStyle(PressStyle())
        .onAppear {
            sweep = true
        }
    }
}

// MARK: - Screen shell

/// Aurora background, scrollable content and a footer pinned to the bottom.
struct AuroraScreen<Content: View, Footer: View>: View {
    @EnvironmentObject private var router: Router
    var scroll = true
    @ViewBuilder var content: () -> Content
    @ViewBuilder var footer: () -> Footer
    var body: some View {
        VStack(spacing: 0) {
            if scroll {
                ScrollView(showsIndicators: false) {
                    content().padding(.bottom, 16)
                }
            } else {
                content()
                Spacer(minLength: 0)
            }
            footer()
                .padding(.horizontal, Metrics.side)
                .padding(.bottom, Metrics.bottomGap)
        }
        .background(AuroraBackground())
        .toolbar(.hidden, for: .navigationBar)
        // Swipe in from the left edge to go back (the system swipe is off while the bar is hidden).
        .simultaneousGesture(DragGesture(minimumDistance: 20).onEnded { v in
            if v.startLocation.x < 28 && v.translation.width > 90 && abs(v.translation.height) < 60 { router.back() }
        })
    }
}

extension AuroraScreen where Footer == EmptyView {
    init(scroll: Bool = true, @ViewBuilder content: @escaping () -> Content) {
        self.scroll = scroll
        self.content = content
        self.footer = { EmptyView() }
    }
}

// MARK: - Motion helpers

/// Staggered entrance used by every design-page board: sections fade up 14 pt,
/// 0.275 s apart, over 0.5 s with cubic-bezier(.2,.8,.3,1).
struct Stagger: ViewModifier {
    let index: Int
    @State private var shown = false
    func body(content: Content) -> some View {
        content
            .opacity(shown ? 1 : 0)
            .offset(y: shown ? 0 : 14)
            .onAppear {
                withAnimation(.timingCurve(0.2, 0.8, 0.3, 1, duration: 0.5).delay(Double(min(index, 6)) * 0.275)) { shown = true }
            }
    }
}

extension View {
    func stagger(_ i: Int) -> some View { modifier(Stagger(index: i)) }
}

/// A number that counts up from 0 when it appears.
struct CountUp: View {
    let to: Int
    var duration: Double = 1.2
    var suffix = ""
    var font: Font = .system(size: 40, weight: .bold)
    var color: Color = Palette.text
    @State private var value = 0
    var body: some View {
        Text("\(value)\(suffix)")
            .font(font)
            .foregroundStyle(color)
            .contentTransition(.numericText(value: Double(value)))
            .monospacedDigit()
            .onAppear { run() }
    }
    private func run() {
        let steps = max(1, min(to, 40))
        for i in 1...steps {
            let t = Double(i) / Double(steps)
            DispatchQueue.main.asyncAfter(deadline: .now() + duration * t) {
                withAnimation(.snappy(duration: 0.2)) { value = Int((Double(to) * (1 - pow(1 - t, 3))).rounded()) }
            }
        }
    }
}

/// Small toast that slides in from the top (alerts on the design page).
struct Toast: View {
    let text: String
    var system = "checkmark.circle.fill"
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: system).foregroundStyle(Palette.accentText)
            Text(text).font(.system(size: 15, weight: .semibold)).foregroundStyle(Palette.text)
        }
        .padding(.horizontal, 18)
        .frame(height: 48)
        .background(Capsule().fill(Palette.isLight ? Color.white : Color(hex: 0x1C2321)))
        .overlay(Capsule().strokeBorder(Palette.outline, lineWidth: 1))
        .shadow(color: Palette.shadow, radius: 16, y: 6)
        .transition(.move(edge: .top).combined(with: .opacity))
    }
}

extension View {
    /// Shows a toast at the top for a moment when `text` is set.
    func toast(_ text: Binding<String?>) -> some View {
        overlay(alignment: .top) {
            if let t = text.wrappedValue {
                Toast(text: t)
                    .padding(.top, 8)
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) { text.wrappedValue = nil }
                        }
                    }
            }
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.8), value: text.wrappedValue)
    }
}

// MARK: - Avatar

struct Avatar: View {
    let image: String
    var size: CGFloat = 104
    var ring = true
    var body: some View {
        Image(image).resizable().scaledToFill()
            .frame(width: size, height: size)
            .clipShape(Circle())
            .overlay(Circle().strokeBorder(ring ? Palette.lime : .clear, lineWidth: 3).padding(-6))
    }
}

// MARK: - Photos that never push the layout

/// A photo that fills the whole screen behind everything (use as `.background { FullBleed(...) }`).
struct FullBleed: View {
    let image: Image
    var body: some View {
        GeometryReader { g in
            image.resizable().scaledToFill()
                .frame(width: g.size.width, height: g.size.height)
                .clipped()
        }
        .ignoresSafeArea()
    }
}

/// A photo across the top part of the screen that fades into the page colour below it.
struct PhotoBackdrop: View {
    let name: String
    var fraction: CGFloat = 0.62
    var fade: Color = Color(hex: 0x05090A)
    var body: some View {
        GeometryReader { g in
            ZStack(alignment: .top) {
                fade
                Image(name).resizable().scaledToFill()
                    .frame(width: g.size.width, height: g.size.height * fraction)
                    .clipped()
                LinearGradient(colors: [.clear, fade.opacity(0.85), fade],
                               startPoint: UnitPoint(x: 0.5, y: fraction * 0.5),
                               endPoint: UnitPoint(x: 0.5, y: fraction))
            }
        }
        .ignoresSafeArea()
    }
}

/// A photo cropped to fill a box of a set height and the available width.
struct FillImage: View {
    let name: String
    let height: CGFloat
    var body: some View {
        Color.clear
            .frame(height: height)
            .frame(maxWidth: .infinity)
            .overlay(Image(name).resizable().scaledToFill())
            .clipped()
    }
}
