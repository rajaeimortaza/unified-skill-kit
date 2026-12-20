# Skill catalog

Reference for the dev-router. One entry per installed skill: what it is for, when to use it, what it needs, what it costs, and quirks. 25 skills come from GitHub through the skills CLI, plus the core set. Skills install in `~/.claude/skills/<name>/` for Claude Code, `~/.gemini/config/skills/<name>/` for Antigravity, `~/.agents/skills/<name>/` for Codex (or the project's `.claude/skills/` / `.agents/skills/`). When an entry is unclear, read that skill's SKILL.md.

**Cost:** every skill here is free and open source: no account, no API key. **Port:** P is the dev port from the rules file ("Dev/preview port: N", default 2369).

**How these were chosen:** the same 0-2 scale as the other modules (adoption, security scans, maintainer, cost, scope-safety, fit). Adoption is the all-time install count on skills.sh (Linkly AI's open export, December 2026). Sources: `mattpocock/skills` (MIT; the most installed engineering set on skills.sh), `obra/superpowers` (MIT), `supabase/agent-skills`, `prisma/skills` (official vendors), `anthropics/skills` (Apache-2.0).

**Two methodologies, one kept as the backbone.** Matt Pocock's skills and obra's superpowers both cover planning, TDD, debugging and review. Mixing them makes skills give competing instructions, so the kit uses Matt Pocock's (more installed, and most of them cost no context until typed) and takes only the two superpowers skills with no counterpart: verification-before-completion and dispatching-parallel-agents. superpowers' `using-superpowers` and `brainstorming` are left out because they take over every conversation.

**User-typed skills** (marked "typed"): their authors set them so only the user starts them, by typing `/name`. They cost no context until then. The router recommends them by name.

---

## Planning and specs (Matt Pocock)

### setup-matt-pocock-skills (typed, 1.27M installs)
- **Run once per repo** before the other planning skills. It asks where issues live (GitHub through `gh`, GitLab, or **local markdown** under `.scratch/`), the triage labels, and where domain docs go, and writes `docs/agents/`. **Free path:** local markdown when `gh` isn't logged in.

### grill-me (typed, 1.74M) and grill-with-docs (typed, 1.47M)
- **Use when:** an idea or plan is still vague. grill-me interviews you one question at a time until every branch of the decision tree is resolved; grill-with-docs does the same and writes ADRs and a glossary as it goes.

### to-spec (typed, 938K), to-tickets (typed, 932K), implement (typed, 988K)
- **Use when:** the plan is agreed. to-spec turns the conversation into a spec in the tracker; to-tickets splits it into small "tracer-bullet" tickets with their blocking order; implement builds from the spec or tickets.

### wayfinder (typed, 929K)
- **Use when:** the work is bigger than one agent session can hold: it plans it as a map of decision tickets that later sessions pick up.

### triage (typed, 1.19M)
- **Use when:** maintaining a project with incoming issues or outside PRs: moves them through triage states, verifies, asks questions, labels.

## Design and architecture

### codebase-design (1.09M)
- **Use when:** designing or improving a module's interface, finding where to draw boundaries, making modules "deep" (simple interface, much behind it). Shared vocabulary that the other skills use.

### domain-modeling (1.13M)
- **Use when:** discussing what things are called, writing GLOSSARY.md or CONTEXT.md, or when code and conversation use different words for the same thing.

### improve-codebase-architecture (typed, 1.40M)
- **Use when:** you want a whole-repo review of where modules could be deepened. Produces an HTML report, then interviews you through the option you pick.

### prototype (1.21M; also in the design module)
- **Use when:** a throwaway build would answer a design question faster than discussion (a state model, an API shape, several UI variants). Mark it as throwaway; don't ship it.

## Build, test, debug, review

### tdd (1.38M)
- **Use when:** building a feature or fixing a bug in a project with a test runner. Red-green-refactor in small vertical slices. **Needs:** a working test command (find it in intake).

### diagnosing-bugs (1.06M)
- **Use when:** "debug this", a hard bug, a flaky test or a performance regression. A disciplined loop: reproduce, hypothesize, instrument, narrow down, fix the cause, add a regression test.

### code-review (1.03M)
- **Use when:** reviewing changes since a commit, branch or merge-base, on two axes: the project's standards, and whether the change does what was intended.

### pr (360K)
- **Use when:** writing a pull request description. It writes text only; it doesn't push or open the PR.

### verification-before-completion (obra/superpowers, 322K)
- **Use:** always before saying work is done, fixed or passing: run the real commands and show their output; no claims without evidence.

### dispatching-parallel-agents (obra/superpowers, 269K)
- **Use when:** there are two or more independent problems (separate failing test files, separate subsystems). Sends one subagent per problem at the same time. **Needs:** an agent that can run subagents (Claude Code does); otherwise work through them one by one.

### git-guardrails-claude-code (638K)
- **Use when:** a Claude Code user wants hooks that block dangerous git commands (push, `reset --hard`, `clean`, `branch -D`) before they run. **Claude Code only;** it edits Claude Code settings, so ask first. Not useful on Antigravity or Codex.

### wizard (740K)
- **Use when:** a task has steps only a human can do (creating an account, copying a key from a web console, approving something). It writes an interactive bash script that walks the user through them. **Free rule:** only for free services; never to sign up for a paid one.

## Databases

### supabase-postgres-best-practices (supabase/agent-skills, 525K)
- **Use when:** writing or changing anything that lives in Postgres: schema, indexes, queries, constraints, row-level security, migrations. Applies to Postgres anywhere, not only Supabase. **Cost:** free; no Supabase account needed. (The kit leaves out the separate `supabase` skill, which is for the Supabase cloud platform.)

### prisma-client-api (prisma/skills, 489K)
- **Use when:** writing Prisma Client queries: CRUD, filters, relations, transactions, raw SQL.

### prisma-cli (prisma/skills, 486K)
- **Use when:** running Prisma commands: `init`, `generate`, `migrate dev/deploy`, `db push`, `studio`. **Free path:** SQLite or a local Postgres, or `prisma dev` for a local Prisma Postgres; never `prisma init --db` (cloud database) unless asked. Prisma Studio on port P: `npx prisma studio --port P`. (The kit leaves out prisma-postgres-setup and prisma-compute, which are for Prisma's cloud services.)

## Building skills and tools for agents

### skill-creator (anthropics/skills, 468K)
- **Use when:** creating a skill, improving one, or measuring whether it triggers and helps. Runs test cases with and without the skill using subagents, grades them and shows a report. **Cost:** free; it uses the agent you're already running. Pair it with writing-for-agents (core) for wording.

### mcp-builder (anthropics/skills, 160K)
- **Use when:** building an MCP server that gives an agent tools for some API or service, in TypeScript or Python. **Free path:** local stdio servers; don't deploy to paid hosting unless asked. If the target service itself needs a paid key, tell the user first.

## Core skills (installed with every module)

writing-for-agents (tighten prompts, CLAUDE.md, AGENTS.md, skills), caveman and ultracave (short replies, user-started), handoff (`/handoff`, continue in a fresh session), context-budget (context use), find-skills ("is there a skill for X?"; it searches with `npx skills find` and asks before installing anything). All free.

---

## Maintenance

- Check for updates: `npx skills check`. Update: `npx skills update -g` (or without `-g` for a project install).
- Add a skill: install it, add an entry here and a selection rule in SKILL.md. Add only free skills.
- Remove a skill: `npx skills remove <name> -g -a <agent> -y`, then delete its entry and rule.
