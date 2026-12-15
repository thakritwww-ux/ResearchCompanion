// Spike 1f: which real sites, in Safari, Chrome and Opera, can be read, by which method, and can the passage be made readable? Throwaway code.
//   swift run realsites record <name>   open a page in Safari, Chrome or Opera, select text, press Control + Option + Space; saves to out/<name>/
//   swift run realsites table           one line per recorded site, from out/*/summary.json
//   swift run realsites selftest        checks the passage cleaner
// Methods: A = Accessibility (as in 1e, plus each piece's role), B = copy (presses ⌘C, then restores the clipboard),
// C = on-device text recognition (Vision) of the browser's window only. Captured text stays in out/ (git-ignored).
import AppKit
import Carbon.HIToolbox
import Vision

// MARK: Accessibility (A)
func attr(_ el: AXUIElement, _ name: String) -> CFTypeRef? {
    var v: CFTypeRef?
    return AXUIElementCopyAttributeValue(el, name as CFString, &v) == .success ? v : nil
}
func param(_ el: AXUIElement, _ name: String, _ arg: CFTypeRef) -> CFTypeRef? {
    var v: CFTypeRef?
    return AXUIElementCopyParameterizedAttributeValue(el, name as CFString, arg, &v) == .success ? v : nil
}
func findWebArea(_ el: AXUIElement, _ depth: Int = 0) -> AXUIElement? {
    if attr(el, "AXRole") as? String == "AXWebArea" { return el }
    if depth > 14 { return nil }
    for c in attr(el, "AXChildren") as? [AXUIElement] ?? [] { if let w = findWebArea(c, depth + 1) { return w } }
    return nil
}
// The browser in front when the shortcut is pressed; set once per recording.
let browsers = ["com.apple.Safari": "Safari", "com.google.Chrome": "Chrome", "com.operasoftware.Opera": "Opera"]
var browser: NSRunningApplication?
var browserName: String { browser.flatMap { browsers[$0.bundleIdentifier ?? ""] } ?? "?" }

// Chrome and Opera (Chromium) build their full accessibility tree only when asked. AXManualAccessibility asks without
// side effects; AXEnhancedUserInterface is the older switch (it can slow window animations), tried only if the first is refused.
func enableChromiumAccessibility(_ ax: AXUIElement) -> String {
    let e1 = AXUIElementSetAttributeValue(ax, "AXManualAccessibility" as CFString, kCFBooleanTrue)
    if e1 == .success { return "AXManualAccessibility" }
    let e2 = AXUIElementSetAttributeValue(ax, "AXEnhancedUserInterface" as CFString, kCFBooleanTrue)
    if e2 == .success { return "AXEnhancedUserInterface" }
    // Error codes kept: Chrome can report a refusal and still build the tree (R1-google-chrome read 98% this way).
    return "none accepted (errors \(e1.rawValue), \(e2.rawValue))"
}

struct Piece { var kind: String; var text: String; var url: String? }   // kind: heading, link, control, text
struct AResult { var url = "", switched = "", selection: String?, page: String?, pieces: [Piece] = [], truncated = false, ms = 0, ok = false, why = "" }

// Pieces that are interface rather than content (their labels are dropped from the cleaned passage).
let controlRoles: Set<String> = ["AXButton", "AXMenuItem", "AXMenuButton", "AXPopUpButton", "AXTab", "AXCheckBox", "AXRadioButton", "AXComboBox", "AXTextField", "AXSearchField", "AXToolbar", "AXMenuBar", "AXMenu"]

