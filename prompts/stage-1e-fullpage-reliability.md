# Build prompt — Stage 1e: full-page capture and reliability check (throwaway spike)

Written 22 Nov 2026 by Claude (planner, claude.ai). For Claude Code as the Builder in this folder. Starting a session with this prompt is the user's authorization for Stage 1e only (the user said yes to this test in conversation on 22 Nov 2026). Runs under decisions 30 and 32 (autonomous within the stage; automatic Codex review, at most two rounds).

## Why this test exists

The user wants context capture to work **reliably without their help**. Spike 1b showed Accessibility can read the selection and its paragraph, but with known limits (decision 31): undocumented WebKit attribute names, the paragraph lookup needs the selection on screen, multi-paragraph selections return only the first paragraph, and nothing works when focus is in the address bar. This spike answers whether those limits can be removed, and leaves a check that can be re-run without the user.

## Before you start

1. Read `AGENTS.md`, `START-HERE.md`, `DECISIONS.md` (especially 30–32) and the newest `AI-NOTES.md` entries.
2. Use Sonnet with effort high (`/model sonnet`, `/effort high`). Use helper agents sparingly (Pro plan).
3. `git switch -c stage-1e` from `main`. Commit only there. Never merge, push, reset or rebase.

## Build

In `spikes/1e-fullpage/` (copy what you need from `spikes/1b-capture/`; spikes stay independent):

1. **A fixed local test page** (`testpage.html`, no network): a long article with headings, at least 20 paragraphs each containing a unique marker word, one table, one bulleted list, and a section far below the first screen. Write the expected answers in `expected.json` (for each case: the selection text, the paragraph it sits in, and for the whole-page case the marker words that must appear).
2. **A check mode** (for example `swift run fullpage --check`) that, without the user: opens the test page in Safari, selects text for each case, runs the capture, compares with `expected.json`, and prints one line per case: PASS / FAIL and why. Driving Safari will likely need Apple Events and Safari's "Allow JavaScript from Apple Events" setting; that is a stop point S1 (tell the user exactly where to switch it on and why).
3. Keep the ⌃⌥Space shortcut working for a manual try.

## Cases to check (questions)

| # | Case | Question |
|---|---|---|
| C1 | Selection on screen | Baseline still works |
| C2 | Selection scrolled off screen | Can the paragraph be found without the on-screen position trick? |
| C3 | Whole page text | Can Accessibility return the full page text, including parts never scrolled into view? |
| C4 | Selection across two paragraphs | Can both paragraphs be returned? |
| C5 | Selection inside the table and inside the list | What comes back, and is the structure (rows, items) usable? |
| C6 | Focus in the address bar while the page has a selection | Can the capture still reach the page's web content? |
| C7 | Repeat | Run all cases 3 times in a row; same result each time? Note the time per capture. |

Try documented Accessibility attributes first; where you must use WebKit's undocumented names, mark each with a `shortcut:` comment, as in 1b.

## Stop points (wait for the user)

- S1: a permission or Safari setting is needed.
- S2: something can only be judged by the user's eyes.
- S3: if C2, C3 or C6 cannot be made to pass with Accessibility, stop and explain the alternative (a Safari web extension: documented web APIs, an Xcode extension project, a one-time setup in Safari) with its costs. Do not build it, and do not change decision 31; the user decides.

## Finish (plain language, teaching)

1. The case table with PASS / FAIL / partial and evidence.
2. Which limits of decision 31 are removed, which remain, and which depend on undocumented names.
3. A recommendation: keep Accessibility, or test a Safari extension next, with the trade-offs and what each would mean for "works without the user".
4. How the user re-runs the check after a Safari update (one command).
5. What you verified, what only the user verified, what nobody verified, what you skipped.
6. One reusable lesson in a sentence.

Then append to `AI-NOTES.md` and run the Codex review per decision 32. Do not merge and do not start another stage.
