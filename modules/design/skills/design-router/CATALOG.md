# Skill catalog

Reference for the design-router. One entry per installed skill: what it is for, when to use it, what it needs, what it costs, and quirks. 28 skills come from skills.sh and 3 are bundled from ECC (near the end), plus the 6 core skills for prompts, tokens and finding skills. Skills are installed in `~/.claude/skills/<name>/` for Claude Code, `~/.gemini/config/skills/<name>/` for Antigravity, `~/.agents/skills/<name>/` for Codex (or `.claude/skills/` / `.agents/skills/` for a project install). When an entry is unclear, read that skill's SKILL.md.

**Cost:** every skill here is free: open source, no account, no API key. A "Paid options to skip" line names the optional paid paths a skill mentions; the router's ground rules say how to avoid them. "Network" means the skill downloads something free at run time.

**Port:** P below is the dev port from the user's rules file ("Dev/preview port: N" in CLAUDE.md, GEMINI.md or AGENTS.md, default 2369). Other local ports the tools use: impeccable's live helper 8400, agent-browser's dashboard 4848, Chrome's debugging port 9222. None of them is 3000.

---

## Lead design direction (exactly one per project)

### frontend-design (anthropics/skills)
- **Role:** default lead for new UI.
- **Use when:** building new pages, components or apps where a distinctive, intentional look matters and no more specific rule applies. Works with plain HTML/CSS/JS, React or Vue.
- **Don't use when:** a strict existing design system must be followed exactly, or for dense product UI with many conventional screens (prefer ui-ux-pro-max).
- **What it does:** grounds the design in the subject and audience, writes a compact plan (4-6 named colors, typefaces and roles, layout concept, principles), checks the plan against the brief and revises anything generic, then builds and self-critiques. Calls out the common tells of generated pages.
- **Needs:** nothing extra. **Cost:** free.

