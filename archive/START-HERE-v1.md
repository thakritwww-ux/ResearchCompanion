# Research Companion — self-contained continuation handoff

Exported 17 November 2026, Asia/Bangkok. Read this file first in a new chat, then `design/FIGMA-STORYBOARD.md`. This handoff preserves decisions and outstanding work; it does not itself run an agent or guarantee future execution. Verify live files before editing because they may have changed since export.

## Destination: Claude

The user clarified that they are continuing this work in Claude. Treat all local paths, Codex skill/tool names and Figma session details below as information from the previous environment, not as capabilities available in Claude. Do not require Sol/Astra switching; those were earlier Codex workflow choices. The learning approach is reproduced in this file and applies without installing a skill.

For transfer, provide Claude this Markdown file and `design/FIGMA-STORYBOARD.md` as attachments, plus `design/research-storyboard.png` as a visual reference. The ZIP bundles them, but the individual files are also available if archive handling is inconvenient. The links identify the existing editable Figma work; a pasted link alone does not establish permission or tool access to edit it.

Before attempting design edits, determine whether the current Claude environment actually has authorized Figma editing access. If it does, inspect and continue the existing design. If it does not, explain that limitation and prepare reviewable UI layouts/specifications and a visual draft using supported tools. Keep those outputs distinct from changes actually made in Figma. Do not claim to have read local files, opened the live prototype, edited Figma or tested app behavior without doing so. Ask for a missing attachment only if its content is needed and unavailable.

Portable continuation prompt:

“Continue this project using the attached START-HERE.md, FIGMA-STORYBOARD.md and storyboard image. Teach me using the learn-build approach described in the handoff. Preserve confirmed scope and track every unfinished deliverable. Start with a detailed visual UI proposal for Share context and ask, explaining trade-offs before recommending a direction. Use the existing Figma file if editing access is available; otherwise provide a reviewable visual draft and specifications and state what remains to transfer to Figma. Do not implement the application or commit code yet.”

## User intent and collaboration requirements

The user is a beginner who wants to learn how to structure projects and choose tools, not necessarily write every line themselves. They became frustrated when automation proceeded without teaching. Use `/Users/fila/.codex/skills/learn-build/SKILL.md` when available. Its essential requirements are reproduced here so continuation does not depend on that installation:

- Explain a tool's responsibility before its brand; explain what it does and does not handle.
- Explain consequential options and their pros/cons before recommending one. Give a reusable principle the user can apply to other projects.
- Resolve scope questions one at a time. Preserve accepted choices; do not repeat the entire discovery interview.
- Automate routine work, while explaining the purpose, connection to the architecture, result, and how the user can inspect it.
- Identify genuine manual work: account access, operating-system permissions, and trying the physical experience.
- Distinguish confirmed decisions, proposals and untested assumptions. Research current tooling using official sources.
- Provide a final scope checkpoint so the user can add/remove features. Keep the experience minimal and practical.

The working arrangement discussed was Astra for scope reasoning and Sol for Figma assembly, with review as needed. Switching is optional and does not alter scope. The user wants to see design progress. Use Figma plus local previews and concise explanations. Honor requests to pause immediately; resume from the saved state.

## Product in one paragraph

A private Mac desktop AI companion summoned by a keyboard shortcut, displayed in one floating sidebar alongside ongoing work. It can explain, teach and help debug immediately, or independently research a question using explicitly shared passages and resources. Research continues while the user works elsewhere. Task context and findings remain accessible across relevant pages the user explicitly adds. The first supported applications are Safari and VS Code. Build for personal use first, with architecture that can grow later.

## Why it exists

Today the user selects, copies and pastes content into ChatGPT, switches screens repeatedly, and loses context across pages. The product should let them ask about their current work, attach relevant context and retain continuity without repeating that manual transfer. A concrete research example: while drafting a market analysis, ask “Find evidence that challenges the assumption in this paragraph.” Return a short finding, supporting links and evidence gaps. A coding example: explain a selected error, propose an exact file change and allow approval before applying it.

## Confirmed decisions

