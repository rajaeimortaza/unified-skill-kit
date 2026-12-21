#!/usr/bin/env bash
#
# Unified skill kit installer (version 2.2): eight modules in one kit,
# for Claude Code, Google Antigravity and OpenAI Codex.
# For macOS, Linux (including Ubuntu Server), WSL and Git Bash on Windows.
#
#   bash install.sh                               install or upgrade for Claude Code
#   bash install.sh --agent antigravity           ... for Google Antigravity
#   bash install.sh --agent codex                 ... for OpenAI Codex
#   bash install.sh --modules ops                 only these modules (design, ops, video, dev, writing, business, office, knowledge)
#   bash install.sh --dry-run                     show what would happen, change nothing
#   bash install.sh --check                       report what is installed
#
# Run it once per agent. It finds the separate design/ops/video kits (1.x) and migrates them:
# one rules block instead of three, one port, the routers updated in place.

if [ -z "${BASH_VERSION:-}" ]; then exec bash "$0" "$@"; fi

KIT_DIR="$(cd "$(dirname "$0")" && pwd)"
AGENT="claude-code"; PROJECT=0
DRY_RUN=0; ASSUME_YES=0; CHECK_ONLY=0; LOCAL_ONLY=0; RULES=1; COPY_ARG=""
WANT_MODULES=""; PORT=""; PORT_SET=0; LEAN=0

usage() {
  cat <<'EOF'
Usage: bash install.sh [options]

Installs the unified skill kit for one agent, or upgrades/migrates an existing install:
  - core skills: writing-for-agents, caveman, ultracave, handoff, context-budget,
    find-skills (always)
  - the modules you choose, each with its router and its skills:
      design (website/app UI)        ops (network, server, defensive security)
      video (production, editing)    dev (planning, tests, debugging, review, databases)
      writing (articles, copy, resumes)   business (marketing, sales, pricing, launch)
      office (Word, Excel, PowerPoint, PDF)   knowledge (research, learning, Obsidian notes)
  - one rules block in the agent's rules file: which router to use, one port,
    "free tools only", and the safety rules of the chosen modules
Separate kits from before 2.0 (design-router, ops-router, video-router) are detected
and migrated: their three rules blocks become one, their port is kept.

Options:
  --agent NAME        claude-code (default), antigravity or codex
  --modules LIST      comma-separated, e.g. design,dev,writing. Adds to what is
                      already installed. With nothing installed yet you're asked
                      (Enter = all); with --yes the default is all modules.
                      To remove a module, use uninstall.sh --module NAME.
  --port N            Port for local dev servers, previews and helpers (1024-65535).
                      Default: the port already in your rules, otherwise 2369
  --lean              Token-saver profile (Claude Code only): skills under the routers are
                      listed by name only, and the Concise output style is turned on
  --project           Install into the current project instead of your home folder
  --copy              Copy downloaded skills instead of linking them
  --local-only        Install only what ships in this kit (routers, bundled skills,
                      rules); download nothing
  --no-rules          Don't touch the rules file
  --dry-run           Show every step without changing anything
  -y, --yes           Don't ask questions
  --check             Report what is installed and exit
  -h, --help          Show this help

Where things go:
  claude-code  skills ~/.claude/skills      rules ~/.claude/CLAUDE.md
  antigravity  skills ~/.gemini/config/skills   rules ~/.gemini/GEMINI.md
  codex        skills ~/.agents/skills      rules ~/.codex/AGENTS.md (or $CODEX_HOME)
Backups of anything replaced: <agent folder>/unified-skill-kit/backups/

Environment: SKILLS_CLI (default skills@latest), CLAUDE_CONFIG_DIR, CODEX_HOME,
GITHUB_TOKEN (raises GitHub rate limits), DISABLE_TELEMETRY=1
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --agent) [ $# -ge 2 ] || { echo "--agent needs a name" >&2; exit 2; }; shift; AGENT="$1" ;;
    --agent=*) AGENT="${1#--agent=}" ;;
    --modules|--module) [ $# -ge 2 ] || { echo "--modules needs a list, e.g. design,video" >&2; exit 2; }; shift; WANT_MODULES="$WANT_MODULES $1" ;;
    --modules=*|--module=*) WANT_MODULES="$WANT_MODULES ${1#*=}" ;;
    --port) [ $# -ge 2 ] || { echo "--port needs a number, e.g. --port 2369" >&2; exit 2; }; shift; PORT="$1"; PORT_SET=1 ;;
    --port=*) PORT="${1#--port=}"; PORT_SET=1 ;;
    --lean) LEAN=1 ;;
    --project) PROJECT=1 ;;
    --copy) COPY_ARG="--copy" ;;
    --local-only|--router-only) LOCAL_ONLY=1 ;;
    --no-rules|--no-claude-md) RULES=0 ;;
    --dry-run) DRY_RUN=1 ;;
    -y|--yes) ASSUME_YES=1 ;;
    --check) CHECK_ONLY=1 ;;
    -h|--help) usage; exit 0 ;;
    *) printf 'Unknown option: %s\n\n' "$1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done

