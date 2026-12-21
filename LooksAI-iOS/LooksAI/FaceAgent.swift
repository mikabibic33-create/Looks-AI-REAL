import SwiftUI
import UIKit
import Security

// MARK: - Face agent: where it lives

/// Where the face agent server is. Fill these in after deploying the backend (see backend/README.md),
/// or set FACE_AGENT_URL and FACE_AGENT_TOKEN in the Xcode scheme, or pass
/// `-faceAgentURL <url> -faceAgentToken <token>` as launch arguments.
enum FaceAgentConfig {
    static let defaultURL = ""      // for example https://looks-ai-face-agent.<you>.workers.dev
    static let defaultToken = ""    // the APP_TOKEN you set on the server

    static var baseURL: String {
        ProcessInfo.processInfo.environment["FACE_AGENT_URL"] ?? UserDefaults.standard.string(forKey: "faceAgentURL") ?? defaultURL
    }
    static var token: String {
        ProcessInfo.processInfo.environment["FACE_AGENT_TOKEN"] ?? UserDefaults.standard.string(forKey: "faceAgentToken") ?? defaultToken
    }
    static var isSetUp: Bool { !baseURL.isEmpty && !token.isEmpty }
}

// MARK: - What the agent sends back

struct AgentChange: Codable, Hashable, Identifiable { var id: String; var label: String }
struct AgentTip: Codable, Hashable { var area: String; var seen: String; var step: String }
struct AgentSeen: Codable, Hashable {
    var hairNow: String?; var facialHair: String?; var brows: String?; var skin: [String]?; var lighting: String?; var angle: String?
}
private struct AgentReply: Decodable {
    struct Preview: Decodable { var image: String; var mime: String?; var model: String? }
    var ok: Bool
    var code: String?
    var message: String?
    var seen: AgentSeen?
    var tips: [AgentTip]?
    var preview: Preview?
    var changes: [AgentChange]?
}

/// The person's choices for the preview (Settings › Glow-up preview) and their upload consent.
struct AgentSettings: Codable {
    var consent: Bool? = nil        // nil until asked; true only after they tap "Make my preview"
    var tan = false
    var makeup = false
    var hairColour = false
    var cleanShave = false
    var installId = InstallId.value
    var used = false                // true once their one preview is made (or the server says it was)
}

/// A random id for this person's one preview, kept in the Keychain so it survives a reinstall.
/// Not a name or email; the server only stores a hash of it.
enum InstallId {
    private static let account = "looksai.face-agent.install-id"
    static var value: String {
        let q: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrAccount as String: account,
                                kSecReturnData as String: true, kSecMatchLimit as String: kSecMatchLimitOne]
        var out: AnyObject?
        if SecItemCopyMatching(q as CFDictionary, &out) == errSecSuccess, let d = out as? Data, let s = String(data: d, encoding: .utf8) {
            return s
        }
        let id = UUID().uuidString
        let add: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrAccount as String: account,
                                  kSecValueData as String: Data(id.utf8),
                                  kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly]
        SecItemAdd(add as CFDictionary, nil)
        return id
    }
}

/// Saved results: a JSON file and two pictures in Documents/face-agent. Never sent anywhere else.
private struct AgentSaved: Codable {
    var map: FaceMapResult?
    var seen: AgentSeen?
    var tips: [AgentTip] = []
    var changes: [AgentChange] = []
    var previewDate: String? = nil
    var photoKey: String? = nil
}

@MainActor
final class FaceAgent: ObservableObject {
    static let shared = FaceAgent()

    enum Phase: Equatable { case idle, mapping, mapped, uploading, done, failed(String), skipped(String) }

    @Published var phase: Phase = .idle
    @Published private(set) var map: FaceMapResult?
    @Published private(set) var mappedImage: UIImage?     // upright copy the map's points refer to
    @Published private(set) var before: UIImage?           // the square crop that was (or would be) sent
    @Published private(set) var preview: UIImage?
    @Published private(set) var changes: [AgentChange] = []
    @Published private(set) var tips: [AgentTip] = []
    @Published var settings: AgentSettings { didSet { saveSettings() } }

    private var saved = AgentSaved()
    private var task: Task<Void, Never>?

    private static var dir: URL {
        let d = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("face-agent", isDirectory: true)
        try? FileManager.default.createDirectory(at: d, withIntermediateDirectories: true)
        return d
    }
    private static func file(_ n: String) -> URL { dir.appendingPathComponent(n) }

