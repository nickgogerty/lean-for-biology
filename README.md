# Lean for biology

A working Lean 4 library, kernel-checked certificates for ten biological networks, and the research
briefing, expert debate, costing and atlas that argued for building them.

[![certificates](https://github.com/nickgogerty/lean-for-biology/actions/workflows/ci.yml/badge.svg)](https://github.com/nickgogerty/lean-for-biology/actions/workflows/ci.yml)

**The short version.** Don't formalize biological *knowledge*. Certify biological *wiring*. The proposed
starting project, "BioCert", reads a network model in a format biologists already use (SBML, SBGN, LOICA JSON),
computes a signed interaction graph, and returns a kernel-checked certificate that holds **for every parameter
value at once**: no positive feedback loop so no bistability, no negative loop so no sustained oscillation,
these conservation laws hold exactly. When a certificate cannot close, it names the single edge whose sign
would decide the question — which is an experiment, and the only output a bench scientist can act on this week.

> **Status: the core exists and builds.** `biocert/` is a Lean 4 library with no `sorry`, no Mathlib
> dependency and a cold build of about three seconds. All ten starter projects now carry generated,
> kernel-checked certificates, with every contested edge certified both ways. See
> [`RESULTS.md`](RESULTS.md).
>
> **What is still not done, and matters more:** no domain expert has reviewed any signed graph against its
> source. A certificate about a misread graph is worse than no certificate, because it is citable. The five
> standing falsification tests in the atlas are unchanged, and the day-ninety gate in
> [`ROADMAP.md`](ROADMAP.md) still has one unmet row.

## What the kernel now checks

| | |
|---|---|
| **Switching** | A positive circuit exists, or **no positive circuit exists for any parameter value**. Thomas's first rule (Soulé 2003) then excludes multistationarity. |
| **Oscillation** | A negative circuit exists, or **none does**. Certified in O(edges) by a sign potential over strongly connected components, at any network size — the decidable half of [issue #1](CONTRIBUTING.md). |
| **Load-bearing edges** | Circuits of a given sign exist *and every one of them uses this edge*. Remove it and the capacity is gone. This is what names an experiment. |
| **Conservation** | yᵀN = 0 over exact integers, **proved in Lean to imply** that y·x is constant for every flux vector and every kinetics. A claimed invariant the stoichiometry does not keep is refuted with an explicit flux. |
| **Vacuity** | A "may" claim is an existential over interpretations and is proved by choosing one. [`BioCert/Vacuity.lean`](biocert/BioCert/Vacuity.lean) shows this in five lines, and the certificate type refuses to present possibility as a finding. |

The headline result, for the flagship: **the only positive circuit in the published *Borrelia* RpoS–BosR
wiring runs through `rpoS_protein → bosR`, the one edge whose mechanism its authors could not identify.**
Remove it and switching is excluded for every parameter value. Flip its sign and the loop oscillates but
cannot switch. The contested ospA attribution changes nothing. That is a measurement, not a conclusion —
and it is what the whole proposal said the tool should produce.

```sh
cd biocert && lake build          # ~3 s, no Mathlib
python3 tools/axiom_audit.py      # no sorry, no native_decide, no new axioms
tools/mutation_test.sh            # a knowingly false claim must fail the build
```

## Contents

The HTML files are a microsite. `index.html` is the landing page and links to everything else.

| File | What it is |
|---|---|
| [`index.html`](index.html) | **Landing page.** The argument in brief, the five documents, the ten projects, and the standing falsification tests. |
| [`briefing.html`](briefing.html) | **Main briefing.** State of Lean across domains as of December 2026, the four gaps biology adds, and a structured debate among twelve MECE expert personas with four motions and recorded votes. |
| [`guide.html`](guide.html) | **Plain-English guide.** No background assumed: what the tool does, a worked two-gene example, the phases, a glossary, and a costing for building it mostly with AI agents. |
| [`projects.html`](projects.html) | **Value and the first ten projects.** What this is worth to each stakeholder group with the arithmetic shown, then ten scoped starter projects — the first a Lyme disease switch. |
| [`atlas.html`](atlas.html) | **Atlas of twenty-five views.** Twenty-five non-overlapping figures covering why, where, what, who, how, and how it fails. |
| [`cost.html`](cost.html) | **Cost and hosting.** Three phases, two kill gates, line-by-line budget, the eight services that must be online, and what every stakeholder gives and gets. |
| [`ROADMAP.md`](ROADMAP.md) | **The first ninety days**, week by week, with the day-ninety gate. |
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | How to contribute, the three non-negotiable conventions, and issue #1 — the oscillator necessity direction. |
| [`NOTES.md`](NOTES.md) | Research notes with every source, the debate record, and the reproducible enumeration. |
| [`FRONTIER.md`](FRONTIER.md) | **What changed in the field this autumn** — the 17-million-line Riemann proof, Navier–Stokes, Claude Conjectures and the Lean "proof" of Conjecture 01 — and what this repository did in response. |
| [`RESULTS.md`](RESULTS.md) · [`results.html`](results.html) | **Every certificate, generated from the build.** Ten graphs, seventeen variants, two conservation fixtures. |
| [`biocert/`](biocert) | **The library.** `BioCert/` is the trusted core (definitions, verified decision procedures, the conservation theorem); `Projects/` is generated. |
| [`tools/`](tools) | `biocert.py` (networks → Lean), `conservation.py` (SBML → exact invariants → Lean), `report.py`, `axiom_audit.py`, `bench.py`, `mutation_test.sh`. |
| [`projects/`](projects) | Starter folders for all ten projects: a signed interaction graph with per-edge provenance and confidence, the questions to certify, an abstraction boundary, the generated certificates, and the original Lean sketches kept for comparison. |

The pages are self-contained HTML. Open any of them in a browser, or serve the folder:

```sh
python3 -m http.server 8000   # then open http://localhost:8000
```

To publish them as a website, enable GitHub Pages on this repository (Settings → Pages → deploy from the
`main` branch, root folder). No build step is needed.

## How to check it yourself

Everything a certificate *means* is in one short file, [`biocert/BioCert/SignGraph.lean`](biocert/BioCert/SignGraph.lean):
signed graphs, paths, simple circuits, circuit sign, load-bearing edges. Read those definitions and you have
read the trusted base. The rest of `BioCert/` is proofs about them, and `Projects/` is generated from the
`network.json` files by an **untrusted** Python finder — the same split SAT solvers use with LRAT proofs. If
the finder is wrong, the build fails.

The remaining trust, which no amount of Lean removes: **the signed graph must be a faithful reading of the
paper.** That is a domain question, it is unanswered here, and it is review question 1 in
[`CONTRIBUTING.md`](CONTRIBUTING.md).

## The argument in five lines

1. A parameter sweep can show a behaviour exists. It can never show that **no** parameter value produces one.
2. Structural properties of a network — which feedback loops it contains — decide what it can possibly do,
   independent of the rates.
3. Those properties are **decidable**: a proof checker can settle them by finite inspection, today, with no new
   mathematics.
4. So the useful contribution is **elimination** — ruling out classes of mechanism — not explanation.
5. Everything harder (ontology bridges, stochastic inference, spatial models) is deferred until the project has
   users who can say what is worth formalizing.

## The first ten projects

1. **The Lyme antigenic switch** — can the *Borrelia* RpoS–BosR loop produce a switch at all, and is the
   one edge whose mechanism nobody has identified the edge it depends on? ([starter files](projects/01-lyme-rpos-bosr))
2. **The Lyme enzootic cycle** — does the tick–host model conserve what its authors assume?
3. **p53–Mdm2** — which assumption is the oscillation resting on?
4. **The lac operon** — the regression test with a known answer.
5. **Synthetic toggle and repressilator** — negative controls, to show the tool discriminates.
6. **MAPK cascade** — where does the bistability actually come from?
7. **NF-κB and IκB** — oscillation, and what compartmental conservation really holds.
8. **Audit every BioModels conservation law** — the only project that produces a measured field-level number.
9. **Rb–E2F restriction point** — which of the two positive loops carries irreversibility?
10. **Circadian clocks** — what four published models each structurally guarantee, side by side.

Full briefs with sources, scoping and a code sketch are in [`projects.html`](projects.html); starter folders and
tracking issues are in [`projects/`](projects). **Start with project 8** — it is the most automatable and the only
one whose deliverable is a measured number.

Open issues: [#1](../../issues/1) is the oscillator necessity direction, the recruiting task. Issues
[#2](../../issues/2), [#3](../../issues/3), [#6](../../issues/6) and [#7](../../issues/7) need no Lean at all —
#7 wants a *Borrelia* biologist to check the flagship's signed graph against its source.

## What is deliberately out of scope for a first release

Ontology bridges to GO/SBO/BioPAX, statistical inference, PDE and spatial models, anything needing a
non-monotonic logic, and any claim about biological truth rather than model structure. Every certificate ships
with its **abstraction boundary** — the list of what the model ignores — printed beside the conclusion. The
prover checks logic, not biological fidelity, and the pages say so repeatedly on purpose.

## Costing, in brief

| Route | Cost | Calendar | Human floor |
|---|---|---|---|
| Human team | $1.62M | 24 months | 35% |
| AI-heavy, if the calendar compresses | $572k | 12 months | 62% |
| AI-heavy, if judgement is the bottleneck (expected) | ~$890k | 24 months | 72% |

Preceded in every case by a **$150k six-month pilot with a hard kill gate**. Hosting is about $470/month —
under half a percent of the budget — so what goes online is a decision about reach, not price. Salary and
compute figures are illustrative, with the assumptions printed next to them.

## Caveats on the sources

Several key citations are recent preprints, some unrefereed, some self-reported, and some produced with
AI assistance and disputed provenance. They are cited as existence proofs of an approach, not as mature
dependencies, and each is flagged where it appears. See [`NOTES.md`](NOTES.md).

## License

Text and diagrams: [CC BY 4.0](LICENSE). Reuse freely with attribution.
