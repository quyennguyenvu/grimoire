# Skill routing (grimoire augur)

Several installed plugins offer skills for the same job. When a task fits more than one, use the skill or agent listed here. Load it before starting the task, even when the task is one step of a larger one.

| Task | Use |
| --- | --- |
| Debugging a bug, failing test, or slowdown | `superpowers:systematic-debugging` |
| Test-first feature or bug-fix work | `superpowers:test-driven-development` |
| Bugs-only review of a diff or PR, to apply fixes or post PR comments | `code-review` (built-in) |
| Full quality review of a change: bugs, safety, load, tests, excess code | `ponytail:ponytail-review` |
| Review of Go code in depth | the `grimoire:warden` agent |
| Security review of a change, or a security audit of a whole codebase | `security-audit` |
| ADR or design RFC | `grimoire:edict` |
| Writing or updating a REST or gRPC API spec | `grimoire:codex-rest` or `grimoire:codex-grpc` |
| Writing an implementation plan | `superpowers:writing-plans` |
| Creating or editing a skill | `anthropic-skills:skill-creator` |
| Editing `CLAUDE.md` or `AGENTS.md` | `mattpocock-skills:writing-for-agents` |
| Researching a topic across sources | `anthropic-skills:deep-research` |

A PreToolUse hook blocks the skills these replace, and its reason names the one to use. A slash command the user types always runs.
