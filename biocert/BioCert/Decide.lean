/-
  BioCert.Decide — a verified decision procedure for circuits of a given sign.

  `paths g k` enumerates every simple path with `k+1` vertices by extending
  backwards along predecessors. It is proved sound and complete, so a `false`
  answer is a proof that no circuit of that sign exists — for every parameter
  value at once, because the graph is all the procedure looks at.

  Termination of the search needs no pigeonhole lemma: the procedure also checks,
  by computation, that no simple path has `n+1` vertices, and every longer path
  would have such a suffix.
-/
import BioCert.SignGraph

namespace BioCert
namespace SignGraph

variable {n : Nat} (g : SignGraph n)

@[simp] theorem mem_finRange (v : Fin n) : v ∈ List.finRange n := List.mem_ofFn.2 ⟨v, rfl⟩

/-- All one-vertex extensions `u :: p` of a nonempty path `p` with `u → head p`, `u ∉ p`.
    Scans the edge list once, so a step costs O(edges + |p|), not O(n · edges). -/
def extend (p : List (Fin n)) : List (List (Fin n)) :=
  match p with
  | [] => []
  | v :: _ => g.edges.filterMap fun e =>
      if e.2.1.val == v.val && !(p.any fun x => x.val == e.1.val) then some (e.1 :: p) else none

/-- Every simple path with `k+1` vertices. -/
def paths : Nat → List (List (Fin n))
  | 0 => (List.finRange n).map fun v => [v]
  | k + 1 => (paths k).flatMap g.extend

/-- Boolean `Closes`. -/
def closesB (c : List (Fin n)) : Bool :=
  match c.head?, c.getLast? with
  | some h, some l => decide (g.Adj l h)
  | _, _ => false

/-- All simple paths with at most `n` vertices. -/
def allPaths : List (List (Fin n)) := (List.range n).flatMap g.paths

/-- Exhaustion: there is no simple path with `n+1` vertices (checked by computation). -/
def exhaustedB : Bool := (g.paths n).isEmpty

/-- First circuit of sign `s` found, if any. -/
def findCycle (s : Sign) : Option (List (Fin n)) :=
  g.allPaths.find? fun c => g.closesB c && g.cycleSign c == s

/-- Decision for `HasCycleOfSign` (specification; see `searchB` for the fast form). -/
def hasCycleOfSignB (s : Sign) : Bool :=
  g.exhaustedB && (g.allPaths.any fun c => g.closesB c && g.cycleSign c == s)

/-- Outcome of a layered scan. -/
inductive Scan where
  /-- A circuit of the requested sign was found. -/
  | found
  /-- None found, and no simple path is longer than the scan: the search was exhaustive. -/
  | none
  /-- Ran out of fuel before exhausting the paths (never happens with fuel `n`). -/
  | inconclusive
  deriving DecidableEq, Repr

/-- Does `c` close into a circuit of sign `s`? -/
def hit (s : Sign) (c : List (Fin n)) : Bool := g.closesB c && g.cycleSign c == s

/-- Scan layer by layer, keeping only the current layer. This is what certificates run. -/
def scan (s : Sign) : Nat → List (List (Fin n)) → Scan
  | 0, layer => if layer.isEmpty then .none else .inconclusive
  | k + 1, layer => if layer.any (g.hit s) then .found else scan s k (layer.flatMap g.extend)

/-! ### Correctness -/

theorem closesB_iff (c : List (Fin n)) : g.closesB c = true ↔ g.Closes c := by
  unfold closesB Closes
  cases hh : c.head? <;> cases hl : c.getLast? <;> simp

theorem adj_iff_mem (u v : Fin n) : g.Adj u v ↔ ∃ s, (u, v, s) ∈ g.edges := by
  unfold Adj edgeSign
  rw [Option.isSome_map, List.find?_isSome]
  constructor
  · rintro ⟨⟨a, b, s⟩, hm, hp⟩
    simp only [Bool.and_eq_true, beq_iff_eq] at hp
    obtain ⟨h1, h2⟩ := hp
    obtain rfl := Fin.ext h1
    obtain rfl := Fin.ext h2
    exact ⟨s, hm⟩
  · rintro ⟨s, hm⟩
    exact ⟨(u, v, s), hm, by simp⟩

