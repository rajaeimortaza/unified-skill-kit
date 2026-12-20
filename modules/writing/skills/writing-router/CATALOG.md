# Skill catalog

Reference for the writing-router. 14 skills come from GitHub through the skills CLI, plus the core set. Skills install in `~/.claude/skills/<name>/` for Claude Code, `~/.gemini/config/skills/<name>/` for Antigravity, `~/.agents/skills/<name>/` for Codex. When an entry is unclear, read that skill's SKILL.md.

**Cost:** every skill here is free (instructions only; no account, no API key). No port is needed.

**How these were chosen:** the same 0-2 scale as the other modules. Adoption is the all-time install count on skills.sh (Linkly AI's open export, December 2026, and skills.sh pages for the career skills). Sources: `mattpocock/skills` (MIT), `coreyhaines31/marketingskills` (MIT), `anthropics/skills`, `paramchoudhary/resumeskills` (MIT).

**User-typed skills** (marked "typed") start only when the user types `/name`; they cost no context until then.

---

## Articles and essays (Matt Pocock)

### writing-fragments (typed, 617K installs)
- **Step 1, explore:** mines raw fragments from notes, conversations and ideas, with no structure yet. Use when the user has a topic and scattered thoughts.

### writing-shape (typed, 618K)
- **Step 2, exploit:** shapes the material into an article, paragraph by paragraph. Use when the material exists and the user wants a finished piece.

### writing-beats (typed, 619K)
- **Step 2, alternative:** assembles the material into a journey of beats and grounds each term before a beat relies on it. Good for explainers and tutorials where readers need concepts in order.

## Copy and content (coreyhaines31/marketingskills)

### copywriting (294K; also in the business module)
- **Use when:** writing or rewriting homepage, landing, product, pricing or about-page copy. Asks for the product context (reads `.agents/product-marketing.md` if the business module created one).

### copy-editing (188K; also in the business module)
- **Use when:** editing, tightening, proofreading or refreshing existing text. Seven sweeps (clarity, voice and tone, "so what", prove it, specificity, heightened emotion, zero risk) plus word, sentence and paragraph checks and an AI-tell check. Useful for any prose.

### content-strategy (206K)
- **Use when:** planning what to write: topics, pillars, a calendar, what to prioritize. **Free path:** it mentions Ahrefs and Semrush for keyword data; use the user's own analytics, Search Console exports or public search results instead.

### social (127K)
- **Use when:** drafting organic posts for LinkedIn, X, Instagram, TikTok or Facebook, or repurposing an article into posts. **Rule:** drafts only. Its scheduling advice is for the user to apply; the router doesn't post or use scheduling tools.

## Documents and workplace writing (anthropics/skills)

### doc-coauthoring (115K)
- **Use when:** writing documentation, proposals, technical specs or decision docs together with the user. Three stages: gather context, refine structure and draft section by section, then test the doc on a fresh reader to find gaps.

### internal-comms (97K)
- **Use when:** status reports, 3P updates (Progress, Plans, Problems), company newsletters, FAQ answers, leadership and project updates, incident reports. Loads the matching template from its `examples/` folder.

## Career (paramchoudhary/resumeskills)

The best career set on skills.sh, though far less installed than the other skills in this kit (a few thousand installs each; nothing in this field reaches the top 600). Instructions only, MIT. The router's truthfulness rule applies to all of them.

### resume-tailor (2.8K)
- **Use when:** adapting a resume to a specific posting: reorders, rewords and selects from the user's real experience to match the role. It explicitly avoids fabricating.

### resume-ats-optimizer (3.8K)
- **Use when:** checking whether a resume will survive applicant tracking systems: format problems, missing keywords from the posting, section names. **Free path:** its own analysis; no paid ATS scanners.

### cover-letter-generator (2.7K)
- **Use when:** writing a cover letter from the resume and the job description, specific to the company.

### linkedin-profile-optimizer (3.5K)
- **Use when:** rewriting a LinkedIn headline, about section and experience for recruiter search and readability. Drafts only; the user pastes them in.

### interview-prep-generator (2.7K)
- **Use when:** preparing for an interview: STAR stories from the resume, likely questions for the role, talking points and questions to ask.

## Core skills (installed with every module)

writing-for-agents (prompts and agent instructions), caveman and ultracave (short replies, user-started), handoff (`/handoff`), context-budget, find-skills. All free.

---

## Maintenance

- Check for updates: `npx skills check`. Update: `npx skills update -g`.
- Add a skill: install it, add an entry here and a rule in SKILL.md. Add only free skills.
