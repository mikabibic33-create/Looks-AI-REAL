import SwiftUI

/// Thin line icons drawn to match the Figma (24 pt grid, round caps).
enum IconKind {
    case arrowLeft, xmark, check, lock, clock, mail, bolt, snowflake, chevronsUpDown
    case home, soup, book, chart
    case bottle, posture, camera, heart, leaf, moon, waves, drop
}

struct LXIcon: View {
    let kind: IconKind
    var size: CGFloat = 20
    var color: Color = .white
    var weight: CGFloat = 1.8      // stroke width on the 24 grid

    var body: some View {
        IconShape(kind: kind)
            .stroke(color, style: StrokeStyle(lineWidth: weight * size / 24, lineCap: .round, lineJoin: .round))
            .frame(width: size, height: size)
    }
}

struct IconShape: Shape {
    let kind: IconKind

    func path(in rect: CGRect) -> Path {
        let s = min(rect.width, rect.height) / 24
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * s, y: rect.minY + y * s) }
        func r(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) -> CGRect { CGRect(x: rect.minX + x * s, y: rect.minY + y * s, width: w * s, height: h * s) }
        var path = Path()
        func line(_ pts: (CGFloat, CGFloat)...) {
            guard let f = pts.first else { return }
            path.move(to: p(f.0, f.1))
            for q in pts.dropFirst() { path.addLine(to: p(q.0, q.1)) }
        }
        switch kind {
        case .arrowLeft:
            line((19, 12), (5, 12)); line((11.5, 5.5), (5, 12), (11.5, 18.5))
        case .xmark:
            line((6, 6), (18, 18)); line((18, 6), (6, 18))
        case .check:
            line((5, 12.5), (10, 17.2), (19, 7.5))
        case .lock:
            path.addRoundedRect(in: r(4.5, 10.5, 15, 10.5), cornerSize: CGSize(width: 2.2 * s, height: 2.2 * s))
            path.move(to: p(8, 10.5)); path.addLine(to: p(8, 7.5))
            path.addArc(center: p(12, 7.5), radius: 4 * s, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
            path.addLine(to: p(16, 10.5))
        case .clock:
            path.addEllipse(in: r(3, 3, 18, 18)); line((12, 7.2), (12, 12), (15.2, 13.8))
        case .mail:
            path.addRoundedRect(in: r(2.5, 5, 19, 14), cornerSize: CGSize(width: 2.2 * s, height: 2.2 * s))
            line((3, 7), (12, 13), (21, 7))
        case .bolt:
            line((13, 2.5), (4.5, 13.5), (11.5, 13.5), (10.5, 21.5), (19.5, 10.5), (12.5, 10.5), (13, 2.5))
            path.closeSubpath()
        case .snowflake:
            for a in stride(from: 0.0, to: 180.0, by: 60.0) {
                let rad = a * .pi / 180
                let dx = CGFloat(cos(rad)) * 9.5, dy = CGFloat(sin(rad)) * 9.5
                line((12 - dx, 12 - dy), (12 + dx, 12 + dy))
                for sign in [-1.0, 1.0] {
                    let ex = 12 + CGFloat(sign) * dx * 0.62, ey = 12 + CGFloat(sign) * dy * 0.62
                    let bx = CGFloat(cos(rad + .pi / 2)) * 2.6, by = CGFloat(sin(rad + .pi / 2)) * 2.6
                    let ox = 12 + CGFloat(sign) * dx * 0.9, oy = 12 + CGFloat(sign) * dy * 0.9
                    line((ox + bx, oy + by), (ex, ey), (ox - bx, oy - by))
                }
            }
        case .chevronsUpDown:
            line((7.5, 9.5), (12, 5), (16.5, 9.5)); line((7.5, 14.5), (12, 19), (16.5, 14.5))
        case .home:
            path.move(to: p(3.5, 10.5)); path.addLine(to: p(12, 3.5)); path.addLine(to: p(20.5, 10.5))
            path.addLine(to: p(20.5, 19)); path.addQuadCurve(to: p(19, 20.5), control: p(20.5, 20.5))
            path.addLine(to: p(5, 20.5)); path.addQuadCurve(to: p(3.5, 19), control: p(3.5, 20.5))
            path.closeSubpath()
            line((9.5, 20.5), (9.5, 14), (14.5, 14), (14.5, 20.5))
        case .soup:
            path.move(to: p(3, 12)); path.addLine(to: p(21, 12))
            path.addCurve(to: p(12, 20.5), control1: p(21, 17), control2: p(17, 20.5))
            path.addCurve(to: p(3, 12), control1: p(7, 20.5), control2: p(3, 17))
            path.closeSubpath()
            for x in [7.5, 12.0, 16.5] as [CGFloat] {
                path.move(to: p(x, 9))
                path.addCurve(to: p(x, 3.5), control1: p(x - 1.6, 7.5), control2: p(x + 1.6, 5))
            }
        case .book:
            path.move(to: p(12, 7)); path.addLine(to: p(12, 20.5))
            path.move(to: p(12, 7)); path.addCurve(to: p(8, 4), control1: p(12, 5), control2: p(10.5, 4))
            path.addLine(to: p(3, 4)); path.addLine(to: p(3, 17.5)); path.addLine(to: p(9, 17.5))
            path.addCurve(to: p(12, 20.5), control1: p(10.8, 17.5), control2: p(12, 18.7))
            path.move(to: p(12, 7)); path.addCurve(to: p(16, 4), control1: p(12, 5), control2: p(13.5, 4))
            path.addLine(to: p(21, 4)); path.addLine(to: p(21, 17.5)); path.addLine(to: p(15, 17.5))
            path.addCurve(to: p(12, 20.5), control1: p(13.2, 17.5), control2: p(12, 18.7))
        case .chart:
            line((5.5, 20.5), (5.5, 14)); line((12, 20.5), (12, 3.5)); line((18.5, 20.5), (18.5, 9))
        case .bottle:
            path.addRoundedRect(in: r(7, 9, 10, 12.5), cornerSize: CGSize(width: 2.2 * s, height: 2.2 * s))
            line((10, 9), (10, 6.2), (14, 6.2), (14, 9))
            line((12, 6.2), (12, 3), (16.5, 3), (16.5, 4.5))
            line((10, 13.5), (14, 13.5)); line((10, 16.5), (14, 16.5))
        case .posture:
            path.addEllipse(in: r(6, 2.5, 3.6, 3.6))
            line((7.8, 8.2), (7.8, 14.5)); line((4.8, 10.5), (7.8, 8.2), (10.8, 10.5))
            line((7.8, 14.5), (5.8, 21)); line((7.8, 14.5), (9.8, 21))
            line((17, 3.5), (17, 20.5)); line((14.5, 6), (17, 3.5), (19.5, 6)); line((14.5, 18), (17, 20.5), (19.5, 18))
        case .camera:
            path.move(to: p(4, 7.5)); path.addLine(to: p(7.2, 7.5)); path.addLine(to: p(9, 4.8)); path.addLine(to: p(15, 4.8))
            path.addLine(to: p(16.8, 7.5)); path.addLine(to: p(20, 7.5))
            path.addQuadCurve(to: p(21.5, 9), control: p(21.5, 7.5))
            path.addLine(to: p(21.5, 18)); path.addQuadCurve(to: p(20, 19.5), control: p(21.5, 19.5))
            path.addLine(to: p(4, 19.5)); path.addQuadCurve(to: p(2.5, 18), control: p(2.5, 19.5))
            path.addLine(to: p(2.5, 9)); path.addQuadCurve(to: p(4, 7.5), control: p(2.5, 7.5))
            path.addEllipse(in: r(8.8, 9.8, 6.4, 6.4))
        case .heart:
            path.move(to: p(12, 20))
            path.addCurve(to: p(2.8, 8.8), control1: p(7, 16.6), control2: p(2.8, 13.2))
            path.addCurve(to: p(12, 6.4), control1: p(2.8, 4.2), control2: p(9.3, 2.6))
            path.addCurve(to: p(21.2, 8.8), control1: p(14.7, 2.6), control2: p(21.2, 4.2))
            path.addCurve(to: p(12, 20), control1: p(21.2, 13.2), control2: p(17, 16.6))
            path.closeSubpath()
        case .leaf:
            path.move(to: p(11, 20))
            path.addCurve(to: p(19.5, 3.5), control1: p(3.5, 19), control2: p(3, 5.5))
            path.addCurve(to: p(11, 20), control1: p(22, 10), control2: p(18.5, 19.5))
            path.closeSubpath()
            line((3.5, 21), (14.5, 10))
        case .moon:
            path.move(to: p(12.5, 3.2))
            path.addCurve(to: p(20.8, 13.2), control1: p(10.5, 9), control2: p(15, 14.8))
            path.addCurve(to: p(3.2, 12), control1: p(18.5, 22), control2: p(3.2, 21))
            path.addCurve(to: p(12.5, 3.2), control1: p(3.2, 7), control2: p(7.5, 3.4))
            path.closeSubpath()
        case .waves:
            for y in [6.5, 12.0, 17.5] as [CGFloat] {
                path.move(to: p(2.5, y))
                path.addCurve(to: p(12, y), control1: p(5, y + 2.2), control2: p(9.5, y - 2.2))
                path.addCurve(to: p(21.5, y), control1: p(14.5, y + 2.2), control2: p(19, y - 2.2))
            }
        case .drop:
            path.move(to: p(12, 2.8))
            path.addCurve(to: p(19, 14.5), control1: p(13.5, 6.5), control2: p(19, 9.8))
            path.addCurve(to: p(5, 14.5), control1: p(19, 23.5), control2: p(5, 23.5))
            path.addCurve(to: p(12, 2.8), control1: p(5, 9.8), control2: p(10.5, 6.5))
            path.closeSubpath()
        }
        return path
    }
}

