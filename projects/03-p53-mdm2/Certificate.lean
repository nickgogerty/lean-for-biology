/-
  SKETCH ONLY — this file does not build.

  It imports `BioCert`, a library that does not exist yet. It is committed so the
  proposal can be argued with concretely: this is the shape the output should take.
  Wiring and provenance per edge are in network.json. Nothing here has been run.
-/

import BioCert.SignGraph
import BioCert.Certificates

namespace Proj

def p53Mdm2 : SignGraph := .ofEdges
  [ (.damage, .p53,        .pos)
  , (.p53,    .mdm2_mRNA,  .pos)
  , (.mdm2_mRNA, .Mdm2,    .pos)
  , (.Mdm2,   .p53,        .neg) ]

/-- A negative cycle exists, so oscillation is not excluded. -/
theorem oscillation_not_excluded : p53Mdm2.HasNegativeCycle := by decide

/-- Degradation breaks conservation of total p53: the invariant some
    variants assume does not follow from the stoichiometry. -/
theorem p53_not_conserved : ¬ p53Mdm2.Conserves totalP53 := by decide

end Proj
