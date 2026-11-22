// The model catalog and the minimal model picker (Stage 3b-1). Nothing here talks to a network.
import SwiftUI

enum Provider: String {
    case anthropic, standIn
    var heading: String { self == .anthropic ? "Claude" : "This Mac" }
    var sentTo: String { self == .anthropic ? "Sent to Anthropic" : "Not sent anywhere" }   // the disclosure line's destination
}

struct ModelOption: Identifiable, Equatable {
    let id: String          // for Claude, the API model id from the Claude API reference
    let provider: Provider
    let name: String
}

enum ModelCatalog {
    static let all: [ModelOption] = [
        .init(id: "claude-opus-5-5", provider: .anthropic, name: "Opus 5.5"),
        .init(id: "claude-sonnet-5-5", provider: .anthropic, name: "Sonnet 5.5"),
        .init(id: "claude-haiku-5-5", provider: .anthropic, name: "Haiku 5.5"),
        .init(id: "standin", provider: .standIn, name: "Stand-in (no AI)"),
    ]
    static let standIn = all.last!
    // A model is offered only when it can work. Claude needs a key; none can exist yet (3b's real call, Keychain, comes later).
    static func isAvailable(_ m: ModelOption, hasKey: (Provider) -> Bool = KeyStore.hasKey) -> Bool { m.provider == .standIn || hasKey(m.provider) }
    static func option(id: String?) -> ModelOption? { all.first { $0.id == id } }
    static var groups: [(Provider, [ModelOption])] {
        [Provider.anthropic, .standIn].map { p in (p, all.filter { $0.provider == p }) }
    }
}

enum KeyStore {
    // shortcut: no key storage yet, so no hosted provider is ever available. Upgrade = macOS Keychain in the real-call step.
    static func hasKey(_ p: Provider) -> Bool { false }
}

// The remembered choice: a small local setting; falls back to the stand-in if the saved model is not available.
enum SelectionStore {
    static let key = "companion.selectedModel"
    static func load(defaults: UserDefaults = .standard, hasKey: (Provider) -> Bool = KeyStore.hasKey) -> ModelOption {
        if let m = ModelCatalog.option(id: defaults.string(forKey: key)), ModelCatalog.isAvailable(m, hasKey: hasKey) { return m }
        return ModelCatalog.standIn
    }
    static func save(_ m: ModelOption, defaults: UserDefaults = .standard) { defaults.set(m.id, forKey: key) }
}

// The chip under the question field: a quiet name and a small chevron.
struct ModelChip: View {
    @Environment(\.tokens) var t
    @Environment(\.controlState) var state
    var name: String, open: Bool
    var body: some View {
        HStack(spacing: 6) {
            Text(name).font(Type.small)
            Image(systemName: open ? "chevron.up" : "chevron.down").font(.system(size: 12))
        }
        .foregroundColor(state == .normal ? t.muted.color : t.ink.color)
        .padding(.horizontal, 14).frame(height: Shape.hit)
        .background(Capsule().fill(state == .hover ? t.soft.color : state == .pressed ? t.line.color : .clear).padding(.leading, 6))   // keeps the pill off the panel border
        .modifier(FocusRing(shape: Capsule().inset(by: 4)))
        .contentShape(Rectangle())
        .padding(.leading, -14)   // text lines up with the panel's text edge, like the quiet button
    }
}

struct ModelRow: View {
    @Environment(\.tokens) var t
    @Environment(\.controlState) var state
    var option: ModelOption, selected: Bool, available: Bool
    var body: some View {
        HStack {
            Text(option.name).font(Type.body).foregroundColor(available ? t.ink.color : t.muted.color)
            Spacer()
            if selected { Image(systemName: "checkmark").font(.system(size: 12)).foregroundColor(t.ink.color) }
            else if !available { Text("No key").font(Type.small).foregroundColor(t.muted.color) }
        }
        .padding(.horizontal, 12).frame(height: Shape.hit)
        .background(RoundedRectangle(cornerRadius: Shape.innerInnerRadius, style: .continuous)
            .fill(available && state == .hover ? t.line.color : available && state == .pressed ? t.lineStrong.color : .clear))   // one step above the list's own soft fill
        .modifier(FocusRing(shape: RoundedRectangle(cornerRadius: Shape.innerInnerRadius, style: .continuous)))
        .contentShape(Rectangle())
    }
}

// The flat list, grouped by provider. Opens in place inside the panel.
struct ModelList: View {
    @Environment(\.tokens) var t
    var selected: ModelOption
    var choose: (ModelOption) -> Void
    var isAvailable: (ModelOption) -> Bool = { ModelCatalog.isAvailable($0) }
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(ModelCatalog.groups, id: \.0.rawValue) { provider, models in
                Text(provider.heading).font(Type.small).foregroundColor(t.muted.color)
                    .padding(.horizontal, 12).padding(.top, 8).padding(.bottom, 4)
                ForEach(models) { m in
                    Button { choose(m) } label: { ModelRow(option: m, selected: m == selected, available: isAvailable(m)) }
                        .buttonStyle(PanelButtonStyle()).disabled(!isAvailable(m))
                        .accessibilityLabel("\(provider.heading) \(m.name)\(m == selected ? ", selected" : "")\(isAvailable(m) ? "" : ", no key")")
                }
            }
        }
        .padding(.vertical, 4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: Shape.innerRadius, style: .continuous).fill(t.soft.color))
    }
}
