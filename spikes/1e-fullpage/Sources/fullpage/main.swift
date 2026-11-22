// Spike 1e: can Safari's Accessibility reach the whole page, off-screen paragraphs, multi-paragraph selections
// and the page while focus is in the address bar? Throwaway code.
//   swift run fullpage --check   unattended check against testpage.html / expected.json (needs Safari "Allow JavaScript from Apple Events")
//   swift run fullpage           manual try: Control + Option + Space shows what was captured from the front Safari page
import AppKit
import Carbon.HIToolbox

// MARK: Accessibility helpers
func attr(_ el: AXUIElement, _ name: String) -> CFTypeRef? {
    var v: CFTypeRef?
    return AXUIElementCopyAttributeValue(el, name as CFString, &v) == .success ? v : nil
}
func param(_ el: AXUIElement, _ name: String, _ arg: CFTypeRef) -> CFTypeRef? {
    var v: CFTypeRef?
    return AXUIElementCopyParameterizedAttributeValue(el, name as CFString, arg, &v) == .success ? v : nil
}
func children(_ el: AXUIElement) -> [AXUIElement] { attr(el, "AXChildren") as? [AXUIElement] ?? [] }

// shortcut: AXTextMarkerRangeCopyStartMarker/EndMarker are private HIServices symbols (no header); a Safari or
// macOS update could remove them. Upgrade = Safari web extension.
typealias MarkerFn = @convention(c) (CFTypeRef) -> Unmanaged<CFTypeRef>?
let startOfRange = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "AXTextMarkerRangeCopyStartMarker").map { unsafeBitCast($0, to: MarkerFn.self) }
let endOfRange = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "AXTextMarkerRangeCopyEndMarker").map { unsafeBitCast($0, to: MarkerFn.self) }

func findWebArea(_ el: AXUIElement, _ depth: Int = 0) -> AXUIElement? {
    if attr(el, "AXRole") as? String == "AXWebArea" { return el }
    if depth > 14 { return nil }
    for c in children(el) { if let w = findWebArea(c, depth + 1) { return w } }
    return nil
}
func findRole(_ el: AXUIElement, _ role: String, _ depth: Int = 0) -> AXUIElement? {
    if attr(el, "AXRole") as? String == role { return el }
    if depth > 8 { return nil }
    for c in children(el) { if let w = findRole(c, role, depth + 1) { return w } }
    return nil
}

struct Capture {
    var focusRole = "?", webURL = "", selection: String?, paragraph: String?, page: String?, ms = 0
    var failures: [String] = []
}

// The whole capture: documented attributes where they exist, WebKit's text-marker names (used by VoiceOver) otherwise.
func capture() -> Capture {
    let t0 = Date()
    var c = captureInner()
    c.ms = Int(Date().timeIntervalSince(t0) * 1000)
    return c
}
func captureInner() -> Capture {
    var c = Capture()
    guard AXIsProcessTrusted() else { c.failures.append("no Accessibility permission"); return c }
    guard let app = NSRunningApplication.runningApplications(withBundleIdentifier: "com.apple.Safari").first else { c.failures.append("Safari not running"); return c }
    let ax = AXUIElementCreateApplication(app.processIdentifier)
    if let f = attr(ax, "AXFocusedUIElement") { c.focusRole = attr(f as! AXUIElement, "AXRole") as? String ?? "?" }
    // The web content is found from the window, not from the focused element, so focus in the address bar does not matter.
    guard let w = attr(ax, "AXFocusedWindow") ?? attr(ax, "AXMainWindow"), let web = findWebArea(w as! AXUIElement) else {
        c.failures.append("no web area in Safari's front window"); return c
    }
    c.webURL = attr(web, "AXURL").map { "\($0)" } ?? ""
    // shortcut: undocumented WebKit attribute names, could change with a Safari update; upgrade = Safari extension.
    let range = attr(web, "AXSelectedTextMarkerRange")
    c.selection = range.flatMap { param(web, "AXStringForTextMarkerRange", $0) as? String }
    if c.selection == nil { c.failures.append("no selection") }

    // Paragraph(s): the paragraph range around the selection's first character, up to the paragraph range around its
    // last character. (A "previous/next paragraph" step from the exact edge would overshoot by one paragraph.)
    if let range, let s = startOfRange?(range)?.takeRetainedValue(), let e = endOfRange?(range)?.takeRetainedValue(),
       let last = param(web, "AXPreviousTextMarkerForTextMarker", e),
       let p1 = param(web, "AXParagraphTextMarkerRangeForTextMarker", s),
       let p2 = param(web, "AXParagraphTextMarkerRangeForTextMarker", last),
       let ps = startOfRange?(p1)?.takeRetainedValue(), let pe = endOfRange?(p2)?.takeRetainedValue(),
       let pr = param(web, "AXTextMarkerRangeForTextMarkers", [ps, pe] as CFArray) {
        c.paragraph = param(web, "AXStringForTextMarkerRange", pr) as? String
    }
    if c.paragraph == nil { c.failures.append("no paragraph (private marker functions: \(startOfRange != nil))") }

    // Whole page: document start marker to document end marker.
    if let s = attr(web, "AXStartTextMarker"), let e = attr(web, "AXEndTextMarker"),
       let r = param(web, "AXTextMarkerRangeForTextMarkers", [s, e] as CFArray) {
        c.page = param(web, "AXStringForTextMarkerRange", r) as? String
    }
    if c.page == nil { c.failures.append("no page text") }
    return c
}

