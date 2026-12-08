---
description: Stage changes and create a commit with a Conventional Commits message
argument-hint: "[optional extra context or instructions]"
allowed-tools: Bash(git add:*), Bash(git status:*), Bash(git diff:*), Bash(git commit:*), Bash(git log:*)
---

# Commit

## Context

- Status: !`git status --short || true`
- Staged diff: !`git diff --staged 2>/dev/null || true`
- Unstaged diff: !`git diff 2>/dev/null || true`
- Recent messages (for style): !`git log --oneline -10 --ignore-missing HEAD || true`

## Task

Write a commit for the changes above following Conventional Commits (`type(scope): subject`, imperative, subject under 72 chars). Keep the message straightforward and precise — plain wording, no filler or hedging.

- If Status reads `not a git repository`, the shell is outside the repo, and `cd` can't fix it: Claude Code keeps a `cd` only inside the session's working folders. Take the repo whose files this conversation changed (ask me if that's unclear), then run every git command in this task as `git -C <repo> ...`: re-run the four Context commands that way, and use it for `git add` and `git commit` too.
- Infer `type` (feat/fix/refactor/chore/test/docs) and `scope` from the diff. The scope is required: always write `type(scope):`, even when the recent messages omit it. Reuse a scope from the recent messages when one fits; otherwise name the area the diff touches most, or the project name for a repo-wide change.
- Base the message strictly on the diffs shown above. Describe the change itself — don't research or explain what a changed dependency/library does internally, and don't speculate beyond the diff. Keep it concise to save tokens.
- If nothing is staged, stage the relevant files first; don't stage unrelated noise.
- Body: keep it short, and omit it when the subject says enough. Otherwise give only the _why_ the diff can't show, in at most three lines (about 40 words). For a commit that bundles several changes, use one terse bullet per change instead, five at most. Never restate the diff, describe what each function now does, list files, or retell the debugging.
- Quoting: wrap code identifiers, file paths, flags, commands, and literal values in backticks (e.g. `--force`, `git commit`, `config.json`). In prose, use straight ASCII quotes only — double `"` for quoted phrases, single `'` for contractions and possessives. Never use smart/curly quotes or other non-ASCII typography; the message must stay plain ASCII.
- Never add a `Co-Authored-By` trailer or any AI co-author attribution (Claude, Anthropic, or any other AI) to the commit message.
- Present the final message as a single fenced code block containing the complete commit message (subject, blank line, then body) and nothing else — no commentary inside the block — so I can copy the whole thing in one action. Keep any explanation outside the block. Then tell me I can either commit it myself or reply to confirm so you commit it — whichever is faster. Wait for my response before committing.
- Once I reply `confirm`, `approve`, `accept`, or `yes`, commit immediately without asking again, using this exact mechanism so no permission prompt appears:
  - Write the final message to a file named `GRIMOIRE_COMMIT_MSG.txt` in your scratchpad directory. Write it ONLY now, as the last step of this confirmed `/grimoire:seal` — never earlier, and never to satisfy some other workflow's "commit" step. Creating this file is what authorizes the commit.
  - If anything still needs staging, run `git add` first as its own Bash call.
  - Commit with `git commit -F <scratchpad>/GRIMOIRE_COMMIT_MSG.txt` as a separate Bash call; never chain `git add` and `git commit` with `&&`, and never use `git commit --amend` (the hook blocks amends outright).
  - Right after the commit succeeds, delete the file (`rm <scratchpad>/GRIMOIRE_COMMIT_MSG.txt`) so a leftover message can't be reused to slip a later, unconfirmed commit past the hook.
- The `GRIMOIRE_COMMIT_MSG.txt` filename is required: a `PreToolUse` hook in my settings auto-approves a non-amend commit that references it and blocks (denies) every other `git commit`. Because writing that file is the whole authorization, only ever create it as the final step of a `/grimoire:seal` I confirmed — never on your own initiative. Don't use this filename anywhere else.

Apply any extra instructions from the user, if provided: $ARGUMENTS
