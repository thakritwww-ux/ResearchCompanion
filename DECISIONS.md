# Decisions

Append-only. Newest at the bottom. A changed decision is a new entry that names the one it replaces. Only the user confirms decisions.

Decisions 1–18 were confirmed by 17 Nov 2026 (carried in the v1 and v2 handoffs in `archive/`). Decision 3 was revised by the user on 17 Nov 2026. Reasons were not recorded for 1–18 unless stated.

## Numbered decisions (copied from `archive/START-HERE-v3.md`, section 2)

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
   Reason: predictability matters more than saving one click for a single private user with an undecided budget (handoff section 5).
20. (20 Nov 2026) Style defaults: Graphite accent, Compact density, Round corners, Dark theme, Frosted surface. The user answered "yes" to Claude's question whether these were right. Indigo/Teal, Roomy, Soft/Sharp, Light/System and Solid remain available as Tweaks.
21. (20 Nov 2026) The ponytail rules (smallest complete change that fully solves the task, reuse what exists, no unrequested extras, say what was skipped or unchecked) apply to the Builder role and to the companion's own coding-help proposals (C3). The user said yes to recording this. The rules themselves are in the ponytail skill; copy its text into the build prompts rather than assuming the skill travels into the app.
22. (20 Nov 2026) Stack: **native Mac** (option A in the build plan: Swift, SwiftUI and the macOS window system; Xcode). The web routes (Tauri, Electron) are not pursued.
   Reason: appearing over other apps without disturbing them rests on system features the native route owns; Safari needs native packaging in every route; Windows is deferred (build plan section 4).
23. (20 Nov 2026) First target: **Safari**, the smallest useful version in the build plan (Safari only, Help now only). VS Code coding help comes later (Stage 4).
   Reason: the thinnest path that proves the hardest promise, summoning over other work without disturbing it (build plan section 2).

## Other confirmed choices (unnumbered in the handoffs)

- 17 Nov 2026: The Claude Design canvas is the main visual sandbox (not Figma). The design phase ends in a build-spec pack: screen images, behaviour rules, token values, staged build prompts.
- 17 Nov 2026: Dark mode and light mode are both wanted.
- 18 Nov 2026: Motion and transparency: float-in/out about 0.2 s fade + slide, fade only with Reduce Motion; translucent backgrounds keep text at least 4.5:1; solid with Reduce Transparency.
- 18 Nov 2026: Watermelon UI is a style reference only, not a dependency.

## Added 20 Nov 2026 (Stage 0)

24. (20 Nov 2026) Shared notes structure adopted: `AGENTS.md` (shared rules), `CLAUDE.md` (imports AGENTS.md), `START-HERE.md`, `DECISIONS.md`, `AI-NOTES.md`, subagent roles in `.claude/agents/`. Earlier handoffs and the 16 Nov zip moved to `archive/`.
25. (20 Nov 2026) Git version history: the user runs `git init` and the first commit at the end of Stage 0, with Claude explaining each command. AIs do not commit.
   Reason: before the first commit nothing can be restored; the first commit gives a clean starting point before Stage 1 edits begin.

## Added 20 Nov 2026 (research output and method)

26. (20 Nov 2026) Replaces 11. Research output is a short answer on top with an expandable synthesis underneath: every claim tied to its sources, conflicts between sources shown, and the AI's own inferences labelled as inferences.
   Reason: the user's work (idea generation, data analysis, case competitions) needs ideas combined across sources, not only short summaries.
27. (20 Nov 2026) New; 12 stays unchanged. "Directions" is an optional research method, not the default: started by asking for it in the question, or with an "Other directions" action on a finding. It offers 2–3 distinct directions, each with its sources; the user picks one and deeper research follows that direction. Without a request, the normal method runs (brief-aimed research, one synthesis, bounded pass plus "Research further").
   Reason: deep research in the wrong direction is costly; letting the user steer at the cheapest point helps, but a required choice would slow every simple task.
