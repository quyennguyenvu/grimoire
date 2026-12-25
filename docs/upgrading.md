# Upgrading from older versions

One-time steps for old installs. For a normal update, see [Update and uninstall](../README.md#update-and-uninstall).

## From `grimoire-core`

The plugin used to be called `grimoire-core`, and every component had a plain name. A renamed plugin does not update in place, so swap it once:

```sh
claude plugin marketplace update grimoire
claude plugin uninstall grimoire-core@grimoire
claude plugin install grimoire@grimoire
```

Then replace `/grimoire-core:commit` with `/grimoire:seal` in your `~/.claude/CLAUDE.md` commit rule and in the commit hook's messages (current copies: [rules](claude-md-rules.md), [hooks](permission-hooks.md)).

| Was                      | Now                |
| ------------------------ | ------------------ |
| `/grimoire-core:commit`  | `/grimoire:seal`   |
| `/grimoire-core:standup` | `/grimoire:recall` |
| `code-reviewer` agent    | `warden`           |
| `presenter` agent        | `illusionist`      |
| `senior-engineer` skill  | removed in 0.5.0   |
| `go-conventions` skill   | `go-runes`         |
| `api-spec-rest` skill    | `codex-rest`       |
| `api-spec-grpc` skill    | `codex-grpc`       |
| `arch-diagram` skill     | `glyph`            |
| `arch-decision` skill    | `edict`            |

## From the symlink setup

Earlier versions of grimoire were installed by symlinking (or copying) `agents/`, `skills/`, and `commands/` into `~/.claude/`. Those copies will **shadow or duplicate** the plugin's components, so remove them after installing the plugin:

```sh
# Inspect what points into this repo first
ls -la ~/.claude/agents ~/.claude/skills ~/.claude/commands

# Remove the old symlinks / stale copies (review each before deleting):
rm ~/.claude/skills                       # symlink to grimoire/skills
rm ~/.claude/agents/agents                # stray symlink to grimoire/agents
rm ~/.claude/agents/code-reviewer.md \
   ~/.claude/agents/finance-modeler.md \
   ~/.claude/agents/researcher.md \
   ~/.claude/agents/writer.md             # stale copies
```

After cleanup, the only source of these components is the installed `grimoire` plugin. Confirm with `/agents` and `/help` that each appears exactly once.
