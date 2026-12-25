# Global CLAUDE.md rules

The [commit hook](permission-hooks.md) is only a backstop; the instruction that actually keeps every commit under your review is a behavioral rule in your **user-global** `~/.claude/CLAUDE.md`. Keeping a copy here means it travels with grimoire: on a new machine you paste the hooks **and** these rules, and you're back in sync.

Create `~/.claude/CLAUDE.md` if it doesn't exist, then merge in the sections you want — `## Git` is the half that pairs with the commit hook; the other sections are personal preferences, safe to drop:

```markdown
# Global instructions

## Git

- Never add a `Co-Authored-By: Claude` trailer (or any Claude/Anthropic
  co-author attribution) to commit messages.
- **Only ever create a commit through the `/grimoire:seal` command, and
  only after I have explicitly confirmed the drafted message in that same
  exchange.** Never run `git commit` (with `-m`, `-F`, or `--amend`) on your own
  initiative, and never write a `GRIMOIRE_COMMIT_MSG.txt` file except as the
  final step of a `/grimoire:seal` I just confirmed — writing that file _is_ the commit
  authorization, so creating it for any other reason forges my approval. If a
  skill or workflow (plan execution, "commit per task", finishing a branch,
  etc.) reaches a commit step, stop and ask me to run `/grimoire:seal`; do not
  auto-commit to keep the workflow moving.
- Never use `git commit --amend` — it rewrites history and is blocked by my
  commit hook. If a commit genuinely needs amending, tell me and I'll do it
  manually in my own terminal.

## Code comments

- **Prioritize concise over complete.** Comments explain _why_, not _what_ — the
  code already says what it does. Prefer one short line to a paragraph; prefer no
  comment to a redundant one.
- Don't restate the signature, narrate obvious control flow, or add section
  banners, changelogs, or "added X" notes.
- Match the surrounding file's comment density and style. Doc comments on
  exported/public APIs are fine — keep them to the contract (behavior, params,
  errors), not a tutorial.
- Reserve longer comments for genuinely non-obvious things: tricky invariants,
  workarounds with a reason/link, subtle concurrency or ordering constraints.

## Tests

- Never delete, skip, or weaken an existing test case to make a change pass. Remove a test only when the business logic it covers has been deliberately removed or changed, and say which requirement made it obsolete. If a test blocks the work and you can't point to that requirement, stop and ask me.
- Never put realistic-looking secrets in tests or fixtures, in any language: no random-looking keys, tokens, passwords or JWTs, because secret scanners flag them as leaks. Use obviously fake, readable values that still meet any length or format rule, e.g. `test-key-v1-0000` for a 16-byte key.

## Markdown

- **Any Markdown I ask you to write or edit (`.md`) must pass markdownlint with
  no warnings.** This applies everywhere — docs, READMEs, plans, ADRs, PR
  bodies, scratch notes — not just in repos that happen to have a linter wired
  up. Where a project ships its own config (`.markdownlint*`,
  `.markdownlint-cli2*`), that config wins over these defaults.
- Common rules to get right on the first pass: surround headings, lists, tables,
  and fenced code blocks with blank lines (MD022/MD031/MD032); no blank line
  between adjacent blockquotes — continue one with a `>`-prefixed line (MD028);
  always fence code blocks, never indent them (MD046), and specify a language on
  every fence (MD040); one top-level `#` heading and no skipped levels
  (MD025/MD001); consistent list markers and indentation (MD004/MD005/MD007);
  single trailing newline and no trailing spaces (MD047/MD009).
- **Never hard-wrap prose in any markdown file, anywhere — one line per paragraph or bullet, however long.** MD013/line-length is on by default in the markdownlint CLI (though off in the VS Code extension), so in repos without a markdownlint config, add `.markdownlint.json` with `{"MD013": false}` at the root; for standalone files outside a repo, disregard MD013 findings. If a project's own config deliberately enforces MD013, flag the conflict to me instead of wrapping.
- Verify before saying you're done: run the repo's lint target if it has one
  (e.g. `make lint`), otherwise `markdownlint <file>` or
  `npx markdownlint-cli2 <file>`. If no linter is installed, re-read the file
  against the rules above instead of assuming it's clean.

## Machine resources

- My MacBook has 16 GB RAM and 8 cores. Heavy toolchain commands (full test suites, `golangci-lint`, `go build`/`go vet` of fresh module trees, bundlers, Docker builds) each take 1 GB or more, and running several concurrently has swapped the machine to a freeze. Run them one at a time from the main thread: never inside parallel subagents, and never start one while another is still running in the background.
- For review or analysis fan-out, use read-only agents (Read/Grep/Glob only). At most one agent at a time may run builds, tests, or linters.
- Prefer the project's fast test target for feedback; run full matrices alone with explicit `-parallel` and `-timeout` limits.
- Never delete my caches (`go clean -cache`, the Go module cache, npm/pnpm stores) to get a cold measurement; ask first.

## Plan execution

- **One service: execute inline, and don't ask.** When a plan touches a single service or repo, run it in the main session (`superpowers:executing-plans`) instead of offering the subagent option. Its tasks build on each other and share files, so a fresh subagent per task re-reads the same code and redoes or undoes the previous one's work, and `superpowers:subagent-driven-development` needs a commit per task, which my commit rule forbids. Subagents stay fine for read-only work (exploration, review).
- **Several services: one agent per service.** When a feature spans services, first settle the contract between them (API, proto, event schema, shared types) in the spec, and write the plan with one self-contained section per service. Then dispatch one agent per service in a single message. Each agent gets the contract and its own section, owns that service's directory, edits nothing outside it, and works through its tasks in order.
- **Only the main session changes the contract.** An agent that needs the contract changed stops and reports instead of working around it; the main session updates the contract, then tells every affected agent.
- **Agents write, the main session verifies.** Service agents never commit and never run builds, tests, or linters (see Machine resources). When they return, verify each service from the main session, one at a time, and send failures back to the agent that owns that service.

## Skill routing

- When more than one skill or agent fits a task, use the one the grimoire augur routing table names. It takes precedence over other plugins' guidance on which skill to use.

## graphify

- **graphify** (`~/.claude/skills/graphify/SKILL.md`) - any input to knowledge
  graph. Trigger: `/graphify`
  When the user types `/graphify`, use the installed graphify skill or
  instructions before doing anything else.
```

The hooks and these rules together restore the commit guard. For the rest of the setup, see [New machine setup](new-machine.md).
