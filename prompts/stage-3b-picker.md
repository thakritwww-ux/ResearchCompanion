# Build prompt — Stage 3b-1: model picker (no provider connected yet)

Written 23 Nov 2026 by Claude Code (Builder). Authorization: the user said "do 3b" (23 Nov 2026), then asked for "an option to choose the model and which LLM ... like a drop down list", shared a reference image (a model dropdown with provider groups, search, checkmark) and asked for it "more minimal like the one in antigravity". Asked which providers and whether to build now, the user chose "Claude + stand-in first" and "Yes, picker UI with the stand-in". Runs under decisions 30 and 32 on branch `stage-3b-picker`. This authorizes the picker interface only. The real Claude call, key storage and spend cap (the rest of 3b) are NOT started: they need the user's Anthropic account, key and spend cap.

## Question

Can the Help now panel let the user choose the model, in a minimal dropdown, and keep the disclosure line truthful about where the text goes? Learning goal: a picker must only offer what can actually work, and what the user sees must name the real destination.

## Build (in `app/`)

1. A model catalog: the stand-in ("This Mac", always available) and three Claude models (Opus 5.5, Sonnet 5.5, Haiku 5.5; ids from the Claude API reference), each belonging to a provider. A Claude model is available only when a key exists; no key can exist yet, so they show greyed as "No key" and cannot be chosen.
2. A quiet model chip under the question field (name and a small chevron) that opens a flat list grouped by provider: heading, rows of 44 pt, a checkmark on the current one. No search, toggles, submenus, logos or "ask for a model" (decisions of this session: more minimal than the reference). The list opens in place inside the panel; Escape closes the list first, then the panel.
3. The choice is remembered between launches (a small local setting; the stand-in if the saved one is not available).
4. The disclosure line names the real destination: "Sent to Anthropic: ..." for Claude, "Not sent anywhere: ..." for the stand-in; derived from the request and the chosen provider, never written beside them. The self-check is extended.
5. A `model-picker` artboard (list open, dark and light) for the eyes.

## Not in scope

Any network call, API key, Keychain, spend counter, ChatGPT or Gemini entries (later steps, each with its own account), search or "More models", per-model settings (effort, thinking), the Research mode.

## Stop points

S2: the user judges the picker by eye and tries it live (open, choose, Escape, relaunch). S1 (for the rest of 3b, later): Anthropic account, key, spend cap.

## Finish

Per item: done / partial with evidence; what was verified by whom; the self-check result; one reusable lesson. Append to `AI-NOTES.md`; one design-checker pass; `python3 scripts/milestone_review.py prompts/stage-3b-picker.md` (decision 32; gpt-6-astra). Do not merge; do not start the real call.
