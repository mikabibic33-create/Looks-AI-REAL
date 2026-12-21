import SwiftUI

// MARK: - Background with the soft v11 glows

struct GlowBackground: View {
    @Environment(\.palette) private var p
    @State private var drift = false

    var body: some View {
        ZStack {
            p.background
            Circle().fill(p.glowA).frame(width: 340, height: 340)
                .blur(radius: 110)
                .offset(x: drift ? -120 : -90, y: drift ? -330 : -300)
            Circle().fill(p.glowB).frame(width: 300, height: 300)
                .blur(radius: 110)
                .offset(x: drift ? 150 : 120, y: drift ? -160 : -200)
            Circle().fill(p.glowC).frame(width: 360, height: 360)
                .blur(radius: 120)
                .offset(x: drift ? 40 : 0, y: drift ? 380 : 420)
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.easeInOut(duration: 9).repeatForever(autoreverses: true)) { drift = true }
        }
    }
}

// MARK: - Cards

struct Card<Content: View>: View {
    @Environment(\.palette) private var p
    var padding: CGFloat = 16
    var radius: CGFloat = 24
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(p.card)
                    .background(
                        RoundedRectangle(cornerRadius: radius, style: .continuous)
                            .fill(.ultraThinMaterial)
                            .opacity(p.isDark ? 0.0 : 0.25)
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .stroke(p.cardStroke, lineWidth: 1)
            )
    }
}

// MARK: - Buttons with a soft press animation

struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .opacity(configuration.isPressed ? 0.9 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

struct PrimaryButton: View {
    @Environment(\.palette) private var p
    let title: String
    var icon: String? = "arrow.right"
    var style: Kind = .lime
    var action: () -> Void

    /// lime: Figma E pill. deep: Figma F button. reward: Figma R button (F shape, lime fill).
    enum Kind { case lime, deep, plain, reward }

    var body: some View {
        Button {
            Haptics.tap()
            action()
        } label: {
            ZStack {
                if style == .deep || style == .reward {
                    // Figma "F" button: rounded rectangle, title on the left, arrow on the right.
                    HStack {
                        Text(title).font(.inter(17, .semibold))
                        Spacer(minLength: 8)
                        if let icon { Image(systemName: icon).font(.system(size: 17, weight: .regular)) }
                    }
                    .padding(.horizontal, 20)
                } else {
                    // Figma "E" button: pill, title centred, arrow on the right.
                    Text(title).font(.inter(17, .semibold))
                    if let icon {
                        HStack { Spacer(); Image(systemName: icon).font(.system(size: 17, weight: .regular)) }
                            .padding(.horizontal, 22)
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: style == .lime || style == .plain ? 56 : 52)
            .foregroundStyle(foreground)
            .background(shape.fill(fill))
            .overlay(shape.stroke(style == .plain ? p.cardStroke : .clear, lineWidth: 1))
            .contentShape(shape)
        }
        .buttonStyle(PressStyle())
    }

    private var shape: AnyShape {
        style == .deep || style == .reward ? AnyShape(RoundedRectangle(cornerRadius: style == .reward ? 11 : 12, style: .continuous)) : AnyShape(Capsule())
    }

    private var fill: Color {
        switch style {
        case .lime: return p.accent
        case .deep: return p.deep
        case .plain: return p.card
        case .reward: return p.isDark ? p.accent : Color(hex: 0x9FD634)
        }
    }

    private var foreground: Color {
        switch style {
        case .lime, .reward: return p.onAccent
        case .deep: return p.isDark ? p.onAccent : .white
        case .plain: return p.text
        }
    }
}

struct TextLinkButton: View {
    @Environment(\.palette) private var p
    let title: String
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title).font(.inter(15, .medium)).foregroundStyle(p.secondary)
        }
        .buttonStyle(PressStyle())
    }
}

struct IconCircleButton: View {
    @Environment(\.palette) private var p
    let systemName: String
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(p.text)
                .frame(width: 40, height: 40)
                .background(Circle().fill(p.card))
                .overlay(Circle().stroke(p.cardStroke, lineWidth: 1))
        }
        .buttonStyle(PressStyle())
    }
}

// MARK: - Small pieces

struct Eyebrow: View {
    @Environment(\.palette) private var p
    let text: String
    var color: Color? = nil
    var body: some View {
        Text(text.uppercased())
            .font(.eyebrow)
            .kerning(0.6)
            .foregroundStyle(color ?? p.accentText)
    }
}

struct Chip: View {
    @Environment(\.palette) private var p
    let text: String
    var selected = false
    var icon: String? = nil
    var body: some View {
        HStack(spacing: 6) {
            if let icon { Image(systemName: icon).font(.system(size: 12, weight: .semibold)) }
            Text(text).font(.inter(13, .semibold))
        }
        .padding(.horizontal, 14)
        .frame(height: 34)
        .foregroundStyle(selected ? p.onAccent : p.text)
        .background(Capsule().fill(selected ? p.accent : p.card))
        .overlay(Capsule().stroke(selected ? .clear : p.cardStroke, lineWidth: 1))
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: selected)
    }
}

