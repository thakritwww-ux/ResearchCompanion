# Research Companion — current state (START-HERE)

Rebuilt 20 November 2026 (Asia/Bangkok) by Claude from `archive/START-HERE-v3.md`, which stays unchanged as the record of 18–20 Nov. This is now the one current-state file; it is rewritten at the end of any session that changes something. Rules for every AI: `AGENTS.md`. Settled decisions: `DECISIONS.md`. Session log: `AI-NOTES.md`. Verify live files before editing.

## 0. Exact next action

**Newest (16 Dec 2026): Stage 1f (capture on real sites, Safari and Chrome; throwaway spike) is built on branch `stage-1f`** (prompt `prompts/stage-1f-real-sites.md`; results in `spikes/1f-real-sites/FINDINGS.md`). The user recorded 12 sites. Accessibility reads ordinary pages but **not PDFs, and not Google Docs in Safari (support off and on) or Chrome (support off; on not yet confirmed)**; copy read every site except Gmail as plain text, with the clipboard restored every time; on-device screen text reads Docs and PDFs at 83–98% but is slowest. Recommended order: Accessibility, then copy, then screen text (proposal). The user judged the cleaned passage easier to read with nothing missing (R5). Decision 48: the ponytail check runs before each review and before each merge. Next: the Codex review of 1f, then the user's merge decision. Queued, each needing a yes: the panel border fix and polish, the `claude -p` harness test, Stage 5 (hotbar minimize/close, decisions 45–46).

