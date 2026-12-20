---
name: studio-animation
description: Create 2D and 3D animation from scripts - model, rig, animate and render scenes in Blender headlessly with its Python (bpy) API, and build 2D/vector and procedural animation. Leans on the Blender skills (and Manim for diagram animation). Use when the user wants 3D animation, a Blender scene, procedural or generative animation, or rendered animated sequences rather than composited graphics.
when_to_use: 3D animation, a Blender scene or render, procedural/generative animation, character or object animation, or rendered sequences.
license: MIT
---

# Animation (2D/3D)

Full animated scenes, rendered — distinct from motion-graphics overlays. Blender driven by scripts so runs are reproducible.

## Approach
1. **Scene from script:** build geometry, materials, camera and lights with Blender's `bpy` API; run Blender headless (`blender --background --factory-startup --python script.py -- args`), using `--python-exit-code 1` so errors fail the run.
2. **Animate:** keyframes, drivers, modifiers, or procedural/generative setups; for physics or motion checks, inspect state rather than guessing.
3. **Render:** to an image sequence (EXR/PNG) for quality and resumability, then assemble to video in studio-editing/delivery; choose Eevee for speed or Cycles for realism per the user's time budget. Render on the machine's own GPU/CPU — no paid render farm unless the user asks.
4. For diagram/data animation prefer studio-motion-graphics (Manim); for compositing rendered passes over footage, hand to studio-vfx.

## Tools (free): `blender-scripting`, `blender-animation`. Blender and its output are free; keep source .blend files and render to new sequences.

## Shared rules (all studio skills)

- **Never overwrite source.** Work on copies and render to new files (a `build/` or `exports/` folder). Keep the originals in `./footage` (or wherever the user points) untouched. Name outputs so versions don't clash.
- **Free tools only.** Everything here is free and open source (FFmpeg, Whisper, Blender, Remotion, Manim, SoX, rembg). If a step could use a paid service or a tool's paid edition, take the free path or skip it and say so. Don't call a paid API or require an account or key.
- **Preview/render port.** If you start a local preview (Remotion Studio, a local player, a web preview), use the port from the rules line "Dev/preview port: N" (older kits: "Preview/render port: N"; default 2369); check it's free first and use the next free one if taken — this machine may already have that port in use.
- **Rights and consent.** Work with footage, audio, fonts and music the user owns or is licensed to use. Flag when something looks like third-party copyrighted material or a recognizable person, and don't fabricate a real person's likeness or voice.
- **Quality by default.** H.264 at `-preset veryfast` unless the user wants best quality or another codec; keep audio in sync; preserve color/metadata through intermediate steps; prefer a high-bitrate or lossless mezzanine for intermediates and compress only at delivery.
