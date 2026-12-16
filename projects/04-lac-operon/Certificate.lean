/-
  SKETCH ONLY — this file does not build.

  It imports `BioCert`, a library that does not exist yet. It is committed so the
  proposal can be argued with concretely: this is the shape the output should take.
  Wiring and provenance per edge are in network.json. Nothing here has been run.
-/

import BioCert.SignGraph
import BioCert.Certificates

namespace Proj

def lacOperon : SignGraph := .ofEdges
  [ (.lactose_ext, .lactose_int, .pos)
  , (.LacY,        .lactose_int, .pos)   -- the transport edge
  , (.lactose_int, .allolactose, .pos)
  , (.allolactose, .LacI_active, .neg)
  , (.LacI_active, .LacY,        .neg) ]

/-- The known answer: a positive cycle exists. -/
theorem switch_not_excluded : lacOperon.HasPositiveCycle := by decide

/-- And it is the transport edge that carries it. -/
theorem transport_is_load_bearing :
    ¬ (lacOperon.erase .LacY .lactose_int).HasPositiveCycle := by decide

end Proj
