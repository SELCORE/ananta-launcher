// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "AnantaLauncher",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "AnantaLauncher", targets: ["AnantaLauncher"]),
        .executable(name: "anantactl", targets: ["anantactl"]),
    ],
    targets: [
        .target(name: "AnantaCore", swiftSettings: [.enableUpcomingFeature("BareSlashRegexLiterals")]),
        .executableTarget(name: "anantactl", dependencies: ["AnantaCore"]),
        .executableTarget(name: "AnantaLauncher", dependencies: ["AnantaCore"]),
        .testTarget(name: "AnantaCoreTests", dependencies: ["AnantaCore"]),
    ]
)