1. Mac desktop first; Safari and VS Code first. Eventually broader app support, but not in the initial integration commitment.
2. Keyboard shortcut to summon; exact key combination undecided. A clickable tab/pill is a proposed secondary surface, not an agreed replacement.
3. One visible sidebar. Expanded or minimized by user choice; never mandatory auto-collapse. Provide an obvious minimize control and visible progress while working.
4. Immediate help plus one running research task; additional research tasks queued.
5. At most two active source contexts: immediate help and research. Multiple explicitly collected source snapshots may belong to a task. This is not permission to monitor every open window.
6. Capture selection plus surrounding passage. Allow additional resource uploads; formats and limits undecided.
7. A task begins anchored to its initial source. Explicit “Add current context” brings a different relevant page/app selection into the same task. Navigation alone does not add context.
8. Default destination for added context is the displayed task, clearly labeled and changeable before adding. Preserve previous sources and conversation.
9. When the original tracked source changes, offer an update. Continue using its earlier snapshot until the user chooses to update. Detecting changes reliably remains a technical feasibility question.
10. Start clear research requests independently. Ask a focused clarification for consequential ambiguity, such as geography or timeframe.
11. Short written findings with expandable evidence, source links, gaps/uncertainty and follow-up. Report what evidence supports, even if it does not challenge the original assumption.
12. Bounded first research pass, optional “Research further.” Actual spend/time/token limits undecided.
13. Cloud AI first. Provider, billing, privacy and retention policies undecided. This does not authorize uploading unrelated private data.
14. Persist task workspaces and history. Quit pauses research and saves progress; reopening offers resume. Recovery/checkpoint semantics require implementation testing.
15. Coding help explains and proposes a concrete change. Target exact approved file edits in VS Code if reliable; manual application is the fallback. Initially suggest terminal commands for the user to run.
16. Direct action without per-action approval within narrow boundaries is optional and removable if too difficult; deferred from the default first version.
17. Initial audience is the owner privately. The user clarified that “not only locally” meant future scalability, not immediate cloud sync, browser access or multiple-device delivery.
18. Separate interface, task engine, storage, provider calls and app/OS connections. This supports future expansion without building large-scale infrastructure now.

## Deferred and unresolved

Deferred: Windows release, public distribution, billing, accounts, teams, browser companion, cloud synchronization, many application integrations, concurrent research workers, unrestricted automation.

Open before implementation: technical stack, AI/search provider, budget/limits, attachment formats, exact shortcut, capture approach, OS permissions, original-source tracking, persistence/retention, cancellation/retry behavior, notifications, and reliable VS Code edit application.

Windows portability was discussed: research rules/data formats may transfer; native SwiftUI/AppKit interface, desktop window behavior, permissions/context capture, credentials, packaging and testing need Windows-specific work. Safari would need an alternative browser. A VS Code extension may make that integration more portable. Native Mac vs shared desktop UI stack remains undecided. Do not claim that abstraction makes migration free.

## Current authorization and phase

Design and planning are authorized. The user explicitly asked to continue the Figma storyboard using learn-build, starting with research. No application implementation, Git commits, public release, purchases or plan upgrades are authorized by that request. The latest user requested this context export.

The last discussion explained that storyboard/wireframes are early UI, detailed UI design follows, and implementation comes after review and technical feasibility checks. Recommended next design deliverable: one detailed editable “Share context and ask” screen, then reuse its visual rules across research and coding-help flows. This was a recommendation, not a user-approved visual style. Coding-help and recovery storyboard deliverables remain outstanding; do not lose them while polishing research UI.

## Actual artifacts and verified status

Workspace: `/Users/fila/Documents/SAS Viya/ResearchCompanion`.

- `design/FIGMA-STORYBOARD.md`: detailed scope and storyboard specification, proposed screen wording, recovery states, review walkthrough, and progress notes. This is the source brief, not application code.
- `design/research-storyboard.png`: saved overview image (552,498 bytes verified on export). This can be viewed without Figma. It is a static picture, not a live prototype.
- Figma file: https://www.figma.com/design/2qJWiUoHfgMOIpFWFJE45J
- Overview: https://www.figma.com/design/2qJWiUoHfgMOIpFWFJE45J?node-id=8-134
- Clickable research prototype: https://www.figma.com/proto/2qJWiUoHfgMOIpFWFJE45J?node-id=12-107&starting-point-node-id=12%3A107

The research design has seven main overview states: share context, running research, minimized, add another page, short finding, evidence, and original-source update. Separate top-level frames support clickable navigation, plus attachment/destination/added-source/updated-source/stopped-task branches. The overview board itself is static.

Verified: editable text/frame/instance layers, Inter font, no flattened UI image inside the overview, corrected text reflow/button sizing, and 44 NAVIGATE actions with valid destinations after final cleanup. This is structural and visual validation; no end-to-end user walkthrough was completed. Findings and sources are explicitly illustrative. No real research or context capture occurs in Figma.

Known prototype limits: fixed paths rather than persistent task state; some returns reset to default running research even after adding sources, completing or stopping. Minimized state is illustrative and not a validated desktop overlay. Text entry and attachment selection are simulated. Do not claim that every path combination works. Before making a final interaction prototype, resolve minimize/restore for new/running/completed/stopped tasks and preserve added-source state across relevant routes.

## Figma continuation details

File key: `2qJWiUoHfgMOIpFWFJE45J`. Existing task session UUID: `e34ba601-a7a4-436c-8f67-03f360945bce`. Reuse for eligible follow-ups if accepted; follow current tool instructions if a fresh task needs a new session.

Page ID `0:1`, name `01 Research journey`. Overview board `8:134`.

Interactive frame IDs:

| State | ID |
|---|---|
| R1 Share context | 12:107 |
| R2 Research running | 12:146 |
| R3 Minimized | 12:192 |
| R4 Add context | 12:216 |
| R5 Finding | 12:258 |
| R6 Evidence | 12:295 |
| R7 Original source changed | 12:332 |
| R2b Added source retained | 12:370 |
| R2u Updated context | 12:416 |
| R1b Resource attached | 12:462 |
| R1a Attachment simulation | 12:501 |
| R4a Choose destination | 12:518 |
| R2s Stopped research | 13:236 |

