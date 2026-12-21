import SwiftUI
import UIKit

// Views that draw the on-device face map: dots and a triangle mesh over the photo,
// close-ups of each part, and the measurement rows.

/// Dots and triangles for some regions of a face map, worked out once.
final class MeshModel {
    let dots: [CGPoint]
    let lines: [(CGPoint, CGPoint)]
    init(map: FaceMapResult, regions: Set<String>?) {
        let pts = Mesh.densify(map.regions, only: regions)
        dots = pts.sorted { $0.y < $1.y }
        var seen = Set<String>()
        var l: [(CGPoint, CGPoint)] = []
        for t in Mesh.triangles(pts) {
            for (a, b) in [(t.0, t.1), (t.1, t.2), (t.2, t.0)] {
                let k = a.x < b.x ? "\(a.x),\(a.y),\(b.x),\(b.y)" : "\(b.x),\(b.y),\(a.x),\(a.y)"
                if seen.insert(k).inserted { l.append((a, b)) }
            }
        }
        // Long lines across the face read as noise; keep the short ones.
        let span = max(1, (pts.map(\.x).max() ?? 1) - (pts.map(\.x).min() ?? 0))
        lines = l.filter { hypot($0.0.x - $0.1.x, $0.0.y - $0.1.y) < span * 0.22 }
    }
}

/// A photo with the face map drawn on top. `focus` is the part of the photo to show (in photo pixels).
struct MeshPhoto: View {
    let image: UIImage
    let map: FaceMapResult
    var focus: CGRect? = nil
    var regions: Set<String>? = nil
    var progress: Double = 1
    var dotSize: CGFloat = 3.2
    @State private var model: MeshModel? = nil

    var body: some View {
        GeometryReader { g in
            let src = fitted(focus ?? CGRect(origin: .zero, size: map.imageSize), to: g.size)
            let k = max(g.size.width / max(1, src.width), g.size.height / max(1, src.height))
            let ox = (g.size.width - src.width * k) / 2 - src.minX * k
            let oy = (g.size.height - src.height * k) / 2 - src.minY * k
            ZStack(alignment: .topLeading) {
                Image(uiImage: image).resizable()
                    .frame(width: map.imageSize.width * k, height: map.imageSize.height * k)
                    .offset(x: ox, y: oy)
                    .frame(width: g.size.width, height: g.size.height, alignment: .topLeading)
                if let model {
                    Canvas { ctx, _ in
                        let p = { (q: CGPoint) in CGPoint(x: q.x * k + ox, y: q.y * k + oy) }
                        var path = Path()
                        for l in model.lines { path.move(to: p(l.0)); path.addLine(to: p(l.1)) }
                        ctx.stroke(path, with: .color(.white.opacity(0.42 * min(1, progress * 1.4))), lineWidth: 0.6)
                        let shown = Int(Double(model.dots.count) * progress)
                        for d in model.dots.prefix(shown) {
                            let c = p(d)
                            ctx.fill(Path(ellipseIn: CGRect(x: c.x - dotSize / 2, y: c.y - dotSize / 2, width: dotSize, height: dotSize)),
                                     with: .color(Color(hex: 0xE6F7A8)))
                        }
                    }
                    .frame(width: g.size.width, height: g.size.height)
                    .allowsHitTesting(false)
                }
            }
            .frame(width: g.size.width, height: g.size.height, alignment: .topLeading)
            .clipped()
        }
        .onAppear { if model == nil { model = MeshModel(map: map, regions: regions) } }
    }

    /// Grows the focus box to the view's shape so the close-up isn't squashed.
    private func fitted(_ r: CGRect, to s: CGSize) -> CGRect {
        guard s.width > 0, s.height > 0, r.width > 0, r.height > 0 else { return r }
        let want = s.width / s.height
        var out = r
        if r.width / r.height < want { out = r.insetBy(dx: -(r.height * want - r.width) / 2, dy: 0) }
        else { out = r.insetBy(dx: 0, dy: -(r.width / want - r.height) / 2) }
        return out
    }
}

