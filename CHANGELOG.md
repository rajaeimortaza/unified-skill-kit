# Changelog

## Unreleased

### Fixed
- Tests pass under Git Bash on Windows. Git Bash turns `ln -s` into a copy unless native symlinks are enabled, so the three checks that expected a symlink from the stand-in skills CLI (`tests/mockbin/npx`) failed there. They now accept a copy on Windows only and still require a real symlink on Linux and macOS. The installer itself already treated links and copies alike.
- Tests unpack their fixtures with Python's `zipfile` where `unzip` isn't installed.

- **ffmpeg skill failed to install** ("Failed: ffmpeg"). Upstream (n0an/ffmpeg-skill, commit 452914a of 29 Nov 2026) left an unquoted `: ` in its SKILL.md description, so the skills CLI rejects the file as invalid YAML. The kit now ships that version in `modules/video/skills/ffmpeg/` with only the description quoted and the MIT license file, and stops downloading it. Existing installs get the fixed copy on the next `bash install.sh`; the old copy is backed up.
- `--check` no longer reports a skill as "ok" when its last download failed and an older copy is still in use: it shows **stale** and says so. The installer records failed downloads for this.

### Added
- CI: a Windows job (`windows-latest`, Git Bash) runs the same steps as the Linux job.

## 2.2 (Dec 20, 2026): five new fields

