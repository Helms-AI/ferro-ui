import Foundation
import JavaScriptCore
import os

/// Synchronous access to the bundled Ferro engine. No network or preference file access.
public struct FerroThemeResolver: FerroThemeResolving, Sendable {
    public static let shared = FerroThemeResolver()
    public static let builtInIDs = [
        "ferro", "ferro-light", "obsidian", "paper", "cobalt", "cobalt-light", "high-contrast"
    ]
    static let byteLimit = 262_144

    private init() {}

    public func fallback(system: FerroThemeSystem) throws -> FerroThemeSnapshot {
        try resolve(preferences: .init(), system: system)
    }

    /// Pass the original, unmodified UTF-8 bytes for an installed theme. This call knows nothing of a
    /// style file, so `snapshot.style` is `nil`.
    public nonisolated func resolve(
        preferences: FerroThemePreferences, source: Data? = nil,
        system: FerroThemeSystem, contentRevision: UInt64 = 0
    ) throws -> FerroThemeSnapshot {
        try resolve(
            preferences: preferences, source: source, style: FerroThemeStyleSource?.none,
            system: system, contentRevision: contentRevision
        )
    }

    /// Pass the original bytes of the theme and of the style file beside it, or `nil` without one.
    /// A bad style does not throw. The theme stays as it is, and `snapshot.style` says why.
    public nonisolated func resolve(
        preferences: FerroThemePreferences, source: Data?, style: Data?,
        system: FerroThemeSystem, contentRevision: UInt64 = 0
    ) throws -> FerroThemeSnapshot {
        try resolve(
            preferences: preferences, source: source, style: style.map(FerroThemeStyleSource.init) ?? FerroThemeStyleSource.missing,
            system: system, contentRevision: contentRevision
        )
    }

    nonisolated func resolve(
        preferences: FerroThemePreferences, source: Data?, style: FerroThemeStyleSource?,
        system: FerroThemeSystem, contentRevision: UInt64
    ) throws -> FerroThemeSnapshot {
        try preferences.validateID()
        let bytes = source ?? Data()
        guard bytes.count <= Self.byteLimit,
              bytes.isEmpty == Self.builtInIDs.contains(preferences.theme) else {
            throw FerroThemeError.invalidTheme
        }
        let request = ThemeModule.Request(
            preferences: try JSONEncoder().encode(preferences), source: bytes,
            system: system, revision: contentRevision
        )
        let result = try ThemeModule.theme(request)
        guard !result.isEmpty else { throw FerroThemeError.invalidTheme }
        guard let snapshot = try? JSONDecoder().decode(FerroThemeSnapshot.self, from: result),
              snapshot.schemaVersion == 1, snapshot.contractID == "@ferro/theme@2",
              snapshot.mode != .system, snapshot.revision == preferences.revision,
              snapshot.contentRevision == contentRevision else { throw FerroThemeError.invalidSnapshot }
        return snapshot.withStyle(style.flatMap { Self.resolve($0, for: request) })
    }

    /// The theme must survive whatever a style file holds, so this reports a failure and never throws.
    private static func resolve(_ style: FerroThemeStyleSource, for request: ThemeModule.Request) -> FerroThemeStyle? {
        func project(_ bytes: Data) -> FerroThemeStyle? {
            guard let result = try? ThemeModule.style(bytes, for: request) else { return nil }
            return try? JSONDecoder().decode(FerroThemeStyle.self, from: result)
        }
        let plain = project(Data())
        switch style {
        case .missing:
            return plain
        case .refused(let reason):
            return plain?.refused(reason)
        case .file(let bytes):
            guard let resolved = project(bytes) else {
                return plain?.refused("The theme engine could not read the style file")
            }
            guard resolved.status == .applied,
                  let file = try? JSONDecoder().decode(FerroThemeStyleFile.self, from: bytes) else { return resolved }
            var keys = file.keys(for: resolved.mode)
            // The engine moves the link color only when it cannot be read on a new overlay.
            if keys.contains(.overlayBg), resolved.tokens.link != plain?.tokens.link { keys.insert(.link) }
            return resolved.choosing(keys)
        }
    }
}

private enum ThemeModule {
    // JSValue retains its JSContext. Keep both behind the same lock and never let
    // either escape. Only the compiled module is reused, never the guest instance.
    private static let module = OSAllocatedUnfairLock<JSValue?>(uncheckedState: nil)

    struct Request {
        let preferences: Data
        let source: Data
        let system: FerroThemeSystem
        let revision: UInt64
    }

    static func theme(_ request: Request) throws -> Data {
        try call("theme", files: [request.preferences, request.source], request)
    }

    static func style(_ style: Data, for request: Request) throws -> Data {
        try call("style", files: [request.preferences, request.source, style], request)
    }

    private static func call(_ function: String, files: [Data], _ request: Request) throws -> Data {
        try module.withLock { cached in
            if cached == nil { cached = try compile() }
            guard let engine = cached, let context = engine.context else { throw FerroThemeError.engineUnavailable }
            defer { context.exception = nil }
            // String -> BigInt avoids an intermediate IEEE double. No JSON crosses
            // the JS object bridge except as arrays of individual UTF-8 bytes.
            let result = engine.invokeMethod(function, withArguments: [
                files.map(Array.init), request.system.isDark, request.system.highContrast,
                request.system.reducedMotion, String(request.revision)
            ])
            guard context.exception == nil, let bytes = result?.toArray() as? [UInt8] else {
                throw FerroThemeError.invalidSnapshot
            }
            return Data(bytes)
        }
    }

    private static func compile() throws -> JSValue {
        guard let url = Bundle.module.url(forResource: "theme", withExtension: "wasm"),
              let data = try? Data(contentsOf: url), let context = JSContext(),
              let factory = context.evaluateScript(bridge),
              let call = factory.call(withArguments: [Array(data)]),
              context.exception == nil, call.isObject else { throw FerroThemeError.engineUnavailable }
        return call
    }

    // wasm32 string ABI: a 24-byte result slot followed by the input files.
    private static let bridge = """
    (bytes => {
        const module = new WebAssembly.Module(new Uint8Array(bytes));
        if (WebAssembly.Module.imports(module).length) throw Error("Unexpected imports");
        const project = name => (files, dark, contrast, reduced, revision) => {
            const api = new WebAssembly.Instance(module).exports;
            const memory = api.memory;
            const size = files.reduce((total, file) => total + file.length, 24);
            const out = memory.grow(Math.ceil(size / 65536)) * 65536;
            let next = out + 24;
            const inputs = files.flatMap(file => {
                const start = next, length = BigInt(file.length);
                new Uint8Array(memory.buffer, start, file.length).set(file);
                next += file.length;
                return [start, length, length];
            });
            api[name](out, ...inputs, Number(dark), Number(contrast), Number(reduced), BigInt(revision));
            if (api.ferro_wasm_is_trapped() !== 0) throw Error("Theme engine trapped");
            const view = new DataView(memory.buffer, out, 24);
            const length = view.getBigUint64(8, true);
            if (length === 0n) return [];
            if (length >= 16384n) throw Error("Oversize snapshot");
            return Array.from(new Uint8Array(memory.buffer, view.getUint32(0, true), Number(length)));
        };
        return { theme: project("resolve_theme_snapshot_json"), style: project("resolve_theme_style_json") };
    })
    """
}
