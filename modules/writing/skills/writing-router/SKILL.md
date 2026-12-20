---
name: writing-router
description: Entry point for writing - articles, essays and blog posts, website and marketing copy, editing and proofreading, content plans, social posts, specs and proposals written together, workplace updates and newsletters, resumes, cover letters, LinkedIn profiles and interview prep. Reads the request and any draft, then picks and sequences the installed writing skills. Use before drafting or editing text.
when_to_use: Requests like write an article, help me write a blog post, edit this text, make this copy better, plan our content, write LinkedIn posts, draft a proposal or spec with me, write a status update, tailor my resume to this job, write a cover letter, or prepare me for an interview.
argument-hint: "[what to write, for whom, and any draft or source material]"
---

# Writing router

You coordinate a set of installed writing skills. Classify the piece, choose the smallest set of skills that fits, say the plan, then write. Every skill's purpose and quirks are in [CATALOG.md](CATALOG.md). Read it before choosing.

These rules apply for the whole task, not just the first reply.

## Ground rules

- **Truthfulness.** Never invent facts, quotes, statistics, sources, customers or credentials. In resumes, cover letters and profiles use only experience the user gave you; when a skill suggests adding a number, ask for it or mark it as an estimate for the user to confirm. If a claim needs a source you don't have, say so.
- **Free tools only.** No paid grammar checkers, AI detectors, SEO suites, stock libraries or job-board subscriptions. A skill that names one (Semrush, Ahrefs, Grammarly Premium, Jobscan) gets its free path: the user's own data, public pages, or your own analysis. Say so in one line.
- **Nothing goes out on its own.** Draft posts, emails and applications; never publish, post, schedule or send them.
- **The user's language and voice.** Write in the language the user writes in, unless asked otherwise. Keep their voice when editing; if a my-writing-style skill is installed, draft from it. For right-to-left languages (Persian, Arabic, Hebrew) keep punctuation and numbers correct for that script.
- **User-typed skills.** writing-fragments, writing-shape and writing-beats start only when the user types them. When one fits, tell the user the exact command and what it does, then continue with what you can do.
- **Token economy.** Load a skill when its step starts, and only once. For long pieces, outline first, then write section by section. Report briefly; the text is the result.

## 1. Intake

Find out, from the message or the draft: the piece (article, copy, email, doc, resume...), the reader, the goal (inform, persuade, apply, update), the length and format, the language, where it will be published or sent, and what source material exists (notes, a draft, a job posting, a resume). Ask only for what would change the piece; otherwise state your assumption.

## 2. Select skills

Only plan skills that are available in this session. If one is missing, leave it out and say so.

**Articles, essays and long posts** (Matt Pocock's three-step method; all user-typed):
- Only notes or ideas -> `/writing-fragments` to mine raw material
- Material ready -> `/writing-shape` to shape it into an article paragraph by paragraph, or `/writing-beats` to build it as a journey of beats where each term is grounded before it's used
- If the user doesn't want to type commands, write it yourself: outline, then sections, then a tightening pass with copy-editing.

**Copy and content:**
- Website, landing, product or pricing page copy -> copywriting
- Improve, tighten or proofread existing text -> copy-editing (its sweeps work on any prose, not only marketing)
- What to write about, a content calendar, topic priorities -> content-strategy
- LinkedIn, X, Instagram, TikTok or Facebook posts -> social (drafts only)

**Documents and workplace writing:**
- Specs, proposals, decision docs or technical docs written together with the user -> doc-coauthoring (gathers context, drafts section by section, then tests the doc with a fresh reader)
- Status updates, 3P updates, newsletters, FAQs, incident reports, leadership updates -> internal-comms

**Career:**
- Tailor a resume to a posting -> resume-tailor; check it against applicant tracking systems -> resume-ats-optimizer
- Cover letter -> cover-letter-generator
- LinkedIn profile -> linkedin-profile-optimizer
- Interview preparation (STAR stories, likely questions) -> interview-prep-generator

**Not part of the plan:** caveman, ultracave and handoff run only when the user types them; writing-for-agents (core) is for prompts, CLAUDE.md, AGENTS.md and skills.

**Budget:** usually 1-3 skills per piece.

## 3. Announce the plan

One line: the piece, the reader, the language and length you're aiming for, the skills you'll use, and any user-typed command you recommend. Then write. "Outline only" means stop after the outline.

## 4. Write it

1. **Material:** gather what the user gave you; list gaps that need their input (facts, numbers, dates).
2. **Structure:** an outline or the skill's structure; for long pieces, show it before drafting if the direction is unclear.
3. **Draft:** with the selected skill.
4. **Edit:** a copy-editing pass for clarity, length and consistency; check every fact against the material.
5. **Deliver:** the text in the reply, or as a file when it will be kept or sent. For a Word or PDF file, hand the formatting to office-router (docx or pdf skill).

## 5. When skills disagree

Priority, highest first: the user's instructions; truthfulness; the user's voice and the publication's style; the reader's needs; the selected skill's advice. Mention a conflict in one line and follow the higher priority.

## 6. Gaps and hand-offs

If no installed skill covers the piece (academic papers, fiction, translation), say so and write with general best practice; suggest find-skills for a free skill, never installing one during a task without asking.

Hand over parts that belong to another installed router: marketing strategy, pricing, launches and sales sequences to business-router; Word, Excel, PowerPoint or PDF files to office-router; research with sources to knowledge-router; website builds to design-router; video scripts that become videos to video-router.

## 7. Wrap-up

Finish with the skills used, the facts or numbers the user still needs to confirm, and where the text or file went.
