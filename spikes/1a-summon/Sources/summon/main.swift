// Spike 1a: can a global shortcut show an empty side panel without taking focus from the front app?
// Throwaway code. Shortcut: Control + Option + Space. Run: swift run (from spikes/1a-summon).
import AppKit
import Carbon.HIToolbox

// .accessory = no Dock icon, no menu bar of its own, so the front app's menu bar stays.
NSApplication.shared.setActivationPolicy(.accessory)

// .nonactivatingPanel: the panel can be on screen without this program becoming the active app.
let panel = NSPanel(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel],
                    backing: .buffered, defer: false)
panel.isFloatingPanel = true
panel.level = .floating
panel.hidesOnDeactivate = false  // floating panels hide when their app is inactive; ours never is active
panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]  // also over full-screen apps
panel.backgroundColor = .windowBackgroundColor  // plain colour only so the empty panel is visible
panel.hasShadow = true

func toggle() {
    if panel.isVisible { panel.orderOut(nil); return }
    // shortcut: uses the pointer's screen, not the Safari window's screen; fix if they differ on multi-monitor.
    let screen = NSScreen.screens.first { NSMouseInRect(NSEvent.mouseLocation, $0.frame, false) } ?? NSScreen.main!
    let area = screen.visibleFrame  // excludes menu bar and Dock
    panel.setFrame(NSRect(x: area.maxX - 340, y: area.minY, width: 340, height: area.height), display: true)
    panel.orderFrontRegardless()  // show without activating
}

// Carbon hot key: works without any macOS permission (Accessibility is not needed to *receive* it).
var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
InstallEventHandler(GetApplicationEventTarget(), { _, _, _ in
    DispatchQueue.main.async { toggle() }
    return noErr
}, 1, &spec, nil, nil)
var hotKey: EventHotKeyRef?
let status = RegisterEventHotKey(UInt32(kVK_Space), UInt32(controlKey | optionKey),
                                 EventHotKeyID(signature: OSType(0x52434F4D), id: 1),
                                 GetApplicationEventTarget(), 0, &hotKey)
print(status == noErr ? "Shortcut ⌃⌥Space registered." : "Shortcut NOT registered (status \(status)).")

// Self-check without a key press: `swift run summon --selftest` shows the panel, reports, quits.
if CommandLine.arguments.contains("--selftest") {
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
        toggle()
        print("panel frame:", panel.frame, "visible:", panel.isVisible, "this app active:", NSApp.isActive)
    }
    DispatchQueue.main.asyncAfter(deadline: .now() + 3) { exit(0) }
}

NSApplication.shared.run()
