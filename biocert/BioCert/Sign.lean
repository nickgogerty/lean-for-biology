/-
  BioCert.Sign — the two-element sign group {+, −}.
-/
namespace BioCert

/-- The sign of an interaction: activation (`pos`) or inhibition (`neg`). -/
inductive Sign where
  | pos
  | neg
  deriving DecidableEq, Repr, Inhabited

namespace Sign

/-- Multiplication in the sign group: the sign of a path is the product of its edge signs. -/
def mul : Sign → Sign → Sign
  | pos, s => s
  | neg, pos => neg
  | neg, neg => pos

instance : Mul Sign := ⟨mul⟩

/-- Flip a sign. -/
def flip : Sign → Sign
  | pos => neg
  | neg => pos

@[simp] theorem pos_mul (s : Sign) : pos * s = s := by cases s <;> rfl
@[simp] theorem mul_pos (s : Sign) : s * pos = s := by cases s <;> rfl
@[simp] theorem neg_mul_neg : neg * neg = pos := rfl
theorem mul_comm (a b : Sign) : a * b = b * a := by cases a <;> cases b <;> rfl
theorem mul_assoc (a b c : Sign) : a * b * c = a * (b * c) := by
  cases a <;> cases b <;> cases c <;> rfl
@[simp] theorem mul_self (a : Sign) : a * a = pos := by cases a <;> rfl

end Sign
end BioCert
