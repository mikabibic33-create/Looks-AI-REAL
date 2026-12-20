import SwiftUI
import UIKit

// MARK: - Haptics

enum Haptic {
    static func tap() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    static func medium() { UIImpactFeedbackGenerator(style: .medium).impactOccurred() }
    static func success() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
}

// MARK: - Press style: gentle scale .98

struct PressStyle: ButtonStyle {
    var scale: CGFloat = 0.98
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

// MARK: - Buttons

struct PrimaryButton: View {
    let title: String
    var enabled: Bool = true
    let action: () -> Void
    var body: some View {
        Button {
            Haptic.tap(); action()
        } label: {
            Text(title)
                .font(.lxButton)
                .foregroundStyle(Palette.limeText)
                .frame(maxWidth: .infinity)
                .frame(height: Metrics.buttonHeight)
                .background(Capsule().fill(Palette.lime))
                .opacity(enabled ? 1 : 0.45)
        }
        .buttonStyle(PressStyle())
        .disabled(!enabled)
    }
}

struct TextLinkButton: View {
    let title: String
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Palette.link)
                .frame(maxWidth: .infinity, minHeight: 44)
        }
        .buttonStyle(PressStyle())
    }
}

// MARK: - Step header: back arrow, progress bar, "Step 1 of 5"

struct StepHeader: View {
    let step: Int
    let total: Int
    var onBack: (() -> Void)?
    var body: some View {
        HStack(spacing: 0) {
            Button {
                Haptic.tap(); onBack?()
            } label: {
                LXIcon(kind: .arrowLeft, size: 22, color: Palette.text, weight: 2)
                    .frame(width: 44, height: 44, alignment: .leading)
            }
            .buttonStyle(PressStyle(scale: 0.9))
            .allowsHitTesting(onBack != nil)
            .accessibilityLabel("Back")
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Palette.track)
                    Capsule().fill(Palette.lime)
                        .frame(width: geo.size.width * CGFloat(step) / CGFloat(total))
                }
            }
            .frame(height: 4)
            .padding(.leading, -2)
            Text("Step \(step) of \(total)")
                .font(.system(size: 12.5))
                .foregroundStyle(Palette.text3)
                .padding(.leading, 18)
        }
        .frame(height: 44)
        .animation(.easeOut(duration: 0.5), value: step)
    }
}

// MARK: - Small pieces

struct XPPill: View {
    var text = "+10 XP"
    var big = true
    var body: some View {
        HStack(spacing: big ? 6 : 4) {
            LXIcon(kind: .bolt, size: big ? 15 : 12.5, color: Palette.teal, weight: 1.9)
            Text(text)
                .font(.system(size: big ? 15 : 12.5, weight: .bold))
                .foregroundStyle(Palette.teal)
        }
        .padding(.horizontal, big ? 15 : 9)
        .frame(height: big ? 32 : 26)
        .background(Capsule().fill(Palette.tealDim))
    }
}

/// Lime circle with a dark tick.
struct CheckBadge: View {
    var size: CGFloat = 23
    var body: some View {
        ZStack {
            Circle().fill(Palette.lime)
            LXIcon(kind: .check, size: size * 0.62, color: Palette.limeText, weight: 2.8)
        }
        .frame(width: size, height: size)
    }
}

/// Empty radio ring, or the lime check when picked.
struct RadioDot: View {
    let on: Bool
    var size: CGFloat = 23
    var body: some View {
        ZStack {
            if on {
                CheckBadge(size: size).transition(.scale.combined(with: .opacity))
            } else {
                Circle().stroke(Palette.radio, lineWidth: 1.3)
            }
        }
        .frame(width: size, height: size)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: on)
    }
}

struct LockNote: View {
    let text: String
    var body: some View {
        HStack(spacing: 7) {
            LXIcon(kind: .lock, size: 13, color: Palette.text3, weight: 2)
            Text(text).font(.lxSmall).foregroundStyle(Palette.text3)
        }
        .frame(maxWidth: .infinity)
    }
}

struct CardBackground: View {
    var selected = false
    var radius: CGFloat = Metrics.cardRadius
    var body: some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(selected ? Palette.cardSelected : Palette.card)
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(Palette.selBorder, lineWidth: selected ? 2 : 0)
            )
    }
}

/// Progress ring that starts at 12 o'clock and runs clockwise.
struct ProgressRing: View {
    let value: Double
    var lineWidth: CGFloat = 9
    var track: Color = Palette.track
    var body: some View {
        ZStack {
            Circle().stroke(track, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: max(0.001, min(1, value)))
                .stroke(Palette.lime, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
    }
}

/// The app's own screen frame: dark background, footer pinned to the bottom.
struct ScreenFrame<Content: View, Footer: View>: View {
    @ViewBuilder var content: () -> Content
    @ViewBuilder var footer: () -> Footer
    var body: some View {
        VStack(spacing: 0) {
            content()
            Spacer(minLength: 12)
            footer()
                .padding(.bottom, Metrics.bottomGap)
        }
        .padding(.horizontal, Metrics.side)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Palette.bg.ignoresSafeArea())
    }
}

/// Fades and lifts a view in once, after a delay.
struct FadeUp: ViewModifier {
    var delay: Double = 0
    @State private var shown = false
    func body(content: Content) -> some View {
        content
            .opacity(shown ? 1 : 0)
            .offset(y: shown ? 0 : 14)
            .onAppear {
                withAnimation(.easeOut(duration: 0.45).delay(delay)) { shown = true }
            }
    }
}

extension View {
    func fadeUp(_ delay: Double = 0) -> some View { modifier(FadeUp(delay: delay)) }
}
