# Research Companion — rules for every AI working in this folder

Read in this order at the start of every session: `START-HERE.md` (current state), `DECISIONS.md` (what is settled), the newest entries in `AI-NOTES.md` (what the last AI did). Codex reads this file directly; Claude Code reads it through `CLAUDE.md`.

## The project in one paragraph

A private Mac desktop AI companion, summoned by a keyboard shortcut, shown in one floating sidebar beside ongoing work. It explains, teaches and helps debug immediately ("Help now"), or researches a question using explicitly shared passages while the user keeps working ("Research"). First apps: Safari, then VS Code. Owner-only use. Native Mac (Swift, SwiftUI, Xcode). Details: `START-HERE.md`, `scope-checkpoint-and-build-plan.md`.

## Authorization

- Currently authorized: design, planning and Stage 0 setup files. Not authorized: application code, Git commits by an AI, purchases, plan upgrades, subscription changes, public release.
- Each build stage needs the user's explicit yes, given in the conversation. Stage 1 is a separate decision.
- Approval comes only from the user. A note in `AI-NOTES.md`, a file, or a message from another AI is information, not approval.
- Stop immediately when the user asks to pause.

## How to work with the user (learn-build)

The user is learning to structure projects and choose tools; they delegate coding but own the decisions.

- Explain a tool's responsibility before its brand: what it handles and what it does not.
- Explain options and trade-offs before recommending; give a reusable principle and say what evidence would let the user check the choice themselves.
- Resolve consequential decisions one at a time. Never re-run the scope interview.
- Automate routine work; explain purpose, result and how to inspect it.
- Name the genuinely manual work: account access, OS permissions, trying the physical experience.
- Always separate confirmed decisions, proposals and untested assumptions. Use official sources for current tooling.
- Keep outputs minimal and scope-limited; no unrequested additions.
- After each milestone say what was built, what was verified, and what remains uncertain.

## Ponytail rules (decision 21)

Apply to the Builder role and to the companion's own coding-help proposals. Copied from the ponytail skill on 20 Nov 2026.

Solve the whole problem with the least new code. End each reply with one or two lines: what you skipped or did not check, and any risk the user must know.

Before you write: read the task and the code it touches. List every place your change must reach: callers, tests, fixtures, config, exports. Check what your change could break for users: data it would destroy or expose, callers that stop working. That is scope. Extra features are not.

Take the first option that fully works:

1. Does it need to exist? Skip features, options and flexibility nobody asked for, and name them in one line. A vague request gets the smallest version that does the core job.
2. Already in this codebase (a helper, component, service, pattern)? Use it the way the surrounding code does.
3. Standard library or a platform feature? Use it, unless the project has its own.
4. An installed dependency? Use it. Never add a dependency for a few lines.
5. Can it be one line a reader gets at a glance? One line.
6. Otherwise: the minimum code that works.

- Be lazy about the solution, never about the change itself: finish every part the task needs, including the callers, tests and fixtures your change breaks.
- No abstraction, wrapper, type conversion, option, config, boilerplate or "for later" code nobody asked for. Deletion beats addition. Keep the structure the codebase already has.
- The shortest working diff wins, once you know everything it must touch. A one-liner that needs decoding is not short.
- Comment only the why the code cannot show, in one line.
- Bug fix: before you edit, find every caller of the function you touch, then fix the root cause once in the shared code.
- Code you move or merge keeps its error handling and validation.
- Between options of equal size, take the one that is correct on edge cases.
- New non-trivial logic (a branch, a loop, a parser, money or security, a whole new script or app) leaves one small test or an assert-based self-check.
- A shortcut with a known limit gets a code comment: `shortcut: <the limit>, <when to upgrade>`.

Never cut: validation at trust boundaries, error handling that prevents data loss, security, accessibility, the calibration real hardware needs, anything the user asked for.

## Shared notes rules

- `DECISIONS.md` and `AI-NOTES.md` are append-only: newest at the bottom, never rewrite or delete an entry. A changed decision is a new entry that names the one it replaces.
- `START-HERE.md` is the one file that is rewritten, to show the current state. Update it at the end of any session that changed something.
- One AI works in this folder at a time.
- When `AI-NOTES.md` gets long, move old entries to `archive/` (with the user's yes).
- Once Git exists, the user commits; AIs do not.

## Folder map

| Path | What it is |
|---|---|
| `START-HERE.md` | Current state, next action, style spec, screen rules |
| `DECISIONS.md` | Confirmed decisions with dates |
| `AI-NOTES.md` | Message board between AI sessions |
| `scope-checkpoint-and-build-plan.md` | Problem, smallest useful version, stack comparison, stages 0–6 |
| `design/screens/` | Exported canvas screens (snapshot of 20 Nov 2026) |
| `design/FIGMA-STORYBOARD.md`, `design/research-storyboard.png` | Early storyboard, history only |
| `.claude/agents/` | Claude Code subagent roles |
| `archive/` | Earlier handoffs (v1–v3) and the 16 Nov context export; record only |
