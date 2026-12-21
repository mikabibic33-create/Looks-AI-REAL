import SwiftUI
import UIKit
import Vision

// MARK: - On-device face map (free: runs on the phone with Apple Vision, nothing uploaded)
//
// Finds the face, maps Vision's landmark dots, measures balance and proportions, reads light,
// skin and brows from the pixels, and crops a square around the face for the glow-up preview.
// No scores against other people, no attractiveness rating: measurements are shown as plain
// numbers about this photo, and photo angle changes them.

struct FaceRegion: Codable, Hashable {
    var name: String
    var points: [CGPoint]          // image pixels, top-left origin
}

struct Measure: Codable, Hashable, Identifiable {
    var id: String { label }
    var label: String
    var value: String
    var bar: Double? = nil          // 0...1 for a small bar, nil for none
}

struct FaceFinding: Codable, Hashable, Identifiable {
    var id: String { key }
    var key: String                 // redness, shine, dark_under_eyes, light_brows, too_dark, side_light, tilted, looking_down
    var area: String                // shown as the row title
    var seen: String
    var step: String
    var icon: String
    var quest: String?              // a quest id from Catalog.quests
}

struct FaceMapResult: Codable {
    var faceCount: Int
    var imageSize: CGSize
    var faceRect: CGRect            // image pixels, top-left origin
    var regions: [FaceRegion]
    var roll: Double
    var yaw: Double
    var pitch: Double
    var quality: Double?
    var balance: [Measure]          // symmetry card
    var proportions: [Measure]      // thirds, height / width, jaw / cheek
    var parts: [String: [Measure]]  // brows, eyes, nose, lips, jawline
    var findings: [FaceFinding]
    var brows: String               // full, medium, light_or_sparse
    var browsUneven: Bool
    var skin: [String]              // redness, shine, dark_under_eyes
    var debug: String? = nil        // screenshot runs only

    var allPoints: [CGPoint] { regions.flatMap(\.points) }
    func region(_ n: String) -> [CGPoint] { regions.first { $0.name == n }?.points ?? [] }
}

enum FaceMapError: Error { case noImage, noFace(Int) }

enum FaceMapper {
    /// Runs Vision on a photo. Returns nil only if the image can't be read.
    static func analyse(_ input: UIImage) async -> (FaceMapResult?, UIImage) {
        let img = input.uprightCopy(maxSide: 1600)
        guard let cg = img.cgImage else { return (nil, img) }
        return await Task.detached(priority: .userInitiated) {
            let size = CGSize(width: cg.width, height: cg.height)
            let landmarks = VNDetectFaceLandmarksRequest()
            let quality = VNDetectFaceCaptureQualityRequest()
            let handler = VNImageRequestHandler(cgImage: cg, orientation: .up)
            try? handler.perform([landmarks, quality])
            let faces = (landmarks.results ?? []).filter { $0.boundingBox.width > 0.08 }
            guard let face = faces.max(by: { $0.boundingBox.width < $1.boundingBox.width }), let lm = face.landmarks else {
                return (FaceMapResult.empty(count: faces.count, size: size), img)
            }
            let q = (quality.results ?? []).first.flatMap { $0.faceCaptureQuality }.map(Double.init)
            var modern: [String: [CGPoint]]? = nil
            if #available(iOS 18.0, *) { modern = await modernPoints(cg, size: size) }
            var result = build(face: face, lm: lm, size: size, count: faces.count, quality: q, cg: cg, modern: modern)
            if Shot.active {
                func mm(_ p: [CGPoint]) -> String {
                    let xs = p.map(\.x), ys = p.map(\.y)
                    return String(format: "x%.0f-%.0f y%.0f-%.0f", xs.min() ?? -1, xs.max() ?? -1, ys.min() ?? -1, ys.max() ?? -1)
                }
                let r2 = VNDetectFaceLandmarksRequest()
                r2.revision = VNDetectFaceLandmarksRequestRevision2
                let h2 = VNImageRequestHandler(cgImage: cg, orientation: .up)
                var rev2 = "rev2 err"
                if (try? h2.perform([r2])) != nil, let f2 = r2.results?.first, let c2 = f2.landmarks?.faceContour {
                    let n = c2.normalizedPoints
                    rev2 = String(format: "rev2 norm x%.2f-%.2f y%.2f-%.2f", n.map(\.x).min() ?? 0, n.map(\.x).max() ?? 0, n.map(\.y).min() ?? 0, n.map(\.y).max() ?? 0)
                }
                result.debug = "img \(Int(size.width))x\(Int(size.height)) rect \(mm([result.faceRect.origin, CGPoint(x: result.faceRect.maxX, y: result.faceRect.maxY)]))\nroll \(Int(result.roll)) yaw \(Int(result.yaw)) pitch \(Int(result.pitch))\nmodern contour \(mm(modern?["contour"] ?? [])) eyes \(mm((modern?["leftPupil"] ?? []) + (modern?["rightPupil"] ?? [])))\nused contour \(mm(result.region("contour"))) eyes \(mm(result.region("leftPupil") + result.region("rightPupil")))\n\(rev2)"
            }
            return (result, img)
        }.value
    }

