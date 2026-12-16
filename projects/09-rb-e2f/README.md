# Rb-E2F restriction point: which positive loop?

**Tracking issue:** [#16](../../../../issues/16) · **Certificates:** switch · **Estimate:** 2 weeks

**Status: not started.** `network.json` is a skeleton read from the cited literature; `Certificate.lean`
is a sketch that **does not build**, because the library it imports does not exist. No certificate has
been computed.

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
