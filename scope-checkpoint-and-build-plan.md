# Research Companion — scope checkpoint and staged build plan (draft v1)

Written 20 November 2026 by Claude. Companion to `START-HERE-v3.md` (decisions 1–21 are cited by number). **Status: draft for the user's review. Nothing here authorizes coding.** Items marked *proposal* are not decisions; items marked *unverified* have not been checked against an official source.

## 0. How to read this

1. Sections 1–2 restate the problem and the smallest useful version, so you can correct them.
2. Section 3 lists the questions that decide the architecture. Section 4 compares stacks. **You make one choice there.**
3. Section 5 is the staged plan. Stages 0 and 1 do not depend on the stack choice.
4. Section 6 lists what was verified against official sources and what was not.

## 1. Problem, user, success criteria

**Problem.** Today you copy content from Safari or VS Code into a chat window, switch screens, and lose the context of the page you were on.

**User.** You only (decision 17). Personal use first; structure it so it can grow later without building the growth now.

**Success criteria** (*proposal*; each one is something you can observe yourself):

1. With text selected in Safari, one shortcut opens the panel beside the page, the selection is still selected, and the panel shows it.
2. You ask a question and get an answer without leaving the page.
3. With an error in VS Code, the panel shows what it read, explains it, and proposes a concrete change. Nothing is changed until you press Apply.
4. After you start research, the panel shrinks to the bar and you keep working; the bar shows its state truthfully (running, ready, needs an answer, paused, connection lost).
5. Quitting and reopening never loses a task; it offers to resume.
6. The text stays readable at least 4.5:1 over any page behind the panel (already approved, 18 Nov).

## 2. Smallest useful version and the workflow

**Smallest useful version** (*proposal*): Safari only, **Help now only**: shortcut → panel appears without taking focus → shows the selection and its surrounding paragraph → you ask → a short answer appears. No research tasks, no queue, no VS Code yet. This is the thinnest path that proves the product's hardest promise (summon over other work without disturbing it). Research and VS Code are added in later stages, in the order that retires the most risk first.

**Workflow map** (the same for every stage; only the depth changes):

| Step | Content | Where it lives |
|---|---|---|
| Input | Selection + surrounding passage (Safari), error + enclosing function (VS Code), your typed question, optional files | Captured from another app, then held in the companion |
| Processing | Build the request from exactly what the disclosure line promises; send to a cloud AI; for research, run several calls as one task | Companion (task engine), calling a cloud provider |
| Output | Panel (answer, proposed change), bar (status), diff applied in VS Code on approval | Companion UI; VS Code for edits |
| Storage | Tasks, snapshots, history; checkpoints for pause/resume | Local files or a small local database (undecided) |
| External | Cloud AI/search provider (undecided); Safari and VS Code connections | Network; OS permissions |

## 3. The questions that decide the architecture

Answer these before naming tools. Each is paired with what the official documentation says, or does not say.

**Q1. How does the companion read text that lives in another app?** Options: ask macOS accessibility for the selected text; install a small extension inside the other app that reports it; or have you copy it. This is the single most consequential unknown (handoff risk 1).
- *Concept:* an integration surface is the place where two programs agree to talk. *Here:* Safari and VS Code each have one (a Safari web extension; a VS Code extension). *Other project:* a note-taking app that imports from email needs the email app's export or API. *Reusable question:* what is the official, supported door into the other program, and what does it expose?
- *Evidence:* Apple documents `kAXSelectedTextAttribute` as "the currently selected text within this accessibility object", required for accessibility objects that represent editable text; the page excerpt I could read did not say whether web content in Safari exposes it, and does not mention permissions. A Safari web extension can run a script in the page, which could also read the surrounding paragraph (my understanding of the WebExtensions model; the Apple page body would not load, so *unverified*). Check: Apple's Safari web extension and Accessibility API pages, then try it in Stage 1.

**Q2. Can the panel appear without stealing focus from the page?** If it steals focus, the selection can disappear before the panel reads it.
- *Evidence (verified):* Apple documents the non-activating panel style: it "can receive keyboard input without activating the owning app", valid only for `NSPanel` and its subclasses. So a native panel can take typing without making the companion the active app. Electron documents a `panel` window type that floats over full-screen apps and appears on all spaces; I did not find in its docs whether such a window can take typing without activating the app (*unverified*). Tauri's pages I read do not cover this (*unverified*).

**Q3. Does the look need real operating-system blur?** Frosted glass is part of the confirmed style (decision 20).
- *Evidence (verified):* Electron has a macOS-only `vibrancy` window option (values such as sidebar, hud, under-window) and a `transparent` option. Tauri has a separate crate that applies an NSVisualEffectView effect on macOS. So both routes can do it; whether it reads well over a live page is only testable in a real app (Stage 1d).

**Q4. How does the companion trigger on a global shortcut?**
- *Evidence (verified):* Tauri v2 has a global-shortcut plugin, off by default and needing explicit permission in its capability file; the page states nothing about conflicts with shortcuts already claimed by other apps. Electron and native macOS also provide global shortcuts (not fetched; *unverified* here). Shortcut conflicts remain a risk either way (handoff risk 7).

