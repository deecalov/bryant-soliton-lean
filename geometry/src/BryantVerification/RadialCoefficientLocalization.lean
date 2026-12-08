import BryantVerification.CartesianCoefficients
import Mathlib.Analysis.Calculus.BumpFunction.FiniteDimension
import Mathlib.Analysis.Calculus.ContDiff.Deriv

/-! # Positive arclength coefficient germs have smooth global representatives

The cutoff is applied to B and A is reconstructed by A = 1 - s B. On the
cutoff support, A is a convex combination of the original positive A and 1.
Thus the global algebraic axis formulas can be used locally, with no extra
regularity or nonvanishing premise on the original coefficients at the tip.
-/

namespace BryantVerification

open Set Filter Metric CartesianChart
open scoped Topology ContDiff

theorem exists_positive_gauge_coefficient_germ
    {A B : ℝ → ℝ} {U : Set ℝ} (hU : IsOpen U) (hB : ContDiffOn ℝ ∞ B U)
    (hpos : ∀ s ∈ U, 0 < A s) (hnorm : ∀ s, A s + s * B s = 1)
    {p : ℝ} (hp : p ∈ U) :
    ∃ C D : ℝ → ℝ, ContDiff ℝ ∞ C ∧ ContDiff ℝ ∞ D ∧
      (∀ s, 0 < C s) ∧ (∀ s, C s + s * D s = 1) ∧
      C =ᶠ[𝓝 p] A ∧ D =ᶠ[𝓝 p] B := by
  obtain ⟨r, hr, hball⟩ := Metric.nhds_basis_closedBall.mem_iff.mp (hU.mem_nhds hp)
  let b : ContDiffBump p := ⟨r / 2, r, half_pos hr, half_lt_self hr⟩
  let D : ℝ → ℝ := fun s => b s * B s
  let C : ℝ → ℝ := fun s => 1 - s * D s
  have hD : ContDiff ℝ ∞ D := by
    apply contDiff_iff_contDiffAt.mpr
    intro s
    by_cases hs : s ∈ tsupport b
    · have hsU : s ∈ U := hball (by simpa only [b.tsupport_eq] using hs)
      exact b.contDiffAt.mul (hB.contDiffAt (hU.mem_nhds hsU))
    · apply (contDiffAt_const (c := (0 : ℝ))).congr_of_eventuallyEq
      filter_upwards [notMem_tsupport_iff_eventuallyEq.mp hs] with y hy
      change b y * B y = 0
      simp only [hy, Pi.zero_apply, zero_mul]
  have hC : ContDiff ℝ ∞ C := contDiff_const.sub (contDiff_id.mul hD)
  refine ⟨C, D, hC, hD, ?_, ?_, ?_, ?_⟩
  · intro s
    by_cases hs : s ∈ tsupport b
    · have hsU : s ∈ U := hball (by simpa only [b.tsupport_eq] using hs)
      have heA : A s = 1 - s * B s := by linarith [hnorm s]
      have he : C s = 1 - b s + b s * A s := by dsimp [C, D]; rw [heA]; ring
      rw [he]
      by_cases hb : b s = 0
      · simp only [hb, sub_zero, zero_mul, add_zero]; norm_num
      · have hbpos : 0 < b s := lt_of_le_of_ne b.nonneg (Ne.symm hb)
        have hmul := mul_pos hbpos (hpos s hsU)
        linarith [b.le_one (x := s)]
    · have hb : b s = 0 := (notMem_tsupport_iff_eventuallyEq.mp hs).eq_of_nhds
      simp only [C, D, hb, zero_mul, mul_zero, sub_zero]
      norm_num
  · intro s; dsimp only [C]; ring
  · filter_upwards [b.eventuallyEq_one] with s hs
    change 1 - s * (b s * B s) = A s
    rw [hs, Pi.one_apply, one_mul]
    linarith [hnorm s]
  · filter_upwards [b.eventuallyEq_one] with s hs
    change b s * B s = B s
    simp only [hs, Pi.one_apply, one_mul]

theorem coefficientData_of_smooth_positive_gauge {A B : ℝ → ℝ}
    (hA : ContDiff ℝ ∞ A) (hB : ContDiff ℝ ∞ B)
    (hpos : ∀ s, 0 < A s) (hnorm : ∀ s, A s + s * B s = 1) :
    CoefficientData A (deriv A) (deriv (deriv A)) B (deriv B) (deriv (deriv B)) := by
  have hA1 : ContDiff ℝ ∞ (deriv A) := (contDiff_infty_iff_deriv.mp hA).2
  have hB1 : ContDiff ℝ ∞ (deriv B) := (contDiff_infty_iff_deriv.mp hB).2
  exact ⟨fun s => (hA.differentiable (by simp) s).hasDerivAt,
    fun s => (hA1.differentiable (by simp) s).hasDerivAt,
    fun s => (hB.differentiable (by simp) s).hasDerivAt,
    fun s => (hB1.differentiable (by simp) s).hasDerivAt,
    (contDiff_infty_iff_deriv.mp hA1).2.continuous, fun s => (hpos s).ne', hnorm⟩

end BryantVerification
