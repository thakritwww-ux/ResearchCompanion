// Spike 1d: does the frosted panel keep text at >= 4.5:1 over any page behind it?
// Throwaway code. Run from spikes/1d-look:
//   swift run look             manual try: Control+Option+Space toggles the panel over whatever is behind it
//   swift run look --light     same, light theme
//   swift run look --measure   unattended: three backdrops x two themes, screenshots, contrast numbers
import AppKit
import Carbon.HIToolbox

NSApplication.shared.setActivationPolicy(.accessory)
setvbuf(stdout, nil, _IOLBF, 0)  // show the startup message at once, also when piped

// MARK: colours (values from START-HERE.md section 4)

func hex(_ v: UInt32, alpha: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: CGFloat((v >> 16) & 255) / 255, green: CGFloat((v >> 8) & 255) / 255,
            blue: CGFloat(v & 255) / 255, alpha: alpha)
}

struct Theme {
    let name: String
    let appearance: NSAppearance.Name
    let tint: NSColor   // "Panel, frosted": rgba(...,0.90)
    let ink, muted, warning: NSColor
}
let dark = Theme(name: "dark", appearance: .darkAqua, tint: hex(0x17181B, alpha: 0.90),
                 ink: hex(0xECEDEF), muted: hex(0xA3A9B4), warning: hex(0xF2A65A))
let light = Theme(name: "light", appearance: .aqua, tint: hex(0xFFFFFF, alpha: 0.90),
                  ink: hex(0x1C1E21), muted: hex(0x5C6370), warning: hex(0xA44A00))

// MARK: panel

// --panel RRGGBB replaces the dark theme's tint colour (spec: 17181B) for the black-variants experiment.
let panelOverride: UInt32? = {
    let a = CommandLine.arguments
    if let i = a.firstIndex(of: "--panel"), i + 1 < a.count { return UInt32(a[i + 1], radix: 16) }
    return nil
}()

// --muted RRGGBB replaces the dark theme's muted text colour (spec: A3A9B4) for the lighter-text experiment.
let mutedOverride: NSColor? = {
    let a = CommandLine.arguments
    if let i = a.firstIndex(of: "--muted"), i + 1 < a.count, let v = UInt32(a[i + 1], radix: 16) { return hex(v) }
    return nil
}()

// --alpha 0.8 changes the tint strength (spec: 0.90). Output goes to out-80 etc. so the 90% evidence stays.
let tintAlpha: CGFloat = {
    let a = CommandLine.arguments
    if let i = a.firstIndex(of: "--alpha"), i + 1 < a.count, let v = Double(a[i + 1]), v > 0, v <= 1 { return CGFloat(v) }
    return 0.90
}()

func mutedFor(_ t: Theme) -> NSColor { t.name == "dark" ? (mutedOverride ?? t.muted) : t.muted }

struct Row { let label: NSTextField; let color: NSColor; let name: String }

let reduceTransparency = NSWorkspace.shared.accessibilityDisplayShouldReduceTransparency

