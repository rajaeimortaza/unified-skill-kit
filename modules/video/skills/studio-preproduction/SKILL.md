---
name: studio-preproduction
description: Plan a video before the camera rolls or the first frame renders - turn an idea or brief into a concept, script or voiceover, shot list, storyboard outline, and a simple schedule and asset checklist. Use at the start of a video project, when the user has an idea but no plan, or asks for a script, shot list or storyboard.
when_to_use: Starting a new video, or asks for a brief, script, voiceover copy, shot list, storyboard, or schedule.
license: MIT
---

# Pre-production

The planning that makes every later stage cheaper. Produce the documents the rest of the pipeline reads, in the project root.

## What you produce
- **Brief:** audience, one message, call to action, platform(s), aspect ratio and target length. One short page.
- **Script / voiceover:** scene-by-scene or VO lines with rough timing. If the user will narrate, write it to be read aloud (short sentences, no tongue-twisters).
- **Shot list:** each shot — subject, framing, camera move, location, any on-screen text — as a table the editor can tick off.
- **Storyboard outline:** a text or ASCII sketch per key beat; if the user wants drawn frames, hand off to an image tool they choose, not a paid service.
- **Schedule and assets:** what to shoot or gather, in what order; a checklist of footage, audio, fonts, music and logos the user must supply, each with its licence.

## How to work
Ask only what changes the plan (platform, length, who narrates). Otherwise propose a concrete plan and let the user correct it. Match aspect ratio and length to the platform (9:16 short-form, 16:9 long-form, square for feeds). Write the files as Markdown so later stages and the user can edit them. Then the router moves to studio-editing (or studio-motion-graphics for a code-built video).

## Shared rules (all studio skills)

- **Never overwrite source.** Work on copies and render to new files (a `build/` or `exports/` folder). Keep the originals in `./footage` (or wherever the user points) untouched. Name outputs so versions don't clash.
- **Free tools only.** Everything here is free and open source (FFmpeg, Whisper, Blender, Remotion, Manim, SoX, rembg). If a step could use a paid service or a tool's paid edition, take the free path or skip it and say so. Don't call a paid API or require an account or key.
- **Preview/render port.** If you start a local preview (Remotion Studio, a local player, a web preview), use the port from the rules line "Dev/preview port: N" (older kits: "Preview/render port: N"; default 2369); check it's free first and use the next free one if taken — this machine may already have that port in use.
- **Rights and consent.** Work with footage, audio, fonts and music the user owns or is licensed to use. Flag when something looks like third-party copyrighted material or a recognizable person, and don't fabricate a real person's likeness or voice.
- **Quality by default.** H.264 at `-preset veryfast` unless the user wants best quality or another codec; keep audio in sync; preserve color/metadata through intermediate steps; prefer a high-bitrate or lossless mezzanine for intermediates and compress only at delivery.
