import BryantKappa.RadialMetric
import BryantKappa.WarpingBounds

/-! Actual metric bounds needed for the volume comparison. -/
noncomputable section
open Set
open scoped Manifold ContDiff InnerProductSpace

namespace BryantVerification.Kappa

open DifferentialGeometry
open BryantVerification.UpstreamAdapter
open CartesianChart

set_option backward.isDefEq.respectTransparency false

attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {N : ℕ} {n : ℝ} (c : RadialSteadyRadiusData n)
  (g : SmoothRiemannianMetric (model N) (Model N)) (B : ℝ → ℝ)
  (ha : ∀ r, 0 < c.a r) (hg : coordinateMetric g = gCart c.A B)
  (hnorm : ∀ s, c.A s + s * B s = 1)
  (hn : 2 < n) (hbranch : deriv (deriv c.a) 0 < 0)

include ha hg hnorm hn hbranch

omit hg in
theorem longitudinal_nonnegative {x : EuclideanModel N} (hx : x ≠ 0) :
    0 ≤ B (‖x‖ ^ 2) := by
  have hA := warping_coefficient_le_one c ha hn hbranch (norm_pos_iff.mpr hx)
  have heq := hnorm (‖x‖ ^ 2)
  simp only [RadialSteadyRadiusData.A, squaredRadiusCoefficient,
    Real.sqrt_sq (norm_nonneg x)] at heq
  have hprod : 0 ≤ ‖x‖ ^ 2 * B (‖x‖ ^ 2) := by linarith
  exact nonneg_of_mul_nonneg_right hprod (sq_pos_of_pos (norm_pos_iff.mpr hx))

theorem euclideanPullbackMetric_quad_le (x v : EuclideanModel N) :
    (euclideanPullbackMetric g).inner x v v ≤ ‖v‖ ^ 2 := by
  rw [euclideanPullbackMetric_cartesian g c.A B hg]
  simp only [RadialSteadyRadiusData.A, squaredRadiusCoefficient,
    Real.sqrt_sq (norm_nonneg x), real_inner_self_eq_norm_sq]
  by_cases hx : x = 0
  · subst x
    simp [c.tip]
  · have hB := longitudinal_nonnegative c B ha hnorm hn hbranch hx
    have hCS : ⟪x, v⟫_ℝ ^ 2 ≤ ‖x‖ ^ 2 * ‖v‖ ^ 2 := by
      simpa only [real_inner_self_eq_norm_sq, pow_two] using real_inner_mul_inner_self_le x v
    have heq := hnorm (‖x‖ ^ 2)
    simp only [RadialSteadyRadiusData.A, squaredRadiusCoefficient,
      Real.sqrt_sq (norm_nonneg x)] at heq
    have hmul := mul_le_mul_of_nonneg_left hCS hB
    nlinarith

theorem euclideanPullbackMetric_quad_lower_coefficient (x v : EuclideanModel N) :
    c.a ‖x‖ * ‖v‖ ^ 2 ≤ (euclideanPullbackMetric g).inner x v v := by
  rw [euclideanPullbackMetric_cartesian g c.A B hg]
  simp only [RadialSteadyRadiusData.A, squaredRadiusCoefficient,
    Real.sqrt_sq (norm_nonneg x), real_inner_self_eq_norm_sq]
  by_cases hx : x = 0
  · subst x
    simp
  · have hB := longitudinal_nonnegative c B ha hnorm hn hbranch hx
    nlinarith [mul_nonneg hB (sq_nonneg ⟪x, v⟫_ℝ)]

theorem euclideanPullbackMetric_uniform_lower_on_ball
    {L : ℝ} (hL : 0 ≤ L) :
    ∃ m : ℝ, 0 < m ∧ ∀ x : EuclideanModel N, ‖x‖ ≤ L → ∀ v : EuclideanModel N,
      m * ‖v‖ ^ 2 ≤ (euclideanPullbackMetric g).inner x v v := by
  obtain ⟨r, hr, hmin⟩ := isCompact_Icc.exists_isMinOn (nonempty_Icc.mpr hL)
    c.smooth.continuous.continuousOn
  refine ⟨c.a r, ha r, fun x hx v => ?_⟩
  have hcoef : c.a r ≤ c.a ‖x‖ := hmin ⟨norm_nonneg x, hx⟩
  exact (mul_le_mul_of_nonneg_right hcoef (sq_nonneg _)).trans
    (euclideanPullbackMetric_quad_lower_coefficient c g B ha hg hnorm hn hbranch x v)

end BryantVerification.Kappa
