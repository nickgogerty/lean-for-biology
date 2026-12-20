# BioCert

A Lean 4 library for structural certificates about biological networks. Builds in about three seconds with
**no Mathlib dependency**: the trusted base is Lean core plus the few hundred lines in `BioCert/`.

```sh
lake build                           # all certificates
lake env lean --run                  # (nothing to run; the build is the check)
python3 ../tools/axiom_audit.py      # from the repository root
```

## What is trusted, and what is proved

| File | Role |
|---|---|
| `BioCert/Sign.lean` | The sign group {+, −}. |
| `BioCert/SignGraph.lean` | **Read this one.** Every definition a certificate's meaning depends on: `edgeSign`, `Adj`, `IsPath`, `IsSimpleCycle`, `cycleSign`, `HasCycleOfSign`, `LoadBearing`. If these say the wrong thing, the proofs are irrelevant. |
| `BioCert/Decide.lean` | Simple-path enumeration, **proved sound and complete**, plus a layered scan that keeps one layer at a time. Exhaustion (no simple path has n+1 vertices) is checked by computation, so no pigeonhole argument is trusted. |
| `BioCert/Balance.lean` | A sign potential plus a level function certifies **no negative circuit** in O(edges), at any size. Explicit circuit witnesses for the existence direction. |
| `BioCert/Conservation.lean` | Stoichiometry over exact integers. **Theorem:** yᵀN = 0 implies y·x is constant for every flux vector — hence for every kinetics and every parameter value. |
| `BioCert/Certificate.lean` | The certificate document as a type: modality, prose, claim, kernel proof, a non-empty abstraction boundary required by construction, literature `Bridge`s, and a reviewer field that gates `Publishable`. |
| `BioCert/Vacuity.lean` | Why a "may" claim is not a finding, in five lines. |
| `Projects/` | **Generated.** Do not edit. Written by `tools/biocert.py` and `tools/conservation.py`. |

## The finder/checker split

The Python in `tools/` is an untrusted finder: it decides every structural question itself, writes Lean
stating the answers, and the kernel re-decides each one with the verified procedures above. This is the split
SAT solvers use with LRAT proofs. A wrong proposal fails the build — `tools/mutation_test.sh` demonstrates it
on a planted false claim.

## Performance

Kernel time with `decide +kernel` (never `native_decide`, which would add `Lean.ofReduceBool` to the trusted
base), on two cores:

| Network | Result | Time |
|---|---|---|
| All ten starter projects | full build from cold | ~3 s |
| 40 species, 48 edges | no negative circuit (balance) + positive witness | ~2 s |
| 40 species, bare cycle | exhaustive "no positive circuit" scan | ~37 s |
| 200 species, 240 edges, 7,707 circuits | no negative circuit + positive witness | ~32 s |

The balance certificate is the one that scales; the exhaustive scan is the fallback when the graph really
does contain a negative circuit and a *positive* one must be excluded. Rotation-canonical enumeration would
cut that by about a factor of n (issue #5b).

## Adding a network

Write `projects/<name>/network.json` in the existing shape, then from the repository root:

```sh
python3 tools/biocert.py check projects/<name>/network.json   # see what it would claim
python3 tools/biocert.py generate && (cd biocert && lake build)
python3 tools/report.py
```

Every edge marked `CONTESTED` or `MECHANISM UNKNOWN`, and every edge with `"sign": 0`, is automatically
certified under each attribution, so the output says whether the disagreement changes any conclusion.