Stage 1 (spikes 1a Safari summon, 1b Safari capture, 1c VS Code) is **finished and merged into `main` by the user (22 Nov 2026)**. Decision 33 (22 Nov 2026) records that capture must work reliably without the user, checked by an automatic test. **Stage 1d (frosted look)** was authorized by the user in conversation on 22 Nov 2026 and was built on branch `stage-1d`: the unattended contrast check passes 30 of 30 text rows at the spec's 90% tint (lowest 5.38:1; muted text on a white page); 85% also passes (4.72:1), 80% fails (4.08:1). The user chose to keep 90% (decision 34), then later the same day moved to a solid panel with a translucent hotbar (decision 35). The user's S2 verdict (22 Nov): pass, but the look may change later (a changed tint would be a new decision that names 34). The wrapper allowed only one review round (round 1: needs_user, its findings fixed or recorded as limits). **The user merged `stage-1d` into `main` on 22 Nov 2026 (main at 995f013); Stage 1d is done.** **Stage 1e (full-page capture and reliability check; prompt `prompts/stage-1e-fullpage-reliability.md`; the user said yes to the test) was built on branch `stage-1e` on 22 Nov 2026.** `cd spikes/1e-fullpage && swift run fullpage --check` passes all 7 cases (C1–C6, plus C7: three identical runs; about 4 ms per capture) against a fixed local test page. Accessibility returned the whole page, off-screen paragraphs, two-paragraph selections and worked with focus in the address bar. Still on undocumented names: the WebKit text-marker attributes and two private HIServices functions (see the 1e entry in `AI-NOTES.md`). Both Codex rounds were used (round 1 fixes applied; round 2 found only two stale doc lines, fixed without a re-review). **The user merged `stage-1e` into `main` on 22 Nov 2026 (main at 4c7c3b9); Stage 1e is done.** The user has not yet tried the ⌃⌥Space manual mode (`cd spikes/1e-fullpage && swift run fullpage`). Decision 36 (22 Nov 2026) updates decision 31's limits: three limits removed, the undocumented-names limit stays, with a revisit rule. **Stage 2 (the real panel, no AI) was authorized by the user on 22 Nov 2026 ("go to stage two"; the hotbar tint is decided later, once there is a better visualization) and is built on branch `stage-2`** (`app/`, prompt `prompts/stage-2-real-panel.md`): `cd app && swift run companion --measure` (20 of 20 panel and page text contrast pairs pass, lowest 4.54:1, plus 12 of 12 for the translucent hotbar over white, black and mid-grey pages, lowest 4.82:1) and `swift run companion --artboard main|details|hotbar|explain --theme dark|light [--snapshot out/x.png]`; side-by-side images against the canvas are in `app/compare/` (canvas left, build right). Done and merged into `main` on 23 Nov 2026 (main at bb5585a). Open: the hotbar tint and light surface (decision 35), Inter font. **Stage 3 was started on 23 Nov 2026 ("start stage three").** The user chose the Anthropic API as provider and to decide the budget after the stand-in works (decision 37), so it is split: **3a** (Help now end to end with a stand-in answer, no network; prompt `prompts/stage-3a-help-now-standin.md`) is **done and merged into `main` on 23 Nov 2026 (main at 8844b97)**: both Codex rounds were used and the user's S2 try passed ("it works"; run it with `cd app && swift run companion`, then press ⌃⌥Space in Safari). The panel also follows Safari's selection while it is open and freezes on Ask (decision 38). **3b** (the real call, API key in Keychain, spend cap) is not authorized and needs the user's Anthropic account, a budget and a separate yes. Scope note: the user wanted to discuss transparency only; colour experiments run in 1d (black variants, lighter muted text, #212121) came from a misreading, were not adopted and the panel colour stays as in the spec.

Stage 0 is **done (20 Nov 2026)**. Stage 1a and 1b (Safari spikes) are done on branch `stage-1` (21 Nov 2026): both passed the user's test (1a: panel appears, Safari keeps focus; 1b: Accessibility reads the selection and its paragraph). Details and caveats: the 21 Nov entry in `AI-NOTES.md`. Next: see the paragraph above. Stage 1c (VS Code spike, commit `a3c0130`) was authorized by the user in conversation on 22 Nov 2026 and passed their test (editor selection, diagnostics and terminal selection via the clipboard route). The user chose Accessibility for Safari capture (decision 31). Stage 1d (look) was authorized 22 Nov 2026 and is done and merged (see above); Stage 2 is done: built on `stage-2`, both Codex rounds used, the user's S2 check passed (23 Nov 2026) with one change (the attach icon moved 10 pt toward the minus), and **the user merged `stage-2` into `main` (main at bb5585a)**; Stage 3a (stand-in) is done and merged into `main`; Stage 3b (the real call) needs a separate yes.

Done 20 Nov 2026 (by Claude, with the user's yes): earlier handoffs and the 16 Nov zip moved to `archive/` (v1 renamed `START-HERE-v1.md`); `AGENTS.md`, `CLAUDE.md`, this file, `DECISIONS.md`, `AI-NOTES.md` and the three subagent role files in `.claude/agents/` written.

Also 20 Nov 2026: research output and method revised (decisions 26–28: synthesis replaces short findings; optional "Directions" method; a brief per research task). The canvas does not yet show them: the expandable synthesis, the "Other directions" action, a direction-picking screen, a "Directions ready" bar state and the brief field are later design work (before Stage 5).

Stage 0 closing steps:

1. Done 20 Nov 2026: the user approved the folder structure (the Stage 0 gate).
2. Done 20 Nov 2026: Claude Code was already installed on the Mac. Check passed (user report): in this folder, `/memory` lists `CLAUDE.md`, and Claude Code names the `planner`, `design-checker` and `reviewer` subagents and the rule that AIs do not commit. Codex CLI was later found available and signed in using ChatGPT on 21 Nov (setup for decision 32).
3. Done 20 Nov 2026: Git set up (`git init` run by Claude at the user's request); first commit `fdd02b5` made by the user (34 files). This historical rule was later superseded in part by decision 30: AI commits are allowed on stage branches; only the user merges.
4. Subsequently authorized and completed: Stage 1a/1b. Later stages still need a separate yes.

Work only within an authorized stage. AI commits are allowed only on its stage branch (decision 30); only the user merges. Do not purchase anything or change subscriptions.

Portable prompt for the next chat:

"Continue the Research Companion project. Read AGENTS.md, START-HERE.md, DECISIONS.md, the newest AI-NOTES.md entries and scope-checkpoint-and-build-plan.md in the ResearchCompanion folder first. Teach me using the learn-build approach in AGENTS.md. Preserve confirmed decisions (1–48); treat everything marked proposal as unapproved. Current state: Stages 0, 1 (1a–1e), 2, 2b, 3a and 3b-1 (model picker) are merged into main. Stage 1f (real-site capture spike, Safari and Chrome) is on branch stage-1f awaiting review and my merge; see spikes/1f-real-sites/FINDINGS.md. Not authorized yet: the real Claude call (rest of 3b: raw HTTP provider, key in the macOS Keychain, spend cap, default Claude model, refusal handling), Stage 4 (VS Code help with the stand-in; I chose it earlier but it was not started) and later. Check git branch and git status first; do not implement anything beyond an authorized stage, do not commit on main, and never ask me to paste an API key into the chat."

## 1. How to work with the user (learn-build)

The user is a beginner learning to structure projects and choose tools; they delegate coding but want to own the decisions. They were frustrated when automation ran without teaching.

- Explain a tool's responsibility before its brand: what it handles and what it does not.
- Explain options and trade-offs before recommending; give a reusable principle and say what evidence would let the user check the choice themselves.
- Resolve consequential decisions one at a time. Never re-run the scope interview.
- Automate routine work; explain purpose, result and how to inspect it.
- Name the genuinely manual work: account access, OS permissions, trying the physical experience.
- Always separate confirmed decisions, proposals and untested assumptions. Use official sources for current tooling.
- Keep outputs minimal and scope-limited; no unrequested additions. Honor a request to pause immediately.
- After each milestone say what was built, what was verified, and what remains uncertain.

## 2. Product and confirmed decisions

A private Mac desktop AI companion, summoned by a keyboard shortcut, shown in one floating sidebar beside ongoing work. It explains, teaches and helps debug immediately, or researches a question independently using explicitly shared passages and resources, while the user keeps working. First supported apps: Safari and VS Code. Personal use first, structured so it can grow.

Why: today the user copies content into a chat window, switches screens and loses context across pages.

Confirmed decisions 1–32 are listed with dates in `DECISIONS.md` (moved there 20 Nov 2026 so they live in one place).

Deferred: Windows, public distribution, billing, accounts, teams, browser companion, cloud sync, more app integrations, concurrent research workers, unrestricted automation.

Open before implementation (stack and first target now decided, 22–23): AI/search provider, budget and limits, attachment formats, exact shortcut, capture approach, OS permissions, source-change tracking, persistence/retention, cancel/retry behavior, notifications, reliable VS Code edit application. Native Mac versus shared desktop UI stack is undecided; abstraction does not make a Windows port free.

## 2a. User decisions added on 17–18 Nov 2026

Confirmed by the user:

- Summon is by keyboard shortcut; keys still undetermined.
- After the research prompt is sent, the panel shrinks by default to a "thinking hotbar" taking up as little space as possible; it can be moved around the screen by dragging from anywhere except its buttons, freely but always fully on screen, and it remembers its last position (decisions 41 and 42; the canvas shows top right as the default example); expanding to see the work stays available.
- Visual direction: minimalistic, seamless, not overpowering while working across different windows.
- Motion and transparency rules (approved 18 Nov): float-in/out is short and subtle (a quick fade + slide, roughly 0.2 s; fade only when macOS "Reduce Motion" is on). Panel and bar backgrounds may be slightly translucent, but text must keep at least 4.5:1 contrast over any page behind it; solid background when macOS "Reduce Transparency" is on. Builder note (untested): macOS system blur materials may provide this without custom blur.
- Design tool: the Claude Design canvas is the main visual sandbox (not Figma). The design phase exists for three purposes: seeing, scoping and aesthetic control. Final output of the design phase: a build-spec pack = screen images + behavior rules + token values + staged build prompts.
- An AI (Claude or ChatGPT) writes the build prompts and lays out the build fundamentals; the user does not plan to hand-code.
- Wants a dark mode and a light mode.

Stated on 18 Nov 2026 after viewing the first coding-help screens:

- Reference image: a near-black translucent pill with icon-only controls and no text. Direction: much less wording, lighter typography, rounded, translucent.
- The top-left mode icons should be smaller (done: circle 34 px, track tightened; the user said the circle is now fine and the track also should be smaller).

Stated on 19 Nov 2026 after viewing the coding-help screens: the spacing between text lines and blocks looked disorganised (example: C2, the sentence with inline code, the note below it, and the buttons). Addressed in section 4 (line heights, inline-code pill, 4 px note grouping, edge alignment of quiet buttons). Not yet re-checked by the user.

Confirmed on 20 Nov 2026: the explicit Help now / Research switch (decision 19), the style defaults (decision 20), ponytail rules for the Builder and coding-help proposals (decision 21), and applying the nested-radius rule to the canvas (done, see section 4). Reply format: the user answered "yesyes" to two attached questions, read as yes to each.

Proposals (not confirmed): the hotbar shows task name and plain-text status; when a finding is ready it changes its label and stays collapsed (does not reopen itself); "Help now" answers do not shrink; whether a clarification question expands the panel or only flags the bar is undecided; whether bar position is remembered per screen is undecided.

## 2b. AI workflow plan for building (user's idea, 17 Nov 2026; not confirmed)

Different models for different roles: a fast model (Sonnet) to check the design system, the strongest model (Opus) for reviewer and planner roles. Model choice should match how much judgment a role needs. Tokens are not saved by switching models inside one chat; they are saved by giving each role its own small context (Claude Code subagents, each with its own context and model in its definition file).

| Role | Model tier | Job |
|---|---|---|
| Planner | Strongest | Scope, architecture, build-spec prompts |
| Builder | Main session; fast tier for routine code, strongest when stuck | Does the work, explains choices |
| Design checker | Fast | Screens vs token values, contrast, 44 px targets, consistency |
| Reviewer | Strongest | Milestone check against decisions; flags untested claims; reports only |

Confirmed on top of this (decision 21): ponytail rules for the Builder. Rules: reviews only at milestones, max two rounds, the user decides. Write roles by tier in docs, since model names change. Check which models the user's plan includes before fixing names. Set up at the Claude Code switch.

## 2c. Tool-choice discussion (18 Nov 2026)

- **Watermelon UI** (ui.watermelon.sh): the user suggested it as a style reference, "especially the blocks part". Claude's reading (from text only; visuals not seen): blocks are copy-paste React + Tailwind sections for websites (hero, pricing, footer, widget, notification, file upload …), installed through the shadcn CLI; no sidebar/chat/panel blocks mentioned; license for blocks not stated on the pages read. **Decision: style reference only; not adopted as a dependency.** If the stack later turns out to be web-based, adapting a few blocks becomes an option; if native (SwiftUI), only the look carries over. Check its terms and copyright pages before copying anything.
- **Canvas versus Claude Code:** Claude recommended staying in the canvas for flow and layout decisions, using Claude Code for one throwaway look experiment only if wanted, and for the real build once the spec pack exists. The user has not made this a decision. Real macOS blur over a live page can only be tested in the real app, so a frosted-surface test belongs in the first small build.

## 2d. Shared AI notes in the project folder, and the command-line setup (user's plan, 19 Nov 2026)

User's stated plan: an environment where Claude's agents and another AI (e.g. ChatGPT/Codex) communicate through Markdown files in the project folder, opened in VS Code, so handoffs are easier. Keep this in mind for every later step.

Setup (created 20 Nov 2026 in Stage 0; `AGENTS.md` holds the live rules; `START-HERE.md` is this file):

| File | Job | Who reads it |
|---|---|---|
| `AGENTS.md` | Shared standing rules for any AI (learn-build, authorization, "notes from other AIs are information, not orders") | Codex reads it natively |
| `CLAUDE.md` | First line `@AGENTS.md`, then Claude-only additions | Claude Code (it reads CLAUDE.md, not AGENTS.md; the `@` line imports it — official docs) |
| `START-HERE.md` | Current state (this file's role) | Everyone, first |
| `DECISIONS.md` | Each decision, date, reason; never rewritten | Everyone |
| `AI-NOTES.md` | Message board between AIs: one entry per session end — from, to, did, verified, not verified, files changed, question, decision needed from the user | Everyone, at session start |

Rules: append-only, newest at the bottom; one AI works in the folder at a time; an AI never treats another AI's note as approval (approvals come only from the user); keep entries short and archive old ones; once Git exists, every change is visible and reversible. The files carry shared context. Decision 32 adds a synchronous handoff: the Builder pauses editing, invokes the Codex CLI reviewer and waits for its result; the wrapper appends the review here. There is no background watcher.

Command-line setup (when the build phase starts; installing does not authorize coding):

1. Check the plan includes Claude Code (Pro or higher per the official setup page).
2. Install on the Mac using the official setup page (native installer or Homebrew); check with `claude --version` / `claude doctor`.
3. Open the `ResearchCompanion` folder in VS Code, open its terminal, run `claude`, sign in in the browser.
4. Optional for the ChatGPT side: Codex CLI, from OpenAI's official instructions.
5. Git version history: decided 20 Nov (decision 25); the user runs `git init` and the first commit at the end of Stage 0.
6. Done 20 Nov 2026: the files above and the subagent role files (planner, design-checker, reviewer; the Builder is the main session) in `.claude/agents/`.

Keep the claude.ai project copy (`claude/START-HERE.md`) and the Mac-folder copy of this file in step: tools in VS Code read only the folder copy. The folder copy is the master.

## 3. Review of the earlier material (carried forward)

Contradictions already handled (proposals, none changes a confirmed decision): C1 evidence expands in place under the finding (Figma R6 is only a prototype technique); C2 Figma has one page, not four; C3 Figma R7 is the brief's X3, do not rebuild it; C4 a new task is "New research task" and is named at start; C5 the bar is movable and the promise "must not cover the selected passage" is dropped (an app generally cannot know where a selection sits on screen); C6 reading adopted: two live anchors (help, research), each task keeps any number of frozen snapshots; C7 Figma transfer outstanding.

### Missing requirements (nobody has decided these)

- What "surrounding passage" means precisely. Canvas assumes one paragraph before and after in Safari, and **the enclosing function for code** (Claude's proposal; lines 1–5 in the example).
- Whether the user can remove surrounding text and share the selection only.
- Summoning with nothing selected (different from X2 "could not read").
- Where task history and the queue live. The canvas shows the queue inside the panel (X4); this is a proposal.
- Send shortcut, panel width/resizing.
- What happens to running research when the Mac sleeps (quit is covered; sleep is not).
- Whether automatic retry after a lost connection is wanted (X6b assumes a 30-second retry).

### Feasibility risks, most consequential first (all untested; confirm against official Apple and VS Code documentation)

1. **Reading the Safari selection plus surrounding text at the moment of summon.** The panel must appear without taking focus away, or the selection may be lost. Selected text alone may be reachable through macOS Accessibility permission; surrounding paragraphs need access to the page structure, likely a Safari extension or Safari's scripting route. Decides the capture architecture; first feasibility test.
2. **Floating panel versus page content.** A 340 px overlay covers part of the page. Moving or resizing another app's window requires Accessibility permission and may feel intrusive. The design assumes an overlay.
3. **Source-change detection (decision 9).** Continuous watching edges toward the monitoring decision 5 rules out. Proposal: compare only when the user summons the sidebar on that source, or presses a "check" control.
4. **VS Code.** An extension is the expected route for selection, file identity, diagnostics and applying an approved edit; it needs a local channel to the Mac app. Stale-file detection (C6) and the manual fallback (C5) depend on it. **Finding 20 Nov 2026 (verified against VS Code docs/source):** reading the text selected in the integrated terminal (screen C1) is only available through a proposed API (`Terminal.selection`), which cannot be used in published extensions and needs VS Code Insiders plus a flag for local use. Fallbacks: the user copies the error first, or the companion works from editor diagnostics. Decide at the VS Code spike.
5. **Pause/resume.** Research is a series of cloud calls made from the Mac; quit, sleep and lost network all interrupt it. Checkpoint granularity is undefined.
6. **Privacy of surrounding text and attachments.** Surrounding text can include things the user did not consciously select; the preview is the only control. An attachment is shared whole.
7. **Global shortcut conflicts** with Safari, VS Code and system shortcuts.
8. **Frosted surface.** The 90%-opaque panel was chosen by calculation so grey text stays above 4.5:1 over any page; measured in Stage 1d on 22 Nov 2026 (30 of 30 contrast cases pass at 90%, tightest 5.38:1; the user passed the look on 22 Nov but it may change later; Reduce Transparency was not tested).

## 4. Style spec v3 (the values behind the Tweaks; the user's chosen combination becomes the build spec)

**Decision 35 (22 Nov 2026) overrides the surface default below for the panel: the panel is Solid; the hotbar stays Frosted (translucent pill, 90% tint as measured in Stage 1d, not yet fixed).** Status: **defaults confirmed by the user on 20 Nov 2026 (decision 20):** Graphite accent, Compact density, Round corners, Dark theme, Frosted surface (chosen by Claude from the user's reference image). Everything else in this section is still a proposal until the user has checked it visually; nothing has been rendered by Claude.

Tweaks on every artboard: accent (Graphite / Indigo / Teal), density (Compact / Roomy), corners (Round / Soft / Sharp), theme (Dark / Light / System, where System follows macOS appearance; untested in the viewer), surface (Frosted / Solid).

### Colours

| Token | Dark | Light |
|---|---|---|
| Desk (backdrop) | #0A0B0D | #D5D9E0 |
| Page | #141517 | #FFFFFF |
| Chrome / chrome border | #1B1C1F / #2A2C31 | #F1F2F5 / #DDE0E6 |
| Panel, solid | #17181B | #FFFFFF |
| Panel, frosted | rgba(23,24,27,0.90) + blur 22 px, saturate 1.4 | rgba(255,255,255,0.90) + same blur |
| Ink (main text) | #ECEDEF | #1C1E21 |
| Body text on page | #C9CDD4 | #2B2F36 |
| Muted text | #A3A9B4 | #5C6370 |
| Line (hairline) | rgba(255,255,255,0.09) | rgba(20,22,26,0.10) |
| Line strong (panel border) | rgba(255,255,255,0.16) | rgba(20,22,26,0.18) |
| Soft surface (blocks) | rgba(255,255,255,0.06) | rgba(20,22,26,0.05) |
| Selected segment | rgba(255,255,255,0.14) | #FFFFFF + soft shadow |
| Shadow | rgba(0,0,0,0.55) | rgba(20,22,26,0.18) |
| Warning (dot, text states) | #F2A65A | #A44A00 |
| Warning tint (removed lines) | #473019 | #FCE8D5 |

| Accent | Light: button / text on button / link / selection tint | Dark: same |
|---|---|---|
| Graphite | #1C1E21 / #FFFFFF / #1C1E21 / #E4E6EA | #ECEDEF / #16171A / #ECEDEF / #3A3E46 |
| Indigo | #2F3FB5 / #FFFFFF / #2F3FB5 / #DCE3FB | #8C99F2 / #11131A / #A9B3F7 / #2C3766 |
| Teal | #0B6B5C / #FFFFFF / #0B6B5C / #D3EEE8 | #4FBFA9 / #0E1513 / #6CD0BC / #1F4A42 |

Status is always words plus a dot, never colour alone.

### Shape and spacing

| Corners | Panel | Controls and buttons | Inner blocks and fields | Bar | Chips | Inline code |
|---|---|---|---|---|---|---|
| Round (default) | 28 | fully round | 28 − padding (14 compact, 8 roomy) | fully round | fully round | 6 |
| Soft | 18 | 12 | 18 − padding, minimum 4, so 4 | 16 | 10 | 5 |
| Sharp | 6 | 4 | minimum 3, so 3 | 6 | 4 | 3 |

Density: Compact = 14 px panel padding, 12 px gaps; Roomy = 20 px, 16 px. Gaps between text blocks are multiples of 4; a note sits 4 px under the text it explains (8 px under a box). Panel width 340 px.

Nested-radius rule (applied 20 Nov): a block inside the panel has radius = panel radius − panel padding (minimum 4, or 3 in Sharp); a block inside such a block (the selected passage or the code box inside a soft block) has that radius − 12, with the same minimum. Pill-shaped buttons, chips and the bar stay fully round. Side effect to judge visually: in Soft corners the inner blocks are now quite square (4), which departs from the earlier look.

### Type (Inter; mono for code)

Two text sizes and two weights in the panel: 13/20 (weight 400) body, 12/18 secondary and labels (400 or 500), 13/500 buttons; panel titles 13/20. Single-line bar and queue-row text keeps its own tighter heights (13/17–18, 12/16) because it cannot wrap. Mono 12/19 in diffs. Inline code inside a sentence is a 16 px-high pill (12/16, 6 px side padding, small radius) so it never crowds the line above or below. Page mock only: 34/42 bold title, 17/28 body. No other sizes. Previous version used five sizes, bold labels and long helper notes; the user found it overwhelming.

### Components

- **Panel:** 340 wide, 1 px line-strong border, panel radius, surface as above, shadow 0 16 px 40 px when over a page, none when shown alone.
- **Bar ("hotbar"):** 340 × 52, bar radius, padding 0 4 px 0 12 px; drag grip (12 px wide), 10 px status dot (2 px ring), task title 13/500, status 12 muted, trailing control: 44 px icon button (expand chevron) while running, or a 44 px pill button with a word (Open, Answer, Resume, Retry) otherwise. Dot: ring = running, filled = something ready, warning colour = needs attention.
- **Mode switch (top left):** two icons, bolt = Help now, magnifier = Research. Track padding 2 px, soft surface; visible selected circle 34 px; icon 15 px; each button keeps a 44 × 44 hit area by overlapping its neighbour (margin −5 px), so the track is about 72 × 38. Hover label and accessible name on each icon. Trade-off: icon-only is less discoverable; if it confuses, add the word back on the selected mode only.
- **Header right:** bare icon buttons, 44 × 44 hit area, icon 16 px: attach a file (Research and the first help screen), minimize to bar.
- **Source row:** 12 px icon + source name (ink) + app (muted).
- **Selected passage block:** selection tint, padding 10 × 12, 13/20 (mono 12/19 for errors and code).
- **Chip, read-only:** padding 6 × 12, hairline border, 12 px muted. **Chip, expandable:** 44 px high, padding 0 14 px, chevron.
- **Question field:** 64 high, padding 12 × 14, soft surface, 1 px hairline border (link colour when focused), no visible label; accessible name "Ask about this".
- **Single-line field:** 44 high, padding 0 14, visible 12 px label above.
- **Buttons:** all 44 px high. Primary: accent fill, 13/500, padding 0 22, one word. Quiet: transparent, 13/400 muted; at the left or right end of a row it is pulled 14 px outward so its text lines up with the panel's text edge (hit area still 44 px). Choice button: hairline-strong border, chip radius, 13 px ink.
- **Disclosure line:** one 12 px line, "Sent to cloud AI: …" listing exactly what is sent (question, passage/error, code lines, files). Always visible before the commit button.
- **Diff block:** mono 12/19; 34 px right-aligned line numbers (muted); 2-character sign column ("+" on tint, "−" on warning tint); context lines plain.
- **Task row:** dot + title 13/500 + state 12 muted + optional remove (×) icon.

Reusable principle: put the thing the user must verify above the thing that commits them, and put the commit control last.

## 4b. Screen inventory and behaviour rules (all proposals; the visuals are on the canvas)

Every panel screen shows the research bar above it when a research task exists (decision 4). Trigger → what is shown → actions → next state.

**Research flow (Safari)**

- **Share context and ask** (`Main`, 1440 × 900; mode Research). Trigger: keyboard shortcut with text selected in Safari. Shows: source line, selected passage, "Surrounding text" chip (collapsed), question field with typed question, disclosure line, "Start". Actions: Start → panel shrinks to the bar; chip expands the surrounding text; Attach adds a file; Minimize → bar.
- **Panel, text shown and file attached** (`Sidebar-details`, 340 × 780). Same, with surrounding text expanded, one attached file ("[ATTACHED FILE NAME]" placeholder; formats undecided) removable with ×, disclosure line lists the file.
- **After Start: bar** (`Hotbar`, 1440 × 900). Bar over the page. Tweaks: position (top right / top left) and status. Researching: expand chevron. Finding ready: "Open". Needs an answer: "Answer". The bar never reopens the panel by itself.

**Coding help (VS Code)**

- **C1 Error selected** (`Code-1-Select`, 1440 × 900; mode Help now). Trigger: shortcut with an error selected in the terminal. Shows: source ("Terminal"), the selected error, chip "scores.py · lines 1–5" (the code it points to, collapsed), question field, disclosure, "Ask". The research bar stays above.
- **C2 Explanation** (`Code-2-Explain`). Chips for what was read (error; file and lines), a short plain explanation, "Read, not run." Actions: Follow up, Show change.
- **C3 Proposed change** (`Code-3-Propose`). Diff of the exact change (here two added lines after line 1), one-sentence consequence, "Adds 2 lines. Nothing is run." Actions: Copy change, Not now, **Apply** (the commit control, last). Outcomes: C4, C5 or C6.
- **C4 Applied, not verified** (`Code-4-Applied`). "Applied, not verified": edit made, code not run. Shows the suggested command with a copy button, "Suggested, not run." Actions: Undo change, Show file. The words "fixed" or "working" are never used until the user runs it and reports.
- **C5 Could not apply** (`Code-5-Manual`). File unchanged; the exact text to paste (indentation included) and where ("start of line 2"). Actions: Try again, Copy.
- **C6 File changed since read** (`Code-6-Stale`). A changed file is never edited from an old proposal. Shows what changed, "Nothing was applied." Actions: Dismiss, Review again (re-reads the file and shows a new proposal for approval).

**Recovery and coordination (all with the bar; X3 exists as Figma R7, X5 is C6)**

- **X1 Clarification** (`X1-Clarify`). Bar says "Needs an answer" with an Answer button. One question ("Which region should I look at?"), quick choices plus a typed answer, Skip / Continue, "Research starts after you answer." Only for consequential ambiguity (decision 10).
- **X2 Selection could not be read** (`X2-Unreadable`). Shows the problem, asks to re-select and press the shortcut, or paste the text. Actions: Try again, Use pasted text.
- **X4 Queue** (`X4-Queue`). Bar says "Researching · 1 queued". Panel lists the running task and the queued one (removable); "One task runs at a time. Queued tasks start in order."
- **X6a Reopened, paused** (`X6a-Reopened`). Bar "Paused" with Resume. "Progress saved: 4 sources read. Resume picks up from the last saved step." Actions: Discard, Resume. Checkpoint behaviour is unproven.
- **X6b Connection lost** (`X6b-Interrupted`). Bar "Connection lost" with Retry. "Retrying in 30 seconds. Sources read so far are kept." Actions: Cancel task, Retry now. Automatic retry is Claude's assumption.
- **X7 Limit reached** (`X7-Limit`). Bar "Limit reached" with Open. Partial finding, one named gap, "8 sources" chip. Actions: Open findings, Research further (decision 12).

All task names, file names, counts and findings on the canvas are illustrative content.

## 5. Help now versus Research: decided (20 Nov 2026, option A)

The user chose option A. The options and reasoning are kept below as the record.

**How does the sidebar know whether a question is immediate help or research?**

- A. Explicit switch (drawn on the canvas as the two-icon mode switch). Predictable; the user always knows whether they are spending research budget and waiting. Costs one extra choice per question.
- B. One question box; the assistant decides. Fewer steps; but a wrong guess either wastes a research pass or gives a shallow answer, and it is harder to explain why something took minutes.
- C. Explicit switch that remembers the last choice and pre-selects research when no research task is running.

Chosen: A. Claude's reasoning (C is a small later refinement, not decided). Assumption: predictability matters more than saving one click for a single private user with an undecided budget. If the user picks B, the mode switch is removed and decision 10's clarification step carries more weight.

## 6. Tools, files and access

- **Canvas:** Claude Design canvas "Research Companion — Share context and ask", https://claude.ai/artifact/DeWMZEaNwjCyXXeRho9Tf2 (private to the user; exportable from its Share menu). Edit the existing artboards; do not create a new canvas. Files are `.dc.html` artboards plus `project/canvas.json`; each artboard keeps its own Tweak settings (no global switch).
- **Rows on the canvas:** row 1 (y 0): `Main`, `Hotbar`, `Sidebar-details`. Row 2 (y 1350): `Code-1-Select` … `Code-6-Stale`. Row 3 (y 3100): `X1-Clarify`, `X2-Unreadable`, `X4-Queue`, `X6a-Reopened`, `X6b-Interrupted`, `X7-Limit`. Row 4 (y 4500): light-mode copies `Main-light`, `Code-2-Explain-light`, `Code-3-Propose-light`. A "previous look" row (v2 style) was shown for comparison and deleted at the user's request.
- **Screen images (20 Nov 2026):** all 18 artboards, exported by the user from the canvas (canvas version 1795122036-aa47), are in `ResearchCompanion/design/screens/` as `01-Main`, `02-Hotbar`, `03-Sidebar-details`, `C1-Select` … `C6-Stale`, `X1-Clarify`, `X2-Unreadable`, `X4-Queue`, `X6a-Reopened`, `X6b-Interrupted`, `X7-Limit`, `L1-Main-light`, `L2-C2-Explain-light`, `L3-C3-Propose-light` (all `.png`). They are a snapshot; if the canvas changes, export again. `design/research-storyboard.png` is the old 16 Nov Figma storyboard, kept as history only.
- **Learning notes:** the user's concepts doc, "Research Companion — Concepts So Far", https://claude.ai/artifact/3TZFD85RmigAMbBYVssua2 (written 19 Nov; its "still open" table predates decisions 19–21).
- **Hotbar holds the user's own edit:** on 19 Nov the user pasted a reference image (the dark pill) onto the `Hotbar` board. Claude's generator now skips that file; never regenerate or republish `Hotbar` without reading the live copy first. The text-spacing pass (19 Nov, canvas version 30) changed every other screen but not `Hotbar`.
- **Claude did not render or check any artboard** (the canvas type's rules say not to verify unless asked). Checking is the user's step, or Claude's after asking.
- **Possible lost edit:** at about 06:04 on 18 Nov Claude re-published 11 files over a version the user had saved from the canvas less than a minute earlier. If the user hand-edited any of C1–C6, `Main`, `Sidebar-details` or the three light copies, that edit may be gone; the user was told and asked to report it.
- **Figma:** no Figma connection exists in Claude sessions; the file was never opened. Inherited, unverified: https://www.figma.com/design/2qJWiUoHfgMOIpFWFJE45J (page `01 Research journey`, frames R1–R7 etc.). If Figma is used later, rebuild from the v3 tokens above.
- **Linked Mac folder:** `/Users/fila/Documents/SAS Viya` (readable and writable). `ResearchCompanion/` holds `AGENTS.md`, `CLAUDE.md`, `START-HERE.md` (this file), `DECISIONS.md`, `AI-NOTES.md`, `scope-checkpoint-and-build-plan.md`, `design/`, `.claude/agents/` and `archive/` (v1–v3 handoffs and the 16 Nov context-export zip). The user has the folder open in VS Code. `PointerMenu` (an earlier Mac favorites launcher, a possible source of floating-window code) was not touched. `ECC` in the same folder is a downloaded copy of a third-party Claude Code plugin (affaan-m/ECC, 71 agents, 311 skills, hooks); recommended as a reference library only, not installed wholesale.
- **Bash network and package installs are blocked** in Claude's cloud environment, so installing Watermelon UI (or anything) is the user's manual step on their own Mac.

## 7. Deliverables

| # | Deliverable | Status |
|---|---|---|
| 1 | Detailed UI proposal for Share context and ask | **v3 delivered (18 Nov 2026):** dark pill style, icon mode switch, much less text, Frosted/Solid surface, Dark/Light/System theme. Light-mode copies of the three main screens. Text-spacing pass 19 Nov; nested radii and confirmed style defaults 20 Nov (canvas version 33). Not rendered by Claude. |
| 2 | Coding-help storyboard | **Delivered (18 Nov 2026):** C1–C6 as above. Not rendered; "enclosing function", Undo change and Try again are proposals. |
| 3 | Recovery/coordination states | **Delivered (18 Nov 2026):** X1, X2, X4, X6a, X6b, X7 (X3 = Figma R7, X5 = C6). Not rendered; automatic retry and queue-in-panel are proposals. |
| 4 | Refined shared components and final research UI | **Partly done:** component rules and exact token values are in section 4; rendering check and the user's style confirmation outstanding. |
| 5 | Connected prototype and standalone previews; real walkthrough | Standalone previews done (the 18 exported images, 20 Nov). Connected prototype and walkthrough not started. |
| 6 | Updated scope checkpoint and staged build plan with learning objectives and observable outcomes | **Draft v1 delivered (20 Nov 2026):** `claude/scope-checkpoint-and-build-plan.md` (problem, success criteria, smallest useful version, architecture questions with official-source evidence, stack comparison and recommendation, stages 0–6, verified/unverified table). Stack and first target answered 20 Nov (decisions 22–23). Includes the shared-notes files and command-line setup from section 2d as Stage 0. Stage 0 files written 20 Nov 2026; the user's review, install and Git steps outstanding. |
| 7 | Only after the user moves to implementation: choose stack and providers, run small feasibility tests (Safari capture first, then VS Code edits, then frosted surface), build in stages | Stage 1a, 1b and 1c done on `stage-1` (21–22 Nov 2026; 1c authorized by the user in conversation 22 Nov). 1d done and merged into `main` (authorized 22 Nov 2026; tint kept at 90%, decision 34; panel solid, decision 35); 1e done and merged into `main` (22 Nov 2026; both Codex rounds used); Stage 2 done and merged into `main` (23 Nov 2026); Stage 3a (Help now with a stand-in answer) done and merged into `main` (23 Nov 2026); Stage 2b (polish after the `unslop` review, decision 40) is built on branch `stage-2b-polish`; Codex review round 1 returned needs_user (no defects) and the user's S2 try passed ("it works", 23 Nov 2026); it awaits the user's merge decision; Stage 3b-1 (the model picker with the stand-in; decision 43) is built on branch `stage-3b-picker` (both Codex rounds used; round 2 returned needs_user, the S2 try; restyled to a flat list in decision 44, not reviewed) and awaits the user's S2 try and merge decision; the real Claude call, key and spend cap (rest of 3b) and Stages 4–6 are not authorized yet. |

Spec pack (the design phase's final output) status: token values ✔ (section 4), behaviour rules ✔ (section 4b), screen images ✔ (`design/screens/`, 20 Nov), staged build prompts ✘ (deliverable 6).

The project is not complete. Each future session should report which rows changed and update this file.

## 8. Authorization

Design, planning, Stage 0 setup files (20 Nov 2026), Stage 1a/1b spikes (21 Nov, via the stage prompt) and Stage 1c (the user's yes in conversation, 22 Nov). No application code beyond an authorized stage, public release, purchases, plan upgrades or subscription changes. Git: AIs may commit only on a stage branch and only the user merges (decision 30). Stage 1d was authorized in conversation on 22 Nov 2026; Stage 1e by the user's yes to the test and by starting a session with its prompt. Later stages each need a separate yes.
