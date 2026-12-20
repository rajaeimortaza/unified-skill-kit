# Skill catalog

Reference for the ops-router. One entry per installed skill: what it is for, when to use it, what it needs, what it costs, and quirks. 25 skills come from skills.sh/GitHub and 6 are the core helpers (prompts, tokens, finding skills). Skills install in `~/.claude/skills/<name>/` for Claude Code, `~/.gemini/config/skills/<name>/` for Antigravity, `~/.agents/skills/<name>/` for Codex (or the project's `.claude/skills/` / `.agents/skills/`). When an entry is unclear, read that skill's SKILL.md.

**Everything is defensive / authorized-operations oriented** — hardening, monitoring, and assessment of systems you run or are authorized to test. The router's "authorized scope only" and "change safety" rules in SKILL.md govern all of it. None of these skills is an attack tool; the kit does not include exploitation or intrusion skills.

**Cost:** every skill is free, open source, no account or API key. A "Free path" line names the free tools to use when a skill also mentions paid ones.

**Port:** P is the local service port from the rules file ("Dev/preview port: N", default 2369), used only for helpers the router starts (e.g. a local Grafana), never for a production service's own port.

**How these were chosen (the scale):** each candidate was scored 0–2 on adoption, security scans (a scan fail excludes it), maintainer, cost (must be free), scope-safety (defensive/own-system, non-negotiable for this kit), and fit. Sources: `affaan-m/ecc` (MIT), `bagelhole/devops-security-agent-skills` (MIT, ~59.5K installs, 1.1k★, standard distro tooling), `dolutech/dolu-agents-skills` (MIT, Gen Agent Trust Hub: SAFE), `trailofbits/skills` (CC-BY-SA-4.0, Trail of Bits), `mattpocock/skills` (MIT), `juliusbrussee/caveman` (Apache-2.0).

**Scan notes:** hardening skills such as linux-hardening carry a Snyk "Warn" (W013, "modifies system services") on skills.sh. That is what hardening does, and it is why the router's change-safety rule applies; it is not a failed scan.

---

## Network management

### network-config-validation (affaan-m/ecc)
- **Use when:** reviewing a router/switch configuration before you deploy it. Flags dangerous commands, risky defaults and drift.
- **Cost:** free; instructions only.

### network-interface-health (affaan-m/ecc)
- **Use when:** diagnosing interface errors, drops, CRCs, duplex mismatches, flapping or speed-negotiation issues. Read-only diagnostics.
- **Cost:** free.

### network-bgp-diagnostics (affaan-m/ecc)
- **Use when:** troubleshooting BGP neighbor state, route exchange and prefix problems. Diagnostics only — it reads and reasons, it doesn't push config.
- **Cost:** free.

### dns-management (bagelhole)
- **Use when:** configuring DNS zones and records — self-hosted (BIND/Knot/CoreDNS) or managed (Route53, Cloud DNS).
- **Cost:** free; the DNS software is free, a managed provider is the user's existing account if any.

### firewall-config (bagelhole)
- **Use when:** host or cloud firewall rules and network segmentation — iptables, nftables, ufw, cloud security groups.
- **Needs:** root on the host. **Quirk:** a firewall change can lock you out; the router backs up rules and verifies reachability before committing (change-safety rule). **Cost:** free.

### ssl-tls-management (bagelhole)
- **Use when:** certificates and HTTPS config. **Free path:** Let's Encrypt / step-ca and the OS trust store; no paid CA. **Cost:** free.

### vpn-setup (bagelhole)
- **Use when:** secure remote access or site-to-site links. **Free path:** WireGuard or OpenVPN, self-hosted. **Cost:** free.

---

## Server management

### linux-administration (bagelhole)
- **Use when:** day-to-day Linux admin — packages, services, users, processes, performance, systemd.
- **Cost:** free. Pairs with linux-hardening for the security pass.

### windows-server (bagelhole)
- **Use when:** Windows Server administration — roles and features, Active Directory, IIS, PowerShell automation.
- **Cost:** free (uses built-in Windows tooling). Pairs with windows-hardening.

### ssh-configuration (bagelhole)
- **Use when:** configuring SSH server/client, keys, tunnels, and `sshd_config` safely.
- **Quirk:** always keep the current session open and test a second login before closing it when changing `sshd_config` (change-safety). **Cost:** free.

### webserver-configuration (dolutech)
- **Use when:** configuring Nginx, Apache, Traefik or Caddy — vhosts, TLS, reverse proxy, rate limits.
- **Cost:** free.

### backup-recovery (bagelhole)
- **Use when:** backup and restore strategy. **Free path:** restic, rsync, borg, filesystem/volume snapshots. **Cost:** free. Always test a restore, not just the backup.

### docker-patterns (affaan-m/ecc)
- **Use when:** Docker and Compose for services and local stacks; hardened container practices.
- **Cost:** free.

### kubernetes-patterns (affaan-m/ecc)
- **Use when:** Kubernetes workloads — resources, RBAC, probes, autoscaling, ConfigMap/Secret handling.
- **Cost:** free. For cluster hardening, pair with cis-benchmarks / the container-hardening guidance.

---

## Monitoring and incident response

### prometheus-grafana (bagelhole)
- **Use when:** metrics collection, dashboards and alerting. **Free path:** Prometheus, Grafana OSS, Alertmanager, Loki, OpenTelemetry — all self-hosted and free; skip Grafana Cloud/Datadog/New Relic paid tiers.
- **Quirk:** if the router starts a local Grafana to look at it, that uses port P (check it's free first). **Cost:** free.

### incident-response (bagelhole)
- **Use when:** a security or availability incident — detection, containment, eradication, recovery, and the write-up. Includes IOC-hunting and playbook references, framed for defenders responding on their own systems.
- **Cost:** free.

---

## Security management and hardening (defensive)

### linux-hardening (bagelhole)
- **Use when:** hardening a Linux server to a CIS-style baseline — SSH, users, firewall, kernel sysctl, file permissions, auditing.
- **Needs:** root. **Free path:** ufw/iptables, sysctl, auditd, libpam-pwquality — all standard distro packages. **Cost:** free.

### server-hardening (dolutech)
- **Use when:** a guided CIS-based hardening workflow that leans on fail2ban, Lynis, rkhunter and auditd. An alternative/companion to linux-hardening; passed the Gen Agent Trust Hub scan (SAFE).
- **Cost:** free; all tools from official repos.

### windows-hardening (bagelhole)
- **Use when:** hardening Windows to a security baseline — Group Policy, services, accounts, auditing, per CIS.
- **Cost:** free (built-in Windows tooling).

### cis-benchmarks (bagelhole)
- **Use when:** auditing and remediating against CIS benchmarks and reporting the compliance level. **Free path:** OpenSCAP, Lynis, the CIS-CAT community content where available. **Cost:** free.

### vulnerability-scanning (bagelhole)
- **Use when:** finding CVEs and misconfigurations **on your own systems** to fix them. **Free path:** OpenVAS/Greenbone, Trivy, Grype, nuclei, Lynis. Skip Nessus, Qualys, Rapid7, Tenable (the SKILL.md lists them for comparison only).
- **Scope:** authorized, own-system assessment — the router confirms scope first. **Cost:** free.

### dependency-scanning (bagelhole)
- **Use when:** checking project/package dependencies for known vulnerabilities. **Free path:** OWASP Dependency-Check, Grype, osv-scanner, `npm/pip/cargo audit`, GitHub Dependabot (free). Skip paid Snyk tiers.
- **Cost:** free.

### semgrep (trailofbits/skills) - new in 2.1
- **Use when:** a security scan of the user's own source code (SAST): before a code review or a release, or when asked to find bugs or vulnerabilities in a repository they own.
- **What it does:** detects the languages, picks rulesets (the official registry plus Trail of Bits, 0xdea and Decurity rules), shows the plan and waits for approval, runs the scans in parallel through its own `scripts/run-scans.sh`, and merges the results into one SARIF file in `./static_analysis_semgrep_N/`. It reports rulesets that failed or were skipped instead of hiding them.
- **Needs:** the Semgrep CLI (`pip install semgrep`, free; LGPL engine) and `uv` for its merge script (`pip install uv`). Network to fetch rulesets (registry and GitHub, no login).
- **Free path:** Semgrep CE only. The skill checks for Semgrep Pro first and, if it isn't there, continues with the free engine (no cross-file taint tracking; say so in the report). Never `semgrep login` or start a trial unless asked. It runs every command with `--metrics=off`, so nothing about the code is sent to Semgrep.
- **Scope:** the user's own code. **Adoption:** about 11K installs on skills.sh, from Trail of Bits. **Cost:** free.

### threat-modeling (bagelhole)
- **Use when:** design-time risk analysis with STRIDE — identify threats, rank risk, choose mitigations. Pure analysis, no tooling.
- **Cost:** free.

### sops-encryption (bagelhole)
- **Use when:** encrypting secrets and config at rest. **Free path:** Mozilla SOPS with age or PGP; a cloud KMS is optional. **Cost:** free.

---

## Prompts and token use (not part of the ops plan)

### writing-for-agents (mattpocock/skills)
- **Use when:** writing or tightening a skill, CLAUDE.md/AGENTS.md, or a prompt so it costs fewer tokens and triggers reliably. **Cost:** free.

### caveman (juliusbrussee/caveman)
- **Use when:** the user wants short replies to save output tokens. `/caveman` on, "normal mode" off. Keeps code, commands, paths, numbers and errors exact, and switches back to full prose for security warnings, irreversible actions and questions — so it won't clip a change-safety confirmation. **Cost:** free.

### ultracave (juliusbrussee/caveman)
- **Use when:** maximum compression. `/ultracave`; only the user can start it. **Cost:** free; costs no context until typed.

### find-skills (vercel-labs/skills) - new in 2.2
- **Use when:** the user asks whether a skill exists for a task. Searches skills.sh with `npx skills find`, prefers well-installed skills, and offers to install one only if the user agrees; suggest only free, defensive skills. The most installed skill on skills.sh (about 4.9M). **Cost:** free.

### handoff (mattpocock/skills) - new in 2.1
- **Use when:** the user types `/handoff [next goal]` to continue in a fresh session instead of dragging a long context along. Writes a compact handoff document (decisions, open items, file paths, suggested skills) and redacts keys and passwords, which matters after server work. **Cost:** free; costs no context until typed.

### context-budget (affaan-m/ecc) - new in 2.1
- **Use when:** the user asks how much context is left or what their skills, rules and MCP servers cost. Points to the agent's own meter; audits one install root only when asked. **Cost:** free.

---

## Maintenance

- Check for updates: `npx skills check`. Update: `npx skills update -g` (or without `-g` for a project install).
- Add a skill: install it, add an entry here with its cost and scope, and a selection rule in SKILL.md. Add only free, defensive skills.
- Remove a skill: `npx skills remove <name> -g -a <agent> -y`, then delete its entry here and the rule that names it.
- The agent picks up edits to these files without a restart.
