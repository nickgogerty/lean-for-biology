# Rb-E2F restriction point: which positive loop?

**Tracking issue:** [#16](../../../../issues/16) · **Certificates:** switch · **Estimate:** 2 weeks

**Status: certified (structure only).** The signed graph below is now checked by the Lean kernel.
What is *not* done: no domain expert has reviewed the graph against its source, which is review
question 1 in [CONTRIBUTING.md](../../CONTRIBUTING.md) and comes before anything here is citable.

Certificates: [`biocert/Projects/P09RbE2f.lean`](../../biocert/Projects/P09RbE2f.lean)
- *as listed in network.json*: positive circuit present; **no negative circuit** — sustained oscillation excluded for every parameter value.

Regenerate with `python3 tools/biocert.py generate`, then `cd biocert && lake build`.

## Source

Curated mammalian restriction-point models in BioModels.

*Irreversibility of the restriction point is a textbook claim resting on bistability.*

## Signed interaction graph

| Edge | Sign | Basis | Confidence |
|---|:--:|---|---|
| `E2F` → `E2F` | + | E2F autoactivation | established |
| `Rb` → `E2F` | − | Rb sequesters E2F | established |
| `E2F` → `CycE` | + | E2F drives cyclin E | established |
| `CycE` → `Rb` | − | CycE/Cdk2 phosphorylates and inactivates Rb | established |

Edges marked CONTESTED or UNKNOWN are the ones that matter: a certificate computed under each attribution
says whether the disagreement changes any structural conclusion.

## Questions to certify

1. Is bistability excluded? (It should not be: there are two positive cycles.)
2. Is either positive cycle sufficient on its own, so that one knockout rather than two would test the claim?
3. Does the autoactivation loop alone carry the switch, or only the mutual-antagonism loop?

## Abstraction boundary

What this model ignores, printed beside any conclusion drawn from it:

- no cyclin D or mitogen input dynamics
- no Cdk inhibitors (p21, p27)
- no DNA-damage checkpoint
- single cell, no proliferation heterogeneity
- claims concern this model only

## Before any proof

Review the signed graph against the source first. If the graph is wrong, every certificate computed from
it is worthless no matter how well it is proved.
