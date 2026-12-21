import SwiftUI

/// The Looks AI "Glow" mark the owner picked: a head with a sparkle,
/// inside four scan corners. Traced from the approved logo board.
struct GlowGlyph: Shape {
    /// Points of the head outline in the icon tile's unit square (0...1).
    static let head: [(CGFloat, CGFloat)] = [(0.4665,0.7841),(0.4535,0.7828),(0.4403,0.7794),(0.4271,0.7739),(0.4144,0.7665),(0.4023,0.7577),(0.3908,0.7486),(0.3783,0.7378),(0.3622,0.7228),(0.3456,0.7064),(0.3337,0.6937),(0.3247,0.6828),(0.3155,0.6707),(0.3071,0.6586),(0.3009,0.6489),(0.2958,0.6388),(0.2898,0.624),(0.284,0.6093),(0.2804,0.6027),(0.2766,0.601),(0.2686,0.5989),(0.2587,0.5955),(0.2505,0.5897),(0.2439,0.582),(0.2385,0.5732),(0.2339,0.5631),(0.2295,0.5513),(0.2257,0.5386),(0.2235,0.5266),(0.2227,0.5148),(0.223,0.5026),(0.2246,0.4914),(0.2281,0.4829),(0.2329,0.4771),(0.2377,0.4738),(0.2435,0.4723),(0.2516,0.4719),(0.2597,0.4717),(0.264,0.4707),(0.2658,0.4643),(0.2673,0.4454),(0.2692,0.4193),(0.2727,0.3952),(0.2781,0.3729),(0.2857,0.3523),(0.2947,0.3342),(0.3036,0.3196),(0.3135,0.307),(0.3263,0.294),(0.3412,0.2813),(0.3573,0.2706),(0.3738,0.262),(0.3898,0.2558),(0.406,0.2512),(0.4235,0.2475),(0.4404,0.2447),(0.4535,0.2431),(0.4647,0.2426),(0.4776,0.2428),(0.4927,0.244),(0.5109,0.2466),(0.5296,0.2502),(0.5447,0.254),(0.5556,0.2578),(0.5611,0.2607),(0.5625,0.2632),(0.5621,0.2658),(0.5601,0.2685),(0.5569,0.2715),(0.5499,0.2755),(0.5349,0.2823),(0.5169,0.2897),(0.5045,0.2939),(0.4954,0.2965),(0.4861,0.2999),(0.4769,0.3042),(0.4687,0.309),(0.462,0.3137),(0.458,0.3176),(0.456,0.3212),(0.4546,0.3253),(0.4539,0.3299),(0.454,0.3348),(0.4547,0.3394),(0.4559,0.343),(0.458,0.3462),(0.4615,0.35),(0.4665,0.3542),(0.4728,0.3582),(0.4803,0.3619),(0.4881,0.3647),(0.4958,0.367),(0.5022,0.3697),(0.5101,0.3731),(0.5242,0.3784),(0.5404,0.3845),(0.5515,0.3895),(0.5594,0.3942),(0.5676,0.4),(0.5753,0.4062),(0.5814,0.412),(0.5864,0.4176),(0.591,0.4239),(0.5962,0.4336),(0.6036,0.4516),(0.6111,0.4724),(0.6155,0.4868),(0.6183,0.4967),(0.6219,0.5054),(0.6261,0.5128),(0.6307,0.5185),(0.6358,0.5225),(0.6415,0.5246),(0.6471,0.5254),(0.6513,0.5253),(0.6544,0.5246),(0.6565,0.5236),(0.6586,0.5217),(0.6622,0.5179),(0.6671,0.5105),(0.6731,0.4967),(0.6792,0.4817),(0.684,0.4745),(0.6886,0.4727),(0.6945,0.4723),(0.7007,0.4735),(0.7059,0.4764),(0.7098,0.4802),(0.7124,0.4838),(0.7141,0.4884),(0.716,0.496),(0.717,0.5073),(0.7157,0.5233),(0.7125,0.5414),(0.7081,0.5573),(0.7032,0.5703),(0.6988,0.579),(0.6945,0.5849),(0.6898,0.5902),(0.6839,0.5947),(0.6754,0.5979),(0.6665,0.6004),(0.6606,0.6032),(0.6572,0.6061),(0.655,0.6088),(0.6536,0.6124),(0.6518,0.619),(0.6494,0.6275),(0.6457,0.6362),(0.6411,0.645),(0.6364,0.6535),(0.6308,0.6624),(0.6234,0.6727),(0.6132,0.6853),(0.5987,0.7012),(0.581,0.7192),(0.5622,0.737),(0.5439,0.7529),(0.5286,0.7647),(0.5154,0.7728),(0.5032,0.7784),(0.4925,0.7819),(0.4846,0.7837),(0.4796,0.7844),(0.4777,0.7846),(0.4753,0.7845)]
    /// The sparkle: centre and half sizes in the tile's unit square.
    static let spark = (cx: CGFloat(0.6464), cy: CGFloat(0.3320), rx: CGFloat(0.1282), ry: CGFloat(0.1271))
    /// The glyph's own bounds inside the tile, so it can be drawn alone.
    static let box = CGRect(x: 0.222, y: 0.205, width: 0.553, height: 0.58)

