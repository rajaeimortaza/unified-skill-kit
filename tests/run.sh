#!/usr/bin/env bash
# Offline tests for the unified skill kit: fresh installs, modules, migration from the
# separate kits, updates from 2.0, shared skills and uninstalls, on all three agents.
# Downloads are simulated by tests/mockbin/npx, so no network is needed.
#   bash tests/run.sh            (exit code 0 when everything passes)
HERE="$(cd "$(dirname "$0")" && pwd)"
KIT="$(cd "$HERE/.." && pwd)"
T0="$(mktemp -d "${TMPDIR:-/tmp}/usk-tests.XXXXXX")"
trap 'rm -rf "$T0"' EXIT

# Git Bash on Windows (MSYS) makes `ln -s` copy the target unless native symlinks are
# turned on, so a skill link made by tests/mockbin/npx can be a plain copy there.
# linked() accepts a copy only on Windows; elsewhere it insists on a real symlink.
case "$(uname -s)" in MINGW*|MSYS*|CYGWIN*) IS_WINDOWS=1 ;; *) IS_WINDOWS=0 ;; esac
linked(){ [ -L "$1" ] || { [ "$IS_WINDOWS" = 1 ] && [ -e "$1" ]; }; }

# Fixtures: unzip, or Python's zipfile where unzip isn't installed (some Git Bash setups).
extract(){
  if command -v unzip >/dev/null 2>&1; then (cd "$2" && unzip -q "$1")
  elif command -v python3 >/dev/null 2>&1 && python3 -c 'import zipfile' 2>/dev/null; then python3 -m zipfile -e "$1" "$2"
  elif command -v python >/dev/null 2>&1; then python -m zipfile -e "$1" "$2"
  else echo "Need unzip or Python to unpack the test fixtures." >&2; return 1
  fi
}
for z in design-router-kit-1.4 ops-router-kit-1.0 video-router-kit-1.0 unified-skill-kit-2.0; do
  mkdir -p "$T0/fixtures/$z" && extract "$HERE/fixtures/$z.zip" "$T0/fixtures/$z" || { echo "missing or unreadable fixture $z.zip" >&2; exit 2; }
done
OLD_DESIGN=$(ls "$T0"/fixtures/design-router-kit-1.4/*/install.sh)
OLD_OPS=$(ls "$T0"/fixtures/ops-router-kit-1.0/*/install.sh)
OLD_VIDEO=$(ls "$T0"/fixtures/video-router-kit-1.0/*/install.sh)
KIT20=$(ls -d "$T0"/fixtures/unified-skill-kit-2.0/*/ | head -1)
PASS=0; FAIL=0
ok(){ PASS=$((PASS+1)); printf 'ok    %s\n' "$1"; }
bad(){ FAIL=$((FAIL+1)); printf 'FAIL  %s\n' "$1"; }
check(){ if eval "$2"; then ok "$1"; else bad "$1"; fi; }
ORIG_PATH="$PATH"
fresh(){ T="$(mktemp -d "$T0/run.XXXXXX")"; export HOME="$T/home"; mkdir -p "$HOME"; cd "$T" || exit 1
  unset CLAUDE_CONFIG_DIR CODEX_HOME; export MOCK_LOG="$T/log"; : > "$MOCK_LOG"; export MOCK_ERA=new
  export PATH="$HERE/mockbin:$ORIG_PATH"; C="$HOME/.claude"; G="$HOME/.gemini"; X="$HOME/.codex"; A="$HOME/.agents/skills"; }
