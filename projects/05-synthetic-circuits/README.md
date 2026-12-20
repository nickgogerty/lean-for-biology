# Synthetic toggle switch and repressilator (negative controls)

**Tracking issue:** [#13](../../../../issues/13) · **Certificates:** switch, oscillation, negative controls · **Estimate:** 1 week

**Status: certified (structure only).** The signed graph below is now checked by the Lean kernel.
What is *not* done: no domain expert has reviewed the graph against its source, which is review
question 1 in [CONTRIBUTING.md](../../CONTRIBUTING.md) and comes before anything here is citable.

Certificates: [`biocert/Projects/P05SyntheticCircuits.lean`](../../biocert/Projects/P05SyntheticCircuits.lean)
- *as listed in network.json*: positive circuit present; **no negative circuit** — sustained oscillation excluded for every parameter value; every positive circuit uses `A → B`, `B → A`.

Certificates: [`biocert/Projects/P05SyntheticCircuitsRepressilator.lean`](../../biocert/Projects/P05SyntheticCircuitsRepressilator.lean) — repressilator
- *as listed in network.json*: **no positive circuit** — switching excluded for every parameter value; negative circuit present; every negative circuit uses `A → B`, `B → C`, `C → A`.

Regenerate with `python3 tools/biocert.py generate`, then `cd biocert && lake build`.

## Source

The two-gene mutual-repression toggle and the three-gene ring oscillator, as designed in the synthetic biology literature and represented in curated model repositories and circuit design tools.

*These are the discrimination tests: a tool that certifies everything certifies nothing.*

## Signed interaction graph

| Edge | Sign | Basis | Confidence |
|---|:--:|---|---|
| `A` → `B` | − | toggle: A represses B | by construction |
| `B` → `A` | − | toggle: B represses A | by construction |

Edges marked CONTESTED or UNKNOWN are the ones that matter: a certificate computed under each attribution
says whether the disagreement changes any structural conclusion.

## Questions to certify

1. Does the toggle certify as a switch, and fail the oscillation certificate?
2. Does the repressilator certify as an oscillator, and fail the switch certificate?
3. Are both failures reported as 'not excluded' versus 'excluded' correctly, rather than as errors?

## Abstraction boundary

What this model ignores, printed beside any conclusion drawn from it:

- deterministic, no molecular noise
- no plasmid copy-number variation
- no growth dilution
- no resource competition between circuits
- claims concern these models only

## Before any proof

Review the signed graph against the source first. If the graph is wrong, every certificate computed from
it is worthless no matter how well it is proved.