    private init() {
        settings = (try? JSONDecoder().decode(AgentSettings.self, from: Data(contentsOf: Self.file("settings.json")))) ?? AgentSettings()
        if let s = try? JSONDecoder().decode(AgentSaved.self, from: Data(contentsOf: Self.file("results.json"))) {
            saved = s
            map = s.map
            changes = s.changes
            tips = s.tips
            before = UIImage(contentsOfFile: Self.file("before.jpg").path)
            preview = UIImage(contentsOfFile: Self.file("preview.jpg").path)
            mappedImage = UIImage(contentsOfFile: Self.file("mapped.jpg").path)
            if map != nil { phase = preview != nil ? .done : .mapped }
        }
    }

    private func saveSettings() {
        if let d = try? JSONEncoder().encode(settings) { try? d.write(to: Self.file("settings.json"), options: .completeFileProtection) }
    }
    private func saveResults() {
        saved.map = map; saved.changes = changes; saved.tips = tips
        if let d = try? JSONEncoder().encode(saved) { try? d.write(to: Self.file("results.json"), options: .completeFileProtection) }
    }

    // MARK: Who may use the preview

    static func age(_ app: AppState) -> Int { Calendar.current.component(.year, from: Date()) - app.s.birthYear }
    static func isAdult(_ app: AppState) -> Bool { age(app) >= 18 }
    /// Each person gets one preview, ever. It needs an adult, the server set up and one clear face.
    func canOfferPreview(_ app: AppState) -> Bool {
        Self.isAdult(app) && FaceAgentConfig.isSetUp && (map?.faceCount ?? 0) == 1 && preview == nil && !settings.used
    }
    var hasMap: Bool { map != nil && (map?.faceCount ?? 0) == 1 }

    // MARK: Step 1, on the phone: map the face (free)

    func scan(photo: UIImage, key: String) async {
        phase = .mapping
        let (result, upright) = await FaceMapper.analyse(photo)
        guard let result else { phase = .failed("We couldn't read this photo."); return }
        map = result
        mappedImage = upright
        // The one preview, once made, keeps the photo it was made from, so the slider still lines up.
        if result.faceCount == 1 && preview == nil {
            let crop = FaceMapper.squareCrop(upright, face: result.faceRect)
            before = crop
            try? crop.jpegData(compressionQuality: 0.82)?.write(to: Self.file("before.jpg"), options: .completeFileProtection)
            saved.photoKey = key
        }
        try? upright.jpegData(compressionQuality: 0.8)?.write(to: Self.file("mapped.jpg"), options: .completeFileProtection)
        saveResults()
        phase = result.faceCount == 1 ? .mapped : .failed(result.faceCount == 0 ? "We couldn't find a face. Face the camera in good light." : "Only one person should be in the photo.")
    }

    // MARK: Step 2, on the server: the glow-up preview (the only paid step)

    func startPreview(_ app: AppState) {
        guard task == nil else { return }
        guard preview == nil, !settings.used else { phase = .skipped("You've had your glow-up preview. Each person gets one."); return }
        guard Self.isAdult(app) else { phase = .skipped("The glow-up preview is for people 18 and over."); return }
        guard FaceAgentConfig.isSetUp else { phase = .skipped("The glow-up preview isn't switched on yet."); return }
        guard settings.consent == true else { phase = .skipped("Preview is off. You can turn it on in Settings."); return }
        guard let map, map.faceCount == 1, let before, let jpeg = before.jpegData(compressionQuality: 0.82) else {
            phase = .skipped("Take a clear front photo first."); return
        }
        phase = .uploading
        let body = requestBody(app: app, map: map, photo: jpeg)
        task = Task { [weak self] in
            let out = await Self.send(body)
            guard let self else { return }
            self.task = nil
            self.apply(out)
        }
    }

    private func requestBody(app: AppState, map: FaceMapResult, photo: Data) -> [String: Any] {
        let s = app.s
        return [
            "photo": photo.base64EncodedString(),
            "user": settings.installId,
            "preview": true,
            "device": ["faceCount": map.faceCount, "roll": map.roll, "yaw": map.yaw, "pitch": map.pitch,
                       "skin": map.skin, "brows": map.brows, "browsUneven": map.browsUneven],
            "profile": ["tipsFor": s.women ? "women" : "men", "age": Self.age(app), "hairType": s.hair,
                        "skinType": s.skin, "heightCm": s.heightCm, "weightKg": s.weightKg, "weeks": 8],
            "choices": ["tan": settings.tan, "makeup": s.women && settings.makeup, "hairColour": s.women && settings.hairColour,
                        "beard": settings.cleanShave ? "clean" : "shape"],
        ]
    }

