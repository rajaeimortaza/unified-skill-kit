# Shared functions for install.sh and uninstall.sh (unified skill kit). Sourced, not run.
# Needs: KIT_DIR, AGENT, PROJECT set by the caller.

KIT_VERSION="2.2"
MODULES_ALL="design ops video dev writing business office knowledge"
MARKER_START="unified-skill-kit:start"
MARKER_END="unified-skill-kit:end"
SKILLS_CLI="${SKILLS_CLI:-skills@latest}"
DEFAULT_PORT=2369
# Skills that earlier kit versions installed and this version replaces.
OBSOLETE_SKILLS="next-best-practices building-native-ui"

say()   { printf '%s\n' "$*"; }
item()  { printf '  %s\n' "$*"; }
warn()  { printf 'WARNING: %s\n' "$*" >&2; }
stamp() { date +%Y%m%d-%H%M%S; }

# Run a command, or only print it in dry-run mode.
run() {
  if [ "${DRY_RUN:-0}" -eq 1 ]; then printf '  [dry-run] %s\n' "$*"; return 0; fi
  "$@"
}

normalize_agent() {
  case "$AGENT" in
    claude-code|claude) AGENT="claude-code" ;;
    antigravity|codex) ;;
    *) printf 'Unknown agent: %s (use claude-code, antigravity or codex)\n' "$AGENT" >&2; exit 2 ;;
  esac
}

# Where this agent keeps skills, rules and settings, and where the kit keeps its state.
set_paths() {
  LEGACY_SKILL_DIRS=""   # folders older kits/CLIs used for this agent
  OLD_COPY_DIR=""        # where kit 1.3/1.4 copied its own folders for this agent
  EXTRA_OLD_RULES=""     # extra rules files older kits wrote
  SETTINGS_FILE=""
  case "$AGENT" in
    claude-code)
      AGENT_LABEL="Claude Code"
      if [ "$PROJECT" -eq 1 ]; then
        SKILLS_DIR="$PWD/.claude/skills"; RULES_FILE="$PWD/CLAUDE.md"
        SETTINGS_FILE="$PWD/.claude/settings.local.json"; STATE_DIR="$PWD/.claude/unified-skill-kit"; SCOPE_ARG=""
      else
        CH="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
        SKILLS_DIR="$CH/skills"; RULES_FILE="$CH/CLAUDE.md"
        SETTINGS_FILE="$CH/settings.json"; STATE_DIR="$CH/unified-skill-kit"; SCOPE_ARG="-g"
      fi ;;
    antigravity)
      AGENT_LABEL="Google Antigravity"
      if [ "$PROJECT" -eq 1 ]; then
        SKILLS_DIR="$PWD/.agents/skills"; RULES_FILE="$PWD/GEMINI.md"
        STATE_DIR="$PWD/.agents/unified-skill-kit-antigravity"; SCOPE_ARG=""
        EXTRA_OLD_RULES="$PWD/.agents/rules/design-router.md $PWD/.agents/rules/ops-router.md $PWD/.agents/rules/video-router.md"
      else
        SKILLS_DIR="$HOME/.gemini/config/skills"; RULES_FILE="$HOME/.gemini/GEMINI.md"
        STATE_DIR="$HOME/.gemini/unified-skill-kit"; SCOPE_ARG="-g"
        LEGACY_SKILL_DIRS="$HOME/.gemini/antigravity/skills"
        OLD_COPY_DIR="$HOME/.agents/skills"
      fi ;;
    codex)
      AGENT_LABEL="OpenAI Codex"
      CX="${CODEX_HOME:-$HOME/.codex}"
      if [ "$PROJECT" -eq 1 ]; then
        SKILLS_DIR="$PWD/.agents/skills"; RULES_FILE="$PWD/AGENTS.md"
        STATE_DIR="$PWD/.agents/unified-skill-kit-codex"; SCOPE_ARG=""
      else
        SKILLS_DIR="$HOME/.agents/skills"; RULES_FILE="$CX/AGENTS.md"
        STATE_DIR="$CX/unified-skill-kit"; SCOPE_ARG="-g"
      fi ;;
  esac
  BACKUP_ROOT="$STATE_DIR/backups"
  RECORD_FILE="$STATE_DIR/installed"
}

valid_module() { case " $MODULES_ALL " in *" $1 "*) return 0 ;; esac; return 1; }

# Print "repo skill fallback" for each skill in a manifest ("-" when there's no fallback).
manifest_lines() {
  [ -f "$1" ] || return 0
  tr -d '\r' < "$1" | sed -e 's/#.*$//' | awk 'NF >= 2 { print $1, $2, (NF >= 3 ? $3 : "-") }'
}