# shellcheck source=lib/common.sh
. "$KIT_DIR/lib/common.sh" || { echo "lib/common.sh missing: run this from the unzipped kit folder" >&2; exit 1; }
normalize_agent
set_paths

if [ "$LEAN" -eq 1 ] && [ "$AGENT" != "claude-code" ]; then
  echo "--lean changes Claude Code settings; $AGENT_LABEL has no equivalent. Run without it." >&2
  exit 2
fi

confirm() {
  [ "$ASSUME_YES" -eq 1 ] || [ "$DRY_RUN" -eq 1 ] && return 0
  printf '%s [y/N] ' "$1"
  ans=""
  if ! read -r ans 2>/dev/null </dev/tty; then read -r ans || ans=""; fi
  case "$ans" in y|Y|yes|Yes|YES) return 0 ;; *) return 1 ;; esac
}

node_ok() {
  if ! command -v node >/dev/null 2>&1; then
    warn "Node.js isn't installed. Install Node 22.20 or later (docs/GUIDE.md, 'Before you start') and run this again."; return 1
  fi
  ver="$(node -v 2>/dev/null)"; ver="${ver#v}"; major="${ver%%.*}"; rest="${ver#*.}"; minor="${rest%%.*}"
  case "$major$minor" in ''|*[!0-9]*) warn "Couldn't read the Node.js version ($ver); continuing anyway."; return 0 ;; esac
  if [ "$major" -lt 22 ] || { [ "$major" -eq 22 ] && [ "$minor" -lt 20 ]; }; then
    warn "Node.js $ver found, but the skills CLI needs 22.20 or later. Update Node (docs/GUIDE.md) and run this again."; return 1
  fi
  command -v npx >/dev/null 2>&1 || { warn "npx isn't available. It ships with Node.js; reinstall Node."; return 1; }
}

skill_present() { [ -f "$SKILLS_DIR/$1/SKILL.md" ]; }
codex_uses_agents_dir() {  # does Codex (global) have a kit block, old or new?
  f="${CODEX_HOME:-$HOME/.codex}/AGENTS.md"
  [ -f "$f" ] && { grep -q "$MARKER_START" "$f" || [ -n "$(old_markers_in "$f")" ]; }
}

# ---------------------------------------------------------------------------
# What is installed already?

RECORDED="$(record_get modules)"
OLD_FOUND="$(old_markers_in "$RULES_FILE" | tr '\n' ' ')"
for f in $EXTRA_OLD_RULES; do OLD_FOUND="$OLD_FOUND $(old_markers_in "$f" | tr '\n' ' ')"; done
OLD_FOUND="$(printf '%s\n' $OLD_FOUND | sort -u | tr '\n' ' ')"; OLD_FOUND="${OLD_FOUND% }"

