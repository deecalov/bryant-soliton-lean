import BryantSymmetry.SteadyCGHTensor
import BryantSymmetry.CGHAxisEnergy

/-! The norm of a kernel tensor minus a multiple of the Ricci tensor on the source domains of
the accepted Cheeger–Gromov–Hamilton maps.

The transport of Part 32 (`steadyNativeTensor`, `cghSupTensor`) is linear, and the Ricci
tensor is natural and invariant under scaling. Hence subtracting a multiple of the Ricci
tensor of the source metric from the transported tensor is the transport of the tensor minus
a multiple of the Ricci tensor of the soliton:

* `steadyNativeTensor_ricci_sub`: in the Euclidean charts,
  `steadyNativeTensor h r (H - (r β) Ric g) t = steadyNativeTensor h r H t - β Ric(g_r(t))`
  on every pair of vectors, `g_r(t) = r⁻¹ (flow (r t))`;
* `cghSup_ricci`: the Ricci tensor of the source metric `supMetric (sourceMetric …)` is the
  Ricci tensor of the metric of the term at the image point, on the transported vectors;
* `steady_cgh_ricci_subtracted`: the identity of tensor fields on the source domain;
* **`steady_cgh_ricci_subtracted_norm`**: the norm, in the source metric, of the transported
  tensor minus `β` times the Ricci tensor of the source metric is the norm on the soliton of
  `H - (r β) Ric g` at the flowed image point, `r = R(x (phi k))⁻¹`. -/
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

/-- **The soliton tensor of a kernel tensor minus a multiple of the Ricci tensor, in the
Euclidean charts.** -/
theorem steadyNativeTensor_ricci_sub (h : SteadyNoncollapsed3 g f κ) (H : T₂) (r : ℝ)
    (hr : 0 < r) (β t : ℝ) (x : M) (v w : TangentSpace I3 x) :
    steadyNativeTensor h r (H - (r*β) • metricRicci g) t x (vec2 v w) =
      steadyNativeTensor h r H t x (vec2 v w) -
        β * ricciTensor (scaleMetric r⁻¹ (inv_pos.mpr hr)
          ((r17ThreeFlow h).solution.base.metric (r*t))) x v w := by
  rw [← tensorSequenceFlow_native_metric h r hr t, ricciTensor_pullbackMetricCross]
  unfold steadyNativeTensor
  rw [pullbackTensorCross_pair, pullbackTensorCross_pair,
    ← parabolicSolitonTensor_ricci_difference (tensorSequenceFlow h) hr H β t]
  change _ - β * metricRicci (normalizedSolitonMetric (tensorSequenceFlow h) r hr t) _
    (vec2 _ _) = _
  rw [metricRicci_apply, metricRicciAt_apply_eq_ricciTensor]
  rfl

end Native

section CGH
attribute [local instance] cghSupCharted cghSup_isManifold

/-- **The Ricci tensor of the source metric is the Ricci tensor of the term at the image
point, on the transported vectors.** -/
theorem cghSup_ricci {X : PointedFlowSeq.{u,0,0} (I := I3)}
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ} (Phi : PointedCGHMaps X P phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi) (k : ℕ) (t : ℝ)
    (z : SourceDomain Phi k) (v w : TangentSpace (model 3) z) :
    ricciTensor (supMetric (sourceMetric Phi hsrc htgt k t)) z v w =
      ricciTensor ((X.term (phi k)).S.base.metric t) (Phi.map k (z : P.M))
        (mfderiv I3 I3 (sourceTargetDiff Phi k) z
          (mfderiv (model 3) I3 (cghSupEquiv (SourceDomain Phi k)) z v))
        (mfderiv I3 I3 (sourceTargetDiff Phi k) z
          (mfderiv (model 3) I3 (cghSupEquiv (SourceDomain Phi k)) z w)) := by
  unfold supMetric
  rw [ricciTensor_cross, sourceMetric_eq_vector_pullback, ricciTensor_cross,
    DifferentialGeometry.Geometry.Curvature.ricciTensor_restrictOpen]
  simp only [mfderiv_subtype_val_apply]
  rfl

variable (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
  {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
  (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)

/-- **Subtracting a multiple of the Ricci tensor of the source metric from the transported
tensor is the transport of the tensor minus a multiple of the Ricci tensor of the
soliton.** -/
theorem steady_cgh_ricci_subtracted (hsrc : SourceIsSigmaCompact Phi)
    (htgt : TargetIsSigmaCompact Phi) (H : T₂) (k : ℕ) (t β : ℝ) :
    let r := (metricScalarAt g (x (phi k)))⁻¹
    cghSupTensor Phi k (steadyNativeTensor (M := M) h r H t) -
        β • metricRicci (supMetric (sourceMetric Phi hsrc htgt k t)) =
      cghSupTensor Phi k (steadyNativeTensor (M := M) h r (H - (r*β) • metricRicci g) t) := by
  dsimp only
  rw [← steadyPointed_scalar h p (x (phi k))]
  apply DFunLike.ext
  intro z
  apply ContinuousMultilinearMap.ext
  intro v
  have hv : v = vec2 (v 0) (v 1) := by
    funext j
    fin_cases j <;> rfl
  rw [hv]
  have h3 := steadyNativeTensor_ricci_sub h H _
    (inv_pos.mpr (steadyPointed_scalar_pos h p (x (phi k)))) β t (Phi.map k (z : P.M))
    (mfderiv I3 I3 (sourceTargetDiff Phi k) z
      (mfderiv (model 3) I3 (cghSupEquiv (SourceDomain Phi k)) z (v 0)))
    (mfderiv I3 I3 (sourceTargetDiff Phi k) z
      (mfderiv (model 3) I3 (cghSupEquiv (SourceDomain Phi k)) z (v 1)))
  have h4 := cghSup_ricci Phi hsrc htgt k t z (v 0) (v 1)
  rw [steadyNormalizedSeq_metric_all_time] at h4
  simp only [inv_inv] at h3
  change cghSupTensor Phi k _ z (vec2 (v 0) (v 1)) -
      β * metricRicci (supMetric (sourceMetric Phi hsrc htgt k t)) z (vec2 (v 0) (v 1)) = _
  rw [cghSupTensor_apply, cghSupTensor_apply, metricRicci_apply,
    metricRicciAt_apply_eq_ricciTensor, h4]
  exact h3.symm

/-- **The norm of the transported tensor minus a multiple of the Ricci tensor of the source
metric** is the norm on the soliton of the tensor minus the corresponding multiple of the
Ricci tensor, at the flowed image point. -/
theorem steady_cgh_ricci_subtracted_norm (hsrc : SourceIsSigmaCompact Phi)
    (htgt : TargetIsSigmaCompact Phi) (H : T₂) (k : ℕ) (t β : ℝ) (z : SourceDomain Phi k) :
    let r := (metricScalarAt g (x (phi k)))⁻¹
    metricTensorNorm (supMetric (sourceMetric Phi hsrc htgt k t))
        (cghSupTensor Phi k (steadyNativeTensor (M := M) h r H t) -
          β • metricRicci (supMetric (sourceMetric Phi hsrc htgt k t))) z =
      metricTensorNorm g (H - (r*β) • metricRicci g)
        ((tensorSequenceFlow h).phi (r*t) (Phi.map k (z : P.M))) := by
  dsimp only
  have h1 := steady_cgh_ricci_subtracted h p x Phi hsrc htgt H k t β
  dsimp only at h1
  rw [h1]
  exact steady_cgh_tensor_norm h p x Phi hsrc htgt _ k t z

end CGH

end BryantVerification.TensorChart
