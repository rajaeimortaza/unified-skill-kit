---
name: studio-editing
description: Assemble and cut real footage into a finished edit - import and organize clips, build proxies, detect scenes, trim and arrange on a timeline, handle pacing and transitions, and export an edit or an interchange file. Leans on the ffmpeg and media-os editing skills. Use when the user wants to edit, cut, trim, join, or restructure video clips.
when_to_use: Edit, cut, trim, splice, join, or restructure footage; build a rough or fine cut; make a vlog or supercut.
license: MIT
---

# Editing and assembly

Turn raw clips into a cut. This is the backbone lane; color, sound, subtitles and VFX refine what it produces.

## Pipeline
1. **Inspect** every input first (`ffmpeg-probe` / `media-mediainfo`): resolution, fps, codec, audio layout, duration. Mixed fps or codecs are the usual cause of sync and concat failures.
2. **Proxies** for heavy or mixed source: transcode to a uniform edit-friendly intermediate so cuts are frame-accurate, then conform back to the originals for the final render.
3. **Find structure:** `media-scenedetect` to split on shot changes or find cut points; `ffmpeg-cut-concat` to trim, split and join (stream-copy when the cut is on a keyframe and formats match; re-encode across boundaries otherwise).
4. **Arrange:** order clips to the shot list or script, set pacing, add simple transitions (cut by default; cross-dissolve or dip only where it serves the story). Keep a decision list so the edit is reproducible.
5. **Handoff / export:** export the cut, or an interchange file via `otio-convert` (OpenTimelineIO) for finishing in an NLE. Titles and animated text go to studio-motion-graphics; grade to studio-color; mix to studio-sound.

## Tools (all free): `ffmpeg`, `ffmpeg-cut-concat`, `media-scenedetect`, `otio-convert`, and `media-moviepy` for scripted edits.

## Shared rules (all studio skills)

- **Never overwrite source.** Work on copies and render to new files (a `build/` or `exports/` folder). Keep the originals in `./footage` (or wherever the user points) untouched. Name outputs so versions don't clash.
- **Free tools only.** Everything here is free and open source (FFmpeg, Whisper, Blender, Remotion, Manim, SoX, rembg). If a step could use a paid service or a tool's paid edition, take the free path or skip it and say so. Don't call a paid API or require an account or key.
- **Preview/render port.** If you start a local preview (Remotion Studio, a local player, a web preview), use the port from the rules line "Dev/preview port: N" (older kits: "Preview/render port: N"; default 2369); check it's free first and use the next free one if taken — this machine may already have that port in use.
- **Rights and consent.** Work with footage, audio, fonts and music the user owns or is licensed to use. Flag when something looks like third-party copyrighted material or a recognizable person, and don't fabricate a real person's likeness or voice.
- **Quality by default.** H.264 at `-preset veryfast` unless the user wants best quality or another codec; keep audio in sync; preserve color/metadata through intermediate steps; prefer a high-bitrate or lossless mezzanine for intermediates and compress only at delivery.
