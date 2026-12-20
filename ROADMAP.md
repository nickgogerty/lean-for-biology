# Roadmap — the first ninety days

**Partly built, as of 20 December 2026.** The core library, the decision procedures, the conservation
theorem and certificates for all ten starter networks now exist and build ([`RESULTS.md`](RESULTS.md)). The
week-by-week plan below is unchanged, because what was built is the cheap half. Progress against it:

| Block | State |
|---|---|
| Weeks 1–2 · decide what the words mean | **Partly done.** Core types, the certificate document type, the abstraction boundary enforced by construction, the toolchain pinned. *Not done:* units are not yet typed (convention 2), and the design note has not been argued with in public. |
| Weeks 3–6 · make one certificate real | **Done, and then some.** Decidable circuit checks over all ten networks; O(edges) balance certificates at any size; moiety invariants from stoichiometry with an exactness proof. *Not done:* a general SBML reader (fixtures only), and a `biocert check` command line. |
| Weeks 5–9 · run the audit | **Method built, sweep not run.** Blocked on pinning accessions (issue #2). |
| Weeks 7–12 · the flagship | **Structure certified; review outstanding.** The certificate says the switch depends entirely on the edge whose mechanism is unknown. A *Borrelia* biologist has not checked the graph (issue #7), so it is not publishable. |

Convention 2 (typed units) is the one piece of weeks 1–2 that cannot be retrofitted cheaply and has not been
done. It is now the most expensive open debt in the repository.


The ninety days exist to answer one question: **can a structural certificate sharpen or contradict something
already in print?** If two of the first ten cannot, the premise is wrong and the project should stop, having
cost less than one postdoc-year. That is the pilot's kill gate and it is the only success criterion that counts.

## Weeks 1–2 · Decide what the words mean

The cheapest fortnight and the one that determines everything, because none of it can be retrofitted.

- Fix the core types: species, reaction, stoichiometry, signed interaction graph.
- **Context is a parameter** on every biological claim ([#6](../../issues/6)).
- **Units are typed** from the first definition.
- Specify the certificate document format ([#3](../../issues/3)): identifier, statement, abstraction boundary,
  axiom audit, provenance with a named human reviewer.
- Pin the toolchain: Lean version, Mathlib commit, `crnt-lean` commit. Re-audit axioms on every build.

**Done when:** a design note exists, the Lean community has argued with it in public, and the core types
compile with nothing proved about them.

## Weeks 3–6 · Make one certificate real

- Decidable negative-cycle and positive-cycle checks over exact rationals, performant to ~40 nodes
  (the separable half of [#1](../../issues/1)).
- Moiety-invariant extraction from a stoichiometric matrix ([#5](../../issues/5)).
- SBML reader emitting a signed graph, carrying GO and SBO identifiers through as opaque labels with
  provenance ([#4](../../issues/4)).
- `biocert check model.sbml` printing the certificate, the abstraction boundary, and — when the certificate
  cannot close — the single edge whose sign would decide it.

**Done when:** project 4, the lac operon, certifies correctly and project 5's negative controls **fail**
correctly. A tool that certifies everything certifies nothing, so the failures are the milestone.

## Weeks 5–9 · Run the audit while the hard proofs continue

Project 8 ([#8](../../issues/8)) runs in parallel because it needs no per-model domain judgement.

- Pin every curated BioModels entry by accession and version ([#2](../../issues/2)).
- Audit all 1,096 curated entries; classify each as *asserted and implied*, *implied not asserted*, or
  **asserted not implied**.
- Human-adjudicate every mismatch before publication, and report how many were rejected at that stage.

**Done when:** there is a number nobody had before, with every mismatch reproducible from a pinned version.
This is the deliverable most likely to reach people outside the project.

## Weeks 7–12 · The flagship

Project 1 ([#9](../../issues/9)), the *Borrelia* RpoS–BosR switch.

- Domain review of the signed graph by a *Borrelia* biologist, first ([#7](../../issues/7)).
- Certify that a positive cycle exists, so bistability is not excluded.
- Certify whether bistability **requires** the `rpoS_protein → bosR` edge — the one whose mechanism the paper's
  authors could not identify. If it does, that unexplained mechanism is what the whole antigenic switch
  depends on, and that is a sentence a laboratory can act on.
- Compute the ospA attribution both ways and report whether the contested edge changes any conclusion.

**Done when:** a certificate exists with a named human reviewer, or the tool has named the measurement that
would close it. Either is publishable, which is why this is the flagship.

## Running throughout

- **Review ceiling of one week** on every contribution, whoever or whatever drafted it. Agent-drafted proofs
  are expected; agent-drafted definitions need a named human owner.
- **Three services online** from the first week the tool runs: the zero-install certificate form, the kernel
  worker pool with a warm Mathlib cache, and the docs site with a public dependency graph showing what is
  proved and what is open. About $350 a month.
- **Issue [#1](../../issues/1) stays open and advertised.** It is the recruiting task: a real, bounded, open
  problem that `grn-lean` leaves unasserted, and whoever closes it has written the hardest third of the
  release.

## What is deliberately not in the first ninety days

Ontology bridges to GO, SBO or BioPAX. Statistical inference. PDE and spatial models. Anything needing a
non-monotonic logic. Any claim about biological truth rather than model structure. Journal partnerships —
they cost a year of meetings and are worth nothing until a corpus exists.

## Gate, at day ninety

| Test | Pass condition |
|---|---|
| Does it discriminate? | Projects 4 and 5 certify and fail as designed |
| Does it find anything? | The audit produces a rate of asserted-not-implied invariants |
| Does it matter? | **Two of the first ten certificates sharpen or contradict a published claim** |

The third row is the gate. The first two can pass while the third fails, and if that happens the honest
outcome is to publish the audit, hand the tooling to a standards body, and stop.
