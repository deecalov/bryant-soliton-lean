import BryantKappa.Static
import BryantKappa.QuadraticBounds

/-! The derived radial metric is bounded above by the Euclidean distance. -/
noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff InnerProductSpace ENNReal

namespace BryantVerification.Kappa
open DifferentialGeometry DifferentialGeometry.Geometry
open BryantVerification.UpstreamAdapter CartesianChart

set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {N : ℕ} {n : ℝ} (c : RadialSteadyRadiusData n)
  (g : SmoothRiemannianMetric (model N) (Model N)) (B : ℝ → ℝ)
  (ha : ∀ r, 0 < c.a r) (hg : coordinateMetric g = gCart c.A B)
  (hnorm : ∀ s, c.A s + s * B s = 1)
  (hn : 2 < n) (hbranch : deriv (deriv c.a) 0 < 0)

include ha hg hnorm hn hbranch

theorem euclideanPullbackMetric_edist_le (x y : EuclideanModel N) :
    riemannianEDistOf (euclideanPullbackMetric g) x y ≤ edist x y := by
  have hinner (w : EuclideanModel N) : ⟪w, w⟫_ℝ = ‖w‖ ^ 2 := real_inner_self_eq_norm_sq w
  have h := edistOf_mono (euclideanPullbackMetric g)
    (standardEuclideanMetric (EuclideanModel N))
    (fun z v => by
      change (euclideanPullbackMetric g).inner z v v ≤ @inner ℝ (EuclideanModel N) _ v v
      exact (euclideanPullbackMetric_quad_le c g B ha hg hnorm hn hbranch z v).trans_eq
        (hinner v).symm) x y
  exact h.trans_eq (riemannianEDistOf_standardEuclideanMetric x y)

theorem euclidean_ball_subset_metricBall (x : EuclideanModel N) {rho : ℝ} (hrho : 0 < rho) :
    Metric.ball x rho ⊆ metricBall (euclideanPullbackMetric g) x rho := by
  intro y hy
  apply (euclideanPullbackMetric_edist_le c g B ha hg hnorm hn hbranch x y).trans_lt
  rw [edist_dist, ENNReal.ofReal_lt_ofReal_iff hrho]
  simpa only [Metric.mem_ball, dist_comm] using hy

end BryantVerification.Kappa