func captureA() -> AResult {
    var r = AResult()
    guard AXIsProcessTrusted() else { r.why = "no Accessibility permission"; return r }
    guard let app = browser else { r.why = "no browser in front"; return r }
    let ax = AXUIElementCreateApplication(app.processIdentifier)
    if app.bundleIdentifier != "com.apple.Safari" { r.switched = enableChromiumAccessibility(ax) }
    // After switching on, Chromium may need a moment to build the tree: retry for up to 3 s (Safari: no wait, e.g. its PDF view has no web area).
    var found: AXUIElement?
    for _ in 0..<(r.switched.isEmpty ? 1 : 15) {
        if let w = attr(ax, "AXFocusedWindow") ?? attr(ax, "AXMainWindow"), let web = findWebArea(w as! AXUIElement) { found = web; break }
        Thread.sleep(forTimeInterval: 0.2)
    }
    guard let web = found else { r.why = "no web area (accessibility switch: \(r.switched.isEmpty ? "not needed" : r.switched))"; return r }
    r.url = attr(web, "AXURL").map { "\($0)" } ?? ""
    // shortcut: undocumented WebKit text-marker names (as in 1b/1e; Chromium copies them for VoiceOver), could change with a browser update; upgrade = browser extension.
    r.selection = attr(web, "AXSelectedTextMarkerRange").flatMap { param(web, "AXStringForTextMarkerRange", $0) as? String }
    if let s = attr(web, "AXStartTextMarker"), let e = attr(web, "AXEndTextMarker"),
       let range = param(web, "AXTextMarkerRangeForTextMarkers", [s, e] as CFArray) {
        r.page = param(web, "AXStringForTextMarkerRange", range) as? String
    }
    // Walk the tree once for roles. One call per element fetches all four attributes.
    let names = ["AXRole", "AXValue", "AXChildren", "AXURL"] as CFArray
    var count = 0
    func walk(_ el: AXUIElement, _ context: String?, _ url: String?, _ depth: Int) {
        if count >= 20_000 || depth > 80 { r.truncated = true; return }
        count += 1
        var vals: CFArray?
        guard AXUIElementCopyMultipleAttributeValues(el, names, AXCopyMultipleAttributeOptions(rawValue: 0), &vals) == .success,
              let v = vals as? [Any], v.count == 4 else { return }
        let role = v[0] as? String ?? ""
        var ctx = context, link = url
        if role == "AXHeading" { ctx = "heading" }
        else if role == "AXLink" { ctx = "link"; link = (v[3] as? URL)?.absoluteString ?? link }
        else if controlRoles.contains(role) { ctx = "control" }
        if role == "AXStaticText", let t = v[1] as? String, !t.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            r.pieces.append(Piece(kind: ctx ?? "text", text: t, url: ctx == "link" ? link : nil))
        }
        for c in v[2] as? [AXUIElement] ?? [] { walk(c, ctx, link, depth + 1) }
    }
    walk(web, nil, nil, 0)
    // If the browser has no whole-page text-marker range, fall back to the walked pieces in order.
    if (r.page ?? "").isEmpty, !r.pieces.isEmpty { r.page = r.pieces.map(\.text).joined(separator: "\n") }
    r.ok = !(r.selection ?? "").isEmpty
    r.why = r.ok ? "selection read" : (r.page ?? "").isEmpty ? "no selection and no page text" : "no selection (page text only)"
    return r
}

