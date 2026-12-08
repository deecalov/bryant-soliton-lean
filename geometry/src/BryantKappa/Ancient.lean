import BryantEternalFlow
import DifferentialGeometry.Geometry.Flow.RicciFlow.Solution.Restriction

/-! The actual ancient restriction of the accepted eternal flow. -/
noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff

namespace BryantVerification.Kappa

open DifferentialGeometry
open DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.PDE.RicciFlow
open BryantVerification.EternalFlow

set_option backward.isDefEq.respectTransparency false

attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [CompleteSpace E]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  {M : Type*} [TopologicalSpace M] [ChartedSpace H M]
  [IsManifold I ∞ M] [T2Space M]
  {g : SmoothRiemannianMetric I M} {f : C^∞⟮I, M; ℝ⟯}

def ancientSolution (F : EternalRicciFlow g f) :
    SolutionOn (I := I) (M := M) (RealTimeInterval.ancient 0) :=
  F.solution.timeRestrict (RealTimeInterval.ancient 0)

theorem ancientSolution_metric (F : EternalRicciFlow g f) (t : ℝ) :
    (ancientSolution F).base.metric t = F.solution.base.metric t := rfl

theorem ancientSolution_isSolution (F : EternalRicciFlow g f) :
    IsSolutionOn (I := I) (ancientSolution F) := by
  exact isSolutionOn_timeRestrict F.isSolution (fun _ _ => mem_univ _)
    (fun _ _ => mem_univ _)

theorem ancientSolution_complete (F : EternalRicciFlow g f) (t : ℝ) :
    letI : SigmaCompactSpace M := F.sigmaCompact
    RiemannianMetricComplete (I := I) ((ancientSolution F).base.metric t) := by
  let : SigmaCompactSpace M := F.sigmaCompact
  exact F.complete t

theorem ancientSolution_initial (F : EternalRicciFlow g f) :
    (ancientSolution F).base.metric 0 = g := F.initial

theorem ancientSolution_pullback (F : EternalRicciFlow g f) (t : ℝ) :
    (ancientSolution F).base.metric t =
      DifferentialGeometry.Diffeomorph.pullbackMetric g (F.phi t) := F.metric_pullback t

end BryantVerification.Kappa
