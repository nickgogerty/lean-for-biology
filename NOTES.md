# Research notes and debate record

Compiled 16 December 2026. Everything below is either a cited external fact or a clearly marked estimate.

---

## 1. State of formal proof, December 2026

### Mathematics
- **Mathlib**: over 200,000 theorems, 2.2M+ lines; 8,000+ GitHub repositories depend on Lean; 200,000+ editor
  installs. Source: [de Moura, ETAPS Industry 2026](https://leodemoura.github.io/static/etaps-industry-2026/).
- **Fermat's Last Theorem**: first complete computer-checked proof, ~13 million lines of Lean, produced in about
  eleven days with roughly six billion output tokens, following the Darmon–Diamond–Taylor exposition. Adapts
  pieces of Kevin Buzzard's community FLT project (started 2024, 86-page blueprint) and flt-regular. Uses only
  Lean's three standard axioms. Source:
  [Anthropic, 4 Sept 2026](https://www.anthropic.com/research/formalizing-fermats-last-theorem).
- **Navier–Stokes**: OpenAI released an AI-generated blow-up argument with a Lean formalization, reportedly from
  ~10,000 concurrent agents. Provenance and credit publicly disputed; not yet accepted by reviewers. Source:
  [Campus Technology, 10 Sept 2026](https://campustechnology.com/articles/2026/09/10/ai-giants-report-advances-in-mathematical-research.aspx).

### Software and systems verification
From the ETAPS Industry 2026 deck and [AWS](https://aws.amazon.com/blogs/opensource/lean-into-verified-software-development):
- **Cedar** (AWS): Lean model ~10× smaller than the Rust production code; ~100M differential random tests nightly.
- **SampCert** (AWS): 12,000+ lines of Lean proof, deployed in AWS Clean Rooms Differential Privacy.
- **Waimea** (AWS): CompCert-style compiler for Trainium, ~200,000 lines of Lean.
- **Move borrow checker**: 39,000 lines of mechanized metatheory in 27 working days with AI assistance; the deck
  estimates 5–6 months without.
- **Veil**: all 16 distributed-protocol case studies verified, 87.5% in under 15 seconds.
- **Harmonic Aristotle**: formal Lean proofs for 5 of 6 IMO 2025 problems (gold-medal standard).
- Industry and startup users named: AWS, Google, Microsoft, NUS, Nethermind, Galois, Harmonic, Axiom, Math Inc,
  Logical Intelligence, Google DeepMind, ByteDance.

### Physics
- **PhysLean**: index notation, Wick's theorem. [nLab entry](https://ncatlab.org/nlab/show/PhysLean).
- **PhysProver** ([arXiv 2601.15737](https://arxiv.org/html/2601.15737v1)) and
  **Lean4Physics** ([arXiv 2510.26094](https://arxiv.org/html/2510.26094v1)): college-level physics benchmarks.

### Chemistry
- [Formalizing chemical physics using the Lean theorem prover](https://pubs.rsc.org/en/content/articlehtml/2023/dd/d3dd00077j),
  *Digital Discovery* 2024: Langmuir and BET adsorption derivations; LeanLJ checked against NIST reference values.

### Economics
- **EconCSLib** ([arXiv 2606.16144](https://arxiv.org/abs/2606.16144), June 2026): game theory, mechanism design,
  social choice; intends to host machine-checked open problems. Size not stated.
- Mechanized constant-product AMM and voting-theory results.

### Reaction-network theory — the nearest neighbour
- **crnt-lean**: the base library.
- **Ripple** ([arXiv 2607.13531](https://arxiv.org/abs/2607.13531), Chen & Huang, July 2026): real-time CRN
  computation, a GPAC/polynomial-ODE compilation pipeline, three majority algorithms, three machine-checked
  versions of Kurtz's mean-field theorem, and two Turing-completeness results. Written predominantly by AI agents
  using public models. **Found gaps in published proofs**, including a compilation step that transiently leaves
  the unit interval.
- **Global convergence of weakly reversible deficiency-zero mass-action systems**
  ([arXiv 2612.13307](https://arxiv.org/pdf/2612.13307), Liu & Huang, Dec 2026): formalized in Lean 4, connecting
  crnt-lean and the Shah–Guo development; only the three standard axioms. The Lean code and a first draft of the
  paper were written with Claude. **Depends on an unrefereed machine-checked preprint.**
- **Global convergence of detailed balanced mass-action systems**
  ([arXiv 2610.30808](https://arxiv.org/pdf/2610.30808), Lv et al., Oct 2026): ~9,300 lines of Lean 4, ~7,900
  adapted from an earlier persistence formalization; no `sorry`; produced in an agent harness.

### Biology — demonstrators only
- **Reasoning about the Genetic Code in Lean** ([arXiv 2610.36343](https://arxiv.org/html/2610.36343v1),
  Jones & Josephson, UMBC, Oct 2026). Nucleotides and amino acids as inductive types; transcription, translation,
  replication, point and frameshift mutations, reverse transcription. Proves the code is redundant
  (non-injective), transcription is injective, and length is conserved. **Explicitly ignores** intron splicing,
  poly-A tails, the 5′ cap; treats stop codons as amino acids; does not model alternative genetic codes.
  Authors state plainly that the prover checks logical consistency, not biological fidelity, and that a fully
  faithful model would require all of physics. Lean caught real semantic errors in their own definitions.
- **K-Lean** ([preprint, June 2026](https://www.researchgate.net/publication/407438721_K-Lean_Machine-Verified_Formal_Proofs_for_Computational_Biology)):
  94 Lean 4 contracts on Mathlib4 covering protein structure (RMSD, TM-score, FRET), enzyme kinetics
  (Michaelis–Menten, Hill, competitive inhibition), longevity (Gompertz, Weibull), clinical formulas (CKD-EPI
  eGFR), genomics (GC content, mRNA half-life) and epidemiology (SIR, Hardy–Weinberg, Shannon entropy).
  Self-reported: zero `sorry`, CI passing, ~2 min cached build. **Unrefereed.** Limits stated by the authors:
  verifies mathematical properties not floating-point code; no PDE coverage; **all quantities are dimensionless
  reals, with no unit encoding** — the warning that motivates typed units from line one.
- **grn-lean** ([github.com/marpaia/grn-lean](https://github.com/marpaia/grn-lean)): structural certificates for
  gene-regulatory circuits in the Hill-kinetic ODE view, as a companion to LOICA. Reads LOICA JSON, reports a
  signed interaction graph, and checks certificates with `by decide` over exact rationals. Sensor (monotonicity
  ⇒ unique steady state and unique EC50) and switch (positive loop) results proven, sorry-free; **the oscillator
  necessity direction is explicitly open**. Depends on Mathlib and crnt-lean. Small: 27 commits, 4 stars at the
  time of reading.
- [Lean for Science Formalization](https://www.ulam.ai/research/lean-science.pdf) (Chojecki, Feb 2026) describes
  biology as thinner than physics and chemistry; cites a mechanized continuous π-calculus for biochemical process
  modelling and proofs about the genetic code as a finite codon→amino-acid mapping. Recommends dimensional
  analysis as a default typing discipline, and proving over ℝ while computing in floating point with certified
  error bounds; treats probabilistic inference and PDEs as hard frontiers.

### Supporting infrastructure
- [Markov kernels in Mathlib's probability library](https://arxiv.org/html/2510.04070v1) — measure theory and
  kernels are available, so stochastic statements are at least expressible.
- **BioModels**: 1,096 manually curated, 1,666 non-curated and 833 auto-generated models
  ([EBI](https://www.ebi.ac.uk/biomodels/)) — the certification target set.

### Funding comparables
- **Lean FRO**: non-profit founded July 2023 under Convergent Research; Year 4 roadmap published Aug 2026; named
  funders Alex Gerko, Alfred P. Sloan Foundation, Richard Merkin Foundation, Simons Foundation International,
  Convergent Research; donations from Amazon (July 2026, largest in its history), Harmonic (Feb 2026) and XTX
  Markets (Sept 2026). ~20 engineers. [About page](https://lean-lang.org/fro/about/).
- **$10M from Alex Gerko**, announced 24 July 2025, split $5M to Lean FRO and $5M to a new Mathlib Initiative
  incubated at Renaissance Philanthropy.
  [Announcement](https://www.renaissancephilanthropy.org/insights/lean-fro-and-mathlib-receive-10m-from-xtx-markets-founder-alex-gerko-to-further-advance-the-use-of-ai-for-mathematical-research).
  **No life-sciences funder appears anywhere in this list** — hence: pitch as research infrastructure, not biology.

---

## 2. The four gaps biology adds

### Gap 1 — Ontology formalization
OBO-family ontologies are OWL, a two-valued description logic with open-world semantics; moving them into a
dependent type theory is a re-commitment, not a translation.
[Gene ologs](https://arxiv.org/pdf/1909.11210) (Wu, Oxford, revision Nov 2026) applies Spivak–Kent ologs to GO:
most GO terms become types; a GO relation becomes a typed arrow **only if it is functional**, so many-to-many
relations such as transcription-factor regulation must be modelled as spans; annotations and GO-CAM models become
functors into Set, with facts acting as automatically checkable integrity constraints; functors compare ologs and
pushouts merge them. Promising, and an open research programme no biologist is waiting for.

### Gap 2 — Defeasance
Almost every biological universal has documented exceptions. Classical logic cannot hold a universal and its
exception; a proof assistant treats an exception as a contradiction.
- Description-logic work on defeasible inclusions: [DL^N overview](https://arxiv.org/pdf/2009.04978).
- [Know your exceptions: Towards an Ontology of Exceptions in Knowledge Representation](https://arxiv.org/pdf/2403.00685)
  (Sacco & Kutz).
- [DeFAb](https://arxiv.org/pdf/2606.18557) (Cooper et al., Oct 2026): a dataset and symbolic verifier for
  defeasible abduction built from **Gene Ontology annotations**; models add a fact, a rule or an exception and the
  verifier recomputes the theory's predictions. 225,507 records but only 123 revision tasks; simple symbolic
  repairs solve all 336 panel tasks, so the test can be passed without finding a transferable exception class.
  The authors caution that a formally accepted edit may describe no real mechanism.

**Adopted answer**: classical Lean with a mandatory context parameter on every biological claim, plus an exception
registry carrying provenance. Not `∀ codon, translate codon = aa` but `∀ (t : GeneticCodeTable) (codon), ...`.
The exception becomes another inhabitant of a type rather than a refutation. Non-monotonic logics are more
expressive and have no proof-assistant ecosystem, no Mathlib and no AI tooling.

### Gap 3 — Uncertainty
Prove over ℝ, compute in floating point with certified error bounds or interval arithmetic. Honest limits: no
Mathlib support for PDE-based models; K-Lean's dimensionless reals; statistical inference remains a frontier.
**Therefore: certify structure and conservation, never fit.**

### Gap 4 — Domain complexity
The model is never the organism. Every certificate must publish its abstraction boundary as explicitly as its
conclusion. This is the contract, not a defect to be engineered away.

---

## 3. The debate record

Twelve MECE personas, each owning one axis: type theory, systems biology, biomedical ontology, defeasible logic,
ML/AI proving, wet-lab experiment, open-source community, bioinformatics tooling, philosophy of science,
education, funding/adoption, and the case against. Full positions are in `index.html`.

### Motion 1 — "The first deliverable is an ontology bridge: GO and SBO terms as Lean types."
**Rejected, 9–3, with a concession.** Not first — but the beachhead must consume SBO and GO identifiers as
*opaque labels with provenance* from version one so a later bridge has somewhere to attach. Standing dissent
(the ontologist): if the labels stay opaque for three years, the parallel-vocabulary failure happens anyway.

### Motion 2 — "Defeasible reasoning requires a non-monotonic logic; classical Lean is the wrong tool."
**Rejected, 10–2.** Context indexing plus an exception registry is sufficient and buildable. Standing dissent
(philosophy of science), and it is the one worth watching: context-indexing records *that* an exception exists,
never *why*, so the library will accumulate exceptions it cannot explain.

### Motion 3 — "Certifying structural properties is certifying trivialities."
**Rejected, 8–4 — the narrowest vote and the most important dissent.** The panel accepts the charge's sharpest
form: certifying structure cannot resolve a biological controversy by itself. Its value is **elimination**, and
the project must be marketed as elimination, never explanation. The critic's standing test: if by month 12 no
experimentalist has changed an experiment because of a certificate, the thesis has failed.

### Motion 4 — "AI agents can write the library, so scope can be ambitious."
**Split 6–6; chair's decision for the cautious reading.** Agents write the proofs; humans own the definitions and
the review queue. Contribution units stay small enough for a one-week human review regardless of who drafted
them, and every certificate ships with its abstraction boundary in the docstring.

### Agreed without a vote
- Units and dimensions typed from line one.
- Certify structure and conservation, never fit.
- Every theorem publishes its abstraction boundary.
- Read the formats biology already uses: SBML in, JSON and a human-readable certificate out.

---

## 4. The beachhead

**BioCert** — a Lean 4 package plus CLI, on Mathlib and crnt-lean, that turns a network model into a
parameter-free guarantee. First release certifies exactly four things:

1. **Monotonicity** — dose–response well posed, unique steady state and EC50.
2. **Switch** — positive loop present, so bistability is not excluded; absent, so it is excluded entirely.
3. **Oscillation** — negative loop present or absent (the necessity direction is the recruiting task).
4. **Conservation** — exact moiety invariants from the stoichiometric matrix.

### First ninety days
1. Fix the core types with context parameters and typed units.
2. Ship the four certificates with a CLI: `biocert check model.sbml`.
3. Certify ten published models from BioModels, including two expected to fail.
4. Open the oscillator necessity direction as issue #1.
5. Teach it once — a three-week module where students certify a toggle switch.

### Excluded from version one
Ontology bridges, statistical inference, PDE models, spatial models, anything needing a non-monotonic logic, and
any claim about biological truth rather than model structure.

---

## 5. Computed for these pages

Enumerating all sign assignments on three-node interaction graphs, self-loops excluded (729 patterns):

| Property | Count | Share |
|---|---:|---:|
| Contains a positive loop (switch not excluded) | 450 | 62% |
| Contains a negative loop (cycle not excluded) | 446 | 61% |
| Contains both | 276 | 38% |
| **Contains neither — both behaviours ruled out** | **109** | **15%** |

Reproduce with:

```python
import itertools
E = [(0,1),(1,0),(0,2),(2,0),(1,2),(2,1)]
cyc = [[(0,1),(1,0)],[(0,2),(2,0)],[(1,2),(2,1)],
       [(0,1),(1,2),(2,0)],[(0,2),(2,1),(1,0)]]
tot = pos = neg = both = none = 0
for s in itertools.product([-1,0,1], repeat=6):
    w = dict(zip(E, s)); tot += 1
    N = P = False
    for c in cyc:
        if all(w[e] for e in c):
            p = 1
            for e in c: p *= w[e]
            N |= p < 0; P |= p > 0
    pos += P; neg += N; both += N and P; none += not (N or P)
print(tot, pos, neg, both, none)   # 729 450 446 276 109
```

---

## 6. Project 1 — Lyme disease sources

- **Raghunandanan S, Priya R, Lin F, Alanazi F, Zoss A, Warren E, Stewart P, Yang XF.** *Positive feedback
  regulation between RpoS and BosR in the Lyme disease pathogen.* **mBio**, January 2025.
  [doi:10.1128/mbio.02766-24](https://doi.org/10.1128/mbio.02766-24) ·
  [PMC11898620](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC11898620/) · earlier
  [preprint](https://www.biorxiv.org/content/10.1101/2024.09.14.613071.full.pdf).

  Reported wiring: Rrp2 and RpoN activate *rpoS* transcription; BosR binds the *rpoS* 5′ UTR and stabilises
  the transcript; RpoS stabilises BosR **protein** (bosR mRNA unchanged, slower turnover in a spectinomycin
  chase), closing a positive loop; RpoS activates *ospC* and represses *ospA*. Environmental cues
  (temperature, cell density, host-like dialysis-membrane chambers) raise *rpoS* transcription.

  Uncertainties the authors state themselves, and which make this a good first certificate:
  - The mechanism by which RpoS stabilises BosR is **unknown**; they suspect something indirect, possibly
    proteolytic, and found no protease directly regulated by RpoN–RpoS.
  - Whether BosR binds RNA targets other than the *rpoS* 5′ UTR.
  - How environmental signals activate *rpoS* transcription — BosR is not the trigger, and Rrp2 and RpoN
    levels are relatively stable.
  - Conflicting reports on whether BosR or RpoS represses *ospA*.
  - **The proposed loop model is not yet directly tested in vivo.**

- Tick–host transmission and *R*₀ models for *Ixodes scapularis* (project 2) come from the published
  tick-borne disease modelling literature, including global sensitivity analyses of *R*₀; the project's first
  task is to resolve and pin the specific variants rather than cite them generically.

- Curated SBML entries for projects 3–10 (p53–Mdm2, NF-κB, lac operon, synthetic circuits, MAPK, Rb–E2F,
  circadian clocks) are in [BioModels](https://www.ebi.ac.uk/biomodels/). Accessions are deliberately not
  listed here: each project's first task is to resolve the exact entry, record its version, and publish the
  resolution beside the certificate. An accession cited without being opened is a liability.

---

## 7. Standing falsification tests

None has passed. That is the accurate status of a proposal.

| Test | Due | Evidence today |
|---|---|---|
| Two of ten certificates sharpen or contradict a published claim | Month 6 | Formalization has exposed gaps in published reaction-network proofs, but not in a biological model |
| An experimentalist changes a plan because of a certificate | Month 24 | None. This is the thesis, and it is untested |
| An outside contributor lands a certificate unprompted | Month 12 | The oscillator necessity direction is open and unclaimed |
| Work from the project lands upstream in Mathlib | Month 18 | No candidate lemmas identified |
| A standards body resolves certificate identifiers | Month 24 | No contact made |
