// Help now: the model (what the panel is showing) and its views, built from the Stage 2 components.
import SwiftUI

enum HelpState { case asking, waiting, answered(String), message(String) }

@MainActor
final class HelpModel: ObservableObject {
    @Published var state = HelpState.asking
    @Published var captured = Captured()
    @Published var question = ""
    @Published var surroundingOpen = false
    @Published var lastRequest: HelpRequest?
    @Published var lastDisclosure = ""
    @Published var selected: ModelOption = SelectionStore.load()
    @Published var pickerOpen = false   // in the model (not the view) so the live panel resizes when the list opens
    @Published var focusTick = 0      // bumped to put the cursor in the question field
    @Published var maxHeight: Double = 10_000   // set by the live panel: the visible screen height minus margins
    var provider: AnswerProvider = StandInProvider()
    private var pending: Task<Void, Never>?
    private var generation = 0   // a late answer to an earlier session must not replace the current one

    func show(_ result: CaptureResult) {
        pending?.cancel(); generation += 1
        question = ""; surroundingOpen = false; lastRequest = nil; pickerOpen = false
        switch result {
        case .ok(let c): captured = c; state = .asking
        case .failed(let why): state = .message(why)
        }
        focusTick += 1
    }

    // Called about twice a second while the panel is visible. Follows Safari's selection until Ask freezes it (decision 38).
    // A failed read keeps what is shown (the user may have clicked away); only a good read changes the passage.
    func refresh(_ result: CaptureResult) {
        switch state { case .asking, .message: break; case .waiting, .answered: return }
        guard case .ok(let c) = result else { return }
        var changed = c.selection != captured.selection || c.paragraph != captured.paragraph || c.title != captured.title
        if case .message = state { changed = true }
        guard changed else { return }
        captured = c; state = .asking
    }

    // Choosing is only possible for a model that can work; the choice is remembered.
    @discardableResult func choose(_ m: ModelOption, hasKey: (Provider) -> Bool = KeyStore.hasKey, defaults: UserDefaults = .standard) -> Bool {
        guard ModelCatalog.isAvailable(m, hasKey: hasKey) else { return false }
        selected = m; SelectionStore.save(m, defaults: defaults)
        return true
    }
    var disclosure: String { request.disclosure(to: selected.provider.sentTo) }
    // The provider that really answers is derived from the chosen model, so the disclosure line and the destination cannot diverge.
    func answerProvider(for m: ModelOption) -> AnswerProvider? { m.provider == .standIn ? provider : nil }

    var request: HelpRequest {
        HelpRequest(question: question.trimmingCharacters(in: .whitespacesAndNewlines), passage: captured.selection,
                    surrounding: surroundingOpen ? captured.paragraph : nil)
    }
    var canAsk: Bool { !request.question.isEmpty }

    func ask() {
        guard canAsk else { return }
        let r = request
        pickerOpen = false
        guard let engine = answerProvider(for: selected) else {
            state = .message("\(selected.provider.heading) \(selected.name) is not connected yet. Nothing was sent."); return
        }
        lastRequest = r; lastDisclosure = r.disclosure(to: selected.provider.sentTo); state = .waiting
        pending?.cancel()
        let mine = generation
        pending = Task {
            do {
                let text = try await engine.answer(r)
                if mine == generation && !Task.isCancelled { state = .answered(text) }
            } catch {
                if mine == generation && !Task.isCancelled { state = .message("The answer could not be fetched: \(error.localizedDescription)") }
            }
        }
    }
    func followUp() { pending?.cancel(); generation += 1; state = .asking; question = ""; pickerOpen = false; focusTick += 1 }

    static func preview(_ state: HelpState, open: Bool = false, pickerOpen: Bool = false) -> HelpModel {
        let m = HelpModel()
        m.captured = Captured(title: "Market analysis — draft", app: "Safari",
                              selection: "Small businesses will adopt this service primarily because it saves time.",
                              paragraph: "Small businesses will adopt this service primarily because it saves time. The research question is whether this assumption is well supported.")
        m.question = "Why might this be wrong?"; m.surroundingOpen = open
        m.selected = ModelCatalog.standIn; m.pickerOpen = pickerOpen
        m.lastRequest = m.request; m.state = state
        return m
    }
}

// The editable question field: the Stage 2 look, but typeable.
struct AskField: View {
    @Environment(\.tokens) var t
    @Binding var text: String
    var focus: FocusState<Bool>.Binding
    var onSubmit: () -> Void
    var body: some View {
        TextField("Ask about this", text: $text, axis: .vertical)
            .textFieldStyle(.plain).font(Type.body).foregroundColor(t.ink.color).lineLimit(1...5)
            .focused(focus).onSubmit(onSubmit)
            .padding(.vertical, 12).padding(.horizontal, 14)
            .frame(maxWidth: .infinity, minHeight: 64, alignment: .topLeading)
            .background(RoundedRectangle(cornerRadius: Shape.innerRadius, style: .continuous).fill(t.soft.color))
            .overlay(RoundedRectangle(cornerRadius: Shape.innerRadius, style: .continuous).strokeBorder(focus.wrappedValue ? t.link.color : t.line.color, lineWidth: 1))
    }
}

