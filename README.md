# Lean for biology

A research briefing, an expert debate, a costing, and an atlas of twenty-five diagrams on whether an
open-source **Lean 4 ecosystem for biology** is worth building — and, if so, where it should start.

**The short version.** Don't formalize biological *knowledge*. Certify biological *wiring*. The proposed
starting project, "BioCert", reads a network model in a format biologists already use (SBML, SBGN, LOICA JSON),
computes a signed interaction graph, and returns a kernel-checked certificate that holds **for every parameter
value at once**: no positive feedback loop so no bistability, no negative loop so no sustained oscillation,
these conservation laws hold exactly. When a certificate cannot close, it names the single edge whose sign
would decide the question — which is an experiment, and the only output a bench scientist can act on this week.

> Status: a proposal with an empty evidence column. Nothing here has been built. The five standing
> falsification tests are written down in the atlas precisely so they cannot be quietly rewritten later.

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
| [`projects/`](projects) | Starter folders for all ten projects: a signed interaction graph with per-edge provenance and confidence, the questions to certify, an abstraction boundary, and a Lean sketch that does **not** build. |

The pages are self-contained HTML. Open any of them in a browser, or serve the folder:

```sh
python3 -m http.server 8000   # then open http://localhost:8000
```

To publish them as a website, enable GitHub Pages on this repository (Settings → Pages → deploy from the
`main` branch, root folder). No build step is needed.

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
