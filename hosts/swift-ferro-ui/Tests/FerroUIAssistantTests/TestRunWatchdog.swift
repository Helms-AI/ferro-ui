import Darwin
import Foundation

/// Where the signal handler writes the main thread's stack. Allocated once, because a signal
/// handler must not allocate. Only that handler uses it, once, just before the run ends.
nonisolated(unsafe) private let watchdogStackFrames =
    UnsafeMutablePointer<UnsafeMutableRawPointer?>.allocate(capacity: 96)

/// Ends a CI test run that has stopped, and says why.
///
/// A test that drives a window can wait for an event that never comes. The run then produces
/// no output and holds its CI job until the job's own limit, hours later. The watchdog ends
/// the run when the main thread has not answered for a while, or when one test has run far
/// longer than any of them should. Before that it writes which tests were running and where
/// the main thread is.
///
/// It only watches on CI. On a developer's Mac a stopped run is seen at once, and a pause in a
/// debugger must not end it.
final class TestRunWatchdog: @unchecked Sendable {
    /// One test the watchdog knows is running.
    struct Watch: Hashable, Sendable {
        fileprivate let id = UUID()
    }

    private struct RunningTest {
        let name: String
        let began: Date
    }

    static let shared = TestRunWatchdog()

    /// How long the main thread may stay silent.
    private static let silenceLimit: TimeInterval = 60
    /// How long one test may run. The slowest takes a few seconds.
    private static let testLimit: TimeInterval = 180
    private static let exitCode: Int32 = 70

    private let isEnabled = ProcessInfo.processInfo.environment["CI"] != nil
    private let lock = NSLock()
    private var running: [Watch: RunningTest] = [:]
    private var lastHeartbeat = Date()
    private var mainThread: pthread_t?
    private var heartbeat: DispatchSourceTimer?

    private init() {}

    /// Starts watching a test. Call it on the main thread, and call `end` when the test is done.
    func begin(_ name: String) -> Watch {
        let watch = Watch()
        guard isEnabled else { return watch }
        lock.lock()
        running[watch] = RunningTest(name: name, began: Date())
        let isFirst = mainThread == nil
        if isFirst {
            mainThread = pthread_self()
            lastHeartbeat = Date()
        }
        lock.unlock()
        if isFirst {
            start()
        }
        return watch
    }

    func end(_ watch: Watch) {
        guard isEnabled else { return }
        lock.lock()
        running[watch] = nil
        lock.unlock()
    }

    private func start() {
        // The handler must find its buffer allocated.
        _ = watchdogStackFrames
        signal(SIGUSR1) { _ in
            let count = backtrace(watchdogStackFrames, 96)
            backtrace_symbols_fd(watchdogStackFrames, count, STDERR_FILENO)
        }

        // The main queue also runs while a control tracks the mouse, so silence means that
        // the main thread is truly stopped.
        let heartbeat = DispatchSource.makeTimerSource(queue: .main)
        heartbeat.schedule(deadline: .now(), repeating: 1)
        heartbeat.setEventHandler { [weak self] in
            guard let self else { return }
            self.lock.lock()
            self.lastHeartbeat = Date()
            self.lock.unlock()
        }
        heartbeat.resume()
        self.heartbeat = heartbeat

        let thread = Thread { [weak self] in
            while let self {
                Thread.sleep(forTimeInterval: 5)
                if let reason = self.reasonToEnd() {
                    self.endRun(because: reason)
                }
            }
        }
        thread.name = "TestRunWatchdog"
        thread.start()
    }

    private func reasonToEnd() -> String? {
        lock.lock()
        defer { lock.unlock() }
        guard !running.isEmpty else { return nil }
        let now = Date()
        let silence = now.timeIntervalSince(lastHeartbeat)
        if silence > Self.silenceLimit {
            return "the main thread has not answered for \(Int(silence)) s"
        }
        if let slowest = running.values.min(by: { $0.began < $1.began }),
           now.timeIntervalSince(slowest.began) > Self.testLimit {
            return "\"\(slowest.name)\" has run for \(Int(now.timeIntervalSince(slowest.began))) s"
        }
        return nil
    }

    private func endRun(because reason: String) -> Never {
        lock.lock()
        let names = running.values.sorted { $0.began < $1.began }.map { "  \($0.name)" }
        let mainThread = mainThread
        lock.unlock()

        let report = """

        TestRunWatchdog: ending the test run, because \(reason).
        Tests that were running:
        \(names.joined(separator: "\n"))
        The main thread is here:

        """
        FileHandle.standardError.write(Data(report.utf8))
        if let mainThread {
            pthread_kill(mainThread, SIGUSR1)
            Thread.sleep(forTimeInterval: 2)
        }
        // The output of the tests so far is still in this process. Without it the log is empty.
        fflush(nil)
        _exit(Self.exitCode)
    }
}
