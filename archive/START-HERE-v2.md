# Research Companion — continuation handoff v2 (self-contained)

Written 17 November 2026 (Asia/Bangkok) by Claude, at the end of one working session. **This file supersedes `START-HERE.md`** (kept unchanged beside it as the earlier record). Read this file first; `design/FIGMA-STORYBOARD.md` remains the storyboard brief. Verify live files before editing; they may have changed.

## 0. Exact next action

Ask the user the one open decision in section 5 (how the sidebar chooses between "Help now" and "Research"), write the short design brief described in section 2a with them, draft the movable hotbar and revise the Share-context screen (section 4) to the minimal direction, and only then reuse its rules for deliverable 2 (coding-help storyboard). Do not implement the application, commit code, purchase anything or change subscriptions.

Portable prompt for the next chat:

"Continue this project from the attached START-HERE-v2.md and design/FIGMA-STORYBOARD.md. Teach me using the learn-build approach in the handoff. Preserve confirmed decisions; treat everything marked proposal as unapproved. First collect my feedback on the Share context and ask draft and resolve the open decision in section 5. Then build the coding-help storyboard. Check whether you can really edit the Figma file before saying so. Do not implement the application or commit code."

## 1. How to work with the user (learn-build)

The user is a beginner learning to structure projects and choose tools; they delegate coding but want to own the decisions. They were frustrated when automation ran without teaching.

- Explain a tool's responsibility before its brand: what it handles and what it does not.
- Explain options and trade-offs before recommending; give a reusable principle and say what evidence would let the user check the choice themselves.
- Resolve consequential decisions one at a time. Never re-run the scope interview.
- Automate routine work; explain purpose, result and how to inspect it.
- Name the genuinely manual work: account access, OS permissions, trying the physical experience.
- Always separate confirmed decisions, proposals and untested assumptions. Use official sources for current tooling.
- Keep outputs minimal and scope-limited; no unrequested additions. Honor a request to pause immediately.

## 2. Product and confirmed decisions (unchanged this session)

A private Mac desktop AI companion, summoned by a keyboard shortcut, shown in one floating sidebar beside ongoing work. It explains, teaches and helps debug immediately, or researches a question independently using explicitly shared passages and resources, while the user keeps working. First supported apps: Safari and VS Code. Personal use first, structured so it can grow.

Why: today the user copies content into a chat window, switches screens and loses context across pages.

Confirmed:

1. Mac desktop first; Safari and VS Code first.
2. Keyboard shortcut summons it; exact keys undecided. A clickable tab/pill is a proposed secondary surface only.
3. **Revised by the user on 17 Nov 2026 (see section 2a).** One visible sidebar. After a research prompt is sent it shrinks by default to a small movable status bar ("hotbar"); the user can expand it at any time to see the work. Visible progress stays. (Earlier wording, now replaced: "expanded or minimized by the user's choice; never forced auto-collapse".)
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

Deferred: Windows, public distribution, billing, accounts, teams, browser companion, cloud sync, more app integrations, concurrent research workers, unrestricted automation.

Open before implementation: stack, AI/search provider, budget and limits, attachment formats, exact shortcut, capture approach, OS permissions, source-change tracking, persistence/retention, cancel/retry behavior, notifications, reliable VS Code edit application. Native Mac versus shared desktop UI stack is undecided; abstraction does not make a Windows port free.

## 2a. User decisions added after the first draft (17 Nov 2026)

Confirmed by the user:

- Summon is by keyboard shortcut; keys still undetermined.
- After the research prompt is sent, the panel shrinks by default to a "thinking hotbar" to take up as little space as possible.
- The hotbar can be moved around the screen, for example top right or top left.
- Expanding to see the work being done must remain available.
- Visual direction: minimalistic, seamless, not overpowering while working across different windows.

Consequences (proposals, not yet confirmed):

