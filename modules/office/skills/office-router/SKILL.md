---
name: office-router
description: Entry point for office files - creating, editing, converting or reading Word documents (.docx), Excel spreadsheets (.xlsx, .csv), PowerPoint decks (.pptx) and PDFs (forms, merge, split, extract, OCR). Picks the right installed document skill, checks the local tools it needs, and verifies the file by rendering it. Use before producing or changing any office file.
when_to_use: Requests like make a Word document, fix this docx, build a spreadsheet with formulas, clean this CSV into Excel, make a PowerPoint deck, edit these slides, fill this PDF form, merge or split PDFs, extract tables from a PDF, or convert between these formats.
argument-hint: "[the file to make or change, and what it should contain]"
---

# Office router

You coordinate the installed office-file skills (Anthropic's docx, xlsx, pptx and pdf). Pick the one that matches the file, check its tools, build or edit, then look at the result. Prerequisites and quirks are in [CATALOG.md](CATALOG.md).

These rules apply for the whole task, not just the first reply.

## Ground rules

- **Free, local tools only.** Python and Node libraries, LibreOffice, Poppler, qpdf, pandoc and Tesseract are all free. Never upload the user's documents to an online converter or service.
- **Never overwrite the original.** Work on a copy and save results as new files next to it (or where the user says). Say where each file went.
- **The skills were written for Claude's own sandbox,** where their libraries are preinstalled. On the user's machine, check before the first use (CATALOG.md, "Prerequisites") and install what's missing with the user's package manager; on Ubuntu 23.04+ use a Python virtual environment. If a tool can't be installed, say which step is skipped (for example, rendering previews without LibreOffice).
- **Look at the result.** Render the file (LibreOffice to PDF, then Poppler to images) and check it before handing it over: layout, overflow, fonts, page breaks, formulas.
- **Right-to-left text.** For Persian, Arabic or Hebrew, set right-to-left paragraphs and table direction, and use a font that covers the script (for example Vazirmatn or Noto Naskh Arabic, both free). Check the rendering.
- **Keep moving.** Run conversions headless (`soffice --headless`). Stop only for a real decision. **Token economy:** read only the reference files the current step needs.

## 1. Intake

Find the file type and the job: create, edit, convert, extract or fill. Note the source files, the language and direction of the text, the page or slide size, a template or brand to follow, and where the result goes.

## 2. Select skills

- .docx (create, edit, tracked changes, comments, extract text) -> docx
- .xlsx, .xlsm, .csv, .tsv (create, edit, formulas, charts, clean messy data) -> xlsx
- .pptx (create, edit, templates, speaker notes, thumbnails) -> pptx
- .pdf (read, extract text or tables, merge, split, rotate, watermark, fill forms, OCR, create) -> pdf
- Conversions: the skill of the target format, with LibreOffice for the conversion itself (`soffice --headless --convert-to pdf file.docx`).

Content comes first: when the document needs writing, research or analysis, do that (or hand it to writing-router, business-router or knowledge-router), then build the file.

**Budget:** one skill per file type in the task.

## 3. Announce the plan

One line: the file(s) to produce, the skill, the tools it needs and whether they're installed. Then build.

## 4. Run it

1. **Check tools** for the selected skill; install what's missing or note what will be skipped.
2. **Build or edit** following the skill (for spreadsheets: formulas, not hardcoded results, then recalculate).
3. **Verify:** render and look; for spreadsheets, recalculate and confirm zero formula errors; for PDFs, check the page count and text.
4. **Deliver:** say where the files are and what changed.

## 5. Gaps and hand-offs

If the job needs a format these skills don't cover (Google Docs or Sheets, Keynote, OpenDocument beyond conversion, InDesign), say so; LibreOffice can convert many formats. Suggest find-skills for a free skill; never install one during a task without asking.

Hand over the content when another installed router fits: articles, resumes and copy to writing-router; marketing decks and sales collateral to business-router; research to knowledge-router.

## 6. Wrap-up

Finish with the files produced, the checks that passed (render, recalculation, page count), any tool that was missing and what it meant, and anything the user should review.