/// Builds the panel with sample text. Rows sit at fixed distances from the top so a 360-high
/// measurement panel and the full-height manual panel show the same layout.
func makePanel(theme: Theme, frame: NSRect) -> (NSPanel, [Row]) {
    // Same window settings as spike 1a: appears without making this program the active app.
    let panel = NSPanel(contentRect: frame, styleMask: [.borderless, .nonactivatingPanel],
                        backing: .buffered, defer: false)
    panel.isFloatingPanel = true
    panel.level = .floating
    panel.hidesOnDeactivate = false
    panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
    panel.isOpaque = false
    panel.backgroundColor = .clear
    panel.hasShadow = true
    panel.appearance = NSAppearance(named: theme.appearance)

    let root = NSView(frame: NSRect(origin: .zero, size: frame.size))
    // shortcut: .hudWindow is the closest system blur to the spec's "blur 22 px, saturate 1.4"; not tuned.
    let blur = NSVisualEffectView(frame: root.bounds)
    blur.material = .hudWindow
    blur.blendingMode = .behindWindow
    blur.state = .active
    blur.autoresizingMask = [.width, .height]
    root.addSubview(blur)

    // The 90% tint from the style spec; fully opaque when macOS "Reduce Transparency" is on (approved rule).
    let tint = NSView(frame: root.bounds)
    tint.wantsLayer = true
    let base = (theme.name == "dark" ? panelOverride.map { hex($0) } : nil) ?? theme.tint
    tint.layer?.backgroundColor = base.withAlphaComponent(reduceTransparency ? 1 : tintAlpha).cgColor
    tint.autoresizingMask = [.width, .height]
    root.addSubview(tint)

    var rows: [Row] = []
    let specs: [(String, String, NSColor, CGFloat, CGFloat)] = [
        // name, text, colour, font size, distance of the row's top from the panel top
        ("ink", "Ink 13: the selected passage and titles", theme.ink, 13, 40),
        ("muted", "Muted 12: source name and notes", mutedFor(theme), 12, 90),
        ("warning", "Warning 12: file changed since read", theme.warning, 12, 140),
        ("ink", "Ink 13: lower in the panel", theme.ink, 13, 210),
        ("muted", "Muted 12: lower in the panel", mutedFor(theme), 12, 280),
    ]
    for (name, text, color, size, fromTop) in specs {
        let label = NSTextField(labelWithString: text)
        label.font = .systemFont(ofSize: size)  // shortcut: system font, Inter is not installed (Stage 2)
        label.textColor = color
        label.frame = NSRect(x: 14, y: frame.height - fromTop - 20, width: frame.width - 28, height: 20)
        root.addSubview(label)
        rows.append(Row(label: label, color: color, name: name))
    }
    panel.contentView = root
    return (panel, rows)
}

// MARK: contrast (WCAG 2.x relative luminance)

func luminance(_ c: NSColor) -> Double {
    let s = c.usingColorSpace(.sRGB) ?? c
    func lin(_ v: CGFloat) -> Double { let d = Double(v); return d <= 0.04045 ? d / 12.92 : pow((d + 0.055) / 1.055, 2.4) }
    return 0.2126 * lin(s.redComponent) + 0.7152 * lin(s.greenComponent) + 0.0722 * lin(s.blueComponent)
}
func contrast(_ a: NSColor, _ b: NSColor) -> Double {
    let (x, y) = (luminance(a), luminance(b))
    return (max(x, y) + 0.05) / (min(x, y) + 0.05)
}

// MARK: backdrops: stand-ins for the worst pages

enum Backdrop: String, CaseIterable { case white, dark, busy }

final class BackdropView: NSView {
    let kind: Backdrop
    init(frame: NSRect, kind: Backdrop) { self.kind = kind; super.init(frame: frame) }
    required init?(coder: NSCoder) { fatalError() }
    override func draw(_ dirtyRect: NSRect) {
        switch kind {
        case .white: NSColor(srgbRed: 1, green: 1, blue: 1, alpha: 1).setFill(); bounds.fill()
        case .dark: hex(0x0A0B0D).setFill(); bounds.fill()
        case .busy:
            // 5 px black/white checker (fine detail) with saturated bands across it: the hard case for blur and saturation.
            let n: CGFloat = 5
            for cx in 0..<Int(bounds.width / n) + 1 {
                for cy in 0..<Int(bounds.height / n) + 1 {
                    ((cx + cy) % 2 == 0 ? NSColor.white : NSColor.black).setFill()
                    NSRect(x: CGFloat(cx) * n, y: CGFloat(cy) * n, width: n, height: n).fill()
                }
            }
            let bands: [NSColor] = [.systemRed, .systemYellow, .systemBlue, .systemGreen]
            for (i, c) in bands.enumerated() {
                c.setFill()
                NSRect(x: 0, y: 40 + CGFloat(i) * 120, width: bounds.width, height: 30).fill()
            }
        }
    }
}