// MARK: Copy (B)
/// Every item's data for every type, or nil if any type cannot be read (for example a promised file).
func snapshot(_ pb: NSPasteboard) -> [[(NSPasteboard.PasteboardType, Data)]]? {
    var out: [[(NSPasteboard.PasteboardType, Data)]] = []
    for item in pb.pasteboardItems ?? [] {
        var pairs: [(NSPasteboard.PasteboardType, Data)] = []
        for t in item.types { guard let d = item.data(forType: t) else { return nil }; pairs.append((t, d)) }
        out.append(pairs)
    }
    return out
}
struct BResult { var text: String?; var restored = false; var route = ""; var ms = 0; var why = "" }
func captureB() -> BResult {
    var r = BResult()
    guard let app = browser else { r.why = "no browser in front"; return r }
    // Wait until the user lets go of Control and Option, or ⌘C would arrive as ⌃⌥⌘C.
    for _ in 0..<40 where !CGEventSource.flagsState(.combinedSessionState).intersection([.maskControl, .maskAlternate]).isEmpty { Thread.sleep(forTimeInterval: 0.05) }
    let pb = NSPasteboard.general
    // Never press ⌘C unless every clipboard item and type could be saved: otherwise restoring would lose the missing part.
    guard let saved = snapshot(pb) else { r.why = "clipboard not copied: part of it could not be saved, so ⌘C was not pressed"; r.route = "none"; return r }
    let before = pb.changeCount
    func press(_ post: (CGEvent) -> Void) {
        let src = CGEventSource(stateID: .hidSystemState)
        for down in [true, false] {
            let e = CGEvent(keyboardEventSource: src, virtualKey: CGKeyCode(kVK_ANSI_C), keyDown: down)!
            e.flags = .maskCommand; post(e)
        }
    }
    func waitForChange() -> Bool {
        for _ in 0..<20 { if pb.changeCount != before { return true }; Thread.sleep(forTimeInterval: 0.05) }
        return false
    }
    press { $0.postToPid(app.processIdentifier) }; r.route = "to the browser"
    if !waitForChange() {
        app.activate(); Thread.sleep(forTimeInterval: 0.2)
        press { $0.post(tap: .cghidEventTap) }; r.route = "system-wide"
        if !waitForChange() { r.why = "nothing was copied (no selection, or the page blocks copying)"; r.route = "none"; return r }
    }
    r.text = pb.string(forType: .string)
    pb.clearContents()
    pb.writeObjects(saved.map { pairs in let it = NSPasteboardItem(); for (t, d) in pairs { it.setData(d, forType: t) }; return it })
    // Restored means every saved item and type has its exact data back.
    let now = pb.pasteboardItems ?? []
    r.restored = now.count == saved.count && zip(now, saved).allSatisfy { item, pairs in pairs.allSatisfy { item.data(forType: $0.0) == $0.1 } }
    r.why = r.text == nil ? "copied, but not as text" : "copied"
    return r
}

// MARK: Screen text recognition (C)
struct CResult { var text: String?; var ms = 0; var why = ""; var thai = false }
func captureC(saveTo dir: URL) -> CResult {
    var r = CResult()
    guard CGPreflightScreenCaptureAccess() else {
        CGRequestScreenCaptureAccess()
        r.why = "needs Screen Recording permission for the app running this command (System Settings > Privacy & Security > Screen & System Audio Recording), then run again"; return r
    }
    guard let app = browser,
          let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]],
          let win = list.first(where: { ($0[kCGWindowOwnerPID as String] as? Int32) == app.processIdentifier && ($0[kCGWindowLayer as String] as? Int) == 0 }),
          let id = win[kCGWindowNumber as String] as? Int else { r.why = "no browser window on screen"; return r }
    // Only the browser's window is captured (never this program or the companion), with the system screenshot tool.
    let png = dir.appendingPathComponent("C-window.png")
    let p = Process(); p.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
    p.arguments = ["-x", "-o", "-l", "\(id)", png.path]
    try? p.run(); p.waitUntilExit()
    guard let src = CGImageSourceCreateWithURL(png as CFURL, nil), let img = CGImageSourceCreateImageAtIndex(src, 0, nil) else { r.why = "screenshot failed"; return r }
    let req = VNRecognizeTextRequest()
    req.recognitionLevel = .accurate; req.usesLanguageCorrection = true
    let langs = (try? req.supportedRecognitionLanguages()) ?? []
    r.thai = langs.contains("th-TH")
    req.recognitionLanguages = ["th-TH", "en-US"].filter(langs.contains)
    do { try VNImageRequestHandler(cgImage: img).perform([req]) } catch { r.why = "recognition failed: \(error)"; return r }
    r.text = (req.results ?? []).compactMap { $0.topCandidates(1).first?.string }.joined(separator: "\n")
    r.why = (r.text ?? "").isEmpty ? "no text recognised" : "recognised"
    return r
}