nblocks(){ awk '/unified-skill-kit:start/{n++} END{print n+0}' "$1" 2>/dev/null || echo 0; }
noold(){ ! grep -qE "(design|ops|video)-router:start" "$1"; }
# Expected counts come from the manifests, so adding a skill doesn't need a test edit.
dl_names(){ for f in "$KIT/core/skills.txt" "$@"; do sed -e 's/#.*$//' "$f" | awk 'NF >= 2 { print $2 }'; done; }
all_names(){ dl_names $(for m in "$@"; do printf '%s ' "$KIT/modules/$m/skills.txt"; done)
  for m in "$@"; do for d in "$KIT/modules/$m/skills"/*/; do [ -f "${d}SKILL.md" ] && basename "$d"; done; done; }
count(){ sort -u | wc -l | tr -d ' '; }
MODS_ALL="design ops video dev writing business office knowledge"
ALL=$(all_names $MODS_ALL | count); ALL3=$(all_names design ops video | count); CORE_OPS=$(all_names ops | count)
DL_ALL=$(dl_names $(for m in $MODS_ALL; do printf '%s ' "$KIT/modules/$m/skills.txt"; done) | count)

echo "== A. fresh install, Claude Code, all modules"
fresh
out="$(bash "$KIT/install.sh" --dry-run 2>&1)"; rc=$?
check "dry-run exits 0 and creates nothing" '[ $rc -eq 0 ] && [ ! -e "$C" ]'
out="$(bash "$KIT/install.sh" --yes 2>&1)"; rc=$?
check "install exits 0" '[ $rc -eq 0 ]'
check "all $ALL skills present" "[ \$(ls -d \"\$C\"/skills/*/ | wc -l) -eq $ALL ]"
check "one block, port 2369, three routes" '[ "$(nblocks "$C/CLAUDE.md")" -eq 1 ] && grep -q "Dev/preview port: 2369\." "$C/CLAUDE.md" && grep -q "design-router; network" "$C/CLAUDE.md" && grep -q "ops-router; video" "$C/CLAUDE.md"'
check "ops and video rule lines present" 'grep -q "Ops, authorized scope only" "$C/CLAUDE.md" && grep -q "Video, never overwrite" "$C/CLAUDE.md"'
check "record written (all eight modules with --yes)" 'grep -q "^modules design ops video dev writing business office knowledge$" "$C/unified-skill-kit/installed"'
check "each skill downloaded once" '[ $(grep -c "add .* -g -a claude-code -y" "$MOCK_LOG") -eq $DL_ALL ]'
check "2.1 and 2.2 skills present, retired ones not" '[ -f "$C/skills/hyperframes/SKILL.md" ] && [ -f "$C/skills/semgrep/SKILL.md" ] && [ -f "$C/skills/modern-web-guidance/SKILL.md" ] && [ -f "$C/skills/handoff/SKILL.md" ] && [ ! -e "$C/skills/remotion-captions" ] && grep -q "unified skill kit 2.2" "$C/CLAUDE.md" && [ -f "$C/skills/dev-router/SKILL.md" ] && [ -f "$C/skills/find-skills/SKILL.md" ] && grep -q "office-router; research" "$C/CLAUDE.md" && grep -q "Business, real-world actions" "$C/CLAUDE.md" && grep -q "Writing, truthfulness" "$C/CLAUDE.md"'
sum=$(cksum < "$C/CLAUDE.md"); out="$(bash "$KIT/install.sh" --yes 2>&1)"
check "re-run is a no-op for rules and routers" '[ "$(cksum < "$C/CLAUDE.md")" = "$sum" ] && printf "%s" "$out" | grep -q "Rules block is up to date" && printf "%s" "$out" | grep -q "design-router: up to date"'
out="$(bash "$KIT/install.sh" --check 2>&1)"; rc=$?
check "--check passes" '[ $rc -eq 0 ] && printf "%s" "$out" | grep -q "Everything is installed"'

echo "== B. one module on a fresh Codex"
fresh
out="$(bash "$KIT/install.sh" --agent codex --modules ops --yes --port 2500 2>&1)"; rc=$?
check "codex ops-only install exits 0" '[ $rc -eq 0 ]'
check "ops + core only" "[ \$(ls -d \"\$A\"/*/ | wc -l) -eq $CORE_OPS ] && [ ! -e \"\$A/design-router\" ] && [ -f \"\$A/ops-router/SKILL.md\" ]"
check "block has ops route and rules only, port 2500" 'grep -q "ops-router" "$X/AGENTS.md" && ! grep -q "design-router\|video-router\|Video," "$X/AGENTS.md" && grep -q "Dev/preview port: 2500\." "$X/AGENTS.md"'
out="$(bash "$KIT/install.sh" --agent codex --modules video --yes 2>&1)"
check "adding video keeps ops and port" 'grep -q "^modules ops video$" "$X/unified-skill-kit/installed" && grep -q "ops-router; video" "$X/AGENTS.md" && grep -q "Dev/preview port: 2500\." "$X/AGENTS.md"'
bash "$KIT/install.sh" --agent codex --lean --yes >/dev/null 2>&1; check "--lean refused for codex" '[ $? -eq 2 ]'
bash "$KIT/install.sh" --modules games --yes >/dev/null 2>&1; check "unknown module refused" '[ $? -eq 2 ]'
for p in abc 80 70000; do bash "$KIT/install.sh" --yes --port "$p" >/dev/null 2>&1; check "port $p refused" '[ $? -eq 2 ]'; done

