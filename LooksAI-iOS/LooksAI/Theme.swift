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

enum Palette {
    static let bg = Color(hex: 0x05090A)
    static let card = Color(hex: 0x131718)
    static let cardSelected = Color(hex: 0x11160F)
    static let lime = Color(hex: 0xCEF668)
    static let limeText = Color(hex: 0x0A1205)
    static let limeDim = Color(hex: 0x222B14)
    static let teal = Color(hex: 0x46D8BE)
    static let tealDim = Color(hex: 0x0E2B27)
    static let text = Color.white
    static let text2 = Color(hex: 0xABB4B3)     // subtitles
    static let text3 = Color(hex: 0x8D9696)     // step label, small notes
    static let track = Color(hex: 0x232929)     // progress bar and ring track
    static let barTrack = Color(hex: 0x2E3734)
    static let radio = Color(hex: 0x4B5252)
    static let divider = Color(hex: 0x212526)
    static let outline = Color(hex: 0x2A3030)
    static let tabBar = Color(hex: 0x1A211F)
    static let tabBorder = Color(hex: 0x2A3130)
    static let tabActive = Color(hex: 0x2B3326)
    static let tabInactive = Color(hex: 0x7F8A86)
    static let iconBubble = Color(hex: 0x05090A, opacity: 0.55)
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
