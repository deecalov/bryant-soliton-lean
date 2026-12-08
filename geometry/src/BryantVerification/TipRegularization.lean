import BryantVerification.Geometry

/-!
# Algebraic regularization at the Bryant tip

Near `ξ = 0` write

* `h = 1 + ξ u`,
* `hξ = u + ξ v`,
* `hξξ = 2 v + ξ w`.

The apparently singular family residual then has an exact factor `ξ²`.  The
remaining polynomial is defined at the tip and yields the compatibility
condition for the linear and quadratic Taylor coefficients.
-/

namespace BryantVerification

/-- Desingularized value coordinate. -/
def tipH (ξ u : ℝ) : ℝ := 1 + ξ * u

/-- Desingularized first-derivative coordinate. -/
def tipHXi (ξ u v : ℝ) : ℝ := u + ξ * v

/-- Desingularized second-derivative coordinate. -/
def tipHXiXi (ξ v w : ℝ) : ℝ := 2 * v + ξ * w

/-- Polynomial residual after removing the common `ξ²` factor. -/
def regularizedTipResidual (n ξ u v w : ℝ) : ℝ :=
  2 * ξ * (1 + ξ * u) * w + (n + 2) * v + 2 * ξ * u * v -
    (n - 1) * u ^ 2 - ξ ^ 2 * v ^ 2

/-- Exact factorization of the original residual in regular tip coordinates. -/
theorem familyResidual_tip_factorization (n ξ u v w : ℝ) :
    familyResidual n ξ (tipH ξ u) (tipHXi ξ u v) (tipHXiXi ξ v w) =
      ξ ^ 2 * regularizedTipResidual n ξ u v w := by
  unfold familyResidual tipH tipHXi tipHXiXi regularizedTipResidual
  ring

/-- Unlike the solved acceleration, the regularized residual is smooth at the
tip in all four local variables. -/
theorem regularizedTipResidual_contDiff (n : ℝ) (k : WithTop ℕ∞) :
    ContDiff ℝ k
      (fun x : ℝ × ℝ × ℝ × ℝ =>
        regularizedTipResidual n x.1 x.2.1 x.2.2.1 x.2.2.2) := by
  unfold regularizedTipResidual
  fun_prop

/-- Evaluation at the tip removes the higher regular coordinates. -/
theorem regularizedTipResidual_at_zero (n u v w : ℝ) :
    regularizedTipResidual n 0 u v w = (n + 2) * v - (n - 1) * u ^ 2 := by
  unfold regularizedTipResidual
  ring

/-- The forced quadratic Taylor coefficient for a prescribed tip slope. -/
noncomputable def tipQuadraticCoefficient (n a : ℝ) : ℝ :=
  ((n - 1) * a ^ 2) / (n + 2)

/-- Equivalently, the forced second derivative `hξξ(0) = 2 b`. -/
noncomputable def tipSecondDerivative (n a : ℝ) : ℝ :=
  2 * tipQuadraticCoefficient n a

/-- The regularized equation at `ξ = 0` is exactly the Taylor compatibility
condition `b = (n-1)a²/(n+2)`. -/
theorem tipCompatibility_iff {n a b w : ℝ} (hn : n ≠ -2) :
    regularizedTipResidual n 0 a b w = 0 ↔
      b = tipQuadraticCoefficient n a := by
  have hden : n + 2 ≠ 0 := by
    intro h
    apply hn
    linarith
  rw [regularizedTipResidual_at_zero]
  constructor
  · intro h
    unfold tipQuadraticCoefficient
    apply (eq_div_iff hden).2
    nlinarith
  · intro h
    unfold tipQuadraticCoefficient at h
    have hmul := (eq_div_iff hden).1 h
    nlinarith

/-- In the geometric range `n ≥ 3` the exceptional denominator cannot occur. -/
theorem tipCompatibility_iff_of_ge_three
    {n a b w : ℝ} (hn : 3 ≤ n) :
    regularizedTipResidual n 0 a b w = 0 ↔
      b = tipQuadraticCoefficient n a := by
  exact tipCompatibility_iff (by linarith)

