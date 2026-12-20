# NF-kB / IkB oscillation and compartmental conservation

**Tracking issue:** [#15](../../../../issues/15) · **Certificates:** oscillation, conservation · **Estimate:** 2 weeks

**Status: certified (structure only).** The signed graph below is now checked by the Lean kernel.
What is *not* done: no domain expert has reviewed the graph against its source, which is review
question 1 in [CONTRIBUTING.md](../../CONTRIBUTING.md) and comes before anything here is citable.

Certificates: [`biocert/Projects/P07NfkbIkb.lean`](../../biocert/Projects/P07NfkbIkb.lean)
- *as listed in network.json*: **no positive circuit** — switching excluded for every parameter value; negative circuit present.

Regenerate with `python3 tools/biocert.py generate`, then `cd biocert && lake build`.

## Source

Curated NF-kB signalling models in BioModels and their many descendants.

*Compartmental conservation errors are a realistic find in this family.*

## Signed interaction graph

| Edge | Sign | Basis | Confidence |
|---|:--:|---|---|
| `NFkB_nuc` → `ikb_mRNA` | + | nuclear NF-kB transactivates IkB | established |
| `ikb_mRNA` → `IkB` | + | translation | established |
| `IkB` → `NFkB_nuc` | − | IkB sequesters NF-kB and exports it | established |
| `NFkB_cyt` → `NFkB_nuc` | + | nuclear import | established |
| `NFkB_nuc` → `NFkB_cyt` | − | export; shuttling pair | established |

Edges marked CONTESTED or UNKNOWN are the ones that matter: a certificate computed under each attribution
says whether the disagreement changes any structural conclusion.

## Questions to certify

1. Is a negative cycle present, so oscillation is not excluded?
2. Is total NF-kB conserved across the nuclear and cytoplasmic compartments, as the models assert?
3. Do the compartment volumes enter the conservation law correctly, or is the invariant stated in concentrations where it only holds in amounts?

## Abstraction boundary

What this model ignores, printed beside any conclusion drawn from it:

- two compartments only
- no IKK upstream dynamics
- no A20 or other feedback arms
- no receptor-level signalling
- claims concern this model only

## Before any proof

Review the signed graph against the source first. If the graph is wrong, every certificate computed from
it is worthless no matter how well it is proved.
