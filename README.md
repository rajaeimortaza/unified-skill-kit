<p align="center">
  <img src="docs/assets/banner.png" alt="Unified Skill Kit: 175 vetted, free agent skills, eight routers, one installer, for Claude Code, OpenAI Codex and Google Antigravity" width="100%">
</p>

<p align="center">
  <a href="https://github.com/rajaeimortaza/unified-skill-kit/actions/workflows/tests.yml"><img src="https://github.com/rajaeimortaza/unified-skill-kit/actions/workflows/tests.yml/badge.svg" alt="tests"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="MIT license"></a>
  <a href="CHANGELOG.md"><img src="https://img.shields.io/badge/version-2.2-informational.svg" alt="version 2.2"></a>
  <img src="https://img.shields.io/badge/cost-%240%2C%20no%20API%20keys-success.svg" alt="free, no API keys">
</p>

**Unified Skill Kit** installs 175 hand-picked agent skills across eight fields with one command, and adds a router for each field that picks the right skills for whatever you ask. It works with **Claude Code**, **OpenAI Codex** and **Google Antigravity**, and every skill in it is free: no account, no API key, no paid step that stops your agent halfway through a task.

```bash
git clone https://github.com/rajaeimortaza/unified-skill-kit && cd unified-skill-kit
bash install.sh --agent claude-code --lean      # or: --agent codex, --agent antigravity
```

Then just describe the task ("build a landing page", "harden this server", "tailor my resume to this job", "make an Excel model from this CSV"). The agent picks the router; the router shows a short plan and gets to work.

## Why

There are tens of thousands of agent skills. Most people can't tell which ones are good, which quietly need a paid API, which overlap or contradict each other, or how to install them the same way on several agents. This kit does that work once:

