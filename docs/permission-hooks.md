# Permission hooks for seal and recall

`recall` prints its log the moment you invoke it; `seal` drafts a message and, once you confirm, commits it. In both cases the underlying `git` / `find` / `date` work would normally raise a Claude Code tool-permission prompt. Two `PreToolUse` hooks auto-approve exactly those commands so the flow isn't interrupted — and the commit hook doubles as a guard that **denies** any `git commit` that doesn't carry `seal`'s marker file, plus every history-rewriting `git commit --amend`.

These hooks live in your **user-global** `~/.claude/settings.json` — _not_ in the plugin. A marketplace plugin shouldn't silently alter your permission system, so they are opt-in and per-machine. Without them the commands still work; Claude just prompts before each git command (and before the commit itself).

## Add the hooks

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "cmd=$(jq -r '.tool_input.command // \"\"'); if echo \"$cmd\" | grep -qE '\\bgit([[:space:]]+-[^[:space:]]+([[:space:]]+[^-[:space:]][^[:space:]]*)?)*[[:space:]]+commit($|[^-a-zA-Z0-9_])'; then if echo \"$cmd\" | grep -qE -- '(^|[^-a-zA-Z0-9_])--amend([^a-zA-Z0-9_]|$)'; then echo '{\"hookSpecificOutput\":{\"hookEventName\":\"PreToolUse\",\"permissionDecision\":\"deny\",\"permissionDecisionReason\":\"Blocked: git commit --amend rewrites history and is never auto-approved. If you truly need to amend, do it manually in your own terminal.\"}}'; elif echo \"$cmd\" | grep -qF 'GRIMOIRE_COMMIT_MSG'; then echo '{\"hookSpecificOutput\":{\"hookEventName\":\"PreToolUse\",\"permissionDecision\":\"allow\",\"permissionDecisionReason\":\"Commit via /grimoire:seal (already confirmed in chat).\"}}'; else echo '{\"hookSpecificOutput\":{\"hookEventName\":\"PreToolUse\",\"permissionDecision\":\"deny\",\"permissionDecisionReason\":\"Blocked: commits must go through the /grimoire:seal command (it references GRIMOIRE_COMMIT_MSG). Do not commit any other way; if a commit is genuinely needed, tell the user to run /grimoire:seal or commit manually in their own terminal.\"}}'; fi; fi"
          },
          {
            "type": "command",
            "command": "cmd=$(jq -r '.tool_input.command // \"\"'); if echo \"$cmd\" | head -n1 | grep -qE '^[[:space:]]*# GRIMOIRE_STANDUP'; then echo '{\"hookSpecificOutput\":{\"hookEventName\":\"PreToolUse\",\"permissionDecision\":\"allow\",\"permissionDecisionReason\":\"Read-only standup scan via /grimoire:recall.\"}}'; fi"
          }
        ]
      }
    ]
  }
}
```

If you already have a `PreToolUse` block matching `Bash`, **merge** these two entries into its `hooks` array rather than replacing it. After saving, open `/hooks` once (or restart Claude Code) so the config reloads.

## What each hook decides

- **Commit hook** — auto-approves a `git commit` only when it references the `GRIMOIRE_COMMIT_MSG` file that `seal` writes **and** is not a `--amend`. Every other `git commit` — a bare `git commit -m`, an auto-commit from another tool or workflow, or any `git commit --amend` (history rewrite) — is **denied**. (Prefer a prompt over a hard block? Change a branch's `permissionDecision` from `deny` to `ask`.)
- **Standup hook** — auto-approves a Bash command only when its **first line** is the `# GRIMOIRE_STANDUP` marker that `recall` puts on its read-only scans.

## Security: the markers are forgeable

> [!WARNING]
> **Treat these hooks as a convenience you opt into, not a security boundary.** They approve commands by a marker string, and the marker is forgeable — crucially, forgeable **by Claude itself**.
>
> - The commit hook trusts the presence of the `GRIMOIRE_COMMIT_MSG` file as proof that you confirmed, but nothing stops an autonomous workflow (a plan executor, a "commit per task" loop, or a reused leftover file) from writing that file and committing without ever asking you. The hook cannot tell a confirmed `/grimoire:seal` from a forged one.
> - If you rely on reviewing every commit, the real control is the behavioral rule in your `CLAUDE.md` (see [Global CLAUDE.md rules](claude-md-rules.md)). The hook is only a backstop that blocks stray commits and all `--amend` history rewrites.
> - The standup hook only matches the `# GRIMOIRE_STANDUP` comment the command emits on a read-only scan.
> - Manual commits in your own terminal are unaffected — hooks fire only on Claude's tool calls.
