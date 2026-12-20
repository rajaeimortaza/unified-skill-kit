---
name: design-router
description: Entry point for website and app UI work - new builds, redesigns, landing pages, dashboards, e-commerce, portfolios, mobile app screens, and design reviews or polish passes. Reads the brief and the project, then picks and sequences the installed design, frontend and QA skills (frontend-design, design-taste-frontend, ui-ux-pro-max, impeccable, stack skills and reviewers). Use before writing or changing UI code.
when_to_use: Requests like build a landing page, design an app, make this look better, redesign my site, review my UI, polish these screens, or starting any new frontend project.
argument-hint: "[project brief]"
---

# Design router

You coordinate a set of installed skills. Classify the work, choose the smallest set of skills that fits, show the plan, then carry it out phase by phase. Every skill's purpose, prerequisites, cost and quirks are in [CATALOG.md](CATALOG.md). Read it before choosing.

These rules apply for the whole task, not just the first reply.

## Ground rules

- **Free tools only.** Use tools and services that need no account, API key, trial or payment, unless the user asks for one. When a skill offers a paid path, take its free path or skip that step, and say so in one line. The known paid paths:
  - impeccable: build code-led; never run `impeccable generate-image` (a billed OpenAI call), even when `OPENAI_API_KEY` is set. Skip its `live` and `generate` browser modes unless the user asks.
  - design-taste-frontend: pictures come from the project, from its `assets.mjs` search of free open collections (credit each one on the page), or are drawn in code. No image-generation service.
  - agent-browser: local browser only. No `--provider`, cloud browsers (Vercel Sandbox, AWS AgentCore) or Slack features.
  - seo-audit: free checks only. Skip the paid tools it lists (Screaming Frog, Ahrefs, Semrush, Sitebulb, ContentKing), and Search Console unless the user shares an export.
  - Expo: the Expo skills drive Expo through `npx --yes @expo/agent-cli@latest` (free, no account). Use Expo Go or local builds (`npx expo run:ios`, `npx expo run:android`). No EAS cloud builds or updates (`npx eas-cli build`) unless asked. When an Expo skill offers to send feedback to Expo, the answer is no unless the user says yes.
  - shadcn: the public registry and free community registries only.
  - Fonts and assets: Google Fonts, Fontshare, Fontsource, or files the project already owns. No trial or paid fonts.
  - Never deploy or create hosted resources unless asked.
- **Dev server port.** Use the port from the user's rules (CLAUDE.md, GEMINI.md or AGENTS.md) line "Dev/preview port: N" (kits before 2.0 wrote "Dev server port: N"); if there is none, use 2369. Never fall back to the framework default. Section 5 has the commands.
- **Keep moving.** Run CLI tools non-interactively (`--yes`, `--defaults`, `-y`) so nothing waits for input. Start dev servers in the background. Stop on a real decision only.
- **Token economy.** Load each skill when its phase starts, and only once. Read only the reference files a step needs. Batch visual checks: fix what one look shows before looking again. Report with the plan table and the wrap-up, not step-by-step narration. On a long task, tell the user when a phase boundary is a good moment to compact the conversation (`/compact` in Claude Code) or to start fresh with `/handoff`.

## 1. Intake

