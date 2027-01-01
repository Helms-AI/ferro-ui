// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "swift-ferro-ui",
    platforms: [
        .macOS(.v14),
    ],
    products: [
        .library(name: "FerroUIKit", targets: ["FerroUIKit"]),
        .library(name: "FerroUIAssistant", targets: ["FerroUIAssistant"]),
        .library(name: "FerroUIWindow", targets: ["FerroUIWindow"]),
    ],
    targets: [
        .target(
            name: "FerroUIKit"
        ),
        .target(
            name: "FerroUIAssistant",
            dependencies: ["FerroUIKit"]
        ),
        .target(
            name: "FerroUIWindow"
        ),
        .testTarget(
            name: "FerroUIKitTests",
            dependencies: ["FerroUIKit"]
        ),
        .testTarget(
            name: "FerroUIAssistantTests",
            dependencies: ["FerroUIAssistant", "FerroUIKit"]
        ),
        .testTarget(
            name: "FerroUIWindowTests",
            dependencies: ["FerroUIWindow"]
        ),
    ]
)
