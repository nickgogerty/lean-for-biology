# Lyme enzootic cycle: tick-host transmission

**Tracking issue:** [#10](../../../../issues/10) · **Certificates:** conservation, monotonicity, non-negativity · **Estimate:** 2 weeks

**Status: not started.** `network.json` is a skeleton read from the cited literature; `Certificate.lean`
is a sketch that **does not build**, because the library it imports does not exist. No certificate has
been computed.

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
