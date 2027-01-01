# Use the Swift package

A separate package has SwiftUI views for showing an assistant’s conversation in a Mac app.

It doesn’t draw the [JSON output](outputs#swiftui) of Ferro UI.

## What is in it

- **FerroUIKit:** colours, a Markdown reader, and the types for messages and tools.
- **FerroUIAssistant:** views for a conversation, a message box, tool calls, approvals, sources and Markdown.

You need macOS 14 and Swift 6.

## Add it

The package is in a folder of the repository, so Swift can’t add it from the web address. Get a copy first, next to your app:

```sh
git clone --branch v0.7.2 --depth 1 https://github.com/Helms-AI/ferro-ui.git
```

Then use the folder in `Package.swift`:

```swift
// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Notes",
    platforms: [.macOS(.v14)],
    dependencies: [.package(path: "../ferro-ui/hosts/swift-ferro-ui")],
    targets: [
        .executableTarget(name: "Notes", dependencies: [
            .product(name: "FerroUIKit", package: "swift-ferro-ui"),
            .product(name: "FerroUIAssistant", package: "swift-ferro-ui"),
        ]),
    ]
)
```

## Show some Markdown

```swift
import FerroUIAssistant
import FerroUIKit
import SwiftUI

@main
struct NotesApp: App {
    var body: some Scene {
        WindowGroup {
            ScrollView {
                FerroMarkdownView(markdown: "# Rye\n\nBake for **40 minutes**.", tokens: .light)
                    .padding()
            }
        }
    }
}
```

`.light` and `.dark` are ready-made colours. They aren’t the same as the Ferro UI [themes](themes).
