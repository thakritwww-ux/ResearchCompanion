# Build prompt — Stage 2: the real panel, no AI

Written 22 Nov 2026 by Claude Code (Builder), from the Stage 2 line in `scope-checkpoint-and-build-plan.md`. Authorization: the user answered "yeah i meant go to stage two" in conversation on 22 Nov 2026 (after decision 36). Runs under decisions 30 and 32 on branch `stage-2`. This authorizes Stage 2 only; the user also said the hotbar tint is decided later, "once we have a better visualization" (decision 35 leaves it open).

## Question

Can the confirmed design tokens (style spec, `START-HERE.md` section 4) become real SwiftUI that matches the canvas screens, in dark and light, with fixed sample content and no AI? Learning goal: how design tokens become code.

## Build (in `app/`, a Swift package; the first non-throwaway code, but still no capture, no network, no AI)

1. `Tokens.swift`: the colour, shape, spacing and type tables from section 4 as one named place, dark and light (Graphite accent, Compact density, Round corners, panel Solid, hotbar translucent: decisions 20, 35).
2. Components, each built from the tokens: panel shell (340 wide, 28 radius, 1 px strong border), mode switch, header icon buttons (44 pt hit area), source row, selected-passage block, expandable chip, question field, attached-file row, disclosure line, primary and quiet buttons (44 pt), inline-code pill, hotbar (340 × 52, translucent).
3. Artboards that mirror canvas screens at 1440 × 900 (mock Safari page behind): `main` (01-Main), `hotbar` (02-Hotbar), `details` (03-Sidebar-details), `explain` (C2-Explain), each with `--theme dark|light`. `swift run companion --artboard main --theme dark` opens a window; `--snapshot out/x.png` saves its image for side-by-side comparison with `design/screens/`.
4. `--measure`: computes the contrast of every text colour against its own background from the token values and prints PASS/FAIL at 4.5:1 (documented numbers, no screenshots needed).
5. The ⌃⌥Space panel itself is not needed in Stage 2 (summon was proved in 1a).

## Not in scope

Capture, Accessibility, shortcut wiring, AI calls, key storage, real task state, the other screens (C1, C3–C6, X1–X7, Stage 6), accent/density/corner Tweaks (defaults only), the Inter font (not installed; the system font stands in), hotbar tint decision, hotbar light theme (undecided in decision 35).

## Stop points

- S1: Screen Recording permission, if snapshots of windows fail.
- S2: the user compares the built screens with the canvas by eye (side-by-side images are produced).

## Finish

Per screen: matches / differs (with the value that differs), what was verified by whom, what to change in the tokens if the build exposed a mistake, one reusable lesson. Append to `AI-NOTES.md`, then the Codex review per decision 32 (`python3 scripts/milestone_review.py prompts/stage-2-real-panel.md`). Use the `design-checker` subagent once at the end. Do not merge and do not start Stage 3.
