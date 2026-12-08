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

/-- The original CGH flow, conjugated back to the analytic model. -/
def compatibleSteadyFlow (h : SteadyNoncollapsed3 g f κ) :=
  (r17ThreeFlow h).pullbackCross (r17ThreeEquiv M).symm

theorem compatibleSteadyFlow_metric (h : SteadyNoncollapsed3 g f κ) (r : ℝ) (hr : 0 < r) (t : ℝ) :
    Diffeomorph.pullbackMetricCross (normalizedSolitonMetric (compatibleSteadyFlow h) r hr t) (r17ThreeEquiv M) =
      scaleMetric r⁻¹ (inv_pos.mpr hr) ((r17ThreeFlow h).solution.base.metric (r*t)) := by
  unfold normalizedSolitonMetric
  rw [Diffeomorph.pullbackMetricCross_scaleMetric]
  change scaleMetric r⁻¹ _ (Diffeomorph.pullbackMetricCross
    (Diffeomorph.pullbackMetricCross _ (r17ThreeEquiv M).symm) (r17ThreeEquiv M)) = _
  rw [Diffeomorph.pullbackMetricCross_trans,(r17ThreeEquiv M).self_trans_symm,
    Diffeomorph.pullbackMetricCross_refl]

def steadyNativeVector (h : SteadyNoncollapsed3 g f κ) (r d : ℝ) (V : SmoothVectorField M) (t : ℝ) :
    VectorSection I3 M :=
  pullbackVector (r17ThreeEquiv M) (normalizedSolitonVector (compatibleSteadyFlow h) r d V t)

def steadyNativeSource (h : SteadyNoncollapsed3 g f κ) (r d : ℝ) (V : SmoothVectorField M) (t : ℝ) :
    VectorSection I3 M :=
  pullbackVector (r17ThreeEquiv M) (normalizedSolitonSource (compatibleSteadyFlow h) r d V t)

theorem steadyNativeVector_heat_family (h : SteadyNoncollapsed3 g f κ)
    (V : SmoothVectorField M) (r : ℝ) (hr : 0 < r) (d t : ℝ) (x : M) :
    HasDerivAt (fun s => steadyNativeVector h r d V s x)
      (heatVector (scaleMetric r⁻¹ (inv_pos.mpr hr) ((r17ThreeFlow h).solution.base.metric (r*t)))
        (steadyNativeVector h r d V t) x-steadyNativeSource h r d V t x) t := by
  let : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩
  have hs := gradientRicciSoliton_pullbackCross (steady_three_soliton h) (r17ThreeEquiv M).symm
  have hp := normalizedSolitonVector_hasDerivAt_all_time (compatibleSteadyFlow h) hs V hr d x t
  have hh := pullbackVector_heat_family (fun t => normalizedSolitonMetric (compatibleSteadyFlow h) r hr t)
    (r17ThreeEquiv M) (normalizedSolitonVector (compatibleSteadyFlow h) r d V)
    (normalizedSolitonSource (compatibleSteadyFlow h) r d V) t x hp
  rwa [compatibleSteadyFlow_metric] at hh

theorem steadyNormalizedSeq_metric_all_time (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M) (i : ℕ) (t : ℝ) :
    ((steadyNormalizedSeq h p x).term i).S.base.metric t =
      scaleMetric ((steadyPointed h p).S.scalar 0 (x i)) (steadyPointed_scalar_pos h p (x i))
        ((r17ThreeFlow h).solution.base.metric (((steadyPointed h p).S.scalar 0 (x i))⁻¹*t)) := by
  change scaleMetric _ (steadyPointed_scalar_pos h p (x i)) ((r17ThreeFlow h).solution.base.metric (0+t/((steadyPointed h p).S.scalar 0 (x i)))) = _
  congr 2
  ring

/-- Genuine normalized fields and their genuine elliptic sources satisfy the
vector PDE after the same CGH maps, at every time, with the source metric. -/
theorem steady_cgh_vector_PDE (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (V : SmoothVectorField M) (d : ℕ → ℝ) (k : ℕ) (t : ℝ) (z : SourceDomain Phi k) :
    let r := ((steadyPointed h p).S.scalar 0 (x (phi k)))⁻¹
    HasDerivAt (fun s => cghVector Phi k (steadyNativeVector (M := M) h r (d k) V s) z)
      (heatVector (sourceMetric Phi hsrc htgt k t)
        (cghVector Phi k (steadyNativeVector (M := M) h r (d k) V t)) z-
          cghVector Phi k (steadyNativeSource (M := M) h r (d k) V t) z) t := by
  dsimp only
  apply cghVector_heat_family Phi hsrc htgt k
  rw [steadyNormalizedSeq_metric_all_time]
  have hh := steadyNativeVector_heat_family h V (((steadyPointed h p).S.scalar 0 (x (phi k)))⁻¹)
    (inv_pos.mpr (steadyPointed_scalar_pos h p (x (phi k))))
    (d k) t (Phi.map k (z : P.M))
  simpa only [inv_inv] using hh

end BryantVerification.VectorTransport