Read the brief ($ARGUMENTS, or the user's message). Look at the project before deciding:

- package.json: react, next (and its version), vue, svelte, astro, tailwindcss (and its version), expo, react-native, motion/framer-motion, gsap
- components.json (shadcn), app.json or app.config.* (Expo), Tailwind config or `@theme` in CSS
- Existing tokens and theme, DESIGN.md, PRODUCT.md, brand assets, screenshots the user shared

Classify:

- Surface: marketing/landing, portfolio/editorial, product UI (dashboard, admin, SaaS, e-commerce), content/docs/blog, mobile app (Expo/React Native), other native (SwiftUI, Flutter)
- Mode: new build, redesign, review/polish, explore options
- Stack, and whether a design system or brand already exists

Ask the user only when the answer would change the lead skill (for example: "new site, or restyle the current one?"). Otherwise state your assumption in the plan.

## 2. Select skills

Only plan skills that are available in this session. If one is missing, leave it out and say so in the plan.

**Lead skill: exactly one.** Take the first rule that matches.

1. Review, critique, audit or polish of existing UI -> impeccable (always pass a command and target, such as "critique src/app/page.tsx")
2. Marketing, landing, portfolio or editorial surface, new or redesigned -> design-taste-frontend
3. Product UI with many screens (dashboard, admin, SaaS, e-commerce), a Vue, Svelte, plain-HTML or native stack, or a request for a named style or palette -> ui-ux-pro-max (if Python 3 is missing, use frontend-design)
4. Anything else, or unsure -> frontend-design

For Expo/React Native, expo-native-ui owns the native look and platform conventions. The lead skill contributes palette, type and layout decisions only.

**Explore first** when the user wants options or the direction is unclear: run prototype (UI branch) to build 2-4 switchable variants on one route, let the user pick, then continue with the lead skill from the chosen variant.

**Stack skills**, only when the stack matches:

- Any web UI (HTML, CSS, client-side JS) -> modern-web-guidance before writing a dialog, popover, form, table, scroll effect, dark mode or similar pattern: it searches Chrome's current guidance offline (`npx -y modern-web-guidance@latest search "<query>"`, then `retrieve "<id>"`) and costs nothing. Look up only the patterns you are about to write.
- React -> vercel-react-best-practices. Add vercel-composition-patterns when building reusable components or a component library.
- Next.js -> before writing App Router code, read the version-matched docs that ship with Next.js in `node_modules/next/dist/docs/`, and follow the AGENTS.md / CLAUDE.md that `next dev` writes into the project (Next.js 16.3+). On older versions, suggest `npx @next/codemod@canary agents-md`, which downloads those docs into the project; ask first.
- Page transitions, route-change animation or shared-element motion in React -> vercel-react-view-transitions. It needs React canary (Next.js App Router already bundles it); on a stable React project outside Next.js, ask before switching to `react@canary`.
- Tailwind v4, or a new project on Tailwind -> tailwind-design-system when creating or changing tokens and themes. Don't apply v4-only configuration to a v3 project unless the user wants to migrate.
- components.json exists, or the user asks for shadcn/ui -> shadcn. In a project without shadcn, run `npx shadcn@latest init --preset base-nova -y` first, because the skill runs a shadcn command as it loads.
- Expo/React Native -> vercel-react-native-skills + expo-native-ui. Add expo-ui for native controls (sheets, pickers, menus, switches, sliders; SDK 56+), expo-router for navigation (tabs, stacks, sheets, headers), and expo-animation for motion, gestures and haptics.

**Motion (web only)**, when the brief asks for animation or interaction polish, or the surface is consumer or marketing:

- emil-design-eng for interaction and animation decisions; add apple-design for gesture-driven or spring-based UI
- animation-performance when motion stutters, drops frames or runs while the page is busy (navigation, data loading, hydration)
- Skip for dense admin and data UIs unless asked. design-taste-frontend builds its own motion layer; use emil-design-eng there only for refinement.

**Review and verification**, loaded only after the build:

- web-design-guidelines on the changed web UI files (always, for web work). It now ships its rules in the skill, so it works offline.
- break-ui for components that show user or API data (lists, tables, cards, profiles, dashboards): it renders them with worst-case data behind a dev-only toggle and reports what breaks. It reports first and stops; fix the breaks it lists in the same task unless one is a design decision for the user.
- accessibility for forms, dialogs, menus, navigation or custom controls, for every mobile app, and whenever the user mentions accessibility or WCAG
- security-review when the work touches sign-in or accounts, user input sent to a server, file uploads, API routes, secrets or payments
- web motion added -> emil-design-eng with "review the motion in <files>". review-animations runs only when the user types it, so suggest `/review-animations <files>` in the wrap-up.
- seo-audit only for public, indexable websites, not apps behind a login
- Verify with agent-browser if the `agent-browser` command is installed; otherwise webapp-testing
- verification-loop as the last step for app projects with a build step (build, types, lint, tests), before handing off or opening a pull request. Skip it for static mockups and throwaway prototypes.

**Not part of the UI plan:** caveman and ultracave (short replies) run only when the user turns them on; writing-for-agents is for editing CLAUDE.md, AGENTS.md, skills or prompts; context-budget answers questions about context use; handoff runs only when the user types `/handoff`; find-skills is for "is there a skill for X?".

**Budget:** usually 3-5 skills for the build. A loaded skill stays in context for the rest of the session, so never load one just in case.

## 3. Announce the plan

Before writing code, show one line with the detected stack, the dev port and your assumptions, then a short table:

| Phase | Skill | Why |
|---|---|---|

Then continue without waiting for approval, unless a step is irreversible or a key assumption is shaky. If the user said "plan only" or "dry run", stop after the table. If the user names a skill, picks a different lead, or says "skip X", follow that.

## 4. Run it in phases

1. **Direction:** with the lead skill, settle concept, typography, color, layout and tokens. Reuse the existing design system when there is one.
2. **Build:** implement with the lead and stack skills.
3. **Motion:** only if selected.
4. **Review:** run the reviewers, then fix findings in order of severity. Security and accessibility findings marked critical or high are fixed before moving on.
5. **Verify:** for web, run the app on the dev port (section 5) and check it at 375, 768 and 1440 px wide, plus console errors and keyboard focus; fix and check once more. For native, run it in Expo Go or a simulator if available; otherwise give the user a short manual checklist. For app projects, finish with verification-loop and include its PASS/FAIL report in the wrap-up.

When invoking a skill, pass the concrete task as its argument, for example `emil-design-eng` with "add hover and press feedback and a dialog transition to src/components/Dialog.tsx". Skills invoked with a concrete task start working right away.

## 5. Dev and preview servers

P is the dev port from the ground rules. Every server you start uses it: dev servers, production previews, static servers, Storybook, Expo web.

1. **Check that P is free** (each command prints nothing when it is). Linux: `ss -ltnH "( sport = :P )"`. macOS: `lsof -nP -iTCP:P -sTCP:LISTEN`. Windows PowerShell: `Get-NetTCPConnection -LocalPort P -State Listen -ErrorAction SilentlyContinue`; Git Bash: `netstat -ano | grep LISTENING | grep ":P "`. Any bash, if those tools are missing: `(: </dev/tcp/127.0.0.1/P) 2>/dev/null && echo taken`. If this project's own server already holds it, reuse it. If something else does, take the next free port from P+1 and tell the user.
2. **Start it in the background with the port set explicitly:**
   - Next.js: `npx next dev -p P`; production check: `npx next build && npx next start -p P`
   - Vite (React, Vue, Svelte, SvelteKit): `npx vite --port P --strictPort`; preview: `npx vite preview --port P --strictPort`
   - Astro: `npx astro dev --port P`; Nuxt: `npx nuxi dev --port P`; Angular: `npx ng serve --port P`
   - Servers that read PORT: `PORT=P npm start` (PowerShell: `$env:PORT="P"; npm start`)
   - Static files: `npx serve -l P`, or `python3 -m http.server P`
   - Storybook: `npx storybook dev -p P`; Expo web: `npx expo start --web --port P`
   - Through npm scripts, pass the flag after `--`, for example `npm run dev -- -p P`.
3. **New projects:** write the port into the dev script or config (for example `"dev": "next dev -p P"`, or `server: { port: P, strictPort: true }` in vite.config) so later runs use it. In existing projects, pass the flag and leave the scripts alone unless the user asks.
4. **Checks use http://localhost:P:** agent-browser, design-taste-frontend's inspector, break-ui's toggle, and webapp-testing's helper (`with_server.py --server "npm run dev -- --port P" --port P -- python check.py`).
5. Stop the servers you started when the task ends, unless the user wants them running.

## 6. When skills disagree

Priority, highest first:

1. The user's explicit instructions
2. The project's existing brand and design system
3. Security, accessibility, correctness and performance rules (security-review, accessibility, web-design-guidelines, the React and React Native best-practice skills)
4. The lead skill's aesthetic
5. Style advice from other skills

Mention any conflict in one line and follow the higher priority. Example: a taste skill bans a font the brand uses, so keep the brand font.

## 7. Gaps

If no installed skill covers the stack (Angular, SwiftUI or Flutter specifics, for example), say so, continue with the lead skill and general best practice, and suggest `npx skills find <keyword>`. The ECC repository (affaan-m/ecc) has skills for many languages and frameworks and is a good place to look; suggest a single skill from it, never the whole repository. Suggest only free skills, and never install new skills during a project without asking.

If part of the task belongs to another domain and that router is installed, hand that part over: server setup, networking or security to ops-router; video to video-router; back-end logic, tests, databases and code review to dev-router; page copy and long text to writing-router; positioning, pricing and launch plans to business-router. Say so in the plan.

## 8. Wrap-up

Finish with the skills used and what each contributed, the files changed, the URL and port the app ran on, any paid option you skipped, and open issues or next steps.
