import BryantVerification.RadialEvenSquareExtension
import BryantVerification.CartesianCoefficients
import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.Analysis.SpecialFunctions.ExpDeriv

/-! # Positive regular coefficient representatives with the arclength gauge -/

namespace BryantVerification

open Set Filter CartesianChart
open scoped Topology ContDiff

set_option backward.isDefEq.respectTransparency false

noncomputable def positiveSquareCoefficient (a : ℝ → ℝ) (s : ℝ) : ℝ :=
  Real.exp (squareRadiusExtension 3 (fun r => Real.log (a r)) s)

noncomputable def regularLongitudinalCoefficient (A : ℝ → ℝ) (s : ℝ) : ℝ :=
  -dslope A 0 s

theorem positiveSquareCoefficient_pos (a : ℝ → ℝ) (s : ℝ) :
    0 < positiveSquareCoefficient a s := Real.exp_pos _

theorem positiveSquareCoefficient_contDiff {a : ℝ → ℝ} (ha : ContDiff ℝ ∞ a)
    (hpos : ∀ r, 0 < a r) : ContDiff ℝ 3 (positiveSquareCoefficient a) :=
  (squareRadiusExtension_contDiff 3 (ha.log (fun r => (hpos r).ne'))).exp

theorem positiveSquareCoefficient_eq {a : ℝ → ℝ} (ha : ContDiff ℝ ∞ a)
    (heven : ∀ r, a (-r) = a r) (hpos : ∀ r, 0 < a r) {s : ℝ} (hs : 0 ≤ s) :
    positiveSquareCoefficient a s = a (Real.sqrt s) := by
  unfold positiveSquareCoefficient
  rw [squareRadiusExtension_eq 3 (ha.log (fun r => (hpos r).ne'))
    (fun r => congrArg Real.log (heven r)) hs, Real.exp_log (hpos _)]

theorem positiveSquareCoefficient_zero {a : ℝ → ℝ} (ha0 : a 0 = 1) :
    positiveSquareCoefficient a 0 = 1 := by
  simp only [positiveSquareCoefficient, squareRadiusExtension_zero, ha0, Real.log_one, Real.exp_zero]

theorem regularLongitudinalCoefficient_contDiff {A : ℝ → ℝ} (hA : ContDiff ℝ 3 A) :
    ContDiff ℝ 2 (regularLongitudinalCoefficient A) :=
  (contDiff_dslope_zero_nat 2 hA).neg

theorem regularLongitudinalCoefficient_gauge {A : ℝ → ℝ} (hA0 : A 0 = 1) (s : ℝ) :
    A s + s * regularLongitudinalCoefficient A s = 1 := by
  have h := sub_smul_dslope A 0 s
  simp only [sub_zero, smul_eq_mul, hA0] at h
  unfold regularLongitudinalCoefficient
  linarith

theorem regularLongitudinalCoefficient_eq {A : ℝ → ℝ} (hA0 : A 0 = 1)
    {s : ℝ} (hs : s ≠ 0) : regularLongitudinalCoefficient A s = (1 - A s) / s := by
  apply (eq_div_iff hs).mpr
  linarith [regularLongitudinalCoefficient_gauge hA0 s]

theorem regularLongitudinalCoefficient_zero (A : ℝ → ℝ) :
    regularLongitudinalCoefficient A 0 = -deriv A 0 := by
  simp only [regularLongitudinalCoefficient, dslope_same]

theorem coefficientData_of_regular_positive_gauge {A : ℝ → ℝ}
    (hA : ContDiff ℝ 3 A) (hpos : ∀ s, 0 < A s) (hA0 : A 0 = 1) :
    CoefficientData A (deriv A) (deriv (deriv A)) (regularLongitudinalCoefficient A)
      (deriv (regularLongitudinalCoefficient A))
      (deriv (deriv (regularLongitudinalCoefficient A))) := by
  have hA1 : ContDiff ℝ 2 (deriv A) := hA.deriv'
  have hA2 : ContDiff ℝ 1 (deriv (deriv A)) := hA1.deriv'
  have hB := regularLongitudinalCoefficient_contDiff hA
  have hB1 : ContDiff ℝ 1 (deriv (regularLongitudinalCoefficient A)) := hB.deriv'
  exact ⟨fun s => (hA.differentiable (by norm_num) s).hasDerivAt,
    fun s => (hA1.differentiable (by norm_num) s).hasDerivAt,
    fun s => (hB.differentiable (by norm_num) s).hasDerivAt,
    fun s => (hB1.differentiable (by norm_num) s).hasDerivAt,
    hA2.continuous, fun s => (hpos s).ne', regularLongitudinalCoefficient_gauge hA0⟩

theorem even_sqrt_square {a : ℝ → ℝ} (heven : ∀ r, a (-r) = a r) (r : ℝ) :
    a (Real.sqrt (r * r)) = a r := by
  rw [Real.sqrt_mul_self_eq_abs]
  by_cases hr : 0 ≤ r
  · rw [abs_of_nonneg hr]
  · rw [abs_of_neg (lt_of_not_ge hr), heven]

theorem second_deriv_square_tip {A : ℝ → ℝ} (hA : ContDiff ℝ 2 A) :
    deriv (deriv (fun r : ℝ => A (r * r))) 0 = 2 * deriv A 0 := by
  have hA1 : ContDiff ℝ 1 (deriv A) := hA.deriv'
  have heq : deriv (fun r : ℝ => A (r * r)) = fun r => 2 * r * deriv A (r * r) := by
    funext r
    have hsq := (hasDerivAt_id r).mul (hasDerivAt_id r)
    have hd := (hA.differentiable (by norm_num) (r * r)).hasDerivAt.comp
      (h := fun t : ℝ => t * t) r hsq
    exact (hd.congr_deriv (by simp only [id_eq]; ring)).deriv
  rw [heq]
  have hd := (((hasDerivAt_id (0 : ℝ)).const_mul 2).mul
    ((hA1.differentiable (by norm_num) ((0 : ℝ) * 0)).hasDerivAt.comp (h := fun r : ℝ => r * r) 0
      ((hasDerivAt_id (0 : ℝ)).mul (hasDerivAt_id (0 : ℝ)))))
  convert! hd.deriv using 1
  dsimp only [Function.comp_def, Pi.mul_apply, id_eq]
  ring

theorem positiveSquareCoefficient_tip_jet {a : ℝ → ℝ} (ha : ContDiff ℝ ∞ a)
    (heven : ∀ r, a (-r) = a r) (hpos : ∀ r, 0 < a r) :
    2 * deriv (positiveSquareCoefficient a) 0 = deriv (deriv a) 0 := by
  have heq : (fun r => positiveSquareCoefficient a (r * r)) = a := by
    funext r
    rw [positiveSquareCoefficient_eq ha heven hpos (mul_self_nonneg r), even_sqrt_square heven]
  have h := second_deriv_square_tip
    ((positiveSquareCoefficient_contDiff ha hpos).of_le (show (2 : ℕ∞ω) ≤ 3 by norm_num))
  rw [heq] at h
  exact h.symm

end BryantVerification
