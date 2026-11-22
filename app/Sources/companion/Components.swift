// Components, each built only from Tokens, Shape and Type.
import SwiftUI

enum Mode { case help, research }

struct PanelShell<Content: View>: View {
    @Environment(\.tokens) var t
    var shadow = true
    @ViewBuilder var content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: Shape.gap) { content }
            .padding(Shape.padding)
            .frame(width: Shape.panelWidth, alignment: .topLeading)
            // solid, decision 35; the shadow belongs to the shape only, not to the text and blocks inside it
            .background(RoundedRectangle(cornerRadius: Shape.panelRadius, style: .continuous).fill(t.panel.color)
                .shadow(color: shadow ? t.shadow.color : .clear, radius: 28, x: 0, y: 16))
            .overlay(RoundedRectangle(cornerRadius: Shape.panelRadius, style: .continuous).strokeBorder(t.lineStrong.color, lineWidth: 1))
    }
}

struct ModeSwitch: View {
    @Environment(\.tokens) var t
    var mode: Mode
    private func segment(_ name: String, _ selected: Bool, _ label: String) -> some View {
        ZStack {
            if selected {
                Circle().fill(t.selectedSegment.color).frame(width: 34, height: 34)
                    .shadow(color: t.dark ? .clear : Color.black.opacity(0.12), radius: 2, y: 1)
            }
            Image(systemName: name).font(.system(size: 15)).foregroundColor(selected ? t.ink.color : t.muted.color)
        }
        .frame(width: 34, height: 34)
        .accessibilityLabel(label)
    }
    var body: some View {
        HStack(spacing: 0) {
            segment("bolt", mode == .help, "Help now")
            segment("magnifyingglass", mode == .research, "Research")
        }
        .padding(2)
        .background(Capsule().fill(t.soft.color))
        .frame(height: Shape.hit)  // the 44 pt row the track sits in (hit areas overlap the neighbour in the final app)
    }
}

struct IconButton: View {
    @Environment(\.tokens) var t
    @Environment(\.controlState) var state
    var system: String
    var body: some View {
        Image(systemName: system).font(.system(size: 16)).foregroundColor(state == .normal ? t.muted.color : t.ink.color)
            .frame(width: 34, height: 34)
            .background(Circle().fill(state == .hover ? t.soft.color : state == .pressed ? t.line.color : .clear))
            .modifier(FocusRing(shape: Circle()))
            .frame(width: Shape.hit, height: Shape.hit).contentShape(Rectangle())
    }
}

struct PanelHeader: View {
    var mode: Mode
    var attach = true
    var body: some View {
        HStack(spacing: 0) {
            ModeSwitch(mode: mode)
            Spacer()
            if attach { IconButton(system: "paperclip").padding(.trailing, -10) }  // user S2 note 23 Nov: nearer the minus; hit areas overlap by 10 pt, as the mode switch does
            IconButton(system: "minus")
        }
    }
}

struct SourceRow: View {
    @Environment(\.tokens) var t
    var title: String, app: String
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "globe").font(.system(size: 12)).foregroundColor(t.muted.color)
            (Text(title).foregroundColor(t.ink.color) + Text(" · \(app)").foregroundColor(t.muted.color)).font(Type.small)
        }
        .padding(.bottom, 4)
    }
}

struct PassageBlock: View {
    @Environment(\.tokens) var t
    var text: String
    var body: some View {
        Text(text).font(Type.body).lineSpacing(Type.bodySpacing).foregroundColor(t.ink.color)
            .padding(.vertical, 10).padding(.horizontal, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: Shape.innerInnerRadius, style: .continuous).fill(t.selectionTint.color))
    }
}

struct SoftBlock<Content: View>: View {
    @Environment(\.tokens) var t
    @ViewBuilder var content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: 8) { content }
            .padding(12).frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: Shape.innerRadius, style: .continuous).fill(t.soft.color))
    }
}

