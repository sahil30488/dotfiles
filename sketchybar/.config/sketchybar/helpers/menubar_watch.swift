// Hides SketchyBar while the native macOS menu bar is showing, and shows it again once
// the menu bar has slid away. sketchybarrc compiles this into ~/.cache/sketchybar/.
//
// Why not track the pointer (like sketchybar-toggle)? Opening a menu moves the pointer
// down into the menu while the menu bar stays visible, so the two bars overlapped.
// Watching the menu bar's own window covers menus, popovers and the top-edge reveal.
//
// The signal: with auto-hide on, macOS puts the menu bar in a "Window Server" window on
// layer 24 (the main-menu level). It is on screen while shown or sliding, and gone when
// hidden. Reading window bounds needs no permissions.

import CoreGraphics
import Foundation

let mainMenuLayer = 24

func menuBarVisible() -> Bool {
    guard let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID)
        as? [[String: Any]] else { return false }
    for w in list {
        guard (w[kCGWindowLayer as String] as? Int) == mainMenuLayer,
              (w[kCGWindowOwnerName as String] as? String) == "Window Server",
              let b = w[kCGWindowBounds as String] as? [String: Double],
              let y = b["Y"], let h = b["Height"], h < 100 else { continue }
        if y > -h { return true }  // any part of the menu bar is on screen
    }
    return false
}

func setBarHidden(_ hidden: Bool) {
    let p = Process()
    p.executableURL = URL(fileURLWithPath: "/opt/homebrew/bin/sketchybar")
    p.arguments = ["--bar", "hidden=\(hidden ? "on" : "off")"]
    try? p.run()
    p.waitUntilExit()
}

var hidden: Bool? = nil  // unknown at start, so the first check always applies
while true {
    let visible = menuBarVisible()
    if visible != hidden {
        setBarHidden(visible)
        hidden = visible
    }
    usleep(100_000)  // 10 checks a second
}
