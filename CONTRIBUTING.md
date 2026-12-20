# Contributing

Thanks for helping keep the kit useful. Suggestions for skills, fixes for the installer and corrections to the catalogs are all welcome.

## The bar for a skill

Each candidate is scored 0-2 on six points: adoption (installs on skills.sh), security audits (a failed audit excludes it), maintainer, cost, scope-safety and fit. Two are hard rules:

- **Free:** it must work with no account, API key, trial or payment. A skill that mentions a paid tool can stay if it has a free path; the catalog says what it is.
- **Safe:** nothing offensive (no exploit, malware or intrusion tooling), nothing that spends money or contacts people on its own.

Prefer the best skill for a job over several overlapping ones; a router works better with fewer, clearer choices.

## Adding or changing a skill

1. Add a line to `modules/<module>/skills.txt`: `<owner/repo>  <skill-name>  [fallback-repo]`. Check the name with `npx skills add <owner/repo> --list`.
2. Add an entry to the router's `CATALOG.md` (purpose, when to use it, needs, cost and free path, quirks, adoption).
3. Add a selection rule to the router's `SKILL.md`.
4. If the skill can start on its own, add it to `modules/<module>/lean.json` as `"name-only"`.
5. A skill the module no longer uses goes in `modules/<module>/retired.txt` so `install.sh` removes it on update.
6. Update CHANGELOG.md.

## Tests

```bash
bash tests/run.sh
```

The suite runs offline: `tests/mockbin/npx` stands in for the skills CLI, and `tests/fixtures/` holds the older kits used for the migration and update tests. Expected counts come from the manifests. GitHub Actions runs the same suite on every push and pull request.

## Releasing (maintainers)

1. Bump `KIT_VERSION` in `lib/common.sh` and the version lines in the installer headers.
2. Add a `## <version> (<date>): <title>` section at the top of CHANGELOG.md.
3. Merge to `main`, then run **Actions > release > Run workflow**. It runs the tests, tags `v<version>.0`, builds the zip and publishes the release with that changelog section.

## Style

- Shell: bash 3.2 compatible (macOS), no GNU-only flags in the scripts, `bash -n` clean.
- The rules block (`core/rules.md`, `modules/*/rules.md`, `route.txt`) stays plain ASCII.
- Docs: short sentences, plain words, exact commands.