struct HelpPanelView: View {
    @Environment(\.tokens) var t
    @ObservedObject var m: HelpModel
    var onHide: () -> Void
    @FocusState private var focused: Bool
    init(m: HelpModel, onHide: @escaping () -> Void = {}) { _m = ObservedObject(wrappedValue: m); self.onHide = onHide }

    var body: some View {
        PanelShell {
            HStack(spacing: 0) {
                ModeSwitch(mode: .help)
                Spacer()
                Button(action: onHide) { IconButton(system: "minus") }.buttonStyle(PanelButtonStyle()).accessibilityLabel("Minimize")
            }
            switch m.state {
            case .asking: asking
            case .waiting: waiting
            case .answered(let text): answered(text)
            case .message(let text): message(text)
            }
        }
        .onChange(of: m.focusTick) { _ in focused = true }
        .onExitCommand { if m.pickerOpen { m.pickerOpen = false } else { onHide() } }   // Escape closes the list first, then the panel
    }

    private var asking: some View {
        Group {
            SoftBlock {
                SourceRow(title: m.captured.title, app: m.captured.app)
                PassageBlock(text: m.captured.selection)
                if m.surroundingOpen, let p = m.captured.paragraph {
                    Text(p).font(Type.body).lineSpacing(Type.bodySpacing).foregroundColor(t.muted.color)
                }
                if m.captured.paragraph != nil {
                    Button { m.surroundingOpen.toggle() } label: { ExpandChip(label: "Surrounding text", icon: "doc", open: m.surroundingOpen) }.buttonStyle(PanelButtonStyle())
                }
            }
            AskField(text: $m.question, focus: $focused, onSubmit: m.ask)
            HStack {
                Button { m.pickerOpen.toggle() } label: { ModelChip(name: m.selected.name, open: m.pickerOpen) }
                    .buttonStyle(PanelButtonStyle()).accessibilityLabel("Model: \(m.selected.provider.heading) \(m.selected.name)")
                Spacer()
            }
            if m.pickerOpen { ModelList(selected: m.selected) { if m.choose($0) { m.pickerOpen = false } } }
            // What will be sent comes before the button that sends it, and the button is last.
            HStack(alignment: .center, spacing: 12) {
                DisclosureText(text: m.disclosure)
                Button(action: m.ask) { PrimaryButton(title: "Ask") }.buttonStyle(PanelButtonStyle()).disabled(!m.canAsk)
            }
        }
    }

    private var waiting: some View {
        Group {
            SourceRow(title: m.captured.title, app: m.captured.app)
            readChips
            Text("Asking…").font(Type.body).foregroundColor(t.muted.color)
            DisclosureText(text: m.lastDisclosure)
        }
    }

    private func answered(_ text: String) -> some View {
        Group {
            SourceRow(title: m.captured.title, app: m.captured.app)
            readChips
            Text(text).font(Type.body).lineSpacing(Type.bodySpacing).foregroundColor(t.ink.color).fixedSize(horizontal: false, vertical: true)
            HStack { Button(action: m.followUp) { QuietButton(title: "Follow up") }.buttonStyle(PanelButtonStyle()); Spacer() }
        }
    }

    private func message(_ text: String) -> some View {
        Group {
            Text(text).font(Type.body).lineSpacing(Type.bodySpacing).foregroundColor(t.ink.color).fixedSize(horizontal: false, vertical: true)
            Text("Nothing was sent.").font(Type.small).foregroundColor(t.muted.color).padding(.top, -8)
        }
    }

    // What was read, as chips (as in the C2 explanation screen).
    private var readChips: some View {
        HStack(spacing: 8) {
            ReadChip(icon: "text.quote", text: "Passage")
            if m.lastRequest?.surrounding != nil { ReadChip(icon: "doc", text: "Surrounding text") }
        }
    }
}