// MARK: measurement

let primaryHeight = NSScreen.screens[0].frame.height
func wait(_ s: TimeInterval) { RunLoop.current.run(until: Date(timeIntervalSinceNow: s)) }

/// Screenshots a region (AppKit coordinates, bottom-left origin) of the screen to a PNG file.
func capture(_ r: NSRect, to path: String) -> NSBitmapImageRep? {
    let p = Process()
    p.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
    p.arguments = ["-x", "-R", "\(Int(r.minX)),\(Int(primaryHeight - r.maxY)),\(Int(r.width)),\(Int(r.height))", path]
    do { try p.run() } catch { return nil }
    p.waitUntilExit()
    guard p.terminationStatus == 0, let data = FileManager.default.contents(atPath: path) else { return nil }
    return NSBitmapImageRep(data: data)
}

/// Lowest contrast between `text` and any pixel inside `rect` (panel coordinates) of the capture.
func worstContrast(img: NSBitmapImageRep, region: NSRect, panelFrame: NSRect, rect: NSRect, text: NSColor) -> (worst: Double, spread: Double) {
    let scale = CGFloat(img.pixelsWide) / region.width
    // rect (bottom-left origin, panel coords) -> pixels (top-left origin, region coords)
    let x0 = Int((panelFrame.minX - region.minX + rect.minX) * scale)
    let x1 = Int((panelFrame.minX - region.minX + rect.maxX) * scale)
    let yTop = Int((region.maxY - (panelFrame.minY + rect.maxY)) * scale)
    let yBot = Int((region.maxY - (panelFrame.minY + rect.minY)) * scale)
    var worst = Double.infinity, lo = Double.infinity, hi = 0.0
    for y in stride(from: max(yTop, 0), to: min(yBot, img.pixelsHigh), by: 2) {
        for x in stride(from: max(x0, 0), to: min(x1, img.pixelsWide), by: 2) {
            guard let px = img.colorAt(x: x, y: y) else { continue }
            worst = min(worst, contrast(text, px)); let l = luminance(px); lo = min(lo, l); hi = max(hi, l)
        }
    }
    return (worst, hi >= lo ? hi - lo : 0)
}

