# Build prompt — Stage 1f: capture on real Safari sites (throwaway spike)

Written 15 Dec 2026 by Claude Code (Opus 5.5, planner role). Starting a session with this prompt is the user's authorization for Stage 1f only, once they say yes in conversation. Runs under decisions 30 and 32 (autonomous within the stage; automatic Codex review, at most two rounds).

## Why this test exists

Decision 47: the companion must read everything shown in Safari, including canvas-drawn pages such as Google Docs. Stage 1e passed only on a fixed local test page, so "reliable" was never checked on real sites. The user also finds the captured passage hard to read (a Google results page came back as one line per fragment, with button labels such as "Comments" and "Images" mixed in). This spike answers: which real sites can be read, by which method, and whether the page structure needed for a readable passage can be captured. Safari only; other browsers come later.

## Before you start

1. Read `AGENTS.md`, `START-HERE.md`, `DECISIONS.md` (especially 31, 33, 36, 47) and the newest `AI-NOTES.md` entries.
2. `git switch main`, then `git switch -c stage-1f`. Commit only there. Never merge, push, reset or rebase.

## Build

In `spikes/1f-real-sites/` (copy what you need from `spikes/1e-fullpage/`; spikes stay independent):

1. **Three capture methods**, each run on the current Safari selection and the whole page:
   - A. Accessibility, as in 1e, plus the **role of each piece** (heading, link, button, list item, paragraph) so structure can be kept.
   - B. Copy fallback: press ⌘C for the user, read the clipboard, then **restore what was on the clipboard before**. Never lose the user's clipboard.
   - C. On-device screen text recognition (Apple's Vision framework) of the Safari window only, never the companion's panel. Nothing leaves the Mac.
2. **A record mode** (`swift run realsites --record <name>`): with the user's chosen page open and text selected, runs A, B and C and saves the results and timings to `out/<name>/` (git-ignored). The user drives the pages, since many need their own login.
3. **A cleaned view** for each capture, to answer the formatting question: drop interface labels (buttons, menu items), join lines broken mid-sentence, collapse repeated lines and blank runs, keep headings, list items and links (title plus site). Keep the raw text next to it; cleaning must never hide text the user selected.

## Sites to check (the user opens each; S2 stop for each login)

| # | Site | Question |
|---|---|---|
| R1 | Google search results | Can results be kept as title + site, without button labels? |
| R2 | Google Docs, screen-reader support off | Does any method read the document text? |
| R3 | Google Docs, screen-reader support on (Tools → Accessibility) | Does Accessibility read it then? |
| R4 | Gmail, one open email | Body only, without the inbox around it? |
| R5 | A long article (for example Wikipedia) | Headings and paragraphs kept? |
| R6 | A PDF opened in Safari | Is the text readable, or only an image? |
| R7 | YouTube video page | Title and description, without comments and suggestions? |
| R8 | One site the user picks | Anything else they use daily |

For each: A / B / C each PASS / PARTIAL / FAIL, time per capture, and whether the cleaned view is easier to read.

## Stop points (wait for the user)

- S1: a macOS permission (Screen Recording for C; Accessibility is already granted).
- S2: each site that needs the user's login or eyes, and the readability judgement of the cleaned view.
- S3: if no method reads R2 or R3, stop and explain; do not build anything beyond the spike.

## Finish (plain language, teaching)

1. The site × method table with evidence.
2. A recommended capture order (for example A, then B, then C) and what each costs (clipboard use, Screen Recording permission, speed, misreads).
3. Side-by-side raw vs cleaned for two sites, and a recommendation for how the panel should show the passage (also see the design note below).
4. What you verified, what only the user verified, what nobody verified, what you skipped.
5. One reusable lesson in a sentence.

Design note (proposal, decide after the spike): the panel shows the cleaned passage capped at about 8 lines with "Show more", and the original text one tap away. The panel frame stays fixed and only the content scrolls, which also fixes the disappearing top border (Live.swift:19).

Then append to `AI-NOTES.md` and run the Codex review per decision 32. Do not merge and do not start another stage.

## Added 16 Dec 2026: Chrome and Opera

The user asked to include Chrome and Opera in this stage (decision 47: other browsers wanted). The tool now reads whichever of Safari, Chrome or Opera is in front when the shortcut is pressed. For Chrome and Opera (both built on Chromium) it first switches on their full accessibility tree (`AXManualAccessibility`, falling back to `AXEnhancedUserInterface`). Copy (B) and screen text (C) work unchanged. Repeat at least R1 (Google search), R2/R3 (Google Docs) and R5 (article) in Chrome, named for example `R1-google-chrome`; Opera the same once it is installed (it was not installed on 16 Dec 2026).