// Expandable chip: 44 high, 0 × 14 padding, hairline border, chevron.
struct ExpandChip: View {
    @Environment(\.tokens) var t
    @Environment(\.controlState) var state
    var label: String, icon: String, open = false
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon).font(.system(size: 12))
            Text(label).font(Type.small)
            Image(systemName: open ? "chevron.up" : "chevron.down").font(.system(size: 12))
        }
        .foregroundColor(state == .normal ? t.muted.color : t.ink.color).padding(.horizontal, 14).frame(height: Shape.hit)
        .background(Capsule().fill(state == .hover ? t.soft.color : state == .pressed ? t.line.color : .clear))
        .overlay(Capsule().strokeBorder(t.line.color, lineWidth: 1))
        .modifier(FocusRing(shape: Capsule()))
        .contentShape(Capsule())
    }
}

// Read-only chip: 6 × 12 padding, hairline border, 12 px.
struct ReadChip: View {
    @Environment(\.tokens) var t
    var icon: String, text: String, detail: String? = nil
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon).font(.system(size: 12)).foregroundColor(t.muted.color)
            if let detail { (Text(text).foregroundColor(t.ink.color) + Text(" · \(detail)").foregroundColor(t.muted.color)).font(Type.small) }
            else { Text(text).font(Type.small).foregroundColor(t.muted.color) }
        }
        .frame(height: 18)
        .padding(.vertical, 6).padding(.horizontal, 12)
        .overlay(Capsule().strokeBorder(t.line.color, lineWidth: 1))
    }
}

struct AttachedRow: View {
    @Environment(\.tokens) var t
    var name: String
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "doc").font(.system(size: 12)).foregroundColor(t.muted.color)
            (Text(name).foregroundColor(t.ink.color) + Text(" · whole file").foregroundColor(t.muted.color)).font(Type.small)
            Spacer()
            Image(systemName: "xmark").font(.system(size: 12)).foregroundColor(t.muted.color)
        }
        .padding(.horizontal, 14).frame(height: Shape.hit)
        .overlay(Capsule().strokeBorder(t.line.color, lineWidth: 1))
    }
}

struct QuestionField: View {
    @Environment(\.tokens) var t
    var text: String, focused = true
    var body: some View {
        Text(text).font(Type.body).lineSpacing(Type.bodySpacing).foregroundColor(t.ink.color)
            .padding(.vertical, 12).padding(.horizontal, 14)
            .frame(maxWidth: .infinity, minHeight: 64, alignment: .topLeading)
            .background(RoundedRectangle(cornerRadius: Shape.innerRadius, style: .continuous).fill(t.soft.color))
            .overlay(RoundedRectangle(cornerRadius: Shape.innerRadius, style: .continuous).strokeBorder(focused ? t.link.color : t.line.color, lineWidth: 1))
            .accessibilityLabel("Ask about this")
    }
}

struct PrimaryButton: View {
    @Environment(\.tokens) var t
    @Environment(\.controlState) var state
    @Environment(\.isEnabled) var enabled
    var title: String
    var body: some View {
        // Hover and pressed are the accent fill at 88% and 76% (a tint of an existing token, not a new colour); disabled is 40% and ignores hover.
        Text(title).font(Type.bodyMedium).foregroundColor(t.onAccent.color)
            .padding(.horizontal, 22).frame(height: Shape.hit).background(Capsule().fill(t.accentButton.color))
            .opacity(!enabled ? 0.4 : state == .hover ? 0.88 : state == .pressed ? 0.76 : 1)
            .modifier(FocusRing(shape: Capsule().inset(by: -3)))
            .contentShape(Capsule())
    }
}

// Quiet button at the left end of a row: pulled 14 pt outward so its text lines up with the panel's text edge.
struct QuietButton: View {
    @Environment(\.tokens) var t
    @Environment(\.controlState) var state
    var title: String
    var body: some View {
        Text(title).font(Type.body).foregroundColor(state == .normal ? t.muted.color : t.ink.color)
            .padding(.horizontal, 14).frame(height: Shape.hit)
            .background(Capsule().fill(state == .pressed ? t.line.color : .clear).padding(.leading, 6))   // keeps the pill off the panel border
            .modifier(FocusRing(shape: Capsule().inset(by: 4)))
            .contentShape(Rectangle())
            .padding(.leading, -14)
    }
}

