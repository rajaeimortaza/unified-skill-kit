# Security

## What the installer does

`install.sh` and `uninstall.sh` are plain bash; read them before running. They:

- download skills only from the repositories listed in `core/skills.txt` and `modules/*/skills.txt`, through the open-source [`skills`](https://github.com/vercel-labs/skills) CLI (`npx skills@latest add <repo> --skill <name>`);
- copy the kit's own routers and bundled skills (three ECC skills and a fixed copy of ffmpeg, see CREDITS.md) into your agent's skills folder, backing up anything they replace to `<agent folder>/unified-skill-kit/backups/`;
- write one block between `<!-- unified-skill-kit:start -->` and `<!-- unified-skill-kit:end -->` in your rules file (CLAUDE.md, GEMINI.md or AGENTS.md). Nothing outside the markers is changed;
- with `--lean` (Claude Code), add `skillOverrides` entries and the Concise output style to `settings.json`, never overriding a value you set.

They send no telemetry, need no account and contact only npm and GitHub. `--dry-run` shows every step without changing anything.

## How skills are vetted

Every skill in the manifests was read before it was added: what it does, whether any step needs an account, API key or payment, which ports it uses, whether it starts on its own, and (for the ops module) that it is defensive. Security audit results on skills.sh were checked where available; a failed audit excludes a skill. The date of the last review is in CHANGELOG.md.

Upstream authors keep changing their skills. `install.sh` and `npx skills update` fetch the current version, which may differ from the reviewed one. Run `npx skills check` to see what changed, and read a skill's SKILL.md if in doubt.

The routers add their own guardrails: free tools only; the ops router works only on systems you run or are authorized to test and never writes exploit code; the business router never spends money or contacts people without your OK; the writing router never invents facts or credentials.

## Reporting a problem

Report vulnerabilities in this kit privately through **Security > Report a vulnerability** on GitHub, not in a public issue. For a problem inside a downloaded skill, also tell its author (see CREDITS.md).