echo "== C. migration from the three separate kits on all three agents"
fresh
export MOCK_ERA=old
mkdir -p "$C" "$G" "$X"
printf '# My Claude notes\nAlways answer in Persian.\n' > "$C/CLAUDE.md"
printf 'My Gemini rules\n' > "$G/GEMINI.md"
printf 'My Codex notes\n' > "$X/AGENTS.md"
printf '{ "model": "opus" }\n' > "$C/settings.json"
bash "$OLD_DESIGN" --yes --port 2400 --lean >/dev/null 2>&1; r1=$?
bash "$OLD_OPS" --yes >/dev/null 2>&1; r2=$?
bash "$OLD_VIDEO" --yes >/dev/null 2>&1; r3=$?
for a in antigravity codex; do bash "$OLD_DESIGN" --agent $a --yes >/dev/null 2>&1; bash "$OLD_OPS" --agent $a --yes >/dev/null 2>&1; bash "$OLD_VIDEO" --agent $a --yes >/dev/null 2>&1; done
check "old kits installed (setup)" '[ $r1 -eq 0 ] && [ $r2 -eq 0 ] && [ $r3 -eq 0 ] && [ $(grep -c "router:start" "$C/CLAUDE.md") -eq 3 ] && [ $(grep -c "router:start" "$G/GEMINI.md") -eq 3 ] && [ $(grep -c "router:start" "$X/AGENTS.md") -eq 3 ]'
check "setup: old Antigravity links are in the legacy folder" 'linked "$G/antigravity/skills/frontend-design" && [ -d "$A/design-router" ]'
export MOCK_ERA=new
out="$(bash "$KIT/install.sh" --yes 2>&1)"; rc=$?
check "Claude Code migration exits 0" '[ $rc -eq 0 ]'
check "CLAUDE.md: one block, old blocks gone, user text kept" '[ "$(nblocks "$C/CLAUDE.md")" -eq 1 ] && noold "$C/CLAUDE.md" && head -2 "$C/CLAUDE.md" | grep -q "Always answer in Persian"'
check "design port 2400 kept, differing ports reported" 'grep -q "Dev/preview port: 2400\." "$C/CLAUDE.md" && printf "%s" "$out" | grep -q "used different ports"'
check "token-saver detected and kept" 'printf "%s" "$out" | grep -q "found from the separate kits" && node -e "const s=require(process.argv[1]);process.exit(s.outputStyle===\"Concise\" && s.model===\"opus\" && s.skillOverrides[\"studio-editing\"]===\"name-only\" ? 0 : 1)" "$C/settings.json"'
check "retired remotion-captions/render removed on migration" '[ ! -e "$C/skills/remotion-captions" ] && [ ! -e "$C/skills/remotion-render" ] && printf "%s" "$out" | grep -q "Removed remotion-captions" && ! node -e "const s=require(process.argv[1]);process.exit(\"remotion-render\" in s.skillOverrides ? 0 : 1)" "$C/settings.json"'
check "routers updated in place, old copies backed up" 'grep -q "Dev/preview port: N" "$C/skills/ops-router/SKILL.md" && ls "$C/unified-skill-kit/backups/" | grep -q "^video-router-"'
check "no blank-line pile-up" '! grep -Pzq "\n\n\n" "$C/CLAUDE.md"'
out="$(bash "$KIT/install.sh" --agent antigravity --yes 2>&1)"; rc=$?
check "Antigravity migration exits 0" '[ $rc -eq 0 ]'
check "Antigravity skills now in ~/.gemini/config/skills" '[ -f "$G/config/skills/design-router/SKILL.md" ] && [ -f "$G/config/skills/studio-vfx/SKILL.md" ] && [ -f "$G/config/skills/frontend-design/SKILL.md" ]'
check "legacy folder emptied of kit skills, backed up" '[ ! -e "$G/antigravity/skills/frontend-design" ] && linked "$G/unified-skill-kit/backups/legacy-antigravity-skills/frontend-design"'
check "~/.agents/skills copies kept for Codex" '[ -d "$A/design-router" ] && printf "%s" "$out" | grep -q "Codex reads that folder too"'
check "GEMINI.md: one block, user text kept" '[ "$(nblocks "$G/GEMINI.md")" -eq 1 ] && noold "$G/GEMINI.md" && head -1 "$G/GEMINI.md" | grep -q "My Gemini rules"'
out="$(bash "$KIT/install.sh" --agent codex --yes 2>&1)"; rc=$?
check "Codex migration exits 0" '[ $rc -eq 0 ]'
check "Codex: retired skills gone from the shared folder" '[ ! -e "$A/remotion-captions" ] && [ ! -e "$A/remotion-render" ] && [ ! -e "$G/config/skills/remotion-render" ]'
check "Codex routers updated, AGENTS.md one block" 'grep -q "Dev/preview port: N" "$A/video-router/SKILL.md" && [ "$(nblocks "$X/AGENTS.md")" -eq 1 ] && noold "$X/AGENTS.md" && head -1 "$X/AGENTS.md" | grep -q "My Codex notes"'
for a in claude-code antigravity codex; do
  out="$(bash "$KIT/install.sh" --agent $a --check 2>&1)"; rc=$?
  check "--check passes for $a" '[ $rc -eq 0 ]'