struct Pill: View {
    @Environment(\.palette) private var p
    let text: String
    var icon: String? = nil
    var body: some View {
        HStack(spacing: 5) {
            if let icon { Image(systemName: icon).font(.system(size: 11, weight: .bold)) }
            Text(text).font(.inter(12, .semibold))
        }
        .padding(.horizontal, 10)
        .frame(height: 26)
        .foregroundStyle(p.accentText)
        .background(Capsule().fill(p.chip))
    }
}

struct XPChip: View {
    @Environment(\.palette) private var p
    let xp: Int
    var body: some View {
        Text("+\(xp) XP")
            .font(.inter(11, .bold))
            .foregroundStyle(p.accentText)
            .padding(.horizontal, 8)
            .frame(height: 22)
            .background(Capsule().fill(p.chip))
    }
}

/// Progress ring that fills with a spring when it appears or changes.
struct Ring: View {
    @Environment(\.palette) private var p
    var progress: Double
    var size: CGFloat = 96
    var line: CGFloat = 10
    var color: Color? = nil
    @State private var shown: Double = 0

    var body: some View {
        ZStack {
            Circle().stroke(p.track, lineWidth: line)
            Circle()
                .trim(from: 0, to: shown)
                .stroke(color ?? p.accent, style: StrokeStyle(lineWidth: line, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .frame(width: size, height: size)
        .onAppear {
            withAnimation(.spring(response: 1.1, dampingFraction: 0.8).delay(0.15)) { shown = progress }
        }
        .onChange(of: progress) { _, new in
            withAnimation(.spring(response: 0.7, dampingFraction: 0.75)) { shown = new }
        }
    }
}

/// Thin progress bar that grows in when it appears.
struct Bar: View {
    @Environment(\.palette) private var p
    var progress: Double
    var height: CGFloat = 6
    var color: Color? = nil
    @State private var shown: Double = 0

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(p.track)
                Capsule().fill(color ?? p.accent)
                    .frame(width: max(height, geo.size.width * shown))
            }
        }
        .frame(height: height)
        .onAppear {
            withAnimation(.spring(response: 0.9, dampingFraction: 0.85).delay(0.1)) { shown = progress }
        }
        .onChange(of: progress) { _, new in
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) { shown = new }
        }
    }
}

/// Animated number that counts up.
struct CountUp: View {
    let value: Double
    var format: String = "%.0f"
    var font: Font = .inter(28, .bold)
    var color: Color? = nil
    @Environment(\.palette) private var p
    @State private var shown: Double = 0

    var body: some View {
        Text(String(format: format, shown))
            .font(font)
            .foregroundStyle(color ?? p.text)
            .contentTransition(.numericText(value: shown))
            .onAppear {
                withAnimation(.easeOut(duration: 1.0).delay(0.15)) { shown = value }
            }
            .onChange(of: value) { _, new in
                withAnimation(.easeOut(duration: 0.5)) { shown = new }
            }
    }
}

struct CheckCircle: View {
    @Environment(\.palette) private var p
    var done: Bool
    var size: CGFloat = 26
    var body: some View {
        ZStack {
            Circle().stroke(done ? .clear : p.cardStroke, lineWidth: 1.5)
            Circle().fill(done ? p.accent : .clear)
                .scaleEffect(done ? 1 : 0.2)
            Image(systemName: "checkmark")
                .font(.system(size: size * 0.45, weight: .bold))
                .foregroundStyle(p.onAccent)
                .scaleEffect(done ? 1 : 0.1)
                .opacity(done ? 1 : 0)
        }
        .frame(width: size, height: size)
        .animation(.spring(response: 0.35, dampingFraction: 0.55), value: done)
    }
}

struct StepDots: View {
    @Environment(\.palette) private var p
    let count: Int
    let current: Int
    var body: some View {
        // Equal segments, as in Figma: done ones deep green, the rest pale.
        HStack(spacing: 4) {
            ForEach(0..<count, id: \.self) { i in
                let active = i == current - 1
                Capsule()
                    .fill(active ? (p.isDark ? p.accent : p.deep)
                          : (i < current ? (p.isDark ? Color(hex: 0xB1D85C) : Color(hex: 0x497644)) : p.track))
                    .frame(width: active ? 28 : 13, height: 5)
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.75), value: current)
    }
}

struct TopBar: View {
    @Environment(\.palette) private var p
    @Environment(\.dismiss) private var dismiss
    var title: String = ""
    var trailing: String? = nil
    var onBack: (() -> Void)? = nil
    var trailingAction: () -> Void = {}

