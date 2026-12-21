import Foundation

// Only used by the Simulator build in CI, where the app is built as a normal Xcode
// target instead of a Swift package, so resources live in the main bundle.
extension Bundle {
    static let module = Bundle.main
}
