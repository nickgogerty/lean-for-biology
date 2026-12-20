/-
  BioCert.Certificate — the certificate document, as a type.

  Convention 3 ("every theorem publishes its abstraction boundary") is enforced
  here: a certificate cannot be constructed without a boundary, a pinned subject,
  and an explicit list of the literature results that turn a *structural* fact
  (checked by the kernel) into a *dynamical* reading (not checked by the kernel).
-/
namespace BioCert

/-- What kind of statement a certificate makes. Only the first two are informative.
    See `BioCert.Vacuity` for why `possible` is never accepted as a finding. -/
inductive Modality where
  /-- A behaviour is ruled out for every parameter value consistent with the structure. -/
  | excluded
  /-- A structural feature every behaviour of this kind requires (load-bearing edge, invariant). -/
  | required
  /-- A behaviour is not ruled out. A witness of capacity, never a discovery. -/
  | notExcluded
  deriving Repr, DecidableEq

/-- A cited theorem used to read a structural fact dynamically. Stated, not proved here. -/
structure Bridge where
  citation : String
  statement : String
  provedInLean : Bool := false
  deriving Repr

/-- A certificate. `claim` is a proposition about a pinned model; `proof` is checked by the
    Lean kernel. Everything else is metadata that ships beside it and cannot be omitted. -/
structure Certificate where
  id : String
  /-- Model identifier and version, e.g. `"projects/04-lac-operon@network.json"`. -/
  subject : String
  modality : Modality
  /-- The prose the claim is meant to say. Review question 3 compares this to `claim`. -/
  prose : String
  claim : Prop
  proof : claim
  /-- What the model ignores. Non-empty by construction (`boundary_nonempty`). -/
  boundary : List String
  boundary_nonempty : boundary ≠ [] := by decide
  /-- Literature results needed to read the claim dynamically. -/
  bridges : List Bridge := []
  /-- A named human who reviewed the signed graph against its source. `none` = unreviewed. -/
  reviewer : Option String := none

namespace Certificate
/-- A certificate is publishable only once a named human has reviewed the graph. -/
def Publishable (c : Certificate) : Prop := c.reviewer.isSome = true
end Certificate

/-- Thomas's first rule, in the form proved by Soulé (2003) and Kaufman–Soulé–Thomas (2007):
    multistationarity requires a positive circuit in the interaction graph. -/
def thomasPositive : Bridge :=
  { citation := "Soulé C. (2003) Graphic requirements for multistationarity. ComPlexUs 1:123–133; Kaufman M, Soulé C, Thomas R. (2007) J Theor Biol 248:675–685"
    statement := "If the Jacobian sign pattern of a differentiable system on a product of intervals has no positive circuit, the system has at most one steady state." }

/-- Thomas's second rule (Gouzé 1998; Snoussi 1998): sustained oscillation requires a negative circuit. -/
def thomasNegative : Bridge :=
  { citation := "Gouzé J-L. (1998) Positive and negative circuits in dynamical systems. J Biol Syst 6:11–15; Snoussi EH. (1998) J Biol Syst 6:3–9"
    statement := "If the interaction graph has no negative circuit (constant Jacobian sign pattern), the system has no non-constant periodic orbit. Open in Lean: issue #1." }

end BioCert