/// Part names, the regions they use, and how much room to leave around them.
enum FacePart: String, CaseIterable, Identifiable {
    case brows, eyes, nose, lips, jawline
    var id: String { rawValue }
    var title: String { rawValue == "jawline" ? "Jawline" : rawValue.capitalized }
    var regions: Set<String> {
        switch self {
        case .brows: return ["leftBrow", "rightBrow"]
        case .eyes: return ["leftEye", "rightEye", "leftPupil", "rightPupil"]
        case .nose: return ["nose", "noseCrest", "median"]
        case .lips: return ["outerLips", "innerLips"]
        case .jawline: return ["contour", "outerLips"]
        }
    }
    func focus(_ m: FaceMapResult) -> CGRect? {
        let pts = regions.flatMap { m.region($0) }
        guard let x0 = pts.map(\.x).min(), let x1 = pts.map(\.x).max(), let y0 = pts.map(\.y).min(), let y1 = pts.map(\.y).max() else { return nil }
        let r = CGRect(x: x0, y: y0, width: max(1, x1 - x0), height: max(1, y1 - y0))
        switch self {
        case .jawline: return CGRect(x: r.minX, y: r.minY + r.height * 0.45, width: r.width, height: r.height * 0.62).insetBy(dx: -r.width * 0.08, dy: -r.height * 0.04)
        case .lips: return r.insetBy(dx: -r.width * 0.25, dy: -r.height * 0.6)
        default: return r.insetBy(dx: -r.width * 0.12, dy: -r.height * 0.7)
        }
    }
}

/// One measurement row: label, value, and an optional bar.
struct MeasureRow: View {
    let m: Measure
    var body: some View {
        HStack(spacing: 12) {
            Text(m.label).font(.system(size: 15)).foregroundStyle(Palette.text2)
            Spacer(minLength: 8)
            if let bar = m.bar {
                GeometryReader { g in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Palette.isLight ? Palette.card2 : Color.white.opacity(0.08))
                        Capsule().fill(Palette.teal).frame(width: g.size.width * max(0, min(1, bar)))
                    }
                }
                .frame(width: 70, height: 5)
            }
            Text(m.value).font(.system(size: 15, weight: .semibold)).foregroundStyle(Palette.text).monospacedDigit()
                .frame(minWidth: 56, alignment: .trailing)
        }
        .frame(height: 34)
    }
}

/// "Your face map": balance on the full face, proportions, and a close-up of each part.
/// Measurements show for adults only; under 18 sees the map and the tips.
struct FaceMapSection: View {
    @EnvironmentObject var app: AppState
    @ObservedObject var agent = FaceAgent.shared

    var body: some View {
        if let map = agent.map, map.faceCount == 1, map.landmarksOK, let img = agent.mappedImage {
            let adult = FaceAgent.isAdult(app)
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("Your face map").font(.system(size: 21, weight: .bold)).foregroundStyle(Palette.text)
                    Spacer()
                    Text("\(map.allPoints.count) points").font(.system(size: 15.5)).foregroundStyle(Palette.text3)
                }
                .padding(.top, 26)
                GlassCard {
                    VStack(alignment: .leading, spacing: 0) {
                        MeshPhoto(image: img, map: map, focus: map.faceRect.insetBy(dx: -map.faceRect.width * 0.12, dy: -map.faceRect.height * 0.12))
                            .frame(height: 300)
                        if adult {
                            VStack(spacing: 0) {
                                ForEach(map.balance) { MeasureRow(m: $0) }
                            }
                            .padding(.horizontal, 18).padding(.vertical, 10)
                        }
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                if adult {
                    GlassCard {
                        VStack(alignment: .leading, spacing: 0) {
                            Eyebrow(text: "Proportions").padding(.bottom, 6)
                            ForEach(map.proportions) { MeasureRow(m: $0) }
                        }
                        .padding(18)
                    }
                }
                ForEach(FacePart.allCases) { part in
                    if let f = part.focus(map) {
                        GlassCard {
                            VStack(alignment: .leading, spacing: 0) {
                                MeshPhoto(image: img, map: map, focus: f, regions: part.regions, dotSize: 4)
                                    .frame(height: 130)
                                    .overlay(alignment: .topLeading) {
                                        Text(part.title.uppercased()).font(.system(size: 12, weight: .heavy)).tracking(0.6).foregroundStyle(.white)
                                            .padding(.horizontal, 10).frame(height: 24).background(Capsule().fill(Color.black.opacity(0.5))).padding(10)
                                    }
                                if adult, let rows = map.parts[part.rawValue] {
                                    VStack(spacing: 0) { ForEach(rows) { MeasureRow(m: $0) } }
                                        .padding(.horizontal, 18).padding(.vertical, 8)
                                }
                            }
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    }
                }
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "info.circle").foregroundStyle(Palette.text3)
                    Text("Measured on your phone from this photo. Head angle and light change these numbers. They describe the photo, not a rating.")
                        .font(.system(size: 13.5)).foregroundStyle(Palette.text3)
                }
            }
        }
    }
}
