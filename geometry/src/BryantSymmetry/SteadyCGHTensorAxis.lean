import BryantSymmetry.SteadyCGHTensor
import BryantSymmetry.TensorAxisNaturality
import BryantSymmetry.SteadyCGHAxis

/-! The static equation along the axis for the transported soliton tensors.

The axis equation of Part 37 (`parabolicSolitonTensor_axisDefect`) is transported to the
source domains of Cheeger–Gromov–Hamilton maps of the accepted sequence
`steadyNormalizedSeq h p x`, with the accepted axis fields `steadyCGHAxis` of the vector
branch:

* `tensorSequenceFlow_axis`: the normalized axis of the flow of Part 20 is that of the flow
  conjugated from the Euclidean charts;
* `steadyNativeTensor_axisDefect`: the axis equation of the soliton tensor in the Euclidean
  charts, with the axis `steadyNativeAxis`;
* **`steady_cgh_tensor_axisDefect`**: on the source domain of the `k`-th map, with
  `r = (metricScalarAt g (x (phi k)))⁻¹`,
  `tensorAxisDefect (supMetric (sourceMetric …  k t)) (cghSupTensor Phi k (steadyNativeTensor h r H t)) (√r)⁻¹ z (steadyCGHAxis h p x Phi k t z) v w = 0`:
  the covariant derivative of the transported tensor along the transported axis is
  `-(√r)⁻¹ = -√R(x (phi k))` times the Lichnerowicz Laplacian plus the Ricci terms. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.TensorChart
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Metric DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RSTensor
open DifferentialGeometry.Tensor.Coordinates
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.EternalFlow
open BryantVerification.VectorTransport BryantVerification.Killing
open BryantVerification.ParabolicJets BryantVerification.ParabolicLp
open BryantVerification.CGHCoordinates
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}
local notation "T₂" => Tensor0SField (I := model 3) (M := M) (n := ∞) 2
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2

section Native
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

omit [SigmaCompactSpace M] in
private theorem reindex_axis {g' : SmoothRiemannianMetric (model 3) M}
    {f' : C^∞⟮model 3,M;ℝ⟯} (hg : g' = g) (hf : f' = f) (F : EternalRicciFlow g' f')
    (r t : ℝ) :
    normalizedSolitonAxis (show EternalRicciFlow g f by rwa [hg,hf] at F) r t =
      normalizedSolitonAxis F r t := by
  subst g; subst f; rfl

/-- The normalized axis of the flow of Part 20 is that of the flow conjugated from the
Euclidean charts. -/
theorem tensorSequenceFlow_axis (h : SteadyNoncollapsed3 g f κ) (r t : ℝ) :
    normalizedSolitonAxis (tensorSequenceFlow h) r t =
      normalizedSolitonAxis (compatibleSteadyFlow h) r t :=
  reindex_axis compatibleSteadyMetric_eq compatibleSteadyPotential_eq (compatibleSteadyFlow h) r t

/-- **The axis equation of the soliton tensor in the Euclidean charts.** -/
theorem steadyNativeTensor_axisDefect (h : SteadyNoncollapsed3 g f κ) (H : T₂)
    (hH : tensorDriftField g f H = 0) (r : ℝ) (hr : 0 < r) (t : ℝ) (x : M)
    (v w : TangentSpace I3 x) :
    tensorAxisDefect
      (scaleMetric r⁻¹ (inv_pos.mpr hr) ((r17ThreeFlow h).solution.base.metric (r*t)))
      (steadyNativeTensor h r H t) (Real.sqrt r)⁻¹ x (steadyNativeAxis h r t x) v w = 0 := by
  rw [← tensorSequenceFlow_native_metric h r hr t]
  unfold steadyNativeTensor
  rw [tensorAxisDefect_pullbackCross]
  have hax : mfderiv I3 (model 3) (r17ThreeEquiv M) x (steadyNativeAxis h r t x) =
      normalizedSolitonAxis (tensorSequenceFlow h) r t (r17ThreeEquiv M x) := by
    unfold steadyNativeAxis
    rw [pullbackVector_transport, ← tensorSequenceFlow_axis h r t]
  rw [hax]
  exact parabolicSolitonTensor_axisDefect (tensorSequenceFlow h) H hH hr t _ _ _

end Native

section CGH
attribute [local instance] cghSupCharted cghSup_isManifold
variable (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
  {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
  (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)

/-- **The axis equation of the transported soliton tensors on the source domains**, with the
accepted axis fields of the vector branch. -/
theorem steady_cgh_tensor_axisDefect (hsrc : SourceIsSigmaCompact Phi)
    (htgt : TargetIsSigmaCompact Phi) (H : T₂) (hH : tensorDriftField g f H = 0) (k : ℕ) (t : ℝ)
    (z : SourceDomain Phi k) (v w : TangentSpace (model 3) z) :
    let r := (metricScalarAt g (x (phi k)))⁻¹
    tensorAxisDefect (supMetric (sourceMetric Phi hsrc htgt k t))
      (cghSupTensor Phi k (steadyNativeTensor (M := M) h r H t)) (Real.sqrt r)⁻¹ z
      (steadyCGHAxis h p x Phi k t z) v w = 0 := by
  dsimp only
  unfold steadyCGHAxis
  rw [← steadyPointed_scalar h p (x (phi k))]
  unfold cghSupTensor supMetric cghSupVector
  rw [tensorAxisDefect_pullbackCross, pullbackVector_transport,
    sourceMetric_eq_vector_pullback Phi hsrc htgt k t]
  unfold cghTensor cghVector
  rw [tensorAxisDefect_pullbackCross, pullbackVector_transport, tensorAxisDefect_restrictOpen]
  rw [show ∀ (U : VectorSection I3 ((steadyNormalizedSeq h p x).term (phi k)).M)
      (q : TargetDomain Phi k), openVector (targetOpen Phi k) U q = U (q : _) from
    fun U q => restrictOpenTangentSection_apply _ _ _, steadyNormalizedSeq_metric_all_time]
  have hh := steadyNativeTensor_axisDefect h H hH _
    (inv_pos.mpr (steadyPointed_scalar_pos h p (x (phi k)))) t
  simp only [inv_inv] at hh
  exact hh _ _ _

end CGH

end BryantVerification.TensorChart
