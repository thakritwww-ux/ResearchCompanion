@AGENTS.md

## Claude Code only

- The main session is the Builder: it does the work and explains choices. Use the fast tier for routine work and the strongest tier when stuck.
- Subagents in `.claude/agents/`: `planner`, `design-checker`, `reviewer`. Each has its own small context and model tier. Milestone reviews are done by Codex by default (decision 29); use the `reviewer` subagent only when the user asks.
- On the Pro plan the main session defaults to Opus; switch to Sonnet (`/model sonnet`) for routine building to save the plan's limits.
- At the end of every session, append one entry to `AI-NOTES.md` using the template at its top.
