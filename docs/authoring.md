# Authoring

## Adding your own

1. Drop the component into the plugin's conventional directory: `plugins/grimoire/agents/<name>.md`, `plugins/grimoire/commands/<name>.md`, or `plugins/grimoire/skills/<name>/SKILL.md`.
2. Write a sharp `description` — this is what Claude matches against, so be concrete about _when_ to use it.
3. Keep paths portable: never hardcode `~/.claude` or absolute paths; use plugin-relative paths or `${CLAUDE_PLUGIN_ROOT}` (the plugin is copied into a cache and can't reach outside its own tree).
4. Refresh: `/reload-plugins` for a local clone; `claude plugin marketplace update grimoire` (+ `/reload-plugins`) for a GitHub install.

To add a whole new plugin, create `plugins/<plugin>/` with its own `.claude-plugin/plugin.json` and add an entry to `.claude-plugin/marketplace.json`. See [CLAUDE.md](../CLAUDE.md) for the full authoring conventions.

## Repository layout

```text
grimoire/
├── .claude-plugin/
│   └── marketplace.json            # marketplace manifest → lists plugins
├── docs/                           # setup, hooks, upgrade, and authoring guides
├── plugins/
│   └── grimoire/
│       ├── .claude-plugin/
│       │   └── plugin.json         # plugin manifest (name, version, author)
│       ├── agents/
│       │   ├── illusionist.md      # presenter: decks and visual reports
│       │   └── warden.md           # code reviewer
│       ├── commands/
│       │   ├── recall.md           # standup log from git history
│       │   └── seal.md             # Conventional Commits
│       ├── hooks/
│       │   ├── hooks.json          # wires augur and litmus to their events
│       │   ├── augur.md            # routing table injected each session
│       │   ├── augur.sh            # blocks the skills the table replaces
│       │   └── litmus.sh           # checks new API specs and plans for template headings
│       └── skills/
│           ├── codex-grpc/         # gRPC API spec
│           │   ├── SKILL.md
│           │   ├── template.md
│           │   └── examples/
│           │       ├── single-rpc.md
│           │       └── multiple-rpcs.md
│           ├── codex-rest/         # REST API spec
│           │   ├── SKILL.md
│           │   ├── template.md
│           │   └── examples/
│           │       ├── single-endpoint.md
│           │       ├── multiple-endpoints.md
│           │       └── public-api.md
│           ├── edict/              # ADRs and RFCs
│           │   ├── SKILL.md
│           │   ├── template.md
│           │   └── examples/
│           │       ├── adr-accepted.md
│           │       └── rfc-proposal.md
│           ├── glyph/              # architecture diagrams
│           │   ├── SKILL.md
│           │   ├── reference.md
│           │   └── examples/
│           │       ├── c4-context.md
│           │       ├── sequence.md
│           │       ├── erd.md
│           │       └── class-uml.md
│           └── go-runes/           # Go conventions
│               └── SKILL.md
├── .markdownlint.yaml               # lint policy for every .md in the repo
├── CLAUDE.md                        # authoring guidance for Claude Code
└── README.md
```
