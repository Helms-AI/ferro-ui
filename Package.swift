// swift-tools-version: 6.0
import PackageDescription

// SwiftPM resolves Git revisions from the repository root.
let package = Package(
    name: "ferro-ui",
    platforms: [.macOS(.v14)],
    products: [.library(name: "FerroUIThemeKit", targets: ["FerroUIThemeKit"])],
    targets: [
        .target(
            name: "FerroUIThemeKit",
            path: "hosts/swift-ferro-ui/Sources/FerroUIThemeKit",
            resources: [.copy("Resources/theme.wasm")]
        ),
        .testTarget(
            name: "FerroUIThemeKitTests",
            dependencies: ["FerroUIThemeKit"],
            path: "hosts/swift-ferro-ui/Tests/FerroUIThemeKitTests"
        ),
    ]
)
