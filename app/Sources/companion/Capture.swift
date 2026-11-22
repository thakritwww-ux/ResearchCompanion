// Safari capture through macOS Accessibility (Stage 1e, trimmed): the selection, its paragraph, the page title.
// shortcut: relies on undocumented WebKit text-marker names and two private HIServices functions (decisions 31, 36);
// a Safari or macOS update can break it. Re-run spikes/1e-fullpage `swift run fullpage --check` after updates.
import AppKit

struct Captured {
    var title = "", app = "Safari", selection = "", paragraph: String?
}
enum CaptureResult { case ok(Captured), failed(String) }

private func attr(_ el: AXUIElement, _ name: String) -> CFTypeRef? {
    var v: CFTypeRef?
    return AXUIElementCopyAttributeValue(el, name as CFString, &v) == .success ? v : nil
}
private func param(_ el: AXUIElement, _ name: String, _ arg: CFTypeRef) -> CFTypeRef? {
    var v: CFTypeRef?
    return AXUIElementCopyParameterizedAttributeValue(el, name as CFString, arg, &v) == .success ? v : nil
}
private func findWebArea(_ el: AXUIElement, _ depth: Int = 0) -> AXUIElement? {
    if attr(el, "AXRole") as? String == "AXWebArea" { return el }
    if depth > 14 { return nil }
    for c in attr(el, "AXChildren") as? [AXUIElement] ?? [] { if let w = findWebArea(c, depth + 1) { return w } }
    return nil
}
private typealias MarkerFn = @convention(c) (CFTypeRef) -> Unmanaged<CFTypeRef>?
private let startOfRange = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "AXTextMarkerRangeCopyStartMarker").map { unsafeBitCast($0, to: MarkerFn.self) }
private let endOfRange = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "AXTextMarkerRangeCopyEndMarker").map { unsafeBitCast($0, to: MarkerFn.self) }

// Must run BEFORE the panel is shown, while Safari still has the selection.
func captureSafari() -> CaptureResult {
    guard AXIsProcessTrusted() else {
        return .failed("No Accessibility permission. System Settings > Privacy & Security > Accessibility: enable the app that runs this program, then restart it.")
    }
    guard let front = NSWorkspace.shared.frontmostApplication, front.bundleIdentifier == "com.apple.Safari" else {
        return .failed("The front app is not Safari. Select text in Safari and press the shortcut again.")
    }
    let ax = AXUIElementCreateApplication(front.processIdentifier)
    guard let w = attr(ax, "AXFocusedWindow") ?? attr(ax, "AXMainWindow"), let web = findWebArea(w as! AXUIElement) else {
        return .failed("Could not reach the page in Safari's front window.")
    }
    guard let range = attr(web, "AXSelectedTextMarkerRange"),
          let sel = (param(web, "AXStringForTextMarkerRange", range) as? String)?.trimmingCharacters(in: .whitespacesAndNewlines), !sel.isEmpty else {
        return .failed("Could not read a selection. Select the text again and press the shortcut.")
    }
    var c = Captured(title: attr(w as! AXUIElement, "AXTitle") as? String ?? "", selection: sel)
    // The paragraph(s) around the selection: from the paragraph of its first character to the paragraph of its last.
    if let s = startOfRange?(range)?.takeRetainedValue(), let e = endOfRange?(range)?.takeRetainedValue(),
       let last = param(web, "AXPreviousTextMarkerForTextMarker", e),
       let p1 = param(web, "AXParagraphTextMarkerRangeForTextMarker", s), let p2 = param(web, "AXParagraphTextMarkerRangeForTextMarker", last),
       let ps = startOfRange?(p1)?.takeRetainedValue(), let pe = endOfRange?(p2)?.takeRetainedValue(),
       let pr = param(web, "AXTextMarkerRangeForTextMarkers", [ps, pe] as CFArray) {
        c.paragraph = (param(web, "AXStringForTextMarkerRange", pr) as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    return .ok(c)
}
