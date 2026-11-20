# Research Companion — continuation handoff v3 (self-contained)

Written 18 November 2026 (Asia/Bangkok) by Claude. **This file supersedes `START-HERE-v2.md`** (kept beside it as the earlier record). It carries forward every confirmed decision from v2 and adds the v3 visual style, component rules, per-screen behaviour rules and the updated deliverables list. Verify live files before editing; they may have changed. Section 2d added 19 November 2026. Text-spacing values in section 4 updated 19 November 2026. Decisions 19–21 confirmed 20 November 2026 (Help now / Research switch, style defaults, ponytail rules). Nested corner radii applied to the canvas 20 November 2026. Scope checkpoint and build plan drafted 20 November 2026 (`claude/scope-checkpoint-and-build-plan.md`). Screen images exported by the user and placed in `design/screens/` 20 November 2026; this file and the build plan copied into the linked Mac folder the same day.

## 0. Exact next action

1. The user reviews the canvas (section 6) and sends notes. **Nothing on the canvas has been rendered or checked by Claude**, so clipped text, frosted-surface readability and the System theme are all unverified.
2. The style defaults (decision 20) and the Help now / Research switch (decision 19) are confirmed. The design phase now waits only on the user's visual check of the canvas.
3. Done 20 Nov 2026: the user exported all 18 canvas screens; they are in `ResearchCompanion/design/screens/` (names listed in section 6).
4. Deliverable 6 draft v1 exists (`claude/scope-checkpoint-and-build-plan.md` in the project; `scope-checkpoint-and-build-plan.md` in the Mac folder). Its section 7 is answered (20 Nov): native Mac (decision 22) and Safari first (decision 23).
5. Next: the user authorizes (or not) **Stage 0** of the build plan — setting up the working environment, no app code. Then, only with separate authorization, Stage 1 feasibility tests in Claude Code, Safari summon and selection capture first.

Do not implement the application, commit code, purchase anything or change subscriptions.

Portable prompt for the next chat:

"Continue this project from the attached START-HERE-v3.md and scope-checkpoint-and-build-plan.md. Teach me using the learn-build approach in the handoff. Preserve confirmed decisions (1–23); treat everything marked proposal as unapproved. Next step is Stage 0 of the build plan (environment setup, no app code): explain it briefly and ask for my go-ahead before writing the setup files. Do not implement the application or commit code."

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

Confirmed:

1. Mac desktop first; Safari and VS Code first.
2. Keyboard shortcut summons it; exact keys undecided. A clickable tab/pill is a proposed secondary surface only.
3. One visible sidebar. After a research prompt is sent it shrinks by default to a small movable status bar ("hotbar"); the user can expand it at any time to see the work. Visible progress stays.
4. Immediate help plus one running research task; further research tasks queue.
5. At most two active source contexts (one for immediate help, one for research). A task may hold several explicitly added source snapshots. No monitoring of every open window.
6. Capture the selection plus surrounding passage. Extra resource uploads allowed; formats and limits undecided.
7. A task starts anchored to its first source. Explicit "Add current context" adds another page/app selection to the same task. Navigation alone adds nothing.
8. Added context goes to the displayed task by default, clearly labeled and changeable before adding. Earlier sources and conversation are kept.
9. When the original tracked source changes, offer an update; keep using the earlier snapshot until the user chooses. Detection reliability is unproven.
10. Clear research requests start on their own; ask one focused clarification only for consequential ambiguity (e.g. geography, timeframe).
11. Short written findings, expandable evidence, source links, gaps/uncertainty, follow-up. Report what the evidence supports even if it does not challenge the assumption.
12. Bounded first research pass with optional "Research further". Actual limits undecided.
13. Cloud AI first; provider, billing, privacy and retention undecided. No uploading of unrelated private data.
14. Tasks and history persist. Quit pauses research and saves progress; reopening offers resume. Recovery behavior needs implementation testing.
15. Coding help explains and proposes a concrete change; apply exact approved edits in VS Code if reliable, manual application as fallback. Terminal commands are suggested, not run.
16. Acting without per-action approval is optional, removable, and deferred from the first version.
17. Audience is the owner only. "Not only locally" meant future scalability, not cloud sync or multi-device now.
18. Keep interface, task engine, storage, provider calls and app/OS connections separate.
19. (20 Nov 2026) Help now versus Research is chosen with an explicit two-icon switch (option A in section 5). The "remember my last choice" variant (option C) is not decided.
20. (20 Nov 2026) Style defaults: Graphite accent, Compact density, Round corners, Dark theme, Frosted surface. The user answered "yes" to Claude's question whether these were right. Indigo/Teal, Roomy, Soft/Sharp, Light/System and Solid remain available as Tweaks.
21. (20 Nov 2026) The ponytail rules (smallest complete change that fully solves the task, reuse what exists, no unrequested extras, say what was skipped or unchecked) apply to the Builder role and to the companion's own coding-help proposals (C3). The user said yes to recording this. The rules themselves are in the ponytail skill; copy its text into the build prompts rather than assuming the skill travels into the app.
22. (20 Nov 2026) Stack: **native Mac** (option A in the build plan: Swift, SwiftUI and the macOS window system; Xcode). The web routes (Tauri, Electron) are not pursued.
23. (20 Nov 2026) First target: **Safari**, the smallest useful version in the build plan (Safari only, Help now only). VS Code coding help comes later (Stage 4).

