# Frontier — what changed between September and December 2026, and what this repo did about it

**Bottom line.** Lean now carries 17-million-line proofs and machine-checked results about fluid dynamics, so
scale is no longer the obstacle for biology. The obstacles are **what a proof is about** and **whether anyone
can check that the statement says what the prose says**. This repository now answers both in code: a small
trusted core whose definitions a biologist can read, kernel-checked certificates for all ten projects, and a
certificate type that will not accept a "may" claim as a finding.

Scanned on X on 20 December 2026 and checked against primary sources. Social-media items are marked as such.

---

## 1 · Four developments that matter for biology

### Scale stopped being the constraint

- **Riemann Hypothesis, 20 Nov 2026.** Levent Alpöge, working with Claude, released the proof only as Lean:
  175,187 files and 17,374,215 lines. The next day the Lean FRO and the Mathlib Initiative certified that both
  the statement and the proof are correct. A rewrite by colleagues at Anthropic brought it to about 300,000
  lines, and a distributed human audit is still in progress.
  ([arXiv 2611.38553](https://arxiv.org/pdf/2611.38553), [arXiv 2612.08225](https://arxiv.org/pdf/2612.08225))
- **Navier–Stokes, 8 Sep 2026.** OpenAI published a finite-time blow-up for 3D Navier–Stokes with a Lean
  formalization. Credit is disputed, and mathematicians have said the proof taught them little.
  ([OpenAI](https://openai.com/index/navier-stokes-solution/), [NPR](https://www.npr.org/2026/09/22/nx-s1-5968588/openai-navier-stokes-problem-mathematicians-learn-little))

**What it means here.** Issue #1, the necessity half of Thomas's oscillation rule, is analysis on an ODE
system. It is far smaller than either result above. It is now a job for an agent with a human statement
reviewer, not a recruiting gamble.

### Checking the statement became the hard part

The RH certification is worth copying for its procedure more than its result. The Mathlib statement was vetted
by experts. Dozens of people reproduced the build. Two independent comparison tools then confirmed that the
proved theorem matches the vetted statement. On X the same week, a widely shared post put it as
*"It compiles in Lean" is no longer enough*.

**What this repo did.** (a) All certificate meanings live in one short file, `biocert/BioCert/SignGraph.lean`,
for statement review. (b) `tools/axiom_audit.py` rejects `sorry`, `native_decide` and any new axiom.
(c) A planted false claim is shown to fail the build. (d) Every certificate carries its *bridges*: the
literature theorems that turn a structural fact into a dynamical reading, marked as not proved in Lean.

### Biology got a catalogue of conjectures, and a proof that "may" is free

- **Claude Conjectures, 17 Dec 2026.** Anthropic published several hundred AI-generated molecular-biology
  hypotheses, chosen from tens of thousands, with up to $100M in grants to test them. Preliminary wet-lab
  support was reported for four.
  ([summary](https://letsdatascience.com/news/anthropic-releases-claude-conjectures-catalog-with-up-to-100-5ac7bf0c))
- **A Lean "proof" of Conjecture 01, 20 Dec 2026** *(X, @7uomoki)*. Conjecture 01 says some soil bacteria
  may read GAA as a 23rd amino acid. The post advertised the proof as having zero experiments, zero axioms
  and zero sorrys. Its author said openly that it was commentary: a claim phrased with "may" is an
  existential over interpretations, so it can be proved by picking one.

**What this repo did.** `biocert/BioCert/Vacuity.lean` makes the point in five lines. `Certificate.modality`
separates `excluded` and `required`, which are informative, from `notExcluded`, which only shows capacity and
is never presented as a discovery. That is the repo's thesis ("certify wiring, rule mechanisms out") applied
to a live failure mode.

### First Lean theorems in theoretical biology

- **RNA designability, Aug 2026.** An AI-proved, Lean-checked theorem: *Designability of RNA Targets with Up
  to Two Length-2 Helices*, with semantic regression theorems that tie the definitions to the paper's
  examples. ([arXiv 2608.25194](https://arxiv.org/pdf/2608.25194))
- **Lean4Human, 17 Dec 2026** *(X)*. Launched as a shared, Lean-verified knowledge graph where people bring
  their own AI to open problems. So far it covers mathematics and physics, not biology.

**What it means here.** Combinatorial biology (RNA structure, signed networks, stoichiometry) is where Lean
lands first, because its objects are finite and its questions decidable. That is the same bet BioCert makes.

---

## 2 · What was built in this pass

| Layer | File | Status |
|---|---|---|
| Trusted definitions | `biocert/BioCert/SignGraph.lean` | Signed graphs, paths, simple circuits, circuit sign, load-bearing edges |
| Decision procedure | `biocert/BioCert/Decide.lean` | Simple-path enumeration **proved sound and complete**; layered scan with exhaustion checked by computation, so no pigeonhole lemma is trusted |
| O(edges) certificates | `biocert/BioCert/Balance.lean` | Sign potential + SCC levels ⇒ **no negative circuit**, at any size. This is the decidable half of issue #1. Explicit circuit witnesses for the other direction |
| Conservation | `biocert/BioCert/Conservation.lean` | **Proved:** yᵀN = 0 ⇒ y·x is conserved for every flux vector. Exact integers |
| Certificate type | `biocert/BioCert/Certificate.lean` | Boundary required by construction; modality; bridges; reviewer field gates `Publishable` |
| Vacuity | `biocert/BioCert/Vacuity.lean` | The Conjecture-01 lesson, formalized |
| Finder → kernel | `tools/biocert.py`, `tools/conservation.py` | Untrusted Python proposes; the Lean kernel re-decides. The LRAT model from SAT solving |
| Results | `RESULTS.md`, `results.html`, `biocert/Projects/*.lean` | 10 graphs, 17 variants including every contested edge, 2 SBML fixtures |

**Performance** (kernel, two CPU cores, `decide +kernel`, no `native_decide`): every project builds in about
3 s from cold. Synthetic 40-species networks take about 2 s. A 200-species, 240-edge network with 7,707
circuits certifies "no negative circuit" plus a positive witness in 32 s. The exhaustive "no positive
circuit" scan is the slow direction: about 37 s for a bare 40-cycle.

## 3 · What the first certificates say

These hold for the graphs as drawn, which no domain expert has reviewed yet.

- **Lyme RpoS–BosR (flagship).** The only positive circuit uses `rpoS_protein → bosR`, the edge whose mechanism
  is unknown. Remove it and switching is excluded for every parameter value. Flip its sign and the loop can
  oscillate but cannot switch. The contested ospA attribution changes no structural conclusion. So the
  unexplained stabilisation of BosR carries the entire switch, and that is a measurement a lab can make.
- **MAPK.** In this three-node abstraction, bistability can come only from the contested ERK → Raf feedback.
  Without it the graph is acyclic. Any bistability seen in a model without that edge must come from structure
  this graph leaves out, such as multisite phosphorylation.
- **Rb–E2F.** Neither positive loop is load-bearing on its own, so structure alone cannot say which one
  carries irreversibility. That is now a precisely stated rate question.
- **Controls.** The toggle and repressilator discriminate as designed. The lac operon reproduces the
  textbook result that the transport edge is load-bearing.

## 4 · Next, in order

1. **Domain review of every signed graph** (issue #7 for Lyme first). Nothing above is publishable until then.
2. **Issue #1, dynamical half**, as an agent-sized Mathlib task: no negative circuit ⇒ no non-constant
   periodic orbit, under a sign-constant Jacobian. Statement first, reviewed in public.
3. **Rotation-canonical scan.** Enumerate each circuit once from its minimum vertex. That should speed up the
   "no positive circuit" direction about n-fold.
4. **BioModels sweep** (project 8) once accessions are pinned (issue #2). The code path already runs on
   fixtures.
5. **Proposed project 11: logical-form triage of the Claude Conjectures.** Classify each conjecture as
   *possibility*, *universal over a pinned context* or *structural claim about a pathway*. Run BioCert on any
   conjecture that proposes a regulatory loop, so a lab sees which edge a proposed switch depends on before
   spending a grant on it.