// MARK: Cleaned passage
// Drops interface labels, bullet-only lines, repeats and blank runs; joins a sentence broken across lines;
// adds the site to a link. Never used alone: the raw text is always kept next to it.
func host(_ url: String?) -> String? {
    guard let h = url.flatMap({ URL(string: $0)?.host }) else { return nil }
    return h.hasPrefix("www.") ? String(h.dropFirst(4)) : h
}
func clean(_ raw: String, pieces: [Piece], pageURL: String = "") -> String {
    func trim(_ t: String) -> String { t.trimmingCharacters(in: .whitespacesAndNewlines) }
    // A label is dropped only if it is never content anywhere on the page, so selected text that matches a button's label stays.
    let content = Set(pieces.filter { $0.kind != "control" }.map { trim($0.text) })
    let controls = Set(pieces.filter { $0.kind == "control" }.map { trim($0.text) }).subtracting(content)
    var links: [String: String] = [:]
    // Only links to another site get the site name; same-site links (menus, tabs, "30d") would just repeat it.
    for p in pieces where p.kind == "link" { if let h = host(p.url), h != host(pageURL) { links[p.text.trimmingCharacters(in: .whitespacesAndNewlines)] = h } }
    // Only bullet marks and the image placeholder (U+FFFC, an icon or picture) are dropped; other symbol-only lines ("→", "= 4") may be content.
    let decoration = CharacterSet(charactersIn: "•◦▪▫·‣●○■□-–—*\u{FFFC}").union(.whitespaces)
    var out: [String] = [], last = ""
    for l in raw.components(separatedBy: .newlines).map({ $0.trimmingCharacters(in: .whitespaces) }) {
        if l.isEmpty { if let e = out.last, !e.isEmpty { out.append("") }; continue }
        if l.unicodeScalars.allSatisfy(decoration.contains) || controls.contains(l) || l == last { continue }
        last = l
        var line = l
        if let h = links[l], !l.lowercased().contains(h.split(separator: ".").first.map(String.init) ?? h) { line += " — \(h)" }
        // shortcut: a line counts as wrapped prose only if it is at least 40 characters (near a full line), so short list
        // items ("salt", "pepper") stay apart; a long list item ending lowercase can still be joined. Upgrade: use list roles from A.
        if let prev = out.last, prev.count >= 40, let pc = prev.last, let lc = line.first, pc.isLowercase || pc == ",", lc.isLowercase {
            out[out.count - 1] = prev + " " + line
        } else { out.append(line) }
    }
    while out.last == "" { out.removeLast() }
    return out.joined(separator: "\n")
}

func selftest() -> Bool {
    let pieces = [Piece(kind: "control", text: "Comments", url: nil), Piece(kind: "link", text: "Switching to ASDF", url: "https://www.sidneyliebrand.io/x")]
    let raw = "Intro\nComments\n•\n\u{FFFC}\nYouTube\nYouTube\nThe quick brown fox jumps over the lazy sleeping\ndog.\n\n\n\nSwitching to ASDF\nEnd"
    let want = "Intro\nYouTube\nThe quick brown fox jumps over the lazy sleeping dog.\n\nSwitching to ASDF — sidneyliebrand.io\nEnd"
    let got = clean(raw, pieces: pieces)
    let ok1 = got == want
    print("\(ok1 ? "PASS" : "FAIL") cleaner on a mixed passage\(ok1 ? "" : "\n  got:  \(got.debugDescription)\n  want: \(want.debugDescription)")")
    // Negative control: without role information nothing may be dropped except bullets, repeats and blank runs.
    let ok2 = clean("Comments\nComments\nText", pieces: []) == "Comments\nText"
    print("\(ok2 ? "PASS" : "FAIL") cleaner keeps unknown labels when there is no role information")
    let ok3 = coverage(of: "abcdef", in: "xxabcdefyy") == 1 && coverage(of: "abcdef", in: "zzzz") == 0
    print("\(ok3 ? "PASS" : "FAIL") coverage measure")
    // R2/R3 Docs list: short lowercase items must stay on their own lines.
    let ok4 = clean("( whatever )smoked paprika\nsalt\npepper", pieces: []) == "( whatever )smoked paprika\nsalt\npepper"
    print("\(ok4 ? "PASS" : "FAIL") cleaner keeps short list items apart")
    let ok5 = clean("30d", pieces: [Piece(kind: "link", text: "30d", url: "https://www.vlr.gg/a")], pageURL: "https://www.vlr.gg/b") == "30d"
    print("\(ok5 ? "PASS" : "FAIL") cleaner adds no site name to same-site links")
    // Review round 1: selected text that matches a control's label, or is only symbols, must stay.
    let ok6 = clean("Comments\n→ 4", pieces: [Piece(kind: "control", text: "Comments", url: nil), Piece(kind: "text", text: "Comments", url: nil)]) == "Comments\n→ 4"
    print("\(ok6 ? "PASS" : "FAIL") cleaner keeps selected text that matches a button label, and symbol lines")
    let test = NSPasteboard(name: .init("realsites-selftest")); test.clearContents()
    final class Empty: NSObject, NSPasteboardItemDataProvider {
        func pasteboard(_ p: NSPasteboard?, item: NSPasteboardItem, provideDataForType t: NSPasteboard.PasteboardType) {}
    }
    let promised = NSPasteboardItem(); let provider = Empty()
    promised.setDataProvider(provider, forTypes: [.init("com.example.unreadable")]); test.writeObjects([promised])
    let ok7 = snapshot(test) == nil
    test.clearContents(); test.setString("x", forType: .string)
    let ok8 = snapshot(test)?.first?.first?.1 == Data("x".utf8)
    test.releaseGlobally()
    print("\(ok7 && ok8 ? "PASS" : "FAIL") clipboard snapshot refuses an unreadable type and saves a readable one")
    return ok1 && ok2 && ok3 && ok4 && ok5 && ok6 && ok7 && ok8
}

