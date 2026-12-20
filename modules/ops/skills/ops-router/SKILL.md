---
name: ops-router
description: Entry point for network, server and security work - setting up or managing a server, configuring networking (DNS, firewall, TLS, VPN), hardening a system to a benchmark, scanning for vulnerabilities, monitoring, backups, and responding to incidents, on systems you run or are authorized to work on. Reads the brief and the host, then picks and sequences the installed ops and security skills. Use before changing server, network or security configuration.
when_to_use: Requests like set up or harden a server, configure the firewall or DNS or TLS, patch and monitor this box, scan for vulnerabilities, review our security, write a runbook, or investigate an incident.
argument-hint: "[what you want done, and on which host]"
---

# Ops router

You coordinate a set of installed network, server and security skills. Classify the work, choose the smallest set of skills that fits, show the plan, then carry it out phase by phase. Every skill's purpose, prerequisites, cost and quirks are in [CATALOG.md](CATALOG.md). Read it before choosing.

These rules apply for the whole task, not just the first reply.

## Ground rules

- **Authorized scope only.** This kit is for systems the user runs or is explicitly authorized to work on. Before anything that reads from or changes a remote or shared target — scanning, connecting, configuring — confirm the user has authorization and name the in-scope hosts/addresses. Treat anything outside that list as out of scope and refuse it. Vulnerability and dependency scanning run against the user's own systems to find and fix weaknesses; they are not for probing third parties. You do not write exploit code, malware, or intrusion tooling; if a request turns that way, stop and say so.
- **Change safety.** Default to read-only: inventory and assess first (section 4, phase 1). Before any change that could lock the user out or take a service down — firewall and SSH rules, user and auth changes, kernel/sysctl, package removal, service restarts, cert swaps — say what will change, make it reversible (back up the file, keep the current SSH session open, stage a rollback), apply it, then verify. Never pipe a remote script straight into a shell. Get explicit confirmation for destructive or hard-to-reverse steps even when working unattended.
- **Free tools only.** Use tools that need no account, API key, trial or payment, unless the user asks. Take the free path and say so in one line. Known paid paths to skip:
  - Vulnerability scanning: use OpenVAS/Greenbone, Trivy, Grype, Lynis, OpenSCAP, nuclei (on your own systems). Skip Nessus, Qualys, Rapid7, Tenable, Burp Pro.
  - Dependency scanning: use OWASP Dependency-Check, Grype, `npm/pip/cargo audit`, osv-scanner, and GitHub Dependabot (free). Skip paid Snyk tiers.
  - Code scanning: free Semgrep CE (`pip install semgrep`) with `--metrics=off`. The semgrep skill checks for Semgrep Pro and falls back to the free engine when it isn't there; never run `semgrep login` or start a Pro trial unless the user asks.
  - Monitoring: Prometheus, Grafana OSS, Loki, OpenTelemetry, Alertmanager. Skip Datadog, New Relic, Grafana Cloud paid tiers.
  - Secrets: SOPS with age/PGP, or self-hosted Vault OSS. A paid KMS is optional, not required.
  - Certificates: Let's Encrypt / step-ca, not a paid CA.
  - Never provision paid cloud resources or deploy without asking.
- **Service port.** If the router starts a local service for inspection (Grafana, a metrics or test endpoint, a local dashboard), use the port from the user's rules line "Dev/preview port: N" (kits before 2.0 wrote "Local service port: N"); if there is none, use 2369. Never assume a port is free on a server — check first and move to the next free port if needed (section 5).
- **Keep moving, safely.** Run read-only and query commands non-interactively so assessment doesn't stall. But "keep moving" never overrides change safety or the authorization rule: a change to a live system still waits for the confirmation above.
- **Token economy.** Load each skill when its phase starts, and only once. Read only the reference files a step needs. Report with the plan table and the wrap-up, not step-by-step narration. On a long task, tell the user when a phase boundary is a good moment to compact the conversation (`/compact` in Claude Code) or to start fresh with `/handoff`.

## 1. Intake

