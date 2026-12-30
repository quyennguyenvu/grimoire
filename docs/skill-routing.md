# Skill routing reasons

Why each row in the `augur` routing table points where it does. The table itself is in [augur.md](../plugins/grimoire/hooks/augur.md), and the blocked names are in [augur.sh](../plugins/grimoire/hooks/augur.sh). The reasons live here because `augur.md` is injected into every session and subagent, where each extra line costs tokens.

These reasons come from reading the skills, compared on 2026-12-28 with superpowers 6.1.1, mattpocock-skills 1.3.1, and ponytail 5.3.3. The debugging, test-first, and three review rows were also benched on 2026-12-29: each skill ran once, in a fresh subagent, on a small fixture with planted defects, scored against an answer key written beforehand. One run on a small fixture is weak evidence. No blocked skill beat its replacement and most pairs tied on results, so those routes rest on scope, friction, and cost, not on one skill finding more. The other rows were compared by reading only, except the API spec and plan rows, which have no rival skill and were added on 2026-12-30. The security row was added the same day from reading Cloudflare's `security-audit` as installed then and the built-in `security-review` of Claude Code 2.1.358. It has not been benched.

| Task | Use | Instead of | Why | Revisit when |
| --- | --- | --- | --- | --- |
| Debugging | `superpowers:systematic-debugging` | `mattpocock-skills:diagnosing-bugs` (blocked) | Finds the root cause before any fix, stops after three failed fixes, and hands over to the superpowers TDD skill. The closest call here: `diagnosing-bugs` has a stricter reproduction step and its own steps for slowdowns, but on the bench the two tied on a wrong-total bug and on a slowdown. | `diagnosing-bugs` does better on a few real bugs |
| Test-first work | `superpowers:test-driven-development` | `mattpocock-skills:tdd` (blocked) | `tdd` stops to confirm where tests go before writing any, and leaves refactoring to a review skill that is also blocked. Both require seeing each test fail first, and on the bench both passed every hidden case and caught every planted fault, with this one using about a third more tokens. | The strict "delete code written before its test" rule gets in the way |
| Bugs-only review | `code-review` (built-in) | `mattpocock-skills:code-review` (blocked) | Reports only correctness bugs and broken `CLAUDE.md` rules, and can apply fixes or comment on the PR. The other one checks coding standards and the spec, and expects an issue tracker to be set up. With no level given it reuses the last effort level typed; at `xhigh` it was the slowest and costliest reviewer on the bench. | Reviews miss spec gaps even when the request names the spec |
| Full quality review | `ponytail:ponytail-review` | `mattpocock-skills:code-review` (blocked) | Covers correctness, safety, load, missing tests, and excess code in one pass, with a concrete case for every finding. On the bench it found everything the built-in review found, plus the missing test and the unused abstraction, at a third of the cost. | The built-in review also covers tests and excess code |
| Go review | `grimoire:warden` | The general reviewers above | The only one tuned for Go, with `go-runes` preloaded. Read-only. Fastest and cheapest reviewer on the bench, with the most Go-specific findings. | Another reviewer gains the same Go depth |
| Security review or audit | `security-audit` | `security-review` (built-in, blocked) | The built-in only reads the commits ahead of `origin/HEAD`, so it skips uncommitted work, which is most of what gets reviewed here because commits wait for `/grimoire:seal`. It also leaves out denial of service, resource exhaustion, and outdated dependencies on purpose, and it cannot audit a whole codebase. `security-audit` reviews the working tree, follows the repo's threat model file when there is one, checks its own result with a script, and has a full-audit mode. It is much heavier: its `SKILL.md` alone is 40 KB. | The review costs too much on small changes |
| ADR or design RFC | `grimoire:edict` | `mattpocock-skills:domain-modeling` (not blocked) | Built for ADRs and RFCs, with a template and examples. In `domain-modeling` they are a side feature, and its glossary work is still useful. | `edict` goes unused |
| API spec | `grimoire:codex-rest` or `grimoire:codex-grpc` | Writing it without a skill | In a coding task the spec was one step among many, so Claude wrote it in its own layout without loading the skill. | Claude loads the skill without being told |
| Implementation plan | `superpowers:writing-plans` | Writing it without a skill | Missed in the same way, in the same task. | Claude loads the skill without being told |
| Creating or editing a skill | `anthropic-skills:skill-creator` | `superpowers:writing-skills` (blocked) | Both test a skill against a run without it. `skill-creator` scripts those runs and the tuning of the description, where `writing-skills` does them by hand. `writing-skills` also wants a description to say only when to use a skill, which contradicts this repo's rule that a description opens with what the component does, and its checklist ends with a commit and push. | The evaluation runs cost more than they catch |
| Editing `CLAUDE.md` or `AGENTS.md` | `mattpocock-skills:writing-for-agents` | `anthropic-skills:skill-creator` | `skill-creator` only covers skills. `writing-for-agents` covers any document an agent reads. | Claude starts using it for skills, which its description also claims |
| Research across sources | `anthropic-skills:deep-research` | `mattpocock-skills:research` (blocked) | Compares many sources and writes a full report. `research` is a short brief for one background agent. | Small lookups keep getting sent to it, since it is heavy for a single fact |

`superpowers:requesting-code-review` is neither routed nor blocked. `superpowers:subagent-driven-development` calls it after each task to check the change against the plan, and on the bench it found every planted defect. Its template asks for two commit SHAs, so before a commit exists give it a plain `git diff` instead.

`ponytail:ponytail-review` and `ponytail:ponytail-audit` also look for security holes, as one part of a quality pass. Neither is blocked: use them when security is not the only question.

A full `security-audit` run starts 50 or more agents and asks before it does. Keep to its default unit review, which only reads. Its six-phase audit builds and runs the target in several agents at once, which the Machine resources rule forbids.

Every reviewer that was told where the spec lived caught every spec gap, so name the spec in the review request.

## Template check

The API spec and plan rows are only instructions, so [litmus.sh](../plugins/grimoire/hooks/litmus.sh) checks the result. When Claude finishes a turn, it looks for new `.md` files in `docs/api` and `docs/superpowers/plans` of the current repo, and sends Claude back once if one lacks `## Fundamentals` or `## Global Constraints`. It checks headings, not whether the content is right, and it skips files that are already committed.

## Changing a route

1. Edit the row in `augur.md`.
2. If the losing skill should be blocked or unblocked, edit the `case` list in `augur.sh`. Never block a skill that the table recommends.
3. Update the row here, and the companion plugin notes in [New machine setup](new-machine.md#companion-plugins).
4. If you change the API spec or plan row, or rename the heading `litmus` looks for in a template, edit the `case` list in `litmus.sh`.
