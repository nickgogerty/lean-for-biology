# p53-Mdm2 oscillation

**Tracking issue:** [#11](../../../../issues/11) · **Certificates:** oscillation, conservation · **Estimate:** 2 weeks

**Status: certified (structure only).** The signed graph below is now checked by the Lean kernel.
What is *not* done: no domain expert has reviewed the graph against its source, which is review
question 1 in [CONTRIBUTING.md](../../CONTRIBUTING.md) and comes before anything here is citable.

Certificates: [`biocert/Projects/P03P53Mdm2.lean`](../../biocert/Projects/P03P53Mdm2.lean)
- *as listed in network.json*: **no positive circuit** — switching excluded for every parameter value; negative circuit present; every negative circuit uses `p53 → mdm2_mRNA`, `mdm2_mRNA → Mdm2`, `Mdm2 → p53`.

Regenerate with `python3 tools/biocert.py generate`, then `cd biocert && lake build`.

## Source

Curated p53-Mdm2 oscillation models in BioModels, including the Zatorsky-family variants.

*Four published variants differ in whether oscillation is carried by structure or by an explicit delay. Comparing them is the deliverable.*

## Signed interaction graph

| Edge | Sign | Basis | Confidence |
|---|:--:|---|---|
| `damage` → `p53` | + | DNA damage signal stabilises p53 | standard |
| `p53` → `mdm2_mRNA` | + | p53 transactivates mdm2 | established |
| `mdm2_mRNA` → `Mdm2` | + | translation | established |
| `Mdm2` → `p53` | − | Mdm2 ubiquitinates p53 for degradation | established |

Edges marked CONTESTED or UNKNOWN are the ones that matter: a certificate computed under each attribution
says whether the disagreement changes any structural conclusion.

## Questions to certify

1. Is a negative cycle present, so sustained oscillation is not excluded?
2. Is total p53 conserved, as some variants implicitly assume, or does degradation break it?
3. Which of the four variants rest on an explicit delay term rather than on network structure?
4. Does any variant's oscillation claim survive removal of its delay?

## Abstraction boundary

What this model ignores, printed beside any conclusion drawn from it:

- single-cell, no population averaging
- no spatial or nuclear-cytoplasmic separation
- ATM/ATR upstream signalling collapsed into one damage input
- no transcriptional bursting
- claims concern this model only

## Before any proof

Review the signed graph against the source first. If the graph is wrong, every certificate computed from
it is worthless no matter how well it is proved.
