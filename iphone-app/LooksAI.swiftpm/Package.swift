// swift-tools-version: 5.9

// Open this folder in Xcode (or Swift Playgrounds on iPad/Mac) to run Looks AI.
import PackageDescription
import AppleProductTypes

let package = Package(
    name: "Looks AI",
    platforms: [
        .iOS("17.0")
    ],
    products: [
        .iOSApplication(
            name: "Looks AI",
            targets: ["AppModule"],
            bundleIdentifier: "com.looksai.app",
            teamIdentifier: "",
            displayVersion: "1.0",
            bundleVersion: "1",
            appIcon: .placeholder(icon: .sparkle),
            accentColor: .presetColor(.green),
            supportedDeviceFamilies: [
                .phone
            ],
            supportedInterfaceOrientations: [
                .portrait
            ],
            capabilities: [
                .camera(purposeString: "Looks AI uses the camera for your weekly front photo. Photos stay on this phone."),
                .photoLibrary(purposeString: "Pick a photo for your weekly check-in. Photos stay on this phone.")
            ]
        )
    ],
    targets: [
        .executableTarget(
            name: "AppModule",
            path: "Sources",
            resources: [
                .process("Resources")
            ]
        )
    ]
)
