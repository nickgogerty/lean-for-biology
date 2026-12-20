/-
  BioCert.Vacuity — why a "may" claim is not a finding.

  On 20 December 2026 a Lean 4 "proof" of Claude Conjecture 01 (that some soil
  bacteria may read the codon GAA as a 23rd amino acid) circulated on X with
  "zero experiments, zero hidden axioms, zero sorrys". Its author said plainly it
  was commentary: a conjecture phrased with "may" is an existential over
  interpretations, and an existential over an unpinned interpretation space is
  proved by choosing the interpretation.

  This file reproduces the point in five lines, so the library can refuse it by
  design. BioCert certificates quantify *universally* over parameters, over a
  *pinned* structure. Possibility is recorded as `Modality.notExcluded` and
  never presented as a discovery.
-/
namespace BioCert.Vacuity

/-- A toy codon (only the one that matters) and a toy residue alphabet. -/
inductive Codon where | GAA | other
inductive Residue where | glu | novel23

/-- A genetic-code context. Convention 1: *context is a parameter*. -/
abbrev Table := Codon → Residue

/-- "Some organism may read GAA as a 23rd residue", stated with the table unpinned.
    Provable by choosing the table. It says nothing about any organism. -/
theorem may_claim_is_free : ∃ t : Table, t .GAA = .novel23 := ⟨fun _ => .novel23, rfl⟩

/-- The informative form pins the context and is refutable by one observation. -/
def standard : Table := fun | .GAA => .glu | .other => .glu

theorem pinned_claim_is_refutable : ¬ (standard .GAA = .novel23) := nofun

end BioCert.Vacuity
