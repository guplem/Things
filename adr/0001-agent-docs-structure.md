# AGENTS.md map with Claude-Code-only skills, subagents, and ADRs

## Context

The repo had no agent-facing map. Every AI session rediscovered the same non-obvious facts: codegen must run before the app compiles, several file patterns are generated and must never be hand-edited, and pushing to `main` deploys to production. The only AI-instruction file was `.github/copilot-instructions.md`, which duplicated large parts of `things/README.md` and was read only by GitHub Copilot.

Another repository of the same author established a structure worth copying: a root `AGENTS.md` as the always-loaded map, skills for on-demand procedures, Claude subagents for delegated checks, and living ADRs. That repo serves many AI tools, so it keeps skills in a canonical `.agents/skills/` tree mirrored into a gitignored `.claude/skills/` by sync scripts. This repo is developed with Claude Code only, so that machinery is unnecessary here.

## Decision

- `AGENTS.md` at the repo root is the canonical, always-loaded map. `CLAUDE.md` is a one-line `@AGENTS.md` shim so Claude Code loads it. GitHub Copilot, Cursor, and similar tools read `AGENTS.md` natively, so `.github/copilot-instructions.md` is deleted; its unique content moved into `AGENTS.md` and the `add-feature-module` skill.
- Skills live committed directly at `.claude/skills/<name>/SKILL.md`. No `.agents/skills/` canonical tree, no gitignored mirror, no sync scripts.
- All skills are model-invocable (no `disable-model-invocation` frontmatter). The set is small, so the startup-context cost of their descriptions is low, and no `/invoke` chaining skill is needed.
- Subagents live at `.claude/agents/<name>.md` (`pattern-scout`, `adr-checker`, `validate` (runs the repo's check sequence in CI's order), `docs-checker` (catches documentation drift after a change)).
- ADRs live in this single `adr/` directory, indexed as one-line rows in `AGENTS.md`.
- `.claude/settings.json` holds the permission allow/deny lists and PostToolUse hooks (codegen reminders, generated-file warnings).

**Rejected alternative:** keeping `.github/copilot-instructions.md` next to `AGENTS.md`. Rejected because two instruction files covering the same facts drift apart, and Copilot already reads `AGENTS.md`.

## Consequences

**Positive:**

- One canonical copy of each instruction; the always-on context stays small because procedures load on demand as skills.
- No sync scripts or mirrors to maintain.
- Tools that read `AGENTS.md` natively still work, even though only Claude Code is targeted.

**Trade-offs and follow-up:**

- Skills, subagents, and settings are Claude-Code-only surfaces. If another agent tool (Cursor, Codex) is adopted, move skills to a canonical `.agents/skills/` tree with a gitignored `.claude/skills/` mirror and a sync script, as that repository does.
- If the number of skills grows enough that their always-loaded descriptions bloat startup context, add `disable-model-invocation: true` to the human-invoked ones and introduce an `/invoke` chaining skill.
