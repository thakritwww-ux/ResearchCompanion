// Spike 1b: can the macOS Accessibility route read Safari's selected text AND its surrounding paragraph?
// Throwaway code. Shortcut: Control + Option + Space. Run: swift run (from spikes/1b-capture).
// Panel code is copied from 1a (spikes stay independent); capture code is new.
import AppKit
import Carbon.HIToolbox

NSApplication.shared.setActivationPolicy(.accessory)

let panel = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 340, height: 100), styleMask: [.borderless, .nonactivatingPanel],
                    backing: .buffered, defer: false)
panel.isFloatingPanel = true
panel.level = .floating
panel.hidesOnDeactivate = false
panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
panel.backgroundColor = .windowBackgroundColor
panel.hasShadow = true

// Plain read-only text area for the result (no styling beyond readable text).
let scroll = NSScrollView(frame: NSRect(x: 0, y: 0, width: 340, height: 100))
let text = NSTextView()
text.isEditable = false
text.font = .systemFont(ofSize: 13)
text.textContainerInset = NSSize(width: 12, height: 12)
text.drawsBackground = false
text.textColor = .labelColor
// Without these the text view has zero width inside the scroll view and draws nothing.
text.frame = NSRect(x: 0, y: 0, width: 340, height: 0)
text.isVerticallyResizable = true
text.isHorizontallyResizable = false
text.autoresizingMask = .width
text.textContainer?.widthTracksTextView = true
scroll.documentView = text
scroll.drawsBackground = false
scroll.hasVerticalScroller = true
panel.contentView = scroll

// --- Accessibility helpers -------------------------------------------------------------------
let selfTest = CommandLine.arguments.contains("--selftest")
var trace = ""  // which Accessibility call failed, and with which error code

func attr(_ el: AXUIElement, _ name: String) -> CFTypeRef? {
    var v: CFTypeRef?
    let e = AXUIElementCopyAttributeValue(el, name as CFString, &v)
    if e != .success { trace += "\(name): error \(e.rawValue)\n" }
    return e == .success ? v : nil
}
func param(_ el: AXUIElement, _ name: String, _ arg: CFTypeRef) -> CFTypeRef? {
    var v: CFTypeRef?
    let e = AXUIElementCopyParameterizedAttributeValue(el, name as CFString, arg, &v)
    if e != .success { trace += "\(name): error \(e.rawValue)\n" }
    return e == .success ? v : nil
}

// Reads Safari's selection and paragraph; returns the text to show in the panel.
func capture() -> String {
    trace = ""
    guard AXIsProcessTrusted() else {
        return "NO ACCESSIBILITY PERMISSION.\nSystem Settings > Privacy & Security > Accessibility: enable the app that runs this program, then restart it."
    }
    let front = NSWorkspace.shared.frontmostApplication
    // --selftest may read Safari while it is in the background; the real shortcut requires Safari in front.
    guard let app = front?.bundleIdentifier == "com.apple.Safari" ? front
            : (selfTest ? NSRunningApplication.runningApplications(withBundleIdentifier: "com.apple.Safari").first : nil) else {
        return "Front app is not Safari: \(front?.localizedName ?? "none")"
    }
    let ax = AXUIElementCreateApplication(app.processIdentifier)
    guard let focused = attr(ax, kAXFocusedUIElementAttribute) else { return "Safari gave no focused element.\n" + trace }
    guard CFGetTypeID(focused) == AXUIElementGetTypeID() else { return "Safari's focused element was not an Accessibility element.\n" + trace }
    let el = focused as! AXUIElement
    var names: CFArray?
    AXUIElementCopyAttributeNames(el, &names)
    var pnames: CFArray?
    AXUIElementCopyParameterizedAttributeNames(el, &pnames)
    var out = "Focused element role: \(attr(el, kAXRoleAttribute) as? String ?? "?")\n\n"

    // WebKit's text-marker attributes (Safari's own web content API; names used by VoiceOver).
    // shortcut: undocumented attribute names, could change with a Safari update; upgrade = Safari extension.
    let range = attr(el, "AXSelectedTextMarkerRange")
    // Selection: the documented attribute if offered, else the text of the selected marker range.
    let selection = (attr(el, kAXSelectedTextAttribute) as? String)
        ?? range.flatMap { param(el, "AXStringForTextMarkerRange", $0) as? String }
    out += "SELECTION:\n\(selection.map { $0.isEmpty ? "(empty)" : $0 } ?? "(not available)")\n\n"

    // Paragraph: this Safari has no "start marker of range" call, so find the marker at the top-left of the
    // selection's on-screen bounds, then ask for that marker's paragraph.
    // shortcut: needs the selection start visible on screen; a selection scrolled out of view gives nothing.
    var paragraph: String?
    if let range, let b = param(el, "AXBoundsForTextMarkerRange", range) {
        var r = CGRect.zero
        if CFGetTypeID(b) == AXValueGetTypeID(), AXValueGetValue(b as! AXValue, .cgRect, &r) {
            var pt = CGPoint(x: r.minX + 2, y: r.minY + 4)
            if let pv = AXValueCreate(.cgPoint, &pt), let marker = param(el, "AXTextMarkerForPosition", pv),
               let pr = param(el, "AXParagraphTextMarkerRangeForTextMarker", marker) {
                paragraph = param(el, "AXStringForTextMarkerRange", pr) as? String
            }
        } else {
            trace += "AXBoundsForTextMarkerRange: value was not a rectangle\n"
        }
    }
    out += "PARAGRAPH:\n\(paragraph ?? "(not available)")\n"
    if selection == nil || paragraph == nil {
        out += "\nFailed calls:\n\(trace)\nParameterized attributes:\n\((pnames as? [String])?.joined(separator: ", ") ?? "none")"
    }
    return out
}

func toggle() {
    if panel.isVisible { panel.orderOut(nil); return }
    text.string = capture()  // read BEFORE showing, while Safari is still untouched
    let screen = NSScreen.screens.first { NSMouseInRect(NSEvent.mouseLocation, $0.frame, false) } ?? NSScreen.main!
    let area = screen.visibleFrame
    panel.setFrame(NSRect(x: area.maxX - 340, y: area.minY, width: 340, height: area.height), display: true)
    panel.orderFrontRegardless()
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
print(status == noErr ? "Shortcut ⌃⌥Space registered." : "Shortcut NOT registered (status \(status)).")

// Ask macOS to show its Accessibility prompt once if permission is missing (this is stop point S1).
let trusted = AXIsProcessTrustedWithOptions([kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary)
print(trusted ? "Accessibility: granted." : "Accessibility: NOT granted yet.")

// Self-check: `swift run capture --selftest` shows the panel, prints the text layout size, quits.
if selfTest {
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
        toggle()
        text.layoutManager?.ensureLayout(for: text.textContainer!)
        print("text frame:", text.frame, "laid-out height:", text.layoutManager!.usedRect(for: text.textContainer!).height)
        print(text.string)
    }
    DispatchQueue.main.asyncAfter(deadline: .now() + 2) { exit(0) }
}

NSApplication.shared.run()