func runMeasurement() -> Int32 {
    let outDir = tintAlpha == 0.90 && mutedOverride == nil && panelOverride == nil ? "out" : "out-\(Int((tintAlpha * 100).rounded()))" + (mutedOverride == nil ? "" : "-muted") + (panelOverride == nil ? "" : "-panel" + String(panelOverride!, radix: 16))
    try? FileManager.default.createDirectory(atPath: outDir, withIntermediateDirectories: true)
    let screen = NSScreen.screens[0]
    // A small backdrop window in the middle of the screen: covers nothing of the user's apps beyond ~10 seconds.
    let region = NSRect(x: screen.frame.midX - 250, y: screen.frame.midY - 220, width: 500, height: 440)
    let panelFrame = NSRect(x: region.minX + 140, y: region.minY + 40, width: 340, height: 360)
    print("Tint strength \(tintAlpha); Reduce Transparency is \(reduceTransparency ? "ON (panel is solid)" : "off")")
    var failures = 0, rowsChecked = 0
    var needsPermission = false, contaminated = false

    for theme in [dark, light] {
        for kind in Backdrop.allCases {
            let back = NSWindow(contentRect: region, styleMask: [.borderless], backing: .buffered, defer: false)
            back.contentView = BackdropView(frame: NSRect(origin: .zero, size: region.size), kind: kind)
            back.level = .normal
            back.hasShadow = false
            back.orderFrontRegardless()
            let (panel, rows) = makePanel(theme: theme, frame: panelFrame)
            panel.orderFrontRegardless()
            wait(1.0)

            // Capture 1: text hidden, so the pixels are exactly what sits behind the text.
            rows.forEach { $0.label.isHidden = true }
            panel.contentView?.displayIfNeeded(); wait(0.5)
            let bgPath = "\(outDir)/\(theme.name)-\(kind.rawValue)-background.png"
            guard let bg = capture(region, to: bgPath) else { print("capture failed"); return 2 }

            // Sanity check: the corner outside the panel must show the backdrop, else the screenshot cannot see our windows.
            if kind != .busy, let corner = bg.colorAt(x: 4, y: 4) {
                let expected: NSColor = kind == .white ? .white : hex(0x0A0B0D)
                if abs(luminance(corner) - luminance(expected)) > 0.05 { needsPermission = true }
            }
            // Capture 2: text visible, kept as evidence for the user's eyes.
            rows.forEach { $0.label.isHidden = false }
            panel.contentView?.displayIfNeeded(); wait(0.5)
            _ = capture(region, to: "\(outDir)/\(theme.name)-\(kind.rawValue).png")

            for row in rows {
                // Whole line width, not just the glyphs: conservative.
                let r = worstContrast(img: bg, region: region, panelFrame: panelFrame, rect: row.label.frame, text: row.color)
                // Flat backdrops give an almost uniform background; a wide spread means something else (a dialog, a notification) was on screen.
                if kind != .busy && r.spread > 0.1 {
                    print("INVALID \(theme.name) over \(kind.rawValue) \(row.name): something else was on screen behind the text (see \(bgPath))")
                    contaminated = true; continue
                }
                let pass = r.worst >= 4.5
                if !pass { failures += 1 }
                rowsChecked += 1
                print(String(format: "%@ %-5@ over %-5@  %-7@ lowest %.2f:1  %@", pass ? "PASS" : "FAIL", theme.name, kind.rawValue, row.name, r.worst, pass ? "" : "(< 4.5)"))
            }
            panel.orderOut(nil); back.orderOut(nil)
        }
    }
    if needsPermission {
        print("\nThe screenshots do not show the spike's own windows: macOS Screen Recording permission is missing for the app running this command. These numbers are NOT valid.")
        return 3
    }
    if contaminated {
        print("\nSome screenshots contained something other than the spike's windows (for example a macOS permission dialog). Close it and run again. These numbers are NOT valid.")
        return 3
    }
    print("\n\(rowsChecked - failures) of \(rowsChecked) text rows reach 4.5:1. Screenshots: spikes/1d-look/\(outDir)/")
    return failures == 0 ? 0 : 1
}

// MARK: entry points

if CommandLine.arguments.contains("--measure") {
    NSApplication.shared.finishLaunching()
    exit(runMeasurement())
}

let theme = CommandLine.arguments.contains("--light") ? light : dark
var panel: NSPanel?
func toggle() {
    if let p = panel, p.isVisible { p.orderOut(nil); return }
    let screen = NSScreen.screens.first { NSMouseInRect(NSEvent.mouseLocation, $0.frame, false) } ?? NSScreen.main!
    let area = screen.visibleFrame
    panel = makePanel(theme: theme, frame: NSRect(x: area.maxX - 340, y: area.minY, width: 340, height: area.height)).0
    panel?.orderFrontRegardless()
}
var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
InstallEventHandler(GetApplicationEventTarget(), { _, _, _ in
    DispatchQueue.main.async { toggle() }
    return noErr
}, 1, &spec, nil, nil)
var hotKey: EventHotKeyRef?
let status = RegisterEventHotKey(UInt32(kVK_Space), UInt32(controlKey | optionKey),
                                 EventHotKeyID(signature: OSType(0x52434F4D), id: 1),
                                 GetApplicationEventTarget(), 0, &hotKey)
print(status == noErr ? "Shortcut ⌃⌥Space registered (\(theme.name) theme). Ctrl-C to quit." : "Shortcut NOT registered (status \(status)).")
if CommandLine.arguments.contains("--show") { toggle() }  // no shortcut needed: shows the panel now
NSApplication.shared.run()
