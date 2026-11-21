# Build prompt — Stage 1: Safari feasibility spikes (1a summon, 1b capture)

Written 20 Nov 2026 by Claude (planner, claude.ai). For Claude Code as the Builder in this folder. Starting a session with this prompt is the user's authorization for Stage 1a and 1b only (decision 30: autonomous within a stage). Stage 1c was added by the user's explicit yes in conversation on 22 Nov 2026; 1d is not authorized.

## Before you start

1. Read `AGENTS.md` (rules, ponytail rules, branch rule), `START-HERE.md`, `DECISIONS.md` (especially 22, 23, 29, 30) and the newest `AI-NOTES.md` entry.
2. Use Sonnet (`/model sonnet`) unless you are stuck. Use parallel helper agents sparingly: the user is on the Pro plan.
3. Run `xcodebuild -version` and `swift --version`. If Swift is missing, stop and tell the user what to install. Never install anything yourself.
4. Create and switch to the branch: `git switch -c stage-1`. All commits go there. Never touch `main`, never merge, push, reset or rebase.

## How to run this stage

Work through 1a then 1b without asking for approval at each step. Commit on `stage-1` after each meaningful step, with a short message saying what and why. Stop and ask the user only at the stop points below, and collect any other questions into one batch at a stop point instead of interrupting.

Stop points (wait for the user):
- S1: a macOS permission must be granted (say which, where in System Settings, and why).
- S2: a test needs the user's eyes and hands (give exact steps and what pass looks like).
- S3: a choice would change scope or a confirmed decision.

## 1a — Summon (question: can the panel appear without taking focus from Safari?)

- Smallest program that works, in `spikes/1a-summon/` (for example a Swift Package run with `swift run`; a minimal Xcode project only if needed). Explain the choice in two sentences.
- Temporary global shortcut ⌃⌥Space (real shortcut undecided, decision 2). Say if it conflicts with anything you know of.
- The shortcut toggles an empty panel, 340 points wide, full height of the screen's visible area, at the right edge, floating, using a non-activating `NSPanel`, so the program does not become the active app.
- Nothing else: no styling, no capture, no AI calls, no settings.
- S2 test for the user: select a sentence in Safari, press ⌃⌥Space. Pass = panel appears, sentence still highlighted, menu bar still says "Safari". Also ask what happens with Safari in full screen (observation only).
- If 1a fails, stop, explain why in plain words, and do not start 1b.

## 1b — Capture (question: can it read the selection and its surrounding paragraph?)

- In `spikes/1b-capture/` (reuse the 1a panel code by copying; spikes stay independent).
- Try the macOS Accessibility route first: read the selected text from Safari's focused element, then try to get the surrounding paragraph. Show both, as plain text, in the panel.
- If Accessibility gives the selection but not the paragraph: stop at S3. Explain the alternative (a small Safari web extension that reads the page; needs an Xcode project and the user to allow unsigned extensions in Safari's settings) and its costs. Build it only if the user says yes.
- S2 test for the user: select part of a sentence in a long article, press the shortcut. Pass = the panel shows the exact selection and the paragraph it sits in.

## 1c — VS Code (added 22 Nov 2026; question: can an extension read the editor selection, the file's errors and the terminal selection?)

- In `spikes/1c-vscode/`: a plain-JS extension with no dependencies. A key (ctrl+alt+r) writes the three readings to an Output channel.
- Terminal text through the stable command `workbench.action.terminal.copySelection` plus the clipboard (previous clipboard text restored); the proposed `Terminal.selection` API needs VS Code Insiders and is not tested.
- S2 test for the user: open the sample, select line 3, run `python3 scores.py`, select the error in the terminal, press the key. Pass = all three appear.

## Finish: report to the user (plain language, teaching)

1. What was built, file by file, one line each, and why each part is needed.
2. What each test showed: pass, fail or partial, with the evidence.
3. What was verified by you, what only the user verified, what nobody verified, what you skipped.
4. The decision this stage hands the user: which capture approach (Accessibility or Safari extension) the real app should use, with the trade-offs.
5. The Apple documentation pages behind the key choices, so the user can check them.
6. One reusable lesson from this stage, in a sentence.

Then append one entry to `AI-NOTES.md` (template at its top), naming the last commit on `stage-1`. Once any capture-approach decision has been answered, commit the report on `stage-1` and run `python3 scripts/milestone_review.py prompts/stage-1-safari-spikes.md`. Follow the automatic handoff in `AGENTS.md` (decision 32): at most two review rounds, fixes only within 1a–1c, then stop for the user's merge decision. Do not start Stage 2.
