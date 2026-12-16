/-
  SKETCH ONLY — this file does not build.

  It imports `BioCert`, a library that does not exist yet. It is committed so the
  proposal can be argued with concretely: this is the shape the output should take.
  Wiring and provenance per edge are in network.json. Nothing here has been run.
-/

import BioCert.SignGraph
import BioCert.Certificates

namespace Proj

def rbE2F : SignGraph := .ofEdges
  [ (.E2F,  .E2F,  .pos)   -- loop 1: autoactivation
  , (.Rb,   .E2F,  .neg)   -- loop 2 with the two edges below
  , (.E2F,  .CycE, .pos)
  , (.CycE, .Rb,   .neg) ]

theorem switch_not_excluded : rbE2F.HasPositiveCycle := by decide

/-- Is the autoactivation loop alone sufficient? If yes, a single knockout
    tests the irreversibility claim. -/
theorem autoactivation_alone :
    (rbE2F.restrictTo [.E2F]).HasPositiveCycle := by decide

theorem antagonism_alone :
    (rbE2F.erase .E2F .E2F).HasPositiveCycle := by decide

end Proj
