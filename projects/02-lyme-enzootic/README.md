# Lyme enzootic cycle: tick-host transmission

**Tracking issue:** [#10](../../../../issues/10) · **Certificates:** conservation, monotonicity, non-negativity · **Estimate:** 2 weeks

**Status: certified (structure only).** The signed graph below is now checked by the Lean kernel.
What is *not* done: no domain expert has reviewed the graph against its source, which is review
question 1 in [CONTRIBUTING.md](../../CONTRIBUTING.md) and comes before anything here is citable.

Certificates: [`biocert/Projects/P02LymeEnzootic.lean`](../../biocert/Projects/P02LymeEnzootic.lean)
- *as listed in network.json*: positive circuit present; **no negative circuit** — sustained oscillation excluded for every parameter value; every positive circuit uses `larvae_I → nymph_I`, `nymph_I → host_I`, `host_I → larvae_I`.
- *adult_I → larvae_I present and activating (CONTESTED: assumed negligible in most variants, nonzero in some)*: positive circuit present; **no negative circuit** — sustained oscillation excluded for every parameter value; every positive circuit uses `larvae_I → nymph_I`.

Regenerate with `python3 tools/biocert.py generate`, then `cd biocert && lake build`.

## Source

Published tick-borne transmission and R0 literature for Ixodes scapularis, including global sensitivity analyses of R0. Several variants exist with differing closure assumptions.

*Deliberately not cited by accession: resolving and pinning the exact variants is the project's first task.*

## Signed interaction graph

| Edge | Sign | Basis | Confidence |
|---|:--:|---|---|
| `host_I` → `larvae_I` | + | infected hosts infect feeding larvae | standard across variants |
| `larvae_I` → `nymph_I` | + | transstadial passage, larva to nymph | standard |
| `nymph_I` → `host_I` | + | infected nymphs infect hosts | standard |
| `nymph_I` → `adult_I` | + | transstadial passage, nymph to adult | standard |
| `adult_I` → `larvae_I` | 0 | transovarial transmission | CONTESTED: assumed negligible in most variants, nonzero in some |
| `host_S` → `host_I` | − | depletion of susceptibles | standard |

Edges marked CONTESTED or UNKNOWN are the ones that matter: a certificate computed under each attribution
says whether the disagreement changes any structural conclusion.

## Questions to certify

1. Are total tick and total host populations exactly conserved wherever the model claims closure?
2. Can any compartment become negative for any positive parameter assignment?
3. Is R0 monotone in the tick-host contact rate and in nymphal density, as the sensitivity analyses assume?
4. Does setting the transovarial edge to zero change any structural conclusion?

## Abstraction boundary

What this model ignores, printed beside any conclusion drawn from it:

- seasonal forcing treated as a parameter, not a driver
- no spatial structure or host movement
- single pathogen genotype
- no co-feeding transmission
- no host immunity dynamics
- claims concern this model only, never any real ecosystem

## Before any proof

Review the signed graph against the source first. If the graph is wrong, every certificate computed from
it is worthless no matter how well it is proved.