// MARK: Safari driving (check mode only)
@discardableResult func osa(_ script: String) -> String {
    let p = Process()
    p.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
    p.arguments = ["-e", script]
    let pipe = Pipe()
    p.standardOutput = pipe; p.standardError = pipe; p.standardInput = FileHandle.nullDevice
    try? p.run()
    // An unanswered macOS permission dialog would block forever, so give up after 30 s.
    DispatchQueue.global().asyncAfter(deadline: .now() + 30) { if p.isRunning { p.terminate() } }
    let d = pipe.fileHandleForReading.readDataToEndOfFile()
    return String(decoding: d, as: UTF8.self).trimmingCharacters(in: .whitespacesAndNewlines)
}
let pageDir = FileManager.default.currentDirectoryPath
let match = "1e-fullpage/testpage.html"
func js(_ code: String) -> String {
    osa("tell application \"Safari\" to do JavaScript \"\(code)\" in (first document whose URL ends with \"\(match)\")")
}
func openTestPage() -> Bool {
    osa("""
    tell application "Safari"
      repeat while (count of (documents whose URL ends with "\(match)")) > 0
        close (first document whose URL ends with "\(match)")
      end repeat
      make new document with properties {URL:"file://\(pageDir)/testpage.html"}
      activate
    end tell
    """)
    for _ in 0..<20 { if js("document.readyState") == "complete" { return true }; Thread.sleep(forTimeInterval: 0.5) }
    return false
}
// JavaScript snippets that set up each selection (single quotes only, so they sit inside the AppleScript string).
let helper = "function sel(id,ph){var p=document.getElementById(id),w=document.createTreeWalker(p,NodeFilter.SHOW_TEXT),n;while(n=w.nextNode()){var i=n.data.indexOf(ph);if(i>=0){var r=document.createRange();r.setStart(n,i);r.setEnd(n,i+ph.length);var s=getSelection();s.removeAllRanges();s.addRange(r);return p}}throw 'phrase not found'}"
func visible(_ idExpr: String) -> String { "var b=\(idExpr).getBoundingClientRect();return (b.bottom>0&&b.top<innerHeight)?'visible':'offscreen'" }

func norm(_ s: String?) -> String { (s ?? "").split(whereSeparator: { $0.isWhitespace }).joined(separator: " ") }

struct Result { var name: String; var ok: Bool; var why: String; var ms: Int; var raw: String }

