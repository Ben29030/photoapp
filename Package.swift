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
    ],
    targets: [
        .target(
            name: "NaturalCameraCore"
        ),
        .testTarget(
            name: "NaturalCameraCoreTests",
            dependencies: ["NaturalCameraCore"]
        ),
    ]
)
