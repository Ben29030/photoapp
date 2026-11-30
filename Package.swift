// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "NaturalCameraCore",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
    ],
    products: [
        .library(
            name: "NaturalCameraCore",
            targets: ["NaturalCameraCore"]
        ),
        .executable(
            name: "natural-render",
            targets: ["NaturalRenderCLI"]
        ),
    ],
    targets: [
        .target(
            name: "NaturalCameraCore"
        ),
        .executableTarget(
            name: "NaturalRenderCLI",
            dependencies: ["NaturalCameraCore"]
        ),
        .testTarget(
            name: "NaturalCameraCoreTests",
            dependencies: ["NaturalCameraCore"]
        ),
    ]
)