func runCases(expected: [String: Any]) -> [Result] {
    var out: [Result] = []
    let cases = expected["cases"] as! [String: [String: Any]]
    func one(_ name: String, setup: String, wantVisible: Bool?, focusAddressBar: Bool = false, judge: (Capture) -> (Bool, String)) {
        guard openTestPage() else { out.append(Result(name: name, ok: false, why: "test page did not load", ms: 0, raw: "")); return }
        let vis = js("(function(){\(helper);\(setup)})()")
        osa("tell application \"Safari\" to activate")
        Thread.sleep(forTimeInterval: 0.6)
        // Every case states where focus is: the page, or (C6 only) the address bar.
        let app = AXUIElementCreateApplication(NSRunningApplication.runningApplications(withBundleIdentifier: "com.apple.Safari").first!.processIdentifier)
        if let w = attr(app, "AXFocusedWindow"), let target = focusAddressBar ? findRole(w as! AXUIElement, "AXTextField") : findWebArea(w as! AXUIElement) {
            AXUIElementSetAttributeValue(target, "AXFocused" as CFString, kCFBooleanTrue)
            Thread.sleep(forTimeInterval: 0.4)
        }
        if let want = wantVisible, (vis == "visible") != want {
            out.append(Result(name: name, ok: false, why: "setup wrong: selection was \(vis)", ms: 0, raw: vis)); return
        }
        // Setup, not the capture under test: right after a page opens, Safari's accessibility tree can briefly show an
        // empty web area, so wait (up to 6 s) for the test page's web area and report any wait.
        var c = capture(), waits = 0
        while !c.webURL.hasSuffix("testpage.html") && waits < 20 { Thread.sleep(forTimeInterval: 0.3); waits += 1; c = capture() }
        if waits > 0 { print("      (setup waited \(waits * 300) ms for Safari's accessibility tree: \(name))") }
        if focusAddressBar != (c.focusRole == "AXTextField") {
            out.append(Result(name: name, ok: false, why: "setup wrong: focus is \(c.focusRole), wanted \(focusAddressBar ? "address bar" : "page")", ms: c.ms, raw: "")); return
        }
        if !c.webURL.hasSuffix("testpage.html") {
            out.append(Result(name: name, ok: false, why: "setup wrong: front page is \(c.webURL.prefix(60))", ms: c.ms, raw: "")); return
        }
        let (ok, why) = judge(c)
        let raw = "focus=\(c.focusRole) selection=\(c.selection.map { "«\($0)»" } ?? "nil") paragraph=\(c.paragraph.map { "«\($0)»" } ?? "nil") pageChars=\(c.page?.count ?? -1) \(c.failures.joined(separator: "; "))"
        out.append(Result(name: name, ok: ok, why: why, ms: c.ms, raw: raw))
    }
    func para(_ id: String, _ key: String) -> (Capture) -> (Bool, String) {
        let e = cases[key]!
        return { c in
            let selOK = norm(c.selection) == (e["selection"] as! String)
            let parOK = norm(c.paragraph) == norm(e["paragraph"] as? String)
            return (selOK && parOK, "selection \(selOK ? "ok" : "WRONG"), paragraph \(parOK ? "ok" : "WRONG/missing")")
        }
    }
    let phrase = "unique word"
    one("C1 on-screen", setup: "var p=sel('p2','\(phrase)');window.scrollTo(0,0);\(visible("p"))", wantVisible: true, judge: para("p2", "C1"))
    one("C2 off-screen", setup: "var p=sel('p22','\(phrase)');window.scrollTo(0,0);\(visible("p"))", wantVisible: false, judge: para("p22", "C2"))
    one("C3 whole page", setup: "window.scrollTo(0,0);return 'x'", wantVisible: nil) { c in
        let markers = (cases["C3"]!["markers"] as! [String])
        let text = c.page ?? ""
        let missing = markers.filter { !text.contains($0) }
        return (missing.isEmpty, missing.isEmpty ? "all \(markers.count) markers present (\(text.count) chars)" : "missing: \(missing.joined(separator: ", "))")
    }
    // C4 to C5 compare against the fixture exactly (C5 keeps tabs/newlines, trimmed at the ends, because the structure is the question).
    let exact: (String) -> (Capture) -> (Bool, String) = { key in { c in
        let e = cases[key]!
        let selOK = norm(c.selection) == norm(e["selection"] as? String)
        let parOK = norm(c.paragraph) == norm(e["paragraph"] as? String)
        return (selOK && parOK, "selection \(selOK ? "ok" : "WRONG"), paragraphs \(parOK ? "ok, nothing extra" : "WRONG (missing or extra)")")
    } }
    let unit: (String) -> (Capture) -> (Bool, String) = { key in { c in
        let e = cases[key]!
        let trim = { (s: String?) in (s ?? "").trimmingCharacters(in: .whitespacesAndNewlines) }
        let selOK = trim(c.selection) == (e["selection"] as! String)
        let unitOK = trim(c.paragraph) == (e["unit"] as! String)
        return (selOK && unitOK, "selection \(selOK ? "ok" : "WRONG"), unit \(unitOK ? "ok" : "WRONG")")
    } }
    one("C4 two paragraphs", setup: "var a=document.getElementById('p5'),b=document.getElementById('p6'),s=getSelection();s.setBaseAndExtent(a.firstChild,0,b.firstChild,b.firstChild.length);a.scrollIntoView();return 'x'", wantVisible: nil, judge: exact("C4"))
    one("C5a table row", setup: "var r=document.createRange();var row=document.getElementById('tbl').rows[2];r.selectNodeContents(row);var s=getSelection();s.removeAllRanges();s.addRange(r);row.scrollIntoView();return 'x'", wantVisible: nil, judge: unit("C5a"))
    one("C5b list item", setup: "var r=document.createRange();var li=document.getElementById('lst').children[1];r.selectNodeContents(li);var s=getSelection();s.removeAllRanges();s.addRange(r);li.scrollIntoView();return 'x'", wantVisible: nil, judge: unit("C5b"))
    one("C6 address bar", setup: "var p=sel('p3','\(phrase)');window.scrollTo(0,0);return 'x'", wantVisible: nil, focusAddressBar: true, judge: para("p3", "C6"))
    return out
}

