import BryantKappa.EuclideanChart
import BryantKappa.Warping
import DifferentialGeometry.Geometry.Curvature.DimensionThree.CurvatureOperator.Nonnegative
import DifferentialGeometry.Geometry.Curvature.ContinuousEvaluation

/-! Genuine radial curvature formulas apply to the derived Euclidean presentation. -/
noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff InnerProductSpace Topology

namespace BryantVerification.Kappa

open DifferentialGeometry
open DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Riemannian
open BryantVerification.UpstreamAdapter
open CartesianChart

set_option backward.isDefEq.respectTransparency false

attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {N : ℕ} {n : ℝ} (c : RadialSteadyRadiusData n)

theorem euclideanPullbackMetric_radial_form
    (g : SmoothRiemannianMetric (model N) (Model N)) (B : ℝ → ℝ)
    (ha : ∀ r, 0 < c.a r) (hg : coordinateMetric g = gCart c.A B)
    (hnorm : ∀ s, c.A s + s * B s = 1)
    {x : EuclideanModel N} (hx : x ≠ 0) :
    tangentBilinearFormToModel x ((euclideanPullbackMetric g).inner x) =
      radialBilinearField (warping c) x := by
  ext u v
  change (euclideanPullbackMetric g).inner x u v = radialBilinearField (warping c) x u v
  rw [euclideanPullbackMetric_cartesian g c.A B hg,
    radialBilinearField_apply]
  have hr := norm_ne_zero_iff.mpr hx
  have hA : c.A (‖x‖ ^ 2) = c.a ‖x‖ := by
    simp only [RadialSteadyRadiusData.A, squaredRadiusCoefficient, Real.sqrt_sq (norm_nonneg x)]
  have hphi : warping c ‖x‖ / ‖x‖ = Real.sqrt (c.a ‖x‖) :=
    (div_eq_iff hr).mpr (by simp [warping, mul_comm])
  have hB : B (‖x‖ ^ 2) = (1 - c.a ‖x‖) / ‖x‖ ^ 2 := by
    apply (eq_div_iff (pow_ne_zero 2 hr)).mpr
    have h := hnorm (‖x‖ ^ 2)
    rw [hA] at h
    nlinarith
  rw [hphi, Real.sq_sqrt (ha _).le, hA, hB]
  field_simp

theorem euclideanPullbackMetric_radial_germ
    (g : SmoothRiemannianMetric (model N) (Model N)) (B : ℝ → ℝ)
    (ha : ∀ r, 0 < c.a r) (hg : coordinateMetric g = gCart c.A B)
    (hnorm : ∀ s, c.A s + s * B s = 1)
    {x : EuclideanModel N} (hx : x ≠ 0) :
    (fun y => tangentBilinearFormToModel y ((euclideanPullbackMetric g).inner y))
      =ᶠ[𝓝 x] radialBilinearField (warping c) := by
  filter_upwards [eventually_ne_nhds hx] with y hy
  exact euclideanPullbackMetric_radial_form c g B ha hg hnorm hy

theorem euclideanPullbackMetric_sectional_nonneg_away_tip
    (g : SmoothRiemannianMetric (model N) (Model N)) (B : ℝ → ℝ)
    (ha : ∀ r, 0 < c.a r) (hg : coordinateMetric g = gCart c.A B)
    (hnorm : ∀ s, c.A s + s * B s = 1)
    (hn : 2 < n) (hbranch : deriv (deriv c.a) 0 < 0)
    {x : EuclideanModel N} (hx : x ≠ 0) (u v : EuclideanModel N) :
    0 ≤ metricRm04StandardAt (euclideanPullbackMetric g) x u v v u := by
  have hc := warping_concave_slope c ha hn hbranch (norm_pos_iff.mpr hx)
  have habs : |deriv (warping c) ‖x‖| ≤ 1 :=
    abs_le.mpr ⟨by linarith [hc.2.1], hc.2.2.le⟩
  exact metricRm04StdAt_radialBilinearField_nonneg _
    (euclideanPullbackMetric_radial_germ c g B ha hg hnorm hx)
    (warping_smooth c ha) hx (warping_positive c ha (norm_pos_iff.mpr hx))
    hc.1.le habs u v

theorem euclideanPullbackMetric_sectional_nonneg [Nonempty (Fin N)]
    (g : SmoothRiemannianMetric (model N) (Model N)) (B : ℝ → ℝ)
    (ha : ∀ r, 0 < c.a r) (hg : coordinateMetric g = gCart c.A B)
    (hnorm : ∀ s, c.A s + s * B s = 1)
    (hn : 2 < n) (hbranch : deriv (deriv c.a) 0 < 0)
    (x u v : EuclideanModel N) :
    0 ≤ metricRm04StandardAt (euclideanPullbackMetric g) x u v v u := by
  have hconst (w : EuclideanModel N) :
      Continuous (fun y : EuclideanModel N =>
        (⟨y, w⟩ : TangentBundle (euclideanModel N) (EuclideanModel N))) := by
    have hsm : ContMDiff (euclideanModel N)
        ((euclideanModel N).prod (euclideanModel N)) ∞
        (T% (constantModelVectorField (𝕜 := ℝ) w)) := by
      apply (contMDiff_vectorSpace_iff_contDiff (𝕜 := ℝ)).mpr
      exact contDiff_const
    exact hsm.continuous
  have hc := DifferentialGeometry.Geometry.continuous_sectional_contraction
    (euclideanPullbackMetric g) id continuous_id (fun _ => u) (fun _ => v)
    (hconst u) (hconst v)
  have hclosed : IsClosed {y : EuclideanModel N |
      0 ≤ metricRm04StandardAt (euclideanPullbackMetric g) y u v v u} :=
    isClosed_le continuous_const hc
  have hsub : ({(0 : EuclideanModel N)}ᶜ : Set (EuclideanModel N)) ⊆
      {y | 0 ≤ metricRm04StandardAt (euclideanPullbackMetric g) y u v v u} := by
    intro y hy
    exact euclideanPullbackMetric_sectional_nonneg_away_tip c g B ha hg hnorm hn hbranch hy u v
  have hclosure := closure_minimal hsub hclosed
  rw [(dense_compl_singleton (0 : EuclideanModel N)).closure_eq] at hclosure
  exact hclosure (mem_univ x)

theorem euclideanPullbackMetric_operator_nonnegative
    (g : SmoothRiemannianMetric (model 3) (Model 3)) (B : ℝ → ℝ)
    (ha : ∀ r, 0 < c.a r) (hg : coordinateMetric g = gCart c.A B)
    (hnorm : ∀ s, c.A s + s * B s = 1)
    (hn : 2 < n) (hbranch : deriv (deriv c.a) 0 < 0) (x : EuclideanModel 3) :
    metricAlgebraicCurvatureTensorAt (euclideanPullbackMetric g) x ∈
      algebraicCurvatureOperatorNonnegativeCone (I := euclideanModel 3) := by
  apply (metricAlgebraicCurvatureTensorAt_mem_curvatureOperatorNonnegativeCone_iff_sectional
    (euclideanPullbackMetric g) x (by simp [EuclideanModel])).mpr
  exact fun u v => euclideanPullbackMetric_sectional_nonneg c g B ha hg hnorm hn hbranch x u v

end BryantVerification.Kappa