// MARK: Judging against the copied text
// Share of the reference's three-character pieces found in the other text (spaces ignored, so Thai works too).
func coverage(of ref: String, in other: String) -> Double {
    func grams(_ s: String) -> Set<String> {
        let c = Array(s.lowercased().filter { !$0.isWhitespace })
        return c.count < 3 ? Set([String(c)]) : Set((0...(c.count - 3)).map { String(c[$0..<$0 + 3]) })
    }
    let r = grams(ref); guard !r.isEmpty else { return 0 }
    return Double(r.intersection(grams(other)).count) / Double(r.count)
}
func verdict(_ cov: Double?) -> String {
    guard let c = cov else { return "UNJUDGED" }
    return c >= 0.95 ? "PASS" : c >= 0.5 ? "PARTIAL" : "FAIL"
}

// MARK: Record
func record(_ name: String) {
    let dir = URL(fileURLWithPath: "out").appendingPathComponent(name)
    try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    func save(_ file: String, _ text: String?) { try? (text ?? "").write(to: dir.appendingPathComponent(file), atomically: true, encoding: .utf8) }
    // Timed here: a `defer` inside each capture set the time after the result had already been returned (every time read 0 ms).
    func ms(_ t0: Date) -> Int { Int(Date().timeIntervalSince(t0) * 1000) }
    var t0 = Date(); var a = captureA(); a.ms = ms(t0)   // first, before anything touches the browser
    t0 = Date(); var b = captureB(); b.ms = ms(t0)
    t0 = Date(); var c = captureC(saveTo: dir); c.ms = ms(t0)
    save("A-selection.txt", a.selection); save("A-page.txt", a.page)
    save("A-pieces.txt", a.pieces.map { "[\($0.kind)\($0.url.map { " " + $0 } ?? "")] \($0.text)" }.joined(separator: "\n"))
    save("B-copy.txt", b.text); save("C-window.txt", c.text)
    let source = a.selection.flatMap { $0.isEmpty ? nil : $0 } ?? b.text ?? ""
    let cleaned = clean(source, pieces: a.pieces, pageURL: a.url)
    save("cleaned.txt", cleaned)
    // The copied text (B) is the reference for the selection: it is what the browser itself puts on the clipboard.
    let ref = (b.text ?? "").isEmpty ? nil : b.text!
    let covA = ref.map { coverage(of: $0, in: a.selection ?? "") }, covC = ref.map { coverage(of: $0, in: c.text ?? "") }
    let summary: [String: Any] = [
        "site": name, "url": a.url, "browser": browserName, "accessibilitySwitch": a.switched,
        "A": ["verdict": ref == nil ? (a.ok ? "UNJUDGED" : "FAIL") : verdict(covA), "coverage": covA ?? -1, "ms": a.ms, "why": a.why,
              "selectionChars": a.selection?.count ?? 0, "pageChars": a.page?.count ?? 0, "pieces": a.pieces.count,
              "controls": a.pieces.filter { $0.kind == "control" }.count, "links": a.pieces.filter { $0.kind == "link" }.count,
              "headings": a.pieces.filter { $0.kind == "heading" }.count, "truncated": a.truncated],
        "B": ["verdict": ref == nil ? "FAIL" : "PASS", "ms": b.ms, "why": b.why, "route": b.route, "clipboardRestored": b.restored, "chars": b.text?.count ?? 0],
        "C": ["verdict": c.text == nil ? "FAIL" : ref == nil ? "UNJUDGED" : verdict(covC), "coverage": covC ?? -1, "ms": c.ms, "why": c.why, "chars": c.text?.count ?? 0, "thaiSupported": c.thai],
        "cleanedFrom": a.ok ? "A" : "B", "rawLines": source.components(separatedBy: .newlines).count,
        "cleanedLines": cleaned.components(separatedBy: .newlines).count,
    ]
    let json = try! JSONSerialization.data(withJSONObject: summary, options: [.prettyPrinted, .sortedKeys])
    try? json.write(to: dir.appendingPathComponent("summary.json"))
    print(String(decoding: json, as: UTF8.self))
    print("Saved to \(dir.path). Compare A-selection.txt with cleaned.txt for readability.")
}

