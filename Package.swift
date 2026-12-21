// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "UnplugCue",
    defaultLocalization: "en",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "UnplugCue", targets: ["UnplugCue"])
    ],
    targets: [
        .executableTarget(
            name: "UnplugCue",
            path: "Sources/UnplugCue",
            resources: [.process("Localization")]
        ),
        .testTarget(name: "UnplugCueTests", dependencies: ["UnplugCue"])
    ]
)
