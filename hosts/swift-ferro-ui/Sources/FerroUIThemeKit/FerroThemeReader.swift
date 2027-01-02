import AppKit
import Combine
import CryptoKit

protocol FerroThemeResolving {
    @MainActor
    func resolve(
        preferences: FerroThemePreferences, source: Data?, style: FerroThemeStyleSource?,
        system: FerroThemeSystem, contentRevision: UInt64
    ) throws -> FerroThemeSnapshot
}

extension FerroThemeSystem {
    @MainActor public static var current: Self {
        let workspace = NSWorkspace.shared
        return .init(
            isDark: NSApplication.shared.effectiveAppearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua,
            highContrast: workspace.accessibilityDisplayShouldIncreaseContrast,
            reducedMotion: workspace.accessibilityDisplayShouldReduceMotion
        )
    }
}

/// Read-only. A bad update leaves the last good snapshot and both files intact.
@MainActor
public final class FerroThemeReader: ObservableObject {
    @Published public private(set) var snapshot: FerroThemeSnapshot
    @Published public private(set) var lastError: FerroThemeError?
    @Published public var override: FerroThemePreferences? {
        didSet { refresh() }
    }
    public let home: URL

    public static var defaultHome: URL {
        if let path = ProcessInfo.processInfo.environment["FERRO_THEME_HOME"], !path.isEmpty {
            return URL(filePath: path, directoryHint: .isDirectory)
        }
        return FileManager.default.homeDirectoryForCurrentUser.appending(path: ".config/ferro/ui/theme")
    }

    private struct Input: Equatable {
        let preferences: FerroThemePreferences
        let source: Data?
        let style: FerroThemeStyleSource
        let system: FerroThemeSystem

        // Independent of file timestamps, replacement strategy and preferences revision.
        var contentRevision: UInt64 {
            guard let source else { return 0 }
            var hash = SHA256()
            hash.update(data: source)
            // A theme without a style file keeps the revision it always had.
            if case .file(let bytes) = style { hash.update(data: Data(SHA256.hash(data: bytes))) }
            return hash.finalize().prefix(8).reduce(0) { ($0 << 8) | UInt64($1) }
        }
    }

    private let resolver: any FerroThemeResolving
    private let system: () -> FerroThemeSystem
    private var applied: Input
    private var sawPreferencesFile = false
    private var fileObservers = [AnyCancellable]()
    private var systemObservers = [AnyCancellable]()

    public convenience init(home: URL? = nil, override: FerroThemePreferences? = nil) throws {
        try self.init(home: home ?? Self.defaultHome, override: override,
                      resolver: FerroThemeResolver.shared, system: { .current })
    }

    init(
        home: URL, override: FerroThemePreferences? = nil, resolver: some FerroThemeResolving,
        system: @escaping () -> FerroThemeSystem
    ) throws {
        self.home = home
        self.override = override
        self.resolver = resolver
        self.system = system
        let initial = Input(preferences: .init(), source: nil, style: .missing, system: system())
        applied = initial
        snapshot = try resolver.resolve(preferences: initial.preferences, source: nil, style: .missing,
                                        system: initial.system, contentRevision: 0)
        observeSystem()
        refresh()
    }

    public func refresh() {
        fileObservers.removeAll()
        let current = system()
        do {
            let preferences = try override ?? readPreferences()
            try preferences.validateID()
            let source: Data?
            var style = FerroThemeStyleSource.missing
            if FerroThemeResolver.builtInIDs.contains(preferences.theme) {
                source = nil
            } else {
                let file = home.appending(path: "themes/\(preferences.theme).ferro-theme.json")
                observeFile(file)
                source = try read(file, error: .invalidTheme)
                style = readStyle(home.appending(path: "themes/\(preferences.theme).ferro-style.json"))
            }
            try apply(Input(preferences: preferences, source: source, style: style, system: current))
            if lastError != nil { lastError = nil }
        } catch {
            // A broken file must not block a change to Increase Contrast or Reduce Motion.
            if applied.system != current {
                try? apply(Input(preferences: applied.preferences, source: applied.source, style: applied.style, system: current))
            }
            let failure = error as? FerroThemeError ?? .invalidPreferences
            if lastError != failure { lastError = failure }
        }
    }