check_install() {
  say "Unified skill kit $KIT_VERSION for $AGENT_LABEL"
  say "Skills: $SKILLS_DIR"
  mods="$RECORDED"
  if [ -z "$mods" ]; then
    if [ -n "$OLD_FOUND" ]; then
      say "Not installed yet. Found separate kits from before 2.0: $OLD_FOUND. Run: bash install.sh --agent $AGENT"
    else
      say "Not installed. Run: bash install.sh --agent $AGENT"
    fi
    return 1
  fi
  say "Modules: $mods"
  missing=0; stale=0
  last_failed=" $(record_get failed) "
  # A download that failed on the last run but left an older copy in place is "stale", not "ok".
  dl_line() {  # skill label
    if ! skill_present "$1"; then item "MISSING  $1   ($2)"; missing=$((missing + 1))
    else case "$last_failed" in
      *" $1 "*) item "stale    $1   ($2; the last update failed, an older copy is in use)"; stale=$((stale + 1)) ;;
      *) item "ok       $1   ($2)" ;;
    esac; fi
  }
  for s in $(core_downloads); do dl_line "$s" core; done
  for m in $mods; do
    for s in $(module_downloads "$m"); do dl_line "$s" "$m"; done
    for s in $(module_locals "$m"); do
      if skill_present "$s"; then item "ok       $s   ($m, from the kit)"; else item "MISSING  $s   ($m, from the kit)"; missing=$((missing + 1)); fi
    done
  done
  for s in $OBSOLETE_SKILLS; do
    [ -e "$SKILLS_DIR/$s" ] && item "old      $s   (replaced upstream; bash install.sh removes it)"
  done
  for m in $mods; do
    for s in $(module_retired "$m"); do
      [ -e "$SKILLS_DIR/$s" ] && item "old      $s   ($m; no longer used, bash install.sh removes it)"
    done
  done
  if has_unified_block "$RULES_FILE"; then
    item "ok       rules block, port $(block_port "$RULES_FILE" "$MARKER_START" "$MARKER_END") ($RULES_FILE)"
  else
    item "MISSING  rules block in $RULES_FILE"; missing=$((missing + 1))
  fi
  [ -n "$OLD_FOUND" ] && item "old      rules blocks from the separate kits still present: $OLD_FOUND (bash install.sh merges them)"
  if [ "$AGENT" = "codex" ] && [ "$PROJECT" -eq 0 ] && [ -s "${CODEX_HOME:-$HOME/.codex}/AGENTS.override.md" ]; then
    item "NOTE     ${CODEX_HOME:-$HOME/.codex}/AGENTS.override.md exists; Codex reads it instead of AGENTS.md, so the rules block is ignored"
  fi
  if [ "$AGENT" = "antigravity" ] && [ -n "$LEGACY_SKILL_DIRS" ]; then
    for d in $LEGACY_SKILL_DIRS; do
      n=0; for s in $(all_kit_skill_names); do { [ -e "$d/$s" ] || [ -L "$d/$s" ]; } && n=$((n + 1)); done
      [ "$n" -gt 0 ] && item "old      $n kit skills in the legacy folder $d (bash install.sh moves them to backups)"
    done
  fi
  if [ -n "$SETTINGS_FILE" ] && [ -f "$SETTINGS_FILE" ] && command -v node >/dev/null 2>&1; then
    files="$KIT_DIR/core/lean.json"; for m in $mods; do files="$files $KIT_DIR/modules/$m/lean.json"; done
    # shellcheck disable=SC2086
    item "info     token-saver profile: $(node "$KIT_DIR/extras/merge-settings.js" status "$SETTINGS_FILE" $files 2>/dev/null) entries set"
  fi
  if [ "$missing" -eq 0 ] && [ "$stale" -eq 0 ]; then say "Everything is installed."; return 0; fi
  if [ "$missing" -eq 0 ]; then
    say "Everything is installed, but $stale skill(s) couldn't be updated on the last run (see 'stale'); they still work. Run bash install.sh again later, or see docs/GUIDE.md, Troubleshooting."
    return 0
  fi
  say "$missing item(s) missing. Run: bash install.sh --agent $AGENT"
  return 1
}

