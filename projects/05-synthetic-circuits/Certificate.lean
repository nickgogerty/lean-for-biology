/-
  SKETCH ONLY — this file does not build.

  It imports `BioCert`, a library that does not exist yet. It is committed so the
  proposal can be argued with concretely: this is the shape the output should take.
  Wiring and provenance per edge are in network.json. Nothing here has been run.
-/

import BioCert.SignGraph
import BioCert.Certificates

namespace Proj

/-- Two genes repressing each other: (-1)x(-1) = +1. -/
def toggle : SignGraph := .ofEdges
  [ (.A, .B, .neg), (.B, .A, .neg) ]

/-- Three genes in a ring: (-1)^3 = -1. -/
def repressilator : SignGraph := .ofEdges
  [ (.A, .B, .neg), (.B, .C, .neg), (.C, .A, .neg) ]

theorem toggle_switches   : toggle.HasPositiveCycle        := by decide
theorem toggle_no_cycle   : ¬ toggle.HasNegativeCycle      := by decide
theorem repr_oscillates   : repressilator.HasNegativeCycle := by decide
theorem repr_no_switch    : ¬ repressilator.HasPositiveCycle := by decide
-- The two negative results are the point of this project.

end Proj
