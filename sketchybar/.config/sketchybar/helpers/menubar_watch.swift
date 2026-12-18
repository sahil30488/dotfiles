// Hides SketchyBar while the native macOS menu bar is showing, and shows it again once
// the menu bar has slid away. sketchybarrc compiles this into ~/.cache/sketchybar/.
//
// Why not track the pointer (like sketchybar-toggle)? Opening a menu moves the pointer
// down into the menu while the menu bar stays visible, so the two bars overlapped.
// Following the menu bar itself covers menus, popovers and the top-edge reveal.
//
// How: the window server (SkyLight, a private framework) sends notification 1302 when the
// auto-hidden menu bar is revealed and 1301 once it has slid away. Measured on macOS 27.2;
// an open menu keeps the menu bar revealed, so no 1301 arrives until it closes.
// That makes this event-driven: no CPU use while nothing happens.
//
// At startup, after wake and after display changes, it also reads the menu bar's window
// directly. With auto-hide on, that is a "Window Server" window on layer 24 that is on
// screen only while shown.

import AppKit

let menuBarShown: UInt32 = 1302
let menuBarHidden: UInt32 = 1301

// MARK: - Talking to SketchyBar

enum SketchyBarCLI {
    // $SKETCHYBAR_BIN if set, else the first match on $PATH or in the usual install
    // folders (Homebrew on Apple silicon and Intel, Nix, MacPorts).
    static let path: String? = {
        let env = ProcessInfo.processInfo.environment
        if let custom = env["SKETCHYBAR_BIN"] {
            return FileManager.default.isExecutableFile(atPath: custom) ? custom : nil
        }
        let pathDirs = (env["PATH"] ?? "").split(separator: ":").map(String.init)
        let fallbacks = ["/opt/homebrew/bin", "/usr/local/bin", "/run/current-system/sw/bin", "/opt/local/bin"]
        return (pathDirs + fallbacks)
            .map { $0 + "/sketchybar" }
            .first { FileManager.default.isExecutableFile(atPath: $0) }
    }()

    // Runs sketchybar and returns its output, or nil if it could not be started.
    @discardableResult
    static func run(_ args: [String]) -> String? {
        guard let path else { return nil }
        let p = Process()
        p.executableURL = URL(fileURLWithPath: path)
        p.arguments = args
        // The CLI aborts without $USER, which a bare launchd environment may lack.
        var env = ProcessInfo.processInfo.environment
        if env["USER"] == nil { env["USER"] = NSUserName() }
        p.environment = env
        let out = Pipe()
        p.standardOutput = out
        p.standardError = FileHandle.nullDevice
        do { try p.run() } catch { return nil }
        let data = out.fileHandleForReading.readDataToEndOfFile()
        p.waitUntilExit()
        return String(data: data, encoding: .utf8)
    }

    // The CLI exits with 0 even when SketchyBar is not running, so read the state back.
    static func reportsHidden() -> Bool? {
        guard let json = run(["--query", "bar"])?.data(using: .utf8),
              let bar = try? JSONSerialization.jsonObject(with: json) as? [String: Any],
              let hidden = bar["hidden"] as? String else { return nil }
        return hidden == "on"
    }
}

// Sends hide/show commands. Every command runs on one serial queue, so commands reach
// SketchyBar one at a time and in the order they were requested. (Running them on the
// main thread is unsafe: waitUntilExit keeps the main run loop going, so a second
// notification could start a second command before the first one finished.)
//
// @unchecked Sendable: confirmedHidden is only read and written on `queue`.
final class BarVisibility: @unchecked Sendable {
    static let shared = BarVisibility()

    private let queue = DispatchQueue(label: "menubar_watch.commands")

    // What the bar was last confirmed to be. nil means unknown (at start, or after a
    // failed command), so the next request is always applied.
    private var confirmedHidden: Bool? = nil