    /// Turns Vision's normalised landmark points into image pixels (top-left origin).
    ///
    /// Vision documents the points as relative to the face box. On iOS 26 they can come back
    /// relative to a different, larger box (Apple developer forums thread 810143), which puts the
    /// dots in a small cluster. When the points span far less than the face box, they are
    /// stretched back over it using where landmarks normally sit inside the box.
    private struct PointMapper {
        let size: CGSize
        let bb: CGRect
        let fit: (x0: CGFloat, x1: CGFloat, y0: CGFloat, y1: CGFloat)?

        init(_ regions: [VNFaceLandmarkRegion2D?], size: CGSize, box: CGRect) {
            self.size = size
            bb = box
            let all = regions.compactMap { $0 }.flatMap { $0.normalizedPoints }
            let xs = all.map { CGFloat($0.x) }, ys = all.map { CGFloat($0.y) }
            if let x0 = xs.min(), let x1 = xs.max(), let y0 = ys.min(), let y1 = ys.max(), x1 - x0 < 0.7, x1 > x0, y1 > y0 {
                fit = (x0, x1, y0, y1)
            } else {
                fit = nil
            }
        }

        func map(_ r: VNFaceLandmarkRegion2D?) -> [CGPoint] {
            guard let r else { return [] }
            return r.normalizedPoints.map { p in
                var nx = CGFloat(p.x), ny = CGFloat(p.y)
                if let f = fit {
                    // Contour edges sit near 4% and 96% of the box width; chin near the bottom
                    // (2%) and the top of the brows near 80% of the box height.
                    nx = 0.04 + (nx - f.x0) / (f.x1 - f.x0) * 0.92
                    ny = 0.02 + (ny - f.y0) / (f.y1 - f.y0) * 0.78
                }
                let x = bb.minX + nx * bb.width
                let y = bb.minY + ny * bb.height
                return CGPoint(x: x * size.width, y: (1 - y) * size.height)
            }
        }
    }

    /// Landmark points from Vision's newer Swift API, which reads them straight into image
    /// coordinates. On iOS 26 this avoids the shifted points of the older API.
    @available(iOS 18.0, *)
    private static func modernPoints(_ cg: CGImage, size: CGSize) async -> [String: [CGPoint]]? {
        guard let faces = try? await DetectFaceLandmarksRequest().perform(on: cg),
              let face = faces.max(by: { $0.boundingBox.width < $1.boundingBox.width }),
              let lm = face.landmarks else { return nil }
        func p(_ r: FaceObservation.Landmarks2D.Region?) -> [CGPoint] {
            r?.pointsInImageCoordinates(size, origin: .upperLeft) ?? []
        }
        return ["contour": p(lm.faceContour), "leftBrow": p(lm.leftEyebrow), "rightBrow": p(lm.rightEyebrow),
                "leftEye": p(lm.leftEye), "rightEye": p(lm.rightEye), "nose": p(lm.nose), "noseCrest": p(lm.noseCrest),
                "median": p(lm.medianLine), "outerLips": p(lm.outerLips), "innerLips": p(lm.innerLips),
                "leftPupil": p(lm.leftPupil), "rightPupil": p(lm.rightPupil)]
    }

    /// True when most points sit inside the face box (grown a little), as real landmarks do.
    private static func plausible(_ pts: [CGPoint], in rect: CGRect) -> Bool {
        guard pts.count > 20 else { return false }
        let box = rect.insetBy(dx: -rect.width * 0.15, dy: -rect.height * 0.25)
        let inside = pts.filter { box.contains($0) }.count
        let xs = pts.map(\.x)
        let span = (xs.max() ?? 0) - (xs.min() ?? 0)
        return Double(inside) / Double(pts.count) > 0.85 && span > rect.width * 0.6
    }

