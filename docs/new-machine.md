# New machine setup

How to recreate my full Claude Code setup: the plugins `augur` routes between, and the settings that go with them. If you only want the spells, the [README install steps](../README.md#install) are enough.

## Companion plugins

`augur` routes between these plugins, so a machine set up like mine has all of them. On a new machine:

```sh
claude plugin marketplace add obra/superpowers-marketplace
claude plugin marketplace add DietrichGebert/ponytail
claude plugin marketplace add quyennguyenvu/grimoire
claude plugin install superpowers@superpowers-marketplace
claude plugin install ponytail@ponytail
claude plugin install gopls-lsp@claude-plugins-official
claude plugin install mattpocock-skills@claude-plugins-official
claude plugin install grimoire@grimoire
```

Then finish the setup:

1. Add the hooks from [Permission hooks](permission-hooks.md).
2. Merge the rules from [Global CLAUDE.md rules](claude-md-rules.md).
3. Add the two settings below: [ponytail scope](#keep-ponytail-out-of-the-non-coding-agents) and [compaction window](#compact-at-1m-tokens).

| Plugin              | Role                                                             | Notes                                                                                                                                                                                                                                                                                                                                                                                                                                                      |
| ------------------- | ---------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `superpowers`       | Process: brainstorming, plans, TDD, debugging, verification      | `augur` blocks `writing-skills` in favor of `skill-creator`.                                                                                                                                                                                                                                                                                                                                                                                               |
| `ponytail`          | Smallest-change mode for every reply                             | Scope it away from `illusionist` with `PONYTAIL_SUBAGENT_MATCHER`.                                                                                                                                                                                                                                                                                                                                                                                         |
| `gopls-lsp`         | Go language server                                               | Needs `gopls` on `PATH`.                                                                                                                                                                                                                                                                                                                                                                                                                                   |
| `mattpocock-skills` | Grilling, domain glossary, codebase design, prototypes, handoffs | `augur` blocks `tdd`, `diagnosing-bugs`, `code-review`, and `research`, and routes `CLAUDE.md` and `AGENTS.md` edits to `writing-for-agents`. Don't run `/implement` or `/implement-spec`: they commit and run tests in parallel subagents, which the commit guard and the Machine resources rule forbid, and `augur` can't stop a command you type. `/setup-matt-pocock-skills` is needed only in repos that use `/to-spec`, `/to-tickets`, or `/triage`. |

`augur` also routes to `anthropic-skills:skill-creator` and `anthropic-skills:deep-research`. No plugin above supplies them: they are synced from the skills enabled on the claude.ai account, so sign in with that account and check that both show up in the skill list.

`augur` routes security reviews to Cloudflare's `security-audit` and blocks the built-in `security-review` in its favor. It is a personal skill, not a plugin: install it from [cloudflare/security-audit-skill](https://github.com/cloudflare/security-audit-skill) into `~/.claude/skills/security-audit`. Its scripts need `node` on `PATH`.

If you skip a plugin, or any of those three skills is missing, delete the matching rows from `hooks/augur.md` so the routing table doesn't point at skills that aren't installed. Without `security-audit`, also delete the `security-review` line from `hooks/augur.sh`, or the built-in stays blocked with nothing to replace it. Without `superpowers`, also delete the plans line from the `case` list in `hooks/litmus.sh`.

## Keep ponytail out of the non-coding agents

If you also run the [ponytail](https://github.com/DietrichGebert/ponytail) plugin, its `SubagentStart` hook injects its "lazy senior developer" ruleset into every subagent by default — including `illusionist`, whose final message is meant to be the deliverable itself. Scope it with ponytail's `PONYTAIL_SUBAGENT_MATCHER` (a case-insensitive regex tested against the agent type) in your **user-global** `~/.claude/settings.json`:

```json
{
  "env": {
    "PONYTAIL_SUBAGENT_MATCHER": "^(?!.*illusionist)"
  }
}
```

Every other agent — `warden` and the built-in coding agents — still receives the ruleset. The setting takes effect from the next session.

## Compact at 1M tokens

By default, Claude Code compacts a session on current 1M-context models near 400K tokens. To use the full window on every model, including ones released later, set this in your **user-global** `~/.claude/settings.json`:

```json
{
  "autoCompactWindow": 1000000
}
```

Long sessions then use more tokens per turn. To give one model a smaller window, run `/autocompact 400k` while using it; the saved per-model value wins over this default. Run `/autocompact` with no value to see the window a session is using.
