// Artboards: 1440 × 900 mock Safari page with the panel or bar placed as on the canvas screens.
import SwiftUI

struct MockPage: View {
    @Environment(\.tokens) var t
    var selected = true
    var body: some View {
        ZStack(alignment: .topLeading) {
            t.desk.color
            RoundedRectangle(cornerRadius: 12).fill(t.page.color).frame(width: 1400, height: 860).offset(x: 20, y: 20)
            // browser chrome
            VStack(spacing: 0) {
                ZStack {
                    t.chrome.color
                    HStack(spacing: 8) { ForEach(0..<3) { _ in Circle().fill(t.chromeBorder.color).frame(width: 12, height: 12) } }
                        .frame(maxWidth: .infinity, alignment: .leading).padding(.leading, 39)
                    Text("Safari · Market analysis — draft").font(.system(size: 12.5)).foregroundColor(t.muted.color)
                        .frame(width: 519, height: 29).background(RoundedRectangle(cornerRadius: 6).fill(t.panel.color))
                        .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(t.chromeBorder.color, lineWidth: 1))
                        .position(x: 566.5 - 20, y: 26)
                }
                .frame(width: 1400, height: 53)
                Rectangle().fill(t.chromeBorder.color).frame(width: 1400, height: 1)
                Spacer()
            }
            .frame(width: 1400, height: 860).clipShape(RoundedRectangle(cornerRadius: 12)).offset(x: 20, y: 20)
            // page content
            VStack(alignment: .leading, spacing: 0) {
                Text("Working document · illustrative text").font(.system(size: 12)).foregroundColor(t.muted.color).frame(height: 18)
                Text("Understanding small-business adoption").font(.system(size: 34, weight: .bold)).lineSpacing(1.5)
                    .foregroundColor(t.ink.color).frame(width: 560, alignment: .leading).padding(.top, 18)  // narrower than the body so it wraps like the canvas with Inter
                para("Our analysis considers how smaller businesses decide whether to introduce a new service. Adoption depends on the benefits they expect and the effort involved in getting started.").padding(.top, 20)
                Text(selectedSentence).font(.system(size: 17)).frame(height: 28).padding(.top, 20)
                para("The research question is whether this assumption is well supported, and which conditions might weaken it. Continue reading or writing while the assistant works.").padding(.top, 20)
            }
            .offset(x: 117, y: 127)
        }
        .frame(width: 1440, height: 900, alignment: .topLeading)
    }
    var selectedSentence: AttributedString {
        var a = AttributedString("Small businesses will adopt this service primarily because it saves time.")
        a.foregroundColor = t.bodyOnPage.color
        if selected { a.backgroundColor = t.selectionTint.color }
        return a
    }
    func para(_ s: String) -> some View {
        Text(s).font(.system(size: 17)).lineSpacing(7.5).foregroundColor(t.bodyOnPage.color).frame(width: 640, alignment: .leading)
    }
}

struct Artboard: View {
    var name: String, dark: Bool
    var body: some View {
        let t = Tokens(dark: dark)
        ZStack(alignment: .topLeading) {
            MockPage(selected: name == "main").environment(\.tokens, t)
            Group {
                switch name {
                case "hotbar": Hotbar(title: "Test the adoption assumption", status: "Researching").padding(.top, 72)
                case "details": PanelDetails().padding(.top, 85)
                case "model-picker": HelpPanelView(m: HelpModel.preview(.asking), openPicker: true).padding(.top, 85)
                case "states": PanelStates().padding(.top, 85)
                case "help-ask": HelpPanelView(m: HelpModel.preview(.asking, open: true)).padding(.top, 85)
                case "help-answer": HelpPanelView(m: HelpModel.preview(.answered("Stand-in answer. No AI was called and nothing left this Mac. The provider received your question (23 characters) and the passage (82 characters)."))).padding(.top, 85)
                case "explain": VStack(alignment: .leading, spacing: 8) { Hotbar(title: "Test the adoption assumption", status: "Researching"); PanelExplain() }.padding(.top, 72)
                default: PanelMain().padding(.top, 85)
                }
            }
            .padding(.leading, 1073).environment(\.tokens, t)
        }
        .frame(width: 1440, height: 900, alignment: .topLeading)
    }
}