Read the live file before edits; avoid recreating it. Figma plugin is installed and authenticated. The account reported Starter / View seat; one team plan was available. User saw a Dev-plan upgrade prompt in the embedded view. Exact cause was not observed. Official guidance distinguishes free design viewing from Dev Mode (unavailable on Starter): https://help.figma.com/hc/en-us/articles/19813618057623-Dev-Mode-for-admins . Do not purchase or upgrade. Use direct design/prototype links and the local PNG when the embedded view fails. `open_in_codex` queued opening the local PNG; this does not prove the user saw it.

Mandatory Figma skills, if available: `figma-use` and `figma-generate-design` under `/Users/fila/.codex/plugins/cache/openai-curated-remote/figma/19.0.0/skills/`. Discover current tool schemas before calls. Prior library discovery chose Simple Design System; no product brand/font was supplied. Neutral Inter wireframes are provisional.

Reusable asset keys:

- Button component set: `cc8b558dc7d9684011b6b99ce8e6509399bc836b`.
- Background Default: `a4865545b526a5b3399a512667f40c9efe0c2fc4`.
- Background Secondary: `34f184ba91e9ebb52258b767a603f5c2c97956a2`.
- Body Base text style: `cebee1b62ea594fa8f97b0b247fd163730736f2a`.

Prior API lessons: reimport library assets by key rather than trusting old imported node IDs; NAVIGATE targets must be different top-level frames on the same page; nested overview frames cannot be direct destinations. Set text width before HEIGHT auto-resize, and restore horizontal hug/width-and-height sizing for button text. Load fonts before editing. Clear inherited library demonstration reactions on static overview instances. Verify actual screenshots, not just successful tool results. No live runtime variables from prior function calls should be assumed available.

## Remaining deliverables and completion criteria

1. Detailed UI proposal: explain visual choices and trade-offs, build the “Share context and ask” sidebar as editable Figma layers, show beside Safari, supply an accessible preview, and let the user assess it before applying the style everywhere.
2. Complete coding-help storyboard: selected code/error → inspected context → explanation → exact proposed change → explicit approval → applied/unverified or manual fallback. Include stale-file re-review, and keep research status visible.
3. Complete recovery/coordination states: task queue, unavailable context, consequential clarification, interruption/retry, quit/reopen resume, research limit/partial findings. Preserve optional minimize and one-running-research limits.
4. Refine shared components and final research UI: readable context preview, task/source identity, attachments, status, minimize, findings and evidence. Resolve prototype state-loss limitations or clearly document residual simulation limits.
5. Deliver a connected prototype and standalone previews. Check clipping/overlap, text readability, all navigation destinations and meaningful walkthrough paths; do not equate valid destination IDs with successful usability testing.
6. Deliver an updated scope checkpoint: confirmed first version, deferred, unresolved feasibility issues, and a staged build plan with learning objectives and observable outcomes.
7. Only after the user moves into implementation: research/choose stack and providers, run small feasibility tests for Safari/VS Code capture and approved edits, then build incrementally. The design phase does not authorize silently building/releasing the whole product.

Do not mark the overall project complete when only research wireframes are done. Each future agent should report which of these deliverables it completed, which remain, and update this handoff when scope/status materially changes.

## Earlier separate project: Pointer Menu

`/Users/fila/Documents/SAS Viya/PointerMenu` is an earlier native Mac favorites launcher, not the AI companion. It opens Safari, Canva and Spotify using a pointer corner dwell/menu. SwiftUI draws interface, AppKit handles desktop/window lifecycle, NSWorkspace opens apps/URLs. NSWorkspace does not read arbitrary documents or perform research.

The app was compiled and ad-hoc signed at `PointerMenu/dist/Pointer Menu.app`; seven core behavior checks passed earlier. Physical UI launch testing was interrupted, so desktop behavior is not verified end-to-end. Local command-line Swift tools had mismatches; project scripts use direct swiftc and a local VFS overlay. Do not alter system tools on that basis without investigating. Reuse of this project's floating UI remains an option, not a chosen foundation for the new assistant.

An Instagram reference (https://www.instagram.com/p/DXk3VriDylM/) showed a cursor companion; the author linked heyclicky.com. Observed similarity was help alongside ongoing work, not verified background research/citation features. Do not assume the reference establishes capabilities.

## Suggested fresh-chat instruction

“Read START-HERE.md and design/FIGMA-STORYBOARD.md in this ResearchCompanion folder. Continue using learn-build. Preserve the confirmed scope, inspect existing Figma work, and keep the remaining deliverables visible. Start with a detailed UI proposal for Share context and ask, explaining trade-offs before recommending a direction. Keep coding-help and recovery storyboards on the remaining-work list. Show previews I can view without Dev Mode. Do not commit or implement the application yet.”