**Q5. In VS Code, how does the companion read a selected error in the terminal?** Screen C1 assumes this works.
- *Evidence (verified, and it changes the design):* a read-only `Terminal.selection` (the terminal's selected text) exists only as a **proposed** API (its declaration lives in a `vscode.proposed.*` file). VS Code's documentation says proposed APIs "should not be used in published extensions" and cannot be published to the Marketplace; they can be used locally with VS Code Insiders, an `enabledApiProposals` entry, and a start-up flag. For a personal tool that is workable but can break when VS Code updates. VS Code's shell integration detects commands and offers "Copy Output" in the UI; the page I read describes no extension API for reading command output. The API reference lists `onDidEndTerminalShellExecution`, but I did not confirm whether it exposes output (*unverified*).
- *Consequence for scope:* C1 as drawn is *possible only with a proposed API or a fallback*. Fallback options: you copy the error first (the companion reads the clipboard), or the companion works from the editor's diagnostics (`languages.getDiagnostics`, confirmed in the API reference) instead of the terminal text. This is a decision for you at Stage 1c, not now.

**Q6. Where do tasks and history live, and who holds the AI key?** Undecided (decisions 13, 14). A local file or small local database is enough for one user; the provider key must not ship inside the app. *Reusable question:* what is the smallest storage that survives a crash for one person?

**Q7. How much do you want to learn and maintain?** This one is a priority, not a fact, and it drives the choice in section 4.

## 4. Stack options and the one choice for you

The stack is the set of languages and frameworks the companion is built from. Three realistic routes:

| | A. Native Mac (Swift, SwiftUI plus the macOS window system) | B. Web interface in a Tauri shell | C. Web interface in Electron |
|---|---|---|---|
| Benefits | The non-activating panel, global shortcut, blur and accessibility are the system's own tools; a Safari web extension needs an Xcode project anyway (*unverified*), so Xcode is involved regardless | The canvas look (HTML/CSS) and Watermelon-style blocks translate directly; a web interface can later move to Windows | Largest set of web desktop examples; vibrancy and panel window type are documented |
| Limits | Look is rebuilt in SwiftUI from the token tables; Windows later means a second app | Rust glue code for system features; whether a non-activating panel is possible is unverified; still needs Xcode for Safari | Heavier app; same panel-focus unknown; still needs Xcode for Safari |
| Learning effort for you | Swift and Xcode concepts, but you read, not write, most of it | Web concepts plus a thin native layer | Web concepts plus a thin native layer |
| Maintenance | One platform, one toolchain, Apple changes track the OS | Two languages to keep working | Two runtimes, frequent updates |
| Cost | Unverified: free tools to build and run locally; paid developer program likely only for distribution | Unverified | Unverified |

**Recommendation (*proposal*): A, native Mac.** Reason: the product's hardest promise, appearing over other apps without disturbing them, rests on system features that the native route owns and the web routes borrow. The Safari connection needs native packaging in every route, so the second language buys less than it first appears. Decision 17 and the deferral of Windows (decision list, "Deferred") mean the main advantage of the web routes is not needed now.

**What would change the recommendation:** if keeping the canvas HTML as real code matters more to you than the panel behavior, or if you expect to need Windows soon, B becomes the better choice. If Stage 1a (below) shows a web route can do the non-activating panel, B's biggest risk disappears.

**Chosen 20 Nov 2026: A.** The options as offered:
- **A.** Fewest surprises with Safari and the panel (recommended).
- **B.** Reuse the web look and keep Windows possible.
- **C.** Not sure yet. Then Stage 1 runs the same tiny test on A and B and the evidence decides.

## 5. Staged build plan (*proposal*)

Order rule: **retire the riskiest unknown first, build visible product second.** Each stage has a learning goal, an outcome you can observe yourself, and a gate where you decide. Stages 1 onward need your explicit authorization; this draft authorizes none.

**Stage 0 — Set up the working environment (no app code).** Learn: how the AI roles, notes files and version history keep work reviewable. Do: command-line setup and shared notes files from handoff section 2d; subagent role files from 2b; copy the ponytail rules into the shared rules file (decision 21); decide on Git version history; export the canvas screens as images (done 20 Nov 2026: `design/screens/`). Observable: a folder where any AI can read START-HERE, DECISIONS and AI-NOTES and you can see each change. Gate: you approve the folder structure.

**Stage 1 — Feasibility spikes (throwaway code, answers only).** Learn: how to test an assumption cheaply before building on it. Each spike is a few dozen lines, discarded afterwards.
- *1a Summon:* a global shortcut opens an empty panel beside Safari while text is selected. Observable: the selection stays highlighted. Retires Q2 and Q4.
- *1b Capture:* show the Safari selection and its surrounding paragraph in the panel. Observable: both appear. Retires Q1; decides accessibility versus a Safari extension.
- *1c VS Code:* an extension reports the editor selection, the file's diagnostics and, with the proposed API or the clipboard fallback, the terminal error. Observable: all three appear. Retires Q5.
- *1d Look:* the frosted panel over three real pages (white, dark, busy). Observable: you judge it; Claude measures text contrast. Retires handoff risk 8.
Gate: you read the results (what worked, what did not, what it costs to continue) and confirm the stack and the capture approach. Both may change the plan below.

**Stage 2 — The real panel, no AI.** Learn: how design tokens become code. Build the panel, bar and mode switch from the confirmed token tables, with fixed sample content. Observable: it matches the canvas screens side by side in dark and light, Frosted and Solid. A design-checker role compares it to the tokens. Verified by you visually and by contrast measurements; uncertain until tried on a real page.

**Stage 3 — Help now, end to end (the smallest useful version).** Learn: what leaves the machine and what the disclosure line must say. Build: capture → request → cloud AI → answer in the C2 layout; key storage; the disclosure line listing exactly what was sent. Observable: select text in Safari, ask, read an answer, with nothing else sent. Decision needed here: provider and monthly budget (decision 13).

**Stage 4 — Coding help in VS Code (C1–C6).** Learn: why an edit needs a preview, an undo and a stale check. Build: the VS Code extension and the connection to the app; proposal as a diff; Apply only on your press; "Applied, not verified"; manual fallback; stale-file check. Observable: you apply a real change to a throwaway file and undo it. Ponytail rules govern the proposals (decision 21).

**Stage 5 — Research tasks and the bar.** Learn: what a task engine is and why state must be saved. Build: one running task, a queue, checkpoints, the bar's states, quit/reopen and resume. Observable: start a task, quit the app mid-way, reopen, resume. Uncertain: checkpoint granularity and sleep behavior (handoff risk 5).

**Stage 6 — Recovery states and polish.** Build X1, X2, X6a, X6b, X7 behavior and the remaining open choices (attachment formats, limits, notifications). Observable: you trigger each state on purpose and the screen matches the canvas.

**Reporting after every stage:** what was built, what was verified (and how), what remains uncertain (handoff section 1).

## 6. What was verified, and what was not (20 Nov 2026)

| Claim | Status | Source |
|---|---|---|
| Native panel can accept typing without activating the app (non-activating `NSPanel`) | Verified | https://developer.apple.com/documentation/appkit/nsnonactivatingpanelmask |
| `Terminal.selection` exists only as a proposed API; proposed APIs cannot be published; local use needs Insiders, `enabledApiProposals` and a flag | Verified (the declaration sits in a `vscode.proposed.*` file; the page text did not label it proposed, so the "proposed" reading is from the file name and VS Code's convention) | https://raw.githubusercontent.com/microsoft/vscode/main/src/vscode-dts/vscode.proposed.terminalSelection.d.ts and https://code.visualstudio.com/api/advanced-topics/using-proposed-api |
| VS Code shell integration detects commands; no extension API for reading command output on the page read | Verified for the page; the API reference lists `onDidEndTerminalShellExecution` and `languages.getDiagnostics` (output reading unconfirmed) | https://code.visualstudio.com/docs/terminal/shell-integration and https://code.visualstudio.com/API/references/vscode-api |
| Electron: macOS `vibrancy`, `transparent`, `alwaysOnTop`, `panel` type | Verified | https://www.electronjs.org/docs/latest/api/structures/base-window-options |
| Tauri v2 global shortcut plugin; permissions off by default | Verified | https://v2.tauri.app/plugin/global-shortcut/ |
| Tauri macOS blur via a vibrancy crate | Verified | https://github.com/tauri-apps/tauri-plugin-vibrancy |
| `kAXSelectedTextAttribute` is the selected text of an accessibility object | Verified for the definition only; Safari web content and permissions not covered | https://developer.apple.com/documentation/applicationservices/kaxselectedtextattribute |
| Safari web extension can read the page selection and surrounding text; must be packaged in a Mac app | **Unverified** (Apple page body did not load; from general knowledge) | https://developer.apple.com/documentation/safariservices/safari-web-extensions |
| Costs (Claude Code plan, AI usage, Apple developer program) | **Unverified** | Check the vendors' current pricing pages before Stage 0 |
| Electron or Tauri can show a non-activating panel | **Unverified** | Test in Stage 1a if option B or C stays open |
| Everything on the canvas | **Not rendered by Claude** | The user has seen it (spacing and corners confirmed fine 20 Nov); exported images in `design/screens/` |

## 7. Decisions needed from the user

1. ~~The stack priority in section 4.~~ **Answered 20 Nov 2026: A, native Mac** (handoff decision 22).
2. ~~First target.~~ **Answered 20 Nov 2026: Safari first**, the smallest useful version in section 2 (handoff decision 23). Stage 1c (VS Code) moves after the Safari spikes.
3. Next: permission to start Stage 0 (environment setup, no app code). Permission for Stage 1 is a separate decision after that.
