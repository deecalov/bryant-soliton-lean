import BryantKappa.Ancient
import BryantKappa.Presentation
import DifferentialGeometry.Geometry.Flow.RicciFlow.Soliton.CanonicalCurvatureBounds
import DifferentialGeometry.Geometry.Flow.RicciFlow.Perelman.Noncollapsing.Defs

/-! The same global curvature bound and curvature cone hold at every real time. -/
noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff

namespace BryantVerification.Kappa

open DifferentialGeometry
open DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.PDE.RicciFlow
open DifferentialGeometry.PDE.RicciFlow.Soliton
open DifferentialGeometry.PDE.RicciFlow.Perelman
open BryantVerification.UpstreamAdapter
open BryantVerification.EternalFlow

set_option backward.isDefEq.respectTransparency false

attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯}

theorem pullback_curvature_norm (Phi : M ≃ₘ⟮model 3, model 3⟯ M) (x : M) :
    Tensor0SBundle.normSq0S (Diffeomorph.pullbackMetric g Phi) x 4
        (metricRm04At (Diffeomorph.pullbackMetric g Phi) x) =
      Tensor0SBundle.normSq0S g (Phi x) 4 (metricRm04At g (Phi x)) := by
  obtain ⟨basis, hON⟩ := Tensor0SBundle.exists_orthonormal_basis (Diffeomorph.pullbackMetric g Phi) x
  apply DifferentialGeometry.CheegerGromovCompactness.normSq0S_pullback_eval_of_orthonormal
    g Phi x 4 basis hON
  intro slots
  simpa only [metricRm04_apply] using metricRm04_pullback_eval g Phi x slots

theorem flow_sectional_nonnegative (P : PositiveRadialPresentation g)
    (F : EternalRicciFlow g f) (t : ℝ) (x : M) (v w : TangentSpace (model 3) x) :
    0 ≤ metricRm04StandardAt (F.solution.base.metric t) x v w w v := by
  rw [F.metric_pullback t, ← Diffeomorph.pullbackMetricCross_eq_pullbackMetric,
    metricRm04Standard_pullbackCross]
  exact P.sectional_nonnegative _ _ _

theorem flow_operator_nonnegative (P : PositiveRadialPresentation g)
    (F : EternalRicciFlow g f) (t : ℝ) (x : M) :
    metricAlgebraicCurvatureTensorAt (F.solution.base.metric t) x ∈
      algebraicCurvatureOperatorNonnegativeCone (I := model 3) := by
  apply (metricAlgebraicCurvatureTensorAt_mem_curvatureOperatorNonnegativeCone_iff_sectional
    (F.solution.base.metric t) x (by simp [Model])).mpr
  exact fun v w => flow_sectional_nonnegative P F t x v w

theorem flow_curvature_bound [ConnectedSpace M] (P : PositiveRadialPresentation g)
    (hs : gradientRicciSoliton g f 0) (F : EternalRicciFlow g f) :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ t : ℝ, ∀ x : M,
      FlowMetricBall.rmNormSq (ancientSolution F) t x ≤ C := by
  obtain ⟨C, hC, hbound⟩ := steady_curvature_bound_of_nonnegative_operator g f hs P.operator_nonnegative
  refine ⟨C, hC, fun t x => ?_⟩
  change Tensor0SBundle.normSq0S (F.solution.base.metric t) x 4
    (metricRm04At (F.solution.base.metric t) x) ≤ C
  rw [F.metric_pullback t, pullback_curvature_norm]
  exact hbound (F.phi t x)

end BryantVerification.Kappa
