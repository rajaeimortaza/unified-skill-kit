# Skill catalog

Reference for the office-router. 4 skills from `anthropics/skills`, the most installed document skills on skills.sh, plus the core set. Skills install in `~/.claude/skills/<name>/` for Claude Code, `~/.gemini/config/skills/<name>/` for Antigravity, `~/.agents/skills/<name>/` for Codex.

**Cost:** free. All four are open source under Apache-2.0 (LICENSE.txt in each folder), and every tool they call is free and runs locally. No port is needed.

**How these were chosen:** the same 0-2 scale as the other modules; adoption is the all-time install count on skills.sh (Linkly AI's open export, December 2026). Office suites that need an account (Lark/Feishu, Google Workspace, Microsoft 365 skills) are left out.

---

## Prerequisites (check once per machine)

The skills were written for Claude's sandbox, where these are preinstalled; on your machine install what's missing:

- **Python 3** with `pypdf pdfplumber reportlab openpyxl pandas python-pptx Pillow defusedxml lxml` (`pip install ...`; on Ubuntu 23.04+ inside a virtual environment). For OCR also `pytesseract pdf2image`.
- **Node.js** with `docx` and `pptxgenjs` (`npm install -g docx pptxgenjs`, or in the project). Icons in decks: `react-icons react react-dom sharp`.
- **LibreOffice** (`soffice`): formula recalculation, conversions and previews. Ubuntu: `sudo apt install libreoffice`. Windows: `winget install TheDocumentFoundation.LibreOffice`.
- **Poppler** (`pdftoppm`, `pdftotext`), **qpdf**, **pandoc**, optionally **Tesseract** for OCR. Ubuntu: `sudo apt install poppler-utils qpdf pandoc tesseract-ocr`. Windows: `winget install JohnMacFarlane.Pandoc`; Poppler, qpdf and Tesseract from their Windows builds or a package manager such as Scoop.

If one is missing the router says which step it skips (for example, no rendered preview without LibreOffice).

## Skills

### docx (242K installs)
- **Use when:** creating Word documents (reports, letters, memos, templates), editing existing ones, tracked changes and comments, replacing images, or extracting text.
- **How:** new documents with the `docx` Node library; edits by unpacking the .docx XML, changing it and repacking with its scripts; text out with pandoc. Renders with LibreOffice to check.

### xlsx (221K)
- **Use when:** creating or editing spreadsheets, models with formulas, charts, formatting, or cleaning messy tabular data into a proper sheet; reading .csv and .tsv.
- **How:** openpyxl and pandas. Rules it enforces: formulas instead of computed numbers, recalculate with LibreOffice (`recalc.py`), zero formula errors before handing over.

### pptx (282K)
- **Use when:** creating decks, editing slides, working from a template (.potx), speaker notes, thumbnails, splitting or combining decks, or extracting text.
- **How:** new decks with `pptxgenjs`; edits with python-pptx and its scripts; previews rendered with LibreOffice. Fonts named in the file render on the viewer's computer, so use common or embedded fonts.

### pdf (254K)
- **Use when:** reading or extracting text and tables, merging, splitting, rotating, watermarking, encrypting, filling forms, OCR of scanned pages, or creating PDFs.
- **How:** pypdf, pdfplumber, reportlab, qpdf and Poppler; Tesseract for OCR.

## Core skills (installed with every module)

writing-for-agents, caveman and ultracave (user-started), handoff (`/handoff`), context-budget, find-skills. All free.

---

## Maintenance

- Check for updates: `npx skills check`. Update: `npx skills update -g`.
