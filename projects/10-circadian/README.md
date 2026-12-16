# Circadian clocks: four models, one structural comparison

**Tracking issue:** [#17](../../../../issues/17) · **Certificates:** oscillation · **Estimate:** 3 weeks

**Status: not started.** `network.json` is a skeleton read from the cited literature; `Certificate.lean`
is a sketch that **does not build**, because the library it imports does not exist. No certificate has
been computed.

## Source

Curated circadian clock models in BioModels, Drosophila PER/TIM and mammalian families.

*The deliverable is a comparison table, not a single certificate.*

## Signed interaction graph

| Edge | Sign | Basis | Confidence |
|---|:--:|---|---|
| `per_mRNA` → `PER_cyt` | + | translation | established |
| `PER_cyt` → `PER_nuc` | + | nuclear import after phosphorylation | established |
| `PER_nuc` → `per_mRNA` | − | nuclear PER represses its own transcription | established |

Edges marked CONTESTED or UNKNOWN are the ones that matter: a certificate computed under each attribution
says whether the disagreement changes any structural conclusion.

## Questions to certify

1. Is a negative cycle present in each of the four variants?
2. Which variants need an explicit delay, and which get their period from the import/export chain?
3. Do models presented as equivalent make materially different structural commitments?
4. Does any variant's oscillation claim survive removal of its delay term?

## Abstraction boundary

What this model ignores, printed beside any conclusion drawn from it:

- no light input or entrainment
- no temperature compensation
- single cell, no coupling across cells
- phosphorylation cascade collapsed into one import step
- claims concern these models only

## Before any proof

Review the signed graph against the source first. If the graph is wrong, every certificate computed from
it is worthless no matter how well it is proved.