    private static func build(face: VNFaceObservation, lm: VNFaceLandmarks2D, size: CGSize, count: Int, quality: Double?, cg: CGImage, modern: [String: [CGPoint]]?) -> FaceMapResult {
        let names: [(String, VNFaceLandmarkRegion2D?)] = [
            ("contour", lm.faceContour), ("leftBrow", lm.leftEyebrow), ("rightBrow", lm.rightEyebrow),
            ("leftEye", lm.leftEye), ("rightEye", lm.rightEye), ("nose", lm.nose), ("noseCrest", lm.noseCrest),
            ("median", lm.medianLine), ("outerLips", lm.outerLips), ("innerLips", lm.innerLips),
            ("leftPupil", lm.leftPupil), ("rightPupil", lm.rightPupil)]
        let bb = face.boundingBox
        let mapper = PointMapper(names.map { $0.1 }, size: size, box: bb)
        let rect = CGRect(x: bb.minX * size.width, y: (1 - bb.maxY) * size.height, width: bb.width * size.width, height: bb.height * size.height)
        var regions = names.map { FaceRegion(name: $0.0, points: mapper.map($0.1)) }.filter { !$0.points.isEmpty }
        if let modern {
            let fromModern = names.map { FaceRegion(name: $0.0, points: modern[$0.0] ?? []) }.filter { !$0.points.isEmpty }
            let modernOK = plausible(fromModern.flatMap(\.points), in: rect)
            if modernOK && !plausible(regions.flatMap(\.points), in: rect) || modernOK && mapper.fit != nil {
                regions = fromModern
            }
        }
        var r = FaceMapResult(faceCount: count, imageSize: size, faceRect: rect, regions: regions,
                              roll: deg(face.roll), yaw: deg(face.yaw), pitch: deg(face.pitch), quality: quality,
                              balance: [], proportions: [], parts: [:], findings: [], brows: "medium", browsUneven: false, skin: [])
        Geometry(r: r).fill(&r)
        Pixels(cg: cg, r: r).fill(&r)
        r.findings = findings(r)
        return r
    }

    private static func deg(_ n: NSNumber?) -> Double { (n?.doubleValue ?? 0) * 180 / .pi }

    /// Plain tips from what the phone measured, each linked to a quest where one fits.
    static func findings(_ r: FaceMapResult) -> [FaceFinding] {
        var out: [FaceFinding] = []
        let keys = Set(r.skin)
        if keys.contains("redness") {
            out.append(FaceFinding(key: "redness", area: "Skin", seen: "Some redness on the cheeks in this photo.", step: "Gentle cleanser and moisturiser morning and night, SPF by day.", icon: "drop.fill", quest: "skinam"))
        }
        if keys.contains("shine") {
            out.append(FaceFinding(key: "shine", area: "Shine", seen: "Shine on the forehead and nose.", step: "A light gel moisturiser and blotting in the afternoon.", icon: "sun.max", quest: "skinam"))
        }
        if keys.contains("dark_under_eyes") {
            out.append(FaceFinding(key: "dark_under_eyes", area: "Under eyes", seen: "Darker under the eyes than the cheeks.", step: "Phone down by 10:30 and 2 litres of water a day.", icon: "moon.zzz", quest: "scroll"))
        }
        if r.brows == "light_or_sparse" || r.browsUneven {
            out.append(FaceFinding(key: "brows", area: "Brows", seen: r.browsUneven ? "The two brows sit a little differently." : "Brows look light in this photo.", step: "Brush them up and trim strays once a week; a tinted brow gel adds depth.", icon: "eye", quest: nil))
        }
        let light = r.balance.first { $0.label == "Light" }
        if light?.value == "Too dark" {
            out.append(FaceFinding(key: "too_dark", area: "Light", seen: "The photo is dark, so details are hard to read.", step: "Face a window in daylight for your Sunday photo.", icon: "lightbulb", quest: nil))
        } else if light?.value == "From one side" {
            out.append(FaceFinding(key: "side_light", area: "Light", seen: "Light comes from one side.", step: "Face the window so both sides are lit evenly.", icon: "lightbulb", quest: nil))
        }
        if abs(r.roll) > 7 {
            out.append(FaceFinding(key: "tilted", area: "Angle", seen: "Your head is tilted in this photo.", step: "Hold the phone straight at eye level; it makes the balance numbers fairer.", icon: "level", quest: "standtall"))
        } else if r.pitch > 12 {
            out.append(FaceFinding(key: "looking_down", area: "Posture", seen: "Chin is dipped towards the phone.", step: "Lift the phone to eye level and stack your head over your shoulders.", icon: "figure.stand", quest: "neck"))
        }
        return out
    }

