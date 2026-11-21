# Build prompt — Stage 1d: frosted look over real pages (throwaway spike)

Written 22 Nov 2026 by Claude Code (Builder), from the Stage 1d line in `scope-checkpoint-and-build-plan.md`. Authorization: the user answered "a" (authorize 1d now) to Claude's question in conversation on 22 Nov 2026. Runs under decisions 30 and 32 on branch `stage-1d`. This authorizes 1d only.

## Question

Does the frosted panel (decision 20; style spec: panel tint 90% over system blur) keep text at 4.5:1 or better over any page behind it (approved 18 Nov)? Retires feasibility risk 8 in `START-HERE.md`.

## Build (in `spikes/1d-look/`, independent of other spikes)

1. A non-activating floating panel (as in 1a) with a system blur material under a 90% tint, dark and light theme, sample text in ink, muted and warning colours from the style spec. Solid when macOS "Reduce Transparency" is on.
2. `swift run look --measure`: puts the panel over three backdrops (white, near-black, busy), takes screenshots of that region only, and computes the worst-case contrast of each text colour against the pixels behind it. Prints PASS/FAIL per case. Saves the screenshots.
3. Three local pages in Safari (`pages/white.html`, `dark.html`, `busy.html`) and the ⌃⌥Space shortcut for the user's eyes (S2).

## Not in scope

Panel shape (28 px radius, nested radii), Inter font, bar, motion, any capture or AI call. Those are Stage 2.

## Stop points

- S1: Screen Recording permission, if the screenshots cannot see the spike's own windows.
- S2: the user judges the look over the three pages in Safari.

## Finish

Case table (PASS/FAIL, numbers), what was verified by whom, what to change in the style spec if anything fails, one reusable lesson. Append to `AI-NOTES.md`, then run the Codex review per decision 32 (`python3 scripts/milestone_review.py prompts/stage-1d-frosted-look.md`). Do not merge or start Stage 2.
