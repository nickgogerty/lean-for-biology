# lac operon bistability (regression test)

**Tracking issue:** [#12](../../../../issues/12) · **Certificates:** switch, monotonicity · **Estimate:** 1 week

**Status: certified (structure only).** The signed graph below is now checked by the Lean kernel.
What is *not* done: no domain expert has reviewed the graph against its source, which is review
question 1 in [CONTRIBUTING.md](../../CONTRIBUTING.md) and comes before anything here is citable.

Certificates: [`biocert/Projects/P04LacOperon.lean`](../../biocert/Projects/P04LacOperon.lean)
- *as listed in network.json*: positive circuit present; **no negative circuit** — sustained oscillation excluded for every parameter value; every positive circuit uses `lactose_int → allolactose`, `allolactose → LacI_active`, `LacI_active → LacY`, `LacY → lactose_int`.

Regenerate with `python3 tools/biocert.py generate`, then `cd biocert && lake build`.

## Source

Curated lac operon induction models in BioModels; the bistability result is decades old.

*Included because the tool must reproduce textbook results before anyone believes it on Borrelia.*

## Signed interaction graph

| Edge | Sign | Basis | Confidence |
|---|:--:|---|---|
| `lactose_ext` → `lactose_int` | + | LacY-mediated import | established |
| `LacY` → `lactose_int` | + | transport capacity | established |
| `lactose_int` → `allolactose` | + | beta-galactosidase side reaction | established |
| `allolactose` → `LacI_active` | − | allolactose inactivates the repressor | established |
| `LacI_active` → `LacY` | − | repression of lacY | established |

Edges marked CONTESTED or UNKNOWN are the ones that matter: a certificate computed under each attribution
says whether the disagreement changes any structural conclusion.

## Questions to certify

1. Is a positive cycle present (import to allolactose to de-repression to more import)?
2. Does removing the LacY transport edge eliminate every positive cycle, as the textbook account requires?
3. Is the dose-response in external lactose monotone?

## Abstraction boundary

What this model ignores, printed beside any conclusion drawn from it:

- no catabolite repression or cAMP-CRP input
- no growth dilution
- no cell-to-cell variability
- beta-galactosidase and permease treated as co-regulated
- claims concern this model only

## Before any proof

Review the signed graph against the source first. If the graph is wrong, every certificate computed from
it is worthless no matter how well it is proved.
