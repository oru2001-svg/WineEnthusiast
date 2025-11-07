// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "WineEnthusiast",
    defaultLocalization: "en",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "WineEnthusiastApp",
            targets: ["WineEnthusiastApp"]
        )
    ],
    dependencies: [],
    targets: [
        .target(
            name: "WineEnthusiastApp",
            path: "Sources/WineEnthusiastApp",
            resources: [
                .process("Resources")
            ]
        ),
        .testTarget(
            name: "WineEnthusiastAppTests",
            dependencies: ["WineEnthusiastApp"]
        )
    ]
)
