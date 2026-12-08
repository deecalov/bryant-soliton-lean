import BryantSymmetry.SteadyAxisEnergy
import BryantSymmetry.PotentialDrift
import BryantSymmetry.NormalizedAxisEnergy
import BryantSymmetry.CGHVectorHeat
import BryantSymmetry.EternalFlowCross
import BryantSymmetry.EternalVectorPDE
import DifferentialGeometry.Geometry.Metric.PullbackScaling

noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.EternalFlow
open BryantVerification.Killing
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2

omit [SigmaCompactSpace M] in
theorem normalizedSolitonAxis_eq_vector (flow : EternalRicciFlow g f) (r t : ℝ) :
    normalizedSolitonAxis flow r t = normalizedSolitonVector flow r 1 (potentialGradientSection g f) t := by
  unfold normalizedSolitonAxis normalizedSolitonVector normalizedPullbackVector
  rw [one_mul,Real.sqrt_inv,inv_inv]

/-- The actual generator is one of the original normalized fields, with d=1. -/
theorem steadyNativeAxis_eq_vector (h : SteadyNoncollapsed3 g f κ) (r t : ℝ) :
    steadyNativeAxis h r t = steadyNativeVector h r 1 (potentialGradientSection g f) t := by
  unfold steadyNativeAxis steadyNativeVector
  rw [normalizedSolitonAxis_eq_vector]
  have hX : potentialGradientSection
      (Diffeomorph.pullbackMetricCross (r17ThreeMetric g) (r17ThreeEquiv M).symm)
      ((r17ThreePotential f).comp (r17ThreeEquiv M).symm.toContMDiffMap) = potentialGradientSection g f := by
    rw [compatibleSteadyMetric_eq,compatibleSteadyPotential_eq]
  rw [hX]

theorem steadyNativeAxis_source_zero (h : SteadyNoncollapsed3 g f κ) (r t : ℝ) :
    steadyNativeSource h r 1 (potentialGradientSection g f) t = 0 := by
  have hz : vectorDriftField g f (potentialGradientSection g f)=0 := by
    ext y
    simpa only [vectorDriftField_apply,ContMDiffSection.coe_zero,Pi.zero_apply] using
      vectorDrift_potentialGradient h.steady y
  have hz₀ : vectorDriftField
      (Diffeomorph.pullbackMetricCross (r17ThreeMetric g) (r17ThreeEquiv M).symm)
      ((r17ThreePotential f).comp (r17ThreeEquiv M).symm.toContMDiffMap) (potentialGradientSection g f)=0 := by
    rw [compatibleSteadyMetric_eq,compatibleSteadyPotential_eq,hz]
  unfold steadyNativeSource normalizedSolitonSource
  rw [hz₀]
  ext y
  simp [normalizedSolitonVector,normalizedPullbackVector,pullbackVector]

theorem steadyNativeMetric_scalar_pos (h : SteadyNoncollapsed3 g f κ)
    {r : ℝ} (hr : 0 < r) (t : ℝ) (y : M) :
    0 < metricScalarAt (scaleMetric r⁻¹ (inv_pos.mpr hr)
      ((r17ThreeFlow h).solution.base.metric (r*t))) y := by
  rw [← compatibleSteadyFlow_metric h r hr t,metricScalar_cross,normalizedSolitonMetric_scalar]
  have hR₀ : ∀ z : M, 0 < metricScalarAt
      (Diffeomorph.pullbackMetricCross (r17ThreeMetric g) (r17ThreeEquiv M).symm) z := by
    rw [compatibleSteadyMetric_eq]
    exact steady_scalar_positive h
  exact mul_pos hr (hR₀ _)

end BryantVerification.VectorTransport
