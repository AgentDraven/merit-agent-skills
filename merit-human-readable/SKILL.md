---
name: merit-human-readable
description: Make any document (.md, .html, .pdf, post, report) human readable before it ships: structure pass, AI-slop language pass (incorporating the no-ai-slop patterns), and a render check. Use when creating, editing, or reviewing any file a human will read.
---

# merit-human-readable

The estate rule of record is references/HUMAN-READABLE-RULE.md (Master's direct
order, Nov 27, 2026; vault audit/HUMAN-READABLE-RULE-2026-11-27.md; L1 §0.A.6).
This skill is the working method. Language patterns are incorporated from
Mr-PI-Bala/no-ai-slop (fork of petergyang/no-ai-slop, MIT) — see
references/slop-patterns.md.

## When to run it

- Before delivering, linking, or presenting any .md, .html, or .pdf file.
- When a draft "sounds AI" or renders as a wall of text.
- As the final pass on reports, briefs, posts, and campaign copy.

## The three passes

### Pass 1 — Structure

1. Title, one-line purpose, status or verdict, owner, date in the first screen.
2. Blank line between every block. Markdown folds single newlines; no blank
   lines means a wall.
3. Headings alone on their lines. Read only the headings: they must outline
   the whole document.
4. Lists as lists, one item per line. Tables as real tables. No pipes in prose.
5. Paragraphs under about five lines, one idea each.
6. Scores, IDs, amounts, dates: own line or table, never a run-on dump.

### Pass 2 — Language

1. Search for the banned words (rule L1) and remove every hit.
2. Cut the patterns in references/slop-patterns.md: binary contrasts,
   throat-clearing, faux-insight setups, colon reveals, trailing -ing fakes,
   puffery, weasel attribution, synonym cycling, negative listing, dramatic
   fragmentation, rhetorical setups, profound kickers, recap endings.
3. Em dashes: none in short copy; at most 1–2 in long work.
4. Portability test on every paragraph: could this sentence live in any other
   document unchanged? If yes, replace it with the specific fact.
5. Preserve the writer's voice. Minimum effective edit.

### Pass 3 — Render check

Open the file the way the reader will: GitHub preview, local render, PDF page
images, or a screenshot. If the rendered form is a wall, or headings vanish
into prose, the file fails. Fix and re-render.

## Messages companion — MERIT No AI Slop Rules

The Human Readable Rule above governs files. Its companion governs
**messages**: chats and inboxes, prospect messages first. The MERIT No AI
Slop Rules (Master's direct order, Dec 29, 2026; vault
audit/NO-AI-SLOP-RULES-2026-12-29.md; L1 §0.A.6A) are the rule of record:

1. Lines, not walls. One idea per line; a block paragraph in a message is slop.
2. Prices bare, own line. Never buried in a sentence, never in brackets.
3. Short, not broken. Cut length, never grammar; keep the small words that
   make it sound human.
4. No em-dashes. Commas, colons, line breaks.
5. Say it out loud first. If you would not say it to a neighbor, cut it.
6. No canned closes. No scripted sign-offs; end where the content ends; no
   signature where the name already shows.
7. Stop when done. Every extra line earns its place; ~35 words beat ~110.

## Output

For a fix request: return the corrected file plus a short "What changed" list
(structure fixes, slop cuts, render verdict). For an audit request: name each
failed rule with the line quoted, and offer the fix. Never score by vibes;
every finding cites a rule (S, L, or V number).