if [ "$CHECK_ONLY" -eq 1 ]; then check_install; exit $?; fi

# ---------------------------------------------------------------------------
# Modules: what is installed + what was found from the old kits + what was asked for.

ASKED="$(printf '%s' "$WANT_MODULES" | tr ',' ' ')"
for m in $ASKED; do valid_module "$m" || { printf 'Unknown module: %s (use: %s)\n' "$m" "$(printf '%s' "$MODULES_ALL" | tr ' ' ',')" >&2; exit 2; }; done
MODULES=""
for m in $MODULES_ALL; do
  case " $RECORDED $OLD_FOUND $ASKED " in *" $m "*) MODULES="$MODULES $m" ;; esac
done
MODULES="${MODULES# }"
if [ -z "$MODULES" ] && [ "$ASSUME_YES" -eq 0 ] && [ "$DRY_RUN" -eq 0 ] && { : </dev/tty; } 2>/dev/null; then
  printf 'Modules to install, comma-separated (%s) [all]: ' "$(printf '%s' "$MODULES_ALL" | tr ' ' ',')"
  ans=""; read -r ans </dev/tty || ans=""
  for m in $(printf '%s' "$ans" | tr ',' ' '); do
    valid_module "$m" || { printf 'Unknown module: %s\n' "$m" >&2; exit 2; }
  done
  for m in $MODULES_ALL; do case " $(printf '%s' "$ans" | tr ',' ' ') " in *" $m "*) MODULES="$MODULES $m" ;; esac; done
  MODULES="${MODULES# }"
fi
[ -z "$MODULES" ] && MODULES="$MODULES_ALL"

# Port: --port, else the unified block, else the old blocks, else ask / 2369.
PORT_NOTE=""
if [ "$PORT_SET" -eq 0 ]; then
  PORT="$(block_port "$RULES_FILE" "$MARKER_START" "$MARKER_END")"
  if [ -z "$PORT" ] && [ -n "$OLD_FOUND" ]; then
    seen=""
    for m in $MODULES_ALL; do
      p="$(block_port "$RULES_FILE" "$m-router:start" "$m-router:end")"
      for f in $EXTRA_OLD_RULES; do [ -z "$p" ] && p="$(block_port "$f" "$m-router:start" "$m-router:end")"; done
      [ -n "$p" ] && seen="$seen $m=$p" && [ -z "$PORT" ] && PORT="$p"
    done
    n="$(printf '%s\n' $seen | sed 's/.*=//' | sort -u | wc -l | tr -d ' ')"
    [ "$n" -gt 1 ] && PORT_NOTE="The separate kits used different ports ($seen ); keeping $PORT. Use --port to pick another."
  fi
  if [ -z "$PORT" ]; then
    PORT="$DEFAULT_PORT"
    if [ "$ASSUME_YES" -eq 0 ] && [ "$DRY_RUN" -eq 0 ] && { : </dev/tty; } 2>/dev/null; then
      printf 'Port for local dev servers, previews and helpers (1024-65535; this machine may already use some) [%s]: ' "$DEFAULT_PORT"
      ans=""; read -r ans </dev/tty || ans=""
      [ -n "$ans" ] && PORT="$ans"
    fi
  fi
