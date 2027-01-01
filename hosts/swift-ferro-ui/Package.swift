// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "swift-ferro-ui",
    platforms: [
        .macOS(.v14),
    ],
    products: [
        .library(name: "FerroUIThemeKit", targets: ["FerroUIThemeKit"]),
        .library(name: "FerroUIKit", targets: ["FerroUIKit"]),
        .library(name: "FerroUIAssistant", targets: ["FerroUIAssistant"]),
    ],
    targets: [
        .target(
            name: "FerroUIThemeKit",
            resources: [.copy("Resources/theme.wasm")]
        ),
        .testTarget(name: "FerroUIThemeKitTests", dependencies: ["FerroUIThemeKit"]),
        .target(
            name: "FerroUIKit",
            dependencies: ["FerroUIThemeKit"]
        ),
        .target(
            name: "FerroUIAssistant",
            dependencies: ["FerroUIKit"]
        ),
        .testTarget(
            name: "FerroUIKitTests",
            dependencies: ["FerroUIKit", "FerroUIThemeKit"]
        ),
        .testTarget(
            name: "FerroUIAssistantTests",
            dependencies: ["FerroUIAssistant", "FerroUIKit"]
        ),
    ]
)