    var alone = false

    func path(in rect: CGRect) -> Path {
        let b = alone ? Self.box : CGRect(x: 0, y: 0, width: 1, height: 1)
        let s = min(rect.width / b.width, rect.height / b.height)
        let ox = rect.midX - (b.midX * s), oy = rect.midY - (b.midY * s)
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: ox + x * s, y: oy + y * s) }
        var p = Path()
        if let f = Self.head.first {
            p.move(to: pt(f.0, f.1))
            for q in Self.head.dropFirst() { p.addLine(to: pt(q.0, q.1)) }
            p.closeSubpath()
        }
        let k = Self.spark
        let tips = [pt(k.cx, k.cy - k.ry), pt(k.cx + k.rx, k.cy), pt(k.cx, k.cy + k.ry), pt(k.cx - k.rx, k.cy)]
        let c = pt(k.cx, k.cy)
        p.move(to: tips[0])
        for i in 0..<4 {
            let a = tips[i], n = tips[(i + 1) % 4]
            let ctrl = CGPoint(x: c.x + ((a.x - c.x) + (n.x - c.x)) * 0.2, y: c.y + ((a.y - c.y) + (n.y - c.y)) * 0.2)
            p.addQuadCurve(to: n, control: ctrl)
        }
        p.closeSubpath()
        return p
    }
}

/// The four scan corners of the app icon.
struct ScanCorners: Shape {
    var inset: CGFloat = 0.123
    var arm: CGFloat = 0.163
    var radius: CGFloat = 0.07
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let i = inset * w, a = arm * w, r = radius * w
        var p = Path()
        let corners: [(CGFloat, CGFloat, CGFloat, CGFloat)] = [
            (i, i, 1, 1), (w - i, i, -1, 1), (i, w - i, 1, -1), (w - i, w - i, -1, -1)]
        for (x, y, dx, dy) in corners {
            p.move(to: CGPoint(x: rect.minX + x, y: rect.minY + y + dy * a))
            p.addLine(to: CGPoint(x: rect.minX + x, y: rect.minY + y + dy * r))
            p.addQuadCurve(to: CGPoint(x: rect.minX + x + dx * r, y: rect.minY + y),
                           control: CGPoint(x: rect.minX + x, y: rect.minY + y))
            p.addLine(to: CGPoint(x: rect.minX + x + dx * a, y: rect.minY + y))
        }
        return p
    }
}

/// The app icon tile: deep green, lime corners, white head and sparkle.
struct GlowLogoTile: View {
    var size: CGFloat = 36
    /// 0...1, draws the corners and pops the glyph (used by the splash).
    var progress: CGFloat = 1
    var sparkleSpin: Double = 0

    static let green = Color(red: 0.118, green: 0.302, blue: 0.227)      // #1E4D3A
    static let lime = Color(red: 0.776, green: 0.910, blue: 0.565)       // #C6E890

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.225, style: .continuous).fill(Self.green)
            ScanCorners().trim(from: 0, to: progress)
                .stroke(Self.lime, style: StrokeStyle(lineWidth: size * 0.05, lineCap: .round, lineJoin: .round))
            GlowGlyph().fill(.white)
                .scaleEffect(0.4 + 0.6 * progress)
                .opacity(Double(progress))
        }
        .frame(width: size, height: size)
    }
}

/// Glyph + "Looks AI" wordmark, as on the welcome header.
struct GlowWordmark: View {
    @Environment(\.palette) private var p
    var height: CGFloat = 26
    var tile = true
    var body: some View {
        HStack(spacing: height * 0.3) {
            if tile {
                GlowLogoTile(size: height)
            } else {
                GlowGlyph(alone: true).fill(p.isDark ? GlowLogoTile.lime : Color(red: 0.31, green: 0.5, blue: 0.27))
                    .frame(width: height * 0.95, height: height)
            }
            Text("Looks AI").font(.inter(height * 0.62, .bold)).foregroundStyle(p.isDark ? p.text : GlowLogoTile.green)
        }
    }
}
