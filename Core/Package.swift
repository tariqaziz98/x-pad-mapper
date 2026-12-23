// swift-tools-version:5.10
import PackageDescription

let package = Package(
    name: "PaddleCore",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "PaddleCore", targets: ["PaddleCore"]),
        .executable(name: "paddleprobe", targets: ["paddleprobe"]),
    ],
    targets: [
        .target(name: "PaddleCore", linkerSettings: [.linkedFramework("IOKit"), .linkedFramework("IOUSBHost")]),
        .executableTarget(name: "paddleprobe", dependencies: ["PaddleCore"]),
        .testTarget(name: "PaddleCoreTests", dependencies: ["PaddleCore"]),
    ]
)
