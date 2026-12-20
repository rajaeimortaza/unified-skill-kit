---
name: studio-sound
description: Make a video sound right - clean up dialogue, remove noise and hum, balance and set loudness to broadcast/streaming targets, add and duck music and sound effects, and separate or rebuild stems. Leans on the media-os audio skills. Use when the user wants audio cleanup, noise removal, mixing, loudness normalization, music/SFX, or stem separation.
when_to_use: Clean or mix audio, remove noise/hum, set loudness/levels, add or duck music or SFX, or split stems.
license: MIT
---

# Sound design and mix

Clean, then balance, then set loudness last.

## Pipeline
1. **Repair dialogue:** high-pass rumble, remove hiss/hum and clicks (`ffmpeg-denoise-restore`); gentle de-ess and EQ. Don't over-process into artifacts.
2. **Stems when needed:** `media-demucs` to isolate vocals/music/drums from a mixed track (e.g. to replace licensed music, or lift clean dialogue). For karaoke/remix prep only on audio the user may use.
3. **Build the mix:** place music and SFX, duck music under dialogue (sidechain), fades in/out. `ffmpeg-audio-fx` and `media-sox` for effects and editing.
4. **Set loudness last:** normalize to the platform target with EBU R128 (`media-ffmpeg-normalize` two-pass) — about -14 LUFS for streaming/web, -16 for podcasts/mobile, -23 for broadcast; true-peak ≤ -1 dBTP. State the target you used.
5. **Mux** the final audio back to the picture without re-encoding video.

## Tools (free): `ffmpeg-denoise-restore`, `ffmpeg-audio-fx`, `media-sox`, `media-demucs`, `media-ffmpeg-normalize`. Only use music/voices the user is licensed for; don't clone a real person's voice.

## Shared rules (all studio skills)

- **Never overwrite source.** Work on copies and render to new files (a `build/` or `exports/` folder). Keep the originals in `./footage` (or wherever the user points) untouched. Name outputs so versions don't clash.
- **Free tools only.** Everything here is free and open source (FFmpeg, Whisper, Blender, Remotion, Manim, SoX, rembg). If a step could use a paid service or a tool's paid edition, take the free path or skip it and say so. Don't call a paid API or require an account or key.
- **Preview/render port.** If you start a local preview (Remotion Studio, a local player, a web preview), use the port from the rules line "Dev/preview port: N" (older kits: "Preview/render port: N"; default 2369); check it's free first and use the next free one if taken — this machine may already have that port in use.
- **Rights and consent.** Work with footage, audio, fonts and music the user owns or is licensed to use. Flag when something looks like third-party copyrighted material or a recognizable person, and don't fabricate a real person's likeness or voice.
- **Quality by default.** H.264 at `-preset veryfast` unless the user wants best quality or another codec; keep audio in sync; preserve color/metadata through intermediate steps; prefer a high-bitrate or lossless mezzanine for intermediates and compress only at delivery.
