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

    /// Pass the original, unmodified UTF-8 bytes for an installed theme.
    public nonisolated func resolve(
        preferences: FerroThemePreferences, source: Data? = nil,
        system: FerroThemeSystem, contentRevision: UInt64 = 0
    ) throws -> FerroThemeSnapshot {
        try preferences.validateID()
        let bytes = source ?? Data()
        guard bytes.count <= Self.byteLimit,
              bytes.isEmpty == Self.builtInIDs.contains(preferences.theme) else {
            throw FerroThemeError.invalidTheme
        }
        let encoded = try JSONEncoder().encode(preferences)
        let result = try ThemeModule.project(
            preferences: encoded, source: bytes, system: system, revision: contentRevision
        )
        guard !result.isEmpty else { throw FerroThemeError.invalidTheme }
        guard let snapshot = try? JSONDecoder().decode(FerroThemeSnapshot.self, from: result),
              snapshot.schemaVersion == 1, snapshot.contractID == "@ferro/theme@2",
              snapshot.mode != .system, snapshot.revision == preferences.revision,
              snapshot.contentRevision == contentRevision else { throw FerroThemeError.invalidSnapshot }
        return snapshot
    }
}

private enum ThemeModule {
    // JSValue retains its JSContext. Keep both behind the same lock and never let
    // either escape. Only the compiled module is reused, never the guest instance.
    private static let module = OSAllocatedUnfairLock<JSValue?>(uncheckedState: nil)

    static func project(
        preferences: Data, source: Data, system: FerroThemeSystem, revision: UInt64
    ) throws -> Data {
        try module.withLock { cached in
            if cached == nil { cached = try compile() }
            guard let call = cached, let context = call.context else { throw FerroThemeError.engineUnavailable }
            defer { context.exception = nil }
            // String -> BigInt avoids an intermediate IEEE double. No JSON crosses
            // the JS object bridge except as arrays of individual UTF-8 bytes.
            let result = call.call(withArguments: [
                Array(preferences), Array(source), system.isDark, system.highContrast,
                system.reducedMotion, String(revision)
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

    // wasm32 string ABI: a 24-byte result slot followed by the two input buffers.
    private static let bridge = """
    (bytes => {
        const module = new WebAssembly.Module(new Uint8Array(bytes));
        if (WebAssembly.Module.imports(module).length) throw Error("Unexpected imports");
        return (preferences, source, dark, contrast, reduced, revision) => {
            const api = new WebAssembly.Instance(module).exports;
            const memory = api.memory;
            const size = 24 + preferences.length + source.length;
            const out = memory.grow(Math.ceil(size / 65536)) * 65536;
            const p = out + 24, q = p + preferences.length;
            const a = BigInt(preferences.length), b = BigInt(source.length);
            new Uint8Array(memory.buffer, p, preferences.length).set(preferences);
            new Uint8Array(memory.buffer, q, source.length).set(source);
            api.resolve_theme_snapshot_json(out, p, a, a, q, b, b,
                Number(dark), Number(contrast), Number(reduced), BigInt(revision));
            if (api.ferro_wasm_is_trapped() !== 0) throw Error("Theme engine trapped");
            const view = new DataView(memory.buffer, out, 24);
            const length = view.getBigUint64(8, true);
            if (length === 0n) return [];
            if (length >= 16384n) throw Error("Oversize snapshot");
            return Array.from(new Uint8Array(memory.buffer, view.getUint32(0, true), Number(length)));
        };
    })
    """
}
