---
name: html-report
description: "(user) Turn a markdown report, notes or data into a self-contained, easy-to-read HTML report with a summary, key figures, diagrams, status badges and tables. Use when asked for an HTML report, a visual or illustrated report, or to convert a report to HTML."
argument-hint: "<source file | topic> [output path]"
---

<!-- scope-indicator -->
**Scope indicator:** this skill is installed at user level (`~/.claude/skills/html-report`). Begin your first reply with exactly `[user-level skill: html-report]` on its own line, then continue.

Create an HTML report for: $ARGUMENTS

The goal is a page a reader can understand in two minutes: the answer first, then the evidence, with pictures where a picture is faster than a paragraph. This skill writes a **local file**. If the user wants it hosted or shared as a page, use the Artifact tool instead and say so.

## 1. Source and destination
- If `$ARGUMENTS` names a file (usually a markdown report), read it **in full** before writing. If it names a topic, gather the facts first (read the files, run read-only checks) and say what you could not verify.
- Output path: the one the user gave; otherwise the same folder and name as the source with `.html`. Never overwrite an unrelated file; if the target exists, read it first and say whether you are replacing it.
- **Companion mode (called from `progress-report`, or whenever a markdown report sits next to the target):** the markdown is the source of truth. Read it in full, put its figures, statuses, dates, decisions, risks and findings on the page unchanged, add no fact of your own, write to the same folder and base name with `.html`, name the markdown file in the footer, and finish with a quick check that the headline figures match the markdown. When the markdown is updated later, regenerate the page from it; never edit only the HTML.
- **Accuracy beats polish.** Every number, status, key and path on the page must come from the source or from a check you ran now. If the source and the disk disagree, show what is true on disk and note the difference. Never invent figures, dates or states, and keep wording consistent with the source (a "skipped" item is not "pending").
- **No tool signatures.** Do not put Claude, Claude Code, "AI-generated", "Generated with", "Written by" or any similar byline, badge or footer on the page. Credit an author only when the user names one (for example `Developer: <name>`), and never the tool.
- No tokens, passwords, API keys, secrets or personal data on the page, even if the source mentions them: name the *kind* of secret and the file, never the value.

## 2. Structure (adapt, do not pad)
1. **Header:** title, date, author or scope in one line, and a two-sentence lede that states the outcome.
2. **At a glance:** 4 to 6 key-figure tiles plus a short numbered summary. This section alone should answer "what happened and what is open?".
3. **Body sections** in the source's order, each with a one-line takeaway under the heading, then the detail. Prefer a table for lists of items with attributes, a bar for counts and proportions, and a step list for sequences.
4. **Risks or open items** ordered by severity with badges, and the action to take.
5. **Decisions or next steps** as a checklist (done items ticked).
6. **Footer:** source file name and how the page was produced.
Long reference lists (inventories, file lists) go in collapsible `<details>` so the page stays scannable.

## 3. Diagrams (the main value-add)
Add one when it shows a flow, an architecture, a precedence or a status that prose explains badly; skip decoration. Typical set: a **flow** (inputs, steps, outputs), a **structure** (what feeds what), a **status board** (colour per item), and a **before/after** pair.
- Draw with inline `<svg viewBox>` using classes and CSS variables so they follow the light and dark theme; no images, no external libraries.
- Text at 12.5px or larger, short labels (under ~28 characters), one idea per diagram, arrows with markers, and boxes sized so no label touches an edge. Put a small legend under any colour-coded diagram.
- Wrap each in `.diagram` (horizontal scroll on narrow screens) and give the `<svg>` `role="img"` and an `aria-label`.
- Colour means status only: green done, amber caution or skipped, red problem, grey unchanged or not started, blue information.

## 4. Build rules
- Start from `template.html` in this skill's folder (tokens, light and dark themes, a theme toggle, tiles, badges, tables, step list, bars, collapsibles, a sample flow diagram). Copy it, then replace the sample content; delete components you do not use.
- **One self-contained file:** inline CSS and JS only, no CDN, fonts or images. A `<title>` of two to four words, `lang`, and the viewport meta tag.
- Colours are CSS custom properties on `:root`, redefined for dark mode under `@media (prefers-color-scheme: dark)` guarded by `:root:not([data-theme="light"])` and again under `:root[data-theme="dark"]`; `body` has an explicit background. Contrast stays readable in both themes.
- Works at phone width (16px side gutters, tables and diagrams scroll inside their own box, `overflow-wrap: anywhere`), prints cleanly, and uses semantic headings, `<nav>`, `<table>` with `<th>`, and visible focus for interactive items.
- Any `localStorage` use is wrapped in try/catch and the page must work without it.
- Use real HTML entities and escape `<` and `&` inside code samples.

## 5. Verify before reporting done
1. Check the HTML is well formed (every tag closed; a quick parse with Python's `html.parser` is enough).
2. If a browser is installed, render it headless to a screenshot in the scratchpad (for example `chrome --headless=new --window-size=1100,5600 --screenshot=<file> file:///<path>`), look at it, and fix overlapping labels, clipped text, stretched badges and cramped diagrams. Check a narrow width too, noting that headless browsers have a minimum window width.
3. Re-read the page against the source: counts, names, statuses and links all match.
4. If you could not render it, say so rather than claiming it looks right.

## 6. Report back
The output path; the sections and diagrams included; what you verified (parse, screenshot, source cross-check) and what you could not; and any place where the source and the disk disagreed. Do not commit or publish unless asked.
