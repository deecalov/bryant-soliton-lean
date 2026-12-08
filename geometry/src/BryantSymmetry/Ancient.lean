import BryantSymmetry.Defs
import DifferentialGeometry.Geometry.Flow.RicciFlow.DimensionThree.HamiltonIvey.Complete

/-! The first nonsymmetric stage: actual ancient kappa solutions. -/
noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff

namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.RicciFlow.Perelman
open BryantVerification.UpstreamAdapter BryantVerification.EternalFlow BryantVerification.Kappa
open BryantVerification.GlobalRadialChart

set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯}

private local instance : IsManifold (model 3) 1 M := IsManifold.of_le (n := ∞) (by decide)

omit [SigmaCompactSpace M] in
theorem eternal_operator_nonnegative (F : EternalRicciFlow g f) (t : ℝ) (x : M) :
    metricAlgebraicCurvatureTensorAt (F.solution.base.metric t) x ∈
      algebraicCurvatureOperatorNonnegativeCone (I := model 3) := by
  let : SigmaCompactSpace M := F.sigmaCompact
  exact curvatureOperator_nonnegative_of_complete_ancient F.solution F.isSolution
    (fun _ _ => mem_univ _) (fun _ _ => mem_univ _)
    (fun s _ => F.complete s) (by simp [Model]) x

omit [SigmaCompactSpace M] in
theorem initial_operator_nonnegative (F : EternalRicciFlow g f) (x : M) :
    metricAlgebraicCurvatureTensorAt g x ∈
      algebraicCurvatureOperatorNonnegativeCone (I := model 3) := by
  have h := eternal_operator_nonnegative F 0 x
  rwa [F.initial] at h

omit [SigmaCompactSpace M] in
theorem ancient_not_flat (F : EternalRicciFlow g f) (hflat : ¬ ∀ x : M, metricRm04At g x = 0) :
    ¬ ∀ t ∈ (RealTimeInterval.ancient 0).carrier, ∀ x : M, (ancientSolution F).base.rm04 t x = 0 := by
  intro hz
  apply hflat
  intro y
  let t := (RealTimeInterval.ancient 0).initial
  obtain ⟨x, rfl⟩ := (F.phi t).surjective y
  apply (normSq0S_eq_zero_iff g (F.phi t x) 4 _).mp
  have h := hz t (RealTimeInterval.ancient 0).initial_mem x
  change metricRm04At (F.solution.base.metric t) x = 0 at h
  rw [F.metric_pullback t] at h
  have hnorm := (normSq0S_eq_zero_iff (Diffeomorph.pullbackMetric g (F.phi t)) x 4 _).mpr h
  rw [pullback_curvature_norm (g := g) (F.phi t) x] at hnorm
  exact hnorm

/-- All curvature fields are derived using Hamilton-Ivey and the steady Hamilton
identity. The only noncollapse input is the literal spatial volume condition. -/
theorem nonsymmetric_steady_kappa_model {kappa : ℝ} (h : SteadyNoncollapsed3 g f kappa) :
    ∃ F : EternalRicciFlow g f, KappaSolution (kappa := kappa) (ancientSolution F) := by
  let : ConnectedSpace M := h.connected
  let : T2Space (TangentBundle (model 3) M) := tangentBundle_t2Space
  let F := steadyEternalRicciFlow g f h.complete h.steady
  have htime : ∀ t, StaticNoncollapsed ((ancientSolution F).base.metric t) kappa := by
    intro t
    have hp := (staticNoncollapsed_pullbackCross_iff g (F.phi t) rfl kappa).mpr h.noncollapsed
    rw [Diffeomorph.pullbackMetricCross_eq_pullbackMetric] at hp
    rw [ancientSolution_pullback]
    exact hp
  obtain ⟨C, hC, hbound⟩ := steady_curvature_bound_of_nonnegative_operator g f h.steady
    (initial_operator_nonnegative F)
  have hnorm (t : ℝ) (x : M) : FlowMetricBall.rmNormSq (ancientSolution F) t x ≤ C := by
    change normSq0S (F.solution.base.metric t) x 4 (metricRm04At (F.solution.base.metric t) x) ≤ C
    rw [F.metric_pullback t, pullback_curvature_norm]
    exact hbound (F.phi t x)
  exact ⟨F, {
    nonempty := inferInstance
    connected := inferInstance
    isSolution := ancientSolution_isSolution F
    complete := fun t _ => ancientSolution_complete F t
    curvatureOperator_nonnegative := fun t _ x => eternal_operator_nonnegative F t x
    kappa_pos := h.kappa_pos
    noncollapsed := allScales_of_static (ancientSolution F) h.kappa_pos htime
    bounded_curvature := fun t _ => ⟨C, hC, hnorm t⟩
    nonflat := ancient_not_flat F h.nonflat }⟩

end BryantVerification.Symmetry
