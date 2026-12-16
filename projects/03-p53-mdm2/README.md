# p53-Mdm2 oscillation

**Tracking issue:** [#11](../../../../issues/11) · **Certificates:** oscillation, conservation · **Estimate:** 2 weeks

**Status: not started.** `network.json` is a skeleton read from the cited literature; `Certificate.lean`
is a sketch that **does not build**, because the library it imports does not exist. No certificate has
been computed.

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
