import BryantSymmetry.Ancient
import DifferentialGeometry.Geometry.Flow.RicciFlow.Perelman.KappaSolutions.ScalarPositive
import DifferentialGeometry.Geometry.Curvature.Bounds.RicciUpper

/-! A proved adapter to the stronger pointed compactness API. Its uniform scalar
and spatial noncollapse fields are derived for the steady class. -/
noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff

namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.CheegerGromovCompactness DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.RicciFlow.Perelman
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.EternalFlow BryantVerification.Kappa
open BryantVerification.GlobalRadialChart

set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯}

private local instance : IsManifold (model 3) 1 M := IsManifold.of_le (n := ∞) (by decide)

abbrev pointedFlow (F : EternalRicciFlow g f) (p : M) :
    PointedFlowData (I := model 3) ancientTimeInterval where
  M := M
  t2TangentBundle := tangentBundle_t2Space
  basepoint := p
  S := F.solution.timeRestrict ancientTimeInterval
  isSolution := isSolutionOn_timeRestrict F.isSolution (fun _ _ => mem_univ _)
    (fun _ _ => mem_univ _)

theorem steady_pointed_model {kappa : ℝ} (h : SteadyNoncollapsed3 g f kappa)
    (F : EternalRicciFlow g f) (p : M) : IsAncientKappaSolution kappa (pointedFlow F p) := by
  let : ConnectedSpace M := h.connected
  obtain ⟨C, hC, hbound⟩ := steady_scalar_upper_bound g f h.steady
  refine {
    kappa_pos := h.kappa_pos
    carrier_eq := rfl
    regular_eq := rfl
    connected := h.connected
    complete := fun t _ => (F.complete t).complete
    nonnegativeCurvatureOperator := ?_
    globalScalarBound := ?_
    noncollapsed := ?_
    notFlat := ?_ }
  · intro t _ x n c v w
    have hop := eternal_operator_nonnegative F t x
    rw [metricAlgebraicCurvatureTensorAt_mem_curvatureOperatorNonnegativeCone_iff] at hop
    change 0 ≤ ∑ i, ∑ j, c i * c j *
      metricRm04At (F.solution.base.metric t) x (vec4 (v i) (w i) (w j) (v j))
    simpa only [metricRm04StandardAt_apply] using hop n c v w
  · refine ⟨C, fun t _ x => ⟨?_, ?_⟩⟩
    · exact metricScalarAt_nonnegative_of_curvatureOperator_nonnegative _ x
        (eternal_operator_nonnegative F t x)
    · change metricScalarAt (F.solution.base.metric t) x ≤ C
      rw [F.metric_pullback t, ← Diffeomorph.pullbackMetricCross_eq_pullbackMetric,
        metricScalar_cross]
      exact hbound (F.phi t x)
  · intro t B hB
    have hp := (staticNoncollapsed_pullbackCross_iff g (F.phi t) rfl kappa).mpr h.noncollapsed
    rw [Diffeomorph.pullbackMetricCross_eq_pullbackMetric, ← F.metric_pullback t] at hp
    exact ⟨h.kappa_pos, hp B.center B.radius B.radius_pos hB⟩
  · classical
    obtain ⟨x, hx⟩ := not_forall.mp h.nonflat
    refine ⟨0, (by change (0 : ℝ) ≤ 0; exact le_rfl), x, ?_⟩
    change normSq0S (F.solution.base.metric 0) x 4
      (metricRm04At (F.solution.base.metric 0) x) ≠ 0
    rw [F.initial]
    exact fun hz => hx ((normSq0S_eq_zero_iff g x 4 _).mp hz)

theorem steady_scalar_positive {kappa : ℝ} (h : SteadyNoncollapsed3 g f kappa)
    (x : M) : 0 < metricScalarAt g x := by
  obtain ⟨F, _⟩ := nonsymmetric_steady_kappa_model h
  have hp := ancientKappa_scalar_pos (pointedFlow F x) (steady_pointed_model h F x)
    (t := 0) (by norm_num) x
  change 0 < metricScalarAt (F.solution.base.metric 0) x at hp
  rwa [F.initial] at hp

end BryantVerification.Symmetry