/-- For every admissible dimension and prescribed slope there is exactly one
quadratic coefficient satisfying the tip equation. -/
theorem tipCompatibility_existsUnique {n a w : ℝ} (hn : n ≠ -2) :
    ∃! b, regularizedTipResidual n 0 a b w = 0 := by
  refine ⟨tipQuadraticCoefficient n a, (tipCompatibility_iff hn).2 rfl, ?_⟩
  intro b hb
  exact (tipCompatibility_iff hn).1 hb

/-- The normalized tip slope therefore has a unique compatible quadratic
coefficient in every dimension except the irrelevant singular value `n=-2`. -/
theorem normalizedTipSlope_compatible {n : ℝ} (hn : n ≠ -2) :
    regularizedTipResidual n 0 (normalizedTipSlope n)
      (tipQuadraticCoefficient n (normalizedTipSlope n)) 0 = 0 := by
  exact (tipCompatibility_iff hn).2 rfl

/-- Quadratic Taylor polynomial with slope `a` and coefficient `b`. -/
def tipTaylor2 (a b ξ : ℝ) : ℝ := 1 + a * ξ + b * ξ ^ 2

/-- Its value and first two derivatives are represented exactly by the regular
tip coordinates `u=a+bξ`, `v=b`, `w=0`. -/
theorem tipTaylor2_coordinates (a b ξ : ℝ) :
    tipH ξ (a + b * ξ) = tipTaylor2 a b ξ ∧
    tipHXi ξ (a + b * ξ) b = a + 2 * b * ξ ∧
    tipHXiXi ξ b 0 = 2 * b := by
  constructor
  · unfold tipH tipTaylor2
    ring
  constructor
  · unfold tipHXi
    ring
  · unfold tipHXiXi
    ring

/-- Once the compatibility equation holds, the residual of the quadratic
Taylor jet vanishes to at least third order, with an explicit remainder. -/
theorem familyResidual_tipTaylor2_of_compatible
    {n a b : ℝ} (hcompat : (n + 2) * b = (n - 1) * a ^ 2) (ξ : ℝ) :
    familyResidual n ξ (tipTaylor2 a b ξ) (a + 2 * b * ξ) (2 * b) =
      -(n - 2) * ξ ^ 3 * (2 * a * b + b ^ 2 * ξ) := by
  rw [← (tipTaylor2_coordinates a b ξ).1,
    ← (tipTaylor2_coordinates a b ξ).2.1,
    ← (tipTaylor2_coordinates a b ξ).2.2,
    familyResidual_tip_factorization]
  unfold regularizedTipResidual
  linear_combination ξ ^ 2 * hcompat

/-- In dimension three the normalized slope is `-1/6` and the compatible
quadratic coefficient is exactly `1/90`. -/
theorem tipQuadraticCoefficient_at_three :
    tipQuadraticCoefficient 3 (normalizedTipSlope 3) = (1 / 90 : ℝ) := by
  norm_num [tipQuadraticCoefficient, normalizedTipSlope]

theorem tipSecondDerivative_at_three :
    tipSecondDerivative 3 (normalizedTipSlope 3) = (1 / 45 : ℝ) := by
  norm_num [tipSecondDerivative, tipQuadraticCoefficient, normalizedTipSlope]

/-- Exact compatibility coefficients at all integer dimensions used by the
continuous certificate. -/
theorem tipQuadraticCoefficient_integer_dimensions :
    tipQuadraticCoefficient 3 (normalizedTipSlope 3) = (1 / 90 : ℝ) ∧
    tipQuadraticCoefficient 4 (normalizedTipSlope 4) = (1 / 18 : ℝ) ∧
    tipQuadraticCoefficient 5 (normalizedTipSlope 5) = (81 / 700 : ℝ) ∧
    tipQuadraticCoefficient 6 (normalizedTipSlope 6) = (8 / 45 : ℝ) := by
  norm_num [tipQuadraticCoefficient, normalizedTipSlope]

end BryantVerification