fi
case "$PORT" in ''|*[!0-9]*) printf 'The port must be a number from 1024 to 65535 (got "%s").\n' "$PORT" >&2; exit 2 ;; esac
PORT=$((10#$PORT))
if [ "$PORT" -lt 1024 ] || [ "$PORT" -gt 65535 ]; then printf 'The port must be a number from 1024 to 65535 (got %s).\n' "$PORT" >&2; exit 2; fi

# Token-saver: asked for, recorded, or found from the old kits' --lean.
LEAN_NOTE=""
if [ "$AGENT" = "claude-code" ] && [ "$LEAN" -eq 0 ]; then
  if [ "$(record_get lean)" = "1" ]; then LEAN=1; LEAN_NOTE="kept from your last install"
  elif [ -n "$OLD_FOUND" ] && [ -f "$SETTINGS_FILE" ] && command -v node >/dev/null 2>&1; then
    # If any of the separate kits was installed with --lean, keep the profile for all modules.
    for m in $OLD_FOUND; do
      st="$(node "$KIT_DIR/extras/merge-settings.js" status "$SETTINGS_FILE" "$KIT_DIR/modules/$m/lean.json" 2>/dev/null)"
      set_n="${st%% of *}"; tot="${st##* of }"
      case "$set_n$tot" in ''|*[!0-9]*) continue ;; esac
      if [ "$tot" -gt 0 ] && [ $((set_n * 2)) -ge "$tot" ]; then LEAN=1; LEAN_NOTE="found from the separate kits"; break; fi
    done
  fi
fi

# ---------------------------------------------------------------------------
say "Unified skill kit installer (version $KIT_VERSION) for $AGENT_LABEL"
[ "$PROJECT" -eq 1 ] && say "Target: this project ($PWD)" || say "Target: all projects"
[ "$DRY_RUN" -eq 1 ] && say "Dry run: nothing will be changed."
say ""
if [ -n "$OLD_FOUND" ]; then
  say "Found the separate kits from before 2.0: $OLD_FOUND. They will be migrated:"
  item "their rules blocks become one block; their routers and skills are updated in place"
fi
say "Modules: $MODULES"
say "Skills folder: $SKILLS_DIR"
[ "$RULES" -eq 1 ] && say "Rules: $RULES_FILE (one block, port $PORT)"
[ -n "$PORT_NOTE" ] && warn "$PORT_NOTE"
[ "$LEAN" -eq 1 ] && say "Settings: $SETTINGS_FILE (token-saver profile${LEAN_NOTE:+, $LEAN_NOTE})"

NODE_READY=0
if [ "$LOCAL_ONLY" -eq 0 ]; then
  if node_ok; then NODE_READY=1; elif [ "$DRY_RUN" -eq 0 ]; then exit 1; fi
fi

if [ "$RULES" -eq 1 ] && [ -f "$RULES_FILE" ] && ! blocks_complete "$RULES_FILE"; then
  warn "$RULES_FILE has a kit start marker without its end marker. Fix or delete that block by hand, then run again. Nothing was changed."
  exit 1
fi

confirm "Continue?" || { say "Cancelled. Nothing was changed. (To skip this question, use --yes.)"; exit 1; }

OK_N=0; FAILED=""; UNVERIFIED=""; LOCAL_FAILED=""; OTHER_FAILED=0

# 1. Download skills (core + modules), each once.
if [ "$LOCAL_ONLY" -eq 0 ]; then
  say ""; say "Downloading skills (a few seconds each)"
  lines="$(manifest_lines "$KIT_DIR/core/skills.txt"; for m in $MODULES; do manifest_lines "$KIT_DIR/modules/$m/skills.txt"; done)"
  done_list=" "
  while read -r repo skill fallback <&3; do
    [ -n "$skill" ] || continue
    case "$done_list" in *" $skill "*) continue ;; esac
    done_list="$done_list$skill "
    say "-> $skill"
    # shellcheck disable=SC2086
    if run npx -y "$SKILLS_CLI" add "$repo" --skill "$skill" $SCOPE_ARG -a "$AGENT" -y $COPY_ARG </dev/null; then
      :
    elif [ "$fallback" != "-" ] && { warn "Installing $skill from $repo didn't work; trying $fallback."; run npx -y "$SKILLS_CLI" add "$fallback" --skill "$skill" $SCOPE_ARG -a "$AGENT" -y $COPY_ARG </dev/null; }; then
      :
    else
      FAILED="$FAILED $skill"; continue
    fi
    if [ "$DRY_RUN" -eq 0 ] && ! skill_present "$skill"; then UNVERIFIED="$UNVERIFIED $skill"; else OK_N=$((OK_N + 1)); fi
  done 3<<EOF
