// Design tokens from START-HERE.md section 4 (style spec v3), as the one place values live.
// Defaults only: Graphite accent, Compact density, Round corners. Panel Solid, hotbar translucent (decisions 20, 35).
import SwiftUI

// A colour kept as numbers so the same value can be drawn and measured for contrast.
struct Swatch {
    let hex: UInt32
    var alpha = 1.0
    var color: Color { Color(.sRGB, red: Double((hex >> 16) & 255) / 255, green: Double((hex >> 8) & 255) / 255, blue: Double(hex & 255) / 255, opacity: alpha) }
    var rgb: (Double, Double, Double) { (Double((hex >> 16) & 255) / 255, Double((hex >> 8) & 255) / 255, Double(hex & 255) / 255) }
}

struct Tokens {
    let dark: Bool
    private func pick(_ d: Swatch, _ l: Swatch) -> Swatch { dark ? d : l }
    var desk: Swatch { pick(.init(hex: 0x0A0B0D), .init(hex: 0xD5D9E0)) }
    var page: Swatch { pick(.init(hex: 0x141517), .init(hex: 0xFFFFFF)) }
    var chrome: Swatch { pick(.init(hex: 0x1B1C1F), .init(hex: 0xF1F2F5)) }
    var chromeBorder: Swatch { pick(.init(hex: 0x2A2C31), .init(hex: 0xDDE0E6)) }
    var panel: Swatch { pick(.init(hex: 0x17181B), .init(hex: 0xFFFFFF)) }
    var ink: Swatch { pick(.init(hex: 0xECEDEF), .init(hex: 0x1C1E21)) }
    var bodyOnPage: Swatch { pick(.init(hex: 0xC9CDD4), .init(hex: 0x2B2F36)) }
    var muted: Swatch { pick(.init(hex: 0xA3A9B4), .init(hex: 0x5C6370)) }
    var line: Swatch { pick(.init(hex: 0xFFFFFF, alpha: 0.09), .init(hex: 0x14161A, alpha: 0.10)) }
    var lineStrong: Swatch { pick(.init(hex: 0xFFFFFF, alpha: 0.16), .init(hex: 0x14161A, alpha: 0.18)) }
    var soft: Swatch { pick(.init(hex: 0xFFFFFF, alpha: 0.06), .init(hex: 0x14161A, alpha: 0.05)) }
    var selectedSegment: Swatch { pick(.init(hex: 0xFFFFFF, alpha: 0.14), .init(hex: 0xFFFFFF)) }
    var shadow: Swatch { pick(.init(hex: 0x000000, alpha: 0.55), .init(hex: 0x14161A, alpha: 0.18)) }
    var warning: Swatch { pick(.init(hex: 0xF2A65A), .init(hex: 0xA44A00)) }
    var accentButton: Swatch { pick(.init(hex: 0xECEDEF), .init(hex: 0x1C1E21)) }
    var onAccent: Swatch { pick(.init(hex: 0x16171A), .init(hex: 0xFFFFFF)) }
    var link: Swatch { pick(.init(hex: 0xECEDEF), .init(hex: 0x1C1E21)) }
    var selectionTint: Swatch { pick(.init(hex: 0x3A3E46), .init(hex: 0xE4E6EA)) }
    var hotbarTint: Double { 0.90 }  // decision 35: not fixed yet; 90% and 85% both passed contrast in Stage 1d
}

// Shape and spacing (Round corners, Compact density).
enum Shape {
    static let panelWidth = 340.0
    static let panelRadius = 28.0
    static let padding = 14.0
    static let gap = 12.0
    static let innerRadius = panelRadius - padding         // blocks inside the panel: 14
    // A block inside such a block. The spec's nested rule (radius - 12, minimum 4) gave square-looking corners; the user found them
    // too edgy next to the 14 pt block and the pill chips (S2, 23 Nov 2026), so this is rounder than the spec: 10.
    static let innerInnerRadius = 10.0
    static let hit = 44.0                                  // every control's touch/click height
}

// Type: two sizes and two weights in the panel. lineSpacing = wanted line height minus the font's natural height.
// shortcut: system font stands in for Inter (not installed); line heights are approximate, not measured.
enum Type {
    static let body = Font.system(size: 13)
    static let bodyMedium = Font.system(size: 13, weight: .medium)
    static let small = Font.system(size: 12)
    static let smallMedium = Font.system(size: 12, weight: .medium)
    static let mono = Font.system(size: 12, design: .monospaced)
    static let bodySpacing = 4.5   // 13/20
    static let smallSpacing = 3.7  // 12/18
}

private struct TokensKey: EnvironmentKey { static let defaultValue = Tokens(dark: true) }
extension EnvironmentValues { var tokens: Tokens { get { self[TokensKey.self] } set { self[TokensKey.self] = newValue } } }

// Interaction state of a control, injected by PanelButtonStyle so each component picks its own look (Stage 2b).
enum ControlState { case normal, hover, pressed, focused }
private struct ControlStateKey: EnvironmentKey { static let defaultValue = ControlState.normal }
private struct ControlFocusedKey: EnvironmentKey { static let defaultValue = false }   // keyboard focus, independent of hover/pressed
private struct ForcedStateKey: EnvironmentKey { static let defaultValue: ControlState? = nil }   // only the `states` artboard sets it
extension EnvironmentValues {
    var controlState: ControlState { get { self[ControlStateKey.self] } set { self[ControlStateKey.self] = newValue } }
    var controlFocused: Bool { get { self[ControlFocusedKey.self] } set { self[ControlFocusedKey.self] = newValue } }
    var forcedControlState: ControlState? { get { self[ForcedStateKey.self] } set { self[ForcedStateKey.self] = newValue } }
}