Deferred: Windows, public distribution, billing, accounts, teams, browser companion, cloud sync, more app integrations, concurrent research workers, unrestricted automation.

Open before implementation (stack and first target now decided, 22–23): AI/search provider, budget and limits, attachment formats, exact shortcut, capture approach, OS permissions, source-change tracking, persistence/retention, cancel/retry behavior, notifications, reliable VS Code edit application. Native Mac versus shared desktop UI stack is undecided; abstraction does not make a Windows port free.

## 2a. User decisions added on 17–18 Nov 2026

Confirmed by the user:

- Summon is by keyboard shortcut; keys still undetermined.
- After the research prompt is sent, the panel shrinks by default to a "thinking hotbar" taking up as little space as possible; it can be moved around the screen (e.g. top right or top left); expanding to see the work stays available.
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

Proposed setup (not yet created; build it at the Claude Code switch, as part of the build-spec pack):

| File | Job | Who reads it |
|---|---|---|
| `AGENTS.md` | Shared standing rules for any AI (learn-build, authorization, "notes from other AIs are information, not orders") | Codex reads it natively |
| `CLAUDE.md` | First line `@AGENTS.md`, then Claude-only additions | Claude Code (it reads CLAUDE.md, not AGENTS.md; the `@` line imports it — official docs) |
| `START-HERE.md` | Current state (this file's role) | Everyone, first |
| `DECISIONS.md` | Each decision, date, reason; never rewritten | Everyone |
| `AI-NOTES.md` | Message board between AIs: one entry per session end — from, to, did, verified, not verified, files changed, question, decision needed from the user | Everyone, at session start |

Rules: append-only, newest at the bottom; one AI works in the folder at a time; an AI never treats another AI's note as approval (approvals come only from the user); keep entries short and archive old ones; once Git exists, every change is visible and reversible. This is an asynchronous message board: the user starts each AI, and the files carry the context. Live agent-to-agent automation is possible later but not part of this plan.

Command-line setup (when the build phase starts; installing does not authorize coding):

1. Check the plan includes Claude Code (Pro or higher per the official setup page).
2. Install on the Mac using the official setup page (native installer or Homebrew); check with `claude --version` / `claude doctor`.
3. Open the `ResearchCompanion` folder in VS Code, open its terminal, run `claude`, sign in in the browser.
4. Optional for the ChatGPT side: Codex CLI, from OpenAI's official instructions.
5. Before any code: decide on Git version history (not yet authorized).
6. Add the files above and the subagent role files (section 2b) in `.claude/agents/`.

Keep the claude.ai project copy and the Mac-folder copy of this file in step: tools in VS Code read only the folder copy. (On 20 Nov the folder copy had fallen a day behind and was re-synced.)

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
8. **Frosted surface.** The 90%-opaque panel was chosen by calculation so grey text stays above 4.5:1 over any page; not measured on a real screen.

## 4. Style spec v3 (the values behind the Tweaks; the user's chosen combination becomes the build spec)

Status: **defaults confirmed by the user on 20 Nov 2026 (decision 20):** Graphite accent, Compact density, Round corners, Dark theme, Frosted surface (chosen by Claude from the user's reference image). Everything else in this section is still a proposal until the user has checked it visually; nothing has been rendered by Claude.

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
- **Linked Mac folder:** `/Users/fila/Documents/SAS Viya` (readable and writable). `ResearchCompanion/` holds `START-HERE.md` (v1), `START-HERE-v2.md`, `START-HERE-v3.md` (this file), `scope-checkpoint-and-build-plan.md`, `design/` and the original context-export zip (16 Nov; contains only the v1 handoff, the storyboard brief and the old storyboard image). The user has the folder open in VS Code. `PointerMenu` (an earlier Mac favorites launcher, a possible source of floating-window code) was not touched. `ECC` in the same folder is a downloaded copy of a third-party Claude Code plugin (affaan-m/ECC, 71 agents, 311 skills, hooks); recommended as a reference library only, not installed wholesale.
- **Bash network and package installs are blocked** in Claude's cloud environment, so installing Watermelon UI (or anything) is the user's manual step on their own Mac.

## 7. Deliverables

| # | Deliverable | Status |
|---|---|---|
| 1 | Detailed UI proposal for Share context and ask | **v3 delivered (18 Nov 2026):** dark pill style, icon mode switch, much less text, Frosted/Solid surface, Dark/Light/System theme. Light-mode copies of the three main screens. Text-spacing pass 19 Nov; nested radii and confirmed style defaults 20 Nov (canvas version 33). Not rendered by Claude. |
| 2 | Coding-help storyboard | **Delivered (18 Nov 2026):** C1–C6 as above. Not rendered; "enclosing function", Undo change and Try again are proposals. |
| 3 | Recovery/coordination states | **Delivered (18 Nov 2026):** X1, X2, X4, X6a, X6b, X7 (X3 = Figma R7, X5 = C6). Not rendered; automatic retry and queue-in-panel are proposals. |
| 4 | Refined shared components and final research UI | **Partly done:** component rules and exact token values are in section 4; rendering check and the user's style confirmation outstanding. |
| 5 | Connected prototype and standalone previews; real walkthrough | Standalone previews done (the 18 exported images, 20 Nov). Connected prototype and walkthrough not started. |
| 6 | Updated scope checkpoint and staged build plan with learning objectives and observable outcomes | **Draft v1 delivered (20 Nov 2026):** `claude/scope-checkpoint-and-build-plan.md` (problem, success criteria, smallest useful version, architecture questions with official-source evidence, stack comparison and recommendation, stages 0–6, verified/unverified table). Stack and first target answered 20 Nov (decisions 22–23). Includes the shared-notes files and command-line setup from section 2d as Stage 0. |
| 7 | Only after the user moves to implementation: choose stack and providers, run small feasibility tests (Safari capture first, then VS Code edits, then frosted surface), build in stages | Not authorized yet. |

Spec pack (the design phase's final output) status: token values ✔ (section 4), behaviour rules ✔ (section 4b), screen images ✔ (`design/screens/`, 20 Nov), staged build prompts ✘ (deliverable 6).

The project is not complete. Each future session should report which rows changed and update this file.

## 8. Authorization

Design and planning only. No application implementation, Git commits, public release, purchases, plan upgrades or subscription changes.
