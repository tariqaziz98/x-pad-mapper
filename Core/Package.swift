// swift-tools-version:5.10
import PackageDescription

let package = Package(
    name: "PaddleCore",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "PaddleCore", targets: ["PaddleCore"]),
        .library(name: "LineArt", targets: ["LineArt"]),
        .executable(name: "paddleprobe", targets: ["paddleprobe"]),
    ],
    targets: [
        .target(name: "PaddleCore", linkerSettings: [.linkedFramework("IOKit"), .linkedFramework("IOUSBHost")]),
        .executableTarget(name: "paddleprobe", dependencies: ["PaddleCore"]),
        // Always at full speed: it draws the controller many times a second while it turns.
        .target(name: "LineArt", swiftSettings: [.unsafeFlags(["-O"])]),
        .testTarget(name: "LineArtTests", dependencies: ["LineArt"], resources: [.copy("expected.json")]),
        .testTarget(name: "PaddleCoreTests", dependencies: ["PaddleCore"]),
    ]
)
