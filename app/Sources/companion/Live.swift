// The live app: ⌃⌥Space captures the front Safari selection, then shows a non-activating floating panel.
import AppKit
import Carbon.HIToolbox
import Combine
import SwiftUI

// Can take typing without activating the app, so Safari stays the front app and keeps its selection (Stage 1a).
final class FloatingPanel: NSPanel { override var canBecomeKey: Bool { true } }

struct LiveRoot: View {
    @Environment(\.colorScheme) var scheme
    @ObservedObject var model: HelpModel
    var onHide: () -> Void
    var body: some View {
        // Content taller than the screen scrolls instead of pushing the question and Ask off screen.
        let card = HelpPanelView(m: model, onHide: onHide).environment(\.tokens, Tokens(dark: scheme == .dark))
        ViewThatFits(in: .vertical) {
            card
            ScrollView(.vertical, showsIndicators: false) { card }
        }
        .frame(maxHeight: model.maxHeight)
        .padding(.horizontal, 24).padding(.top, 8).padding(.bottom, 44)   // room for the shadow
        .fixedSize(horizontal: true, vertical: false)
    }
}

@MainActor
final class PanelController {
    let panel = FloatingPanel(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
    let model = HelpModel()
    private var host: NSHostingView<LiveRoot>!
    private var sink: AnyCancellable?
    private var follow: Timer?   // runs only while the panel is visible (decision 38)

    init() {
        panel.isFloatingPanel = true; panel.level = .floating; panel.hidesOnDeactivate = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.backgroundColor = .clear; panel.isOpaque = false; panel.hasShadow = false
        host = NSHostingView(rootView: LiveRoot(model: model, onHide: { [weak self] in self?.hide() }))
        panel.contentView = host
        // Resize the window to the content after every state change (a window bigger than the card would eat clicks).
        sink = model.objectWillChange.sink { [weak self] in DispatchQueue.main.async { self?.fit() } }
    }

    func toggle() {
        if panel.isVisible { hide(); return }
        model.show(captureSafari())   // read BEFORE showing, while Safari still has the selection
        fit()
        panel.orderFrontRegardless()
        panel.makeKey()
        model.focusTick += 1
        follow = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { guard let self, self.panel.isVisible else { return }; self.model.refresh(captureSafari()) }
        }
    }
    func hide() { follow?.invalidate(); follow = nil; panel.orderOut(nil) }

    private func fit() {
        let size = host.fittingSize
        let screen = NSScreen.screens.first { NSMouseInRect(NSEvent.mouseLocation, $0.frame, false) } ?? NSScreen.main!
        let a = screen.visibleFrame
        let cap = Double(a.height) - 52 - 16   // shadow padding and a top margin
        if abs(model.maxHeight - cap) > 0.5 { model.maxHeight = cap; return }   // the resize is redone after the view updates
        panel.setFrame(NSRect(x: a.maxX - size.width, y: a.maxY - size.height, width: size.width, height: size.height), display: true)
    }
}

var liveController: PanelController?

@MainActor func runLive() {
    let app = NSApplication.shared
    app.setActivationPolicy(.accessory)
    let c = PanelController()
    liveController = c
    var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
    InstallEventHandler(GetApplicationEventTarget(), { _, _, _ in DispatchQueue.main.async { liveController?.toggle() }; return noErr }, 1, &spec, nil, nil)
    var hotKey: EventHotKeyRef?
    let st = RegisterEventHotKey(UInt32(kVK_Space), UInt32(controlKey | optionKey), EventHotKeyID(signature: OSType(0x52434F4D), id: 1), GetApplicationEventTarget(), 0, &hotKey)
    print(st == noErr ? "Shortcut ⌃⌥Space registered. Stand-in provider: nothing leaves this Mac. Ctrl+C to quit." : "Shortcut NOT registered (status \(st)).")
    print(AXIsProcessTrusted() ? "Accessibility: granted." : "Accessibility: NOT granted for the app running this program (System Settings > Privacy & Security > Accessibility).")
    app.run()
}