    private func apply(_ input: Input) throws {
        guard input != applied else { return }
        let result = try resolver.resolve(preferences: input.preferences, source: input.source, style: input.style,
                                          system: input.system, contentRevision: input.contentRevision)
        applied = input
        if snapshot != result { snapshot = result }
    }

    private func readPreferences() throws -> FerroThemePreferences {
        let file = home.appending(path: "appearance.json")
        observeFile(file)
        var info = stat()
        if lstat(file.path, &info) != 0, errno == ENOENT, !sawPreferencesFile { return .init() }
        sawPreferencesFile = true
        return try JSONDecoder().decode(FerroThemePreferences.self, from: read(file, error: .invalidPreferences))
    }

    /// A style file is optional, so a bad one gives a reason and no error.
    private func readStyle(_ file: URL) -> FerroThemeStyleSource {
        // The theme file already has its folder watched, which also covers this file's creation.
        _ = watch(file)
        var info = stat()
        if lstat(file.path, &info) != 0, errno == ENOENT { return .missing }
        guard info.st_mode & S_IFMT == S_IFREG else { return .refused("The style file is not a regular file") }
        guard info.st_size > 0, info.st_size <= FerroThemeResolver.byteLimit else {
            return .refused("The style file is empty or larger than \(FerroThemeResolver.byteLimit) bytes")
        }
        // The checks run again on the open file, which may have been replaced since.
        guard let bytes = try? read(file, error: .invalidTheme) else {
            return .refused("The style file cannot be read")
        }
        return .file(bytes)
    }

    private func read(_ url: URL, error: FerroThemeError) throws -> Data {
        let descriptor = open(url.path, O_RDONLY | O_NOFOLLOW | O_NONBLOCK | O_CLOEXEC)
        guard descriptor >= 0 else { throw error }
        let file = FileHandle(fileDescriptor: descriptor, closeOnDealloc: true)
        var info = stat()
        guard fstat(descriptor, &info) == 0, info.st_mode & S_IFMT == S_IFREG,
              let data = try? file.read(upToCount: FerroThemeResolver.byteLimit + 1),
              !data.isEmpty, data.count <= FerroThemeResolver.byteLimit else { throw error }
        return data
    }

    private func observeFile(_ file: URL) {
        // Watch the nearest existing directory for creation and atomic replacement,
        // plus the inode for in-place edits. Rebind both before every read.
        var directory = file.deletingLastPathComponent()
        while !watch(directory), directory.path != "/" {
            directory.deleteLastPathComponent()
        }
        _ = watch(file)
    }

    private func watch(_ url: URL) -> Bool {
        let descriptor = open(url.path, O_EVTONLY | O_NOFOLLOW | O_CLOEXEC)
        guard descriptor >= 0 else { return false }
        let events = DispatchSource.makeFileSystemObjectSource(
            fileDescriptor: descriptor, eventMask: [.write, .delete, .rename, .revoke, .attrib], queue: .main
        )
        events.setEventHandler { [weak self] in self?.refresh() }
        events.setCancelHandler { close(descriptor) }
        fileObservers.append(AnyCancellable { events.cancel() })
        events.resume()
        return true
    }

    private func observeSystem() {
        let workspace = NSWorkspace.shared.notificationCenter
        let appearance = NSApplication.shared.publisher(for: \.effectiveAppearance, options: [.new]).map { _ in () }
        let accessibility = workspace.publisher(for: NSWorkspace.accessibilityDisplayOptionsDidChangeNotification)
            .map { _ in () }
        let active = NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)
            .map { _ in () }
        Publishers.Merge3(appearance, accessibility, active)
            .sink { [weak self] in Task { @MainActor in self?.refresh() } }
            .store(in: &systemObservers)
    }
}