done

echo "== D. remove one module from one agent; the others keep working"
out="$(bash "$KIT/uninstall.sh" --agent codex --module video --all --yes 2>&1)"; rc=$?
check "codex: video removed (exit 0)" '[ $rc -eq 0 ] && [ ! -e "$A/studio-editing" ] && [ ! -e "$A/video-router" ]'
check "codex block now design + ops only" 'grep -q "design-router; network" "$X/AGENTS.md" && ! grep -q "video-router\|Video," "$X/AGENTS.md"'
check "Claude Code and Antigravity still have video" '[ -f "$C/skills/ffmpeg/SKILL.md" ] && [ -f "$G/config/skills/ffmpeg/SKILL.md" ] && [ -f "$C/skills/video-router/SKILL.md" ]'
check "core skills kept for codex" '[ -f "$A/caveman/SKILL.md" ] && [ -f "$A/ops-router/SKILL.md" ]'

echo "== E. full uninstall of Claude Code"
out="$(bash "$KIT/uninstall.sh" --agent claude-code --all --yes 2>&1)"; rc=$?
check "exits 0, routers and block gone, user text kept" '[ $rc -eq 0 ] && [ ! -e "$C/skills/design-router" ] && [ "$(nblocks "$C/CLAUDE.md")" -eq 0 ] && grep -q "Always answer in Persian" "$C/CLAUDE.md"'
check "kit settings removed, yours kept" 'node -e "const s=require(process.argv[1]);process.exit(!(\"outputStyle\" in s) && s.model===\"opus\" && !s.skillOverrides ? 0 : 1)" "$C/settings.json"'
check "Antigravity still has its skills" '[ -f "$G/config/skills/frontend-design/SKILL.md" ] && [ -f "$G/config/skills/caveman/SKILL.md" ]'
check "record removed" '[ ! -e "$C/unified-skill-kit/installed" ]'

echo "== F. edge cases"
fresh; mkdir -p "$C"; printf 'A\n<!-- design-router:start -->\nhalf a block\n' > "$C/CLAUDE.md"; s1=$(cksum < "$C/CLAUDE.md")
bash "$KIT/install.sh" --yes --local-only >/dev/null 2>&1; rc=$?
check "broken old block: exit 1, file untouched" '[ $rc -eq 1 ] && [ "$(cksum < "$C/CLAUDE.md")" = "$s1" ]'
fresh; mkdir -p "$C"; printf 'Top\r\n\r\n<!-- video-router:start -->\r\n- Preview/render port: 3200.\r\n<!-- video-router:end -->\r\nBottom\r\n' > "$C/CLAUDE.md"
out="$(bash "$KIT/install.sh" --yes --local-only 2>&1)"; rc=$?
check "CRLF old video block migrated, port 3200 kept, only video module" '[ $rc -eq 0 ] && grep -q "Dev/preview port: 3200\." "$C/CLAUDE.md" && grep -q "^Bottom" "$C/CLAUDE.md" && grep -q "^modules video$" "$C/unified-skill-kit/installed"'
fresh; mkdir -p "$T/proj/.agents/rules" && cd "$T/proj"
printf '<!-- design-router:start -->\n- Dev server port: 2600.\n<!-- design-router:end -->\n' > .agents/rules/design-router.md
out="$(bash "$KIT/install.sh" --agent antigravity --project --yes --local-only 2>&1)"; rc=$?
check "Antigravity project: old rules file migrated to GEMINI.md" '[ $rc -eq 0 ] && [ ! -e .agents/rules/design-router.md ] && grep -q "Dev/preview port: 2600" GEMINI.md && [ -f .agents/skills/design-router/SKILL.md ]'
out="$(bash "$KIT/uninstall.sh" --agent antigravity --project --yes 2>&1)"
check "Antigravity project uninstall removes the file it created" '[ ! -e GEMINI.md ] && [ ! -e .agents/skills/design-router ]'