theorem mem_extend {p q : List (Fin n)} :
    q ∈ g.extend p ↔ ∃ v t u, p = v :: t ∧ q = u :: p ∧ g.Adj u v ∧ u ∉ p := by
  cases p with
  | nil => simp [extend]
  | cons v t =>
    simp only [extend, List.mem_filterMap]
    constructor
    · rintro ⟨⟨a, b, s⟩, hm, h⟩
      split at h
      · rename_i hc
        simp only [Bool.and_eq_true, beq_iff_eq, Bool.not_eq_true', List.any_eq_false] at hc
        obtain ⟨hb, hnot⟩ := hc
        obtain rfl := Fin.ext hb
        cases h
        refine ⟨b, t, a, rfl, rfl, (g.adj_iff_mem a b).2 ⟨s, hm⟩, ?_⟩
        intro hmem
        exact hnot a hmem (by simp)
      · cases h
    · rintro ⟨v', t', u, hp, rfl, hadj, hnot⟩
      cases hp
      obtain ⟨s, hm⟩ := (g.adj_iff_mem u v).1 hadj
      refine ⟨(u, v, s), hm, ?_⟩
      have hn : (List.any (v :: t) fun x => x.val == u.val) = false := by
        rw [List.any_eq_false]
        intro x hx hxu
        apply hnot
        have : x = u := Fin.ext (by simpa using hxu)
        exact this ▸ hx
      simp [hn]

/-- Soundness of the enumeration. -/
theorem paths_sound : ∀ (k : Nat) (c : List (Fin n)), c ∈ g.paths k →
    g.IsPath c ∧ c.Nodup ∧ c.length = k + 1
  | 0, c, h => by
    simp only [paths, List.mem_map, mem_finRange, true_and] at h
    obtain ⟨v, rfl⟩ := h
    exact ⟨.single v, by simp, rfl⟩
  | k + 1, c, h => by
    simp only [paths, List.mem_flatMap] at h
    obtain ⟨p, hp, hc⟩ := h
    obtain ⟨hpath, hnd, hlen⟩ := paths_sound k p hp
    obtain ⟨v, t, u, rfl, rfl, hadj, hnot⟩ := (g.mem_extend).1 hc
    exact ⟨.cons hadj hpath, List.nodup_cons.2 ⟨hnot, hnd⟩, by simp [hlen]⟩

/-- Completeness of the enumeration. -/
theorem paths_complete : ∀ (k : Nat) (c : List (Fin n)),
    g.IsPath c → c.Nodup → c.length = k + 1 → c ∈ g.paths k
  | 0, c, hp, _, hl => by
    match c, hl with
    | [v], _ => simp [paths]
  | k + 1, c, hp, hnd, hl => by
    cases hp with
    | single v => simp at hl
    | @cons u v t hadj hrest =>
      have hnd' := List.nodup_cons.1 hnd
      have ih := paths_complete k (v :: t) hrest hnd'.2 (by simpa using hl)
      simp only [paths, List.mem_flatMap]
      exact ⟨v :: t, ih, (g.mem_extend).2 ⟨v, t, u, rfl, rfl, hadj, hnd'.1⟩⟩

theorem IsPath.drop {g : SignGraph n} : ∀ {c : List (Fin n)}, g.IsPath c →
    ∀ (k : Nat), k < c.length → g.IsPath (c.drop k)
  | _, .single v, k, hk => by
    have : k = 0 := by simpa using hk
    subst this; exact .single v
  | _, .cons hadj hrest, 0, _ => .cons hadj hrest
  | _, .cons _ hrest, k + 1, hk => by
    simp only [List.drop_succ_cons]
    exact IsPath.drop hrest k (by simpa using hk)

theorem IsPath.ne_nil {g : SignGraph n} {c : List (Fin n)} (h : g.IsPath c) : c ≠ [] := by
  cases h <;> simp

/-- With exhaustion, every simple path has at most `n` vertices. -/
theorem length_le_of_exhausted (hex : g.exhaustedB = true) {c : List (Fin n)}
    (hp : g.IsPath c) (hnd : c.Nodup) : c.length ≤ n := by
  refine Nat.le_of_not_lt fun hlt => ?_
  have hd : (c.drop (c.length - (n + 1))).length = n + 1 := by simp; omega
  have hmem := g.paths_complete n _ (hp.drop _ (by omega)) (hnd.sublist (List.drop_sublist _ _)) hd
  simp [exhaustedB, List.isEmpty_iff] at hex
  simp [hex] at hmem

/-- **Soundness.** A `true` answer is a circuit of sign `s`. -/
theorem hasCycleOfSign_of_B {s : Sign} (h : g.hasCycleOfSignB s = true) : g.HasCycleOfSign s := by
  simp only [hasCycleOfSignB, Bool.and_eq_true, List.any_eq_true, beq_iff_eq] at h
  obtain ⟨_, c, hc, hcl, hs⟩ := h
  simp only [allPaths, List.mem_flatMap, List.mem_range] at hc
  obtain ⟨k, _, hk⟩ := hc
  obtain ⟨hp, hnd, _⟩ := g.paths_sound k c hk
  exact ⟨c, ⟨hp, hnd, (g.closesB_iff c).1 hcl⟩, hs⟩

/-- **Completeness.** With exhaustion, a `false` answer rules out every circuit of sign `s`. -/
theorem not_hasCycleOfSign_of_B {s : Sign} (hex : g.exhaustedB = true)
    (h : g.hasCycleOfSignB s = false) : ¬ g.HasCycleOfSign s := by
  rintro ⟨c, ⟨hp, hnd, hcl⟩, hs⟩
  have hlen := g.length_le_of_exhausted hex hp hnd
  have hpos : 0 < c.length := List.length_pos_iff.2 hp.ne_nil
  have hmem : c ∈ g.allPaths := by
    simp only [allPaths, List.mem_flatMap, List.mem_range]
    exact ⟨c.length - 1, by omega, g.paths_complete _ c hp hnd (by omega)⟩
  simp only [hasCycleOfSignB, hex, Bool.true_and, List.any_eq_false, Bool.and_eq_true,
    beq_iff_eq, not_and] at h
  exact h c hmem ((g.closesB_iff c).2 hcl) hs

/-- The decision procedure is exact whenever exhaustion holds. -/
theorem hasCycleOfSign_iff_B {s : Sign} (hex : g.exhaustedB = true) :
    g.HasCycleOfSign s ↔ g.hasCycleOfSignB s = true := by
  constructor
  · intro h; cases hb : g.hasCycleOfSignB s
    · exact absurd h (g.not_hasCycleOfSign_of_B hex hb)
    · rfl
  · exact g.hasCycleOfSign_of_B

/-! ### The scan is sound and complete -/

theorem scan_found : ∀ (k j : Nat) (s : Sign), g.scan s k (g.paths j) = .found →
    ∃ i, i < k ∧ (g.paths (j + i)).any (g.hit s) = true
  | 0, j, s, h => by simp only [scan] at h; split at h <;> cases h
  | k + 1, j, s, h => by
    simp only [scan] at h
    split at h
    · rename_i hany
      exact ⟨0, by omega, by simpa using hany⟩
    · obtain ⟨i, hi, hh⟩ := scan_found k (j + 1) s h
      exact ⟨i + 1, by omega, by rw [show j + (i + 1) = j + 1 + i by omega]; exact hh⟩

theorem scan_none : ∀ (k j : Nat) (s : Sign), g.scan s k (g.paths j) = .none →
    (∀ i, i < k → (g.paths (j + i)).any (g.hit s) = false) ∧ (g.paths (j + k)).isEmpty = true
  | 0, j, s, h => by
    simp only [scan] at h
    split at h
    · rename_i hem
      exact ⟨fun i hi => absurd hi (Nat.not_lt_zero _), by simpa using hem⟩
    · cases h
  | k + 1, j, s, h => by
    simp only [scan] at h
    split at h
    · cases h
    · rename_i hany
      obtain ⟨h1, h2⟩ := scan_none k (j + 1) s h
      refine ⟨fun i hi => ?_, by rw [show j + (k + 1) = j + 1 + k by omega]; exact h2⟩
      cases i with
      | zero => simpa using hany
      | succ i => rw [show j + (i + 1) = j + 1 + i by omega]; exact h1 i (by omega)

/-- **Soundness of the scan.** -/
theorem hasCycleOfSign_of_scan {s : Sign} (h : g.scan s n (g.paths 0) = .found) :
    g.HasCycleOfSign s := by
  obtain ⟨i, _, hh⟩ := g.scan_found n 0 s h
  rw [List.any_eq_true] at hh
  obtain ⟨c, hc, hhit⟩ := hh
  simp only [hit, Bool.and_eq_true, beq_iff_eq] at hhit
  obtain ⟨hp, hnd, _⟩ := g.paths_sound _ c hc
  exact ⟨c, ⟨hp, hnd, (g.closesB_iff c).1 hhit.1⟩, hhit.2⟩

/-- **Completeness of the scan.** `none` rules out every circuit of sign `s`. -/
theorem not_hasCycleOfSign_of_scan {s : Sign} (h : g.scan s n (g.paths 0) = .none) :
    ¬ g.HasCycleOfSign s := by
  obtain ⟨h1, h2⟩ := g.scan_none n 0 s h
  have hex : g.exhaustedB = true := by simpa [exhaustedB] using h2
  apply g.not_hasCycleOfSign_of_B hex
  simp only [hasCycleOfSignB, hex, Bool.true_and, allPaths, List.any_flatMap, List.any_eq_false,
    List.mem_range]
  intro i hi
  have := h1 i hi
  simpa [hit] using this

end SignGraph
end BioCert