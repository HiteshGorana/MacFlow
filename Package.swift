// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Flow",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "FlowApp", targets: ["FlowApp"]),
        .library(name: "FlowCore", targets: ["FlowCore"]),
        .library(name: "FlowUI", targets: ["FlowUI"]),
        .library(name: "FlowFeatures", targets: ["FlowFeatures"])
    ],
    targets: [
        .target(
            name: "FlowCore",
            path: "macos/Core"
        ),
        .target(
            name: "FlowUI",
            dependencies: ["FlowCore"],
            path: "macos/UI"
        ),
        .target(
            name: "FlowFeatures",
            dependencies: ["FlowCore", "FlowUI"],
            path: "macos/Features"
        ),
        .executableTarget(
            name: "FlowApp",
            dependencies: ["FlowCore", "FlowFeatures", "FlowUI"],
            path: "macos/App"
        ),
        .testTarget(
            name: "UnitTests",
            dependencies: ["FlowCore"],
            path: "tests/unit"
        ),
        .testTarget(
            name: "IntegrationTests",
            dependencies: ["FlowCore", "FlowFeatures"],
            path: "tests/integration"
        )
    ]
)
