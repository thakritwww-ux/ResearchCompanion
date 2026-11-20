# Research companion — Figma storyboard draft

Prepared 17 November 2026. Working title only. This is a design brief, not a Figma file or a working application. Screen arrangements and wording below are proposals for review. No implementation stack is selected by this document.

## Research journey design progress

The research journey is now assembled as editable layers in [Figma](https://www.figma.com/design/2qJWiUoHfgMOIpFWFJE45J?node-id=8-134). The clickable [research prototype](https://www.figma.com/proto/2qJWiUoHfgMOIpFWFJE45J?node-id=12-107&starting-point-node-id=12%3A107) starts at Share context and ask. This is a simulated interaction design, not an implemented assistant. Coding help and remaining recovery states are still pending.

Seven overview screens cover capture, running research, minimizing, adding another page, short findings, evidence, and changed original context. Additional interactive frames show attachments, choosing a destination, confirming added or updated context, and stopping/resuming. A separate overview board is static; use the prototype for clickable navigation. The layout uses Simple Design System button instances and background variables with Inter typography. Navigation validation found 44 navigation reactions with no invalid top-level destinations. The overview was visually checked and corrected for text reflow and button sizing. AI findings and sources are clearly marked as illustrative.

The prototype uses fixed example paths rather than a real task store; it does not yet preserve every branch combination when navigating between simulated states. Its attachment chooser also simulates selection. Real history, context capture, background research and task recovery require implementation and testing.

Viewing: a free View seat supports viewing designs; Dev Mode requires a different seat and is unavailable on Starter. Use the ordinary design or prototype URL if the embedded integration shows an upgrade screen. The precise cause of that embedded prompt has not been observed. No plan or billing changes were made.

Learning checkpoint: a frame describes a visible state; a prototype connection describes a transition caused by an action. Keeping source identity visible helps the user inspect what the assistant knows. Showing a short finding first, with expandable evidence, trades immediate detail for a quieter working surface.

## Design objective

Help the user ask questions, learn, debug and delegate research without repeatedly copying context into a separate chat window. Preserve the relationship between each task and its explicitly shared sources while the user continues working.

Start with low-fidelity desktop wireframes. This makes flow changes inexpensive. Visual styling and branding come after the user can follow the complete interaction.

## Scope checkpoint

### Agreed direction

- Private Mac application, initially for the owner's use; structure for future growth without building a public platform now.
- VS Code and Safari are the first supported applications.
- Keyboard shortcut summons one floating sidebar. Exact shortcut is undecided.
- The user can leave the sidebar expanded or minimize it; research continues in either state.
- Immediate help alongside one running research task. Additional research tasks are queued.
- At most two active source contexts: immediate help and research. A task can retain several explicitly added source snapshots; this does not authorize monitoring every saved source or every open window.
- Selected text plus surrounding passage, with optional resource attachments.
- Explicit “Add current context” preserves relevant new sources in the displayed task; show the destination and allow changing it.
- Offer an update when the tracked original source changes; do not silently replace the research context.
- Short findings, linked evidence, gaps and follow-up questions.
- Bounded research pass, with optional further research. Exact limits remain undecided.
- Explain coding issues and preview proposed changes; apply approved VS Code file edits if the integration proves reliable. Manual application is the fallback. Initially, terminal commands are suggested for the user to run.
- Cloud AI processing of the context shared for a task. Provider and operating budget remain undecided.
- Saved tasks and history; quit pauses research and reopen offers resume. Persistence and checkpoint feasibility must be verified during implementation.

### Deferred

Public accounts, billing, team collaboration, cloud synchronization, a browser-based companion, Windows implementation, more application integrations, simultaneous research workers, and direct actions without individual approval. Future scalability is an architectural requirement, not a promise that those features are included in version one.

### Proposed visual defaults

- A right-side floating panel; positioning and size can be revised after trying the prototype.
- A persistent minimize button and a compact status pill when minimized.
- Immediate help and research are two views within the same panel, not separate floating windows.
- Research status remains visible while viewing immediate help.
- Status and completion stay quiet in the sidebar/pill. System notifications are undecided.
- A preview makes selected text, surrounding context, attachment names and destination inspectable before sending new context to AI.

### Still open; not necessary to block the first wireframes

Exact shortcut, attachment formats and limits, provider and budget, research stopping limits, storage/retention details, notifications, and implementation feasibility for capture, original-source change detection, task recovery and approved edits. The prototype must not imply these integrations already work.

## Figma structure

Create pages: `01 Scope & flow`, `02 Research journey`, `03 Coding help`, and `04 Recovery states`.

Use a proposed 1440 × 900 desktop frame with a 380-pixel-wide sidebar, then adjust after testing readability. Show a simplified Safari or VS Code window behind it to make the relationship to ongoing work clear. The surrounding application is context, not another product we are redesigning.

Reusable components: sidebar shell, task selector, source chip, expandable context preview, attachment row, research status, queued-task row, result card, evidence row, proposed-edit card, composer and minimized status pill. Components are reusable design pieces; variants represent states of the same piece.

Use neutral colors and one accent for the primary action. Include text with every status; color alone must not communicate progress or failure. A prototype connection specifies what a click does, while a frame shows what the user sees afterward.

## Journey A: research while continuing work

All example content is illustrative, not a researched finding. Do not present invented sources or URLs as real evidence.

| Frame | Situation and visible content | Interaction and destination |
|---|---|---|
| R1 — Summon | Safari contains a selected paragraph: “Small businesses will adopt this service primarily because it saves time.” The sidebar opens beside it. Show the source title and selected passage, an expandable surrounding-passage preview, attachment control, and an empty question field. | Prototype hotspot labeled “Summon shortcut” opens the sidebar; this simulates the system shortcut. Enter “Find evidence that challenges this assumption.” Preview the capture before starting. |
| R2 — Research running | Named task: “Test the adoption assumption.” Show source chips and a plain-language status such as “Comparing sources.” Keep minimize, task navigation and a stop control visible. | Start research enters this state. Minimize leads to R3; leaving it open is equally valid. A materially ambiguous request branches to X1 before research. |
| R3 — Minimized | The user continues reading. A small pill says “Research running.” It must not cover the selected passage or reopen itself. | Click the pill or invoke the shortcut to restore R2. A prototype control can simulate completion and change the pill to “Finding ready.” |
| R4 — Add context from another page | A different Safari page is open. Existing task sources are retained. “Add current context” opens a preview with “Add to: Test the adoption assumption,” selected text, surrounding passage and source identity. | Confirm adds the snapshot to this task; cancel adds nothing. The destination can be changed explicitly. Merely navigating to another page does not add it. |
| R5 — Short finding | Display a short illustrative result: “Time savings may be insufficient without trust and easy setup.” Label this mock content. Show “Evidence,” “Gaps,” and a follow-up composer. Evidence expands into source rows; use clearly marked source placeholders until real sources exist. | Expand evidence in place. “Research further” requests another bounded pass; a follow-up stays in the same task. A real source link would open its source when implemented. |

## Journey B: coding help while research continues

| Frame | Situation and visible content | Interaction and destination |
|---|---|---|
| H1 — Immediate help | VS Code has selected code and an error. Summon the same sidebar and choose immediate help. Research remains visible as a small status row. Show captured filename, selected code and surrounding lines; diagnostics only appear if actually captured. | Ask “Explain this error and suggest a fix.” Send the inspected context to this help conversation. This does not replace the research task's sources. |
| H2 — Explanation and proposed edit | Plain-language explanation, affected file, exact before/after change and expected effect. State what remains unverified. Provide “Apply this change,” “Copy change” and “Dismiss.” | Only “Apply this change” authorizes the displayed edit. A revised proposal requires fresh approval. Suggested terminal commands have a copy action, not automatic execution. |
| H3 — Applied or manual fallback | Successful branch: “Change applied. Verification still needed,” followed by a suggested check. Fallback branch: explain that automatic application is unavailable and show manual instructions. | Return to the conversation or switch to the ongoing research. If the file changed since preview, show X5 instead of applying the stale proposal. |

## Recovery and coordination frames

| Frame | What the user needs to understand | Proposed controls |
|---|---|---|
| X1 — Clarification | A missing detail would materially change the research, e.g. target country. Clear tasks should not visit this frame. | Answer one focused question, then start. |
| X2 — Context unavailable | The assistant could not read the chosen passage. Do not show fabricated context or quietly capture a different document. | Retry; paste text; attach a supported resource. |
| X3 — Original source changed | Research still uses the previously shared version. Detection is limited to the original tracked source, subject to feasibility. | “Preview update,” followed by explicit “Update research context,” or “Keep earlier version.” |
| X4 — Queue | One research task is running and a newly requested task is waiting. Immediate help remains available. | Inspect queued task; remove it; show which task runs next. Reordering is not required for the first prototype. |
| X5 — File changed | The file no longer matches the approved-edit preview. | Refresh the proposal and review again; copy the suggestion for manual use. |
| X6 — Paused / interrupted | After quit, lost connection or a failed request, show the saved state and distinguish saved findings from unfinished work. Do not claim work continued while the app was closed. | Resume or retry as appropriate. Checkpoint behavior must be validated before implementation promises. |
| X7 — Research limit reached | The first pass reached its configured limit. Show any useful partial finding and what is missing. | Review partial evidence; request a further pass. No unlimited silent continuation. |

## Prototype walkthrough

1. Follow R1 → R2 → R3 → R2. Verify minimizing is optional and returning preserves the task.
2. Follow R2 → R4 → R2 → R5. Verify moving pages adds nothing until the user explicitly confirms context.
3. From R2, open H1 → H2 → H3, then return to research. Verify help and research remain distinct within one sidebar.
4. Try X3 and X5. Verify source changes and stale file edits require review.
5. Try X4 and X6. Verify queueing and saved progress are understandable.

The first review asks: Can the user always tell which task they are viewing, which context it has, what is running, and whether an action will change a file? These are interaction questions. Typography and branding come after these behaviors are clear.

## Handoff instruction

Continue using the learn-build approach: explain the purpose and trade-offs of each consequential design change. Treat the agreed scope above as constraints and the visual defaults as proposals. Build the research journey first, then coding help and recovery states. Do not add Windows, accounts, billing, cloud sync, unrestricted screen monitoring or autonomous editing to this draft. No application implementation or Git commits are authorized by this design brief.