- Storyboard R3 (minimized) becomes the default state after sending; R2 (running, open) becomes the state reached by expanding. C5 and P2 in section 3 are resolved in favor of a movable bar.
- The hotbar shows the task name and a plain-text status. When a finding is ready it changes its label and stays collapsed; it does not reopen itself.
- Undecided: whether "Help now" answers also shrink (they need reading, so probably not); whether a clarification question (X1) expands the panel or only flags the hotbar; whether the hotbar position is remembered per screen.
- The Share-context draft in section 4 still shows a text "Minimize" button and a full-height panel; it has not been revised for this direction.
- The help-versus-research decision in section 5 is still open.

Design brief: the user asked whether to add design skills or keep a dedicated prompt sheet. Recommendation given: keep a short design brief in this project (it travels to any model); skills do not provide Figma access, which requires a Figma connection. The brief has not been written yet.

## 2b. The user's overall plan and why visuals exist (stated 17 Nov 2026)

- An AI (Claude or ChatGPT) writes the build prompts and lays out the key fundamentals of the build; the user does not plan to hand-code.
- Figma was proposed only so the user can see the UI first-hand, which makes it easier to set scope and understand the functionality, and so the user controls aesthetic customization.
- So the design phase exists to serve three purposes: seeing, scoping and aesthetic control. Figma itself is a means, not a requirement.