    /// A square crop around the face (head and shoulders), 1024 px, for the preview.
    static func squareCrop(_ img: UIImage, face: CGRect, side: CGFloat = 1024) -> UIImage {
        let s = img.size
        var edge = max(face.width, face.height) * 2.1
        edge = min(edge, min(s.width, s.height))
        var x = face.midX - edge / 2
        var y = face.midY - edge * 0.45
        x = min(max(0, x), s.width - edge)
        y = min(max(0, y), s.height - edge)
        let crop = CGRect(x: x, y: y, width: edge, height: edge)
        let out = CGSize(width: side, height: side)
        return UIGraphicsImageRenderer(size: out, format: .single).image { _ in
            img.draw(in: CGRect(x: -crop.minX * side / edge, y: -crop.minY * side / edge, width: s.width * side / edge, height: s.height * side / edge))
        }
    }
}

extension FaceMapResult {
    static func empty(count: Int, size: CGSize) -> FaceMapResult {
        FaceMapResult(faceCount: count, imageSize: size, faceRect: .zero, regions: [], roll: 0, yaw: 0, pitch: 0, quality: nil,
                      balance: [], proportions: [], parts: [:], findings: [], brows: "medium", browsUneven: false, skin: [])
    }
}

extension UIGraphicsImageRendererFormat {
    static var single: UIGraphicsImageRendererFormat {
        let f = UIGraphicsImageRendererFormat()
        f.scale = 1
        return f
    }
}

extension UIImage {
    /// Redrawn with its orientation applied, so pixels and Vision agree.
    func uprightCopy(maxSide: CGFloat) -> UIImage {
        let s = max(size.width, size.height)
        let k = s > maxSide ? maxSide / s : 1
        let ns = CGSize(width: (size.width * k).rounded(), height: (size.height * k).rounded())
        return UIGraphicsImageRenderer(size: ns, format: .single).image { _ in draw(in: CGRect(origin: .zero, size: ns)) }
    }

    func cropped(to r: CGRect) -> UIImage {
        let rr = r.intersection(CGRect(origin: .zero, size: size))
        guard !rr.isEmpty else { return self }
        return UIGraphicsImageRenderer(size: rr.size, format: .single).image { _ in
            draw(at: CGPoint(x: -rr.minX, y: -rr.minY))
        }
    }
}

// MARK: - Geometry (balance and proportions)

private struct Geometry {
    let r: FaceMapResult

