#!/usr/bin/env bash
#
# Unified skill kit uninstaller (version 2.2)
#
#   bash uninstall.sh --agent codex                  remove the kit's routers, rules block and settings
#   bash uninstall.sh --agent codex --module video   remove one module only (the rest keeps working)
#   bash uninstall.sh --agent codex --all            also remove the downloaded skills
#   bash uninstall.sh --dry-run                      show what would happen
#
# A skill is only removed when no other installed module needs it. Downloaded skills are removed
# through the skills CLI, which keeps a copy that another agent still uses.

if [ -z "${BASH_VERSION:-}" ]; then exec bash "$0" "$@"; fi

KIT_DIR="$(cd "$(dirname "$0")" && pwd)"
AGENT="claude-code"; PROJECT=0; DRY_RUN=0; ASSUME_YES=0; REMOVE_DOWNLOADS=0; WANT=""

while [ $# -gt 0 ]; do
  case "$1" in
    --agent) shift; AGENT="${1:-}" ;;
    --agent=*) AGENT="${1#--agent=}" ;;
    --module|--modules) shift; WANT="$WANT ${1:-}" ;;
    --module=*|--modules=*) WANT="$WANT ${1#*=}" ;;
    --all) REMOVE_DOWNLOADS=1 ;;
    --project) PROJECT=1 ;;
    --dry-run) DRY_RUN=1 ;;
    -y|--yes) ASSUME_YES=1 ;;
    -h|--help) sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) printf 'Unknown option: %s (try --help)\n' "$1" >&2; exit 2 ;;
  esac
  shift
done

# shellcheck source=lib/common.sh
. "$KIT_DIR/lib/common.sh" || { echo "lib/common.sh missing: run this from the unzipped kit folder" >&2; exit 1; }
normalize_agent
set_paths

INSTALLED="$(record_get modules)"
if [ -z "$INSTALLED" ]; then
  old="$(old_markers_in "$RULES_FILE" | tr '\n' ' ')"
  if [ -n "$old" ]; then
    say "$AGENT_LABEL has the separate kits from before 2.0 ($old), not the unified kit."
    say "Migrate first (bash install.sh --agent $AGENT), then uninstall what you don't want."
  else
    if [ "$PROJECT" -eq 1 ]; then say "The unified kit isn't installed for $AGENT_LABEL in this project."; else say "The unified kit isn't installed for $AGENT_LABEL."; fi
  fi
  exit 1
fi
PORT="$(record_get port)"; [ -n "$PORT" ] || PORT="$(block_port "$RULES_FILE" "$MARKER_START" "$MARKER_END")"; [ -n "$PORT" ] || PORT="$DEFAULT_PORT"
LEAN="$(record_get lean)"

REMOVE="$(printf '%s' "$WANT" | tr ',' ' ')"
for m in $REMOVE; do valid_module "$m" || { printf 'Unknown module: %s\n' "$m" >&2; exit 2; }; done
[ -z "$(printf '%s' "$REMOVE" | tr -d ' ')" ] && REMOVE="$INSTALLED"
KEEP=""
for m in $INSTALLED; do case " $REMOVE " in *" $m "*) ;; *) KEEP="$KEEP $m" ;; esac; done
KEEP="${KEEP# }"
REMOVE_REAL=""
for m in $INSTALLED; do case " $REMOVE " in *" $m "*) REMOVE_REAL="$REMOVE_REAL $m" ;; esac; done
REMOVE="${REMOVE_REAL# }"
[ -n "$REMOVE" ] || { say "None of those modules is installed (installed: $INSTALLED)."; exit 0; }

say "Unified skill kit: uninstall for $AGENT_LABEL"
item "Remove modules: $REMOVE"
[ -n "$KEEP" ] && item "Keep modules: $KEEP" || item "No modules left afterwards: the rules block and core skills go too"
[ "$REMOVE_DOWNLOADS" -eq 1 ] && item "Downloaded skills of the removed modules are removed too (unless a kept module uses them)"
if [ "$ASSUME_YES" -eq 0 ] && [ "$DRY_RUN" -eq 0 ]; then
  printf 'Continue? [y/N] '; ans=""
  if ! read -r ans 2>/dev/null </dev/tty; then read -r ans || ans=""; fi
  case "$ans" in y|Y|yes|Yes|YES) ;; *) say "Cancelled."; exit 1 ;; esac
fi

status=0

# Names still needed by the modules that stay.
needed=" "
for m in $KEEP; do needed="$needed$(module_downloads "$m" | tr '\n' ' ')$(module_locals "$m" | tr '\n' ' ')"; done
[ -n "$KEEP" ] && needed="$needed$(core_downloads | tr '\n' ' ')"

# 1. Routers and bundled skills: remove only an unchanged copy of the kit's version.
for m in $REMOVE; do
  for s in $(module_locals "$m"); do
    case "$needed" in *" $s "*) continue ;; esac
    dest="$SKILLS_DIR/$s"
    [ -e "$dest" ] || continue
    if diff -r "$KIT_DIR/modules/$m/skills/$s" "$dest" >/dev/null 2>&1; then
      run rm -rf "$dest" && [ "$DRY_RUN" -eq 0 ] && item "Removed $s"
    else
      item "Kept $dest: it differs from the kit's copy (you changed it, or it's from another version)."
    fi
  done
