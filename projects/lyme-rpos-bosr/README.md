# Project 1 — the Lyme antigenic switch

**Question.** The switch between *Borrelia burgdorferi*'s tick programme (OspA) and its mammalian
programme (OspC) is routinely described as a switch. Can the published regulatory wiring produce one
at *any* parameter values? And if it can, is the one edge whose mechanism nobody has identified the
edge the switch depends on?

**Files**

| File | What it is |
|---|---|
| `network.json` | The signed interaction graph, one provenance note per edge, with the abstraction boundary. Real content; written from the cited paper. |
| `Certificate.lean` | **A sketch that does not build.** It imports a library that does not exist. Committed to show the intended shape of the output. |

**Source.** Raghunandanan S, Priya R, Lin F, Alanazi F, Zoss A, Warren E, Stewart P, Yang XF.
*Positive feedback regulation between RpoS and BosR in the Lyme disease pathogen.* mBio, January 2025.
[doi:10.1128/mbio.02766-24](https://doi.org/10.1128/mbio.02766-24)

**Two edges are the interesting ones.**

1. `rpoS_protein -> bosR` (positive). RpoS slows BosR protein turnover while leaving *bosR* mRNA
   unchanged. The authors could not identify the mechanism and suspect something indirect, possibly
   proteolytic. If `needs_rpoS_to_bosR` holds, this unexplained edge is what the entire switch rests on.
2. `rpoS_protein -> ospA` (negative). The literature conflicts on whether RpoS or BosR represses *ospA*.
   A certificate computed under both attributions says whether the disagreement changes any structural
   conclusion — which is worth knowing before anyone runs another experiment to settle it.

**Why this is project one.** Either outcome is publishable. The certificate closes and a widely
repeated claim gains a machine-checked foundation, or it cannot close and the tool names the
measurement that would settle it. A flagship project needs that property.

**Status.** Not started. No certificate has been computed. The `.lean` file does not compile.
