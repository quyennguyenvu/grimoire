# Skill routing (grimoire augur)

Several installed plugins offer skills for the same job. When a task fits more than one, use the skill or agent listed here.

| Task | Use |
| --- | --- |
| Debugging a bug, failing test, or slowdown | `superpowers:systematic-debugging` |
| Test-first feature or bug-fix work | `superpowers:test-driven-development` |
| Bug-hunting review of a diff or PR | `code-review` (built-in) |
| Quick quality review of a change | `ponytail:ponytail-review` |
| Review of Go code in depth | the `grimoire:warden` agent |
| ADR or design RFC | `grimoire:edict` |
| Creating or editing a skill | `anthropic-skills:skill-creator` |
| Researching a topic across sources | `anthropic-skills:deep-research` |

A PreToolUse hook blocks the skills these replace, and its reason names the one to use. A slash command the user types always runs.
