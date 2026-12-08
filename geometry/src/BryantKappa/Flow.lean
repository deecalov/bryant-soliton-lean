import BryantKappa.Noncollapse
import BryantKappa.Transport
import DifferentialGeometry.Geometry.Flow.RicciFlow.Perelman.KappaSolution.Defs

/-! The actual ancient R15 flow is an upstream three-dimensional kappa solution. -/
noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff ENNReal

namespace BryantVerification.Kappa
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.RicciFlow.Perelman
open BryantVerification.UpstreamAdapter BryantVerification.EternalFlow

set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

section StaticToFlow
variable {E H M : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
  [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M] [T2Space M] [SigmaCompactSpace M]

private local instance : IsManifold I 1 M := IsManifold.of_le (n := ∞) (by decide)

theorem allScales_of_static {D : RealTimeInterval} (S : SolutionOn (I := I) (M := M) D)
    {kappa : ℝ} (hkappa : 0 < kappa)
    (hstatic : ∀ t, StaticNoncollapsed (S.base.metric t) kappa) :
    KappaNoncollapsedOnAllScales S kappa := by
  refine ⟨hkappa, ?_⟩
  intro t B hB
  refine ⟨hkappa, ?_⟩
  have hcontrol : ∀ x ∈ metricBall (S.base.metric t) B.center B.radius,
      B.radius ^ 4 * Tensor0SBundle.normSq0S (S.base.metric t) x 4
        (metricRm04At (S.base.metric t) x) ≤ 1 := by
    intro x hx
    exact hB.2 t ⟨by linarith [sq_nonneg B.radius], le_rfl⟩ x hx
  exact hstatic t B.center B.radius B.radius_pos hcontrol

end StaticToFlow

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯}

private local instance : IsManifold (model 3) 1 M := IsManifold.of_le (n := ∞) (by decide)

theorem PositiveRadialPresentation.exists_noncollapsed [SigmaCompactSpace M]
    (P : PositiveRadialPresentation g) : ∃ kappa : ℝ, 0 < kappa ∧ StaticNoncollapsed g kappa := by
  obtain ⟨kappa, hkappa, hstatic⟩ := exists_static_noncollapsed P.profile _ P.longitudinal
    P.positive P.coefficients P.gauge (by norm_num) P.branch
  rw [← P.euclidean_metric] at hstatic
  exact ⟨kappa, hkappa, (staticNoncollapsed_pullbackCross_iff g P.euclideanChart
    (by simp [EuclideanModel, Model]) kappa).mp hstatic⟩

theorem positive_presentation_kappa_solution [ConnectedSpace M]
    (P : PositiveRadialPresentation g) (hs : gradientRicciSoliton g f 0)
    (F : EternalRicciFlow g f) :
    letI : SigmaCompactSpace M := F.sigmaCompact
    ∃ kappa : ℝ, 0 < kappa ∧ KappaSolution (kappa := kappa) (ancientSolution F) := by
  let : SigmaCompactSpace M := F.sigmaCompact
  obtain ⟨kappa, hkappa, hstatic⟩ := P.exists_noncollapsed
  have htime : ∀ t, StaticNoncollapsed ((ancientSolution F).base.metric t) kappa := by
    intro t
    have h := (staticNoncollapsed_pullbackCross_iff g (F.phi t) rfl kappa).mpr hstatic
    rw [Diffeomorph.pullbackMetricCross_eq_pullbackMetric] at h
    rw [ancientSolution_pullback]
    exact h
  obtain ⟨C, hC, hbound⟩ := flow_curvature_bound P hs F
  refine ⟨kappa, hkappa, {
    nonempty := inferInstance
    connected := inferInstance
    isSolution := ancientSolution_isSolution F
    complete := fun t _ => ancientSolution_complete F t
    curvatureOperator_nonnegative := fun t _ x => flow_operator_nonnegative P F t x
    kappa_pos := hkappa
    noncollapsed := allScales_of_static (ancientSolution F) hkappa htime
    bounded_curvature := fun t _ => ⟨C, hC, hbound t⟩
    nonflat := P.ancient_not_flat F }⟩

end BryantVerification.Kappa
