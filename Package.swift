// swift-tools-version: 6.0
import PackageDescription

// SwiftPM resolves Git revisions from the repository root.
let package = Package(
    name: "ferro-ui",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "FerroUIThemeKit", targets: ["FerroUIThemeKit"]),
        .library(name: "FerroUIWindow", targets: ["FerroUIWindow"]),
    ],
    targets: [
        .target(
            name: "FerroUIThemeKit",
            path: "hosts/swift-ferro-ui/Sources/FerroUIThemeKit",
            resources: [.copy("Resources/theme.wasm")]
        ),
        .target(
            name: "FerroUIWindow",
            path: "hosts/swift-ferro-ui/Sources/FerroUIWindow"
        ),
        .testTarget(
            name: "FerroUIThemeKitTests",
            dependencies: ["FerroUIThemeKit"],
            path: "hosts/swift-ferro-ui/Tests/FerroUIThemeKitTests"
        ),
        .testTarget(
            name: "FerroUIWindowTests",
            dependencies: ["FerroUIWindow"],
            path: "hosts/swift-ferro-ui/Tests/FerroUIWindowTests"
        ),
    ]
)
