/-
  BioCert.Conservation — exact conservation laws of a reaction network.

  A stoichiometric matrix `N` (species × reactions, integer entries) conserves the
  weighted total `y · x` exactly when `yᵀ N = 0`. That condition is checked over ℤ
  by computation, and it is the same condition over every field, so nothing is
  rounded and no rate law is consulted: the law holds for every kinetics, every
  parameter value, and every flux vector.
-/
namespace BioCert

/-- Sum of `f` over a list (a fold, so the kernel can evaluate it). -/
def sumL {α : Type} (l : List α) (f : α → Int) : Int := l.foldr (fun a acc => f a + acc) 0

@[simp] theorem sumL_nil {α} (f : α → Int) : sumL [] f = 0 := rfl
@[simp] theorem sumL_cons {α} (a : α) (l : List α) (f : α → Int) :
    sumL (a :: l) f = f a + sumL l f := rfl

theorem sumL_add {α} (l : List α) (f g : α → Int) :
    sumL l (fun a => f a + g a) = sumL l f + sumL l g := by
  induction l with
  | nil => rfl
  | cons a l ih => simp only [sumL_cons, ih]; omega

theorem sumL_mul_left {α} (l : List α) (c : Int) (f : α → Int) :
    sumL l (fun a => c * f a) = c * sumL l f := by
  induction l with
  | nil => simp
  | cons a l ih => simp only [sumL_cons, ih, Int.mul_add]

theorem sumL_zero {α} (l : List α) : sumL l (fun _ => (0 : Int)) = 0 := by
  induction l with
  | nil => rfl
  | cons a l ih => simp [ih]

theorem sumL_congr {α} (l : List α) {f g : α → Int} (h : ∀ a ∈ l, f a = g a) :
    sumL l f = sumL l g := by
  induction l with
  | nil => rfl
  | cons a l ih =>
    simp only [sumL_cons]
    rw [h a (by simp), ih (fun b hb => h b (by simp [hb]))]

theorem sumL_comm {α β} (l : List α) (m : List β) (f : α → β → Int) :
    sumL l (fun a => sumL m (fun b => f a b)) = sumL m (fun b => sumL l (fun a => f a b)) := by
  induction l with
  | nil => simp [sumL_zero]
  | cons a l ih => simp only [sumL_cons, ih, sumL_add]

/-- Weighted total `y · x`. -/
def dot {m : Nat} (y x : Fin m → Int) : Int := sumL (List.finRange m) fun i => y i * x i

/-- A reaction network's stoichiometry: `col j i` is the net change of species `i`
    when reaction `j` fires once. -/
structure Stoich (m r : Nat) where
  col : Fin r → Fin m → Int

namespace Stoich
variable {m r : Nat} (N : Stoich m r)


/-- Net rate of change of every species for reaction fluxes `v`: `N v`. -/
def rate (v : Fin r → Int) : Fin m → Int := fun i => sumL (List.finRange r) fun j => v j * N.col j i

/-- `y` is a conservation law: `y · x` is constant along every trajectory, whatever the fluxes. -/
def Conserves (y : Fin m → Int) : Prop := ∀ v : Fin r → Int, dot y (N.rate v) = 0

/-- The exact, field-independent condition `yᵀ N = 0`, one reaction at a time. -/
def LeftNull (y : Fin m → Int) : Prop := ∀ j, dot y (N.col j) = 0

/-- Computable check of `yᵀ N = 0`. -/
def leftNullB (y : Fin m → Int) : Bool := (List.finRange r).all fun j => dot y (N.col j) == 0

theorem leftNull_of_B {y : Fin m → Int} (h : N.leftNullB y = true) : N.LeftNull y := by
  intro j
  simp only [leftNullB, List.all_eq_true, beq_iff_eq] at h
  exact h j (List.mem_ofFn.2 ⟨j, rfl⟩)

/-- **The conservation theorem.** `yᵀ N = 0` implies `y · x` is conserved for every flux vector. -/
theorem conserves_of_leftNull {y : Fin m → Int} (h : N.LeftNull y) : N.Conserves y := by
  intro v
  unfold dot rate
  have : sumL (List.finRange m) (fun i => y i * sumL (List.finRange r) fun j => v j * N.col j i)
      = sumL (List.finRange r) (fun j => v j * sumL (List.finRange m) fun i => y i * N.col j i) := by
    rw [sumL_congr _ (g := fun i => sumL (List.finRange r) fun j => y i * (v j * N.col j i))
      (fun i _ => (sumL_mul_left _ _ _).symm)]
    rw [sumL_comm]
    apply sumL_congr
    intro j _
    rw [← sumL_mul_left]
    apply sumL_congr
    intro i _
    rw [Int.mul_left_comm]
  rw [this]
  rw [sumL_congr _ (g := fun _ => 0) (fun j _ => by
    have := h j; unfold dot at this; rw [this, Int.mul_zero])]
  exact sumL_zero _

theorem conserves_of_B {y : Fin m → Int} (h : N.leftNullB y = true) : N.Conserves y :=
  N.conserves_of_leftNull (N.leftNull_of_B h)

/-- A conservation law the model *asserts* is *implied* when its own stoichiometry keeps it.
    "Asserted but not implied" is the audit's deliverable (project 08). -/
def Implied (y : Fin m → Int) : Prop := N.LeftNull y

end Stoich
end BioCert
