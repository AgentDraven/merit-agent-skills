# Weekly Measurement Tracker — Template

Copy this file, fill one row per week, and let the **Top-up?** column deliver
the verdict. Estimates start the story; this table finishes it.

## How to run the measure

- Run it the same morning each week, before the week's work begins.
- Wakes/day: count actual job runs over the trailing 7 days ÷ 7 (or read the
  schedule-derived steady-state total if run history is capped — say which).
- Zero-change %: sampled share of check-job runs that found nothing new.
- Top-up?: did the fleet buy extra tokens / extra usage this week — Y or N.
  This is the only column that decides whether the optimization worked.

## The table

| Week of | Wakes/day | Zero-change % | Top-up? | Notes |
|---|---|---|---|---|
| (baseline week) | 696 | ~60% of check-jobs | Y | Baseline counted from the full job inventory |
| | | | | |

## Reading the results

- **Wakes down, top-up still Y** → the context lever under-delivered. Go back
  to Step 5 (slim the wake) before cutting more cadence.
- **Wakes down, top-up N** → the plan holds. Bank it; revisit the exempted
  (revenue-pace) cuts on their scheduled date.
- **Wakes flat, top-up N** → something else changed (a temporary job ended, a
  campaign paused). Write down what, or next week's row will confuse you.

## Rules

- One row per week, never edited after the week closes — corrections go in
  the next row's Notes.
- A missed week is a row that says "not measured", not a gap. Gaps get
  remembered as successes; "not measured" stays honest.
