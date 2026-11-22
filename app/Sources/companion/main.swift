// Stage 2: the real panel, no AI.
//   swift run companion --artboard main|details|hotbar|explain [--theme dark|light] [--snapshot out/x.png]
//   swift run companion --measure
import AppKit
import SwiftUI

func arg(_ name: String) -> String? { CommandLine.arguments.firstIndex(of: name).flatMap { $0 + 1 < CommandLine.arguments.count ? CommandLine.arguments[$0 + 1] : nil } }

// MARK: contrast (WCAG), computed from the token numbers, no screenshots
func lin(_ c: Double) -> Double { c <= 0.03928 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4) }
func lum(_ c: (Double, Double, Double)) -> Double { 0.2126 * lin(c.0) + 0.7152 * lin(c.1) + 0.0722 * lin(c.2) }
func over(_ top: Swatch, _ bottom: (Double, Double, Double)) -> (Double, Double, Double) {
    let r = top.rgb; let a = top.alpha
    return (r.0 * a + bottom.0 * (1 - a), r.1 * a + bottom.1 * (1 - a), r.2 * a + bottom.2 * (1 - a))
}
func ratio(_ a: (Double, Double, Double), _ b: (Double, Double, Double)) -> Double {
    let (x, y) = (lum(a), lum(b)); return (max(x, y) + 0.05) / (min(x, y) + 0.05)
}
func measure() -> Bool {
    var ok = true
    for dark in [true, false] {
        let t = Tokens(dark: dark)
        let panel = t.panel.rgb, soft = over(t.soft, panel), sel = t.selectionTint.rgb, page = t.page.rgb
        let rows: [(String, Swatch, (Double, Double, Double))] = [
            ("ink on panel", t.ink, panel), ("muted on panel", t.muted, panel), ("warning on panel", t.warning, panel),
            ("ink on soft block", t.ink, soft), ("muted on soft block", t.muted, soft),
            ("ink on selected passage", t.ink, sel), ("muted on selected passage", t.muted, sel),
            ("button text on button", t.onAccent, t.accentButton.rgb),
            ("body text on page", t.bodyOnPage, page), ("muted on page", t.muted, page),
        ]
        for (name, fg, bg) in rows {
            let r = ratio(fg.rgb, bg); let pass = r >= 4.5; ok = ok && pass
            print("\(pass ? "PASS" : "FAIL") \(dark ? "dark " : "light") \(name): \(String(format: "%.2f", r)):1")
        }
    }
    return ok
}

if CommandLine.arguments.contains("--measure") { exit(measure() ? 0 : 1) }

// MARK: window
let name = arg("--artboard") ?? "main"
let dark = (arg("--theme") ?? "dark") == "dark"
guard ["main", "details", "hotbar", "explain"].contains(name) else { print("unknown artboard \(name)"); exit(2) }
let app = NSApplication.shared
app.setActivationPolicy(.regular)
let window = NSWindow(contentRect: NSRect(x: 40, y: 40, width: 1440, height: 900), styleMask: [.borderless], backing: .buffered, defer: false)
window.title = "companion · \(name) · \(dark ? "dark" : "light")"
window.appearance = NSAppearance(named: dark ? .darkAqua : .aqua)
window.contentView = NSHostingView(rootView: Artboard(name: name, dark: dark))
window.isReleasedWhenClosed = false
window.makeKeyAndOrderFront(nil)
app.activate(ignoringOtherApps: true)

if let out = arg("--snapshot") {
    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
        p.arguments = ["-x", "-o", "-l\(window.windowNumber)", out]
        try? p.run(); p.waitUntilExit()
        print("snapshot: \(out) (screencapture exit \(p.terminationStatus))")
        exit(p.terminationStatus)
    }
}
app.run()
