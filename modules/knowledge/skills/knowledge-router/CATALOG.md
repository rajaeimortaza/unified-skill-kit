# Skill catalog

Reference for the knowledge-router. 7 skills come from GitHub through the skills CLI, plus the core set. Skills install in `~/.claude/skills/<name>/` for Claude Code, `~/.gemini/config/skills/<name>/` for Antigravity, `~/.agents/skills/<name>/` for Codex.

**Cost:** free; instructions only. Obsidian is a free app; Sync and Publish are paid add-ons the kit doesn't use. No port is needed.

**How these were chosen:** the same 0-2 scale as the other modules; adoption is the all-time install count on skills.sh (Linkly AI's open export, December 2026). Sources: `mattpocock/skills` (MIT) and `obsidianmd/obsidian-skills` (Obsidian's official skills, MIT). Left out: web-search and scraping skills that need paid APIs (Firecrawl, ScrapeGraph and the like), note apps that need accounts (Lark/Feishu, Notion without a connector), `obsidian-headless` (Obsidian Sync and Publish), and Obsidian's `json-canvas` and `defuddle` (below the adoption bar).

**User-typed skills** (marked "typed") start only when the user types `/name`.

---

## Research, learning and decisions (Matt Pocock)

### research (927K installs)
- **Use when:** a question needs evidence: "is this true", "how does X work", "which option is better and why". Investigates against primary sources (official docs, source code, specs, first-party APIs), follows each claim to the source that owns it, and writes one cited Markdown file where the repo keeps such notes.
- **Quirk:** it starts a background agent with a fresh context so you can keep working; on agents without background agents, the router does the same steps inline.

### grilling (1.30M)
- **Use when:** the user wants a plan, decision or idea stress-tested. Asks one hard question at a time and records what's been settled. Claude can start it; `/grill-me` in the dev module is the user-typed version for technical plans.

### teach (typed, 1.07M)
- **Use when:** the user wants to learn a topic over several sessions. Turns the current folder into a teaching workspace (lessons, exercises, progress) so later sessions pick up where the last stopped. Run it in a dedicated folder.

### to-questionnaire (typed, 689K)
- **Use when:** a decision depends on answers from someone else (a client, a colleague): turns it into a questionnaire they can fill in.

## Notes and knowledge bases (obsidianmd/obsidian-skills)

### obsidian-markdown (107K)
- **Use when:** writing or editing notes in an Obsidian vault: wikilinks, embeds, callouts, properties (frontmatter), tags. Works on the files directly; the app doesn't need to be open.

### obsidian-bases (90K)
- **Use when:** creating or editing `.base` files: database-like views of notes with filters, formulas, summaries and table or card layouts.

### obsidian-cli (95K)
- **Use when:** acting on a running vault: search, create, move or rename notes, tasks, properties, plugins. **Needs:** the Obsidian desktop app open, with its command-line interface turned on (Obsidian's help site, "CLI"); `obsidian help` checks it. On WSL it calls `Obsidian.com`. Without the app, use obsidian-markdown on the files.

## Core skills (installed with every module)

writing-for-agents, caveman and ultracave (user-started), handoff (`/handoff`), context-budget, find-skills. All free.

---

## Maintenance

- Check for updates: `npx skills check`. Update: `npx skills update -g`.
