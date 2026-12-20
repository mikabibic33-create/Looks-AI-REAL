import SwiftUI
import AVFoundation
import UIKit

/// Live camera for the front photo, the Sunday photo and Snap a meal.
/// On the Simulator (no camera) `available` stays false and the screens show a sample photo.
final class Camera: NSObject, ObservableObject, AVCapturePhotoCaptureDelegate {
    let session = AVCaptureSession()
    private let output = AVCapturePhotoOutput()
    private let queue = DispatchQueue(label: "looksai.camera")
    private var configured = false
    @Published var denied = false
    @Published var available = false
    private var onPhoto: ((UIImage) -> Void)?

    func start(front: Bool) {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            configure(front: front)
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { ok in
                DispatchQueue.main.async {
                    if ok { self.configure(front: front) } else { self.denied = true }
                }
            }
        default:
            denied = true
        }
    }

    private func configure(front: Bool) {
        queue.async {
            if !self.configured {
                self.session.beginConfiguration()
                self.session.sessionPreset = .photo
                let pos: AVCaptureDevice.Position = front ? .front : .back
                if let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: pos),
                   let input = try? AVCaptureDeviceInput(device: device),
                   self.session.canAddInput(input) {
                    self.session.addInput(input)
                    if self.session.canAddOutput(self.output) { self.session.addOutput(self.output) }
                    self.configured = true
                }
                self.session.commitConfiguration()
            }
            if self.configured {
                self.session.startRunning()
                DispatchQueue.main.async { self.available = true }
            }
        }
    }

    func stop() {
        queue.async { if self.session.isRunning { self.session.stopRunning() } }
    }

    func shoot(_ done: @escaping (UIImage) -> Void) {
        guard available else { return }
        onPhoto = done
        output.capturePhoto(with: AVCapturePhotoSettings(), delegate: self)
    }

    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        guard let data = photo.fileDataRepresentation(), let img = UIImage(data: data) else { return }
        DispatchQueue.main.async { self.onPhoto?(img); self.onPhoto = nil }
    }
}

/// Shows the camera feed, filling its frame.
struct CameraPreview: UIViewRepresentable {
    let session: AVCaptureSession
    func makeUIView(context: Context) -> PreviewView {
        let v = PreviewView()
        v.videoLayer.session = session
        v.videoLayer.videoGravity = .resizeAspectFill
        return v
    }
    func updateUIView(_ uiView: PreviewView, context: Context) {}

    final class PreviewView: UIView {
        override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
        var videoLayer: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }
    }
}

/// Saves and loads the user's own photos in the app's Documents folder. Nothing leaves the phone.
enum PhotoStore {
    private static var dir: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    static func save(_ img: UIImage, key: String) {
        let small = img.resized(maxSide: 1400)
        if let d = small.jpegData(compressionQuality: 0.85) {
            try? d.write(to: dir.appendingPathComponent("front-\(key).jpg"))
        }
    }
    static func load(_ key: String) -> UIImage? {
        UIImage(contentsOfFile: dir.appendingPathComponent("front-\(key).jpg").path)
    }
    static func deleteAll() {
        let files = (try? FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil)) ?? []
        for f in files where f.lastPathComponent.hasPrefix("front-") { try? FileManager.default.removeItem(at: f) }
    }
}

extension UIImage {
    func resized(maxSide: CGFloat) -> UIImage {
        let s = max(size.width, size.height)
        guard s > maxSide else { return self }
        let k = maxSide / s
        let newSize = CGSize(width: size.width * k, height: size.height * k)
        return UIGraphicsImageRenderer(size: newSize).image { _ in draw(in: CGRect(origin: .zero, size: newSize)) }
    }

    /// Average brightness from 0 to 1, read from a tiny copy of the photo.
    var brightness: Double {
        let side: CGFloat = 24
        let small = UIGraphicsImageRenderer(size: CGSize(width: side, height: side)).image { _ in
            draw(in: CGRect(x: 0, y: 0, width: side, height: side))
        }
        guard let cg = small.cgImage, let data = cg.dataProvider?.data, let p = CFDataGetBytePtr(data) else { return 0.5 }
        let bpp = cg.bitsPerPixel / 8
        var total = 0.0
        var n = 0.0
        for y in 0..<cg.height {
            for x in 0..<cg.width {
                let i = y * cg.bytesPerRow + x * bpp
                total += 0.299 * Double(p[i]) + 0.587 * Double(p[i + 1]) + 0.114 * Double(p[i + 2])
                n += 1
            }
        }
        return n > 0 ? total / n / 255 : 0.5
    }
}
