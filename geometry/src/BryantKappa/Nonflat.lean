import BryantKappa.FlowCurvature

/-! Strict radial curvature on the positive branch prevents flatness. -/
noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff InnerProductSpace

namespace BryantVerification.Kappa

open DifferentialGeometry
open DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Riemannian
open DifferentialGeometry.PDE.RicciFlow
open BryantVerification.UpstreamAdapter
open BryantVerification.EternalFlow

set_option backward.isDefEq.respectTransparency false

attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

theorem euclidean_positive_radial_section
    {n : ℝ} (c : RadialSteadyRadiusData n)
    (g : SmoothRiemannianMetric (model 3) (Model 3)) (B : ℝ → ℝ)
    (ha : ∀ r, 0 < c.a r) (hg : coordinateMetric g = CartesianChart.gCart c.A B)
    (hnorm : ∀ s, c.A s + s * B s = 1)
    (hn : 2 < n) (hbranch : deriv (deriv c.a) 0 < 0) :
    ∃ x u v : EuclideanModel 3,
      0 < metricRm04StandardAt (euclideanPullbackMetric g) x u v v u := by
  let x : EuclideanModel 3 := PiLp.single 2 (0 : Fin 3) (1 : ℝ)
  let v : EuclideanModel 3 := PiLp.single 2 (1 : Fin 3) (1 : ℝ)
  have hxn : ‖x‖ = 1 := by simp [x]
  have hvn : ‖v‖ = 1 := by simp [v]
  have hx : x ≠ 0 := norm_pos_iff.mp (by rw [hxn]; norm_num)
  have horth : ⟪x, v⟫_ℝ = 0 := by
    simp [x, v, PiLp.inner_apply, PiLp.single_apply]
  have hp := warping_positive c ha (by norm_num : (0 : ℝ) < 1)
  have hc := (warping_concave_slope c ha hn hbranch (by norm_num : (0 : ℝ) < 1)).1
  have h := metricRm04StdAt_radialBilinearField_radial
    (euclideanPullbackMetric g)
    (euclideanPullbackMetric_radial_germ c g B ha hg hnorm hx)
    (warping_smooth c ha) hx (by rw [hxn]; exact hp.ne') horth
  rw [hxn, hvn, one_pow, mul_one] at h
  have hprod : 0 < -warping c 1 * deriv (deriv (warping c)) 1 :=
    mul_pos_of_neg_of_neg (by linarith) hc
  exact ⟨x, x, v, h.symm ▸ hprod⟩

namespace PositiveRadialPresentation

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
  {g : SmoothRiemannianMetric (model 3) M}

theorem not_flat (P : PositiveRadialPresentation g) :
    ¬ ∀ x : M, metricRm04At g x = 0 := by
  intro hz
  obtain ⟨x, u, v, hpos⟩ := euclidean_positive_radial_section P.profile _ P.longitudinal
    P.positive P.coefficients P.gauge (by norm_num) P.branch
  rw [← P.euclidean_metric,
    metricRm04Standard_pullbackCross g P.euclideanChart x u v v u,
    metricRm04StandardAt_apply, hz] at hpos
  simp at hpos

theorem ancient_not_flat (P : PositiveRadialPresentation g)
    {f : C^∞⟮model 3, M; ℝ⟯} (F : EternalRicciFlow g f) :
    ¬ (∀ t ∈ (RealTimeInterval.ancient 0).carrier,
      ∀ x : M, (ancientSolution F).base.rm04 t x = 0) := by
  intro hflat
  apply P.not_flat
  intro y
  let t := (RealTimeInterval.ancient 0).initial
  rcases (F.phi t).surjective y with ⟨x, rfl⟩
  apply (Tensor0SBundle.normSq0S_eq_zero_iff g (F.phi t x) 4 _).mp
  have hz := hflat t (RealTimeInterval.ancient 0).initial_mem x
  change metricRm04At (F.solution.base.metric t) x = 0 at hz
  rw [F.metric_pullback t] at hz
  have hnorm := (Tensor0SBundle.normSq0S_eq_zero_iff
    (Diffeomorph.pullbackMetric g (F.phi t)) x 4 _).mpr hz
  rw [pullback_curvature_norm (g := g) (F.phi t) x] at hnorm
  exact hnorm

end PositiveRadialPresentation

end BryantVerification.Kappa