    func fill(_ out: inout FaceMapResult) {
        let lp = centre(r.region("leftPupil")) ?? centre(r.region("leftEye"))
        let rp = centre(r.region("rightPupil")) ?? centre(r.region("rightEye"))
        guard let lp, let rp else { return }
        let ipd = max(1, dist(lp, rp))
        let mid = CGPoint(x: (lp.x + rp.x) / 2, y: (lp.y + rp.y) / 2)
        let contour = r.region("contour")
        let chin = contour.max { $0.y < $1.y } ?? CGPoint(x: mid.x, y: r.faceRect.maxY)
        let lips = r.region("outerLips")
        let nose = r.region("nose") + r.region("noseCrest")
        let noseBase = nose.max { $0.y < $1.y } ?? mid
        let noseTip = nose.isEmpty ? mid : CGPoint(x: nose.map(\.x).reduce(0, +) / CGFloat(nose.count), y: noseBase.y)
        let lb = r.region("leftBrow"), rb = r.region("rightBrow")
        let browY = (lb + rb).isEmpty ? r.faceRect.minY + r.faceRect.height * 0.3 : (lb + rb).map(\.y).reduce(0, +) / CGFloat((lb + rb).count)

        // Balance (left and right sides of this photo)
        let eyeLevel = match(abs(lp.y - rp.y), ipd)
        let lbY = avgY(lb), rbY = avgY(rb)
        let browLevel = (lb.isEmpty || rb.isEmpty) ? nil : match(abs(lbY - rbY), ipd)
        let corners = lips.isEmpty ? nil : (lips.min { $0.x < $1.x }!, lips.max { $0.x < $1.x }!)
        let mouthLevel = corners.map { match(abs($0.0.y - $0.1.y), ipd) }
        let centreLine = match(abs(noseTip.x - mid.x), ipd)
        var bal: [Measure] = []
        let all = [eyeLevel, browLevel, mouthLevel, centreLine].compactMap { $0 }
        bal.append(Measure(label: "Balance", value: pct(all.reduce(0, +) / Double(all.count)), bar: all.reduce(0, +) / Double(all.count) / 100))
        bal.append(Measure(label: "Eye level", value: pct(eyeLevel), bar: eyeLevel / 100))
        if let browLevel { bal.append(Measure(label: "Brow line", value: pct(browLevel), bar: browLevel / 100)) }
        if let mouthLevel { bal.append(Measure(label: "Mouth corners", value: pct(mouthLevel), bar: mouthLevel / 100)) }
        bal.append(Measure(label: "Centre line", value: pct(centreLine), bar: centreLine / 100))
        out.balance = bal

        // Proportions
        let top = r.faceRect.minY
        let upper = max(1, browY - top), middle = max(1, noseBase.y - browY), lower = max(1, chin.y - noseBase.y)
        let total = upper + middle + lower
        let cheekW = width(contour, at: lp.y + (noseBase.y - lp.y) * 0.5) ?? r.faceRect.width
        let jawW = width(contour, at: noseBase.y + (chin.y - noseBase.y) * 0.6) ?? cheekW * 0.85
        out.proportions = [
            Measure(label: "Thirds (top / middle / bottom)", value: "\(Int(upper / total * 100)) / \(Int(middle / total * 100)) / \(Int(lower / total * 100))"),
            Measure(label: "Height to width", value: String(format: "%.2f", (chin.y - top) / max(1, cheekW))),
            Measure(label: "Jaw to cheek width", value: String(format: "%.2f", jawW / max(1, cheekW))),
        ]

        // Parts
        var parts: [String: [Measure]] = [:]
        if !lb.isEmpty, !rb.isEmpty {
            let lbW = spanX(lb), rbW = spanX(rb)
            let innerL = lb.max { $0.x < $1.x }!, innerR = rb.min { $0.x < $1.x }!
            let gap = abs(innerR.x - innerL.x)
            let tilt = (angle(lb, towardCentre: mid.x) + angle(rb, towardCentre: mid.x)) / 2
            parts["brows"] = [
                Measure(label: "Width balance", value: pct(match(abs(lbW - rbW), max(lbW, rbW) * 2)), bar: match(abs(lbW - rbW), max(lbW, rbW) * 2) / 100),
                Measure(label: "Brow spacing", value: String(format: "%.2f × eye width", gap / max(1, spanX(r.region("leftEye"))))),
                Measure(label: "Tilt", value: String(format: "%+.0f°", tilt)),
            ]
            out.browsUneven = (browLevel ?? 100) < 94 || abs(lbW - rbW) / max(lbW, rbW) > 0.18
        }
        let le = r.region("leftEye"), re = r.region("rightEye")
        if !le.isEmpty, !re.isEmpty {
            let tilt = (angle(le, towardCentre: mid.x) + angle(re, towardCentre: mid.x)) / 2
            let lh = spanY(le), rh = spanY(re)
            parts["eyes"] = [
                Measure(label: "Eye tilt", value: String(format: "%+.1f°", tilt)),
                Measure(label: "Size match", value: pct(match(abs(spanX(le) - spanX(re)), max(spanX(le), spanX(re)) * 2))),
                Measure(label: "Openness match", value: pct(match(abs(lh - rh), max(lh, rh) * 2))),
            ]
        }
        if !nose.isEmpty {
            parts["nose"] = [
                Measure(label: "Tip centring", value: pct(centreLine), bar: centreLine / 100),
                Measure(label: "Width to mouth width", value: corners.map { String(format: "%.2f", spanX(nose) / max(1, abs($0.1.x - $0.0.x))) } ?? "–"),
                Measure(label: "Length share of face", value: "\(Int(middle / total * 100))%"),
            ]
        }
        let inner = r.region("innerLips")
        if !lips.isEmpty, let corners {
            let topOuter = lips.filter { abs($0.x - mid.x) < ipd * 0.2 }.min { $0.y < $1.y }
            let botOuter = lips.filter { abs($0.x - mid.x) < ipd * 0.2 }.max { $0.y < $1.y }
            let innerMid = inner.isEmpty ? nil : inner.map(\.y).reduce(0, +) / CGFloat(inner.count)
            var ratio = "–"
            if let t = topOuter, let b = botOuter, let m = innerMid, m - t.y > 1 { ratio = String(format: "%.2f", (b.y - m) / (m - t.y)) }
            parts["lips"] = [
                Measure(label: "Lower to upper lip", value: ratio),
                Measure(label: "Width to face width", value: String(format: "%.2f", abs(corners.1.x - corners.0.x) / max(1, cheekW))),
                Measure(label: "Corner balance", value: pct(mouthLevel ?? 100), bar: (mouthLevel ?? 100) / 100),
            ]
        }
        if contour.count > 4 {
            let leftHalf = contour.filter { $0.x < mid.x }, rightHalf = contour.filter { $0.x >= mid.x }
            let ld = leftHalf.map { mid.x - $0.x }.max() ?? 0, rd = rightHalf.map { $0.x - mid.x }.max() ?? 0
            parts["jawline"] = [
                Measure(label: "Jaw width to face width", value: String(format: "%.2f", jawW / max(1, cheekW))),
                Measure(label: "Chin share of lower third", value: "\(Int((chin.y - (lips.map(\.y).max() ?? noseBase.y)) / lower * 100))%"),
                Measure(label: "Jaw balance", value: pct(match(abs(ld - rd), max(ld, rd) * 2)), bar: match(abs(ld - rd), max(ld, rd) * 2) / 100),
            ]
        }
        out.parts = parts
    }

