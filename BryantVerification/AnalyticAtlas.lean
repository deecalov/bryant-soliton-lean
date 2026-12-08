import Mathlib
import BryantVerification.PartitionOfUnity

/-!
# Analytic layer for the finite spline atlas

This module checks the calculus facts that do not depend on the external MPFI
run: smoothness and monotonicity of the quintic transition, and continuity and
differentiation of finite weighted atlas sums.
-/

namespace BryantVerification

open scoped BigOperators

/-- The quintic transition polynomial is smooth to every finite order. -/
theorem smoothstep_contDiff (n : WithTop ℕ∞) : ContDiff ℝ n smoothstep := by
  unfold smoothstep
  fun_prop

/-- Its first displayed derivative is itself smooth to every finite order. -/
theorem smoothstepD1_contDiff (n : WithTop ℕ∞) : ContDiff ℝ n smoothstepD1 := by
  unfold smoothstepD1
  fun_prop

/-- Algebraic factorization exposing the sign of the first derivative. -/
theorem smoothstepD1_factor (x : ℝ) :
    smoothstepD1 x = 30 * x ^ 2 * (1 - x) ^ 2 := by
  unfold smoothstepD1
  ring

theorem smoothstepD1_nonneg (x : ℝ) : 0 ≤ smoothstepD1 x := by
  rw [smoothstepD1_factor]
  positivity

/-- The transition is globally monotone. -/
theorem smoothstep_monotone : Monotone smoothstep := by
  apply monotone_of_deriv_nonneg
  · exact fun x => (hasDerivAt_smoothstep x).differentiableAt
  · intro x
    rw [(hasDerivAt_smoothstep x).deriv]
    exact smoothstepD1_nonneg x

/-- On its transition interval the quintic weight is a genuine convex weight. -/
theorem smoothstep_unitInterval {x : ℝ} (hx : x ∈ Set.Icc (0 : ℝ) 1) :
    0 ≤ smoothstep x ∧ smoothstep x ≤ 1 := by
  constructor
  · simpa [smoothstep_endpoint_values.1] using smoothstep_monotone hx.1
  · simpa [smoothstep_endpoint_values.2] using smoothstep_monotone hx.2

/-- A finite, point-dependent weighted atlas combination. -/
def weightedAtlas {ι : Type*} (s : Finset ι)
    (w value : ι → ℝ → ℝ) (x : ℝ) : ℝ :=
  ∑ i ∈ s, w i x * value i x

/-- Finite spline/POU evaluation preserves continuity. -/
theorem weightedAtlas_continuous {ι : Type*} (s : Finset ι)
    (w value : ι → ℝ → ℝ)
    (hw : ∀ i ∈ s, Continuous (w i))
    (hv : ∀ i ∈ s, Continuous (value i)) :
    Continuous (weightedAtlas s w value) := by
  unfold weightedAtlas
  exact continuous_finsetSum s fun i hi => (hw i hi).mul (hv i hi)

/-- Mathlib's product and finite-sum rules compute the derivative of the atlas. -/
theorem weightedAtlas_hasDerivAt {ι : Type*} (s : Finset ι)
    (w value w' value' : ι → ℝ → ℝ) (x : ℝ)
    (hw : ∀ i ∈ s, HasDerivAt (w i) (w' i x) x)
    (hv : ∀ i ∈ s, HasDerivAt (value i) (value' i x) x) :
    HasDerivAt (weightedAtlas s w value)
      (∑ i ∈ s, (w' i x * value i x + w i x * value' i x)) x := by
  unfold weightedAtlas
  exact HasDerivAt.fun_sum fun i hi => (hw i hi).mul (hv i hi)

/-- Pointwise nonnegative POU weights preserve pointwise bounds for spline data. -/
theorem weightedAtlas_bounds {ι : Type*} [DecidableEq ι]
    (s : Finset ι) (w value : ι → ℝ → ℝ) (x lower upper : ℝ)
    (hw : ∀ i ∈ s, 0 ≤ w i x)
    (hsum : ∑ i ∈ s, w i x = 1)
    (hlower : ∀ i ∈ s, lower ≤ value i x)
    (hupper : ∀ i ∈ s, value i x ≤ upper) :
    lower ≤ weightedAtlas s w value x ∧
      weightedAtlas s w value x ≤ upper := by
  simpa [weightedAtlas] using
    partitionOfUnityBounds s (fun i => w i x) (fun i => value i x)
      hw hsum hlower hupper

end BryantVerification