### design-taste-frontend (leonxlnx/taste-skill, "tasteskill v2")
- **Role:** lead for marketing, landing, portfolio and editorial sites, new or redesigned.
- **Use when:** landing pages, portfolios, brand sites, product pages, one-pagers, or briefs asking for something premium, bold or award-style. Also redesigns and reviews of those pages. It has a separate run for app screens, but the router sends multi-screen product UI to ui-ux-pro-max.
- **What it does:** inventories what is unique to the subject, deals three researched art directions from a study of 247 gallery sites (`scripts/draw.mjs`), builds tokens first, then the hero and each section from its blueprint, finds or draws real imagery, gates the page with `lint.mjs` and `inspect.mjs` (a real browser at 1440, 768 and 390 px, screenshots in `.taste-skill/inspect/`), critiques the screenshots for up to three rounds, then builds a required motion layer.
- **Needs:** Node 22+ and an installed Chrome, Edge or Chromium (or `CHROME_PATH` pointing to one; Windows finds Edge on its own, and on Ubuntu Server see the kit's docs/GUIDE.md, "Ubuntu Server"). Works in any stack and keeps the project's stack. Writes working files to `.taste-skill/` in the project.
- **Cost:** free. `assets.mjs` searches free open collections (Openverse, Wikimedia Commons, Art Institute of Chicago, the Met, Internet Archive, NASA) with no API key, using the network. Every found picture must be credited on the page (`assets.mjs --credits` prints the lines).
- **Paid options to skip:** it uses an image-generation tool when one is available; don't add one.
- **Quirks:** strict bans on common "AI tells" (certain fonts, palettes, layouts); an existing brand overrides them. Its last check runs on a production build (`next build && next start`, `vite build && vite preview`): start those on port P, because `next start` otherwise takes 3000. Fonts in its library come from Google Fonts and Fontshare (free).

### ui-ux-pro-max (nextlevelbuilder/ui-ux-pro-max-skill)
- **Role:** lead for product UI, and a design-system lookup for any project.
- **Use when:** dashboards, admin panels, SaaS, e-commerce, fintech or health apps; Vue, Svelte, plain HTML, SwiftUI, Flutter or React Native projects; requests for a named style or palette; quick palette or font-pairing decisions.
- **Don't use when:** the user wants a one-off, highly bespoke marketing concept (prefer design-taste-frontend or frontend-design).
- **What it does:** searches a local database (79 styles, 192 product palettes and reasoning profiles, 74 font pairings, 119 UX guidelines, icons, charts, 22 stacks) and generates a design system for the product type.
- **Needs:** Python 3, standard library only. Without Python, fall back to frontend-design. **Cost:** free, works offline.
- **Quirks:** its commands are written for plugin installs (`python "${CLAUDE_PLUGIN_ROOT}/.claude/skills/ui-ux-pro-max/scripts/search.py" ...`). For this install, run the script from the skill folder instead: `python3 ~/.claude/skills/ui-ux-pro-max/scripts/search.py "<query>" --design-system` (Antigravity: `~/.gemini/config/skills/ui-ux-pro-max/...`; Codex: `~/.agents/skills/ui-ux-pro-max/...`). On Windows the same path works in Git Bash; in PowerShell use `py -3 "$HOME\.claude\skills\ui-ux-pro-max\scripts\search.py" ...`. For a project install, use `.claude/skills/ui-ux-pro-max/...` in the project.

### impeccable (pbakaus/impeccable)
- **Role:** lead for critique, audits and polish of UI that already exists. It can also build new surfaces.
- **Use when:** "review my UI", "polish this", "make it bolder" or "quieter", typography or color fixes, pre-launch audits, or projects that keep PRODUCT.md / DESIGN.md.
- **What it does:** commands such as shape, critique, audit, polish, bolder, quieter, distill, harden, animate, colorize, typeset, layout, clarify, adapt and optimize. It reads PRODUCT.md, DESIGN.md and existing tokens to stay on-brand, and checks rendered results at the sizes they ship at.
- **How to invoke:** always pass a command and target, for example "critique src/app/page.tsx" or "polish the pricing section". Without an argument it only shows a menu.
- **Needs:** it runs its launcher once per session (`scripts/impeccable context`, or `impeccable.cmd` on Windows), which uses a bundled engine binary or downloads one from the project's GitHub releases on first run (network, free).
- **Cost:** free.
- **Paid options to skip:** `impeccable generate-image` calls OpenAI's image API, billed to `OPENAI_API_KEY`, and the launcher reports image generation as available whenever that key is set; build code-led instead. The `live` and `generate` modes open a browser picker and start extra AI sessions (an `ANTHROPIC_API_KEY`, if set, is billed); skip them unless the user asks.
- **Quirks:** install only this skill from its repo; the repo also ships a separate `frontend-design` that would clash with Anthropic's. It may offer to install a design-detector hook into Claude Code settings; it asks first, and each UI edit then adds a short reminder to the context.

---

## Exploration

### prototype (mattpocock/skills)
- **Role:** decide on a direction before committing.
- **Use when:** the user asks for options, directions or variations, or isn't sure what it should look like. A second branch tests whether a state model or logic feels right.
- **What it does:** builds throwaway code that answers one question. The UI branch produces several radically different variations on a single route, switchable with a URL parameter and a floating bar.
- **After:** record the user's pick, delete the prototype or fold the winner in, then continue with the lead skill. **Cost:** free.

---

## Motion and interaction (web)

### emil-design-eng (emilkowalski/skills)
- **Role:** interaction and animation craft while building, and the router's motion reviewer.
- **Use when:** adding or refining animations, transitions, hover and press states, and the small details that make UI feel finished; reviewing motion code ("review the motion in <files>").
- **Don't use when:** dense admin UIs (unless asked) or native apps (use expo-animation).
- **How to invoke:** pass the concrete task. (Older copies replied with only a greeting when auto-loaded; the author fixed that in December 2026, so run `npx skills update` if you still see it.) **Cost:** free.

### apple-design (emilkowalski/skills)
- **Role:** fluid, gesture-driven and spring-based UI on the web, based on Apple's interface talks.
- **Use when:** drag, swipe, sheets, carousels, interruptible or velocity-aware animation.
- **How to invoke:** pass the task. **Cost:** free.

### animation-performance (emilkowalski/skills) - new in 2.1
- **Role:** keeps web animation inside the frame budget.
- **Use when:** an animation is janky, stutters or drops frames, or motion runs while the page is busy (navigation, data loading, hydration).
- **What it does:** moves motion to composite-only properties (`transform`, `opacity`), off the main thread (CSS or WAAPI) when the page is busy, and finds the cause of dropped frames. Read-only analysis first, then fixes.
- **Adoption:** 162.7K installs on skills.sh; Gen Agent Trust Hub, Socket and Snyk audits all pass. **Cost:** free; instructions only.

### review-animations (emilkowalski/skills)
- **Role:** strict review of web motion code. **The user runs it:** its author set it so only a typed `/review-animations <files>` starts it, and Claude can't invoke it. The router suggests the command in the wrap-up when web motion changed.
- **What it does:** reviews easing, duration, springs, gestures, performance and accessibility (including reduced motion). Flags by default; approval is earned.
- **Cost:** free. Its description isn't loaded into context, so it costs no tokens until typed.

---

## Web stack

### vercel-react-best-practices (vercel-labs/agent-skills)
- **Use when:** writing or reviewing React or Next.js code.
- **What it does:** 70 performance rules in 8 categories, ordered by impact: request waterfalls and bundle size first, then server performance, re-renders, rendering and JavaScript details. **Cost:** free.

### vercel-composition-patterns (vercel-labs/agent-skills)
- **Use when:** building reusable components or a component library, or refactoring components with many boolean props.
- **What it does:** compound components, context providers, lifting state, explicit variants, and React 19 APIs.
- **Don't use when:** one-off pages with no shared components. **Cost:** free.

### vercel-react-view-transitions (vercel-labs/agent-skills) - new in 2.1
- **Use when:** page transitions, animated route changes, shared-element transitions, list reorder or Suspense reveal animations in React or Next.js.
- **What it does:** React's `<ViewTransition>` component and `addTransitionType` on top of the browser's View Transition API, with CSS recipes and an audit-first implementation order. No animation library needed.
- **Needs:** React canary. Next.js App Router already bundles it (don't install `react@canary` there); elsewhere ask before switching. `router.back()` and the browser back button don't animate.
- **Adoption:** about 104K installs on skills.sh. **Cost:** free; MIT.

### modern-web-guidance (GoogleChrome/modern-web-guidance) - new in 2.1
- **Role:** current web-platform patterns from the Chrome team (with the Edge team), so code uses native browser features instead of old workarounds.
- **Use when:** writing or changing HTML, CSS or client-side JS for a specific pattern: dialogs, popovers, anchor positioning, forms and validation, tables, dark mode, container queries, view transitions, scroll-driven effects, Core Web Vitals (LCP, INP, CLS).
- **How it works:** `npx -y modern-web-guidance@latest search "<2-5 word query>"`, then `retrieve "<id>"` for the matching guide. The search model runs offline on the CPU; no API key or account. The first run downloads the npm package (about 16 MB). Skip `legacy-scan` unless the user asks to modernize a whole codebase.
- **Don't use when:** back-end, build tooling or tests; its own description says so.
- **Note:** its description says "MANDATORY, execute first" for any web task. The router narrows that: look up only the patterns you are about to write.
- **Adoption:** the npm package has about 1.1M downloads a month. **Cost:** free; Apache-2.0. (Chrome's own installer, `npx modern-web-guidance install`, is optional and interactive; the kit installs the skill with the skills CLI instead.)

### Next.js (no skill)
The former `next-best-practices` skill was retired by Vercel. Its knowledge now ships with Next.js itself: version-matched docs in `node_modules/next/dist/docs/`, and an AGENTS.md / CLAUDE.md that `next dev` writes into the project (Next.js 16.3+). On older versions, `npx @next/codemod@canary agents-md` downloads the docs into `.next-docs/` and points AGENTS.md at them (it writes files; ask first). Optional workflow skills for Cache Components live in `vercel/next.js` (`next-cache-components-optimizer`, `next-cache-components-adoption`). All free.

### shadcn (shadcn-ui/ui)
- **Use when:** components.json exists, or the user wants shadcn/ui.
- **What it does:** adds, searches, fixes, styles and composes shadcn components using the project's own config. It runs CLI commands with the project's package runner (npx, pnpm dlx or bunx).
- **Cost:** free. **Paid options to skip:** private or paid registries (they need a token); use the public registry and free community registries.
- **Quirks:** it runs `npx shadcn@latest info --json` as it loads. In a project without shadcn that can fail and stop the skill from loading, so run `npx shadcn@latest init --preset base-nova -y` first or skip it. Claude invokes it automatically; it doesn't appear in the `/` menu.

### tailwind-design-system (wshobson/agents)
- **Use when:** creating or changing tokens, themes or component variants in a Tailwind v4 project, or starting a new Tailwind project; migrating v3 to v4.
- **What it does:** CSS-first configuration with `@theme`, OKLCH colors, CVA variants, dark mode, container queries.
- **Don't use when:** a Tailwind v3 project that isn't migrating. Its configuration examples are v4. **Cost:** free.

---

## Mobile (Expo / React Native)

### vercel-react-native-skills (vercel-labs/agent-skills)
- **Use when:** any React Native or Expo work.
- **What it does:** rules for list performance (virtualized lists, memoization), animations (Reanimated, GPU-friendly properties), native navigation, expo-image, Pressable, safe areas and native modals. **Cost:** free.

### expo-native-ui (expo/skills)
- **Role:** owns native look and platform conventions on Expo (it replaces the former `building-native-ui`).
- **Use when:** designing or building Expo screens.
- **What it does:** Apple Human Interface Guidelines styling, semantic colors, native controls, SF Symbols, media, visual effects, gradients, storage and responsive layout. Sends navigation to expo-router, motion to expo-animation, and native controls to expo-ui.
- **Cost:** free. **Paid options to skip:** it names `eas build` (Expo's cloud build service, paid beyond a free quota) for custom native code; use Expo Go first, then local builds (`npx expo run:ios` / `npx expo run:android`).

### expo-ui (expo/skills)
- **Use when:** sheets, pickers, sliders, switches, menus and grouped form sections in Expo apps.
- **What it does:** the `@expo/ui` package: real SwiftUI on iOS and Jetpack Compose on Android. The universal layer needs Expo SDK 56+ and works in Expo Go. Not a virtualized list (use FlatList or FlashList for long lists).
- **Needs:** Node, for its component-list script. **Cost:** free.

### expo-animation (expo/skills)
- **Use when:** animating anything in an Expo app: gestures, sheets, screen transitions, press feedback, haptics, motion that stutters on device.
- **What it does:** decides whether and how to animate, then writes it with Reanimated, Gesture Handler, Expo Router and expo-haptics. Made with Emil Kowalski. **Cost:** free.

### expo-router (expo/skills)
- **Use when:** navigation in Expo apps.
- **What it does:** file-based routes, groups and dynamic routes, Link with previews and context menus, native Stack, modals and form sheets, NativeTabs, headers, toolbars and search bars. **Cost:** free.

---

## Review and verification

### web-design-guidelines (vercel-labs/agent-skills)
- **Use when:** after any web UI change, or when asked to review UI, UX or accessibility.
- **How to invoke:** pass file paths or globs, for example "src/components/**/*.tsx".
- **What it does:** checks the files against Vercel's Web Interface Guidelines and reports issues as short `file:line` findings. Since December 2026 the guidelines are pinned inside the skill (`references/command.md`), so it no longer downloads anything.
- **Cost:** free; works offline.

### break-ui (emilkowalski/skills) - new in 2.1
- **Use when:** a component shows user or API data: member lists, tables, cards, profiles, dashboards, comments.
- **What it does:** finds the realistic worst case for every value the component renders (long names, unbreakable emails, one-letter names, missing fields, huge counts, empty lists, non-Latin text, emoji, extreme numbers), puts it behind a dev-only "Demo data / Worst case" toggle, checks it at the real container width, 320 px, dark mode and RTL, then reports each break with a fix. It looks up real limits in validation schemas and migrations.
- **Quirk:** it reports first and stops, because some fixes are design decisions (truncate or wrap?). The router fixes the clear ones and asks about the rest. Remove the toggle before shipping if the project doesn't want it.
- **Adoption:** about 148K installs; Snyk scan passed. **Cost:** free; instructions only.

### seo-audit (coreyhaines31/marketingskills)
- **Use when:** public, indexable sites (marketing, content, e-commerce) before launch.
- **Don't use when:** apps behind a login, prototypes, internal tools.
- **What it does:** checks crawlability, indexing, technical SEO, on-page elements, content and structured data, then gives a prioritized fix list.
- **Cost:** free. **Paid options to skip:** it lists Screaming Frog, Ahrefs, Semrush, Sitebulb and ContentKing "if available"; don't ask for them. Google Search Console is free but needs the site owner's account: use it only if the user shares an export. Free public testers (PageSpeed Insights, Rich Results Test) need no account.
- **Quirk:** schema added by JavaScript is invisible to plain fetches; check it in a rendered page (agent-browser or webapp-testing).

### agent-browser (vercel-labs/agent-browser)
- **Use when:** verifying the running site: open http://localhost:P, click through, take screenshots at several widths, read accessibility snapshots.
- **Needs:** its CLI (`npm install -g agent-browser`, then `agent-browser install`, which downloads a free Chrome for Testing). The skill is a stub that loads its real instructions from the CLI (`agent-browser skills get core`). If the CLI isn't installed, use webapp-testing.
- **Cost:** free when used with the local browser. **Paid options to skip:** cloud browser providers (`--provider`), Vercel Sandbox, AWS Bedrock AgentCore; its Slack and Electron features are out of scope. Its optional `skills get vercel` guide is only for protected Vercel deployments.

### webapp-testing (anthropics/skills)
- **Use when:** verifying a local web app when agent-browser isn't available, or writing scripted UI checks.
- **What it does:** Python Playwright scripts with a helper (`scripts/with_server.py`) that starts the dev server; screenshots, DOM inspection, console logs. Run its helper scripts with `--help` before reading their source. Its examples use ports 3000 and 5173; pass P instead: `python scripts/with_server.py --server "npm run dev -- --port P" --port P -- python check.py`.
- **Needs:** Python 3 with Playwright (`pip install playwright`, then `playwright install chromium`). On Ubuntu 23.04 and later, system Python refuses `pip install`; use a virtual environment (see the kit's docs/GUIDE.md, "Ubuntu Server"). **Cost:** free.

---

## Prompts and token use (not part of the UI plan)

Claude Code's built-in Concise output style (`/output-style concise`, or the kit's `install.sh --lean`) shortens every reply the same way caveman does, without a skill. caveman is the on/off switch for one session; ultracave goes further.

### writing-for-agents (mattpocock/skills)
- **Role:** prompt engineering for anything an agent reads: CLAUDE.md, AGENTS.md, skills, and prompts.
- **Use when:** creating or editing a skill or CLAUDE.md, or when the user asks to tighten a prompt (`/writing-for-agents improve this prompt: ...`).
- **What it does:** treats always-loaded text as a per-turn token cost ("context load"), moves detail behind pointers (progressive disclosure), sharpens completion criteria, replaces restated ideas with one precise word, prefers positive instructions over prohibitions, and prunes duplicates, stale lines and no-ops. Has a second file on skill mechanics.
- **Cost:** free; instructions only.

### caveman (juliusbrussee/caveman)
- **Role:** short replies on demand, to save output tokens.
- **Use when:** the user types `/caveman`, or says "caveman mode", "talk like caveman", "be brief" or "less tokens". It stays on for the session until "stop caveman" or "normal mode"; `/caveman status` shows the mode.
- **What it does:** answer first, no greeting, hedging or recap, code changes shown as the changed lines with a little context, one status line per phase of tool work. Code, commands, paths, numbers and errors stay exact, and it keeps the user's language. It switches back to full prose for security warnings, irreversible actions, questions to the user, and anything saved outside the chat (code, comments, docs, commits), so website copy is unaffected.
- **Measured effect** (the author's test on claude-opus-5-5, ten questions, one run): about as short as simply asking "Answer concisely", which was about 38% shorter than an unprompted answer.
- **Cost:** free; instructions only.

### ultracave (juliusbrussee/caveman)
- **Role:** maximum compression: fragments, one word when one word is enough, each fact once.
- **Use when:** the user types `/ultracave` or `/caveman ultra`. Claude can't start it; it stays on until "stop caveman" or "normal mode".
- **Measured effect** (same test): replies about 57% shorter than unprompted by characters; the author reports about 35% fewer output tokens than "Answer concisely".
- **Cost:** free. Its description isn't loaded into context, so it costs no tokens until typed.

### find-skills (vercel-labs/skills) - new in 2.2
- **Use when:** the user asks whether a skill exists for a task. Searches skills.sh with `npx skills find`, prefers well-installed skills, and offers to install one only if the user agrees. The most installed skill on skills.sh (about 4.9M). **Cost:** free.

### handoff (mattpocock/skills) - new in 2.1
- **Role:** ends a long session cheaply: instead of carrying a huge context forward, it writes a compact handoff document so a fresh session (or another agent: Claude Code, Codex, Antigravity) continues the work.
- **Use when:** the user types `/handoff [what the next session is for]`. Claude can't start it on its own.
- **What it does:** summarises goals, decisions, open questions, files and artifacts (by path, not copied), suggests which skills the next session should load, and redacts keys, passwords and personal data. Saves to a temporary file.
- **Adoption:** about 635K installs on skills.sh. **Cost:** free. Its description isn't loaded into context, so it costs no tokens until typed.

### context-budget (affaan-m/ecc) - new in 2.1
- **Role:** answers "how much context is left / what is using it".
- **Use when:** the user asks about remaining context, token overhead, or what their installed skills, rules and MCP servers cost.
- **What it does:** points to the agent's own meter (`/context` in Claude Code, the context indicator in Codex) without scanning files; only when asked explicitly, it audits one named install root and ranks the biggest savings.
- **Adoption:** about 5.3K installs, low risk in the skills.sh audit. **Cost:** free; instructions only.

---

## Bundled from ECC (affaan-m/ecc)

Copied unchanged from ECC at commit 794513a (Dec 19, 2026), MIT license. These are plain instructions with no scripts. They don't depend on the rest of ECC, and `npx skills update` doesn't track them.

### accessibility
- **Role:** accessibility review and implementation guidance, after the build or while building forms and controls.
- **Use when:** forms, dialogs, menus, navigation or custom controls; every mobile app (web-design-guidelines doesn't cover native); whenever the user mentions accessibility, WCAG or compliance.
- **What it does:** WCAG 2.2 Level AA: semantic roles and labels, focus management and visible focus, 4.5:1 text contrast, minimum target sizes (24x24 CSS px on web, 44x44 pt native), live regions, reflow at 400% zoom. Includes a mapping between web ARIA, iOS SwiftUI and Android Compose.
- **Pairs with:** web-design-guidelines (web) and expo-native-ui (Expo). Fix critical findings before moving on. **Cost:** free.

### security-review
- **Role:** security checklist for app features.
- **Use when:** the work touches sign-in or accounts, user input sent to a server, file uploads, API routes, secrets, or payments.
- **Don't use when:** static marketing pages with no forms or back end.
- **What it does:** secrets handling, input validation, SQL injection, authentication and authorization (including Supabase row-level security), XSS and Content-Security-Policy, CSRF, rate limiting, sensitive data in logs and errors, dependency audits, plus a pre-deployment checklist.
- **Cost:** free (`npm audit` and the checks are free).
- **Quirks:** it has a Solana section and a separate AWS file (`cloud-infrastructure-security.md`); skip them unless the project uses those. It suggests `npm audit fix` and `npm update`, which change dependencies; report what `npm audit` finds and ask before running either.

### verification-loop
- **Role:** final code-quality gate for app projects.
- **Use when:** an app with a build step is finished, before handing off or opening a pull request.
- **Don't use when:** static mockups, throwaway prototypes, or projects with no build, lint or tests.
- **What it does:** six phases (build, type check, lint, tests with coverage, a secret and console.log scan, diff review) ending in a PASS/FAIL report. Since 2.1's refresh it prefers the project's own configured checks and coverage threshold, runs its fallback secret scan without printing the matched text, and treats a cached test failure as blocking until a fresh run passes.
- **Cost:** free.
- **Quirks:** its commands are written for bash (`tail`, `sed`, `grep`). On Windows without Git Bash, run the PowerShell equivalents. It mentions ECC's 80% coverage minimum "where applicable": outside ECC-style projects, use the project's own threshold, report the number, and don't treat a project without tests as a failure unless the user wants tests.

---

## Maintenance

- Check for updates: `npx skills check`. Update: `npx skills update -g` (or without `-g` for a project install). The three bundled ECC skills are updated by installing a newer kit, or by switching to the CLI copies (`npx skills add affaan-m/ecc --skill accessibility -g -a <agent> -y`, and the same for security-review and verification-loop).
- Add a skill: install it (`npx skills add <repo> --skill <name> -g -a claude-code -y`), add an entry here with its cost, and add a selection rule in SKILL.md. Add only free skills.
- Remove a skill: `npx skills remove <name> -g -a claude-code -y`, then delete its entry here and any rule that names it.
- Claude Code picks up edits to these files without a restart.
