import SwiftUI
import CoreText

// MARK: - Colour sets (the three v11 looks)

enum LookTheme: String, CaseIterable, Identifiable, Codable {
    case matcha
    case aurora
    case clean

    var id: String { rawValue }

    var title: String {
        switch self {
        case .matcha: return "Matcha Light"
        case .aurora: return "Aurora Lime"
        case .clean: return "Clean White"
        }
    }

    var subtitle: String {
        switch self {
        case .matcha: return "Light"
        case .aurora: return "Dark"
        case .clean: return "Light, no tint"
        }
    }
}

struct Palette {
    let background: Color
    let glowA: Color
    let glowB: Color
    let glowC: Color
    let card: Color
    let cardStroke: Color
    let text: Color
    let secondary: Color
    let accent: Color          // the lime used for fills and buttons
    let accentText: Color      // lime-coloured text that stays readable
    let onAccent: Color        // text on a lime button
    let chip: Color
    let track: Color
    let deep: Color            // the deep green used for dark buttons in onboarding
    let isDark: Bool

    /// Text and icons on a deep-green (or lime, in dark) fill.
    var onDeep: Color { isDark ? Color(hex: 0x0B1208) : .white }

    static func of(_ theme: LookTheme) -> Palette {
        switch theme {
        case .matcha:
            return Palette(
                background: Color(hex: 0xF6F9F1),
                glowA: Color(hex: 0xC8EE7A).opacity(0.45),
                glowB: Color(hex: 0xA8E6C8).opacity(0.39),
                glowC: Color(hex: 0x28786E).opacity(0.18),
                card: .white,
                cardStroke: Color(hex: 0xDEE6D4),
                text: Color(hex: 0x1B2418),
                secondary: Color(hex: 0x707A6C),
                accent: Color(hex: 0x9ED634),
                accentText: Color(hex: 0x54840E),
                onAccent: Color(hex: 0x1B2418),
                chip: Color(hex: 0x9ED634).opacity(0.22),
                track: Color(hex: 0xDEE6D4),
                deep: Color(hex: 0x1F4D3A),
                isDark: false)
        case .aurora:
            return Palette(
                background: Color(hex: 0x050909),
                glowA: Color(hex: 0x96EB5A).opacity(0.30),
                glowB: Color(hex: 0x28C8B4).opacity(0.26),
                glowC: Color(hex: 0x28786E).opacity(0.18),
                card: Color.white.opacity(0.06),
                cardStroke: Color.white.opacity(0.10),
                text: .white,
                secondary: Color(hex: 0x96A4A0),
                accent: Color(hex: 0xCEF668),
                accentText: Color(hex: 0xCEF668),
                onAccent: Color(hex: 0x0B1208),
                chip: Color(hex: 0xCEF668).opacity(0.14),
                track: Color(hex: 0x263230),
                deep: Color(hex: 0xCEF668),
                isDark: true)
        case .clean:
            return Palette(
                background: .white,
                glowA: Color(hex: 0xC8EE7A).opacity(0.0),
                glowB: Color(hex: 0xA8E6C8).opacity(0.0),
                glowC: Color(hex: 0x28786E).opacity(0.0),
                card: Color(hex: 0xF6F7F5),
                cardStroke: Color(hex: 0xE8EAE5),
                text: Color(hex: 0x111511),
                secondary: Color(hex: 0x6E746C),
                accent: Color(hex: 0x9ED634),
                accentText: Color(hex: 0x4E7D0C),
                onAccent: Color(hex: 0x111511),
                chip: Color(hex: 0x9ED634).opacity(0.18),
                track: Color(hex: 0xE8EAE5),
                deep: Color(hex: 0x111511),
                isDark: false)
        }
    }
}

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: alpha)
    }
}

// MARK: - Environment

private struct PaletteKey: EnvironmentKey {
    static let defaultValue = Palette.of(.matcha)
}

extension EnvironmentValues {
    var palette: Palette {
        get { self[PaletteKey.self] }
        set { self[PaletteKey.self] = newValue }
    }
}

// MARK: - Type (Inter, matching the v11 type styles)

enum Fonts {
    static func register() {
        for name in ["Inter-Regular", "Inter-Medium", "Inter-SemiBold", "Inter-Bold"] {
            let url = Bundle.module.url(forResource: name, withExtension: "ttf")
                ?? Bundle.module.url(forResource: name, withExtension: "ttf", subdirectory: "Fonts")
            if let url {
                CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
            }
        }
    }
}

extension Font {
    static func inter(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        let name: String
        switch weight {
        case .bold, .heavy, .black: name = "Inter-Bold"
        case .semibold: name = "Inter-SemiBold"
        case .medium: name = "Inter-Medium"
        default: name = "Inter-Regular"
        }
        return .custom(name, size: size)
    }

    /// Screen title, Inter Bold 32
    static let screenTitle = Font.inter(32, .bold)
    /// Section heading, Inter Bold 20
    static let section = Font.inter(20, .bold)
    /// Card title, Inter SemiBold 17
    static let cardTitle = Font.inter(17, .semibold)
    /// List row, Inter SemiBold 16
    static let row = Font.inter(16, .semibold)
    /// Body, Inter Regular 15
    static let body15 = Font.inter(15)
    /// Secondary, Inter Regular 13
    static let small = Font.inter(13)
    /// Eyebrow, Inter SemiBold 12 uppercase
    static let eyebrow = Font.inter(12, .semibold)
}