echo "== G. update from 2.0 to 2.2 (Claude Code with --lean, and Codex)"
fresh
mkdir -p "$C"; printf '{ "model": "opus" }\n' > "$C/settings.json"; printf 'Notes\n' > "$C/CLAUDE.md"
bash "$KIT20/install.sh" --yes --port 2450 --lean >/dev/null 2>&1; r1=$?
bash "$KIT20/install.sh" --agent codex --modules video --yes >/dev/null 2>&1; r2=$?
check "2.0 installed (setup)" '[ $r1 -eq 0 ] && [ $r2 -eq 0 ] && grep -q "^version 2.0$" "$C/unified-skill-kit/installed" && linked "$C/skills/remotion-render" && [ -d "$A/remotion-render" ]'
out="$(bash "$KIT/install.sh" --check 2>&1)"
check "--check from 2.2 lists the new skills as missing and the retired ones as old" 'printf "%s" "$out" | grep -q "MISSING  hyperframes" && printf "%s" "$out" | grep -q "old      remotion-render"'
out="$(bash "$KIT/install.sh" --yes 2>&1)"; rc=$?
check "Claude Code update exits 0, keeps port, modules and lean" '[ $rc -eq 0 ] && grep -q "^version 2.2$" "$C/unified-skill-kit/installed" && grep -q "^modules design ops video$" "$C/unified-skill-kit/installed" && grep -q "Dev/preview port: 2450\." "$C/CLAUDE.md" && grep -q "unified skill kit 2.2" "$C/CLAUDE.md" && [ "$(nblocks "$C/CLAUDE.md")" -eq 1 ] && ! grep -q "dev-router" "$C/CLAUDE.md"'
check "all $ALL3 skills of the three recorded modules present after update" "[ \$(ls -d \"\$C\"/skills/*/ | wc -l) -eq $ALL3 ] && [ ! -e \"\$C/skills/remotion-render\" ]"
check "lean entries: new added, retired dropped, user setting kept" 'node -e "const s=require(process.argv[1]);const o=s.skillOverrides;process.exit(o[\"modern-web-guidance\"]===\"name-only\" && o[\"hyperframes\"]===\"name-only\" && !(\"remotion-captions\" in o) && s.model===\"opus\" && s.outputStyle===\"Concise\" ? 0 : 1)" "$C/settings.json"'
check "bundled ECC skills and routers replaced, 2.0 copies backed up" 'grep -q "794513a" "$C/skills/design-router/CATALOG.md" && ls "$C/unified-skill-kit/backups/" | grep -q "^security-review-" && ls "$C/unified-skill-kit/backups/" | grep -q "^video-router-"'
check "downloaded ffmpeg replaced by the kit's fixed copy, old one backed up" '[ -f "$C/skills/ffmpeg/LICENSE" ] && [ ! -L "$C/skills/ffmpeg" ] && grep -q "^description: \"" "$C/skills/ffmpeg/SKILL.md" && ls "$C/unified-skill-kit/backups/" | grep -q "^ffmpeg-"'
check "Codex still has remotion-render until its own update" '[ -d "$A/remotion-render" ]'
out="$(bash "$KIT/install.sh" --agent codex --yes 2>&1)"; rc=$?
check "Codex update: video only, retired gone, hyperframes added" '[ $rc -eq 0 ] && grep -q "^modules video$" "$X/unified-skill-kit/installed" && [ ! -e "$A/remotion-render" ] && [ -f "$A/hyperframes-cli/SKILL.md" ]'
for a in claude-code codex; do out="$(bash "$KIT/install.sh" --agent $a --check 2>&1)"; rc=$?; check "--check passes for $a after update" '[ $rc -eq 0 ]'; done

