import BryantSymmetry.SteadyCGHAxis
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
theorem compatibleSteadyMetric_eq :
    Diffeomorph.pullbackMetricCross (r17ThreeMetric g) (r17ThreeEquiv M).symm = g := by
  change Diffeomorph.pullbackMetricCross (Diffeomorph.pullbackMetricCross g (r17ThreeEquiv M))
    (r17ThreeEquiv M).symm = g
  rw [Diffeomorph.pullbackMetricCross_trans,(r17ThreeEquiv M).symm_trans_self,
    Diffeomorph.pullbackMetricCross_refl]

omit [T2Space M] [SigmaCompactSpace M] in
theorem compatibleSteadyPotential_eq :
    (r17ThreePotential f).comp (r17ThreeEquiv M).symm.toContMDiffMap = f := by
  ext x
  rfl

theorem steadyNativeAxis_energy_Ricci (h : SteadyNoncollapsed3 g f κ) :
    ∃ C η : ℝ, 0 < C ∧ 1 ≤ η ∧ ∀ (r : ℝ) (hr : 0 < r) (t : ℝ) (y : M),
      let G := scaleMetric r⁻¹ (inv_pos.mpr hr) ((r17ThreeFlow h).solution.base.metric (r*t))
      let Z := steadyNativeAxis (M := M) h r t
      G.inner y (Z y) (Z y)+r⁻¹*metricScalarAt G y=C ∧
      2*ricciTensor G y (Z y) (Z y) ≤ η/r*(metricScalarAt G y)^2 := by
  obtain ⟨C,hC,hid,_⟩ := steady_potential_gradient_energy h
  obtain ⟨η,hη,hRic⟩ := steady_scalar_time_control h
  refine ⟨C,η,hC,hη,?_⟩
  intro r hr t y
  let G₀ := Diffeomorph.pullbackMetricCross (r17ThreeMetric g) (r17ThreeEquiv M).symm
  let f₀ := (r17ThreePotential f).comp (r17ThreeEquiv M).symm.toContMDiffMap
  have hG : G₀=g := compatibleSteadyMetric_eq
  have hf : f₀=f := compatibleSteadyPotential_eq
  have hid₀ : ∀ y : M, metricScalarAt G₀ y+G₀.inner y
      (potentialGradientSection G₀ f₀ y) (potentialGradientSection G₀ f₀ y)=C := by
    rw [hG,hf]
    exact hid
  have hRic₀ : ∀ y : M, 2*ricciTensor G₀ y
      (potentialGradientSection G₀ f₀ y) (potentialGradientSection G₀ f₀ y) ≤ η*(metricScalarAt G₀ y)^2 := by
    rw [hG,hf]
    exact fun y => (hRic y).2
  dsimp only
  rw [← compatibleSteadyFlow_metric h r hr t]
  change (Diffeomorph.pullbackMetricCross (normalizedSolitonMetric (compatibleSteadyFlow h) r hr t)
      (r17ThreeEquiv M)).inner y (pullbackVector (r17ThreeEquiv M) _ y)
        (pullbackVector (r17ThreeEquiv M) _ y)+_ = C ∧ _
  rw [pullbackVector_inner,metricScalar_cross,ricciTensor_cross]
  simp only [steadyNativeAxis,pullbackVector_transport]
  exact ⟨normalizedSolitonAxis_energy (compatibleSteadyFlow h) hid₀ hr t y,
    normalizedSolitonAxis_ricci_bound (compatibleSteadyFlow h) hRic₀ hr t y⟩

theorem steadyNormalizedSeq_metric_scalar (h : SteadyNoncollapsed3 g f κ)
    (p : M) (x : ℕ → M) (i : ℕ) (t : ℝ) :
    ((steadyNormalizedSeq h p x).term i).S.base.metric t =
      scaleMetric (metricScalarAt g (x i)) (steady_scalar_positive h _)
        ((r17ThreeFlow h).solution.base.metric ((metricScalarAt g (x i))⁻¹*t)) := by
  have he := steadyPointed_scalar h p (x i)
  rw [steadyNormalizedSeq_metric_all_time]
  simp only [he]

end BryantVerification.VectorTransport
