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

| File | What it is |
|---|---|
| [`index.html`](index.html) | **Main briefing.** State of Lean across domains as of December 2026, the four gaps biology adds, and a structured debate among twelve MECE expert personas with four motions and recorded votes. |
| [`guide.html`](guide.html) | **Plain-English guide.** No background assumed: what the tool does, a worked two-gene example, the phases, and a costing for building it mostly with AI agents. |
| [`cost.html`](cost.html) | **Cost and hosting.** Three phases, two kill gates, line-by-line budget, the eight services that must be online, and what every stakeholder gives and gets. |
| [`atlas.html`](atlas.html) | **Atlas of twenty-five views.** Twenty-five non-overlapping figures covering why, where, what, who, how, and how it fails. |
| [`NOTES.md`](NOTES.md) | Research notes with sources, and the debate record in plain text. |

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