echo "== H. adding the 2.2 modules to an existing install; shared skills"
fresh
mkdir -p "$C"; printf '{ }\n' > "$C/settings.json"
bash "$KIT/install.sh" --modules design --lean --yes >/dev/null 2>&1; r1=$?
check "design-only install (setup)" '[ $r1 -eq 0 ] && grep -q "^modules design$" "$C/unified-skill-kit/installed" && [ ! -e "$C/skills/dev-router" ]'
: > "$MOCK_LOG"
out="$(bash "$KIT/install.sh" --modules dev,writing,business --yes 2>&1)"; rc=$?
check "adding dev, writing, business keeps design" '[ $rc -eq 0 ] && grep -q "^modules design dev writing business$" "$C/unified-skill-kit/installed" && [ -f "$C/skills/dev-router/SKILL.md" ] && [ -f "$C/skills/writing-router/SKILL.md" ] && [ -f "$C/skills/business-router/SKILL.md" ] && [ -f "$C/skills/design-router/SKILL.md" ]'
check "shared skills downloaded once per run" '[ $(grep -c "add .*--skill copywriting " "$MOCK_LOG") -eq 1 ] && [ $(grep -c "add .*--skill prototype " "$MOCK_LOG") -eq 1 ]'
check "rules block: four routes, writing and business lines, lean kept" 'grep -q "design-router; software work" "$C/CLAUDE.md" && grep -q "writing-router; marketing" "$C/CLAUDE.md" && grep -q "Writing, truthfulness" "$C/CLAUDE.md" && grep -q "Business, real-world actions" "$C/CLAUDE.md" && ! grep -q "Ops," "$C/CLAUDE.md" && node -e "const o=require(process.argv[1]).skillOverrides;process.exit(o.copywriting===\"name-only\" && o.tdd===\"name-only\" ? 0 : 1)" "$C/settings.json"'
out="$(bash "$KIT/uninstall.sh" --module writing --all --yes 2>&1)"; rc=$?
check "removing writing keeps skills business still needs (and their lean entries)" '[ $rc -eq 0 ] && [ ! -e "$C/skills/writing-router" ] && [ ! -e "$C/skills/resume-tailor" ] && [ -f "$C/skills/copywriting/SKILL.md" ] && [ -f "$C/skills/copy-editing/SKILL.md" ] && ! grep -q "Writing, truthfulness" "$C/CLAUDE.md" && node -e "const o=require(process.argv[1]).skillOverrides;process.exit(o.copywriting===\"name-only\" && !(\"resume-tailor\" in o) ? 0 : 1)" "$C/settings.json"'
out="$(bash "$KIT/uninstall.sh" --module dev --all --yes 2>&1)"; rc=$?
check "removing dev keeps prototype for design" '[ $rc -eq 0 ] && [ ! -e "$C/skills/tdd" ] && [ -f "$C/skills/prototype/SKILL.md" ]'
bash "$KIT/install.sh" --modules finance --yes >/dev/null 2>&1; check "unknown module refused with the list" '[ $? -eq 2 ]'
out="$(bash "$KIT/install.sh" --check 2>&1)"; rc=$?; check "--check passes after adding and removing modules" '[ $rc -eq 0 ]'

echo "== I. a failed update keeps the older copy and --check says stale"
fresh
bash "$KIT/install.sh" --modules video --yes >/dev/null 2>&1; r1=$?
out="$(bash "$KIT/install.sh" --check 2>&1)"
check "video install: ffmpeg comes from the kit" '[ $r1 -eq 0 ] && printf "%s" "$out" | grep -q "ok       ffmpeg   (video, from the kit)" && ! grep -q "^failed" "$C/unified-skill-kit/installed"'
out="$(MOCK_FAIL_ONE="damionrashford/media-os/ffmpeg-cut-concat" bash "$KIT/install.sh" --yes 2>&1)"; rc=$?
check "failed download reported, recorded, older copy kept" '[ $rc -eq 1 ] && printf "%s" "$out" | grep -q "Failed: ffmpeg-cut-concat" && grep -q "^failed ffmpeg-cut-concat$" "$C/unified-skill-kit/installed" && [ -e "$C/skills/ffmpeg-cut-concat/SKILL.md" ]'
out="$(bash "$KIT/install.sh" --check 2>&1)"; rc=$?
check "--check shows it as stale, not ok, and still passes" '[ $rc -eq 0 ] && printf "%s" "$out" | grep -q "stale    ffmpeg-cut-concat   (video; the last update failed" && ! printf "%s" "$out" | grep -q "ok       ffmpeg-cut-concat" && printf "%s" "$out" | grep -q "1 skill(s) couldn.t be updated"'
bash "$KIT/install.sh" --yes >/dev/null 2>&1; r2=$?
out="$(bash "$KIT/install.sh" --check 2>&1)"
check "next good run clears it" '[ $r2 -eq 0 ] && ! grep -q "^failed" "$C/unified-skill-kit/installed" && printf "%s" "$out" | grep -q "ok       ffmpeg-cut-concat   (video)" && printf "%s" "$out" | grep -q "Everything is installed\."'

printf '\n%s passed, %s failed\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
