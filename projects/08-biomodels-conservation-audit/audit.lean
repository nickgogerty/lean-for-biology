/-
  SKETCH ONLY — this file does not build.

  It imports `BioCert`, a library that does not exist yet. Committed so the
  method in README.md can be argued with concretely. Nothing here has been run.
-/
import BioCert.Stoichiometry
import BioCert.Certificates.Conservation

namespace Audit

/-- The invariants implied by a stoichiometric matrix: the left null space,
    over exact rationals so there is nothing to round. Decidable. -/
def impliedInvariants (N : StoichiometricMatrix) : List Invariant :=
  N.leftNullSpaceBasis

/-- An entry is consistent when every invariant it asserts is implied by its
    own stoichiometry. The converse is not required: unremarked conservation
    laws are harmless. -/
def consistent (e : BioModelsEntry) : Prop :=
  ∀ inv ∈ e.assertedInvariants, inv ∈ impliedInvariants e.stoichiometry

instance (e : BioModelsEntry) : Decidable (consistent e) := by
  unfold consistent; infer_instance

/-- One certificate per entry, carrying the pinned version and the boundary. -/
def auditEntry (e : BioModelsEntry) : Certificate :=
  { subject    := e.accession ++ "@" ++ e.version
  , statement  := if consistent e then .allAssertedInvariantsHold
                                   else .assertedInvariantNotImplied (firstMismatch e)
  , boundary   := boundary
  , provenance := .machineGenerated (reviewer := none) }   -- reviewer REQUIRED before publication

def boundary : AbstractionBoundary :=
  { ignores := [ "the biology the model represents"
               , "deviations between the entry and its own paper"
               , "whether an invariant ought to hold biologically"
               , "floating-point simulation behaviour" ]
  , claimsAbout := .depositedModelOnly }

end Audit