// Screen 01 Main: share context and ask (Research).
struct PanelMain: View {
    var body: some View {
        PanelShell {
            PanelHeader(mode: .research)
            SoftBlock {
                SourceRow(title: "Market analysis — draft", app: "Safari")
                PassageBlock(text: "Small businesses will adopt this service primarily because it saves time.")
                ExpandChip(label: "Surrounding text", icon: "doc")
            }
            QuestionField(text: "Find evidence that challenges this assumption.")
            DisclosureRow(text: "Sent to cloud AI: your question and this passage.", button: "Start")
        }
    }
}

// Screen 03 Sidebar-details: surrounding text expanded, one attached file.
struct PanelDetails: View {
    @Environment(\.tokens) var t
    var body: some View {
        PanelShell {
            PanelHeader(mode: .research)
            SoftBlock {
                SourceRow(title: "Market analysis — draft", app: "Safari")
                Text("Our analysis considers how smaller businesses decide whether to introduce a new service. Adoption depends on the benefits they expect and the effort involved in getting started.").font(Type.body).lineSpacing(Type.bodySpacing).foregroundColor(t.muted.color)
                PassageBlock(text: "Small businesses will adopt this service primarily because it saves time.")
                Text("The research question is whether this assumption is well supported, and which conditions might weaken it.").font(Type.body).lineSpacing(Type.bodySpacing).foregroundColor(t.muted.color)
                ExpandChip(label: "Surrounding text", icon: "doc", open: true)
            }
            AttachedRow(name: "[ATTACHED FILE NAME]")
            QuestionField(text: "Find evidence that challenges this assumption.", focused: false)
            DisclosureRow(text: "Sent to cloud AI: your question, this passage with its surrounding text, and 1 file.", button: "Start")
        }
    }
}

// Screen C2 Explain (Help now): what was read, a short explanation, "Read, not run."
struct PanelExplain: View {
    @Environment(\.tokens) var t
    var body: some View {
        PanelShell {
            PanelHeader(mode: .help, attach: false)
            HStack(spacing: 8) {
                ReadChip(icon: "terminal", text: "Error")
                ReadChip(icon: "doc", text: "scores.py", detail: "lines 1–5")
            }
            CodeText(parts: [("len(scores)", true), (" is 0 because ", false), ("week_scores", true), (" is empty (line 7), and Python cannot divide by zero. ", false), ("average()", true), (" has no rule for an empty list.", false)])
            Text("Read, not run.").font(Type.small).foregroundColor(t.muted.color).padding(.top, -5)
            HStack { QuietButton(title: "Follow up"); Spacer(); PrimaryButton(title: "Show change") }
        }
    }
}

// Every clickable control in each interaction state, forced (a screenshot cannot hover): normal, hover, pressed, keyboard focus.
struct PanelStates: View {
    @Environment(\.tokens) var t
    private let states: [(String, ControlState)] = [("Normal", .normal), ("Hover", .hover), ("Pressed", .pressed), ("Focus", .focused)]
    private func cell<C: View>(_ st: ControlState, _ content: () -> C) -> some View {
        Button(action: {}) { content() }.buttonStyle(PanelButtonStyle()).environment(\.forcedControlState, st)
    }
    var body: some View {
        PanelShell {
            ForEach(states, id: \.0) { name, st in
                VStack(alignment: .leading, spacing: 8) {
                    Text(name).font(Type.small).foregroundColor(t.muted.color)
                    HStack(spacing: 4) {
                        cell(st) { IconButton(system: "minus") }
                        cell(st) { ExpandChip(label: "Surrounding text", icon: "doc") }
                    }
                    HStack(spacing: 12) {
                        cell(st) { QuietButton(title: "Follow up") }
                        Spacer()
                        cell(st) { PrimaryButton(title: "Ask") }
                    }
                }
            }
        }
    }
}