    private func centre(_ p: [CGPoint]) -> CGPoint? {
        guard !p.isEmpty else { return nil }
        return CGPoint(x: p.map(\.x).reduce(0, +) / CGFloat(p.count), y: p.map(\.y).reduce(0, +) / CGFloat(p.count))
    }
    private func avgY(_ p: [CGPoint]) -> CGFloat { p.isEmpty ? 0 : p.map(\.y).reduce(0, +) / CGFloat(p.count) }
    private func dist(_ a: CGPoint, _ b: CGPoint) -> CGFloat { hypot(a.x - b.x, a.y - b.y) }
    private func spanX(_ p: [CGPoint]) -> CGFloat { (p.map(\.x).max() ?? 0) - (p.map(\.x).min() ?? 0) }
    private func spanY(_ p: [CGPoint]) -> CGFloat { (p.map(\.y).max() ?? 0) - (p.map(\.y).min() ?? 0) }
    /// 100 when two sides match exactly, falling as the difference grows relative to `scale`.
    private func match(_ diff: CGFloat, _ scale: CGFloat) -> Double { max(0, min(100, 100 - Double(diff / max(1, scale)) * 100)) }
    private func pct(_ v: Double) -> String { String(format: "%.1f%%", v) }
    /// Angle in degrees from the inner end (nearer the centre) to the outer end; positive means the outer end is higher.
    private func angle(_ p: [CGPoint], towardCentre cx: CGFloat) -> Double {
        guard let inner = p.min(by: { abs($0.x - cx) < abs($1.x - cx) }), let outer = p.max(by: { abs($0.x - cx) < abs($1.x - cx) }) else { return 0 }
        let dx = abs(outer.x - inner.x), dy = inner.y - outer.y
        return Double(atan2(dy, max(1, dx))) * 180 / .pi
    }
    /// Width of the contour at a given height, from the outermost points near that height.
    private func width(_ c: [CGPoint], at y: CGFloat) -> CGFloat? {
        guard c.count > 3 else { return nil }
        let near = c.sorted { abs($0.y - y) < abs($1.y - y) }.prefix(6)
        guard let mn = near.map(\.x).min(), let mx = near.map(\.x).max(), mx - mn > 1 else { return nil }
        return mx - mn
    }
}

// MARK: - Pixels (light, skin, brows)

private struct Pixels {
    let cg: CGImage
    let r: FaceMapResult

