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
    @Published var focusTick = 0      // bumped to put the cursor in the question field
    var provider: AnswerProvider = StandInProvider()

    func show(_ result: CaptureResult) {
        question = ""; surroundingOpen = false; lastRequest = nil
        switch result {
        case .ok(let c): captured = c; state = .asking
        case .failed(let why): state = .message(why)
        }
        focusTick += 1
    }

    var request: HelpRequest {
        HelpRequest(question: question.trimmingCharacters(in: .whitespacesAndNewlines), passage: captured.selection,
                    surrounding: surroundingOpen ? captured.paragraph : nil)
    }
    var canAsk: Bool { !request.question.isEmpty }

    func ask() {
        guard canAsk else { return }
        let r = request
        lastRequest = r; state = .waiting
        Task {
            do { state = .answered(try await provider.answer(r)) }
            catch { state = .message("The answer could not be fetched: \(error.localizedDescription)") }
        }
    }
    func followUp() { state = .asking; question = ""; focusTick += 1 }

    static func preview(_ state: HelpState, open: Bool = false) -> HelpModel {
        let m = HelpModel()
        m.captured = Captured(title: "Market analysis — draft", app: "Safari",
                              selection: "Small businesses will adopt this service primarily because it saves time.",
                              paragraph: "Small businesses will adopt this service primarily because it saves time. The research question is whether this assumption is well supported.")
        m.question = "Why might this be wrong?"; m.surroundingOpen = open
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
    var onHide: () -> Void = {}
    @FocusState private var focused: Bool

    var body: some View {
        PanelShell {
            HStack(spacing: 0) {
                ModeSwitch(mode: .help)
                Spacer()
                Button(action: onHide) { IconButton(system: "minus") }.buttonStyle(.plain).accessibilityLabel("Minimize")
            }
            switch m.state {
            case .asking: asking
            case .waiting: waiting
            case .answered(let text): answered(text)
            case .message(let text): message(text)
            }
        }
        .onChange(of: m.focusTick) { _ in focused = true }
        .onExitCommand(perform: onHide)
    }

    private var asking: some View {
        Group {
            SoftBlock {
                SourceRow(title: m.captured.title, app: m.captured.app)
                PassageBlock(text: m.captured.selection)
                if m.surroundingOpen, let p = m.captured.paragraph {
                    Text(p).font(Type.body).lineSpacing(2.5).foregroundColor(t.muted.color)
                }
                if m.captured.paragraph != nil {
                    Button { m.surroundingOpen.toggle() } label: { ExpandChip(label: "Surrounding text", icon: "doc", open: m.surroundingOpen) }.buttonStyle(.plain)
                }
            }
            AskField(text: $m.question, focus: $focused, onSubmit: m.ask)
            HStack(alignment: .center, spacing: 12) {
                Text(m.request.disclosure).font(Type.small).lineSpacing(Type.smallSpacing).foregroundColor(t.muted.color).frame(maxWidth: .infinity, alignment: .leading)
                Button(action: m.ask) { PrimaryButton(title: "Ask").opacity(m.canAsk ? 1 : 0.4) }.buttonStyle(.plain).disabled(!m.canAsk)
            }
        }
    }

    private var waiting: some View {
        Group {
            readChips
            Text("Asking…").font(Type.body).foregroundColor(t.muted.color)
            Text(m.lastRequest?.disclosure ?? "").font(Type.small).lineSpacing(Type.smallSpacing).foregroundColor(t.muted.color)
        }
    }

    private func answered(_ text: String) -> some View {
        Group {
            readChips
            Text(text).font(Type.body).lineSpacing(Type.bodySpacing).foregroundColor(t.ink.color).fixedSize(horizontal: false, vertical: true)
            HStack { Button(action: m.followUp) { QuietButton(title: "Follow up") }.buttonStyle(.plain); Spacer() }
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
