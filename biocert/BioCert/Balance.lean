/-
  BioCert.Balance — certificates that cost O(edges) to check, at any network size.

  * `balancedB σ lvl` — a sign potential σ and a level function. If every edge goes
    up in level, or stays level with sign σ(u)·σ(v), then every circuit is positive:
    **no negative circuit**, so (by Thomas's second rule) no sustained oscillation.
    This is the decidable half of issue #1, without enumerating anything. The finder
    computes σ and lvl from strongly connected components; the kernel checks one
    inequality and one product per edge.
  * `witnessB c s` — a circuit of sign `s` given explicitly.
-/
import BioCert.Decide

namespace BioCert
namespace SignGraph

variable {n : Nat} (g : SignGraph n)

theorem mem_of_edgeSign {u v : Fin n} {s : Sign} (h : g.edgeSign u v = some s) :
    (u, v, s) ∈ g.edges := by
  unfold edgeSign at h
  cases hf : g.edges.find? (fun e => e.1.val == u.val && e.2.1.val == v.val) with
  | none => rw [hf] at h; cases h
  | some e =>
    rw [hf] at h
    simp only [Option.map_some, Option.some.injEq] at h
    have hp := List.find?_some hf
    have hm := List.mem_of_find?_eq_some hf
    simp only [Bool.and_eq_true, beq_iff_eq] at hp
    obtain ⟨a, b, c⟩ := e
    obtain rfl := Fin.ext hp.1
    obtain rfl := Fin.ext hp.2
    subst h
    exact hm

theorem exists_edgeSign_of_adj {u v : Fin n} (h : g.Adj u v) : ∃ s, g.edgeSign u v = some s := by
  unfold Adj at h
  cases hs : g.edgeSign u v with
  | none => rw [hs] at h; cases h
  | some s => exact ⟨s, rfl⟩

/-- The balance check: one inequality and one sign product per edge. -/
def balancedB (σ : Fin n → Sign) (lvl : Fin n → Nat) : Bool :=
  g.edges.all fun e => decide (lvl e.1 ≤ lvl e.2.1) &&
    (decide (lvl e.1 < lvl e.2.1) || e.2.2 == σ e.1 * σ e.2.1)

variable {g}

theorem edge_ok {σ : Fin n → Sign} {lvl : Fin n → Nat} (hb : g.balancedB σ lvl = true)
    {u v : Fin n} {s : Sign} (hm : (u, v, s) ∈ g.edges) :
    lvl u ≤ lvl v ∧ (lvl u < lvl v ∨ s = σ u * σ v) := by
  unfold balancedB at hb
  rw [List.all_eq_true] at hb
  have := hb _ hm
  simp only [Bool.and_eq_true, decide_eq_true_eq, Bool.or_eq_true, beq_iff_eq] at this
  exact this

theorem sign_telescope (a b c : Sign) : a * b * (b * c) = a * c := by
  cases a <;> cases b <;> cases c <;> rfl

theorem path_balanced {σ : Fin n → Sign} {lvl : Fin n → Nat} (hb : g.balancedB σ lvl = true) :
    ∀ {c : List (Fin n)}, g.IsPath c → ∀ h l, c.head? = some h → c.getLast? = some l →
      lvl h ≤ lvl l ∧ (lvl h = lvl l → g.pathSign c = σ h * σ l)
  | _, .single v, h, l, hh, hl => by
    simp at hh hl; subst hh; subst hl
    exact ⟨Nat.le_refl _, fun _ => by simp [pathSign]⟩
  | _, @IsPath.cons _ _ u v t hadj hrest, h, l, hh, hl => by
    simp only [List.head?_cons, Option.some.injEq] at hh
    subst hh
    rw [List.getLast?_cons_cons] at hl
    obtain ⟨ihle, iheq⟩ := path_balanced hb hrest v l (by simp) hl
    obtain ⟨s, hs⟩ := g.exists_edgeSign_of_adj hadj
    obtain ⟨hle, hor⟩ := edge_ok hb (g.mem_of_edgeSign hs)
    refine ⟨Nat.le_trans hle ihle, fun heq => ?_⟩
    have hv : lvl u = lvl v := by omega
    have hs' : s = σ u * σ v := hor.elim (fun hlt => absurd hlt (by omega)) id
    simp only [pathSign, hs, Option.getD_some, iheq (by omega), hs']
    exact sign_telescope _ _ _

/-- **Balance certificate.** Every circuit is positive. -/
theorem cycleSign_pos_of_balanced {σ : Fin n → Sign} {lvl : Fin n → Nat}
    (hb : g.balancedB σ lvl = true) {c : List (Fin n)} (hc : g.IsSimpleCycle c) :
    g.cycleSign c = .pos := by
  obtain ⟨h, l, hh, hl, hadj⟩ := hc.closes
  obtain ⟨hle, heq⟩ := path_balanced hb hc.path h l hh hl
  obtain ⟨s, hs⟩ := g.exists_edgeSign_of_adj hadj
  obtain ⟨hle', hor⟩ := edge_ok hb (g.mem_of_edgeSign hs)
  have he : lvl h = lvl l := by omega
  have hs' : s = σ l * σ h := hor.elim (fun hlt => absurd hlt (by omega)) id
  unfold cycleSign closingSign
  rw [hh, hl, heq he]
  simp only [hs, Option.getD_some, hs']
  cases σ h <;> cases σ l <;> rfl

theorem no_negative_of_balanced {σ : Fin n → Sign} {lvl : Fin n → Nat}
    (hb : g.balancedB σ lvl = true) : ¬ g.HasNegativeCycle := by
  rintro ⟨c, hc, hs⟩
  rw [cycleSign_pos_of_balanced hb hc] at hs
  cases hs

variable (g)

/-- Boolean path check. -/
def isPathB : List (Fin n) → Bool
  | [] => false
  | [_] => true
  | u :: v :: t => decide (g.Adj u v) && isPathB (v :: t)

theorem isPath_of_B : ∀ {c : List (Fin n)}, g.isPathB c = true → g.IsPath c
  | [], h => by simp [isPathB] at h
  | [v], _ => .single v
  | u :: v :: t, h => by
    simp only [isPathB, Bool.and_eq_true, decide_eq_true_eq] at h
    exact .cons h.1 (isPath_of_B h.2)

/-- Vertex indices as `Fin n`, dropping any that are out of range (a dropped index makes the
    witness check fail, never succeed wrongly). Lets generated files list witnesses as numbers. -/
def finList (l : List Nat) : List (Fin n) := l.filterMap fun i => if h : i < n then some ⟨i, h⟩ else none

/-- A circuit given explicitly. -/
def witnessB (c : List (Fin n)) (s : Sign) : Bool :=
  g.isPathB c && decide c.Nodup && g.closesB c && g.cycleSign c == s

theorem hasCycleOfSign_of_witness {c : List (Fin n)} {s : Sign} (h : g.witnessB c s = true) :
    g.HasCycleOfSign s := by
  simp only [witnessB, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq] at h
  exact ⟨c, ⟨g.isPath_of_B h.1.1.1, h.1.1.2, (g.closesB_iff c).1 h.1.2⟩, h.2⟩

end SignGraph
end BioCert
