# MAPK cascade: where does bistability come from?

**Tracking issue:** [#14](../../../../issues/14) · **Certificates:** switch · **Estimate:** 3 weeks

**Status: certified (structure only).** The signed graph below is now checked by the Lean kernel.
What is *not* done: no domain expert has reviewed the graph against its source, which is review
question 1 in [CONTRIBUTING.md](../../CONTRIBUTING.md) and comes before anything here is citable.

Certificates: [`biocert/Projects/P06MapkCascade.lean`](../../biocert/Projects/P06MapkCascade.lean)
- *as listed in network.json*: positive circuit present; **no negative circuit** — sustained oscillation excluded for every parameter value; every positive circuit uses `Raf → MEK`, `MEK → ERK`, `ERK → Raf`.
- *ERK → Raf absent (CONTESTED: sign and existence vary by variant; some report negative)*: **no positive circuit** — switching excluded for every parameter value; **no negative circuit** — sustained oscillation excluded for every parameter value.
- *ERK → Raf with the opposite sign (CONTESTED: sign and existence vary by variant; some report negative)*: **no positive circuit** — switching excluded for every parameter value; negative circuit present; every negative circuit uses `Raf → MEK`, `MEK → ERK`, `ERK → Raf`.

Regenerate with `python3 tools/biocert.py generate`, then `cd biocert && lake build`.

## Source

The MAPK ultrasensitivity and feedback-bistability literature, which supplies several curated variants that disagree about the source of bistability.

*The disagreement is substantive and much-cited. A structural answer settles part of it without new experiments.*

## Signed interaction graph

| Edge | Sign | Basis | Confidence |
|---|:--:|---|---|
| `Raf` → `MEK` | + | phosphorylation activates MEK | established |
| `MEK` → `ERK` | + | phosphorylation activates ERK | established |
| `ERK` → `Raf` | + | downstream feedback to Raf | CONTESTED: sign and existence vary by variant; some report negative |

Edges marked CONTESTED or UNKNOWN are the ones that matter: a certificate computed under each attribution
says whether the disagreement changes any structural conclusion.

## Questions to certify

1. Does the cascade without feedback contain any positive cycle at all?
2. If bistability requires the feedback edge, which variants' claims depend on an edge whose sign is contested?
3. Under the negative-feedback attribution, is oscillation rather than bistability what is not excluded?

## Abstraction boundary

What this model ignores, printed beside any conclusion drawn from it:

- distributive versus processive phosphorylation not distinguished
- no scaffold proteins
- no phosphatase saturation
- no spatial gradients
- claims concern these models only

## Before any proof

Review the signed graph against the source first. If the graph is wrong, every certificate computed from
it is worthless no matter how well it is proved.
