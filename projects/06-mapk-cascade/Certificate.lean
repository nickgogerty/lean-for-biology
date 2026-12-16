/-
  SKETCH ONLY — this file does not build.

  It imports `BioCert`, a library that does not exist yet. It is committed so the
  proposal can be argued with concretely: this is the shape the output should take.
  Wiring and provenance per edge are in network.json. Nothing here has been run.
-/

import BioCert.SignGraph
import BioCert.Certificates

namespace Proj

def cascade : SignGraph := .ofEdges
  [ (.Raf, .MEK, .pos), (.MEK, .ERK, .pos) ]

def cascadeWithFeedback : SignGraph :=
  cascade.insert .ERK .Raf .pos    -- sign is contested; compute both

theorem no_switch_without_feedback :
    ¬ cascade.HasPositiveCycle := by decide

theorem switch_with_positive_feedback :
    cascadeWithFeedback.HasPositiveCycle := by decide
-- Conclusion to report: the bistability claim rests entirely on an edge
-- whose sign the literature does not agree on.

end Proj
