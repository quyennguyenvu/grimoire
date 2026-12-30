# grimoire

A personal Claude Code **plugin marketplace** — a book of reusable "spells" (subagents, skills, and slash commands) that give [Claude Code](https://claude.com/claude-code) focused, opinionated personas for code review, presentations, API and architecture docs, and Conventional Commits.

Everything ships as a single plugin, **`grimoire`**, installable straight from GitHub — or from a local clone if you'd rather hack on it.

> [!IMPORTANT]
> **Invocation names are namespaced after install.** Slash commands are prefixed with the plugin name: the `seal` command is invoked as **`/grimoire:seal`**, not `/seal`. Agents and skills are listed with the same prefix (`grimoire:warden`), but asking for one by its bare name still works (e.g. "use the `warden` agent").

## More docs

| Doc | Read it when |
| --- | --- |
| [New machine setup](docs/new-machine.md) | You want the full stack: companion plugins, ponytail scope, compaction window |
| [Permission hooks](docs/permission-hooks.md) | You want `seal` and `recall` to run without prompts, and stray commits blocked |
| [Global CLAUDE.md rules](docs/claude-md-rules.md) | You want the behavioral half of the commit guard, plus my other global rules |
| [Upgrading from older versions](docs/upgrading.md) | You installed `grimoire-core` or used the old symlink setup |
| [Skill routing reasons](docs/skill-routing.md) | You want to know why `augur` picks each skill, or change a route |
| [Authoring](docs/authoring.md) | You want to add a spell or find your way around the repo |

## What's inside

The marketplace publishes one plugin, also named `grimoire`, containing three kinds of component. Spells carry arcane names; the tables below say what each one actually does.

### Agents

_Subagents_ — separate personas Claude delegates a task to. Each runs in its own context with a restricted tool set, then returns a result. Good for offloading focused, self-contained work ("review this diff", "build a deck from this analysis").

| Agent         | What it does                                                                                                                                                                                                      | Invoke as                                             |
| ------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------- |
| `warden`      | **Code reviewer.** Read-only review with Go depth — correctness, error handling, concurrency, security, idioms. No shell, so pass it the diff or the changed files. Returns prioritized findings, makes no edits. | delegated by description, or "use the `warden` agent" |
| `illusionist` | **Presenter.** Turns source docs and data into slide decks and visual reports with charts.                                                                                                                        | "use the `illusionist` to build a deck"               |

### Skills

Response modes — they change how Claude itself answers in the main conversation rather than spawning a subagent. Claude activates them by intent; you can also ask for one by name.

| Skill        | What it does                                                                                                                                                                                                               | Invoke as                                              |
| ------------ | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------ |
| `go-runes`   | **Go conventions.** Reference for error handling, concurrency, generics, testing, tooling, modules, package layout, API design, performance. Preloaded into the `warden` agent.                                            | auto when working on Go, or ask to "apply go-runes"    |
| `codex-rest` | **REST API spec.** Drafts a standardized Markdown REST/HTTP API spec — one endpoint, or several sharing a domain/base URL/auth — with parameter and schema tables, examples, and a shared error model.                     | auto by intent, or ask to "draft a REST API spec"      |
| `codex-grpc` | **gRPC API spec.** Drafts a standardized Markdown gRPC API spec — one RPC, or several sharing a proto package/server/auth — with proto messages, streaming type, `grpcurl` examples, and the gRPC status-code error model. | auto by intent, or ask to "draft a gRPC API spec"      |
| `glyph`      | **Architecture diagrams.** Emits diagrams as code — picks the notation (C4, sequence, class, ER, state, flowchart, deployment, roadmap) and writes renderable Mermaid (default) or PlantUML (fallback).                    | auto by intent, or ask to "draw a C4/sequence diagram" |
| `edict`      | **Decision records.** Drafts an Architecture Decision Record or lightweight RFC — context, drivers, options with honest trade-offs, decision, and consequences — from a MADR-style template.                               | auto by intent, or ask to "write an ADR for X"         |

### Commands

Parameterized prompts invoked with a slash, namespaced by the plugin name.

| Command  | What it does                                                                                                                                                                                                   | Invoke as              |
| -------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------- |
| `seal`   | **Commit.** Stages changes and writes a Conventional Commits message from the diff.                                                                                                                            | **`/grimoire:seal`**   |
| `recall` | **Standup log.** Reconstructs a copy-pasteable standup log (Done / In progress / Blockers) from git commit history — current repo or a container of repos, per-repo identity, local-midnight day/week windows. | **`/grimoire:recall`** |

### Hooks

Run automatically while the plugin is enabled.

| Hook     | What it does                                                                                                                                                                                                                                                                                                                                                                               | Edit                                                                 |
| -------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | -------------------------------------------------------------------- |
| `augur`  | **Skill router.** When installed plugins overlap (superpowers, ponytail, mattpocock/skills, the built-ins), it adds a routing table to every session and every subagent that names the skill to use for each task, and blocks the skills that table replaces. The block reason names the right skill. It only blocks: it never approves a tool call. A slash command you type always runs. | the table in `hooks/augur.md`, the blocked names in `hooks/augur.sh` |
| `litmus` | **Template check.** When Claude finishes a turn, looks for new API specs and plans that lack their template's headings and sends Claude back once to rewrite them. Checks structure, not whether the content is right.                                                                                                                                                                     | the `case` list in `hooks/litmus.sh`                                 |

## Install

### Prerequisites

- **Claude Code ≥ 2.1** (`claude --version`). Plugin marketplaces are supported in current releases.

### 1. Register the marketplace

From a terminal:

```sh
claude plugin marketplace add quyennguyenvu/grimoire
```

Or in an interactive Claude Code session:

```text
/plugin marketplace add quyennguyenvu/grimoire
```

This clones the public repo, reads `.claude-plugin/marketplace.json`, and registers a marketplace named **`grimoire`**. You can also pass the full URL (`https://github.com/quyennguyenvu/grimoire`) if you prefer.

> [!TIP]
> **Working on the spells yourself?** Clone the repo and register it from the local path instead — the plugin then loads in place from your clone, so edits take effect at the next session start or `/reload-plugins`:
>
> ```sh
> git clone https://github.com/quyennguyenvu/grimoire.git
> claude plugin marketplace add ./grimoire   # or an absolute path
> ```

### 2. Install the plugin

The ID is `<plugin>@<marketplace>`, and both are named `grimoire`.

```sh
claude plugin install grimoire@grimoire
```

Or in-session:

```text
/plugin install grimoire@grimoire
```

Installed from GitHub, the plugin is **copied into Claude Code's plugin cache** — it does not run from a working tree. Registered from a local clone, it loads in place from that clone.

### 3. Verify

- `/plugin` — opens the plugin manager; `grimoire` should be listed and enabled.
- `/help` — the commands appear as **`/grimoire:seal`** and **`/grimoire:recall`**.
- `/agents` — `warden` and `illusionist` are listed (under the `grimoire` plugin).
- The skills are available — ask to "write an ADR for X" and Claude drafts it with `edict`.
- `/hooks` — the `augur` `SessionStart`, `SubagentStart`, and `PreToolUse` hooks and the `litmus` `Stop` hook are listed (from the `grimoire` plugin).

## Update and uninstall

### Update to the latest version

A GitHub install is a cached copy, so new changes only take effect after you refresh the marketplace. Pull the latest from GitHub with:

```sh
claude plugin marketplace update grimoire
```

Or in-session, then reload so non-skill components (commands/agents) re-read:

```text
/plugin marketplace update grimoire
/reload-plugins
```

> [!NOTE]
> If you registered from a local clone, there is nothing to refresh: run `git pull` in the clone, then start a new session or run `/reload-plugins`.

### Uninstall

```sh
claude plugin uninstall grimoire@grimoire
```

Or in-session: `/plugin uninstall grimoire@grimoire`. To drop the marketplace entirely: `claude plugin marketplace remove grimoire`.