done

# 2. Downloaded skills (only with --all).
if [ "$REMOVE_DOWNLOADS" -eq 1 ]; then
  list=""
  for m in $REMOVE; do list="$list $(module_downloads "$m" | tr '\n' ' ')"; done
  [ -z "$KEEP" ] && list="$list $(core_downloads | tr '\n' ' ')"
  for s in $(printf '%s\n' $list | sort -u); do
    case "$needed" in *" $s "*) continue ;; esac
    # shellcheck disable=SC2086
    if run npx -y "$SKILLS_CLI" remove "$s" $SCOPE_ARG -a "$AGENT" -y </dev/null >/dev/null 2>&1; then
      [ "$DRY_RUN" -eq 0 ] && item "Removed $s"
    else
      item "Couldn't remove $s. Try: npx skills remove $s $SCOPE_ARG -a $AGENT"; status=1
    fi
  done
fi

# 3. Rules block: rewrite it for the modules that stay, or remove it.
if [ -f "$RULES_FILE" ] && has_unified_block "$RULES_FILE"; then
  tmpd="$(mktemp -d "${TMPDIR:-/tmp}/uskit.XXXXXX")" || exit 1
  if [ -n "$KEEP" ]; then render_block "$KEEP" "$PORT" > "$tmpd/block"; else : > "$tmpd/block"; fi
  rewrite_blocks "$RULES_FILE" "$tmpd/block" > "$tmpd/new"
  if [ "$DRY_RUN" -eq 1 ]; then
    [ -n "$KEEP" ] && item "[dry-run] rewrite the rules block for: $KEEP" || item "[dry-run] remove the rules block from $RULES_FILE"
  else
    mkdir -p "$BACKUP_ROOT" && cp "$RULES_FILE" "$BACKUP_ROOT/$(basename "$RULES_FILE")-$(stamp)"
    cat "$tmpd/new" > "$RULES_FILE" || status=1
    # A project rules file that only held the kit's block is deleted.
    if [ "$PROJECT" -eq 1 ] && ! grep -q '[^[:space:]]' "$RULES_FILE"; then rm -f "$RULES_FILE"; fi
    [ -n "$KEEP" ] && item "Rules block now covers: $KEEP" || item "Removed the rules block from $RULES_FILE"
  fi
  rm -rf "$tmpd"
fi

# 4. Token-saver settings the kit added (Claude Code). Values you changed stay.
if [ -n "$SETTINGS_FILE" ] && [ -f "$SETTINGS_FILE" ]; then
  files=""; for m in $REMOVE; do files="$files $KIT_DIR/modules/$m/lean.json"; done
  [ -z "$KEEP" ] && files="$files $KIT_DIR/core/lean.json"
  if command -v node >/dev/null 2>&1; then
    # shellcheck disable=SC2086
    st="$(node "$KIT_DIR/extras/merge-settings.js" status "$SETTINGS_FILE" $files 2>/dev/null)"
    case "$st" in 0\ of\ *|'') : ;;
      *) if [ "$DRY_RUN" -eq 1 ]; then
           # shellcheck disable=SC2086
           node "$KIT_DIR/extras/merge-settings.js" remove "$SETTINGS_FILE" $files --dry-run | sed 's/^/  [dry-run] /'
         else
           mkdir -p "$BACKUP_ROOT" && cp "$SETTINGS_FILE" "$BACKUP_ROOT/$(basename "$SETTINGS_FILE")-$(stamp)"
           # shellcheck disable=SC2086
           node "$KIT_DIR/extras/merge-settings.js" remove "$SETTINGS_FILE" $files | sed 's/^/  /' || status=1
           # Skills shared with a module that stays keep their entries.
           if [ -n "$KEEP" ] && [ "${LEAN:-0}" = "1" ]; then
             kf="$KIT_DIR/core/lean.json"; for m in $KEEP; do kf="$kf $KIT_DIR/modules/$m/lean.json"; done
             # shellcheck disable=SC2086
             node "$KIT_DIR/extras/merge-settings.js" apply "$SETTINGS_FILE" $kf >/dev/null 2>&1 || status=1
           fi
         fi ;;
    esac
  else
    item "Node.js not found: remove the kit's skillOverrides entries (and \"outputStyle\": \"Concise\" if nothing is left) from $SETTINGS_FILE yourself."
  fi
fi

# 5. Record.
if [ "$DRY_RUN" -eq 0 ]; then
  if [ -n "$KEEP" ]; then record_write "$KEEP" "$PORT" "${LEAN:-0}"; else rm -f "$RECORD_FILE"; fi
fi
[ -z "$KEEP" ] && item "Backups stay in $BACKUP_ROOT; delete that folder when you no longer need them."
exit $status
