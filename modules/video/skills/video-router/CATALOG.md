# Skill catalog

Reference for the video-router. The kit has two layers:

- **9 studio aspect skills** (bundled in this kit, one per field of video) — the entry points the router picks. Each plans and sequences the tool skills under it.
- **26 tool skills** (25 downloaded from skills.sh/GitHub, ffmpeg bundled) that do the actual work, plus the 6 core helpers (prompts, tokens, finding skills).

Skills install in `~/.claude/skills/<name>/` for Claude Code, `~/.gemini/config/skills/<name>/` for Antigravity, `~/.agents/skills/<name>/` for Codex (or the project's `.claude/skills/` / `.agents/skills/`). When an entry is unclear, read that skill's SKILL.md.

**Cost:** every skill is free and open source; the whole pipeline runs locally with no account or key. A "Free path" line names the free tools to use where a skill also mentions paid options. **Port:** P is the preview/render port from the rules file ("Dev/preview port: N", default 2369), used only for local previews the router starts (e.g. Remotion Studio), never for a render to a file.

**How these were chosen (the scale):** each candidate was scored 0–2 on adoption, security scans (a scan fail excludes it), maintainer, cost (must be free), scope-safety (local, no paid API), and fit. Sources: `damionrashford/media-os` (MIT — the FFmpeg/Whisper/VFX/audio toolbox, all three scans pass), `remotion-dev/skills` (official Remotion), `heygen-com/hyperframes` (Apache-2.0, HeyGen), `affaan-m/ecc` and `adithya-s-k/manim_skill` (MIT — Manim, scans pass), `terminalskills/skills` (Apache-2.0 — Blender, scans pass), `n0an/ffmpeg-skill` (MIT, scans pass), `mattpocock/skills`, `juliusbrussee/caveman`.

---

## Studio aspect skills (one per field — the router's entry points)

Each is an independent skill: it can run on its own, and it shares the kit's rules (never overwrite source, free tools only, preview port, rights/consent). It names the tool skills it drives.

### studio-preproduction
- **Role:** plan a video before shooting/rendering. **Produces:** brief, script/voiceover, shot list, storyboard outline, schedule and asset checklist (Markdown in the project root). **Tools:** none heavy; hands drawn frames to an image tool the user chooses. **Cost:** free.

### studio-editing
- **Role:** the backbone for footage — import, proxy, scene-detect, trim, arrange, transitions, export or interchange. **Tools:** ffmpeg, ffmpeg-cut-concat, media-scenedetect, otio-convert, media-moviepy. **Cost:** free.

### studio-color
- **Role:** correction and grading, LUTs, shot matching, HDR. **Tools:** ffmpeg-lut-grade, ffmpeg-hdr-color. **Quirk:** reads and tags color range/transfer so an intermediate never silently drops to SDR. **Cost:** free.

### studio-sound
- **Role:** dialogue cleanup, mix, music/SFX, loudness, stems. **Tools:** ffmpeg-denoise-restore, ffmpeg-audio-fx, media-sox, media-demucs, media-ffmpeg-normalize. **Quirk:** sets loudness last to the platform target (EBU R128). **Cost:** free; only licensed music/voices, no voice cloning of real people.

### studio-motion-graphics
- **Role:** code-built titles, lower-thirds, animated captions, explainer/data graphics. **Tools:** remotion-best-practices (React compositing; previews on port P), hyperframes + hyperframes-cli (HTML compositing; previews on port P), manim-video + manimce-best-practices (math/diagram). **Cost:** free. Remotion is free for individuals and companies of up to 3 people; above that it's flagged and HyperFrames is offered instead.

### studio-animation
- **Role:** 3D and rendered 2D animation. **Tools:** blender-scripting, blender-animation (headless `bpy`, render to EXR/PNG sequences, local GPU/CPU). **Cost:** free.

### studio-vfx
- **Role:** keying, matte/roto, stabilization, cleanup, compositing on footage. **Tools:** ffmpeg-chromakey, media-matte (rembg/BiRefNet, both MIT), ffmpeg-stabilize, EXR handling. **Cost:** free; no deceptive or non-consensual composites of real people.

### studio-subtitles
- **Role:** transcribe, caption, sync, translate, style, burn-in or sidecar. **Tools:** media-whisper (local whisper.cpp / faster-whisper — no cloud, no key), media-subtitle-sync, ffmpeg-subtitles. **Cost:** free; checks RTL/non-Latin font coverage before burn-in.

### studio-delivery
- **Role:** master once, then encode and QC per target (web, social, broadcast, archive). **Tools:** ffmpeg-transcode, ffmpeg-quality (VMAF/PSNR), ffmpeg-probe. **Cost:** free; nothing uploaded to a paid service unless asked.

---

## Tool skills (what the aspect skills run)

### Editing & assembly
- **ffmpeg** (n0an/ffmpeg-skill; **bundled in the kit**) — vetted FFmpeg command/filter recipes; picks a recipe and adapts it rather than guessing. Avoids GPU encoders when there's no GPU. Since late 2026 it only writes the command and hands running it to a separate "ffmpeg-skill" if one is installed; the kit doesn't add that one, because the media-os skills already run and check renders. **Why bundled:** upstream's update of 29 Nov 2026 (commit 452914a) left an unquoted `: ` in the SKILL.md description, so the skills CLI rejects the file as invalid YAML and installs nothing. The kit ships that same version with only the description quoted (MIT license file included) and will go back to downloading it once upstream is fixed.
- **ffmpeg-cut-concat** (media-os) — trim, cut, split, concat; stream-copy when possible, re-encode across cut boundaries.
- **media-scenedetect** (media-os) — detect shot changes / cut points.
- **otio-convert** (media-os) — OpenTimelineIO interchange to finish in an NLE.

### Color
- **ffmpeg-lut-grade** (media-os) — LUTs, curves, `lut3d`, color balance.
- **ffmpeg-hdr-color** (media-os) — HDR10/PQ/HLG primaries, transfer, mastering metadata.

### Sound
- **ffmpeg-audio-fx**, **ffmpeg-denoise-restore**, **media-sox** (media-os) — effects, noise/hum/click repair, audio editing.
- **media-ffmpeg-normalize** (media-os) — two-pass EBU R128 loudness.
- **media-demucs** (media-os) — AI stem separation (Demucs/Spleeter), local.

### Subtitles
- **media-whisper** (media-os) — local speech-to-text (whisper.cpp, faster-whisper), SRT/VTT, word timestamps, translate-to-English. Free path: the local engines, not the OpenAI API.
- **media-subtitle-sync** (media-os) — align and fix caption drift.
- **ffmpeg-subtitles** (media-os) — burn-in or mux sidecar subtitles.

### Visual effects
- **ffmpeg-chromakey** (media-os) — chroma/green-screen keying, spill suppression.
- **media-matte** (media-os) — AI background removal/matting with rembg and BiRefNet (MIT, commercial-safe).
- **ffmpeg-stabilize** (media-os) — two-pass stabilization.

### Motion graphics
- **remotion-best-practices** (remotion-dev) — video in React. Since December 2026 it is the router for all of Remotion: its reference files cover rendering, captions, maps, Studio, interactivity, upgrades and licensing, so the separate remotion-captions and remotion-render skills that 2.0 installed are no longer needed (2.1 removes them). Preview with `npx remotion studio --port=P`; render to a file locally (with alpha when overlaying footage). **Free path:** local render, not Lambda, Vercel or Cloudflare; MapLibre maps (no key), not Mapbox or MapTiler. **License:** free for individuals and companies of up to 3 people; bigger companies need a Remotion company license. **Adoption:** about 988K installs on skills.sh.
- **hyperframes**, **hyperframes-cli** (heygen-com/hyperframes) — new in 2.1. Video as HTML: compositions are HTML files with timing attributes, animated with GSAP, Lottie, CSS or canvas, rendered frame by frame in headless Chrome and encoded with FFmpeg, so the same input gives the same MP4. `hyperframes` holds the rules, the work loop and guides per video type (launch, explainer, music video, data, vertical, 3D, captions); `hyperframes-cli` covers init, check, preview, timeline edits and render. **Needs:** Node, FFmpeg; Chrome for rendering is set up by the CLI. **Port:** preview default 3002, so always pass `--port P`. **Free path:** Apache-2.0, free at any company size, local render. Skip `cloud render`, `lambda`, `cloudrun`, `auth login` and anything with HeyGen credits or the Pro plan. **Telemetry:** usage counters, pseudonymous until you sign in; run `npx hyperframes telemetry disable` once. **Left out on purpose:** `media-use` (pushes HeyGen sign-in and credits, and one scanner flagged its `curl | bash` installer), `hyperframes-registry` and the workflow skills (can be added later with `npx skills add heygen-com/hyperframes --skill <name>`). **Scans:** hyperframes-cli passes Gen Agent Trust Hub; Snyk warns (W012) because it reads its component catalog from GitHub at run time. **Adoption:** the HyperFrames skill bundle is among the most installed on skills.sh (about 1.7M).
- **manim-video** (affaan-m/ecc), **manimce-best-practices** (adithya-s-k) — precise math/diagram animation.

### Animation
- **blender-scripting**, **blender-animation** (terminalskills) — Blender `bpy` headless automation and animation; `--python-exit-code 1`, `--factory-startup`.

### Delivery
- **ffmpeg-transcode** (media-os) — encode per target (CRF or two-pass); H.264 `-preset veryfast` by default.
- **ffmpeg-quality** (media-os) — VMAF/PSNR vs the master, drop/sync checks.

### Prompts & tokens (not part of the video plan)
- **writing-for-agents** (mattpocock) — tighten a skill, CLAUDE.md/AGENTS.md, or a prompt.
- **caveman** / **ultracave** (juliusbrussee) — shorter replies; `/caveman` on, "normal mode" off; keeps commands/paths/numbers exact. Cost: free.
- **find-skills** (vercel-labs) — new in 2.2. "Is there a skill for X?": searches skills.sh and offers to install only if the user agrees. Cost: free.
- **handoff** (mattpocock) — new in 2.1. `/handoff [next goal]` writes a compact handoff document so a long video job continues in a fresh session. Costs no context until typed.
- **context-budget** (affaan-m/ecc) — new in 2.1. Answers "how much context is left / what is using it". Cost: free.

---

## Maintenance

- Updates: `npx skills check`, `npx skills update -g`. The 9 studio skills update by installing a newer kit (previous copies go to the backups folder).
- Add a skill: install it, add an entry here and a rule in SKILL.md; add only free skills.
- Remove: `npx skills remove <name> -g -a <agent> -y`, then delete its entry and rule.
- The agent picks up edits to these files without a restart.