    // Queues the change and returns at once; safe to call from any thread.
    func setHidden(_ hidden: Bool) {
        queue.async {
            guard hidden != self.confirmedHidden else { return }
            SketchyBarCLI.run(["--bar", "hidden=\(hidden ? "on" : "off")"])
            // Remember the new state only if SketchyBar really has it; otherwise stay
            // unknown so the next notification or resync tries again.
            self.confirmedHidden = (SketchyBarCLI.reportsHidden() == hidden) ? hidden : nil
            if self.confirmedHidden == nil {
                fputs("menubar_watch: could not set hidden=\(hidden) (is SketchyBar running?)\n", stderr)
            }
        }
    }

    // Shows the bar after any queued command has finished, and waits until it is done.
    func showNow() {
        queue.sync {
            SketchyBarCLI.run(["--bar", "hidden=off"])
            self.confirmedHidden = nil
        }
    }
}

// MARK: - Reading the menu bar

@Sendable func menuBarOnScreen() -> Bool {
    guard let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID)
        as? [[String: Any]] else { return false }
    return list.contains { w in
        guard (w[kCGWindowLayer as String] as? Int) == 24,
              (w[kCGWindowOwnerName as String] as? String) == "Window Server",
              let b = w[kCGWindowBounds as String] as? [String: Double],
              let y = b["Y"], let h = b["Height"], h < 100 else { return false }
        return y > -h  // any part of the menu bar is on screen
    }
}

@Sendable func resync() { BarVisibility.shared.setHidden(menuBarOnScreen()) }

// MARK: - Startup

guard SketchyBarCLI.path != nil else {
    fputs("menubar_watch: sketchybar not found on PATH; set SKETCHYBAR_BIN to its full path\n", stderr)
    exit(1)
}

// On quit (Ctrl+C, kill, logout), show the bar before exiting. Otherwise quitting while
// the menu bar is showing would leave SketchyBar hidden until it is reloaded.
var signalSources: [DispatchSourceSignal] = []
for sig in [SIGTERM, SIGINT, SIGHUP] {
    signal(sig, SIG_IGN)  // stop the default action, so the source below handles it
    let source = DispatchSource.makeSignalSource(signal: sig, queue: .main)
    source.setEventHandler {
        BarVisibility.shared.showNow()
        exit(0)
    }
    source.resume()
    signalSources.append(source)
}

// Load the private registration call at runtime, so a missing symbol fails visibly here
// instead of preventing the program from starting.
typealias NotifyProc = @convention(c) (UInt32, UnsafeMutableRawPointer?, Int, UnsafeMutableRawPointer?) -> Void
typealias RegisterFn = @convention(c) (NotifyProc, UInt32, UnsafeMutableRawPointer?) -> Int32
guard let skyLight = dlopen("/System/Library/PrivateFrameworks/SkyLight.framework/SkyLight", RTLD_NOW),
      let symbol = dlsym(skyLight, "SLSRegisterNotifyProc") else {
    fputs("menubar_watch: SLSRegisterNotifyProc not found\n", stderr)
    exit(1)
}
let register = unsafeBitCast(symbol, to: RegisterFn.self)

let onNotify: NotifyProc = { type, _, _, _ in
    BarVisibility.shared.setHidden(type == menuBarShown)
}
for type in [menuBarShown, menuBarHidden] where register(onNotify, type, nil) != 0 {
    fputs("menubar_watch: could not register for notification \(type)\n", stderr)
    exit(1)
}

resync()

// Safety net without polling: re-read the menu bar after waking from sleep or a display
// change, the moments a notification could be missed. A stress test of 176 notifications
// (reveals, quick edge touches, fast bursts, menus) missed none, so no timer is needed.
let workspaceCenter = NSWorkspace.shared.notificationCenter
workspaceCenter.addObserver(forName: NSWorkspace.didWakeNotification, object: nil, queue: .main) { _ in resync() }
workspaceCenter.addObserver(forName: NSWorkspace.screensDidWakeNotification, object: nil, queue: .main) { _ in resync() }
NotificationCenter.default.addObserver(forName: NSApplication.didChangeScreenParametersNotification, object: nil, queue: .main) { _ in resync() }

// The notifications are delivered through the app run loop, so run as a hidden app.
let app = NSApplication.shared
app.setActivationPolicy(.prohibited)
app.run()
