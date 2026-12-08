import BryantKappa.TangentialBound

/-! One strict slope gap suffices outside a fixed compact cap. -/
noncomputable section
open Set
open scoped Manifold ContDiff

namespace BryantVerification.Kappa
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Tensor0SBundle
open BryantVerification.UpstreamAdapter CartesianChart

set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {n : ℝ} (c : RadialSteadyRadiusData n)

def orbitGap : ℝ := 1 - deriv (warping c) 1 ^ 2

theorem orbitGap_bounds (ha : ∀ r, 0 < c.a r) (hn : 2 < n)
    (hbranch : deriv (deriv c.a) 0 < 0) : 0 < orbitGap c ∧ orbitGap c ≤ 1 := by
  have h := (warping_concave_slope c ha hn hbranch (by norm_num : (0 : ℝ) < 1)).2
  dsimp [orbitGap]
  constructor <;> nlinarith [sq_nonneg (deriv (warping c) 1)]

theorem controlled_orbit_radius
    (g : SmoothRiemannianMetric (model 3) (Model 3)) (B : ℝ → ℝ)
    (ha : ∀ r, 0 < c.a r) (hg : coordinateMetric g = gCart c.A B)
    (hnorm : ∀ s, c.A s + s * B s = 1)
    (hn : 2 < n) (hbranch : deriv (deriv c.a) 0 < 0)
    {x : EuclideanModel 3} (hx : 1 ≤ ‖x‖) {rho : ℝ}
    (hcontrol : rho ^ 4 * normSq0S (euclideanPullbackMetric g) x 4
      (metricRm04At (euclideanPullbackMetric g) x) ≤ 1) :
    orbitGap c * rho ≤ warping c ‖x‖ := by
  have hxpos : 0 < ‖x‖ := by linarith
  let K := Real.sqrt (normSq0S (euclideanPullbackMetric g) x 4
    (metricRm04At (euclideanPullbackMetric g) x))
  have hKsq : K ^ 2 = normSq0S (euclideanPullbackMetric g) x 4
      (metricRm04At (euclideanPullbackMetric g) x) := Real.sq_sqrt (normSq0S_nonneg ..)
  have hsmall : rho ^ 2 * K ≤ 1 := by
    have hs : (rho ^ 2 * K) ^ 2 ≤ 1 := by
      calc
        _ = rho ^ 4 * K ^ 2 := by ring
        _ ≤ 1 := by rw [hKsq]; exact hcontrol
    nlinarith [sq_nonneg (rho ^ 2 * K - 1)]
  have hd := warping_deriv_antitone c ha hn hbranch (by norm_num : (0 : ℝ) ≤ 1)
    hxpos.le hx
  have hdpos := (warping_concave_slope c ha hn hbranch hxpos).2.1
  have hgap : orbitGap c ≤ 1 - deriv (warping c) ‖x‖ ^ 2 := by
    dsimp [orbitGap]
    nlinarith
  have ht := hgap.trans (tangential_curvature_norm_bound c g B ha hg hnorm
    (norm_pos_iff.mp hxpos))
  have hm := mul_le_mul_of_nonneg_left ht (sq_nonneg rho)
  have hm' := mul_le_mul_of_nonneg_right hsmall (sq_nonneg (warping c ‖x‖))
  have hsq : orbitGap c * rho ^ 2 ≤ warping c ‖x‖ ^ 2 := by nlinarith only [hm, hm']
  have hdelta := orbitGap_bounds c ha hn hbranch
  have hdsq : orbitGap c ^ 2 ≤ orbitGap c := by nlinarith [hdelta.1, hdelta.2]
  have hsq' := mul_le_mul_of_nonneg_right hdsq (sq_nonneg rho)
  have hp := (warping_positive c ha hxpos).le
  nlinarith [sq_nonneg (orbitGap c * rho - warping c ‖x‖)]

end BryantVerification.Kappa