func check() {
    guard AXIsProcessTrusted() else { print("FAIL: no Accessibility permission for the app running this program"); exit(1) }
    guard let data = FileManager.default.contents(atPath: "expected.json"),
          let expected = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { print("FAIL: cannot read expected.json (run from spikes/1e-fullpage)"); exit(1) }
    // The test page must be open before JavaScript can be probed.
    guard openTestPage() else { print("STOP: the test page did not open or Safari would not run JavaScript. Safari > Develop > Developer Settings > Allow JavaScript from Apple Events, and Allow the Automation prompt."); exit(2) }
    let probe = js("1+1")
    if probe != "2.0" && probe != "2" {
        print("STOP: Safari would not run JavaScript. Safari > Develop > Developer Settings > Allow JavaScript from Apple Events, and Allow the Automation prompt. Got: \(probe)"); exit(2)
    }
    let verbose = CommandLine.arguments.contains("-v")
    var first: [String]?
    var allOK = true
    for run in 1...3 {
        let rs = runCases(expected: expected)
        print("--- run \(run) ---")
        for r in rs {
            print("\(r.ok ? "PASS" : "FAIL") \(r.name): \(r.why) (\(r.ms) ms)")
            if verbose || !r.ok { print("      \(r.raw)") }
            allOK = allOK && r.ok
        }
        let sig = rs.map { "\($0.ok)|\($0.raw.replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression))" }
        if let f = first { let same = f == sig; print("C7 run \(run) same result as run 1: \(same ? "yes" : "NO")"); allOK = allOK && same } else { first = sig }
    }
    print(allOK ? "ALL PASS" : "NOT ALL PASS")
    exit(allOK ? 0 : 1)
}

// MARK: Manual mode (⌃⌥Space)
func manual() {
    NSApplication.shared.setActivationPolicy(.accessory)
    let panel = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 420, height: 100), styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
    panel.isFloatingPanel = true; panel.level = .floating; panel.hidesOnDeactivate = false
    panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
    panel.backgroundColor = .windowBackgroundColor; panel.hasShadow = true
    let scroll = NSScrollView(frame: NSRect(x: 0, y: 0, width: 420, height: 100))
    let text = NSTextView()
    text.isEditable = false; text.font = .systemFont(ofSize: 13); text.textContainerInset = NSSize(width: 12, height: 12)
    text.drawsBackground = false; text.textColor = .labelColor
    text.frame = NSRect(x: 0, y: 0, width: 420, height: 0)
    text.isVerticallyResizable = true; text.isHorizontallyResizable = false; text.autoresizingMask = .width
    text.textContainer?.widthTracksTextView = true
    scroll.documentView = text; scroll.drawsBackground = false; scroll.hasVerticalScroller = true
    panel.contentView = scroll
    func toggle() {
        if panel.isVisible { panel.orderOut(nil); return }
        let c = capture()  // read BEFORE showing the panel
        text.string = "FOCUS: \(c.focusRole)   (\(c.ms) ms)\n\nSELECTION:\n\(c.selection ?? "(none)")\n\nPARAGRAPH(S):\n\(c.paragraph ?? "(none)")\n\nPAGE: \(c.page?.count ?? 0) characters\n\(c.page.map { String($0.prefix(120)) + " … " + String($0.suffix(120)) } ?? "")\n\(c.failures.isEmpty ? "" : "\nFAILED: " + c.failures.joined(separator: "; "))"
        let screen = NSScreen.screens.first { NSMouseInRect(NSEvent.mouseLocation, $0.frame, false) } ?? NSScreen.main!
        let a = screen.visibleFrame
        panel.setFrame(NSRect(x: a.maxX - 420, y: a.minY, width: 420, height: a.height), display: true)
        panel.orderFrontRegardless()
    }
    var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
    InstallEventHandler(GetApplicationEventTarget(), { _, _, _ in DispatchQueue.main.async { toggleHook?() }; return noErr }, 1, &spec, nil, nil)
    toggleHook = toggle
    var hotKey: EventHotKeyRef?
    let st = RegisterEventHotKey(UInt32(kVK_Space), UInt32(controlKey | optionKey), EventHotKeyID(signature: OSType(0x52434F4D), id: 1), GetApplicationEventTarget(), 0, &hotKey)
    print(st == noErr ? "Shortcut ⌃⌥Space registered." : "Shortcut NOT registered (status \(st)).")
    NSApplication.shared.run()
}
var toggleHook: (() -> Void)?

if CommandLine.arguments.contains("--check") { check() } else { manual() }