Consequence explained to the user (proposal, awaiting their choice of tool): the builder AI needs screenshots, a screen-by-screen behavior spec and design-token values (colors, type, spacing, radii), not a Figma file. The visual tool should be whichever one the user can edit directly and the assisting AI can also reach. Options offered: A. the Claude Design canvas as the main visual sandbox (the AI can build, the user can edit and tweak; no Figma seat issue); B. Figma as the main sandbox (the user edits by hand; this Claude session cannot reach it; the user's seat may limit editing); C. both, at the cost of duplicate work. Recommendation: A. **User chose A on 17 Nov 2026**: the Claude Design canvas is the main visual sandbox, with style switches (accent, density, corner roundness, light/dark). Final output of the design phase: a build-spec pack = screen images + behavior rules + token values + staged build prompts.

## 2b-2. Motion and transparency rules (user approved, 18 Nov 2026)

Exact looks are to be chosen in the Sonnet design chat; these rules bind them:

- **Motion:** float-in/float-out is short and subtle (a quick fade + slide, roughly 0.2 s). When macOS "Reduce Motion" is on, use a fade only.
- **Transparency:** the panel and bar background may be slightly translucent, but text must keep at least 4.5:1 contrast over any page behind it. When macOS "Reduce Transparency" is on, the background is solid. Builder note (untested): macOS system blur materials may provide this without custom blur.
- Text boxes, field styling and other small visual details: decide in the Sonnet chat using the chosen style tokens.

## 2c. AI workflow plan for building (user's idea, 17 Nov 2026)

User's stated plan: use different models for different roles, e.g. a faster model (Sonnet) to check the design system and the strongest model (Opus) for reviewer and planner roles.

Agreed reasoning: model choice should match how much judgment a role needs. Tokens are not saved by switching models inside one chat (each switch re-reads the whole chat); they are saved by giving each role its own small context. Claude Code subagents support this: each runs in its own context and its definition file can name a model.

Proposed role table (not yet confirmed; set up at the Claude Code switch, step 6):

| Role | Model tier | Job |
|---|---|---|
| Planner | Strongest (Opus) | Scope, architecture, build-spec prompts |
| Builder | Main session; fast tier for routine code, strongest when stuck | Does the work, explains choices |
| Design checker | Fast (Sonnet) | Screens vs token values, contrast, 44 px targets, consistency |
| Reviewer | Strongest (Opus) | Milestone check against decisions; flags untested claims; reports only |

Rules: reviews only at milestones, max two rounds, the user decides. Write roles by tier in docs, since model names change. Check which models the user's plan includes before fixing names.

## 3. Review of the previous handoff (done this session)

Checked: the ZIP's `START-HERE.md` is byte-identical to the standalone copy; the ZIP's storyboard file and PNG match the sizes of the live files in `/Users/fila/Documents/SAS Viya/ResearchCompanion`. The Figma file itself was **not** opened (see section 6), so every statement about it below is inherited, not verified.

### Contradictions and inconsistencies

| # | Finding | Suggested handling (proposal) |
|---|---|---|
| C1 | Storyboard brief says evidence "expands in place" under the finding; the Figma file reportedly has evidence as a separate frame (R6). | Final UI: expand in place so the finding stays visible. Keep R6 as a prototype technique only. |
| C2 | Brief plans four Figma pages (`01 Scope & flow` … `04 Recovery states`); the actual file has one page named `01 Research journey`. | Rename/add pages at the next real Figma session. Not blocking. |
| C3 | Frame numbering differs: brief has R1–R5 plus X1–X7; Figma has R1–R7. Figma R7 (original source changed) is the brief's X3. | Treat X3 as already storyboarded; do not rebuild it under recovery states. |
| C4 | Storyboard R1 shows the task already named "Test the adoption assumption" and the question as fixed text, before anything was asked. The brief says an empty question field. | A new task is "New research task"; a name is created at start (proposal, used in the new draft). |
| C5 | Brief says the minimized pill "must not cover the selected passage"; the storyboard notes its position is fixed and to be tested. An app generally cannot know where a selection sits on screen. | Pill sits at a screen edge and is movable by the user. Drop the "must not cover" promise. |
| C6 | Decision 5's "two active source contexts" reads oddly next to "several snapshots per task". | Reading adopted: two live anchors (help, research); each task keeps any number of frozen snapshots. Not a scope change. |
| C7 | Deliverable 1 required editable Figma layers; this environment could not edit Figma. | Delivered as a Claude Design canvas plus the transfer spec in section 4. Figma transfer is outstanding. |

### Missing requirements (nobody has decided these)

- How the user chooses immediate help versus research (section 5).
- What "surrounding passage" means precisely: the draft assumes one paragraph before and after in Safari. No rule yet for code (lines? enclosing function?) or for very long paragraphs.
- Whether the user can remove the surrounding text and share the selection only.
- Summoning with nothing selected (different from X2 "could not read").
- Where task history and the queue live inside the sidebar; the brief lists a "task selector" component that no screen shows.
- Empty-question state, a send shortcut, panel width/resizing, dark appearance.
- What happens to running research when the Mac sleeps (quit is covered; sleep is not).

### Feasibility risks, most consequential first (all untested; from general platform knowledge, to be confirmed against official Apple and VS Code documentation)

1. **Reading the Safari selection plus surrounding text at the moment of summon.** The panel must appear without taking focus away, or the selection may be lost. Selected text alone may be reachable through macOS Accessibility permission; surrounding paragraphs need access to the page structure, which likely means a Safari extension or Safari's scripting route. This decides the capture architecture and should be the first feasibility test.
2. **Floating panel versus page content.** A 380 px overlay covers part of the page. Moving or resizing another app's window requires Accessibility permission and may feel intrusive. The draft assumes an overlay.
3. **Source-change detection (decision 9).** Continuous watching edges toward the monitoring that decision 5 rules out. Proposal: compare only when the user summons the sidebar on that source, or presses a "check" control.
4. **VS Code.** An extension is the expected route for selection, file identity, diagnostics and applying an approved edit; it needs a local channel to the Mac app. Stale-file detection (X5) depends on it.
5. **Pause/resume.** Research is a series of cloud calls made from the Mac; quit, sleep and lost network all interrupt it. Checkpoint granularity is undefined.
6. **Privacy of surrounding text and attachments.** Surrounding text can include things the user did not consciously select; the preview is the only control. An attachment is shared whole.
7. **Global shortcut conflicts** with Safari, VS Code and system shortcuts.
8. **Figma seat.** The account was reported as Starter with a View seat. Whether the user can hand-edit the file is unverified; no upgrade is authorized.

### Recommended changes to earlier material (proposals; none adopted without the user)

P1 check for source changes on summon rather than continuously (risk 3). P2 movable edge pill (C5). P3 explicit Help now / Research switch (section 5). P4 task named at start, editable (C4). P5 evidence expands in place (C1). No confirmed decision is altered by these.

## 4. Completed this session: Share context and ask — detailed UI proposal

Status: **proposal, not approved, not rendered or tested by the author** (the design tool's rules forbid self-checking without asking; the user should look for clipped or overlapping text). Not in Figma.

Artifact: Claude Design canvas "Research Companion — Share context and ask", https://claude.ai/artifact/DeWMZEaNwjCyXXeRho9Tf2 (private to the user; exportable from its Share menu). Two artboards:

- `Main.dc.html`, 1440 × 900: the sidebar beside a simplified Safari window, question typed, ready to start.
- `Sidebar-details.dc.html`, 380 × 1080: the same sidebar with surrounding text expanded and one resource attached (file name is a placeholder; formats are undecided).

### Layout, top to bottom, and the reason for each part

1. **Header**: product name, text "Minimize" button. Text rather than an icon because decision 3 asks for an obvious control.
2. **Mode switch**: two segments, "Help now" and "Research", with one line saying research runs in the background one at a time. Makes the cost and speed difference visible before sending.
3. **Task identity**: "New research task" and a note that a name is created at start.
4. **What will be shared**: one card per source showing title, app and capture type; the selected passage in the same blue tint as the selection in the page, so the eye links the two; a row to show or hide the surrounding text (collapsed by default); then attachments.
5. **Your question**: a labeled text field directly above the action.
6. **Footer, pinned**: one sentence listing exactly what is sent to cloud AI, then the single primary button "Start research".

### Options weighed

- *Context above the question (chosen) versus question first, chat-style.* Context first matches the product promise "inspect what is shared before sending" and matches the order of events: the selection already exists when the panel opens. Cost: the question field sits lower; mitigated by collapsing surrounding text and pinning the footer.
- *Surrounding text collapsed (chosen) versus always visible.* Collapsed keeps the panel short; the row still states that it is included and how much, so nothing is hidden. Always-visible is more transparent but pushes the question off-screen on small displays.
- *Explicit mode switch (recommended, undecided) versus one box that routes automatically.* See section 5.
- *One accent color (chosen) versus neutral only.* The earlier wireframes were deliberately neutral. One accent now marks the single primary action and the shared passage; statuses still need text, never color alone.

Reusable principle: put the thing the user must verify above the thing that commits them, and put the commit control last.

### Figma transfer specification

Frame 1440 × 900. Sidebar 380 wide, 36 from top/right/bottom, corner radius 16, 1 px border #C9CDD6, white fill, soft drop shadow. Inner horizontal padding 20. Section spacing 18.

| Token | Value | Use |
|---|---|---|
| Ink | #1C1E21 | Primary text |
| Secondary text | #5C6370 (labels), #4A505C (footer note), #3A3F49 (quiet buttons) | All pass 4.5:1 on white |
| Accent | #2F3FB5 | Primary button fill, focused field border, "Show/Hide" |
| Selection tint | #DCE3FB | Selected passage in page and in sidebar |
| Borders | #C9CDD6 (controls), #DDE0E6 (cards), #E6E8EC (divider) | |
| Surfaces | #FFFFFF panel, #EEF0F3 segmented track, #FAFAFB footer | |

Type: Inter (same as the existing Figma file). 18/24 semibold task title; 15 semibold header and primary button; 15/22 question text; 14/21 passage; 14 semibold source title; 13 quiet buttons and expanded surrounding text; 12/17 helper text; 11 semibold uppercase section labels with 0.6 px tracking.

Controls: all buttons at least 44 high; primary button 48 high, full width, radius 10; segmented control is a 2-column grid, 4 px padding, radius 10; source card radius 12; passage block radius 8, padding 10 × 12; question field 76 high, radius 10.

Components to create in Figma (names from the brief): sidebar shell, mode switch, source card (variants: collapsed, expanded), attachment row, composer, disclosure footer. To transfer: rebuild frame `12:107` (R1) and `12:462` (R1b) with these values, keep existing prototype links, then export a PNG.

## 5. The one open decision for the user

**How does the sidebar know whether a question is immediate help or research?**

- A. Explicit switch (in the draft). Predictable; the user always knows whether they are spending research budget and waiting. Costs one extra choice per question.
- B. One question box; the assistant decides. Fewer steps; but a wrong guess either wastes a research pass or gives a shallow answer, and it is harder to explain why something took minutes.
- C. Explicit switch that remembers the last choice and pre-selects research when a research task is not already running.

Recommendation: A for the first version (C is a small later refinement). Assumption: predictability matters more than saving one click for a single private user with an undecided budget. If the user picks B, the mode switch is removed and decision 10's clarification step carries more weight.

## 6. Tools and access in this session

- **Figma**: no Figma connection existed in the Claude session. The file was not opened, inspected or edited. The previous Codex plugin session IDs do not carry over.
- **Claude Design canvas**: used for the visual draft. It is an editable design surface inside Claude; it is not Figma and nothing syncs between them.
- **Linked Mac folder**: `/Users/fila/Documents/SAS Viya` was readable and writable. Only this file was added, in `ResearchCompanion/`. Nothing else was changed; `PointerMenu` was not touched.

Existing Figma work (inherited, unverified): file https://www.figma.com/design/2qJWiUoHfgMOIpFWFJE45J ; overview node `8:134`; prototype https://www.figma.com/proto/2qJWiUoHfgMOIpFWFJE45J?node-id=12-107&starting-point-node-id=12%3A107 . Page `0:1` "01 Research journey". Frames: R1 `12:107`, R2 `12:146`, R3 `12:192`, R4 `12:216`, R5 `12:258`, R6 `12:295`, R7 `12:332`, R2b `12:370`, R2u `12:416`, R1b `12:462`, R1a `12:501`, R4a `12:518`, R2s `13:236`. Reported: editable layers, Inter, 44 valid navigation links, no end-to-end walkthrough, illustrative content only. Known limits: fixed paths, some returns reset to the default running state, minimized state illustrative, text entry and attachments simulated. Library: Simple Design System; button set key `cc8b558dc7d9684011b6b99ce8e6509399bc836b`. Earlier API lessons: re-import library assets by key; navigation targets must be different top-level frames on the same page; set text width before auto height; load fonts before editing; check real screenshots.

Other artifacts: `design/FIGMA-STORYBOARD.md` (brief), `design/research-storyboard.png` (static overview, 552,498 bytes). Separate earlier project `PointerMenu` (a Mac favorites launcher; compiled, desktop behavior not verified end to end) is a possible source of floating-window code, not a chosen foundation.

## 7. Deliverables

| # | Deliverable | Status |
|---|---|---|
| 1 | Detailed UI proposal for Share context and ask | **v2 delivered (18 Nov 2026)** on the same Claude Design canvas: slim 340 px panel that hugs its content (artboard 1), the movable bar after Start with status variants Researching / Finding ready / Needs an answer and position top right / top left (artboard 2), and the panel with surrounding text shown and a file attached (artboard 3). Every artboard has Tweaks for accent (Indigo/Teal/Graphite), density (Compact/Roomy), corners (Sharp/Soft/Round) and theme (Light/Dark). v1 artboards were replaced. Not rendered or checked by the author; awaiting the user's style choice. Section 4's spec describes v1 and must be updated once the user picks values. |
| 2 | Coding-help storyboard: selected code/error → inspected context → explanation → exact proposed change → approval → applied-but-unverified or manual fallback; stale-file re-review; research status stays visible | Not started |
| 3 | Recovery/coordination states: queue (X4), context unavailable (X2), clarification (X1), interruption/retry and quit/reopen (X6), research limit with partial findings (X7), stale file (X5). X3 exists as Figma R7. | Not started |
| 4 | Refined shared components and final research UI; fix or document prototype state loss | Not started (section 4 defines the first component rules) |
| 5 | Connected prototype and standalone previews; check clipping, readability, every destination and real walkthrough paths | Not started |
| 6 | Updated scope checkpoint and staged build plan with learning objectives and observable outcomes | Not started; section 3 is input to it |
| 7 | Only after the user moves to implementation: choose stack and providers, run small feasibility tests (Safari capture first, then VS Code edits), build in stages | Not authorized yet |

The project is not complete. Each future session should report which rows changed and update this file.

## 8. Authorization

Design and planning only. No application implementation, Git commits, public release, purchases, plan upgrades or subscription changes.
