import BryantVerification.GeometricSolitonAutomatic

/-! # Regular solitons on the Bryant branch, with arbitrary scale

The fixed numerical tip slope is replaced by its scale-invariant negative
sign.  This excludes the flat branch.  The global chart and arclength gauge
remain input data; the four former extra R5 conditions are not inputs.
-/

namespace BryantVerification

open CartesianChart

structure UnscaledGeometricSoliton (N : ℕ) where
  A : ℝ → ℝ
  A1 : ℝ → ℝ
  A2 : ℝ → ℝ
  B : ℝ → ℝ
  B1 : ℝ → ℝ
  B2 : ℝ → ℝ
  Fp : ℝ → ℝ
  F1 : ℝ → ℝ
  F2 : ℝ → ℝ
  dimension : 3 ≤ N
  coefficients : CoefficientData A A1 A2 B B1 B2
  A_zero : A 0 = 1
  A_pos : ∀ s, 0 < A s
  potential : ∀ s, HasDerivAt Fp (F1 s) s
  potential_derivative : ∀ s, HasDerivAt F1 (F2 s) s
  soliton : ∀ (x : Fin N → ℝ) (i j : Fin N),
    ricci (gCart A B) (ginvCart A B) x i j +
      hess (gCart A B) (ginvCart A B) (fun y => Fp (sq y)) x i j = 0
  tip_negative : A1 0 < 0

namespace UnscaledGeometricSoliton

variable {N : ℕ}

/-- Forget the numerical scale of a normalized competitor. -/
def ofNormalized (c : RegularGeometricSoliton N) : UnscaledGeometricSoliton N where
  A := c.A
  A1 := c.A1
  A2 := c.A2
  B := c.B
  B1 := c.B1
  B2 := c.B2
  Fp := c.Fp
  F1 := c.F1
  F2 := c.F2
  dimension := c.dimension
  coefficients := c.coefficients
  A_zero := c.A_zero
  A_pos := c.A_pos
  potential := c.potential
  potential_derivative := c.potential_derivative
  soliton := c.soliton
  tip_negative := by
    have hdim := c.dimension
    have hn : 2 < (N : ℝ) := by exact_mod_cast (by omega : 2 < N)
    have h := normalizedTipSlope_neg hn
    rw [← c.scale] at h
    linarith

end UnscaledGeometricSoliton
end BryantVerification
