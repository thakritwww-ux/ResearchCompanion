# Build prompt — Stage 3a: Help now end to end with a stand-in answer

Written 23 Nov 2026 by Claude Code (Builder), from the Stage 3 line in `scope-checkpoint-and-build-plan.md` and decision 37. Authorization: the user said "start stage three" in conversation on 23 Nov 2026, then chose the Anthropic API as provider and "decide after the stand-in works" for the budget (decision 37). This authorizes **3a only**. Runs under decisions 30 and 32 on branch `stage-3`. 3b (real call, key, spend cap) needs the user's account, budget and a separate yes.

## Question

Can the real app take a Safari selection, show the panel, let the user ask, send exactly what the disclosure line promises to a provider, and show the answer in the C2 layout? Learning goal: what leaves the machine, and why the disclosure line must be computed from the thing that is sent, not written beside it.

## Build (in `app/`; reuse the Stage 1e capture and the Stage 2 components)

1. **Capture:** the 1e Accessibility capture, trimmed to what Stage 3 needs (selection, its paragraph, the page title, the app). Private/undocumented names keep their `shortcut:` comments (decisions 31, 36).
2. **Request and disclosure:** one `HelpRequest` value is the only thing a provider receives (question, passage, optional surrounding text). The disclosure line is computed from that same value. A self-check fails if a field of the request has no disclosure wording, or if the line names something not in the request. Surrounding text is included only when the user expands its chip (canvas: Main vs Sidebar-details).
3. **Provider interface and the stand-in:** a protocol with one method; the stand-in returns a fixed answer after a short delay and never touches the network. No Anthropic code, no key, no URLSession in 3a.
4. **The live app:** `swift run companion` (no `--artboard`) registers ⌃⌥Space, captures the front Safari selection before showing anything, shows a non-activating floating panel (Stage 1a behaviour) in Help now mode: source row, passage, "Surrounding text" chip, editable question field, disclosure line, "Ask" button, then the answer view (chips for what was read, explanation, Follow up). States: asking, waiting, answered, could not read the selection (X2 wording, minimal).
5. Artboards from Stage 2 keep working; add a `help-ask` and `help-answer` artboard so the screens can be compared by eye.

## Not in scope

The real provider call, API key, Keychain, spend counter, model choice (3b); Research mode, the bar's real states, queue, persistence (Stage 5); VS Code (Stage 4); history; streaming; any network access at all.

## Stop points

- S1: macOS permissions (Accessibility for the running app, Screen Recording only for snapshots).
- S2: the user tries it in Safari: select text, ⌃⌥Space, type a question, Ask, read the stand-in answer; and judges the screens.
- S3: if the non-activating panel cannot take typing without breaking the Safari selection, stop and explain the options.

## Finish

Per requirement: works / partial / not, with evidence; what was verified by whom; the disclosure self-check result; one reusable lesson. Append to `AI-NOTES.md`; then `python3 scripts/milestone_review.py prompts/stage-3a-help-now-standin.md` (decision 32). Do not merge, do not start 3b.

## Amendment 23 Nov 2026 (decision 38)

The user asked that the companion read Safari whenever it is open, not only at summon. Added to 3a: while the panel is visible and before Ask, re-read the selection about twice a second and update the passage; Ask freezes it; no reading while hidden; Safari's front window only; no whole-page reading. This came after both Codex rounds and was not reviewed.