$lines
EOF
fi

# 2. Copy the routers and bundled skills that ship with the kit.
install_folder() {  # src dest label
  src="$1"; dest="$2"; label="$3"
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    if diff -r "$src" "$dest" >/dev/null 2>&1; then item "$label: up to date"; return 0; fi
    run mkdir -p "$BACKUP_ROOT" || return 1
    run mv "$dest" "$BACKUP_ROOT/$label-$(stamp)" || return 1
    [ "$DRY_RUN" -eq 0 ] && item "$label: previous copy saved in $BACKUP_ROOT"
  fi
  run mkdir -p "$(dirname "$dest")" || return 1
  run cp -R "$src" "$dest" || return 1
  [ "$DRY_RUN" -eq 0 ] && item "$label: installed"
  return 0
}
say ""; say "Installing the routers and bundled skills"
for m in $MODULES; do
  for s in $(module_locals "$m"); do
    install_folder "$KIT_DIR/modules/$m/skills/$s" "$SKILLS_DIR/$s" "$s" || LOCAL_FAILED="$LOCAL_FAILED $s"
  done
done

# 3. Skills that earlier kits installed and that no longer exist upstream, or that a
#    module being installed no longer uses (modules/<m>/retired.txt).
RETIRED=""
for m in $MODULES; do RETIRED="$RETIRED $(module_retired "$m" | tr '\n' ' ')"; done
for s in $OBSOLETE_SKILLS $RETIRED; do
  if [ -e "$SKILLS_DIR/$s" ] || [ -L "$SKILLS_DIR/$s" ]; then
    if [ "$DRY_RUN" -eq 1 ]; then item "[dry-run] remove $s (no longer used by the kit)"; continue; fi
    # shellcheck disable=SC2086
    [ "$NODE_READY" -eq 1 ] && npx -y "$SKILLS_CLI" remove "$s" $SCOPE_ARG -a "$AGENT" -y </dev/null >/dev/null 2>&1
    if [ -e "$SKILLS_DIR/$s" ] || [ -L "$SKILLS_DIR/$s" ]; then
      mkdir -p "$BACKUP_ROOT" && mv "$SKILLS_DIR/$s" "$BACKUP_ROOT/$s-$(stamp)" || OTHER_FAILED=1
    fi
    item "Removed $s (no longer used by the kit)"
  fi
done

# 4. Antigravity: clean up the folders kits 1.3/1.4 used before Antigravity moved its
#    global skills to ~/.gemini/config/skills.
if [ "$AGENT" = "antigravity" ] && [ "$PROJECT" -eq 0 ]; then
  for d in $LEGACY_SKILL_DIRS; do
    [ -d "$d" ] || continue
    moved=0
    for s in $(all_kit_skill_names); do
      if [ -e "$d/$s" ] || [ -L "$d/$s" ]; then
        if [ "$DRY_RUN" -eq 0 ]; then
          mkdir -p "$BACKUP_ROOT/legacy-antigravity-skills" && mv "$d/$s" "$BACKUP_ROOT/legacy-antigravity-skills/$s" || OTHER_FAILED=1
        fi
        moved=$((moved + 1))
      fi
    done
    [ "$moved" -gt 0 ] && item "Moved $moved kit skills out of the legacy folder $d (to $BACKUP_ROOT/legacy-antigravity-skills), so Antigravity doesn't list them twice"
  done
  if [ -n "$OLD_COPY_DIR" ] && [ -d "$OLD_COPY_DIR" ]; then
    olds=""
    for m in $MODULES_ALL; do for s in $(module_locals "$m"); do [ -e "$OLD_COPY_DIR/$s" ] && olds="$olds $s"; done; done
    if [ -n "$olds" ]; then
      if codex_uses_agents_dir; then
        item "Kept the kit folders in $OLD_COPY_DIR: Codex reads that folder too (run this installer with --agent codex to update them)"
      else
        for s in $olds; do
          if [ "$DRY_RUN" -eq 0 ]; then mkdir -p "$BACKUP_ROOT/old-copies" && mv "$OLD_COPY_DIR/$s" "$BACKUP_ROOT/old-copies/$s-$(stamp)" || OTHER_FAILED=1; fi
        done
        item "Moved the old kit folders from $OLD_COPY_DIR to $BACKUP_ROOT/old-copies (Antigravity no longer reads that folder globally)"
      fi
    fi
  fi