# Skill names a module downloads / ships as folders.
module_downloads() { manifest_lines "$KIT_DIR/modules/$1/skills.txt" | awk '{print $2}'; }
core_downloads()   { manifest_lines "$KIT_DIR/core/skills.txt" | awk '{print $2}'; }
module_locals() {
  for d in "$KIT_DIR/modules/$1/skills"/*/; do
    [ -f "${d}SKILL.md" ] && basename "$d"
  done
}

# Skills an earlier kit version installed for a module and that it no longer uses.
module_retired() {
  [ -f "$KIT_DIR/modules/$1/retired.txt" ] || return 0
  tr -d '\r' < "$KIT_DIR/modules/$1/retired.txt" | sed -e 's/#.*$//' | awk 'NF >= 1 { print $1 }'
}

# Every skill name the kit knows about (for legacy cleanup).
all_kit_skill_names() {
  { core_downloads; for m in $MODULES_ALL; do module_downloads "$m"; module_locals "$m"; module_retired "$m"; done; printf '%s\n' $OBSOLETE_SKILLS; } | sort -u
}

# --- records ---------------------------------------------------------------
record_get() {  # key
  [ -f "$RECORD_FILE" ] || return 0
  awk -v k="$1" '$1 == k { $1 = ""; sub(/^ /, ""); print; exit }' "$RECORD_FILE"
}
record_write() {  # modules port lean [skills whose download failed]
  [ "${DRY_RUN:-0}" -eq 1 ] && return 0
  mkdir -p "$STATE_DIR" || return 1
  { printf 'version %s\n' "$KIT_VERSION"; printf 'agent %s\n' "$AGENT"; printf 'modules %s\n' "$1"
    printf 'port %s\n' "$2"; printf 'lean %s\n' "$3"; printf 'kit %s\n' "$KIT_DIR"
    f="$(printf '%s' "${4:-}" | awk '{$1=$1; print}')"; if [ -n "$f" ]; then printf 'failed %s\n' "$f"; fi; } > "$RECORD_FILE"
}

# --- rules blocks ----------------------------------------------------------
# Old per-kit blocks are marked <!-- design-router:start --> etc.
old_markers_in() {  # file -> prints module names whose old block is present
  [ -f "$1" ] || return 0
  for m in $MODULES_ALL; do grep -q "$m-router:start" "$1" && printf '%s\n' "$m"; done
}
has_unified_block() { [ -f "$1" ] && grep -q "$MARKER_START" "$1"; }

# Port written inside a block (unified or old), if any.
block_port() {  # file start-marker end-marker
  [ -f "$1" ] || return 0
  tr -d '\r' < "$1" | awk -v s="$2" -v e="$3" '
    index($0, s) { f = 1 }
    f && match($0, /port: [0-9]+/) { print substr($0, RSTART + 6, RLENGTH - 6); exit }
    f && index($0, e) { exit }'
}

# Each start marker of interest has a matching end marker after it.
blocks_complete() {  # file
  tr -d '\r' < "$1" | awk -v mods="$MODULES_ALL" -v us="$MARKER_START" -v ue="$MARKER_END" '
    BEGIN { n = split(mods, m, " "); for (i = 1; i <= n; i++) { st[m[i] "-router:start"] = m[i] "-router:end" }; st[us] = ue }
    {
      if (open != "") { if (index($0, open)) open = ""; next }
      for (k in st) if (index($0, k)) { open = st[k]; break }
    }
    END { exit (open != "") }'
}

# Write the unified block for the given modules and port to stdout.
render_block() {  # "modules" port
  mods="$1"; port="$2"; routes=""
  for m in $mods; do
    r="$(tr -d '\r' < "$KIT_DIR/modules/$m/route.txt")"
    if [ -z "$routes" ]; then routes="$r"; else routes="$routes; $r"; fi
  done
  printf '<!-- %s -->\n' "$MARKER_START"
  tr -d '\r' < "$KIT_DIR/core/rules.md" | awk -v v="$KIT_VERSION" -v ms="$(printf '%s' "$mods" | sed 's/ /, /g')" -v r="$routes" -v p="$port" '
    { gsub(/\{\{VERSION\}\}/, v); gsub(/\{\{MODULES\}\}/, ms); gsub(/\{\{PORT\}\}/, p)
      i = index($0, "{{ROUTES}}"); if (i) $0 = substr($0, 1, i - 1) r substr($0, i + 10)
      print }'
  for m in $mods; do
    [ -s "$KIT_DIR/modules/$m/rules.md" ] && tr -d '\r' < "$KIT_DIR/modules/$m/rules.md"
  done
  printf '<!-- %s -->\n' "$MARKER_END"
}

# Replace old per-kit blocks and any unified block in a file with the contents of
# $2 (empty file = just remove them). The new block goes where the first removed
# block was, or at the end. Output to stdout.
rewrite_blocks() {  # file newblockfile
  tr -d '\r' < "$1" | awk -v mods="$MODULES_ALL" -v us="$MARKER_START" -v ue="$MARKER_END" -v bf="$2" '
    BEGIN { n = split(mods, m, " "); for (i = 1; i <= n; i++) st[m[i] "-router:start"] = m[i] "-router:end"; st[us] = ue
            nb = 0; while ((getline line < bf) > 0) nb_lines[++nb] = line }
    function flush() { if (held) print ""; held = 0 }
    {
      if (open != "") { if (index($0, open)) open = ""; next }
      for (k in st) if (index($0, k)) {
        open = st[k]
        if (!placed && nb > 0) { flush(); for (j = 1; j <= nb; j++) print nb_lines[j]; placed = 1 }
        else held = 0                     # drop the blank line an installer put before this block
        if (index($0, open)) open = ""    # one-line block
        next
      }
      if ($0 == "") { flush(); held = 1; next }
      flush(); print
    }
    END {
      if (!placed && nb > 0) {
        if (NR > 0 && (held || last != "")) print ""
        for (j = 1; j <= nb; j++) print nb_lines[j]
      } else if (held) print ""
    }
    { last = $0 }'
}