28. (20 Nov 2026) New. Each research task has a brief (the user's goal and the output being produced) that aims the research. Reusing briefs across tasks and other ways of supplying context are deferred.
   Reason: research that does not know the task produces generic results; this is the first step toward less manual contextualization.
   Open (decide at Stage 5): whether a user can write or combine directions; what happens if no direction is picked (proposal: it waits); whether a research plan is shown.

## Added 20 Nov 2026 (tool split)

29. (20 Nov 2026) Work is split by role across two tools: Claude Code (Claude Pro) builds; Codex (ChatGPT Plus) does milestone reviews, following the checklist in `AGENTS.md`. Claude's `reviewer` subagent is used only when the user asks.
   Reason: two separate usage budgets, and a reviewer from a different AI is less likely to share the builder's blind spots.

## Added 20 Nov 2026 (build autonomy)

30. (20 Nov 2026) Replaces 25 in part. Build autonomy, option B: once the user authorizes a stage, the Builder runs all its steps without per-step approval, using helper agents sparingly, and stops only for a macOS permission, a test that needs the user, or a choice that changes scope or a decision (other questions are batched). It may commit only on a stage branch (`stage-N`); only the user merges into `main`; AIs never push, merge, reset or rebase. Each stage ends with a plain-language teaching summary. The user keeps `git init`-style setup and all merges.
   Reason: the user wants agents to run on their own during the build and be asked only on scope; the branch keeps the user's final say, and the summary keeps the learning.

## Added 21 Nov 2026 (Stage 1 result)

31. (21 Nov 2026) Safari capture approach: **macOS Accessibility** (option A), not a Safari web extension. The user answered "id go with a" after the Stage 1 report.
   Reason: it already worked in the 1b test (exact selection and its paragraph), needs only one macOS permission, and adds no Xcode extension project.
   Known limits, accepted for now: relies on WebKit attributes Apple does not document; the paragraph lookup needs the selection start on screen; a selection across paragraphs returns only the first paragraph's text; the edge cases were not tested by the user. Revisit (switch to a Safari extension, a new decision that names this one) if these limits bite in daily use or a Safari update breaks the lookup.

## Added 21 Nov 2026 (automatic review handoff)

32. (21 Nov 2026) Extends 29–30. The user approved an automatic milestone handoff: Claude Code finishes and tests an authorized milestone, commits on the stage branch, pauses editing and calls Codex directly through the CLI. Codex reviews committed work against the shared checklist; the wrapper appends its findings to `AI-NOTES.md`. Claude may fix findings within the approved scope and request one final review (maximum two rounds per milestone). Scope or decision changes, permissions, user-only tests and failures stop for the user. The pipeline ends with a teaching summary and the user's merge decision; no automatic merge, push or next stage.
   Reason: avoid manually carrying each review between tools while keeping the independent reviewer, bounded usage and the user's control. Approval was given directly in the Codex chat ("yep" to setting up this sequence), not inferred from another AI's note.

## Added 22 Nov 2026 (capture reliability)

33. (22 Nov 2026) Context capture must work reliably without the user's help, shown by an automatic check against a fixed test page with known expected results; the check can be re-run after Safari or macOS updates. First-time OS permissions remain manual. Revisit decision 31 only if this check cannot be passed with Accessibility.
   Reason: capture is the input to every answer; a silent failure after a Safari update would corrupt everything built on it, and a test with known answers makes that failure visible. Limits stated up front: the check covers a fixed local page, not every website; driving Safari automatically needs the "Allow JavaScript from Apple Events" setting, for the test only. The user answered "yes, record it as decision 33" to the draft wording above.

## Added 22 Nov 2026 (Stage 1d result)

34. (22 Nov 2026) The frosted panel keeps the 90% tint from the style spec; the panel colour is unchanged. The user answered "keep 190%" to the options (read as 90%, since a tint cannot exceed 100%; stated in the reply and not contradicted). Measured in Stage 1d: 30 of 30 contrast cases pass at 90% (tightest 5.38:1, muted text on a white page); 85% also passes (4.72:1), 80% fails (4.08:1).
   Reason: the visible gain from 85% was small on the pages tried and its margin over 4.5:1 is thinner. The 4.5:1 rule (18 Nov) stays.

## Added 22 Nov 2026 (surface: solid panel, translucent bar)

35. (22 Nov 2026) The panel surface is **solid** (dark #17181B, light #FFFFFF, as in the canvas design), with no transparency or blur. The **hotbar stays a translucent pill**, as in the user's reference image (18 Nov, the dark pill pasted on the `Hotbar` board). Replaces the Frosted default in decision 20 for the panel only, and narrows decision 34: the 90% tint now applies to the hotbar. The 4.5:1 text-contrast rule (18 Nov) still applies to the hotbar.
   Reason: Stage 1d showed that frosting at the required contrast is barely visible, and the approved canvas screens already read as a solid dark panel; the small pill is where the translucent look matters to the user. The user answered "translucent pill as referenced" to the question whether the hotbar also goes solid, after the draft of this decision (solid panel) was put to them; read as yes to both parts.
   Not decided: the hotbar's exact tint (90% is what 1d measured, 30 of 30 cases pass; 85% also passes); the hotbar's light-theme surface. Untested: the pill shape and the hotbar's 13/500 and 12 px text over real pages (the 1d sample text used the same colours at 12 and 13 px regular).

## Added 22 Nov 2026 (Stage 1e result)

36. (22 Nov 2026) Updates the known limits in decision 31; Accessibility stays the Safari capture approach. On the fixed test page in Safari 26.6, the Stage 1e check (`cd spikes/1e-fullpage && swift run fullpage --check`) passed all 7 cases in three identical runs. **No longer limits:** the selection no longer has to be on screen; a selection across paragraphs returns every paragraph; capture works with focus in the address bar; the whole page text is available. **Remaining limits:** capture depends on undocumented WebKit text-marker names and on two private macOS functions (`AXTextMarkerRangeCopyStartMarker` and `AXTextMarkerRangeCopyEndMarker`), so a Safari or macOS update can break it; only a fixed static page was tested (not iframes, single-page apps, PDF view, Reader mode, lazy-loaded content, input fields, other Safari versions or window sizes). **Revisit rule:** switch to a Safari extension (a new decision that names 31 and 36) if the check fails after a Safari or macOS update, or if real pages fail in daily use; run the check after every such update (decision 33).
   Reason: the user said "update the limits" after the Stage 1e report, which recommended keeping Accessibility. Evidence: `AI-NOTES.md` Stage 1e entries; the Codex review (two rounds) found no result that contradicts it.

## Added 23 Nov 2026 (Stage 3 provider)

37. (23 Nov 2026) Narrows decision 13: the cloud AI provider for Help now is the **Anthropic API** (a separate developer account billed by usage; a Claude Pro subscription does not cover it). The monthly budget is **not decided yet**: the user chose to decide it after the stand-in works. Stage 3 is therefore split: **3a** builds the whole Help now flow with a fixed stand-in answer (nothing leaves the machine, nothing is bought); **3b** adds the real call, key storage and spend cap, and starts only when the user has created the account and set a budget. Still undecided from 13: billing details, retention, the model, where the key lives (proposal: macOS Keychain).
   Reason: the real call is the first time the user's text leaves the machine and the first purchase; splitting lets the pipeline, disclosure line and answer layout be tested for free. The user answered "Anthropic API (Recommended)" and "Decide after the stand-in works" to Claude's two questions on 23 Nov 2026.

## Added 23 Nov 2026 (live reading)

38. (23 Nov 2026) The companion reads Safari **whenever it is open**, not only at the moment of summon. While the panel is visible and the user has not pressed Ask, it re-reads Safari's selection about twice a second and updates the passage (the typed question and the expanded/collapsed chip stay). Pressing Ask **freezes** what was read: what the user saw is exactly what is sent, and a new selection does not change the answer view. A failed read keeps what is shown. **Nothing is read while the panel is hidden**, and only Safari's front window is read (consistent with decision 5: no monitoring of every open window). Reading the whole page (proved possible in 1e) is **not** included; it would need its own disclosure wording and a separate decision.
   Reason: the user said the companion should read "whenever the companion is activated", not only before it is opened. The user chose "Follow while open, freeze on Ask (Recommended)" from four options on 23 Nov 2026.

## Added 23 Nov 2026 (reviewer model)

39. (23 Nov 2026) The Codex milestone reviewer (decision 29, wrapper from decision 32) is pinned to model **gpt-6-astra** at **medium** reasoning effort, set in `scripts/milestone_review.py` (`REVIEW_MODEL`, `REVIEW_EFFORT`) instead of inheriting `~/.codex/config.toml`. Before this, reviews 1–3a ran on `gpt-6-sol` at medium (read from the run header). Unchanged: read-only sandbox, two rounds per milestone prompt, the Builder owns the fix loop, Opus stays the model of the optional `reviewer` subagent.
   Reason: the user asked on 23 Nov 2026 to "raise the codex reasoning effort to astra 6 medium effort"; read as the model `gpt-6-astra` (present in the local Codex model list) at medium effort. It is not known whether astra is stronger than sol; the setting is the user's choice, not a measured improvement.

## Added 23 Nov 2026 (polish pass)

40. (23 Nov 2026) Polish pass on the panel after the `unslop` review (Stage 2b, prompt `prompts/stage-2b-polish.md`). Adds to the style spec, all derived from existing tokens: hover, pressed and keyboard-focus states for clickable controls (icon buttons and chips: soft fill on hover, hairline fill on pressed; quiet button: ink text on hover, hairline pill on pressed; primary button: accent fill at 88% on hover and 76% pressed, 40% when disabled; a 2 pt focus ring in the link colour, kept visible under hover); the source row (page title and app) stays in the waiting and answered views; a small outbound arrow leads the "Sent to cloud AI" line; chevrons and × are 12 pt. Resolves the line-pitch conflict between spec and canvas image in favour of the spec: 13/20 for the "Surrounding text" paragraphs (the canvas image showed 18). Not adopted: swapping the globe icon; the skill's 4 px grid, new neutral ramp, accent or font (they conflict with decisions 20 and 35 and the style spec).
   Reason: the user answered "i agree with all the suggestions actually" to six proposed items; read as my recommendations (items 1, 2, 3, 5 accepted, item 4 at the spec's 20 pt, item 6 skipped). Not part of this decision and still open: the 10 pt corner radius of the passage box (my change after the user's note on 23 Nov; the user has not confirmed the value), the hotbar tint and light surface (decision 35).

## Added 23 Nov 2026 (the hotbar can move)

41. (23 Nov 2026) The hotbar (the research status bar) **can be moved by the user**: they can drag it to another place on the screen. This confirms and sharpens the word "movable" in decision 3. It is a requirement for Stage 5, when the real bar is built; today the bar exists only as a design screen (the drag grip is drawn, nothing is wired).
   Reason: the user asked on 23 Nov 2026, "can we add that the hotbar can move", while discussing whether the bar can be resized, minimized or sent away.
   Proposals, NOT confirmed (the user has not decided these): where the drag starts (the grip only, or anywhere on the bar except its buttons); free placement versus snapping to screen edges and corners (the canvas shows top right and top left as positions); remembering the last position between launches; keeping the bar fully on screen; resizing the bar or the panel (still undecided, see START-HERE "panel width/resizing"); and the rule that while a research task exists the bar can be moved or collapsed but never hidden (it goes away only when the task finishes or is cancelled). Today's live Help now panel: the "—" and Escape hide the panel completely; that has not changed.

42. (23 Nov 2026) Details of moving the hotbar, completing decision 41. The user chose all three recommended options: (a) the bar can be dragged from **anywhere on it except its buttons** (the chevron and other buttons still click normally; the six-dot grip stays as a visual cue); (b) it moves **freely and stays fully on screen** (it drops where released but can never be dragged partly off the screen); (c) it **remembers where the user left it** and appears there the next time a research task starts (the position is saved in a small local file; nothing leaves the Mac).
   Reason: the user answered these three questions on 23 Nov 2026 ("Anywhere except its buttons", "Free, stays on screen", "Yes, until you move it again"), after asking to add that the hotbar can move. Still open (not decided): resizing the bar or the panel; the rule that while a research task exists the bar can be moved or collapsed but never hidden; the default starting position (the canvas shows top right). To be built in Stage 5; nothing is built today.

## Added 23 Nov 2026 (model picker)

43. (23 Nov 2026) Help now gets a **model picker**: a quiet chip under the question field opens a flat list grouped by provider (Claude: Opus 5.5, Sonnet 5.5, Haiku 5.5; "This Mac": the stand-in), with a checkmark on the current one. Deliberately minimal compared with the user's reference image: no search, toggles (Auto, Multiple Models), submenu, "ask for a model" row or provider logos. Only a model that can work is choosable: a hosted model needs a saved key, otherwise it shows greyed as "No key". The choice is remembered between launches (a local setting) and falls back to the stand-in. The disclosure line names the real destination: "Sent to Anthropic: ..." or "Not sent anywhere: ..." (replacing the canvas's generic "Sent to cloud AI" for Help now; the Research screens keep the canvas wording for now). **First version: Claude and the stand-in only**; ChatGPT and Gemini entries come later, each with its own account and key. Narrows decision 37 (Anthropic as provider): more providers are wanted later; it does not replace it.
   Reason: the user asked for "an option to choose the model and which LLM ... like a drop down list", shared a reference, asked for "more minimal like the one in antigravity", and answered "Claude + stand-in first (Recommended)" and "Yes, picker UI with the stand-in (Recommended)" on 23 Nov 2026. The Antigravity picker itself was not seen (no screenshot received).
   Still open: the monthly spend cap (the user asked whether there are free options; the search found no dependable free tier for the hosted providers; $5 is only a proposal); which Claude model is the default once a key exists; the real Claude call, key storage and the spend counter (rest of 3b); ChatGPT and Gemini model lists (to be read from official references).

44. (23 Nov 2026) The model picker list is restyled to the user's second reference ("somewhat like this"): one quiet "Select model" heading and a flat list with no provider group headings; the provider is part of each name (Claude Opus 5.5, Claude Sonnet 5.5, Claude Haiku 5.5, Stand-in (no AI)). Replaces only the "grouped by provider" wording of decision 43; every other part of 43 stands. Left out on purpose: a "Default / Recommended" row (nothing can auto-pick yet), the effort level beside the chip name (no effort control exists yet; optional later) and a floating menu (the list opens in place inside the panel). Commit c7b13b6 on `stage-3b-picker`; not reviewed by Codex (both rounds were used). The user said they will sort out the API key and account themselves later.

45. (15 Dec 2026) **Minimize and close are two separate actions.** Minimize shrinks the panel to the hotbar: the task keeps running and the hotbar can be moved freely (decisions 41 and 42 apply to the minimized hotbar). Close removes the panel and the hotbar completely and **stops the task**. Built with the hotbar in Stage 5 unless the user pulls it forward. Still open: whether close asks for confirmation while a task is running (proposal only).
   Reason: the user said on 15 Dec 2026 that moving freely applies "only for minimizing" and "if close it stops completely".

46. (15 Dec 2026) Completes decision 45: **close asks "Stop this task?" first when a task is running** (Stop / Keep running); with nothing running it closes straight away.
   Reason: the user agreed on 15 Dec 2026 ("id add it like you suggested") so one mis-click cannot lose a running task.

47. (15 Dec 2026) **Requirement: the companion can read everything shown in Safari**, including pages that draw text on a canvas (for example Google Docs), not only ordinary web text. Where Accessibility cannot see the text, a fallback is needed (copying the selection, or on-device screen text recognition; to be chosen after a test). **Wanted next: other browsers** (Chrome, Opera and similar). Widens decision 31 and the Safari-first scope; how it is built and when needs a test stage and the user's separate yes.
   Reason: the user said on 15 Dec 2026 "i want you to be able to read everything on screen if that is displayed on safari" and asked to extend it to Chrome, Opera and similar browsers, after Google Docs could not be read.

## Added 16 Dec 2026 (ponytail check before merging)

48. (16 Dec 2026) **The ponytail skill is called every time code is about to be reviewed or merged.** In this project the AI never opens pull requests or merges (decision 30), so the trigger points are: (a) at the end of each stage, before the Codex review (`scripts/milestone_review.py`), the Builder runs the ponytail skill over the whole stage diff (`git diff main...HEAD`), fixes what it finds within the stage's scope and commits on the stage branch; (b) when the user says they are about to merge a stage, the Builder runs it again on the same diff and reports the result before the user merges. If pull requests are used later, the same check runs before each one is opened. This adds an explicit check on top of decision 21, which already applies the ponytail rules while writing code.
   Reason: the user said on 16 Dec 2026 "from my understanding of ponytail we should call everytime were engaging in pr or merge code".