/// The streak flame used in the Today pill (filled, lime to teal).
struct FlameShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * w, y: rect.minY + y * h) }
        var path = Path()
        path.move(to: p(0.5, 0))
        path.addCurve(to: p(0.98, 0.62), control1: p(0.62, 0.22), control2: p(0.98, 0.34))
        path.addCurve(to: p(0.5, 1), control1: p(0.98, 0.86), control2: p(0.76, 1))
        path.addCurve(to: p(0.02, 0.62), control1: p(0.24, 1), control2: p(0.02, 0.86))
        path.addCurve(to: p(0.22, 0.3), control1: p(0.02, 0.48), control2: p(0.1, 0.38))
        path.addCurve(to: p(0.36, 0.48), control1: p(0.24, 0.4), control2: p(0.3, 0.46))
        path.addCurve(to: p(0.5, 0), control1: p(0.3, 0.3), control2: p(0.4, 0.12))
        path.closeSubpath()
        // the dark drop inside
        path.move(to: p(0.5, 0.5))
        path.addCurve(to: p(0.66, 0.78), control1: p(0.56, 0.6), control2: p(0.66, 0.66))
        path.addCurve(to: p(0.5, 0.94), control1: p(0.66, 0.88), control2: p(0.59, 0.94))
        path.addCurve(to: p(0.34, 0.78), control1: p(0.41, 0.94), control2: p(0.34, 0.88))
        path.addCurve(to: p(0.5, 0.5), control1: p(0.34, 0.66), control2: p(0.44, 0.6))
        path.closeSubpath()
        return path
    }
}

struct MiniFlame: View {
    var size: CGFloat = 16
    var body: some View {
        FlameShape()
            .fill(LinearGradient(colors: [Palette.lime, Palette.teal], startPoint: .top, endPoint: .bottom), style: FillStyle(eoFill: true))
            .frame(width: size * 0.8, height: size)
    }
}
