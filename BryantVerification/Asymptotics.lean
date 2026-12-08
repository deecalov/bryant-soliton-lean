import Mathlib

/-!
# Formal algebra behind the recovered tail coefficients

For the three-dimensional regular tail equation, if
`H(z) = 1 + 2z + a₃ z² + a₄ z³ + …`, the first two nontrivial
compatibility coefficients are `20 - 2a₃` and `20a₃ + 28 - 3a₄`.
-/

namespace BryantVerification

/-- First regular-tail compatibility coefficient. -/
def tailCompatibility1 (a₃ : ℝ) : ℝ := 20 - 2 * a₃

/-- Second regular-tail compatibility coefficient. -/
def tailCompatibility2 (a₃ a₄ : ℝ) : ℝ := 20 * a₃ + 28 - 3 * a₄

theorem compatibility_recovers_a3 {a₃ : ℝ}
    (h : tailCompatibility1 a₃ = 0) : a₃ = 10 := by
  unfold tailCompatibility1 at h
  linarith

theorem compatibility_recovers_a4 {a₃ a₄ : ℝ}
    (h₁ : tailCompatibility1 a₃ = 0)
    (h₂ : tailCompatibility2 a₃ a₄ = 0) : a₄ = 76 := by
  have ha₃ : a₃ = 10 := compatibility_recovers_a3 h₁
  unfold tailCompatibility2 at h₂
  rw [ha₃] at h₂
  linarith

theorem compatibility_pair_unique {a₃ a₄ : ℝ} :
    tailCompatibility1 a₃ = 0 ∧ tailCompatibility2 a₃ a₄ = 0 ↔
      a₃ = 10 ∧ a₄ = 76 := by
  constructor
  · rintro ⟨h₁, h₂⟩
    exact ⟨compatibility_recovers_a3 h₁, compatibility_recovers_a4 h₁ h₂⟩
  · rintro ⟨rfl, rfl⟩
    norm_num [tailCompatibility1, tailCompatibility2]

end BryantVerification
