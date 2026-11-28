# merit-optimize-tokens

Cut a multi-agent system's token cost by ~70% — without slowing the work
that pays.

A free skill from **merit-agent-skills** (Apache-2.0), distilled from a real
optimization run on a live 16-agent fleet in November 2026: 696 scheduled
wakes/day counted, the zero-change jobs found, three scenarios costed in
tokens (not just wakes), and an adopted plan at ~44M estimated tokens/week
against a ~146M baseline — with the revenue-generating pace deliberately
protected, and a weekly measurement standing behind every claim.

## What's inside

- `SKILL.md` — the skill itself: when it triggers, and the 10-step method
  (count the baseline → find the zero-change share → estimate tokens →
  watchers-not-clocks → slim the wake → one shared morning read → fresh runs
  + batching → browser diet → scenarios with the revenue pace protected →
  measure weekly).
- `references/token-math.md` — the estimation worksheet: the one assumption,
  the cost-index arithmetic, and the sensitivity table that keeps the
  verdicts honest.
- `references/tracker-template.md` — the weekly measurement table whose
  "top-up purchased: yes/no" column delivers the final verdict.

## How it works

Any agent that loads skills reads `SKILL.md` when a conversation turns to
token costs, runaway scheduled jobs, or a budget that dies mid-period. The
skill walks the agent through the same audit-and-cut sequence the original
team ran, producing four deliverables: a baseline inventory, a scenario
table with token estimates, an adopted plan with named exemptions, and a
weekly tracker.

## Why a skill, not a server

The value here is *method and judgment* — knowledge an agent applies with
tools the user already has (their scheduler, their files, their job
configs). That is exactly what a skill is for: plain files, versioned in
git, free to download, working on any harness that reads skills, with
nothing to host and nothing to phone home. Live machinery — reading a
fleet's real run history automatically, metering usage, holding
credentials — would be a different product, and a server-shaped one.

## The course

This skill is the free, self-serve version of the method. The hands-on
version — run on your own fleet, with an instructor — is the AURAVYBE
course **"Optimizing Muse (and friends)"**, part of the ladder that starts
with *Build Your AI Assistant*.