func table() {
    let dirs = (try? FileManager.default.contentsOfDirectory(atPath: "out"))?.sorted() ?? []
    print("| Site | Browser | A (Accessibility) | B (copy) | C (screen text) | Clipboard restored | Lines raw → cleaned |")
    print("|---|---|---|---|---|---|---|")
    for d in dirs {
        guard let data = FileManager.default.contents(atPath: "out/\(d)/summary.json"),
              let s = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let a = s["A"] as? [String: Any], let b = s["B"] as? [String: Any], let c = s["C"] as? [String: Any] else { continue }
        func cell(_ m: [String: Any]) -> String {
            let cov = (m["coverage"] as? Double).flatMap { $0 >= 0 ? String(format: " %.0f%%", $0 * 100) : nil } ?? ""
            return "\(m["verdict"] ?? "?")\(cov), \(m["ms"] ?? "?") ms"
        }
        print("| \(d) | \(s["browser"] ?? "?") | \(cell(a)) | \(cell(b)) | \(cell(c)) | \(b["clipboardRestored"] ?? "?") | \(s["rawLines"] ?? "?") → \(s["cleanedLines"] ?? "?") |")
    }
}

// MARK: Shortcut (Control + Option + Space), as in 1e
var onHotKey: (() -> Void)?
func waitForShortcut(then action: @escaping () -> Void) {
    NSApplication.shared.setActivationPolicy(.accessory)
    var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
    InstallEventHandler(GetApplicationEventTarget(), { _, _, _ in DispatchQueue.main.async { onHotKey?() }; return noErr }, 1, &spec, nil, nil)
    onHotKey = { action(); if browser != nil { exit(0) } }
    var ref: EventHotKeyRef?
    let st = RegisterEventHotKey(UInt32(kVK_Space), UInt32(controlKey | optionKey), EventHotKeyID(signature: OSType(0x52434F4D), id: 1), GetApplicationEventTarget(), 0, &ref)
    guard st == noErr else { print("Shortcut NOT registered (status \(st)); is the companion app running? Quit it first."); exit(1) }
    NSApplication.shared.run()
}

let args = CommandLine.arguments.dropFirst()
switch args.first {
case "record":
    guard let name = args.dropFirst().first, name.range(of: #"^[A-Za-z0-9_-]+$"#, options: .regularExpression) != nil else {
        print("usage: swift run realsites record <name>   (letters, digits, - and _ only, e.g. R1-google)"); exit(1)
    }
    guard AXIsProcessTrusted() else { print("STOP: no Accessibility permission for the app running this command."); exit(2) }
    print("Ready. In Safari, Chrome or Opera: open the page, select the text, then press Control + Option + Space.")
    waitForShortcut {
        browser = NSWorkspace.shared.frontmostApplication.flatMap { browsers[$0.bundleIdentifier ?? ""] != nil ? $0 : nil }
        guard browser != nil else { print("The app in front is not Safari, Chrome or Opera. Click into the browser and press the shortcut again."); return }
        record(name)
    }
case "table": table()
case "selftest": exit(selftest() ? 0 : 1)
default: print("usage: swift run realsites record <name> | table | selftest")
}
