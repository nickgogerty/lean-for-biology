/-
  SKETCH ONLY — this file does not build.

  It imports `BioCert`, a library that does not exist yet. It is committed so the
  proposal can be argued with concretely: this is the shape the output should take.
  Wiring and provenance per edge are in network.json. Nothing here has been run.
-/

import BioCert.SignGraph
import BioCert.Certificates

namespace Proj

def nfkb : SignGraph := .ofEdges
  [ (.NFkB_nuc, .ikb_mRNA, .pos)
  , (.ikb_mRNA, .IkB,      .pos)
  , (.IkB,      .NFkB_nuc, .neg)
  , (.NFkB_cyt, .NFkB_nuc, .pos)
  , (.NFkB_nuc, .NFkB_cyt, .neg) ]

theorem oscillation_not_excluded : nfkb.HasNegativeCycle := by decide

/-- The claim to check: total NF-kB conserved in AMOUNTS, across compartments
    of different volume. Stated in concentrations it is false. -/
theorem total_nfkb_conserved :
    nfkb.ConservesAmount (volNuc * nfkbNuc + volCyt * nfkbCyt) := by decide

end Proj
