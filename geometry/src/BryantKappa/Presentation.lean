import BryantKappa.RadialMetric
import BryantKappa.HamiltonBound

/-! Derived radial presentation of the actual original metric. -/
noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff

namespace BryantVerification.Kappa

open DifferentialGeometry
open DifferentialGeometry.Geometry.Curvature
open BryantVerification.UpstreamAdapter
open BryantVerification.GlobalRadialChart
open CartesianChart

set_option backward.isDefEq.respectTransparency false

attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {N : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Model N) M]
  [IsManifold (model N) ∞ M] [T2Space M]

structure PositiveRadialPresentation (g : SmoothRiemannianMetric (model N) M) where
  chart : Model N ≃ₘ⟮model N, model N⟯ M
  profile : RadialSteadyRadiusData (N : ℝ)
  longitudinal : ℝ → ℝ
  positive : ∀ r, 0 < profile.a r
  branch : deriv (deriv profile.a) 0 < 0
  coefficients : coordinateMetric (DifferentialGeometry.Diffeomorph.pullbackMetricCross g chart) =
    gCart profile.A longitudinal
  gauge : ∀ s, profile.A s + s * longitudinal s = 1

namespace PositiveRadialPresentation

def euclideanChart {g : SmoothRiemannianMetric (model N) M}
    (P : PositiveRadialPresentation g) :
    EuclideanModel N ≃ₘ⟮euclideanModel N, model N⟯ M :=
  (euclideanDiffeomorph N).trans P.chart

omit [T2Space M] in
theorem euclidean_metric {g : SmoothRiemannianMetric (model N) M}
    (P : PositiveRadialPresentation g) :
    DifferentialGeometry.Diffeomorph.pullbackMetricCross g P.euclideanChart =
      euclideanPullbackMetric (DifferentialGeometry.Diffeomorph.pullbackMetricCross g P.chart) :=
  (DifferentialGeometry.Diffeomorph.pullbackMetricCross_trans g (euclideanDiffeomorph N) P.chart).symm

theorem sectional_nonnegative {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
    [IsManifold (model 3) ∞ M] [T2Space M]
    {g : SmoothRiemannianMetric (model 3) M} (P : PositiveRadialPresentation g)
    (x : M) (v w : TangentSpace (model 3) x) :
    0 ≤ metricRm04StandardAt g x v w w v := by
  rcases P.euclideanChart.surjective x with ⟨y, rfl⟩
  let d := Diffeomorph.mfderivToContinuousLinearEquiv P.euclideanChart (by simp) y
  have hd (u : TangentSpace (euclideanModel 3) y) :
      d u = mfderiv (euclideanModel 3) (model 3) P.euclideanChart y u := by
    exact congrArg (fun L : TangentSpace (euclideanModel 3) y →L[ℝ]
      TangentSpace (model 3) (P.euclideanChart y) => L u)
      (Diffeomorph.mfderivToContinuousLinearEquiv_coe (Φ := P.euclideanChart) (x := y) (by simp))
  rcases d.surjective v with ⟨u, rfl⟩
  rcases d.surjective w with ⟨z, rfl⟩
  rw [hd u, hd z]
  have h := euclideanPullbackMetric_sectional_nonneg P.profile _ P.longitudinal P.positive
    P.coefficients P.gauge (by norm_num) P.branch y u z
  rw [← P.euclidean_metric] at h
  rw [metricRm04Standard_pullbackCross g P.euclideanChart y u z z u] at h
  exact h

theorem operator_nonnegative {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
    [IsManifold (model 3) ∞ M] [T2Space M]
    {g : SmoothRiemannianMetric (model 3) M} (P : PositiveRadialPresentation g) (x : M) :
    metricAlgebraicCurvatureTensorAt g x ∈
      algebraicCurvatureOperatorNonnegativeCone (I := model 3) := by
  apply (metricAlgebraicCurvatureTensorAt_mem_curvatureOperatorNonnegativeCone_iff_sectional
    g x (by simp [Model])).mpr
  exact P.sectional_nonnegative x

end PositiveRadialPresentation

section Ordinary

variable {N : ℕ} [Nonempty (Fin N)] {M : Type*} [MetricSpace M] [CompleteSpace M]
  [ChartedSpace (Model N) M] [IsManifold (model N) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace (model N) p)]
  [IsContMDiffRiemannianBundle (model N) ∞ (Model N)
    (fun p : M => TangentSpace (model N) p)]
  [IsRiemannianManifold (model N) M] [PreconnectedSpace M]

def ordinaryPositiveRadialPresentation
    {p : M} (R : RotationalIsometryFamily (N := N) p) {f : M → ℝ}
    (hsol : IsSteadyGradientRicciSoliton (N := N) f)
    (hinv : ∀ Q, (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) →
      ∀ q, f (R.rotation Q q) = f q)
    (hN : 3 ≤ N) (z a : Fin N) (haz : a ≠ z)
    (htip : 0 < tensorEvaluation (riemannianRicciTensor (N := N) p)
      (normalFrameEquiv p (Pi.single z 1)) (normalFrameEquiv p (Pi.single z 1))) :
    PositiveRadialPresentation (smoothMetric (N := N) (M := M)) := by
  have hbranch := (R.tip_ricci_branch_iff hsol hinv hN z a haz).mp htip
  let Φ := R.globalNormalChart hsol hinv hN z a haz hbranch
  let c := R.radiusData hsol hinv hN z a haz
  let B := radialLongitudinalCoefficient (normalPullbackMetric (framedNormalMap (N := N) p)) z a
  refine ⟨Φ, c, B, ?_, hbranch, ?_, ?_⟩
  · intro r
    have hv : (Pi.single a 1 : Model N) ≠ 0 := by
      intro h
      have hh := congrFun h a
      simp at hh
    have hinj := (R.normal_differential_bijective hsol hinv hN z a haz (axisPt z r)).1
    have hne : normalDifferential (framedNormalMap (N := N) p) (axisPt z r) (Pi.single a 1) ≠ 0 := by
      simpa only [map_zero] using hinj.ne hv
    exact (smoothMetric (N := N) (M := M)).pos _ _ hne
  · rw [coordinateMetric_pullback]
    exact funext fun x => framedNormalPullback_cartesian p R.normal_metric_invariant z a haz x
  · exact normalAngularCoefficient_gauge p z a

end Ordinary

end BryantVerification.Kappa