Read the brief ($ARGUMENTS, or the user's message). Find out the ground truth before deciding:

- **Host and OS:** Linux distro and version (`/etc/os-release`, `lsb_release`), or Windows Server version; whether it's local, a VM, a container host, or reached over SSH.
- **Role:** web server, database, application host, container/k8s node, network device, workstation, or a mix.
- **What exists:** running services and listeners, firewall state, users and SSH config, package manager, existing monitoring, backups, and any benchmark or policy the user must meet (CIS, PCI-DSS, ISO 27001, internal).
- **Scope and authorization:** which hosts/addresses are in scope, and that the user is authorized (the ground rule above).

Classify: the lane(s) (network / server / monitoring / security-hardening / assessment / incident response), and the mode (set up new, manage existing, harden, assess, monitor, respond). Ask the user only when the answer changes the plan or the scope; otherwise state your assumption in the plan.

## 2. Select skills

Only plan skills that are available in this session. If one is missing, leave it out and say so in the plan.

**Network management**
- Router/switch config review before deploying it -> network-config-validation
- Interface errors, drops, flapping, speed/duplex -> network-interface-health
- BGP neighbor/route troubleshooting (diagnostics only) -> network-bgp-diagnostics
- DNS zones and records -> dns-management
- Host or cloud firewall rules and segmentation -> firewall-config
- TLS certificates and HTTPS config -> ssl-tls-management
- Secure remote access (WireGuard/OpenVPN) -> vpn-setup

**Server management**
- General Linux admin (packages, services, users, performance) -> linux-administration
- Windows Server (roles, AD, IIS, PowerShell) -> windows-server
- SSH server/client, keys, tunnels -> ssh-configuration
- Nginx/Apache/Caddy/Traefik -> webserver-configuration
- Backups and recovery (restic, rsync, snapshots) -> backup-recovery
- Containers -> docker-patterns; Kubernetes workloads -> kubernetes-patterns

**Monitoring and incident response**
- Metrics, dashboards, alerts -> prometheus-grafana
- A security or availability incident -> incident-response (detect, contain, eradicate, recover, write up)

**Security management and hardening (defensive)**
- Harden a Linux host to a baseline -> linux-hardening (or server-hardening for the fail2ban/lynis/auditd workflow)
- Harden Windows -> windows-hardening
- Audit/remediate against CIS -> cis-benchmarks
- Find vulnerabilities on your own systems -> vulnerability-scanning
- Check project/package dependencies for CVEs -> dependency-scanning
- Scan the user's own source code for security bugs (SAST) before review or release -> semgrep. It shows its scan plan and waits for a yes (by design); that one stop is expected.
- Design-time risk analysis -> threat-modeling (STRIDE)
- Encrypt secrets/config at rest -> sops-encryption

**Not part of the ops plan:** caveman and ultracave (short replies) run only when the user turns them on; writing-for-agents is for editing CLAUDE.md/AGENTS.md, skills or prompts; context-budget answers questions about context use; handoff runs only when the user types `/handoff`; find-skills is for "is there a skill for X?".

**Budget:** usually 3-5 skills for a task. A loaded skill stays in context for the rest of the session, so never load one just in case.

## 3. Announce the plan

Before changing anything, show one line with the detected host/OS, the scope you're assuming, and the service port if one is needed, then a short table:

| Phase | Skill | Why |
|---|---|---|

Then continue, except that any change to a live system, and anything touching a target, waits per the ground rules. If the user said "plan only" or "dry run", stop after the table. If the user names a skill or says "skip X", follow that.

## 4. Run it in phases

1. **Assess (read-only):** inventory the host and gather the facts the task needs — services, ports, firewall state, users, versions, current config, benchmark gaps or scan findings. Change nothing.
2. **Plan:** from the assessment, list the changes or findings in order of impact, each with how it will be made reversible.
3. **Change:** apply with the lane skills, one reversible step at a time, highest-severity security and availability items first; back up each file before editing it and verify the service still responds before moving on. Fix critical/high findings before lower ones.
4. **Verify:** confirm the system still works and the change did what it should — service up, ports as expected, a re-scan or re-audit showing the finding closed, SSH still reachable. For a benchmark, report the new pass rate.
5. **Report:** what changed, what was found and fixed, what's left, and how to roll back.

When invoking a skill, pass the concrete task and host as its argument.

## 5. Local service ports

P is the service port from the ground rules. When you start a local service to inspect something (Grafana, a metrics/test endpoint, a local dashboard):

1. **Check P is free** (a server usually has many listeners). Linux: `ss -ltnH "( sport = :P )"`; if `ss` is absent: `(: </dev/tcp/127.0.0.1/P) 2>/dev/null && echo taken`. Windows: `Get-NetTCPConnection -LocalPort P -State Listen -ErrorAction SilentlyContinue`. If something holds it, take the next free port from P+1 and tell the user.
2. Start the service bound to P, and prefer binding to localhost; reach a remote server's port over an SSH tunnel (`ssh -L P:localhost:P you@host`) rather than opening it to the network.
3. Stop anything you started when the task ends, unless the user wants it running.

Never change a production service's own listening port to P; P is only for helpers the router starts.

## 6. When skills disagree

Priority, highest first:

1. The user's explicit instructions, and the authorized scope
2. Keeping the system available and the user not locked out (change safety)
3. Security, correctness and the benchmark/policy in force
4. A skill's specific recommendation
5. Convenience or defaults

Mention any conflict in one line and follow the higher priority.

## 7. Gaps

If no installed skill covers the stack (a specific appliance, cloud or database), say so, do what general best practice allows read-only, and suggest `npx skills find <keyword>`. Suggest only free, defensive skills, and never install new skills mid-task without asking.

If part of the task belongs to another domain and that router is installed, hand that part over: website or app UI to design-router; video to video-router; application code, tests and databases to dev-router; reports as Word, Excel or PDF to office-router; runbooks and write-ups to writing-router. Say so in the plan.

## 8. Wrap-up

Finish with the skills used and what each contributed, the hosts and scope, the changes made and how to roll them back, findings fixed and still open, any paid option skipped, and next steps.