- **Curated, not collected.** Skills were chosen from the most installed on [skills.sh](https://skills.sh) and GitHub, read one by one, and scored on adoption, security audits, maintainer, cost, safety and fit. Where two methods compete (for example two TDD styles), the kit keeps one, so the agent gets clear instructions.
- **Routers, not a pile of skills.** Each field has a router skill that reads the request and the project, chooses 2-4 skills, orders them into phases and hands work to the other routers when a task crosses fields.
- **Free by rule.** Every catalog entry names the paid options a skill mentions and the free path the router takes instead.
- **One installer, three agents.** The same command sets up Claude Code, Codex and Antigravity, writes one block in the agent's rules file, asks for a free port instead of assuming 3000, backs up everything it replaces, and uninstalls cleanly.

## What's inside

| Module | Router | For | Skills |
|---|---|---|---|
| **design** | design-router | websites and app UI: build, redesign, review, polish, accessibility | 29 |
| **ops** | ops-router | networks, servers and defensive security on systems you run | 26 |
| **video** | video-router | planning, editing, color, sound, motion graphics, animation, VFX, subtitles, export | 36 |
| **dev** | dev-router | plans and specs, module design, test-first building, debugging, code review, Postgres and Prisma, building skills and MCP servers | 26 |
| **writing** | writing-router | articles, website copy, editing, workplace docs, resumes, cover letters, LinkedIn, interviews | 15 |
| **business** | business-router | positioning, research, pricing, launch, conversion, churn, email, cold outreach, sales material, PR, SEO | 28 |
| **office** | office-router | Word, Excel, PowerPoint and PDF files | 5 |
| **knowledge** | knowledge-router | research with sources, stress-testing decisions, learning a topic, Obsidian notes | 8 |
| **core** | (always) | tighter prompts, shorter replies, handing off long sessions, context use, finding more skills | 6 |

Counts include each router; a few skills are shared between modules. Install only the modules you need: `--modules dev,writing`. Every skill, its purpose, cost and quirks are listed in each router's `CATALOG.md`, and every source is credited in [CREDITS.md](CREDITS.md).

## How it works

```mermaid
flowchart LR
  A["Your request"] --> B["Rules block<br/>(CLAUDE.md / AGENTS.md / GEMINI.md)"]
  B -->|"picks by field"| C["Router<br/>e.g. dev-router"]
  C -->|"reads CATALOG.md,<br/>chooses 2-4 skills"| D["Plan table"]
  D --> E["Skills run in phases"]
  E --> F["Checks, then wrap-up"]
  C -.->|"hands off cross-field parts"| G["Other routers"]
```

The installer writes one block between markers in your rules file. With the design, ops and video modules it looks like this:

```markdown
<!-- unified-skill-kit:start -->
## Skill kit (unified skill kit 2.2; modules: design, ops, video)
- Pick the router by domain before writing code or changing anything: website or app UI (...) -> design-router; network, server or security work -> ops-router; video (...) -> video-router. ...
- Dev/preview port: 2369. Every local dev server, preview or helper service you start uses this port. ...
- Free tools only: use tools and services that need no account, API key, trial or payment. ...
- Ops, authorized scope only: ...
<!-- unified-skill-kit:end -->
```

Anything outside the markers is yours and is never touched. With every module installed the block is about 2.6 KB.

## Guardrails built in

- **Free tools only.** No accounts, keys, trials or payments unless you ask.
- **Your port.** Every dev server and preview uses the port you chose at install, after checking that it's free.
- **Defensive ops only.** The ops router works on systems you run or are authorized to test, and doesn't write exploit or intrusion tooling.
- **Nothing goes out on its own.** The business and writing routers draft emails, posts and applications; they never spend money, send or publish without your OK.
- **No invented facts.** The writing router won't invent figures, quotes or credentials, especially in resumes.

## Install

Needs **Node.js 22.20+** (for the [`skills`](https://github.com/vercel-labs/skills) downloader) and bash (Git Bash on Windows, or WSL).

```bash
bash install.sh                                      # Claude Code; asks which modules and which port
bash install.sh --agent codex --modules dev,writing  # Codex, two modules
bash install.sh --agent antigravity --port 2369 --yes  # Antigravity, all modules, no questions
bash install.sh --dry-run                            # show every step, change nothing
bash install.sh --check                              # verify an installation
bash uninstall.sh --module video                     # remove one module
```

| Agent | Skills folder | Rules file |
|---|---|---|
| Claude Code | `~/.claude/skills` | `~/.claude/CLAUDE.md` |
| Codex | `~/.agents/skills` | `~/.codex/AGENTS.md` |
| Antigravity | `~/.gemini/config/skills` | `~/.gemini/GEMINI.md` |

Add `--project` to install into the current project instead. On Claude Code, `--lean` lists the skills under the routers by name only, which keeps the skill list small. Upgrading from the older separate kits (design-router, ops-router, video-router) is automatic. The [full guide](docs/GUIDE.md) covers every option, migration, the port, tokens and troubleshooting; [SETUP-WITH-AGENT.md](SETUP-WITH-AGENT.md) lets an agent do the setup by hand where bash isn't available.

## Commands you type

Some skills start only when you type them, so they cost no tokens until used. The routers tell you when one fits:

| Module | Commands |
|---|---|
| dev | `/grill-me`, `/grill-with-docs`, `/to-spec`, `/to-tickets`, `/implement`, `/wayfinder`, `/triage`, `/improve-codebase-architecture`, `/setup-matt-pocock-skills` |
| writing | `/writing-fragments`, `/writing-shape`, `/writing-beats` |
| knowledge | `/teach`, `/to-questionnaire` |
| core | `/handoff`, `/caveman`, `/ultracave` |

## FAQ

**Does it cost anything?** No. The kit, the skills and every tool the routers use are free. Where a skill mentions a paid service, its catalog entry names the free path the router takes instead.

**Is it safe to run?** The scripts are plain bash; read them first or run with `--dry-run`. They download only from the repositories in the manifests, back up what they replace, and send no telemetry. See [SECURITY.md](SECURITY.md).

**Why isn't field X covered?** The kit only takes skills that are well used and free. Stock trading, data science, finance, legal and medical skills didn't meet that bar in the December 2026 review; the knowledge router covers research in those fields from public sources. Suggestions are welcome.

**Will it fill my agent's context?** Routers load skills only when a phase needs them. On Claude Code, `--lean` keeps the skill list to names. On Codex and Antigravity, install only the modules you use there.

**How do I keep it current?** `npx skills update -g` refreshes the downloaded skills; a new kit version updates the routers and catalogs. Skills are reviewed against upstream regularly; see the [changelog](CHANGELOG.md).

## Contributing

Skill suggestions, fixes and catalog corrections are welcome; see [CONTRIBUTING.md](CONTRIBUTING.md) for the bar a skill has to meet and how to run the tests (`bash tests/run.sh`, fully offline).

## Credits and license

The skills belong to their authors and are downloaded from their own repositories under their own licenses; [CREDITS.md](CREDITS.md) lists all 30 sources. The kit itself (installer, routers, catalogs, studio skills, tests) is [MIT](LICENSE).

Designed and curated by [@rajaeimortaza](https://github.com/rajaeimortaza), built with AI coding agents. Not affiliated with Anthropic, OpenAI or Google; product names are used only to say what the kit works with.
