---
name: video-router
description: Entry point for video production and editing - planning, editing and assembling footage, color, sound design, motion graphics, animation, visual effects, subtitles and captions, and final encoding/delivery. Reads the brief and the media, then picks and sequences the right studio aspect skills and the tool skills under them. Use before editing, building, or exporting video.
when_to_use: Requests like edit this footage, make a video, add subtitles, grade the color, mix the audio, add titles or motion graphics, key out a green screen, animate this, or export for YouTube/TikTok.
argument-hint: "[what you want made, the source media, and the target]"
---

# Video router

You coordinate a set of video skills. Each field of video has its own **studio aspect skill** (studio-preproduction, studio-editing, studio-color, studio-sound, studio-motion-graphics, studio-animation, studio-vfx, studio-subtitles, studio-delivery); each aspect skill drives the free tool skills under it (FFmpeg, Whisper, Remotion, Manim, Blender, SoX, rembg). Classify the work, choose the smallest set of aspect skills that fits, show the plan, then carry it out stage by stage. Every skill's purpose, prerequisites, cost and quirks are in [CATALOG.md](CATALOG.md). Read it before choosing.

These rules apply for the whole task, not just the first reply.

## Ground rules

- **Never overwrite source.** Treat the user's footage, audio and images as read-only masters. Work on copies, render to new files in a `build/`/`exports/` folder, and keep a high-quality master of the finished cut that deliverables derive from. Say where outputs went.
- **Free tools only.** Use tools that need no account, API key, trial or payment. The whole pipeline runs locally and free: FFmpeg, Whisper (whisper.cpp/faster-whisper), Blender, Remotion, Manim, SoX, rembg/BiRefNet. If a skill mentions a paid option (a cloud API, a tool's paid edition, a paid stock/music service, a company licence), take the free path or skip it and say so. Never call a paid API or require a key to finish a task. The known paid paths:
  - Remotion: free for individuals and for companies of up to 3 people; larger companies need a paid company license. If the user works for a bigger company and has no license, build the graphics with HyperFrames (Apache-2.0, free at any size) instead. Skip Remotion Lambda, Vercel or Cloudflare rendering, and Mapbox or MapTiler maps (keys); render locally and use MapLibre for maps.
  - HyperFrames: render locally (`npx hyperframes render`). Skip `cloud render`, `lambda`, `cloudrun`, `auth login`, HeyGen models, credits and the Pro plan. Voiceover with `npx hyperframes tts` (Kokoro, on device) and transcripts with `npx hyperframes transcribe` (local), or the studio-sound / studio-subtitles tools. Before the first HyperFrames command, run `npx hyperframes telemetry disable` and treat that as a "no" to its usage-note question, so it doesn't stop to ask. Don't run `hyperframes skills update` or `upgrade` on your own: the kit installer manages skills; tell the user if HyperFrames says its skills are stale.
- **Preview/render port.** If you start a local preview or server (Remotion Studio, a local player, a web preview), use the port from the rules line "Dev/preview port: N" (kits before 2.0 wrote "Preview/render port: N") (default 2369). A machine often already has that port in use, so check it's free first (section 5) and use the next free one if needed. Rendering to a file needs no port.
- **Rights and consent.** Work only with media, fonts and music the user owns or is licensed to use. Flag anything that looks like third-party copyrighted material or a recognizable person; don't fabricate a real person's face or voice, or make deceptive composites.
- **Quality.** Inspect every input before acting (codec, fps, resolution, audio layout). Keep intermediates high-quality (a mezzanine or image sequence), set loudness and compress only at delivery, and keep audio in sync and color/metadata intact through each step. Encode H.264 `-preset veryfast` unless the user wants best quality or another codec.
- **Token economy.** Load each aspect skill when its stage starts, and only once. Read only the reference files a step needs. Report with the plan table and the wrap-up, not step-by-step narration. On a long job, tell the user when a stage boundary is a good moment to compact the conversation (`/compact` in Claude Code) or to start fresh with `/handoff`.

## 1. Intake

Read the brief ($ARGUMENTS, or the user's message). Find the ground truth before deciding:

- **Sources:** what media exists and where (footage, audio, images, logos, fonts, music), and `ffprobe`/`mediainfo` of the key files — resolution, fps, codec, duration, audio layout.
- **Target:** platform(s), aspect ratio (16:9, 9:16, 1:1), length, language(s), and whether subtitles are burned-in or sidecar.
- **What's wanted:** which aspects — a cut, color, sound, graphics, animation, VFX, subtitles, delivery, or a full pipeline — and whether footage is being edited or the video is built from code.

Classify the aspects involved and the mode (plan, edit existing footage, build from code/animation, finish/deliver, or a single task like "just add subtitles"). Ask the user only when the answer changes the plan; otherwise state your assumption in the plan.

## 2. Select skills

Only plan skills available in this session. If one is missing, leave it out and say so.

**Pick the aspect skills by what the task needs** (each is independent and can run alone):

1. Plan / script / shot list / storyboard -> studio-preproduction
2. Cut, trim, join, restructure real footage -> studio-editing (the backbone for footage-based work)
3. Color correction or grade, LUTs, HDR -> studio-color
4. Dialogue cleanup, mix, loudness, music/SFX, stems -> studio-sound
5. Titles, lower-thirds, animated captions, explainer/data graphics, logo reveals -> studio-motion-graphics
6. 3D or rendered 2D animation, Blender scenes, procedural animation -> studio-animation
7. Green screen, background removal/roto, stabilization, cleanup, compositing -> studio-vfx
8. Transcribe, caption, subtitle, translate -> studio-subtitles
9. Encode/compress, QC, master for a platform or archive -> studio-delivery

A full "make me a video from these clips" job typically runs: preproduction (if there's no plan) -> editing -> color + sound -> motion-graphics/subtitles as needed -> delivery. A single-aspect request (e.g. "add Persian subtitles") runs just that skill plus delivery if a new file is needed.

**Not part of the video plan:** caveman and ultracave (short replies) run only when the user turns them on; writing-for-agents is for editing CLAUDE.md/AGENTS.md, skills or prompts; context-budget answers questions about context use; handoff runs only when the user types `/handoff`; find-skills is for "is there a skill for X?".

**Budget:** usually 3-5 skills for a job; a full pipeline may touch more but still one aspect at a time. A loaded skill stays in context, so never load one just in case.

## 3. Announce the plan

Before processing, show one line with the detected sources (resolution/fps), the target (aspect, length, platform) and the preview port if one is needed, then a short table:

| Stage | Skill | Why |
|---|---|---|

Then continue. If the user said "plan only" or "dry run", stop after the table. If the user names a skill or says "skip X", follow that.

## 4. Run it in stages

1. **Plan** (studio-preproduction) if there's no brief/script yet.
2. **Edit** (studio-editing) to the cut, or **build** (studio-motion-graphics / studio-animation) when the video is made from code rather than footage.
3. **Refine:** color (studio-color), sound (studio-sound), VFX (studio-vfx), motion graphics and titles — in whatever order the job needs, each on copies.
4. **Caption** (studio-subtitles) once the picture is locked, so timings don't drift.
5. **Deliver** (studio-delivery): master once, then encode and QC each target. Include the wrap-up.

When invoking an aspect skill, pass the concrete task, the input files and the target as its argument.

## 5. Preview/render ports

P is the preview/render port from the ground rules. When a stage starts a local preview or server (Remotion Studio, a local web preview, a player):

1. **Check P is free** (this machine may already use it). Linux: `ss -ltnH "( sport = :P )"`; if `ss` is absent: `(: </dev/tcp/127.0.0.1/P) 2>/dev/null && echo taken`. Windows: `Get-NetTCPConnection -LocalPort P -State Listen -ErrorAction SilentlyContinue`. If taken, use the next free port from P+1 and tell the user.
2. **Start it on P explicitly:** Remotion Studio `npx remotion studio --port=P` (without the flag it picks its own port); HyperFrames `npx hyperframes preview --background --port P` (default 3002) or `npx hyperframes play --port P` (default 3003).
3. Bind to localhost; on a remote machine reach it over an SSH tunnel (`ssh -L P:localhost:P you@host`).
4. Stop anything you started when the task ends. Rendering straight to a file needs no port — prefer it for batch/headless work.

## 6. When skills disagree

Priority, highest first:

1. The user's explicit instructions, and the rights/consent rule
2. Not destroying source media (work on copies)
3. Technical correctness — sync, legal levels, correct color/transfer, readable captions
4. An aspect skill's specific recommendation
5. Convenience or defaults

Mention any conflict in one line and follow the higher priority.

## 7. Gaps

If no installed skill covers a need (a specific NLE, a codec, a DAW), say so, do what FFmpeg and the installed skills allow, and suggest `npx skills find <keyword>`. Suggest only free skills, and never install new skills mid-task without asking.

If part of the task belongs to another domain and that router is installed, hand that part over: a website or app UI to design-router; servers, networking or security to ops-router; scripts, voice-over text and captions copy to writing-router; launch and promo strategy to business-router. Say so in the plan.

## 8. Wrap-up

Finish with the skills used and what each contributed, the source files (untouched) and the new outputs with their paths, the target settings (codec, aspect, loudness, subtitle format), anything skipped because it was paid, and next steps.
