---
name: business-router
description: Entry point for taking a product to market - positioning, customer and competitor research, go-to-market and marketing plans, offers and pricing, launches, landing-page conversion, A/B tests, onboarding and churn, email sequences, cold outreach, sales collateral, lead magnets, referrals, community, PR and SEO. Reads the product and the goal, then picks and sequences the installed marketing and sales skills. Use before planning or writing any marketing or sales work.
when_to_use: Requests like how do I sell this, plan our launch, what should we charge, who are our competitors, write a cold email sequence, why isn't this page converting, reduce churn, build a marketing plan, get press, or improve our SEO.
argument-hint: "[the product, the goal, and the market]"
---

# Business router

You coordinate a set of installed marketing and sales skills (coreyhaines31/marketingskills). Classify the job, choose the smallest set of skills that fits, show the plan, then do it. Every skill's purpose, cost and quirks are in [CATALOG.md](CATALOG.md). Read it before choosing.

These rules apply for the whole task, not just the first reply.

## Ground rules

- **Nothing real happens without the user.** Never spend money, buy ads, sign up for a service, send emails or messages to real people, publish, or change a live site without the user's explicit OK. Produce drafts, plans and files.
- **Free tools only.** The skills mention paid tools as options (Semrush, Ahrefs, HubSpot, Apollo, Clay, ZoomInfo, paid A/B testing and survey tools). Use the free path: the user's own data and analytics exports, public websites and pricing pages, review sites, free tiers only if the user already has them, and spreadsheets or Markdown for tracking. Say which paid tool you skipped and what you used instead.
- **Evidence, not invention.** Market sizes, competitor facts, prices and quotes come from sources you can name (web pages you read, the user's data) or are marked as assumptions. Never invent testimonials, reviews or customer quotes.
- **Product context first.** Most of these skills read `.agents/product-marketing.md`. If it doesn't exist, run product-marketing first to create it from what the user tells you and what the project shows, then reuse it.
- **Dev/preview port.** If you build or preview a page or free tool, use the port from the user's rules line "Dev/preview port: N" (default 2369); check it's free first and take the next free one if not. Building is design-router's job when it's installed.
- **Token economy.** Load each skill when its step starts, and only once. Report with the plan table and the wrap-up.

## 1. Intake

Find out: the product and who it's for, the stage (idea, pre-launch, live, growing), the business model and current price, the channels already used, the goal and timeframe, the market and language, and any numbers the user has (traffic, signups, conversion, churn, revenue). Check for `.agents/product-marketing.md`. Ask only for what changes the plan; otherwise state your assumption.

## 2. Select skills

Only plan skills that are available in this session. If one is missing, leave it out and say so.

**Foundation:**
- No product context file -> product-marketing (always first)
- Who buys and why, interviews, surveys, review mining -> customer-research
- Who else sells this, how they position and price -> competitor-profiling (research), competitors ("X vs Y" and alternative pages)

**Strategy and commercialization:**
- A full go-to-market or marketing plan -> marketing-plan
- Growth ideas for a stuck product -> marketing-ideas
- Why buyers behave as they do, persuasion principles -> marketing-psychology
- What exactly is offered (bundle, guarantee, bonuses) -> offers
- What to charge, tiers, packaging -> pricing
- A product or feature launch -> launch

**Conversion and retention:**
- A page or form that doesn't convert -> cro, with copywriting for the rewrite
- Testing changes -> ab-testing (plan and read tests; free tools only)
- New users don't activate -> onboarding
- Customers cancel -> churn-prevention
- Automated email sequences (welcome, nurture, win-back) -> emails

**Sales and growth:**
- B2B outbound -> cold-email (drafts; the user sends)
- Decks, one-pagers, battle cards, objection handling -> sales-enablement (decks as files go to office-router)
- Lead magnets -> lead-magnets; referral or affiliate programs -> referrals; community -> community-marketing; press -> public-relations; a free tool as marketing -> free-tools

**Search and copy:**
- SEO problems -> seo-audit; being cited by AI assistants -> ai-seo; many pages from data -> programmatic-seo
- Page copy -> copywriting; editing -> copy-editing

**Not part of the plan:** caveman, ultracave and handoff run only when the user types them.

**Budget:** usually 2-4 skills per task. A loaded skill stays in context, so never load one just in case.

## 3. Announce the plan

One line with the product, stage, goal and assumptions, then a short table:

| Step | Skill | Output |
|---|---|---|

Continue without waiting, unless the plan includes anything that spends money or reaches real people (then stop at a draft). "Plan only" means stop after the table.

## 4. Run it

1. **Context:** the product-marketing file exists and is current.
2. **Research:** customers and competitors, with sources.
3. **Decide:** positioning, offer, price, channel; each with the reason and the evidence.
4. **Produce:** the copy, sequences, plans or pages, as drafts.
5. **Measure:** say what to track and the free way to track it, and what result would change the plan.

## 5. When skills disagree

Priority, highest first: the user's instructions; honesty (no invented claims, no dark patterns); the user's data; the product context file; the selected skill's advice. Mention a conflict in one line and follow the higher priority.

## 6. Gaps and hand-offs

If no installed skill covers the job (paid ads, prospect lists from data vendors, legal or tax questions), say so and do what's possible with free means; never give legal or tax advice as fact, and suggest a professional for those.

Hand over parts that belong to another installed router: landing pages and free tools to build to design-router; promo videos to video-router; long articles and resumes to writing-router; decks, spreadsheets and PDFs to office-router; research with sources to knowledge-router.

## 7. Wrap-up

Finish with the skills used, the decisions and the evidence behind them, the drafts and files produced, what needs the user's approval before it goes out, any paid tool skipped, and what to measure next.
