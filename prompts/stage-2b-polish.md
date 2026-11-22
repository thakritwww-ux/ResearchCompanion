# Build prompt — Stage 2b: polish pass from the unslop review (no behaviour change)

Written 23 Nov 2026 by Claude Code (Builder). Authorization: the user ran the `unslop` skill on the panel screens (23 Nov 2026), received an audit and six proposed items, and answered "i agree with all the suggestions actually". Read as: my recommendations, i.e. items 1, 2, 3 and 5 accepted, item 4 resolved to the spec's 20 pt line pitch (my stated example), item 6 (the globe icon) skipped as recommended. Runs under decisions 30 and 32 on branch `stage-2b-polish`. This authorizes this polish pass only; Stage 4 and 3b are not started.

## Constraints from the user (unchanged)

Keep the tokens in `START-HERE.md` section 4 and decisions 20 and 35 (solid panel, translucent hotbar, Graphite accent, Compact density, Round corners). Text contrast stays at 4.5:1 or better; controls stay at least 44 pt. No new colours, gradients, glows, generated images or hero visuals; no animation; system font stays. Do not change behaviour.

## Items

1. Hover, pressed and keyboard-focus states for the icon buttons, chips, primary and quiet buttons (soft-surface step and a focus ring from existing tokens; no animation). Also make the whole chip, primary and quiet button clickable, not only their outline or text.
2. Show the source row (page title and app) in the waiting and answered views.
3. Small icon sizes: the 11 pt chevron and × become 12 pt.
4. The "Surrounding text" paragraphs use the spec's 13/20 line pitch instead of the 18 read from the canvas image.
5. A small outbound-arrow icon at the start of the disclosure line.
6. Skipped: globe icon swap.

## Stop points

S2: the user compares before and after (and tries hover and keyboard focus, which cannot be driven from a screenshot).

## Finish

Per item: done / partial, with evidence; the contrast check; what was verified by whom; one reusable lesson. Append to `AI-NOTES.md`, one design-checker pass, then `python3 scripts/milestone_review.py prompts/stage-2b-polish.md` (decision 32). Do not merge.
