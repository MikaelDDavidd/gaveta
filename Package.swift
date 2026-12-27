// swift-tools-version: 6.2
import PackageDescription

let core: [SwiftSetting] = [.treatAllWarnings(as: .error)]
let app: [SwiftSetting] = [.treatAllWarnings(as: .error), .defaultIsolation(MainActor.self)]

let package = Package(
    name: "Gaveta",
    platforms: [.macOS(.v26)],
    targets: [
        .target(name: "MenuBarBridge"),
        .target(name: "GavetaCore", swiftSettings: core),
        .executableTarget(name: "Gaveta", dependencies: ["GavetaCore", "MenuBarBridge"], swiftSettings: app),
        .testTarget(name: "GavetaCoreTests", dependencies: ["GavetaCore"], swiftSettings: core),
    ]
)
