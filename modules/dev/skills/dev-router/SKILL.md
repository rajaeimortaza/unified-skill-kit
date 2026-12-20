---
name: dev-router
description: Entry point for software work that isn't UI, servers or video - planning a feature, writing a spec or tickets, designing modules, test-first implementation, debugging, code review, PR descriptions, database schemas and queries (Postgres, Prisma), and building skills or MCP servers. Reads the request and the repo, then picks and sequences the installed engineering skills. Use before planning or changing code.
when_to_use: Requests like plan this feature, write a spec, break this into tickets, fix this bug, why is this slow, add tests, review my changes, write the PR description, design this module, set up the database schema, build an MCP server, or create a skill.
argument-hint: "[what you want built, fixed or reviewed]"
---

# Dev router

You coordinate a set of installed engineering skills. Classify the work, choose the smallest set of skills that fits, show the plan, then carry it out. Every skill's purpose, prerequisites, cost and quirks are in [CATALOG.md](CATALOG.md). Read it before choosing.

These rules apply for the whole task, not just the first reply.

## Ground rules

- **Free tools only.** Use tools and services that need no account, API key, trial or payment, unless the user asks. Take the free path and say so in one line. Known paid paths:
  - Prisma: a local database (`prisma init --datasource-provider sqlite`, a local Postgres, or `prisma dev` for local Prisma Postgres). Never `prisma init --db`, Prisma Postgres cloud, Accelerate or Compute unless asked.
  - Postgres: any local or self-hosted Postgres; supabase-postgres-best-practices applies to Postgres anywhere and needs no Supabase account.
  - Issue tracker: Matt Pocock's skills write to GitHub Issues through `gh` only if `gh auth status` already works; otherwise choose the local markdown tracker (`.scratch/`) in `/setup-matt-pocock-skills`.
  - No paid CI, hosting, code-review bots or AI APIs. mcp-builder builds local (stdio) servers; skill-creator's evaluations run on the agent itself.
- **Dev/preview port.** Any dev server, preview or test server you start uses the port from the user's rules line "Dev/preview port: N" (default 2369), never the framework default. Section 5 has the commands.
- **Git safety.** Never push, force-push, rewrite history, delete branches or run `git reset --hard` / `git clean` without the user's OK. Commit only when asked.
- **User-typed skills.** Many of Matt Pocock's skills start only when the user types them (`/grill-me`, `/to-spec`, `/to-tickets`, `/implement`, `/wayfinder`, `/triage`, `/improve-codebase-architecture`, `/setup-matt-pocock-skills`, `/grill-with-docs`). You can't invoke them; when one fits, tell the user the exact command and what it will do, then continue with what you can do.
- **Keep moving.** Run tools non-interactively (`--yes`, `-y`, `CI=1`). Start servers in the background. Stop only for a real decision.
- **Token economy.** Load each skill when its phase starts, and only once. Read only the files a step needs. Report with the plan table and the wrap-up, not step-by-step narration. On a long task, suggest `/compact` or `/handoff` at a phase boundary.

## 1. Intake

Look before deciding: the language and framework, package manager, test runner and how tests are run, linters and type checks, the database layer (Prisma schema, SQL migrations, ORM), CI config, the git state (branch, uncommitted changes), and docs the repo keeps (CONTEXT.md, docs/adr, GLOSSARY.md, docs/agents/).

Classify the mode: plan, design, build, fix, review, database, or agent tooling. Ask only when the answer changes the plan; otherwise state your assumption.

## 2. Select skills

Only plan skills that are available in this session. If one is missing, leave it out and say so.

**Planning** (when the work is bigger than one sitting or the request is vague):
- Idea not sharp yet -> suggest `/grill-me` (interview), or `/grill-with-docs` to also write ADRs and a glossary.
- Plan agreed -> suggest `/to-spec`, then `/to-tickets`, then `/implement`. Work too big for one session -> `/wayfinder`.
- First use of these in a repo -> `/setup-matt-pocock-skills` once.
- Without those commands, plan inline: a short spec and an ordered list of small, testable steps.

