@AGENTS.md

## Claude Code only

- The main session is the Builder: it does the work and explains choices. Use the fast tier for routine work and the strongest tier when stuck.
- Subagents in `.claude/agents/`: `planner`, `design-checker`, `reviewer`. Each has its own small context and model tier. Reviews happen only at milestones, at most two rounds; the user decides.
- At the end of every session, append one entry to `AI-NOTES.md` using the template at its top.
