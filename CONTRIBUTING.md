# Contributing

Nothing has been built yet. There is no library to contribute to — so the useful contributions right now
are the ones that decide what the library will be. Those are listed below, hardest first.

Three rules govern everything here, and they are not negotiable because retrofitting any of them is a rewrite.

1. **Context is a parameter.** Every biological claim carries the context it holds in. Not
   `∀ c, translate c = aa` but `∀ (t : Table) c, translate t c = t.map c`. An exception then becomes a second
   instance of a type rather than a contradiction that makes the library unsound.
2. **Units are typed.** Dimensional discipline from the first definition. The warning is K-Lean, which treats
   every quantity as a dimensionless real and cannot now be fixed cheaply.
3. **Every theorem publishes its abstraction boundary.** The list of what the model ignores ships beside the
   conclusion, in the same type. The prover checks logic, not biological fidelity, and a certificate read as a
   claim about real cells is the one failure mode with no recovery path.

A contribution unit must be reviewable by one person in a week, whoever or whatever drafted it. Agent-drafted
proofs are welcome and expected; agent-drafted *definitions* are not accepted without a named human owner.

---

## Issue #1 — the oscillator necessity direction

**The problem.** For a signed interaction graph, the presence of a negative feedback loop is necessary for
sustained oscillation in the associated ODE system. The *sufficiency* direction is false in general and is not
what is being asked for. What is wanted is the necessity direction, stated and proved in Lean 4 over Mathlib,
at the level of generality the certificate needs:

> For a system ẋ = f(x) on a positive orthant with a sign-definite Jacobian whose interaction graph contains no
> negative cycle, no non-constant periodic orbit exists, for any parameter values consistent with that sign
> structure.

**Why it is issue #1.** `grn-lean` proves the sensor and switch certificates and leaves this one explicitly
open: the necessary-condition direction and the realization direction are both unasserted. It is therefore a
real open task in an existing repository, bounded, and shaped like a Mathlib contribution rather than like
project scaffolding. Whoever closes it has produced a publishable result and has, incidentally, written the
hardest third of the first release.

**What a complete answer looks like.**

- A Lean statement that a reviewer agrees is the right one before any proof is attempted. Open a discussion
  with the statement alone first; the statement is the hard part.
- A proof with no `sorry`, depending only on Lean's three standard axioms, with the axiom audit in the PR.
- The hypotheses made explicit and minimal — in particular what is assumed about boundedness, about the
  positivity of the orthant, and about whether the sign structure is required to be constant on the whole
  region or only on the trajectory.
- A counterexample showing the converse fails, so nobody later mistakes the certificate for a sufficiency claim.

**What would also be valuable and is much easier.** A clean statement of the *decidable* graph-theoretic half —
that a finite signed graph contains no negative cycle — with `decide` performance good enough for networks of
forty nodes. That is separable from the dynamical half and is a good first contribution.

---

## Other open issues

| # | Task | Shape | Good first issue |
|---|---|---|---|
| 2 | Resolve and pin the exact BioModels entries for projects 3–10; publish the resolution with versions | Curation | yes |
| 3 | Specify the certificate document format: identifier, statement, abstraction boundary, axiom audit, provenance | Design | yes |
| 4 | SBML reader producing a signed interaction graph over exact rationals | Software | no |
| 5 | Decidable moiety-invariant extraction from a stoichiometric matrix | Lean + software | no |
| 6 | Argue with the context-parameter convention before it is fixed | Design | yes |
| 7 | Review the Lyme wiring in `projects/lyme-rpos-bosr/network.json` against the source | Domain | yes |

Issues 2, 3, 6 and 7 need no Lean at all. Issue 7 in particular wants a *Borrelia* biologist, not a formalist:
if the signed graph is wrong, every certificate computed from it is worthless no matter how well it is proved.

## Reviewing a certificate

Ask four questions, in this order, and stop at the first failure.

1. Is the signed graph a faithful reading of the cited source? (Domain question. Most failures are here.)
2. Is the abstraction boundary complete enough that the conclusion cannot be misread?
3. Does the Lean statement say what the prose claims it says?
4. Does it build, with no `sorry`, on the pinned toolchain?

A certificate that passes 3 and 4 but fails 1 is worse than no certificate, because it is citable.
