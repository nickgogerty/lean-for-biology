/-
  SKETCH ONLY — this file does not build.

  It imports `BioCert`, a library that does not exist yet. It is committed so the
  proposal can be argued with concretely: this is the shape the output should take.
  Wiring and provenance per edge are in network.json. Nothing here has been run.
-/

import BioCert.SignGraph
import BioCert.Certificates

namespace Proj

def clockCore : SignGraph := .ofEdges
  [ (.per_mRNA, .PER_cyt,  .pos)
  , (.PER_cyt,  .PER_nuc,  .pos)
  , (.PER_nuc,  .per_mRNA, .neg) ]

theorem oscillation_not_excluded : clockCore.HasNegativeCycle := by decide

/-- Run per variant, then tabulate. The comparison is the result. -/
def variants : List (String × SignGraph) :=
  [ ("goldbeter-style", clockCore), ("with explicit delay", sorry)
  , ("mammalian PER/CRY", sorry),   ("reduced two-node", sorry) ]

end Proj
