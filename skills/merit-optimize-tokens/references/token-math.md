# Token Math Worksheet

How to turn a wake count into a defensible token estimate — the method behind
Step 3 of the skill. Wakes are countable; tokens are estimated. Say so, show
the assumption, and show that the conclusions survive changing it.

## The one assumption

**A1 — average tokens per baseline wake ≈ 30,000.**

What a wake actually spends: the platform's standing context (system prompt,
memory, standing files) + the job's own instruction body + the working reads
and the reply. Job bodies alone run roughly 0.5K–6K tokens (2–25 KB of text);
the standing context is the rest. If your platform exposes per-run token
counts, replace A1 with your measured average and skip the sensitivity table.

## The arithmetic

```
baseline tokens/day   = wakes/day × A1
baseline tokens/week  = baseline tokens/day × 7
inferred pool         = baseline tokens/day × (day the pool runs out)
cost index            = (scenario wakes × scenario avg context)
                        ÷ (baseline wakes × baseline avg context) × 100
scenario tokens       = baseline tokens × index ÷ 100
```

The cost index is the load-bearing number: it folds both levers (fewer wakes,
smaller context) into one score, today = 100.

## Sensitivity — why the verdicts don't depend on the guess

| A1 (tokens/wake) | Baseline week | Adopted week (index ~30) | Pool (dies ~day 3.5) | Adopted fits? |
|---|---|---|---|---|
| 20,000 | ~97M | ~29M | ~49M | Yes |
| 30,000 | ~146M | ~44M | ~73M | Yes |
| 40,000 | ~195M | ~59M | ~98M | Yes |

The pool inference scales with the same assumption as the burn, so the
fits / doesn't-fit verdict is identical in every row. If a conclusion flips
when you change A1, the conclusion was never in the data — it was in the
guess. Redo it with the index.

## The two traps this worksheet exists to prevent

1. **The wakes-only trap.** Cutting wakes 43% (696 → 396) still left the
   reference fleet over budget (~83M vs ~73M pool). Half the wakes × half
   the context ≈ a quarter of the cost; half the wakes alone is just half.
2. **The precise-looking estimate.** Never present an estimate with more
   precision than the assumption carries. "~44M/week (est.)" is honest;
   "43.8M/week" is a costume. The weekly measurement (tracker template)
   replaces estimates with verdicts — that is where precision is earned.