// The disclosure line, led by a small outbound arrow: this text leaves the Mac (the product's own signature detail).
struct DisclosureText: View {
    @Environment(\.tokens) var t
    var text: String
    var body: some View {
        HStack(alignment: .top, spacing: 6) {
            if !text.isEmpty { Image(systemName: "arrow.up.right").font(.system(size: 12)).foregroundColor(t.muted.color).frame(height: 18) }
            Text(text).font(Type.small).lineSpacing(Type.smallSpacing).foregroundColor(t.muted.color).frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

struct DisclosureRow: View {
    var text: String, button: String
    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            DisclosureText(text: text)
            PrimaryButton(title: button)
        }
    }
}

// The explanation text with inline code pills.
// shortcut: SwiftUI cannot draw rounded padded pills inside running text; code runs get a flat tint and padding spaces. Upgrade: custom text layout.
struct CodeText: View {
    @Environment(\.tokens) var t
    var parts: [(String, Bool)]  // (text, isCode)
    var body: some View {
        var s = AttributedString()
        for (text, code) in parts {
            if code {
                var c = AttributedString("\u{2009}\(text)\u{2009}")
                c.font = Type.mono; c.backgroundColor = t.soft.color; c.foregroundColor = t.ink.color
                s += c
            } else {
                var c = AttributedString(text); c.font = Type.body; c.foregroundColor = t.ink.color; s += c
            }
        }
        return Text(s).lineSpacing(Type.bodySpacing)
    }
}

// The research bar ("hotbar"): 340 × 52, fully round, translucent (decision 35).
struct Hotbar: View {
    @Environment(\.tokens) var t
    var title: String, status: String
    var body: some View {
        HStack(spacing: 8) {
            VStack(spacing: 2) { ForEach(0..<3) { _ in HStack(spacing: 2) { Circle().frame(width: 3, height: 3); Circle().frame(width: 3, height: 3) } } }
                .foregroundColor(t.muted.color).frame(width: 12)  // drag grip
            Circle().strokeBorder(t.ink.color, lineWidth: 2).frame(width: 10, height: 10)  // ring = running
            VStack(alignment: .leading, spacing: 1) {
                Text(title).font(Type.bodyMedium).foregroundColor(t.ink.color)
                Text(status).font(Type.small).foregroundColor(t.muted.color)
            }
            Spacer()
            IconButton(system: "chevron.down")
        }
        .padding(.leading, 12).padding(.trailing, 4)
        .frame(width: Shape.panelWidth, height: 52)
        .background(Capsule().fill(Color(.sRGB, red: t.panel.rgb.0, green: t.panel.rgb.1, blue: t.panel.rgb.2, opacity: t.hotbarTint)))
        .background(Capsule().fill(.ultraThinMaterial).shadow(color: t.shadow.color, radius: 16, y: 8))  // material behind the tint
        .overlay(Capsule().strokeBorder(t.lineStrong.color, lineWidth: 1))
    }
}

// Hover, pressed and keyboard focus for every clickable control. No animation, no new colours (soft and selectedSegment tokens).
struct PanelButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View { PanelButtonBody(configuration: configuration) }
}
private struct PanelButtonBody: View {
    let configuration: ButtonStyleConfiguration
    @Environment(\.isFocused) var focused
    @Environment(\.forcedControlState) var forced
    @State private var hovering = false
    var body: some View {
        // Hover and pressed are one state; keyboard focus is separate, so a focused control under the mouse keeps its ring.
        let shown: ControlState = forced == .focused ? .normal : (forced ?? (configuration.isPressed ? .pressed : hovering ? .hover : .normal))
        configuration.label
            .environment(\.controlState, shown)
            .environment(\.controlFocused, forced == .focused || (forced == nil && focused))
            .onHover { hovering = $0 }
    }
}

// The focus ring: a 2 pt ring in the link colour, only in the focused state.
struct FocusRing<S: SwiftUI.Shape>: ViewModifier {
    @Environment(\.tokens) var t
    @Environment(\.controlFocused) var focused
    var shape: S
    func body(content: Content) -> some View {
        content.overlay(shape.stroke(t.link.color, lineWidth: 2).opacity(focused ? 1 : 0))
    }
}