// Self-check for the stale-answer race: the panel is reopened for a new selection while an answer is still pending.
private struct SlowProvider: AnswerProvider {
    func answer(_ r: HelpRequest) async throws -> String { try await Task.sleep(nanoseconds: 200_000_000); return "late answer" }
}
@MainActor func modelSelfTest() async -> Bool {
    let m = HelpModel(); m.provider = SlowProvider()
    m.show(.ok(Captured(selection: "A"))); m.question = "q"; m.ask()
    m.show(.ok(Captured(selection: "B")))              // reopened before the answer arrives
    try? await Task.sleep(nanoseconds: 500_000_000)
    var ok = false
    if case .asking = m.state, m.captured.selection == "B" { ok = true }
    print("\(ok ? "PASS" : "FAIL") a late answer does not replace a newer session")

    // Live following (decision 38): updates while asking, keeps the question, ignores failed reads, frozen after Ask.
    let f = HelpModel(); f.provider = SlowProvider()
    f.show(.ok(Captured(selection: "A"))); f.question = "keep me"
    f.refresh(.ok(Captured(selection: "B")))
    var follows = false
    if case .asking = f.state, f.captured.selection == "B", f.question == "keep me" { follows = true }
    print("\(follows ? "PASS" : "FAIL") follows a new selection while asking and keeps the typed question")
    f.refresh(.failed("clicked away"))
    let keeps = f.captured.selection == "B"
    print("\(keeps ? "PASS" : "FAIL") a failed read keeps the passage that is shown")
    f.ask()
    f.refresh(.ok(Captured(selection: "C")))
    var frozen = false
    if case .waiting = f.state, f.captured.selection == "B", f.lastRequest?.passage == "B" { frozen = true }
    print("\(frozen ? "PASS" : "FAIL") Ask freezes the passage (what was shown is what was sent)")
    try? await Task.sleep(nanoseconds: 500_000_000)
    f.refresh(.ok(Captured(selection: "D")))
    var frozenAnswer = false
    if case .answered = f.state, f.captured.selection == "B" { frozenAnswer = true }
    print("\(frozenAnswer ? "PASS" : "FAIL") the answer view is not replaced by a new selection")
    let u = HelpModel(); u.show(.failed("no selection"))
    u.refresh(.ok(Captured(selection: "E")))
    var recovers = false
    if case .asking = u.state, u.captured.selection == "E" { recovers = true }
    print("\(recovers ? "PASS" : "FAIL") an unreadable panel recovers when a selection appears")

    // The picker (Stage 3b-1): only what can work is choosable, the choice is remembered, the disclosure names the destination.
    let suite = "companion.selftest.\(UUID().uuidString)"
    let d = UserDefaults(suiteName: suite)!
    defer { UserDefaults.standard.removePersistentDomain(forName: suite) }
    let opus = ModelCatalog.all[0]
    let g = HelpModel(); g.show(.ok(Captured(selection: "P"))); g.question = "q"
    let startsStandIn = SelectionStore.load(defaults: d, hasKey: { _ in false }) == ModelCatalog.standIn
    print("\(startsStandIn ? "PASS" : "FAIL") with nothing saved the stand-in is selected")
    let refused = !g.choose(opus, hasKey: { _ in false }, defaults: d) && g.selected == ModelCatalog.standIn && d.string(forKey: SelectionStore.key) == nil
    print("\(refused ? "PASS" : "FAIL") a Claude model without a key cannot be chosen and nothing is saved")
    let accepted = g.choose(opus, hasKey: { _ in true }, defaults: d) && g.selected == opus && d.string(forKey: SelectionStore.key) == opus.id
    print("\(accepted ? "PASS" : "FAIL") with a key it can be chosen and is remembered")
    let reloaded = SelectionStore.load(defaults: d, hasKey: { _ in true }) == opus
    print("\(reloaded ? "PASS" : "FAIL") the remembered choice loads next time")
    let fallsBack = SelectionStore.load(defaults: d, hasKey: { _ in false }) == ModelCatalog.standIn
    print("\(fallsBack ? "PASS" : "FAIL") a remembered Claude model falls back to the stand-in when its key is gone")
    let named = g.disclosure.hasPrefix("Sent to Anthropic:") && ModelCatalog.standIn.provider.sentTo == "Not sent anywhere"
    print("\(named ? "PASS" : "FAIL") the disclosure names the chosen provider (Anthropic / not sent anywhere)")
    let h = HelpModel(); h.show(.ok(Captured(selection: "P"))); h.question = "q"; h.selected = opus   // bypasses choose on purpose
    h.ask()
    var noSilentSwap = false
    if case .message(let why) = h.state, h.lastRequest == nil, why.contains("not connected") { noSilentSwap = true }
    print("\(noSilentSwap ? "PASS" : "FAIL") a model with no connected provider does not silently use another one")
    g.pickerOpen = true; g.ask()
    let closesOnAsk = !g.pickerOpen
    g.pickerOpen = true; g.show(.ok(Captured(selection: "Q")))
    let closesOnShow = !g.pickerOpen
    print("\(closesOnAsk && closesOnShow ? "PASS" : "FAIL") the list closes when Ask is pressed or the panel is reopened")
    let ids = ModelCatalog.all.map(\.id)
    let unique = Set(ids).count == ids.count && ModelCatalog.groups.flatMap(\.1).count == ids.count
    print("\(unique ? "PASS" : "FAIL") every model appears once in the list")
    return ok && follows && keeps && frozen && frozenAnswer && recovers && startsStandIn && refused && accepted && reloaded && fallsBack && named && unique && noSilentSwap && closesOnAsk && closesOnShow
}
