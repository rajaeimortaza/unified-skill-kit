---
name: studio-delivery
description: Encode and quality-check the final video for where it's going - transcode to the right codec, container, resolution and bitrate per platform, verify quality and loudness, and produce the deliverables. Leans on the media-os transcode and quality skills. Use when the user wants to export, encode, compress, master, or prepare a video for YouTube, a social platform, broadcast, or archive.
when_to_use: Export, encode, compress, transcode, master, or prepare a final file for YouTube, Instagram/TikTok, broadcast, or archive.
license: MIT
---

# Delivery and quality control

Take the finished edit to the right file for its destination — once, from a high-quality master.

## Approach
1. **Master first:** keep a high-bitrate or lossless mezzanine of the final cut; derive every delivery from it, not from another compressed file.
2. **Match the target:** container, codec, resolution, fps, bitrate and color per platform — e.g. H.264/AAC MP4 for web and most socials, the platform's aspect and max bitrate; H.265/AV1 only where the target supports it; ProRes/DNxHR for editorial or broadcast handoff. Ask the destination if unclear.
3. **Encode:** `ffmpeg-transcode` with the right preset and rate control (CRF for quality-targeted, two-pass for a bitrate cap). H.264 `-preset veryfast` unless the user wants smaller/slower.
4. **QC:** `ffmpeg-quality` — compare against the master (VMAF/PSNR) to confirm the compression is acceptable; check start/end, no dropped frames, audio in sync and at the loudness target, subtitles present, correct aspect and metadata.
5. **Package:** name files clearly, include the sidecar subtitles and a poster/thumbnail frame if asked. Render to new files; never overwrite the master.

## Tools (free): `ffmpeg-transcode`, `ffmpeg-quality`, `ffmpeg-probe`. Nothing is uploaded to a paid service unless the user asks.

## Shared rules (all studio skills)

- **Never overwrite source.** Work on copies and render to new files (a `build/` or `exports/` folder). Keep the originals in `./footage` (or wherever the user points) untouched. Name outputs so versions don't clash.
- **Free tools only.** Everything here is free and open source (FFmpeg, Whisper, Blender, Remotion, Manim, SoX, rembg). If a step could use a paid service or a tool's paid edition, take the free path or skip it and say so. Don't call a paid API or require an account or key.
- **Preview/render port.** If you start a local preview (Remotion Studio, a local player, a web preview), use the port from the rules line "Dev/preview port: N" (older kits: "Preview/render port: N"; default 2369); check it's free first and use the next free one if taken — this machine may already have that port in use.
- **Rights and consent.** Work with footage, audio, fonts and music the user owns or is licensed to use. Flag when something looks like third-party copyrighted material or a recognizable person, and don't fabricate a real person's likeness or voice.
- **Quality by default.** H.264 at `-preset veryfast` unless the user wants best quality or another codec; keep audio in sync; preserve color/metadata through intermediate steps; prefer a high-bitrate or lossless mezzanine for intermediates and compress only at delivery.
