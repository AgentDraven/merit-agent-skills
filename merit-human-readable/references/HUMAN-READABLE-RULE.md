# HUMAN READABLE RULE — SACROSANCT (Master's direct order, Nov 27, 2026)

Every file we produce (.md, .html, .pdf, docs, posts, reports) must read the way a
careful human wrote it: structured so a skimming reader gets it, worded so no line
sounds machine-made. A file that renders as a wall of words fails, whatever its
content. Trigger: the campaign candidates file rendered on GitHub as one unbroken
paragraph (single newlines, headings buried mid-line) and the Master named it
AI-slop on sight.

## Part 1 — Structure (how it looks)

- S1. Blank line between every block. Markdown folds single newlines into one
  paragraph; a document built without blank lines IS a wall of text.
- S2. One item per line. Lists are real lists (numbered or bulleted), never items
  run into a sentence.
- S3. Headings stand alone on their own line, blank line after. Skim test: the
  headings alone must outline the whole document.
- S4. First screen carries: title, one-line purpose, status or verdict, owner
  and date. No reader hunts for what a file is.
- S5. Tables are real tables. Pipe characters inside prose are forbidden.
- S6. Paragraphs stay under about five lines. One idea per paragraph.
- S7. Data gets lines, not dumps: scores, IDs, amounts, and dates each sit on
  their own line or in a table.
- S8. Render-verify before delivery: open the rendered view (GitHub preview,
  local render, or screenshot). If a human would squint, it does not ship.
  HTML uses real tags (h, p, ul, table). PDFs follow the PDF Document Format
  Standard alongside this rule.

## Part 2 — Language (how it sounds)

Incorporates the Master's fork Mr-PI-Bala/no-ai-slop (of petergyang/no-ai-slop),
which strips 20+ AI writing patterns. The binding subset:

- L1. Banned words: delve, foster, leverage, utilize, facilitate, empower,
  streamline, robust, cutting-edge, paradigm shift, game changer, tapestry,
  realm, beacon, multifaceted, meticulous, intricate, paramount, transformative,
  elevate, embark, supercharge, harness, ever-evolving.
- L2. Patterns cut on sight: binary contrasts ("not X, it's Y"), throat-clearing
  openers ("here's the thing"), faux-insight setups ("what nobody tells you"),
  colon reveals, trailing -ing clauses that fake analysis, importance puffery
  ("marks a pivotal moment"), weasel attribution ("experts agree"), synonym
  cycling, negative listing, dramatic fragmentation, rhetorical setups,
  fake-profound kickers, and recap endings.
- L3. Em dashes are not a rhythm. Short copy: none. Longer work: at most 1–2,
  only where they beat a comma or a period.
- L4. Concrete beats abstract. Portability test: a sentence that could move
  unchanged into any other document is filler; replace it with the name, the
  number, the date, or the mechanism. Protect the specific fact.
- L5. Preserve the writer's voice. Minimum effective edit. A person's draft
  still sounds like that person afterward.

## Part 3 — Verification (before anything ships)

- V1. Structure pass: S1–S7 checked line by line.
- V2. Slop pass: L1–L4 checked; banned words searched, not eyeballed.
- V3. Render check per S8, on the actual surface the reader will use.
- A file is not done, linked, or presented until all three pass.

## Enforcement

This rule binds every lane and every deliverable. Its working tool is the
merit-human-readable skill in AgentDraven/merit-agent-skills. Companion rules:
PDF Document Format Standard (Nov 26), HTML email send rule (Oct 23).