fi

# 5. Rules: one block instead of the separate kits' blocks.
if [ "$RULES" -eq 1 ]; then
  say ""; say "Updating $RULES_FILE"
  tmpd="$(mktemp -d "${TMPDIR:-/tmp}/uskit.XXXXXX")" || exit 1
  render_block "$MODULES" "$PORT" > "$tmpd/block"
  if [ -f "$RULES_FILE" ]; then rewrite_blocks "$RULES_FILE" "$tmpd/block" > "$tmpd/new"; else cat "$tmpd/block" > "$tmpd/new"; fi
  if [ -f "$RULES_FILE" ] && [ "$(tr -d '\r' < "$RULES_FILE")" = "$(cat "$tmpd/new")" ]; then
    item "Rules block is up to date (port $PORT)."
  elif [ "$DRY_RUN" -eq 1 ]; then
    item "[dry-run] write one rules block (modules: $MODULES; port $PORT)${OLD_FOUND:+, replacing the blocks of: $OLD_FOUND}"
  else
    mkdir -p "$(dirname "$RULES_FILE")" "$BACKUP_ROOT" || OTHER_FAILED=1
    [ -f "$RULES_FILE" ] && cp "$RULES_FILE" "$BACKUP_ROOT/$(basename "$RULES_FILE")-$(stamp)"
    if cat "$tmpd/new" > "$RULES_FILE"; then
      item "Wrote one rules block (modules: $MODULES; port $PORT)${OLD_FOUND:+; merged the blocks of: $OLD_FOUND}"
    else
      OTHER_FAILED=1; warn "Couldn't write $RULES_FILE."
    fi
  fi
  # Older Antigravity project installs kept their block in .agents/rules/<module>-router.md.
  for f in $EXTRA_OLD_RULES; do
    [ -f "$f" ] || continue
    [ -n "$(old_markers_in "$f")" ] || continue
    if [ "$DRY_RUN" -eq 1 ]; then item "[dry-run] remove the old block from $f"; continue; fi
    rewrite_blocks "$f" /dev/null > "$tmpd/x" && cat "$tmpd/x" > "$f"
    grep -q '[^[:space:]]' "$f" || rm -f "$f"
    item "Removed the old block from $f"
  done
  rm -rf "$tmpd"
  if [ "$AGENT" = "codex" ] && [ "$PROJECT" -eq 0 ] && [ -s "${CODEX_HOME:-$HOME/.codex}/AGENTS.override.md" ]; then
    warn "${CODEX_HOME:-$HOME/.codex}/AGENTS.override.md exists, so Codex ignores AGENTS.md. Copy the kit block into the override file, or remove the override."
  fi
fi

