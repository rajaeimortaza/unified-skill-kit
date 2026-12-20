---
name: studio-motion-graphics
description: Build titles, lower-thirds, animated captions, logo reveals, data/explainer animations and other graphics in code - with Remotion (React) or HyperFrames (HTML) for compositing and UI-style motion, and Manim for precise mathematical/diagram animation. Leans on the Remotion, HyperFrames and Manim skills. Use when the user wants titles, lower-thirds, animated captions, kinetic text, an explainer, or data-driven motion graphics.
when_to_use: Titles, lower-thirds, animated/kinetic captions, logo reveal, an explainer, charts in motion, or data-driven graphics.
license: MIT
---

# Motion graphics

Graphics built from code, so they're reproducible and data-driven. Three engines:

- **Remotion** (React): compositing, UI-style motion, titles, lower-thirds, animated captions, charts, transitions — anything that composites over footage or needs web tech. `remotion-best-practices` is the entry point: it holds Remotion's own guides for rendering, captions, maps, Studio and licensing in its reference files. Preview in Remotion Studio (`npx remotion studio --port=P`), then render to a file locally. Animated caption tracks: its captions guide.
- **HyperFrames** (HTML, CSS and GSAP, by HeyGen): the same kinds of graphics written as plain HTML and rendered to MP4 by headless Chrome and FFmpeg. Apache-2.0, free at any company size. `hyperframes` holds the rules and work loop; `hyperframes-cli` runs check, preview (`--port P`) and local render. Use it when the project isn't React, when the user wants HTML, or when Remotion's company license would apply.
- **Manim:** precise mathematical and diagram animation — graphs, equations, system diagrams, step-by-step explainers where structure and clarity matter more than photorealism.

## How to work
Pick the engine from the job (compositing/branding in a React project → Remotion; the same without React, or a company over 3 people with no Remotion license → HyperFrames; math/diagram explainer → Manim), build the composition, preview, render to a transparent-background clip (alpha) when it overlays footage, and hand the clip to studio-editing or studio-vfx to composite. Keep brand colors, fonts and timing consistent across graphics. Use only fonts the user may embed.

## Tools (free): `remotion-best-practices`, `hyperframes`, `hyperframes-cli`, `manim-video`, `manimce-best-practices`. Remotion is free for individuals and companies of up to 3 people; above that a company license is required, so say so and offer HyperFrames rather than working around it. HyperFrames: local render only, no sign-in, credits or cloud render; run `npx hyperframes telemetry disable` before the first command. Its skill points to a `media-use` skill for music, voices and images; the kit leaves that out (it pushes HeyGen sign-in and credits), so get media from the user, studio-sound, or `npx hyperframes tts` (local).

## Shared rules (all studio skills)

- **Never overwrite source.** Work on copies and render to new files (a `build/` or `exports/` folder). Keep the originals in `./footage` (or wherever the user points) untouched. Name outputs so versions don't clash.
- **Free tools only.** Everything here is free and open source (FFmpeg, Whisper, Blender, Remotion, Manim, SoX, rembg). If a step could use a paid service or a tool's paid edition, take the free path or skip it and say so. Don't call a paid API or require an account or key.
- **Preview/render port.** If you start a local preview (Remotion Studio, a local player, a web preview), use the port from the rules line "Dev/preview port: N" (older kits: "Preview/render port: N"; default 2369); check it's free first and use the next free one if taken — this machine may already have that port in use.
- **Rights and consent.** Work with footage, audio, fonts and music the user owns or is licensed to use. Flag when something looks like third-party copyrighted material or a recognizable person, and don't fabricate a real person's likeness or voice.
- **Quality by default.** H.264 at `-preset veryfast` unless the user wants best quality or another codec; keep audio in sync; preserve color/metadata through intermediate steps; prefer a high-bitrate or lossless mezzanine for intermediates and compress only at delivery.
