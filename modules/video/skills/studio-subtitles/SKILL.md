---
name: studio-subtitles
description: Transcribe, caption and subtitle video - generate transcripts and SRT/VTT from speech locally, fix and time-sync captions, translate, style them, and either keep them as a sidecar file or burn them in. Leans on the Whisper and subtitle skills. Use when the user wants subtitles, captions, a transcript, SRT/VTT, translated subtitles, or burned-in text.
when_to_use: Subtitles or captions, a transcript, SRT/VTT, word-level timing, translated subtitles, or burned-in captions.
license: MIT
---

# Subtitles and captions

Speech to accurate, well-timed, well-placed text — generated locally so nothing leaves the machine.

## Pipeline
1. **Transcribe locally** with `media-whisper` (whisper.cpp or faster-whisper) — no cloud API, no key, works offline. Pick the model size for the quality/speed the user needs; get word-level timestamps when captions animate.
2. **Correct:** fix names, terms and punctuation; split lines to a readable length (about 42 chars/line, ≤2 lines) and reading speed (~17 chars/sec).
3. **Sync:** align to the audio and fix drift (`media-subtitle-sync`); re-time if the edit changed.
4. **Translate** when asked — Whisper can translate speech to English; for other target languages keep timings and translate the text, noting it's machine translation to review.
5. **Deliver:** a sidecar `.srt`/`.vtt` (editable, accessible, preferred for platforms) or burned-in (`ffmpeg-subtitles`) with legible styling and safe-margin placement for the aspect ratio. Animated captions → studio-motion-graphics (Remotion's captions guide inside `remotion-best-practices`, or HyperFrames captions).

## Tools (free): `media-whisper`, `media-subtitle-sync`, `ffmpeg-subtitles`. Right-to-left and non-Latin scripts: check shaping and font coverage before burn-in.

## Shared rules (all studio skills)

- **Never overwrite source.** Work on copies and render to new files (a `build/` or `exports/` folder). Keep the originals in `./footage` (or wherever the user points) untouched. Name outputs so versions don't clash.
- **Free tools only.** Everything here is free and open source (FFmpeg, Whisper, Blender, Remotion, Manim, SoX, rembg). If a step could use a paid service or a tool's paid edition, take the free path or skip it and say so. Don't call a paid API or require an account or key.
- **Preview/render port.** If you start a local preview (Remotion Studio, a local player, a web preview), use the port from the rules line "Dev/preview port: N" (older kits: "Preview/render port: N"; default 2369); check it's free first and use the next free one if taken — this machine may already have that port in use.
- **Rights and consent.** Work with footage, audio, fonts and music the user owns or is licensed to use. Flag when something looks like third-party copyrighted material or a recognizable person, and don't fabricate a real person's likeness or voice.
- **Quality by default.** H.264 at `-preset veryfast` unless the user wants best quality or another codec; keep audio in sync; preserve color/metadata through intermediate steps; prefer a high-bitrate or lossless mezzanine for intermediates and compress only at delivery.
