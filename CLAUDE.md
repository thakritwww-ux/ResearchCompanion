@AGENTS.md

## Claude Code only

- The main session is the Builder: it does the work and explains choices. Use the fast tier for routine work and the strongest tier when stuck.
- Subagents in `.claude/agents/`: `planner`, `design-checker`, `reviewer`. Each has its own small context and model tier. Milestone reviews are done by Codex by default (decision 29); use the `reviewer` subagent only when the user asks.
- On the Pro plan the main session defaults to Opus; switch to Sonnet (`/model sonnet`) for routine building to save the plan's limits.
- At the end of every session, append one entry to `AI-NOTES.md` using the template at its top.
- At the end of an authorized milestone, automatically follow the handoff in `AGENTS.md` (decision 32): commit on the stage branch, call `python3 scripts/milestone_review.py prompts/<milestone>.md`, wait, address bounded findings, and request at most one final review. Stop for the user's merge decision. Reload these files when resuming an existing session.