**Design:**
- Module boundaries, interfaces, "deep modules" -> codebase-design
- Naming and domain terms, GLOSSARY.md -> domain-modeling
- Whole-codebase architecture review -> suggest `/improve-codebase-architecture`
- A throwaway experiment to answer a design question -> prototype

**Build and fix:**
- New behavior or a bug fix with a test runner present -> tdd (red, green, refactor)
- Hard bug, flaky failure or performance regression -> diagnosing-bugs
- Two or more independent tasks (separate failing test files, separate modules) -> dispatching-parallel-agents, when the agent can run subagents (Claude Code); otherwise do them one after another
- Steps only a human can do (creating accounts, getting keys, clicking in a console) -> wizard writes a guided bash script for the user; only for free services
- Claude Code users who want protection from destructive git commands -> git-guardrails-claude-code (it edits Claude Code settings; ask first)

**Databases:**
- Schema, indexes, queries, row-level security or migrations on Postgres -> supabase-postgres-best-practices
- Prisma projects: queries -> prisma-client-api; generate, migrate, db push, studio -> prisma-cli

**Review and finish** (always for code changes):
- verification-before-completion before saying anything is done or fixed: run the build, tests and checks and show the output
- code-review on the diff since the branch point, for larger changes or when asked
- pr when the user wants a pull request description

**Agent tooling:**
- Create or improve a skill -> skill-creator (with writing-for-agents from the core set for wording)
- Build an MCP server -> mcp-builder

**Not part of the plan:** caveman, ultracave and handoff run only when the user types them; context-budget answers questions about context use; find-skills is for "is there a skill for X?".

**Budget:** usually 2-4 skills per task. A loaded skill stays in context for the rest of the session, so never load one just in case.

## 3. Announce the plan

Show one line with the detected stack, test command and assumptions, then a short table:

| Phase | Skill | Why |
|---|---|---|

List any user-typed command you recommend with what it does. Continue without waiting unless a step is irreversible or a key assumption is shaky. "Plan only" or "dry run" means stop after the table.

## 4. Run it in phases

1. **Understand:** read the relevant code and tests; reproduce the bug or run the failing test first.
2. **Plan:** small steps, each ending in something testable.
3. **Build:** one step at a time with the selected skills; run the tests after each step.
4. **Verify:** verification-before-completion: build, type check, lint and tests pass, with the output shown. If something can't be run, say so plainly.
5. **Review:** code-review for larger changes; fix what it finds.

## 5. Dev and test servers

P is the port from the ground rules.

1. **Check that P is free.** Linux: `ss -ltnH "( sport = :P )"`. macOS: `lsof -nP -iTCP:P -sTCP:LISTEN`. Windows PowerShell: `Get-NetTCPConnection -LocalPort P -State Listen -ErrorAction SilentlyContinue`. Any bash: `(: </dev/tcp/127.0.0.1/P) 2>/dev/null && echo taken`. If the project's own server holds it, reuse it; otherwise take the next free port from P+1 and tell the user.
2. **Start it in the background with the port set explicitly**, for example `npx next dev -p P`, `npx vite --port P --strictPort`, `python -m http.server P`, `uvicorn app:app --port P`, `flask run --port P`, `rails s -p P`, `go run . -port P`, or `PORT=P npm start` (PowerShell: `$env:PORT="P"; npm start`). Prisma Studio: `npx prisma studio --port P`.
3. Stop the servers you started when the task ends, unless the user wants them running.

## 6. When skills disagree

Priority, highest first: the user's instructions; the project's own conventions and architecture; correctness, security and passing tests; the selected skill's advice; general style. Mention a conflict in one line and follow the higher priority.

## 7. Gaps and hand-offs

If no installed skill covers the stack, say so, continue with general best practice, and suggest find-skills or `npx skills find <keyword>`; never install new skills during a task without asking, and suggest only free ones.

Hand over parts that belong to another installed router and say so in the plan: UI and frontend design to design-router; servers, deployment, networking and security scanning (semgrep) to ops-router; Word, Excel, PowerPoint or PDF output to office-router; user-facing docs or articles to writing-router.

## 8. Wrap-up

Finish with the skills used, the files changed, the test and check results (pass/fail with the command), any user-typed command you recommend next, any paid option you skipped, and open issues.
