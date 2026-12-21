# Unified skill kit: the full guide

One kit, one installer and one rules block for **Claude Code, Google Antigravity and OpenAI Codex**. Each field is a module with a router: describe a task and the agent picks the router, and the router picks the right skills. It replaced the three separate kits (design-router 1.4, ops-router 1.0, video-router 1.0):

| | Separate kits (1.x) | Unified kit (2.0) |
|---|---|---|
| Installers | three copies, fixed three times | one `install.sh`, one `uninstall.sh` |
| Rules in CLAUDE.md / GEMINI.md / AGENTS.md | three blocks, "free tools only" written three times | one block; shared rules once, module rules once |
| Port | three lines ("Dev server", "Local service", "Preview/render") | one line: `Dev/preview port: N` |
| Shared skills (caveman, ultracave, writing-for-agents) | in all three kits; one kit's `uninstall --all` removed them for the others | installed once; removed only when no module is left |
| Antigravity skills folder | `~/.agents/skills` + `~/.gemini/antigravity/skills` | `~/.gemini/config/skills`, the folder Antigravity now reads |
| Choosing per machine | install a whole kit or not | `--modules design,ops,video`; remove one with `uninstall.sh --module` |

**New in 2.2:** five more modules: **dev** (software engineering), **writing** (articles, copy, resumes), **business** (marketing, sales, pricing, launch), **office** (Word, Excel, PowerPoint, PDF) and **knowledge** (research, learning, Obsidian notes), plus `find-skills` in the core set. [Adding the new modules](#adding-the-new-modules-22) takes one command per agent.

**New in 2.1** (details in [CHANGELOG.md](../CHANGELOG.md)): 9 new skills (modern-web-guidance, vercel-react-view-transitions, animation-performance, break-ui, semgrep, hyperframes, hyperframes-cli, handoff, context-budget), the bundled ECC skills refreshed, remotion-captions and remotion-render retired (remotion-best-practices now contains them), and the catalogs corrected for upstream changes. [Updating from 2.0](#updating-from-20) takes one command per agent.

**Contents:** [Modules](#modules) · [Adding the new modules](#adding-the-new-modules-22) · [Updating from 2.0](#updating-from-20) · [Upgrading from the separate kits](#upgrading-from-the-separate-kits) · [Fresh install](#fresh-install) · [Where things go](#where-things-go) · [Use](#use-it) · [Port](#the-port) · [Rules](#the-rules-block) · [Tokens](#tokens) · [Remove](#removing-a-module-or-everything) · [Agent notes](#notes-per-agent) · [Before you start](#before-you-start) · [Troubleshooting](#troubleshooting)

## Modules

| Module | Router | What it covers | Skills |
|---|---|---|---|
| **design** | design-router | websites and app UI: build, redesign, review, polish | 25 downloaded + accessibility, security-review, verification-loop |
| **ops** | ops-router | network, server and defensive security work, on systems you run or are authorized to test | 25 downloaded |
| **video** | video-router | planning, editing, color, sound, motion graphics, animation, VFX, subtitles, export | 25 downloaded + ffmpeg (bundled) + 9 studio skills, one per field |
| **dev** (2.2) | dev-router | software work: plans, specs and tickets, module design, test-first building, debugging, code review, PR text, Postgres and Prisma, building skills and MCP servers | 25 downloaded |
| **writing** (2.2) | writing-router | articles and essays, website copy, editing, content plans, social posts, specs and proposals, workplace updates, resumes, cover letters, LinkedIn, interview prep | 14 downloaded |
| **business** (2.2) | business-router | taking a product to market: positioning, customer and competitor research, plans, offers, pricing, launch, conversion, onboarding, churn, email, cold outreach, sales collateral, PR, SEO | 27 downloaded |
| **office** (2.2) | office-router | Word, Excel, PowerPoint and PDF files: create, edit, convert, extract, fill forms | 4 downloaded |
| **knowledge** (2.2) | knowledge-router | research with sources, stress-testing decisions, learning a topic over sessions, Obsidian notes | 7 downloaded |
| **core** (always) | — | writing-for-agents, caveman, ultracave, handoff, context-budget, find-skills | 6 downloaded |

A few skills belong to two modules (prototype, seo-audit, copywriting, copy-editing); they're downloaded once and removed only when no module needs them. Each router's `CATALOG.md` (under `modules/<module>/skills/<module>-router/`) lists every skill with its purpose, cost and quirks. Everything is free: no account, API key or payment.

**Fields with no module, and why:** the kit takes only well-installed, free skills. Stock-market and trading skills were few, little used, needed API keys or produced buy/sell calls, and the most installed one carries a critical rating in the skills.sh security audit. Data science and finance had nothing free that met the bar either, and neither did legal, medical or tax work. The knowledge router covers research in those fields from public sources and labels the result as information, not professional advice. Spreadsheets are covered by office (xlsx). Skills tied to paid platforms (Azure, Firebase, Lark/Feishu, AI image and video generators) are left out on purpose.

## Adding the new modules (2.2)

Your computers already have design, ops and video. On each computer, unzip 2.2 into a new folder and, for each agent, add the modules you want there (it updates the existing ones at the same time; port and `--lean` are remembered):
```bash
bash install.sh --agent claude-code --modules dev,writing,business,office,knowledge
bash install.sh --agent antigravity --modules dev,writing,office
bash install.sh --agent codex --modules dev
bash install.sh --agent codex --check
```
Pick per agent: every module adds skills to the list the agent sees. On Claude Code use `--lean` (already on if you used it before) so the skills under the routers are listed by name only. Antigravity and Codex have no such setting, so install there only the modules you use with that agent. Without `--modules`, the installer only updates what's installed.

Once per computer, for the office module: Python 3, Node.js and LibreOffice (see the office catalog, "Prerequisites"). For the dev module's planning commands in a repo without GitHub: `/setup-matt-pocock-skills` and choose the local markdown tracker.

**Commands you type** (they never start on their own, so they cost nothing until used): `/grill-me`, `/grill-with-docs`, `/to-spec`, `/to-tickets`, `/implement`, `/wayfinder`, `/triage`, `/improve-codebase-architecture`, `/setup-matt-pocock-skills` (dev); `/writing-fragments`, `/writing-shape`, `/writing-beats` (writing); `/teach`, `/to-questionnaire` (knowledge); `/handoff`, `/caveman`, `/ultracave` (core). The routers tell you when one fits.

## Updating from 2.0

On each computer, unzip the new version into a new folder and run the installer again for every agent you use there. It remembers your modules, port and `--lean` choice, so no options are needed:
```bash
bash install.sh --agent claude-code --dry-run   # optional preview
bash install.sh --agent claude-code
bash install.sh --agent antigravity
bash install.sh --agent codex
bash install.sh --agent codex --check           # every line should say ok
```
What it does: installs the 9 new skills for the modules you have, removes remotion-captions and remotion-render where the video module is installed (CLI first, otherwise moved to the backups), replaces the three routers, the 9 studio skills and the 3 ECC skills with the 2.1 copies (the old copies go to `<agent folder>/unified-skill-kit/backups/`), rewrites the rules block in place with "unified skill kit 2.1", and adds the new skills to the `--lean` name-only list. Then:
- **Optional, once per computer:** for semgrep, `pip install semgrep uv` (inside a virtual environment on Ubuntu 23.04+); for HyperFrames, nothing to install up front (`npx` fetches it), but run `npx hyperframes telemetry disable` once if you don't want usage counters sent.
- Run `npx skills update -g` now and then to refresh the downloaded skills between kit versions.
- Restart the agent, or run `/reload-skills` in Claude Code.

## Upgrading from the separate kits

If you installed the separate design, ops and video kits on Claude Code, Antigravity and Codex, do this **on each computer where you installed them**.

**0. Don't run the old `uninstall.sh` scripts,** especially not with `--all`. They remove skills the other kits share, and on a computer with both Antigravity and Codex they can remove them for both.

**1. Unzip the kit** (`unzip unified-skill-kit-2.2.zip`; on Windows, right-click > Extract All) and open a terminal in the folder. On Windows use Git Bash; without Git Bash, see step 6.

**2. Preview each migration** (changes nothing):
```bash
bash install.sh --agent claude-code --dry-run
bash install.sh --agent antigravity --dry-run
bash install.sh --agent codex --dry-run
```
Each should say "Found the separate kits from before 2.0: design ops video" and show the port it will keep.

**3. Migrate each agent** (run only the lines for agents you use on this computer):
```bash
bash install.sh --agent claude-code
bash install.sh --agent antigravity
bash install.sh --agent codex
```
For each agent, the installer:
- replaces the three old blocks in the rules file with one block, in the same place, keeping everything else you wrote there;
- keeps your port (if the three kits had different ports it keeps the design kit's, tells you, and `--port N` picks another);
- updates the routers and bundled skills in place, saving the old copies to `<agent folder>/unified-skill-kit/backups/`;
- re-downloads the skills once each and removes the ones the kit no longer uses (next-best-practices and building-native-ui, gone upstream; remotion-captions and remotion-render, now inside remotion-best-practices);
- keeps the token-saver profile if you used `--lean` on any of the old kits (Claude Code);
- **Antigravity only:** moves everything to `~/.gemini/config/skills`. Since December 2026 that's the only global skills folder Antigravity documents, and the old kits put things elsewhere, so on Antigravity the routers may not have been loading. The installer also moves the kit's old links out of `~/.gemini/antigravity/skills` (to the backups) so nothing is listed twice. It leaves the copies in `~/.agents/skills` alone when Codex is also installed, because Codex reads that folder.

**4. Check:**
```bash
bash install.sh --agent claude-code --check    # and --agent antigravity / --agent codex
```
Every line should say `ok`, ending with "Everything is installed."

**5. Restart each agent** (in Claude Code, `/reload-skills` is enough) and try a plan:
- Claude Code: `/design-router plan only: landing page for a bakery`
- Antigravity: `Use the design-router skill, plan only: landing page for a bakery`
- Codex: `$design-router plan only: landing page for a bakery`

**6. Windows without Git Bash:** open the kit folder in the agent and say **"Read SETUP-WITH-AGENT.md and migrate the kit for Claude Code"** (or Antigravity, or Codex). The agent does the same steps in PowerShell.

**7. Optional: keep only what each computer needs.** For example, on an Ubuntu server that only does ops work:
```bash
bash uninstall.sh --agent claude-code --module design,video --all
```
The other modules keep working, and so do the other agents. When everything works, you can delete the old kit folders you unzipped earlier, and the old backup folders (`design-router-backups`, `ops-router-backups`, `video-router-backups`).

## Fresh install

On a computer with nothing installed yet:
```bash
bash install.sh                              # Claude Code; asks which modules (Enter = all) and the port
bash install.sh --agent codex --modules ops  # Codex, ops only
bash install.sh --lean                       # Claude Code with the token-saver profile
```
`--modules` adds to what's installed. Run it again later with another module to add that one. `bash install.sh --help` lists every option.

## Where things go

| Agent | Skills | Rules file | Kit state and backups |
|---|---|---|---|
| Claude Code | `~/.claude/skills/` | `~/.claude/CLAUDE.md` | `~/.claude/unified-skill-kit/` |
| Antigravity | `~/.gemini/config/skills/` | `~/.gemini/GEMINI.md` | `~/.gemini/unified-skill-kit/` |
| Codex | `~/.agents/skills/` | `~/.codex/AGENTS.md` (`$CODEX_HOME` if set) | `~/.codex/unified-skill-kit/` |
| `--project` | `.claude/skills/` (Claude Code) or `.agents/skills/` | `CLAUDE.md`, `GEMINI.md` or `AGENTS.md` in the project | `.claude/` or `.agents/` in the project |

On Windows, `~` is `%USERPROFILE%` (for example `C:\Users\you`). The `skills` downloader keeps one shared copy of each downloaded skill in `~/.agents/skills` and links the agents to it, so a skill several agents use is stored once.

## Use it

Describe the task, or call a router directly. The rules block tells each agent which router handles which kind of work. A task that spans domains (say, a landing page with a promo video, deployed on your server) goes through the routers one after another, and the plan says which. Each router shows a plan first; add "plan only" to stop there.

## The port

One line in the rules block, `Dev/preview port: 2369` (or your number), covers every local dev server, preview and helper the routers start: a Next.js dev server, Remotion Studio, a local Grafana. The router checks that the port is free and takes the next free one if it isn't, and it never changes a production service's own port. Change it with `bash install.sh --agent <agent> --port 2500`, or say "use port 2500" for one task. On a remote server, reach it with `ssh -L 2369:localhost:2369 you@server`.

## The rules block

What the installer writes (with design, ops and video; each added module adds its route, and writing and business add one safety line each):
```
<!-- unified-skill-kit:start -->
## Skill kit (unified skill kit 2.2; modules: design, ops, video)
- Pick the router by domain before writing code or changing anything: website or app UI (...) -> design-router; network, server or security work -> ops-router; video (...) -> video-router. ...
- Dev/preview port: 2369. ...
- Free tools only: ...
- Ops, authorized scope only: ...
- Ops, change safety: ...
- Video, never overwrite my source media: ...
- Video, rights and consent: ...
<!-- unified-skill-kit:end -->
```
Only the lines for installed modules are included. Don't edit between the markers; the installer rewrites that part. Anything outside the markers is yours and is never touched.

## Tokens

- **`--lean`** (Claude Code): the skills under the routers (about 190 with every module) are listed to Claude by name only, and the built-in Concise style is turned on. The routers still call those skills by name, and with several modules installed this is what keeps the skill list within the space Claude Code gives it. Values you set yourself are never changed.
- **`/caveman`** for short replies ("normal mode" to stop), **`/ultracave`** for the shortest; **`/writing-for-agents`** to tighten a prompt or your CLAUDE.md.
- **`/handoff [what's next]`** (new in 2.1): at the end of a long session, writes a compact handoff document so a fresh session, or another agent, picks up the work without carrying the whole conversation. Works the same in Claude Code, Antigravity and Codex.
- **context-budget** (new in 2.1): ask "how much context is left?" or "what are my skills costing?"; it points to the agent's own meter and audits one install folder only when you ask.
- Built into Claude Code: `/context`, `/usage`, `/compact`, `/skills` (press `t` to sort by token cost), `/skill-doctor`.

## Removing a module or everything

```bash
bash uninstall.sh --agent codex --module video          # router and kit skills of one module, and its rules lines
bash uninstall.sh --agent codex --module video --all    # ...and its downloaded skills
bash uninstall.sh --agent codex --all                   # everything for that agent
```
A skill another installed module still needs is never removed. Downloaded skills are removed through the `skills` CLI, which keeps the shared copy while another agent still uses it. A router or bundled skill you edited is kept, and so is any setting you changed yourself. Run with `--dry-run` first to see the list.

## Notes per agent

- **Claude Code:** `/reload-skills` picks up changes without a restart.
- **Antigravity:** it reads global skills from `~/.gemini/config/skills` (Google's docs, December 2026). Antigravity, Antigravity IDE and Antigravity CLI share that folder. Gemini CLI also reads `~/.gemini/GEMINI.md`, so it sees the same rules block.
- **Codex:** if `~/.codex/AGENTS.override.md` exists, Codex reads it instead of `AGENTS.md`; `--check` warns about this. Codex also reads `~/.agents/skills`, where the `skills` downloader keeps its shared copies for the other agents, so on a computer that also has Claude Code, Codex may list skills from modules you didn't install for Codex. That's harmless; the rules block only routes to the modules installed for Codex.
- Most of these skills were written and tested with Claude; on Gemini and OpenAI models, results can differ a little.

## Before you start

- **Node.js 22.20 or newer** for the `skills` downloader (`node -v`). On Ubuntu, apt's version is too old; install with nvm (https://github.com/nvm-sh/nvm, then `nvm install --lts`). On Windows: `winget install OpenJS.NodeJS.LTS`.
- Internet access to npm and GitHub while installing.
- Each module's own tools are installed when a task needs them (for example FFmpeg for video, or a scanner for ops); the routers say what a step needs and use the free option. See each router's CATALOG.md.

### Ubuntu Server

- **Python packages:** Ubuntu 23.04 and later refuse `pip install` into the system Python. Make one virtual environment and use it for the skills' Python tools: `python3 -m venv ~/.venvs/skills && . ~/.venvs/skills/bin/activate`, then `pip install ...`.
- **A browser for checks** (agent-browser, webapp-testing, design-taste-frontend's inspector): a server has no desktop browser. `agent-browser install` downloads its own Chrome for Testing; for Playwright run `playwright install --with-deps chromium`.
- **Ports:** reach previews on the server from your computer with `ssh -L 2369:localhost:2369 you@server` (your port in place of 2369).

## Troubleshooting

| Problem | Fix |
|---|---|
| A skill shows MISSING or failed | `npx skills add <repo> --list` shows the names a repo offers today; skills get renamed upstream. Then run the installer again; it's safe to repeat. |
| `--check` shows **stale** | The last run couldn't update that skill (the summary listed it under "Failed"), so an older copy is still in use and still works. Usually the upstream repository changed; run the installer again later, and if it keeps failing, open an issue on this repo. |
| GitHub rate limit / 403 | Set `GITHUB_TOKEN` to a token with no scopes and run again. |
| "start marker without its end marker" | A kit block in your rules file was cut off. Fix or delete it by hand; the installer changes nothing until then. |
| Old blocks still in the rules file | Run `bash install.sh --agent <agent>` for that agent; `--check` lists what's left. |
| Antigravity doesn't see the skills | Run `bash install.sh --agent antigravity --check`; the skills must be in `~/.gemini/config/skills`. Restart Antigravity. |
| Codex ignores the rules | Check for `~/.codex/AGENTS.override.md` (see above). |
| Replies suddenly very short | caveman is on ("normal mode"), or with `--lean` the Concise style is on (`/output-style default`). |
| Something went wrong | Everything replaced is in `<agent folder>/unified-skill-kit/backups/`, with a timestamp. Copy it back. |
