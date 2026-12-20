---
name: studio-color
description: Grade and correct the look of footage - balance exposure and white balance, match shots, apply LUTs and creative grades, and handle HDR and color space/transfer correctly. Leans on the media-os color skills. Use when the user wants color correction, color grading, a LUT, a film look, shot matching, or HDR color.
when_to_use: Color correct or grade, apply a LUT, match shots, fix white balance or exposure, or work in HDR.
license: MIT
---

# Color

Correct first (neutral, consistent, legal levels), then grade (the look). Judge on a calibrated view and with scopes, not by eye alone.

## Approach
1. **Normalize:** set the working color space and transfer; keep levels legal (limited vs full range). Never guess range — read it from the file and tag the output.
2. **Correct:** white balance and exposure per shot, then match shots in a sequence so cuts don't jump.
3. **Grade:** apply a LUT or build a creative look with curves/`lut3d`/`colorbalance`. Keep a copy of the ungraded intermediate.
4. **HDR:** for HDR10/PQ or HLG, carry the right primaries, transfer and mastering metadata through every step (`ffmpeg-hdr-color`); don't let an intermediate silently drop to SDR.
5. **Check:** waveform/vectorscope and a look on light and dark displays; verify no clipping you didn't intend.

## Tools (free): `ffmpeg-lut-grade`, `ffmpeg-hdr-color`. Apply the grade on a copy; keep source and the neutral pass.

## Shared rules (all studio skills)

- **Never overwrite source.** Work on copies and render to new files (a `build/` or `exports/` folder). Keep the originals in `./footage` (or wherever the user points) untouched. Name outputs so versions don't clash.
- **Free tools only.** Everything here is free and open source (FFmpeg, Whisper, Blender, Remotion, Manim, SoX, rembg). If a step could use a paid service or a tool's paid edition, take the free path or skip it and say so. Don't call a paid API or require an account or key.
- **Preview/render port.** If you start a local preview (Remotion Studio, a local player, a web preview), use the port from the rules line "Dev/preview port: N" (older kits: "Preview/render port: N"; default 2369); check it's free first and use the next free one if taken — this machine may already have that port in use.
- **Rights and consent.** Work with footage, audio, fonts and music the user owns or is licensed to use. Flag when something looks like third-party copyrighted material or a recognizable person, and don't fabricate a real person's likeness or voice.
- **Quality by default.** H.264 at `-preset veryfast` unless the user wants best quality or another codec; keep audio in sync; preserve color/metadata through intermediate steps; prefer a high-bitrate or lossless mezzanine for intermediates and compress only at delivery.
