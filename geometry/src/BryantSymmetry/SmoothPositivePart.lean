import Mathlib.Analysis.SpecialFunctions.SmoothTransition
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Analysis.Calculus.ContDiff.Deriv

/-! A smooth substitute of the positive part, and an elementary estimate of regularized norms.

`smoothPos` is the primitive of the smooth transition function: it is smooth, vanishes on the
nonpositive reals, is positive on the positive reals, its derivative lies in `[0, 1]`, and
`smoothPos t ≤ t` for `t ≥ 0`. It replaces the truncation `t ↦ max t 0` in the weak comparison
argument, where the test functions must be smooth. -/
noncomputable section
set_option autoImplicit false
open MeasureTheory Set
open scoped ContDiff Topology

namespace BryantVerification.SmoothTruncation

/-- The primitive of the smooth transition function. -/
def smoothPos (t : ℝ) : ℝ := ∫ τ in (0 : ℝ)..t, Real.smoothTransition τ

theorem smoothPos_hasDerivAt (t : ℝ) : HasDerivAt smoothPos (Real.smoothTransition t) t :=
  (Real.smoothTransition.continuous.integral_hasStrictDerivAt 0 t).hasDerivAt

theorem smoothPos_deriv : deriv smoothPos = Real.smoothTransition :=
  funext fun t => (smoothPos_hasDerivAt t).deriv

theorem smoothPos_contDiff : ContDiff ℝ ∞ smoothPos := by
  rw [contDiff_infty_iff_deriv]
  refine ⟨fun t => (smoothPos_hasDerivAt t).differentiableAt, ?_⟩
  rw [smoothPos_deriv]
  exact Real.smoothTransition.contDiff

theorem smoothPos_of_nonpos {t : ℝ} (ht : t ≤ 0) : smoothPos t = 0 := by
  have h : EqOn Real.smoothTransition (fun _ => (0 : ℝ)) (uIcc 0 t) := fun x hx => by
    rw [uIcc_of_ge ht] at hx
    exact Real.smoothTransition.zero_of_nonpos hx.2
  rw [smoothPos, intervalIntegral.integral_congr h]
  simp

theorem smoothPos_pos {t : ℝ} (ht : 0 < t) : 0 < smoothPos t :=
  intervalIntegral.intervalIntegral_pos_of_pos_on
    (Real.smoothTransition.continuous.intervalIntegrable 0 t)
    (fun _ hx => Real.smoothTransition.pos_of_pos hx.1) ht

theorem smoothPos_nonneg (t : ℝ) : 0 ≤ smoothPos t := by
  rcases le_or_gt t 0 with h | h
  · rw [smoothPos_of_nonpos h]
  · exact (smoothPos_pos h).le

theorem smoothPos_le {t : ℝ} (ht : 0 ≤ t) : smoothPos t ≤ t := by
  have h := intervalIntegral.integral_mono_on (μ := volume) ht
    (Real.smoothTransition.continuous.intervalIntegrable 0 t)
    ((continuous_const (y := (1 : ℝ))).intervalIntegrable 0 t)
    (fun x _ => Real.smoothTransition.le_one x)
  simpa [smoothPos] using h

/-- The smooth positive part is `1`-Lipschitz. -/
theorem smoothPos_sub_le (a b : ℝ) : |smoothPos a - smoothPos b| ≤ |a - b| := by
  have h := Convex.norm_image_sub_le_of_norm_deriv_le (f := smoothPos) (s := Set.univ) (C := 1)
    (fun x _ => (smoothPos_hasDerivAt x).differentiableAt)
    (fun x _ => by
      rw [smoothPos_deriv, Real.norm_eq_abs, abs_of_nonneg (Real.smoothTransition.nonneg x)]
      exact Real.smoothTransition.le_one x)
    convex_univ (mem_univ b) (mem_univ a)
  simpa [Real.norm_eq_abs] using h

/-- If the smooth positive part vanishes, the argument is nonpositive. -/
theorem nonpos_of_smoothPos_eq_zero {t : ℝ} (h : smoothPos t = 0) : t ≤ 0 := by
  by_contra hn
  exact (smoothPos_pos (lt_of_not_ge hn)).ne' h

/-- The regularized norms `√(N + ε²)` are `1`-Lipschitz in the vector: with `p` in the role of
the inner product, `p² ≤ N₁ N₂` is the Cauchy-Schwarz inequality and `N₁ + N₂ - 2p` is the
squared norm of the difference. -/
theorem sqrt_reg_sub_sq_le {N₁ N₂ p ε : ℝ} (h1 : 0 ≤ N₁) (h2 : 0 ≤ N₂)
    (hp : p ^ 2 ≤ N₁ * N₂) :
    (Real.sqrt (N₁ + ε ^ 2) - Real.sqrt (N₂ + ε ^ 2)) ^ 2 ≤ N₁ + N₂ - 2 * p := by
  have hA := Real.sq_sqrt (by positivity : 0 ≤ N₁ + ε ^ 2)
  have hB := Real.sq_sqrt (by positivity : 0 ≤ N₂ + ε ^ 2)
  have hA0 := Real.sqrt_nonneg (N₁ + ε ^ 2)
  have hB0 := Real.sqrt_nonneg (N₂ + ε ^ 2)
  have h2p : 2 * |p| ≤ N₁ + N₂ :=
    le_of_sq_le_sq (by nlinarith [sq_abs p, sq_nonneg (N₁ - N₂)]) (by positivity)
  have hsq : (Real.sqrt (N₁ + ε ^ 2) * Real.sqrt (N₂ + ε ^ 2)) ^ 2 =
      (N₁ + ε ^ 2) * (N₂ + ε ^ 2) := by rw [mul_pow, hA, hB]
  have hAB : |p| + ε ^ 2 ≤ Real.sqrt (N₁ + ε ^ 2) * Real.sqrt (N₂ + ε ^ 2) := by
    refine le_of_sq_le_sq ?_ (mul_nonneg hA0 hB0)
    rw [hsq]
    nlinarith [sq_abs p, abs_nonneg p, mul_le_mul_of_nonneg_left h2p (sq_nonneg ε)]
  nlinarith [le_abs_self p]

end BryantVerification.SmoothTruncation
