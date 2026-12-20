# Skill catalog

Reference for the business-router. 27 skills, all from `coreyhaines31/marketingskills` (MIT), the most installed marketing and sales set on skills.sh, plus the core set. Skills install in `~/.claude/skills/<name>/` for Claude Code, `~/.gemini/config/skills/<name>/` for Antigravity, `~/.agents/skills/<name>/` for Codex. When an entry is unclear, read that skill's SKILL.md.

**Cost:** every skill here is free (instructions only; no account, no API key). The skills mention paid tools as options; the router's free paths say what to use instead. **Port:** only if a page or tool is built or previewed: P from "Dev/preview port: N" (default 2369).

**How these were chosen:** the same 0-2 scale as the other modules; adoption is the all-time install count on skills.sh (Linkly AI's open export, December 2026). From the repo's 50-odd skills, the kit leaves out the ones that need paid accounts or spend money to be useful: `prospecting` (built around Apollo, Clay and ZoomInfo), `ads`, `attribution` and `conversion-tracking` (ad accounts), `revops` (a paid CRM), `analytics` (an analytics account), and `image` / `video` (AI generation services; the kit's video module covers video).

**Shared context:** most skills read `.agents/product-marketing.md`, which product-marketing creates. Make it once per product; every later task gets better.

---

## Foundation and research

- **product-marketing** (122K installs): creates and updates the product marketing context file (audience, problem, positioning, proof, voice). Run first.
- **customer-research** (150K): plans or synthesizes customer research: interviews, surveys, reviews, support tickets; turns them into jobs, pains and language. **Free path:** the user's own data and public reviews; no paid panels.
- **competitor-profiling** (128K): researches competitors into dated profiles (positioning, pricing, features, messaging). **Free path:** their public sites, pricing pages, changelogs and reviews; skip Semrush and Ahrefs.
- **competitors** (110K): builds "X vs Y" and "alternatives to X" pages that are fair and accurate.

## Strategy and commercialization

- **marketing-plan** (101K): a full marketing or go-to-market plan: goals, audience, positioning, channels, budget, timeline, metrics.
- **marketing-ideas** (180K): a large catalog of growth tactics, filtered to the product's stage and resources.
- **marketing-psychology** (205K): the behavioral science behind buying decisions, applied to a page, offer or campaign. Never for dark patterns.
- **offers** (93K): designs the offer itself: what's included, guarantees, bonuses, urgency that is real.
- **pricing** (116K): pricing and packaging: value metric, tiers, anchoring, freemium or trial, price tests. Its dollar figures are examples, not tools to buy.
- **launch** (111K): plans a product or feature launch: readiness, phases, channels, launch-day checklist.

## Conversion and retention

- **cro** (132K): finds why a page or form doesn't convert and what to change, in order of impact. Pairs with copywriting.
- **ab-testing** (109K): plans tests, sample sizes and duration, and reads results honestly. **Free path:** the site's own feature flags or a self-hosted open-source tool; no paid testing platforms.
- **onboarding** (105K): activation and first-run experience: the "aha" moment, checklists, empty states, emails.
- **churn-prevention** (151K): why customers cancel and what to do: cancel flows, save offers, dunning, health signals.
- **emails** (111K): automated sequences (welcome, nurture, trial, win-back): structure, timing and copy. Drafts only; sending needs the user's own email tool.

## Sales and growth

- **cold-email** (162K): B2B cold outreach: targeting, first lines, sequences, follow-ups, deliverability basics. Drafts only; the user sends.
- **sales-enablement** (152K): sales collateral: one-pagers, battle cards, objection handling, demo scripts, case studies.
- **lead-magnets** (145K): what to give away for an email and how to build it.
- **referrals** (103K): referral and affiliate programs, word of mouth.
- **community-marketing** (120K): building and growing an online community around the product.
- **public-relations** (85K): press coverage: angles, pitches, press releases, what to tell a reporter.
- **free-tools** (104K): plans a free tool as marketing (calculators, generators, graders). Building it goes to design-router.

## Search and copy

- **seo-audit** (290K; also in the design module): diagnoses SEO problems (crawling, indexing, on-page, speed, content). **Free path:** free checks; skip Screaming Frog, Ahrefs and Semrush.
- **ai-seo** (194K): getting cited and recommended in AI answers (ChatGPT, Perplexity, Google AI Overviews). Skip the paid trackers it lists.
- **programmatic-seo** (184K): many search pages from templates and data, without thin or duplicate content.
- **copywriting** (294K; also in the writing module): page copy (homepage, landing, pricing, product).
- **copy-editing** (188K; also in the writing module): seven sweeps for tightening and proofing existing copy.

## Core skills (installed with every module)

writing-for-agents, caveman and ultracave (user-started), handoff (`/handoff`), context-budget, find-skills. All free.

---

## Maintenance

- Check for updates: `npx skills check`. Update: `npx skills update -g`.
- Add a skill from the same repo: `npx skills add coreyhaines31/marketingskills --list` shows them all; add an entry here and a rule in SKILL.md. Add only skills that work without paid accounts.
