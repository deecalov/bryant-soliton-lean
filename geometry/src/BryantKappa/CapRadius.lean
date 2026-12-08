import BryantKappa.EuclideanDistance

/-! Nonflatness bounds controlled radii in the compact cap. -/
noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff ENNReal InnerProductSpace

namespace BryantVerification.Kappa
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Tensor0SBundle
open BryantVerification.UpstreamAdapter CartesianChart

set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

theorem cap_controlled_radius_bound {n : ℝ} (c : RadialSteadyRadiusData n)
    (g : SmoothRiemannianMetric (model 3) (Model 3)) (B : ℝ → ℝ)
    (ha : ∀ r, 0 < c.a r) (hg : coordinateMetric g = gCart c.A B)
    (hnorm : ∀ s, c.A s + s * B s = 1)
    (hn : 2 < n) (hbranch : deriv (deriv c.a) 0 < 0) :
    ∃ R : ℝ, 0 < R ∧ ∀ x : EuclideanModel 3, ‖x‖ ≤ 1 → ∀ rho : ℝ, 0 < rho →
      (∀ y ∈ metricBall (euclideanPullbackMetric g) x rho,
        rho ^ 4 * normSq0S (euclideanPullbackMetric g) y 4
          (metricRm04At (euclideanPullbackMetric g) y) ≤ 1) → rho ≤ R := by
  obtain ⟨y, hy⟩ := euclidean_positive_curvature_sample c g B ha hg hnorm hn hbranch
  let m := normSq0S (euclideanPullbackMetric g) y 4 (metricRm04At (euclideanPullbackMetric g) y)
  have hm : 0 < m := hy
  refine ⟨2 + ‖y‖ + 1 / m, by positivity, ?_⟩
  intro x hx rho hrho hcontrol
  by_cases hsmall : rho ≤ 2 + ‖y‖
  · linarith [one_div_pos.mpr hm]
  · have hlarge : 2 + ‖y‖ < rho := lt_of_not_ge hsmall
    have hdist : riemannianEDistOf (euclideanPullbackMetric g) x y < ENNReal.ofReal rho := by
      apply (euclideanPullbackMetric_edist_le c g B ha hg hnorm hn hbranch x y).trans_lt
      rw [edist_dist, ENNReal.ofReal_lt_ofReal_iff hrho, dist_eq_norm]
      have ht := norm_sub_le x y
      linarith
    have hc := hcontrol y hdist
    have hrone : 1 ≤ rho := by linarith [norm_nonneg y]
    have hr2 : rho ≤ rho ^ 2 := by nlinarith
    have hr4 : rho ^ 2 ≤ rho ^ 4 := by nlinarith [sq_nonneg (rho ^ 2 - 1)]
    have hp := mul_le_mul_of_nonneg_right (hr2.trans hr4) hm.le
    have hrm : rho * m ≤ 1 := hp.trans hc
    have hrdiv : rho ≤ 1 / m := (le_div_iff₀ hm).mpr hrm
    linarith [norm_nonneg y]

end BryantVerification.Kappa