# 6. Token-saver profile (Claude Code).
if [ "$LEAN" -eq 1 ]; then
  say ""; say "Updating $SETTINGS_FILE (token-saver profile)"
  files="$KIT_DIR/core/lean.json"; for m in $MODULES; do files="$files $KIT_DIR/modules/$m/lean.json"; done
  if ! command -v node >/dev/null 2>&1; then
    warn "Node.js is needed to edit settings safely; skipped."; OTHER_FAILED=1
  elif [ "$DRY_RUN" -eq 1 ]; then
    # shellcheck disable=SC2086
    node "$KIT_DIR/extras/merge-settings.js" apply "$SETTINGS_FILE" $files --dry-run | sed 's/^/  [dry-run] /'
  else
    if [ -f "$SETTINGS_FILE" ]; then mkdir -p "$BACKUP_ROOT" && cp "$SETTINGS_FILE" "$BACKUP_ROOT/$(basename "$SETTINGS_FILE")-$(stamp)"; fi
    # Drop the name-only entries of retired skills (only where they still have the kit's value).
    if [ -f "$SETTINGS_FILE" ] && [ -n "$(printf '%s' "$RETIRED" | tr -d ' ')" ]; then
      tmpj="$(mktemp)"
      # shellcheck disable=SC2086
      node -e 'const o={};for(const s of process.argv.slice(1))o[s]="name-only";process.stdout.write(JSON.stringify({skillOverrides:o}))' $RETIRED > "$tmpj" &&
        node "$KIT_DIR/extras/merge-settings.js" remove "$SETTINGS_FILE" "$tmpj" >/dev/null 2>&1
      rm -f "$tmpj"
    fi
    # shellcheck disable=SC2086
    out="$(node "$KIT_DIR/extras/merge-settings.js" apply "$SETTINGS_FILE" $files 2>&1)" || { OTHER_FAILED=1; warn "Settings weren't changed."; }
    printf '%s\n' "$out" | sed 's/^/  /'
  fi
fi

record_write "$MODULES" "$PORT" "$LEAN" "$FAILED" || OTHER_FAILED=1

# ---------------------------------------------------------------------------
say ""; say "Summary"
if [ "$LOCAL_ONLY" -eq 0 ]; then
  [ "$DRY_RUN" -eq 1 ] && item "Skills that would be downloaded: $OK_N" || item "Skills downloaded: $OK_N"
  [ -n "$UNVERIFIED" ] && item "Installed but not found in $SKILLS_DIR:$UNVERIFIED (check: npx skills list $SCOPE_ARG -a $AGENT)"
  [ -n "$FAILED" ] && item "Failed:$FAILED (see which skills a repo offers: npx skills add <repo> --list)"
fi
[ -n "$LOCAL_FAILED" ] && item "Couldn't copy:$LOCAL_FAILED" || item "Routers and bundled skills: ok"
item "Modules: $MODULES"
[ "$RULES" -eq 1 ] && item "Port: $PORT"

if [ "$DRY_RUN" -eq 1 ]; then say ""; say "Dry run finished. Run without --dry-run to install."; exit 0; fi

say ""; say "Next:"
# An example request for the first installed module.
first_mod="${MODULES%% *}"
case "$first_mod" in
  design)    ex="plan only: landing page for a bakery" ;;
  ops)       ex="plan only: harden SSH on my Ubuntu server" ;;
  video)     ex="plan only: cut a 60-second highlight from interview.mp4" ;;
  dev)       ex="plan only: add password reset to this app" ;;
  writing)   ex="tailor resume.md to the job posting in job.txt" ;;
  business)  ex="plan only: launch plan and pricing for my app" ;;
  office)    ex="make an Excel budget with formulas from budget.csv" ;;
  knowledge) ex="research with sources: is SQLite fine for a small web app?" ;;
  *)         ex="plan only: <your task>" ;;
esac
others=""
for m in $MODULES; do [ "$m" = "$first_mod" ] || others="$others, $m-router"; done
others="${others#, }"
case "$AGENT" in
  claude-code) item "1. Start Claude Code (or /reload-skills in an open session) and type /skills."
               item "2. Try:  /$first_mod-router $ex" ;;
  antigravity) item "1. Restart Antigravity (or open a new conversation) so it loads the skills and GEMINI.md."
               item "2. Try:  Use the $first_mod-router skill: $ex" ;;
  codex)       item "1. Start a new Codex session so it loads the skills and AGENTS.md."
               item "2. Try:  \$$first_mod-router $ex" ;;
esac
[ -n "$others" ] && item "   Also installed: $others. Or just describe the task; the rules pick the router."
item "3. Check any time: bash install.sh --agent $AGENT --check"

if [ -n "$FAILED" ] || [ -n "$UNVERIFIED" ] || [ -n "$LOCAL_FAILED" ] || [ "$OTHER_FAILED" -ne 0 ]; then exit 1; fi
exit 0