    func fill(_ out: inout FaceMapResult) {
        let w = cg.width, h = cg.height
        guard w > 0, h > 0, let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4,
                                                space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        else { return }
        // Drawn without a flip, the buffer's first row is the top of the photo, like the landmark points.
        ctx.draw(cg, in: CGRect(x: 0, y: 0, width: w, height: h))
        guard let data = ctx.data else { return }
        let buf = data.bindMemory(to: UInt8.self, capacity: w * h * 4)

        func stats(_ rect: CGRect) -> (l: Double, a: Double, spec: Double)? {
            let rr = rect.integral.intersection(CGRect(x: 0, y: 0, width: w, height: h))
            guard rr.width > 2, rr.height > 2 else { return nil }
            var sumL = 0.0, sumA = 0.0, n = 0.0, spec = 0.0
            let step = max(1, Int(min(rr.width, rr.height) / 24))
            var y = Int(rr.minY)
            while y < Int(rr.maxY) {
                var x = Int(rr.minX)
                while x < Int(rr.maxX) {
                    let i = (y * w + x) * 4
                    let rgb = (Double(buf[i]) / 255, Double(buf[i + 1]) / 255, Double(buf[i + 2]) / 255)
                    let lab = Pixels.lab(rgb)
                    sumL += lab.0; sumA += lab.1; n += 1
                    let mx = max(rgb.0, rgb.1, rgb.2), mn = min(rgb.0, rgb.1, rgb.2)
                    if mx > 0.9 && (mx - mn) / max(mx, 0.01) < 0.12 { spec += 1 }
                    x += step
                }
                y += step
            }
            return n > 0 ? (sumL / n, sumA / n, spec / n) : nil
        }

        let le = r.region("leftEye"), re = r.region("rightEye")
        guard !le.isEmpty, !re.isEmpty else { return }
        func box(_ p: [CGPoint]) -> CGRect {
            let xs = p.map(\.x), ys = p.map(\.y)
            return CGRect(x: xs.min()!, y: ys.min()!, width: xs.max()! - xs.min()!, height: ys.max()! - ys.min()!)
        }
        let lbx = box(le), rbx = box(re)
        let ew = max(lbx.width, rbx.width)
        func under(_ b: CGRect) -> CGRect { CGRect(x: b.minX, y: b.maxY + ew * 0.12, width: b.width, height: ew * 0.28) }
        func cheek(_ b: CGRect) -> CGRect { CGRect(x: b.minX, y: b.maxY + ew * 0.65, width: b.width, height: ew * 0.45) }
        let face = stats(r.faceRect.insetBy(dx: r.faceRect.width * 0.2, dy: r.faceRect.height * 0.2))
        let lc = stats(cheek(lbx)), rc = stats(cheek(rbx))
        let lu = stats(under(lbx)), ru = stats(under(rbx))
        let lips = r.region("outerLips")
        let chinTop = (lips.map(\.y).max() ?? r.faceRect.maxY * 0.9) + ew * 0.15
        let chin = stats(CGRect(x: r.faceRect.midX - ew * 0.4, y: chinTop, width: ew * 0.8, height: ew * 0.35))
        let noseP = r.region("nose") + r.region("noseCrest")
        let nose = noseP.isEmpty ? nil : stats(box(noseP))
        let foreheadY = (r.region("leftBrow") + r.region("rightBrow")).map(\.y).min().map { $0 - ew * 0.75 }
        let forehead = foreheadY.flatMap { stats(CGRect(x: r.faceRect.midX - ew * 0.7, y: $0, width: ew * 1.4, height: ew * 0.45)) }

        var skin: [String] = []
        var light = "Even"
        if let f = face {
            if f.l < 28 { light = "Too dark" }
            else if let lc, let rc, min(lc.l, rc.l) / max(lc.l, rc.l, 1) < 0.72 { light = "From one side" }
            out.balance.append(Measure(label: "Light", value: light))
        }
        let cheeksOK = light == "Even"
        if cheeksOK, let lc, let rc, let chin {
            let cheekA = (lc.a + rc.a) / 2
            if cheekA - chin.a > 5 { skin.append("redness") }
        }
        if cheeksOK, let lc, let rc, let lu, let ru {
            let ratio = ((lu.l / max(lc.l, 1)) + (ru.l / max(rc.l, 1))) / 2
            if ratio < 0.87 { skin.append("dark_under_eyes") }
        }
        let shine = max(nose?.spec ?? 0, forehead?.spec ?? 0)
        if light != "Too dark" && shine > 0.06 { skin.append("shine") }
        out.skin = skin

        // Brows: how much darker the brow is than the skin just above it.
        let lb = r.region("leftBrow"), rb = r.region("rightBrow")
        if !lb.isEmpty, !rb.isEmpty, light != "Too dark" {
            var contrasts: [Double] = []
            for b in [box(lb), box(rb)] {
                let browBox = CGRect(x: b.minX + b.width * 0.15, y: b.minY, width: b.width * 0.7, height: max(3, b.height))
                let above = CGRect(x: browBox.minX, y: b.minY - ew * 0.35, width: browBox.width, height: ew * 0.2)
                if let s1 = stats(browBox), let s2 = stats(above), s2.l > 1 { contrasts.append(1 - s1.l / s2.l) }
            }
            if !contrasts.isEmpty {
                let c = contrasts.reduce(0, +) / Double(contrasts.count)
                out.brows = c < 0.14 ? "light_or_sparse" : (c > 0.3 ? "full" : "medium")
            }
        }
    }