    private enum Outcome { case ok(AgentReply, UIImage?), refused(String, String?), failed(String) }

    private static func send(_ body: [String: Any]) async -> Outcome {
        guard let url = URL(string: FaceAgentConfig.baseURL.trimmingCharacters(in: CharacterSet(charactersIn: "/")) + "/v1/glowup") else {
            return .failed("The preview server address isn't right.")
        }
        var req = URLRequest(url: url, timeoutInterval: 120)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue("Bearer \(FaceAgentConfig.token)", forHTTPHeaderField: "Authorization")
        req.httpBody = try? JSONSerialization.data(withJSONObject: body)
        do {
            let (data, _) = try await URLSession.shared.data(for: req)
            guard let reply = try? JSONDecoder().decode(AgentReply.self, from: data) else { return .failed("The preview couldn't be made right now. Try again later.") }
            guard reply.ok else { return .refused(reply.message ?? "The preview couldn't be made right now.", reply.code) }
            let img = reply.preview.flatMap { Data(base64Encoded: $0.image) }.flatMap(UIImage.init(data:))
            return .ok(reply, img)
        } catch {
            return .failed("You're offline or the preview server didn't answer. Try again later.")
        }
    }

    private func apply(_ out: Outcome) {
        switch out {
        case .ok(let reply, let img):
            tips = reply.tips ?? []
            saved.seen = reply.seen
            changes = reply.changes ?? []
            if let img {
                preview = img
                settings.used = true
                try? img.jpegData(compressionQuality: 0.9)?.write(to: Self.file("preview.jpg"), options: .completeFileProtection)
                saved.previewDate = AppState.dayKey()
                phase = .done
            } else {
                phase = .mapped
            }
            saveResults()
        case .refused(let m, let code):
            if code == "already_used" { settings.used = true }
            phase = .failed(m)
        case .failed(let m):
            phase = .failed(m)
        }
    }

    // MARK: Delete

    /// Deletes the face map, the crop and the preview from this phone. The server keeps nothing
    /// but a hashed id and a count, so the one preview stays used.
    func deleteAll() {
        task?.cancel(); task = nil
        try? FileManager.default.removeItem(at: Self.dir)
        var keep = AgentSettings(consent: nil, installId: settings.installId)
        keep.used = settings.used
        settings = keep
        saved = AgentSaved()
        map = nil; mappedImage = nil; before = nil; preview = nil; changes = []; tips = []
        phase = .idle
    }

    // MARK: Words for the screens

    /// Rows for "What to work on": the phone's findings first, then the photo check's tips.
    var workOn: [(icon: String, title: String, seen: String, step: String, quest: String?)] {
        var rows = (map?.findings ?? []).map { ($0.icon, $0.area, $0.seen, $0.step, $0.quest) }
        let have = Set(rows.map { $0.1.lowercased() })
        for t in tips where !have.contains(Self.areaTitle(t.area).lowercased()) {
            rows.append((Self.areaIcon(t.area), Self.areaTitle(t.area), t.seen, t.step, nil))
        }
        return rows
    }

    static func areaTitle(_ a: String) -> String {
        ["skin": "Skin", "under_eyes": "Under eyes", "brows": "Brows", "hair": "Hair", "facial_hair": "Beard",
         "lighting": "Light", "angle": "Angle", "grooming": "Grooming"][a] ?? a.capitalized
    }
    static func areaIcon(_ a: String) -> String {
        ["skin": "drop.fill", "under_eyes": "moon.zzz", "brows": "eye", "hair": "scissors", "facial_hair": "mustache",
         "lighting": "lightbulb", "angle": "level", "grooming": "sparkles"][a] ?? "sparkles"
    }
    static func changeIcon(_ id: String) -> String {
        if id.hasPrefix("hair") { return "scissors" }
        if id.hasPrefix("beard") { return "mustache" }
        if id.hasPrefix("brows") { return "eye" }
        if id.hasPrefix("skin") || id == "colour" || id == "tan" { return "drop" }
        if id == "under-eyes" { return "moon.zzz" }
        if id.hasPrefix("fitter") { return "figure.strengthtraining.traditional" }
        if id == "posture" { return "figure.stand" }
        if id == "makeup" { return "sparkles" }
        return "sparkles"
    }
}
