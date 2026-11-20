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
func attr(_ el: AXUIElement, _ name: String) -> CFTypeRef? {
    var v: CFTypeRef?
    return AXUIElementCopyAttributeValue(el, name as CFString, &v) == .success ? v : nil
}
func param(_ el: AXUIElement, _ name: String, _ arg: CFTypeRef) -> CFTypeRef? {
    var v: CFTypeRef?
    return AXUIElementCopyParameterizedAttributeValue(el, name as CFString, arg, &v) == .success ? v : nil
}

// Reads Safari's selection and paragraph; returns the text to show in the panel.
func capture() -> String {
    guard AXIsProcessTrusted() else {
        return "NO ACCESSIBILITY PERMISSION.\nSystem Settings > Privacy & Security > Accessibility: enable the app that runs this program, then restart it."
    }
    guard let app = NSWorkspace.shared.frontmostApplication, app.bundleIdentifier == "com.apple.Safari" else {
        return "Front app is not Safari: \(NSWorkspace.shared.frontmostApplication?.localizedName ?? "none")"
    }
    let ax = AXUIElementCreateApplication(app.processIdentifier)
    guard let focused = attr(ax, kAXFocusedUIElementAttribute) else { return "Safari gave no focused element." }
    let el = focused as! AXUIElement
    var names: CFArray?
    AXUIElementCopyAttributeNames(el, &names)
    var out = "Focused element role: \(attr(el, kAXRoleAttribute) as? String ?? "?")\n\n"

    // Route 1: the documented attribute for selected text.
    let selection = attr(el, kAXSelectedTextAttribute) as? String
    out += "SELECTION (kAXSelectedTextAttribute):\n\(selection.map { $0.isEmpty ? "(empty)" : $0 } ?? "(not available)")\n\n"

    // Route 2: WebKit's text-marker attributes (Safari's own web content API; names used by VoiceOver).
    // shortcut: undocumented attribute names, could change with a Safari update; upgrade = Safari extension.
    var paragraph: String?
    if let range = attr(el, "AXSelectedTextMarkerRange"),
       let start = param(el, "AXStartTextMarkerForTextMarkerRange", range),
       let pr = param(el, "AXParagraphTextMarkerRangeForTextMarker", start) {
        paragraph = param(el, "AXStringForTextMarkerRange", pr) as? String
    }
    out += "PARAGRAPH (text markers):\n\(paragraph ?? "(not available)")\n"
    if selection == nil || paragraph == nil {
        out += "\nElement attributes (for diagnosis):\n\((names as? [String])?.joined(separator: ", ") ?? "none")"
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
if CommandLine.arguments.contains("--selftest") {
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
        toggle()
        text.layoutManager?.ensureLayout(for: text.textContainer!)
        print("text frame:", text.frame, "laid-out height:", text.layoutManager!.usedRect(for: text.textContainer!).height)
        print(text.string)
    }
    DispatchQueue.main.asyncAfter(deadline: .now() + 2) { exit(0) }
}

NSApplication.shared.run()
