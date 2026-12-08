import Mathlib

/-!
# Algebraic geometry and asymptotic identities for the Bryant family
-/

namespace BryantVerification

/-- The dimension-scaled Bryant ODE residual in the variable `ξ`. -/
def familyResidual (n ξ h hξ hξξ : ℝ) : ℝ :=
  2 * ξ ^ 2 * h * hξξ -
    ((n - 2) * h * (h - 1) + ξ * hξ * (ξ * hξ - (n - 2)))

/-- The regular tail residual after `z = 1/ξ` and `h = z H`. -/
def tailResidual (n z H Hz Hzz : ℝ) : ℝ :=
  2 * z ^ 2 * H * Hzz + 6 * z * H * Hz +
    (5 - n) * H ^ 2 - (n - 2) * Hz - z ^ 2 * Hz ^ 2

/-- Substituting the flat tail `H ≡ 1` leaves exactly `5 - n`. -/
theorem tailResidual_flat (n z : ℝ) :
    tailResidual n z 1 0 0 = 5 - n := by
  norm_num [tailResidual]

/-- The exact flat algebraic tail is critical precisely in dimension five. -/
theorem flatTail_critical_iff (n z : ℝ) :
    tailResidual n z 1 0 0 = 0 ↔ n = 5 := by
  rw [tailResidual_flat]
  constructor <;> intro h <;> linarith

/-- The first algebraic tail coefficient in scaled variables. -/
noncomputable def firstTailCoefficient (n : ℝ) : ℝ := (5 - n) / (n - 2)

theorem firstTailCoefficient_at_three : firstTailCoefficient 3 = 2 := by
  norm_num [firstTailCoefficient]

theorem firstTailCoefficient_at_five : firstTailCoefficient 5 = 0 := by
  norm_num [firstTailCoefficient]

/-- The normalized tip slope in the common tail-scaled coordinate. -/
noncomputable def normalizedTipSlope (n : ℝ) : ℝ := -((n - 2) ^ 2) / (n * (n - 1))

theorem normalizedTipSlope_at_three : normalizedTipSlope 3 = -(1 / 6 : ℝ) := by
  norm_num [normalizedTipSlope]

/-- Radial sectional curvature in the regularized variable. -/
def radialCurvature (hρ : ℝ) : ℝ := -hρ

/-- Orbital sectional curvature away from the tip. -/
noncomputable def orbitalCurvature (ρ h : ℝ) : ℝ := (1 - h) / ρ

theorem radialCurvature_positive {hρ : ℝ} (hhρ : hρ < 0) :
    0 < radialCurvature hρ := by
  simpa [radialCurvature] using neg_pos.mpr hhρ

theorem orbitalCurvature_positive {ρ h : ℝ}
    (hρ : 0 < ρ) (hh : h < 1) :
    0 < orbitalCurvature ρ h := by
  exact div_pos (sub_pos.mpr hh) hρ

end BryantVerification
