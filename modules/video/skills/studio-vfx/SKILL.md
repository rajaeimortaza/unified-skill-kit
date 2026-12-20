---
name: studio-vfx
description: Visual effects and compositing on real footage - green-screen keying, background removal and rotoscoping/matting, stabilization, cleanup, and compositing layers and rendered elements together. Leans on the media-os VFX skills. Use when the user wants green-screen/chroma key, background removal, rotoscoping, stabilization, object/logo removal, or compositing.
when_to_use: Green screen / chroma key, remove or replace a background, rotoscope/matte, stabilize shaky footage, clean up or composite.
license: MIT
---

# Visual effects and compositing

Change what's in the frame, believably, on footage the user owns.

## Common jobs
- **Keying:** chroma/green-screen keys with spill suppression and clean edges (`ffmpeg-chromakey`); composite the subject over a new background or a rendered plate.
- **Matte / rotoscope:** AI background removal and matting with free, commercial-safe models (rembg, BiRefNet — both MIT) via `media-matte`, for stills and video where there's no green screen.
- **Stabilize:** smooth shaky footage (`ffmpeg-stabilize`, two-pass detect+transform); crop/zoom trade-off noted to the user.
- **Cleanup/compositing:** remove a logo or object, combine layers and rendered elements (alpha over), match grain and motion; for film-grade intermediates use EXR (`vfx-openexr`).

## How to work
Work on copies at full quality; composite in a linear/high-bit intermediate, not a compressed delivery file. Hand graded output to studio-color and the final composite to studio-editing/delivery. Don't create deceptive or non-consensual composites of real people.

## Tools (free): `ffmpeg-chromakey`, `media-matte` (rembg/BiRefNet), `ffmpeg-stabilize`, and EXR handling.

## Shared rules (all studio skills)

- **Never overwrite source.** Work on copies and render to new files (a `build/` or `exports/` folder). Keep the originals in `./footage` (or wherever the user points) untouched. Name outputs so versions don't clash.
- **Free tools only.** Everything here is free and open source (FFmpeg, Whisper, Blender, Remotion, Manim, SoX, rembg). If a step could use a paid service or a tool's paid edition, take the free path or skip it and say so. Don't call a paid API or require an account or key.
- **Preview/render port.** If you start a local preview (Remotion Studio, a local player, a web preview), use the port from the rules line "Dev/preview port: N" (older kits: "Preview/render port: N"; default 2369); check it's free first and use the next free one if taken — this machine may already have that port in use.
- **Rights and consent.** Work with footage, audio, fonts and music the user owns or is licensed to use. Flag when something looks like third-party copyrighted material or a recognizable person, and don't fabricate a real person's likeness or voice.
- **Quality by default.** H.264 at `-preset veryfast` unless the user wants best quality or another codec; keep audio in sync; preserve color/metadata through intermediate steps; prefer a high-bitrate or lossless mezzanine for intermediates and compress only at delivery.
