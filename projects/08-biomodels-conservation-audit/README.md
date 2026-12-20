# Project 8 — audit every conservation law BioModels asserts

**Tracking issue:** [#8](../../../../issues/8) · **Certificate:** conservation, at scale · **Estimate:** 4 weeks

**Start here.** This is the most automatable project in the set and the only one that produces a measured,
field-level number rather than a result about one model.

**Status: method built and checked; the sweep has not run.** `tools/conservation.py` reads SBML
stoichiometry, computes an exact integer basis of the left null space, classifies every asserted invariant,
and emits Lean that the kernel re-checks. It runs end to end on two fixtures in `fixtures/`, one of which
asserts an invariant its own stoichiometry does not keep — the audit's deliverable category — and the
refutation ships with an explicit flux vector that breaks it. See [`../../RESULTS.md`](../../RESULTS.md).

What is *not* done: accessions and versions are not pinned (issue #2), so no BioModels entry has been
audited. `audit.lean` is the original sketch, kept for comparison.

```
python3 tools/conservation.py audit projects/08-biomodels-conservation-audit/fixtures/nfkb_shuttle.xml \
    projects/08-biomodels-conservation-audit/fixtures/asserted.json
```

## The question

For every curated BioModels entry: compute the moiety invariants implied by its stoichiometric matrix, then
compare them with the invariants the model itself asserts — in its annotations, its assignment rules, or its
accompanying paper. Report every mismatch.

Three kinds of finding, in increasing order of interest:

| Finding | Meaning | Expected |
|---|---|---|
| **Asserted and implied** | The model's stated invariant follows from its stoichiometry | most entries |
| **Implied, not asserted** | A conservation law nobody noticed; harmless, sometimes useful | common |
| **Asserted, not implied** | The model claims an invariant its own equations do not keep | **unknown rate** |

The third row is the deliverable. Nobody knows how often it happens. Whatever the number is, it is citable,
and it establishes the tool as an auditor rather than a curiosity.

## Why this one is different

Every other project in this list asks a question about one network. This one asks a question about a
literature. It needs no domain judgement per model, no contested edge signs, and no biologist in the loop
for the first pass — which is exactly why it can run while the harder projects are still arguing about
definitions.

It is also the clearest funder story in the set: the output is a number, obtained by machine, that did not
exist before.

## Method

1. Resolve the BioModels export and pin every entry's accession **and version** (issue [#2](../../../../issues/2)).
2. Parse SBML to a stoichiometric matrix over exact rationals (issue [#4](../../../../issues/4)).
3. Compute the left null space — the moiety invariants — as a decidable check (issue [#5](../../../../issues/5)).
4. Extract asserted invariants from annotations and assignment rules. This step is the one that will need
   human adjudication: an assertion in prose is not machine-readable, and a conservative reading is required.
5. Emit one certificate per entry, each with its abstraction boundary and the entry version.
6. Publish the aggregate: counts per category, with every mismatch listed and reproducible.

## Honest difficulties

- **Step 4 is the hard one.** Models assert invariants informally. A false positive — reporting a model as
  wrong when it merely stated its invariant loosely — would damage the project more than finding nothing.
  Every mismatch must be re-read by a human before publication, and the paper must report how many were
  rejected at that stage.
- **Concentrations versus amounts.** An invariant that holds in amounts is false in concentrations when
  compartment volumes differ. Several apparent errors will be this, and it is a real finding about
  presentation rather than about the equations.
- **Non-curated entries** are a separate pass, and should be reported separately; mixing them would make the
  headline number meaningless.

## Scope

1,096 manually curated, 1,666 non-curated and 833 auto-generated entries, as read on 16 December 2026.
The curated set is the first pass.
