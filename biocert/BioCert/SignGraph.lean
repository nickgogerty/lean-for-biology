/-
  BioCert.SignGraph — signed interaction graphs and their simple cycles.

  TRUSTED DEFINITIONS. Everything a certificate means is fixed in this file:
  `edgeSign`, `Adj`, `IsPath`, `IsSimpleCycle`, `cycleSign`, `HasCycleOfSign`.
  Reviewers should read these definitions; the rest of the library is proofs
  about them and is checked by the kernel.
-/
import BioCert.Sign

namespace BioCert

/-- A signed interaction graph on `n` species, as an edge list `(source, target, sign)`.
    Well-formedness (at most one edge per ordered pair) is `SignGraph.WellFormed`. -/
structure SignGraph (n : Nat) where
  edges : List (Fin n × Fin n × Sign)
  deriving Repr

namespace SignGraph

variable {n : Nat} (g : SignGraph n)

/-- At most one signed edge per ordered pair of species. A pair that is both activating and
    inhibiting must be split into explicit intermediate species before certification. -/
def WellFormed : Prop := (g.edges.map fun e => (e.1, e.2.1)).Nodup

instance : Decidable g.WellFormed := inferInstanceAs (Decidable (List.Nodup _))

/-- The sign of the edge `u → v`, if present. -/
def edgeSign (u v : Fin n) : Option Sign :=
  (g.edges.find? fun e => e.1.val == u.val && e.2.1.val == v.val).map (·.2.2)

/-- `u → v` is an edge. -/
def Adj (u v : Fin n) : Prop := (g.edgeSign u v).isSome = true

instance (u v : Fin n) : Decidable (g.Adj u v) := inferInstanceAs (Decidable (_ = true))

/-- A walk along edges, listed source-first. A single vertex is a path of length zero. -/
inductive IsPath : List (Fin n) → Prop
  | single (v : Fin n) : IsPath [v]
  | cons {u v : Fin n} {t : List (Fin n)} : g.Adj u v → IsPath (v :: t) → IsPath (u :: v :: t)

/-- Product of the edge signs along consecutive pairs. -/
def pathSign : List (Fin n) → Sign
  | u :: v :: t => (g.edgeSign u v).getD .pos * pathSign (v :: t)
  | _ => .pos

/-- The closing edge goes from the last vertex back to the first. -/
def Closes (c : List (Fin n)) : Prop :=
  ∃ h l, c.head? = some h ∧ c.getLast? = some l ∧ g.Adj l h

/-- Sign of the closing edge (`pos` if absent; only ever read when `Closes` holds). -/
def closingSign (c : List (Fin n)) : Sign :=
  match c.head?, c.getLast? with
  | some h, some l => (g.edgeSign l h).getD .pos
  | _, _ => .pos

/-- Sign of the cycle `c₀ → c₁ → … → c_k → c₀`. -/
def cycleSign (c : List (Fin n)) : Sign := g.pathSign c * g.closingSign c

/-- A simple cycle (a *circuit* in Thomas's terminology): a closed path visiting no vertex twice.
    Each circuit is represented once per rotation; that does not affect existence statements. -/
structure IsSimpleCycle (c : List (Fin n)) : Prop where
  path : g.IsPath c
  nodup : c.Nodup
  closes : g.Closes c

/-- The graph has a simple cycle of sign `s`. -/
def HasCycleOfSign (s : Sign) : Prop := ∃ c, g.IsSimpleCycle c ∧ g.cycleSign c = s

/-- Has a positive circuit (Thomas: necessary for multistationarity). -/
abbrev HasPositiveCycle : Prop := g.HasCycleOfSign .pos
/-- Has a negative circuit (Thomas: necessary for sustained oscillation). -/
abbrev HasNegativeCycle : Prop := g.HasCycleOfSign .neg
/-- Has any circuit at all. -/
def HasCycle : Prop := ∃ c, g.IsSimpleCycle c

/-- Remove the edge `u → v`. -/
def eraseEdge (u v : Fin n) : SignGraph n :=
  ⟨g.edges.filter fun e => !(e.1.val == u.val && e.2.1.val == v.val)⟩

/-- Replace the sign of `u → v` (adds the edge if absent). -/
def setEdge (u v : Fin n) (s : Sign) : SignGraph n :=
  ⟨(u, v, s) :: (g.eraseEdge u v).edges⟩

/-- The edge `u → v` is *load-bearing* for sign `s`: circuits of sign `s` exist,
    and every one of them uses `u → v`. Removing the edge removes the capacity. -/
def LoadBearing (s : Sign) (u v : Fin n) : Prop :=
  g.HasCycleOfSign s ∧ ¬ (g.eraseEdge u v).HasCycleOfSign s

end SignGraph
end BioCert
