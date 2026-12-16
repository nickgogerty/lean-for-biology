/-
  SKETCH ONLY — this file does not build.

  It imports `BioCert`, a library that does not exist yet. It is committed so the
  proposal can be argued with concretely: this is the shape the output should take.
  Wiring and provenance per edge are in network.json. Nothing here has been run.
-/

import BioCert.SignGraph
import BioCert.Certificates

namespace Proj

def enzootic : ReactionNetwork := .ofCompartments
  [ .larvae_S, .larvae_I, .nymph_S, .nymph_I
  , .adult_S, .adult_I, .host_S, .host_I ]
  (transitions := tickLifeCycle ++ transmission)

/-- Total host population is exactly conserved. -/
theorem host_conserved :
    enzootic.Conserves (hostS + hostI) := by decide

/-- No compartment can go negative, for any positive parameters. -/
theorem positivity_invariant :
    enzootic.ForwardInvariant positiveOrthant := by
  sorry   -- needs the persistence results this project depends on

/-- R0 increases with the tick-host contact rate. -/
theorem R0_monotone_in_contact :
    Monotone (fun beta => enzootic.R0 beta) := by
  sorry

end Proj