    var body: some View {
        ZStack {
            Text(title).font(.inter(16, .semibold)).foregroundStyle(p.text)
            HStack {
                IconCircleButton(systemName: "chevron.left") {
                    if let onBack { onBack() } else { dismiss() }
                }
                Spacer()
                if let trailing {
                    IconCircleButton(systemName: trailing, action: trailingAction)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 6)
    }
}

/// Fades and lifts children in, one after another.
struct Stagger: ViewModifier {
    let index: Int
    @State private var shown = false
    func body(content: Content) -> some View {
        content
            .opacity(shown ? 1 : 0)
            .offset(y: shown ? 0 : 14)
            .onAppear {
                withAnimation(.spring(response: 0.55, dampingFraction: 0.85).delay(0.05 * Double(index))) {
                    shown = true
                }
            }
    }
}

extension View {
    func stagger(_ index: Int) -> some View { modifier(Stagger(index: index)) }
}

/// A photo-style tile. Uses a bundled image when there is one, else a soft gradient with a symbol.
struct PhotoTile: View {
    @Environment(\.palette) private var p
    let image: String?
    var symbol: String = "sparkles"
    var radius: CGFloat = 22
    /// Different corners, as on several Figma photos.
    var corners: RectangleCornerRadii? = nil

    var body: some View {
        ZStack {
            if let image, let ui = UIImage(named: image, in: .module, with: nil) {
                // Color.clear takes the size it is given; the photo fills it without pushing the layout wider.
                Color.clear.overlay { Image(uiImage: ui).resizable().scaledToFill() }.clipped()
            } else {
                LinearGradient(colors: [p.glowA.opacity(1), p.glowB.opacity(1), p.accent.opacity(0.5)],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
                Image(systemName: symbol)
                    .font(.system(size: 34, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.9))
            }
        }
        .clipShape(clip)
    }

    private var clip: AnyShape {
        if let corners { return AnyShape(UnevenRoundedRectangle(cornerRadii: corners, style: .continuous)) }
        return AnyShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
    }
}

/// Photo card with the black gradient and white text, as on Today's Up next.
struct PhotoCard: View {
    let image: String?
    var symbol = "sparkles"
    let eyebrow: String
    let title: String
    let sub: String
    var height: CGFloat = 170

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            PhotoTile(image: image, symbol: symbol)
            LinearGradient(colors: [.clear, .black.opacity(0.85)], startPoint: .center, endPoint: .bottom)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.inter(15, .semibold)).foregroundStyle(.white)
                Text(sub).font(.inter(12)).foregroundStyle(.white.opacity(0.8))
            }
            .padding(12)
            VStack {
                HStack {
                    Text(eyebrow.uppercased())
                        .font(.inter(10, .bold))
                        .foregroundStyle(Color(hex: 0x1B2418))
                        .padding(.horizontal, 8).frame(height: 22)
                        .background(Capsule().fill(Color(hex: 0xC8EE7A)))
                    Spacer()
                }
                Spacer()
            }
            .padding(10)
        }
        .frame(height: height)
    }
}

enum Haptics {
    static func tap() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }
    static func tick() {
        UISelectionFeedbackGenerator().selectionChanged()
    }
    static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
}

struct SectionHeader: View {
    @Environment(\.palette) private var p
    let title: String
    var trailing: String? = nil
    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title).font(.section).foregroundStyle(p.text)
            Spacer()
            if let trailing {
                Text(trailing).font(.small).foregroundStyle(p.secondary)
            }
        }
    }
}

struct RowItem: View {
    @Environment(\.palette) private var p
    var icon: String
    var title: String
    var sub: String? = nil
    var value: String? = nil
    var chevron = true
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(p.accentText)
                .frame(width: 34, height: 34)
                .background(RoundedRectangle(cornerRadius: 10).fill(p.chip))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.row).foregroundStyle(p.text)
                if let sub { Text(sub).font(.small).foregroundStyle(p.secondary) }
            }
            Spacer()
            if let value { Text(value).font(.small).foregroundStyle(p.secondary) }
            if chevron { Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(p.secondary) }
        }
        .contentShape(Rectangle())
    }
}

struct ToggleRow: View {
    @Environment(\.palette) private var p
    var icon: String
    var title: String
    var sub: String? = nil
    @Binding var isOn: Bool
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(p.accentText)
                .frame(width: 34, height: 34)
                .background(RoundedRectangle(cornerRadius: 10).fill(p.chip))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.row).foregroundStyle(p.text)
                if let sub { Text(sub).font(.small).foregroundStyle(p.secondary) }
            }
            Spacer()
            Toggle("", isOn: $isOn).labelsHidden().tint(p.accent)
        }
    }
}

struct Divided<Content: View>: View {
    @Environment(\.palette) private var p
    @ViewBuilder var content: () -> Content
    var body: some View {
        VStack(spacing: 12) { content() }
    }
}

struct HairLine: View {
    @Environment(\.palette) private var p
    var body: some View { Rectangle().fill(p.cardStroke).frame(height: 1) }
}

/// Standard scrolling screen with the glow background.
struct Screen<Content: View>: View {
    var spacing: CGFloat = 16
    @ViewBuilder var content: () -> Content
    var body: some View {
        ZStack {
            GlowBackground()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: spacing) {
                    content()
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 120)
            }
        }
    }
}