The kit now gathers the best free skills across eight fields. Candidates came from the skills.sh all-time leaderboard (Linkly AI's open export, December 2026: the 600 most installed skills, sorted into categories) and GitHub, and were scored on the same scale as before: adoption, security scans, maintainer, cost (must be free), scope-safety and fit.

### Added
- **dev module** (dev-router + 25 skills): Matt Pocock's engineering set (planning: setup-matt-pocock-skills, grill-me, grill-with-docs, to-spec, to-tickets, implement, wayfinder, triage; design: codebase-design, domain-modeling, improve-codebase-architecture, prototype; quality: tdd, diagnosing-bugs, code-review, pr, git-guardrails-claude-code, wizard), obra/superpowers' verification-before-completion and dispatching-parallel-agents, supabase-postgres-best-practices, prisma-client-api and prisma-cli, and Anthropic's skill-creator and mcp-builder.
- **writing module** (writing-router + 14): Matt Pocock's writing-fragments, writing-shape and writing-beats; copywriting, copy-editing, content-strategy and social; Anthropic's doc-coauthoring and internal-comms; resume-tailor, resume-ats-optimizer, cover-letter-generator, linkedin-profile-optimizer and interview-prep-generator.
- **business module** (business-router + 27): the marketing and sales skills from coreyhaines31/marketingskills that work without paid accounts, from product-marketing (the shared context file) to pricing, launch, cro, churn-prevention, cold-email, sales-enablement, public-relations and SEO.
- **office module** (office-router + 4): Anthropic's docx, xlsx, pptx and pdf, with a prerequisites list for running them outside Claude's sandbox.
- **knowledge module** (knowledge-router + 7): Matt Pocock's research, grilling, teach and to-questionnaire; Obsidian's official obsidian-markdown, obsidian-bases and obsidian-cli.
- **core:** find-skills (vercel-labs; the most installed skill on skills.sh), for "is there a skill for X?". It asks before installing anything.
- Safety lines in the rules block for the new modules: business (no spending, sending or publishing without the user's OK) and writing (no invented facts or credentials).
- Fresh installs without `--modules` ask which modules to install (Enter = all); `--yes` installs all.
- The installer's closing hint suggests a first request for a module you actually installed.

### Changed
- design, ops and video routers hand work to the new routers when they're installed.
- Skills can belong to more than one module (prototype, seo-audit, copywriting, copy-editing): downloaded once, and uninstalling one module keeps them, and their `--lean` entries, for the others.

### Considered and not added
- obra/superpowers as a whole (`using-superpowers` and `brainstorming` take over every conversation and compete with Matt Pocock's skills); addyosmani/agent-skills (below the adoption bar next to the two above).
- Stock market and trading, data science, finance, legal and medical skills: nothing free met the bar (low adoption, API keys, buy/sell calls, or a critical security rating).
- Skills tied to paid platforms or accounts: Azure, Firebase, Neon, Lark/Feishu, Google agents-cli, Prisma's cloud services, the Supabase platform skill, AI image/video/music generators, paid search and scraping APIs, and marketing skills built around paid tools (prospecting, ads, attribution, conversion-tracking, revops, analytics).
- Mass-copied "superpowers" forks with inflated install counts.


## 2.1 (Dec 19, 2026): skill review

Every skill was checked against its upstream repository (all 74 downloaded skills still exist under the same names) and new skills were scored with the same scale as before: adoption, security scans (a failed scan excludes), maintainer, cost (must be free), scope-safety and fit.

### Added
- **design:** `modern-web-guidance` (Chrome team; current HTML/CSS/JS patterns, searched offline), `vercel-react-view-transitions` (Vercel; React View Transition API), `animation-performance` and `break-ui` (Emil Kowalski; dropped frames, and worst-case data stress tests).
- **ops:** `semgrep` (Trail of Bits; scans your own code with free Semgrep CE, telemetry off).
- **video:** `hyperframes` and `hyperframes-cli` (HeyGen; HTML-to-video, Apache-2.0, free at any company size). Local render only; HeyGen sign-in, credits, cloud render and the `media-use` skill are left out.
- **core:** `handoff` (Matt Pocock; `/handoff` writes a compact document to continue in a fresh session) and `context-budget` (ECC; context use).
- `modules/<module>/retired.txt`: skills a module no longer uses. `install.sh` removes them when it installs or updates that module, and `--check` lists them.

### Changed
- **Bundled ECC skills** (accessibility, security-review, verification-loop) refreshed from ECC commit 25278e7 to 794513a: a SwiftUI announcement fix, Supabase column limits and a secret-scan baseline, and project-pinned checks with cached-test handling.
- **Video:** Remotion's license is spelled out (free for individuals and companies of up to 3 people), with HyperFrames as the free route for bigger companies; Remotion Studio and HyperFrames previews are started on the kit port (`--port`); MapLibre instead of Mapbox/MapTiler; Lambda/Vercel/Cloudflare rendering skipped.
- **Catalog corrections for upstream changes:** web-design-guidelines now works offline (rules pinned in the skill); Emil Kowalski's skills no longer answer with only a greeting; the Expo skills run Expo through `npx @expo/agent-cli` and may offer to send feedback (the router declines unless the user agrees); n0an's ffmpeg skill now only writes commands; agent-browser's optional Vercel guide noted.
- Routers mention `/handoff` at phase boundaries and list the two new core skills as outside the plan.
- `--lean` name-only lists updated (design 27, ops 25, video 35 entries).

### Removed
- `remotion-captions` and `remotion-render` (video): `remotion-best-practices` now contains Remotion's own captions and rendering guides.

### Considered and not added
- caveman 5's new skills (caveman-stats, caveman-learn, caveman-discover and others) need the caveman CLI, hooks or its cloud gateway; plain `caveman` and `ultracave` are unchanged and stay.
- Emil Kowalski's `prototype` (same name as Matt Pocock's `prototype`, already in the kit), `animate-expo` (overlaps expo-animation), `fix-layout-shift` and `interrupt-ui` (no adoption data yet; worth a look in a later review).
- `prompt-optimizer` (ECC): written around ECC's own components; `writing-for-agents` already covers prompt tightening.
- Expo's EAS skills, Vercel's deploy skills, agent-browser's cloud skills and image-generation skills from the design repos: they need accounts or paid services.
- HyperFrames `media-use` and `hyperframes-registry`: sign-in and credits, and a scanner flag on `media-use`'s installer.
- Offensive security collections: out of scope for the ops module.


## 2.0 (Dec 19, 2026): the three kits become one

Replaces design-router-kit 1.4, ops-router-kit 1.0 and video-router-kit 1.0. The routers and their skills are unchanged except where noted.

### Added
- **Modules:** `install.sh --modules design,ops,video` installs what each computer needs; `uninstall.sh --module NAME` removes one. A **core** set (writing-for-agents, caveman, ultracave) is installed once for all modules.
- **Migration:** `install.sh` finds the separate kits' rules blocks and replaces them with one block in the same place, keeps the port (reports differing ports), keeps the token-saver profile, and updates the routers in place with backups.
- **One rules block** (`unified-skill-kit` markers): routing to the three routers, one port line, "free tools only" once, plus the ops and video safety lines for installed modules.
- **Safe removal:** a skill is removed only when no installed module needs it; downloaded skills go through the `skills` CLI, which keeps a shared copy another agent still uses.
- `--check` reports leftovers from the separate kits, the legacy Antigravity folder, and a Codex `AGENTS.override.md` that would hide the rules.
- `SETUP-WITH-AGENT.md`: the same install or migration done by the agent itself, for Windows without Git Bash.
- State and backups per agent in `<agent folder>/unified-skill-kit/`.

### Changed
- **Antigravity skills folder:** now `~/.gemini/config/skills`, the only global folder Google documents since December 2026 (the `skills` CLI followed on Dec 10, #2841). Kits 1.3/1.4 used `~/.agents/skills` and `~/.gemini/antigravity/skills`; the migration moves the kit's entries out of the legacy folder.
- **Port line:** one `Dev/preview port: N` replaces "Dev server port", "Local service port" and "Preview/render port". The routers and studio skills read the new line and still understand the old ones.
- **Routers:** each hands cross-domain parts of a task to the other routers when they're installed.
- Catalog paths updated for Antigravity and Codex.

### Removed
- The separate per-kit installers and `extras/claude-md-snippet.md` files.
