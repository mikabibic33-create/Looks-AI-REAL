import SwiftUI

// Colours and type measured from the Figma page "Looks AI — new onboarding (Dec 19)", dark set.
extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: opacity)
    }
}

/// The three colour sets from the Figma: dark (Aurora Lime), Matcha Light and Clean White.
enum AppTheme: String, CaseIterable, Codable {
    case dark, matcha, white
    var isLight: Bool { self != .dark }
    var name: String {
        switch self { case .dark: return "Aurora Lime"; case .matcha: return "Matcha Light"; case .white: return "Clean White" }
    }
    var kind: String { self == .dark ? "Dark" : "Light" }
    /// Suffix for images cropped from each colour set.
    var imageSuffix: String {
        switch self { case .dark: return ""; case .matcha: return "_m"; case .white: return "_w" }
    }
}

enum Palette {
    /// Set by RootView before the screens draw. The whole tree is rebuilt when it changes.
    static var current: AppTheme = .dark
    private static func pick(_ d: UInt32, _ m: UInt32, _ w: UInt32) -> Color {
        switch current { case .dark: return Color(hex: d); case .matcha: return Color(hex: m); case .white: return Color(hex: w) }
    }
    static var isLight: Bool { current.isLight }
    static var bg: Color { pick(0x05090A, 0xF4FAF0, 0xFFFFFF) }
    static var card: Color { pick(0x131718, 0xFFFFFF, 0xF3F5F4) }
    static var cardSelected: Color { pick(0x11160F, 0xFFFFFF, 0xF3F5F4) }
    static var card2: Color { pick(0x1A1F1F, 0xEEF4EA, 0xE9ECEA) }
    /// Button and accent fill.
    static var lime: Color { pick(0xCEF668, 0x9ED635, 0xCEF668) }
    static var limeText: Color { pick(0x0A1205, 0x0B1A00, 0x000800) }
    static var limeDim: Color { pick(0x222B14, 0xE4F2CF, 0xEEF9D4) }
    /// Accent used as text or a thin line (lime in the dark set, deep green or black in the light sets).
    static var accentText: Color { pick(0xCEF668, 0x4F8A0E, 0x2E5B00) }
    /// Border on a picked card: lime, light lime, or near-black in Clean White.
    static var selBorder: Color { pick(0xCEF668, 0x9ED635, 0x262626) }
    static var teal: Color { pick(0x46D8BE, 0x257363, 0x0F7A67) }
    static var tealDim: Color { pick(0x0E2B27, 0xE4EEE5, 0xE6F2EF) }
    static var text: Color { pick(0xFFFFFF, 0x0B1009, 0x050706) }
    static var text2: Color { pick(0xABB4B3, 0x586053, 0x666666) }
    static var text3: Color { pick(0x8D9696, 0x60665C, 0x6C6C6C) }
    static var textDone: Color { pick(0x767F7E, 0x9AA095, 0xA3A6A4) }
    static var track: Color { pick(0x232929, 0xE3E9DD, 0xE7E9E6) }
    static var barTrack: Color { pick(0x2E3734, 0xE3E9DD, 0xE7E9E6) }
    static var radio: Color { pick(0x4B5252, 0xC3CABD, 0xC6C9C7) }
    static var divider: Color { pick(0x212526, 0xE6EBE2, 0xE4E7E5) }
    static var outline: Color { pick(0x2A3030, 0xD8DFD2, 0xDADDDB) }
    static var tabBar: Color { pick(0x1A211F, 0xFFFFFF, 0xF3F5F4) }
    static var tabBorder: Color { pick(0x2A3130, 0xE2E8DC, 0xE2E5E3) }
    static var tabActive: Color { pick(0x2B3326, 0xE4F2CF, 0xE6F8B8) }
    static var tabInactive: Color { pick(0x7F8A86, 0x8A9086, 0x8A8D8B) }
    static var iconBubble: Color { isLight ? Color.white.opacity(0.75) : Color(hex: 0x05090A, opacity: 0.55) }
    static var link: Color { pick(0xC9CFCE, 0x2D332A, 0x2A2A2A) }
    static var danger: Color { pick(0xF0716B, 0xD8453D, 0xD8453D) }
    static var dangerDim: Color { pick(0x3A1A19, 0xFBE3E1, 0xFBE3E1) }
    static var violet: Color { pick(0xB9A4FF, 0x7559D6, 0x7559D6) }
    static var violetDim: Color { pick(0x26213D, 0xECE7FB, 0xECE7FB) }
    static var orange: Color { pick(0xF6A845, 0xD9821A, 0xD9821A) }
    static var orangeDim: Color { pick(0x33260F, 0xFBEEDB, 0xFBEEDB) }
    static var blue: Color { pick(0x7DB3FF, 0x2F6FD0, 0x2F6FD0) }
    static var blueDim: Color { pick(0x17243A, 0xE3EDFB, 0xE3EDFB) }
    static var shadow: Color { isLight ? Color.black.opacity(0.08) : Color.black.opacity(0.45) }
    /// Name of a cropped image in the current colour set (falls back to the dark crop).
    static func img(_ name: String) -> String { name + current.imageSuffix }
}

enum Metrics {
    static let side: CGFloat = 23          // left and right margin on every screen
    static let buttonHeight: CGFloat = 53
    static let cardRadius: CGFloat = 22
    static let bottomGap: CGFloat = 5      // gap under the main button, above the home bar
}

extension Font {
    /// Big screen titles (30 pt, heavy, tight).
    static let lxTitle = Font.system(size: 30, weight: .bold)
    static let lxTitleBig = Font.system(size: 34, weight: .bold)
    static let lxButton = Font.system(size: 16.5, weight: .semibold)
    static let lxBody = Font.system(size: 15)
    static let lxSub = Font.system(size: 14.5)
    static let lxSmall = Font.system(size: 12.5)
}

struct TitleText: View {
    let text: String
    var size: CGFloat = 30
    var align: TextAlignment = .leading
    var body: some View {
        Text(text)
            .font(.system(size: size, weight: .bold))
            .tracking(-0.9)
            .foregroundStyle(Palette.text)
            .multilineTextAlignment(align)
            .fixedSize(horizontal: false, vertical: true)
    }
}
