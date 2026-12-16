# MAPK cascade: where does bistability come from?

**Tracking issue:** [#14](../../../../issues/14) · **Certificates:** switch · **Estimate:** 3 weeks

**Status: not started.** `network.json` is a skeleton read from the cited literature; `Certificate.lean`
is a sketch that **does not build**, because the library it imports does not exist. No certificate has
been computed.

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
