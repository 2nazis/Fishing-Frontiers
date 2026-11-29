---
name: project-handoff
description: Resume work across chats and record project changes, tests and next actions.
---

# Project handoff

1. Read the latest root AGENTS.md checkpoint and inspect the relevant files. Use Tools/status.py to recover the last few entries when needed.
2. After completing a unit of work, run Tools/handoff.py with what changed, relevant paths, verification and one actionable next item. Group related edits and checks into one checkpoint.
3. Run Tools/check_project.py. Keep the full history in ProjectLog/HISTORY.md and the most recent checkpoint in AGENTS.md.
