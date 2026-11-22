// The one thing a provider receives, and the disclosure line computed from it (never written beside it).
import Foundation

struct HelpRequest {
    var question: String
    var passage: String
    var surrounding: String?   // only when the user expanded the "Surrounding text" chip

    // Every stored property needs a wording here; selfTest() fails if a field is added without one.
    static let wording: [String: String] = ["question": "your question", "passage": "this passage", "surrounding": "surrounding text"]

    // The destination comes from the chosen provider ("Sent to Anthropic", "Not sent anywhere"); the rest from the fields.
    func disclosure(to destination: String) -> String {
        "\(destination): your question and this passage\(surrounding != nil ? " with its surrounding text" : "")."
    }

    // The exact text a provider sees (Stage 3b sends this; 3a's stand-in only counts it).
    func render() -> String {
        var s = "Question: \(question)\n\nSelected passage: \(passage)"
        if let surrounding { s += "\n\nSurrounding text: \(surrounding)" }
        return s
    }
}

// Assert-based self-check: `swift run companion --selftest`.
func selfTest() -> Bool {
    var ok = true
    func check(_ cond: Bool, _ what: String) { print("\(cond ? "PASS" : "FAIL") \(what)"); ok = ok && cond }
    let plain = HelpRequest(question: "Why?", passage: "P", surrounding: nil)
    let wide = HelpRequest(question: "Why?", passage: "P", surrounding: "S P S")
    // 1. every field of the request has disclosure wording
    let fields = Mirror(reflecting: wide).children.compactMap { $0.label }
    check(Set(fields) == Set(HelpRequest.wording.keys), "every request field has wording (\(fields.joined(separator: ", ")))")
    // 2. the line names exactly the fields that are present
    for (name, r) in [("without surrounding", plain), ("with surrounding", wide)] {
        let present = Mirror(reflecting: r).children.filter { c in
            if let s = c.value as? String { return !s.isEmpty }
            if let o = c.value as? String? { return o != nil }
            return false
        }.compactMap { $0.label }
        for f in HelpRequest.wording.keys {
            let named = r.disclosure(to: "Sent to Anthropic").contains(HelpRequest.wording[f]!)
            check(named == present.contains(f), "disclosure \(name): \(f) \(present.contains(f) ? "named" : "not named")")
        }
    }
    // 3. the rendered text carries what the line promises, and surrounding text only when it is in the request
    check(plain.render().contains("Why?") && plain.render().contains("P") && !plain.render().contains("Surrounding"), "render without surrounding")
    check(wide.render().contains("Surrounding text: S P S"), "render with surrounding")
    check(plain.disclosure(to: "Sent to Anthropic") == "Sent to Anthropic: your question and this passage.", "wording, plain, names the provider")
    check(wide.disclosure(to: "Not sent anywhere") == "Not sent anywhere: your question and this passage with its surrounding text.", "wording, with surrounding, stand-in destination")
    return ok
}
