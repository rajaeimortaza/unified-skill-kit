# Install or migrate the unified skill kit (instructions for the agent)

The user wants the unified skill kit in this folder (version 2.2) installed for one agent on this computer: Claude Code, Google Antigravity, or OpenAI Codex (ask which, if they didn't say). Where `bash` is available (macOS, Linux, WSL, Git Bash), just run `bash install.sh --agent <agent>` (add `--yes` once the user has approved) and report its summary; `bash install.sh --help` explains the options. Use the steps below only when bash isn't available (Windows PowerShell without Git Bash). Everything in this kit is free; never install anything that needs an account, API key or payment.

## Paths (PowerShell, `$HOME` = the user's profile folder)

| Agent | SKILLS | RULES | STATE (record and backups) | npx agent name |
|---|---|---|---|---|
| Claude Code | `$HOME\.claude\skills` | `$HOME\.claude\CLAUDE.md` | `$HOME\.claude\unified-skill-kit` | `claude-code` |
| Antigravity | `$HOME\.gemini\config\skills` | `$HOME\.gemini\GEMINI.md` | `$HOME\.gemini\unified-skill-kit` | `antigravity` |
| Codex | `$HOME\.agents\skills` | `$HOME\.codex\AGENTS.md` (or `$env:CODEX_HOME\AGENTS.md`) | `$HOME\.codex\unified-skill-kit` | `codex` |

Backups go to `STATE\backups\<name>-<yyyyMMdd-HHmmss>`. Never leave a backup inside SKILLS.

## 1. Check
- `node -v` must be 22.20 or later. If not, stop and point the user to docs/GUIDE.md, "Before you start".
- Read RULES (if it exists). Old blocks from the separate kits look like `<!-- design-router:start -->` ... `<!-- design-router:end -->` (also `ops-router`, `video-router`). The modules found there are the ones to migrate. Also read `STATE\installed` if it exists (its `modules` line lists modules already installed by 2.0).
- Modules = installed ∪ found ∪ what the user asks for; if none, ask the user which of design, ops, video, dev, writing, business, office, knowledge (default: all).
- Port = the user's choice; else the number in `Dev/preview port: N` in an existing unified block; else the port in the old blocks (`Dev server port: N`, `Local service port: N` or `Preview/render port: N`; if they differ, use the design one and tell the user); else ask, default 2369.
- If any start marker has no matching end marker, stop and ask the user to fix that block first.
- Show the user: agent, modules, port, what will be migrated. Wait for one OK.

## 2. Download the skills
For `core\skills.txt` and each chosen `modules\<module>\skills.txt`: each non-comment line is `<repo> <skill> [fallback-repo]`. Install each skill once:
`npx.cmd -y skills@latest add <repo> --skill <skill> -g -a <npx agent name> -y`
On failure, retry with the fallback repo if there is one; if that fails too, run `npx.cmd -y skills@latest add <repo> --list`, look for a renamed successor, and install it only if the user agrees. Afterwards, check that `SKILLS\<skill>\SKILL.md` exists.

## 3. Copy the routers and bundled skills
For each chosen module, copy every folder in `modules\<module>\skills\` that has a SKILL.md to `SKILLS\<folder>`. If the destination exists and differs, move it to the backups first.

## 4. Remove what's obsolete
- If `next-best-practices` or `building-native-ui` exists in SKILLS, or a name listed in `modules\<module>\retired.txt` of a chosen module (2.1: `remotion-captions`, `remotion-render` for video): `npx.cmd -y skills@latest remove <name> -g -a <agent> -y`; if the folder is still there, move it to the backups.
- **Antigravity only:** in `$HOME\.gemini\antigravity\skills` (the folder older kits and CLIs used), move every entry whose name is one of the kit's skills (any name in the manifests, any folder in `modules\*\skills\`, any name in `modules\*\retired.txt`, or the two obsolete names) to `STATE\backups\legacy-antigravity-skills\`. In `$HOME\.agents\skills`, leave the kit's router and bundled folders alone if `$HOME\.codex\AGENTS.md` has a kit block (Codex reads that folder); otherwise move them to `STATE\backups\old-copies\`.

## 5. Write the rules block
Build the block (ASCII, exactly this structure):
1. `<!-- unified-skill-kit:start -->`
2. The lines of `core\rules.md`, with `{{VERSION}}` = 2.2, `{{MODULES}}` = the modules joined by ", ", `{{PORT}}` = the port, and `{{ROUTES}}` = the one line in each chosen module's `route.txt`, in the order design, ops, video, dev, writing, business, office, knowledge, joined by "; ".
3. The lines of each chosen module's `rules.md`, in that order (design, dev, office and knowledge have none).
4. `<!-- unified-skill-kit:end -->`

Back up RULES, then: remove every old block and any existing unified block, put the new block where the first removed block was (or at the end, after one blank line), and drop the blank line that preceded each other removed block. Change nothing else in the file. Create the file if needed.

## 6. Token-saver profile (Claude Code only, if the user wants it or used `--lean` before)
Back up `$HOME\.claude\settings.json`, then run:
`node extras\merge-settings.js apply "$HOME\.claude\settings.json" core\lean.json modules\<module>\lean.json ...` (one lean.json per chosen module). It keeps every other setting and never changes a value the user set.

## 7. Record and report
Write `STATE\installed` with these lines:
```
version 2.2
agent <claude-code|antigravity|codex>
modules <modules separated by spaces>
port <port>
lean <1 or 0>
kit <this folder's full path>
```
Then tell the user what was installed, migrated, moved to backups or failed; the port; and to restart the agent (Claude Code: `/reload-skills`). To try it: "/design-router plan only: landing page for a bakery" (Antigravity: "Use the design-router skill, ..."; Codex: "$design-router ...").