    /// sRGB (0...1) to CIE L*a*b* (D65).
    static func lab(_ c: (Double, Double, Double)) -> (Double, Double, Double) {
        func lin(_ v: Double) -> Double { v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4) }
        let r = lin(c.0), g = lin(c.1), b = lin(c.2)
        let x = (0.4124 * r + 0.3576 * g + 0.1805 * b) / 0.95047
        let y = 0.2126 * r + 0.7152 * g + 0.0722 * b
        let z = (0.0193 * r + 0.1192 * g + 0.9505 * b) / 1.08883
        func f(_ t: Double) -> Double { t > 0.008856 ? pow(t, 1 / 3) : 7.787 * t + 16 / 116 }
        return (116 * f(y) - 16, 500 * (f(x) - f(y)), 200 * (f(y) - f(z)))
    }
}

// MARK: - Mesh (Delaunay triangles over the dots)

enum Mesh {
    /// Adds in-between dots so the mesh reads as a dense map, like a scanner.
    static func densify(_ regions: [FaceRegion], only names: Set<String>? = nil) -> [CGPoint] {
        var out: [CGPoint] = []
        for reg in regions where names == nil || names!.contains(reg.name) {
            let p = reg.points
            out.append(contentsOf: p)
            if p.count > 1 {
                for i in 0..<(p.count - 1) {
                    out.append(CGPoint(x: (p[i].x + p[i + 1].x) / 2, y: (p[i].y + p[i + 1].y) / 2))
                }
            }
            // A ring a little outside small regions (brows, eyes, nose, lips), so the mesh covers the skin around them.
            if p.count > 2, !["contour", "median"].contains(reg.name) {
                let cx = p.map(\.x).reduce(0, +) / CGFloat(p.count), cy = p.map(\.y).reduce(0, +) / CGFloat(p.count)
                for (i, q) in p.enumerated() where i % 2 == 0 {
                    out.append(CGPoint(x: cx + (q.x - cx) * 1.25, y: cy + (q.y - cy) * 1.45))
                }
            }
        }
        return out
    }

    /// Bowyer–Watson Delaunay triangulation. Fine for a few hundred dots.
    static func triangles(_ pts: [CGPoint]) -> [(CGPoint, CGPoint, CGPoint)] {
        guard pts.count >= 3 else { return [] }
        let xs = pts.map(\.x), ys = pts.map(\.y)
        let minX = xs.min()!, minY = ys.min()!, d = max(xs.max()! - minX, ys.max()! - minY) * 10 + 1
        let s0 = CGPoint(x: minX - d, y: minY - d), s1 = CGPoint(x: minX + 2 * d, y: minY - d), s2 = CGPoint(x: minX - d, y: minY + 2 * d)
        let all = pts + [s0, s1, s2]
        let n = pts.count
        var tris: [(Int, Int, Int)] = [(n, n + 1, n + 2)]
        for i in 0..<n {
            let p = all[i]
            var bad: [(Int, Int, Int)] = [], keep: [(Int, Int, Int)] = []
            for t in tris {
                if inCircle(p, all[t.0], all[t.1], all[t.2]) { bad.append(t) } else { keep.append(t) }
            }
            var edges: [(Int, Int)] = []
            for t in bad { edges += [(t.0, t.1), (t.1, t.2), (t.2, t.0)] }
            let boundary = edges.filter { e in edges.filter { ($0.0 == e.0 && $0.1 == e.1) || ($0.0 == e.1 && $0.1 == e.0) }.count == 1 }
            tris = keep + boundary.map { ($0.0, $0.1, i) }
        }
        return tris.filter { $0.0 < n && $0.1 < n && $0.2 < n }.compactMap { t in
            let a = all[t.0], b = all[t.1], c = all[t.2]
            let longest = max(hypot(a.x - b.x, a.y - b.y), hypot(b.x - c.x, b.y - c.y), hypot(c.x - a.x, c.y - a.y))
            return longest > 0 ? (a, b, c) : nil
        }
    }

    private static func inCircle(_ p: CGPoint, _ a: CGPoint, _ b: CGPoint, _ c: CGPoint) -> Bool {
        let ax = a.x - p.x, ay = a.y - p.y, bx = b.x - p.x, by = b.y - p.y, cx = c.x - p.x, cy = c.y - p.y
        let det = (ax * ax + ay * ay) * (bx * cy - cx * by) - (bx * bx + by * by) * (ax * cy - cx * ay) + (cx * cx + cy * cy) * (ax * by - bx * ay)
        let orient = (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x)
        return orient > 0 ? det > 0 : det < 0
    }
}
