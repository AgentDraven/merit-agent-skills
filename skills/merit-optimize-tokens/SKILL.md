---
name: merit-optimize-tokens
description: Audit and cut the token cost of a multi-agent system without slowing the work that pays. Use when a user says their AI agents or scheduled jobs are burning tokens too fast, their weekly budget or usage pool runs out early, they are buying top-ups, or they ask how to optimize wakes, scheduled jobs, cron jobs, context size, or agent running costs. Produces a counted baseline, a zero-change analysis, scenario plans with token estimates, and a weekly measurement tracker.
license: Apache-2.0
---

# Optimize Your Agent Fleet's Token Cost

A method for cutting an AI agent system's token burn by ~70% — proven on a live
16-agent fleet in November 2026 (696 wakes/day → 379, ~146M → ~44M estimated
tokens/week) — without slowing the work that makes money.

The core insight: **daily token cost = wakes per day × average context per wake.**
Most people only pull the first lever. This skill pulls both.

A *wake* is one run of one scheduled job. Every wake pays twice: once to run,
and once for the standing context (instructions, memory, the job's own rulebook)
it drags in before doing any useful work.

## When to use this skill

- The user's token budget, usage pool, or subscription runs out before the
  period ends, or they are buying top-up tokens / extra usage.
- The user runs scheduled agent jobs (cron, heartbeats, watchers, digests) and
  suspects many of them accomplish nothing.
- The user asks to "optimize", "cut costs", "reduce wakes", or "make the
  budget last".

## The method

Work the steps in order. Do not skip Step 1 — every later number depends on a
counted baseline, and a baseline you invented optimizes nothing.

### Step 1 — Count the baseline

Inventory every enabled scheduled job: name, schedule, owner/purpose.
Compute wakes/day for each (interval jobs: 1440 ÷ interval-minutes; daily and
weekly jobs amortized). Sum to the fleet total. Separate *steady-state* jobs
from temporary ones (dated pushes, one-off watches) and report both numbers.

Also weigh the context: record each job's instruction-body size in bytes.
The fattest bodies are Step 5 targets.

### Step 2 — Find the zero-change share

For each check-style job, sample recent runs and state files: how often did a
run find nothing new and change nothing? Jobs at or near 100% zero-change are
watcher candidates (Step 4). Jobs around half zero-change are cadence
candidates (Step 7). Expect concentration: in the reference fleet, 55% of all
wakes came from just two departments, and the single worst job (a sync
replaying the same 8 unchanged records every 15 minutes) was 96 wakes/day at
~100% zero-change.

### Step 3 — Estimate the tokens

Wakes are countable; tokens are estimated. State one assumption and show the
sensitivity — see `references/token-math.md` for the full worksheet.

- Assumption A1: average tokens per baseline wake ≈ 30,000 (standing context +
  rulebook + working reads/replies). Show 20K and 40K cases too.
- Baseline tokens/week = wakes/day × A1 × 7.
- Infer the budget: if the pool dies on day ~D at baseline burn, the pool ≈
  baseline tokens/day × D.
- Score every scenario with a **cost index** (today = 100) that already
  includes the context lever: scenario tokens = baseline × index ÷ 100.
  Because verdicts are driven by the index, they hold at every A1 value.

### Step 4 — Watchers, not clocks (Move 1)

Replace "wake up and check" with "a cheap script polls; the agent wakes only
on change":

1. Give the watched system a tiny **counts-only read** (counts + latest-change
   timestamp; no payload, no secrets in the polling path).
2. A lightweight watcher script compares the counts triple against a stored
   **watermark**. Equal → silent exit. Changed → wake the agent job.
3. Dry-run the watcher, then require a clean observation window (24h) before
   disabling the clock job it replaces.

Reference result: 96 wakes/day → near zero on quiet days. Never pay an agent
to discover that nothing happened.

### Step 5 — Slim the wake (Move 3)

Move standing rulebooks out of job bodies into referenced handbook files the
agent reads on demand. The job body keeps only: purpose, schedule-critical
rules, where the handbook lives. Target bodies of a few KB, not 15–25 KB.
Verify substance after slimming: read the handbook end to end and confirm no
rule was lost — slimming that drops a safety rule is not a saving.

Reference results: 24,221 → ~4,400 bytes; 14,522 → 4,135; 14,541 → 5,417.

### Step 6 — One shared morning read (Move 2)

Sources every agent re-pulls (mail, calendar, money position, status feeds)
get pulled **once** early each morning into shared state files; every agent
reads the files. One pull, many readers.

### Step 7 — Fresh runs and batching (Moves 4 + 5)

- Recurring work runs as a **fresh, scoped job**, not inside a long-lived
  chat that drags its whole history into every run. Splitting an overloaded
  assistant into focused ones is the same move at the org level.
- Halve cadences the work tolerates: 30m → 1h, 1h → 2h, 3h → 6h for standups,
  reports, and slow-moving watches. The reference fleet banked −64 wakes/day
  in five cadence edits on the first evening.

### Step 8 — Browser diet (Move 6)

Text first. Screenshots only at named visual checkpoints. Browsers are the
most expensive way to read anything.

### Step 9 — Build scenarios, protect the revenue pace

Cost at least three scenarios (wakes-only / wakes + context / deepest cut)
with the Step 3 math, then make the decision the reference fleet made:

- Identify the jobs whose speed makes money (customer inquiries, outreach
  during a campaign, the sales pipeline). **Exempt their pace explicitly, in
  writing, with a revisit date.** In the reference fleet, five exempted jobs
  returned +126 wakes/day — landing at 379/day and index ~30 — and the
  exempted cuts land after the busy season, completing the path to ~253.
- Never exempt silently, and never let the deepest number win by default:
  the cheapest system that loses the deal is the most expensive one you own.

Guardrail: deadlines, money checks, health/safety reminders, and anything
court- or compliance-shaped are never cadence-cut in any scenario. Their
cost is the price of not missing something that matters.

### Step 10 — Measure weekly; let one hard number decide

Estimates open the case; measurement closes it. Set up the tracker in
`references/tracker-template.md` and run a weekly measure: measured
wakes/day, zero-change share, and the verdict field — **top-up purchased
this week: yes or no**. If wakes fall but top-ups continue, the context
lever under-delivered and the tracker must say so in writing.

## Deliverables this skill produces

1. A baseline inventory (jobs, wakes/day, body sizes, zero-change shares).
2. A scenario table with token estimates and a fits-the-budget verdict.
3. An adopted plan naming every exempted job and its revisit date.
4. A weekly tracker that replaces estimates with measured verdicts.

## Worked example

The full case study — baseline 696 wakes/day ≈ 146M tokens/week against a
~73M pool that died mid-week; wakes-only cuts still over budget at ~83M;
the adopted plan (revenue pace protected) at ~44M/week, a ~70% cut — ships
with the AURAVYBE course *Optimizing Muse (and friends)* and is the
reference implementation of this skill.

---

Part of **merit-agent-skills** (Apache-2.0). The free skill teaches the
method; the course teaches it hands-on, on your own fleet.
