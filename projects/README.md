# Starter projects

Ten projects, each with a signed interaction graph read from the literature, the questions to certify, an
abstraction boundary, and **kernel-checked certificates generated from the graph**.

**All ten now certify.** Results are in [`../RESULTS.md`](../RESULTS.md) and
[`results.html`](../results.html); the Lean is in [`../biocert/Projects/`](../biocert/Projects). Every
contested or unknown edge is certified both ways, so each table says whether the disagreement changes any
structural conclusion.

**What has not happened: no domain expert has reviewed any signed graph against its source.** That is review
question 1 in [../CONTRIBUTING.md](../CONTRIBUTING.md) and it comes before any of this is citable.

Start with project 8. It is the most automatable, needs no per-model domain judgement, and is the only one
whose deliverable is a measured number rather than a result about one network.

| | Project | Certificates | Estimate | Issue |
|---|---|---|---|---|
| **08** | [**BioModels conservation audit**](08-biomodels-conservation-audit) — start here | conservation, at scale | 4 weeks | [#8](../../issues/8) |
| 01 | [Lyme antigenic switch](01-lyme-rpos-bosr) — flagship | switch | 3–4 weeks | [#9](../../issues/9) |
| 02 | [Lyme enzootic cycle](02-lyme-enzootic) | conservation, monotonicity | 2 weeks | [#10](../../issues/10) |
| 03 | [p53–Mdm2](03-p53-mdm2) | oscillation, conservation | 2 weeks | [#11](../../issues/11) |
| 04 | [lac operon](04-lac-operon) — regression test | switch, monotonicity | 1 week | [#12](../../issues/12) |
| 05 | [Synthetic circuits](05-synthetic-circuits) — negative controls | switch, oscillation | 1 week | [#13](../../issues/13) |
| 06 | [MAPK cascade](06-mapk-cascade) | switch | 3 weeks | [#14](../../issues/14) |
| 07 | [NF-κB / IκB](07-nfkb-ikb) | oscillation, conservation | 2 weeks | [#15](../../issues/15) |
| 09 | [Rb–E2F restriction point](09-rb-e2f) | switch | 2 weeks | [#16](../../issues/16) |
| 10 | [Circadian clocks](10-circadian) | oscillation | 3 weeks | [#17](../../issues/17) |

## Every folder has the same shape

- `network.json` — species, signed edges with a **provenance note and a confidence level per edge**, the
  questions to certify, and the abstraction boundary.
- `README.md` — the source, the edge table, what to certify, and what the model ignores.
- `Certificate.lean` — the original hand-written sketch, kept for comparison with the generated file.
- the generated certificates in `../biocert/Projects/`, written by `tools/biocert.py` and checked by `lake build`.

## The edges that matter are the uncertain ones

Each network marks edges `CONTESTED` or `MECHANISM UNKNOWN` where the literature is unsettled. Those are the
point. A certificate computed under each attribution says whether the disagreement changes any structural
conclusion — and if it does, the tool has named the measurement that would settle it.

## Before any proof, in every project

Review the signed graph against the cited source. If the graph misreads the paper, every certificate computed
from it is worthless however well it is proved, and worse than no certificate at all, because it is citable.
