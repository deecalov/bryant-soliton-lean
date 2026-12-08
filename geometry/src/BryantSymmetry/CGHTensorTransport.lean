import BryantSymmetry.TensorCrossNaturality
import BryantSymmetry.CGHVectorEuclidean

/-! Transport of covariant two-tensor fields to the source domains of Cheeger–Gromov–Hamilton
maps.

The accepted modules transport vector fields to the source domains (`cghVector`,
`cghSupVector`). The same chain of maps is applied to covariant two-tensor fields: the
restriction to the open target of the `k`-th map, the pullback by the diffeomorphism
`sourceTargetDiff Phi k` of the source domain onto the target, and the pullback by the
identity `cghSupEquiv` from the charts with values in `Model 3` to the Euclidean charts.

* `cghTensor`, `cghSupTensor`: the transported tensor field in the Euclidean charts and in
  the charts with values in `Model 3`;
* `cghSupTensor_symm`: symmetric tensor fields are transported to symmetric ones;
* `cghSupTensor_add`, `cghSupTensor_smul`: linearity at each pair of vectors;
* **`cghSupTensor_heat_family`**: a family solving
  `∂_t A = tensorLichnerowiczGen (metric of the term at t) (A t)` at the image point is
  transported to a family solving the tensor heat equation of Part 22 for the metric
  `supMetric (sourceMetric Phi hsrc htgt k t)` of the source domain — the hypothesis `heq`
  of `tensorComponent_jet_bounds_transfer` (Part 30);
* **`cghSupTensor_norm`**: the norm of the transported tensor field with respect to the
  metric of the source domain is the norm of the tensor field at the image point. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.TensorChart
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RSTensor
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.CGHCoordinates
open BryantVerification.VectorTransport BryantVerification.Killing
set_option maxHeartbeats 1200000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold
variable {X : PointedFlowSeq.{u,0,0} (I := I3)} {P : PointedRiemannianManifold.{u,0,0} I3}
  {phi : ℕ → ℕ} (Phi : PointedCGHMaps X P phi)

private local instance termC1 (k : ℕ) : IsManifold I3 1 (X.term (phi k)).M :=
  IsManifold.of_le (n := ∞) (by decide)

/-- The pullback of a covariant two-tensor field through the `k`-th Cheeger–Gromov–Hamilton
map, in the Euclidean charts of the source domain. -/
def cghTensor (k : ℕ) (A : Tensor0SField (I := I3) (M := (X.term (phi k)).M) (n := ∞) 2) :
    Tensor0SField (I := I3) (M := SourceDomain Phi k) (n := ∞) 2 :=
  pullbackTensor02FieldCross (sourceTargetDiff Phi k)
    (restrictOpen0S (I := I3) 2 (V := targetOpen Phi k) A)

/-- The pullback of a covariant two-tensor field through the `k`-th Cheeger–Gromov–Hamilton
map, in the charts of the source domain with values in `Model 3`. -/
def cghSupTensor (k : ℕ) (A : Tensor0SField (I := I3) (M := (X.term (phi k)).M) (n := ∞) 2) :
    Tensor0SField (I := model 3) (M := SourceDomain Phi k) (n := ∞) 2 :=
  pullbackTensor02FieldCross (cghSupEquiv (SourceDomain Phi k)) (cghTensor Phi k A)

/-- The value of the transported tensor field on two vectors. -/
theorem cghSupTensor_apply (k : ℕ)
    (A : Tensor0SField (I := I3) (M := (X.term (phi k)).M) (n := ∞) 2)
    (x : SourceDomain Phi k) (v w : TangentSpace (model 3) x) :
    cghSupTensor Phi k A x (vec2 v w) =
      A (Phi.map k (x : P.M))
        (vec2 (mfderiv I3 I3 (sourceTargetDiff Phi k) x
            (mfderiv (model 3) I3 (cghSupEquiv (SourceDomain Phi k)) x v))
          (mfderiv I3 I3 (sourceTargetDiff Phi k) x
            (mfderiv (model 3) I3 (cghSupEquiv (SourceDomain Phi k)) x w))) := by
  unfold cghSupTensor cghTensor
  rw [pullbackTensorCross_pair, pullbackTensorCross_pair]
  rfl

/-- Symmetric tensor fields are transported to symmetric tensor fields. -/
theorem cghSupTensor_symm (k : ℕ)
    (A : Tensor0SField (I := I3) (M := (X.term (phi k)).M) (n := ∞) 2)
    (hA : ∀ (y : (X.term (phi k)).M) (v w : TangentSpace I3 y),
      A y (vec2 v w) = A y (vec2 w v))
    (x : SourceDomain Phi k) (v w : TangentSpace (model 3) x) :
    cghSupTensor Phi k A x (vec2 v w) = cghSupTensor Phi k A x (vec2 w v) := by
  rw [cghSupTensor_apply, cghSupTensor_apply]
  exact hA _ _ _

theorem cghSupTensor_add (k : ℕ)
    (A B : Tensor0SField (I := I3) (M := (X.term (phi k)).M) (n := ∞) 2)
    (x : SourceDomain Phi k) (v w : TangentSpace (model 3) x) :
    cghSupTensor Phi k (A + B) x (vec2 v w) =
      cghSupTensor Phi k A x (vec2 v w) + cghSupTensor Phi k B x (vec2 v w) := by
  rw [cghSupTensor_apply, cghSupTensor_apply, cghSupTensor_apply]
  rfl

theorem cghSupTensor_smul (k : ℕ) (c : ℝ)
    (A : Tensor0SField (I := I3) (M := (X.term (phi k)).M) (n := ∞) 2)
    (x : SourceDomain Phi k) (v w : TangentSpace (model 3) x) :
    cghSupTensor Phi k (c • A) x (vec2 v w) = c * cghSupTensor Phi k A x (vec2 v w) := by
  rw [cghSupTensor_apply, cghSupTensor_apply]
  rfl

/-- **The tensor heat equation on the source domain.** -/
theorem cghSupTensor_heat_family (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (k : ℕ) (A : ℝ → Tensor0SField (I := I3) (M := (X.term (phi k)).M) (n := ∞) 2) (t : ℝ)
    (x : SourceDomain Phi k)
    (h : ∀ v w : TangentSpace I3 (Phi.map k (x : P.M)),
      HasDerivAt (fun s => A s (Phi.map k (x : P.M)) (vec2 v w))
        (tensorLichnerowiczGen ((X.term (phi k)).S.base.metric t) (A t)
          (Phi.map k (x : P.M)) v w) t)
    (v w : TangentSpace (model 3) x) :
    HasDerivAt (fun s => cghSupTensor Phi k (A s) x (vec2 v w))
      (tensorLichnerowiczAt (supMetric (sourceMetric Phi hsrc htgt k t))
        (cghSupTensor Phi k (A t)) x v w) t := by
  rw [tensorLichnerowiczAt_eq_gen]
  have h1 := fun v w => tensor_heat_restrictOpen (fun s => (X.term (phi k)).S.base.metric s) A
    (targetOpen Phi k) (t := t) (x := sourceTargetDiff Phi k x) h v w
  have h2 := fun v w => tensor_heat_pullbackCross
    (fun s => ((X.term (phi k)).S.base.metric s).restrictOpen (targetOpen Phi k))
    (fun s => restrictOpen0S (I := I3) 2 (V := targetOpen Phi k) (A s))
    (sourceTargetDiff Phi k) (t := t) (x := x) h1 v w
  simp only [← sourceMetric_eq_vector_pullback Phi hsrc htgt k t] at h2
  exact tensor_heat_pullbackCross (fun s => sourceMetric Phi hsrc htgt k s)
    (fun s => cghTensor Phi k (A s)) (cghSupEquiv (SourceDomain Phi k)) (t := t) (x := x) h2 v w

/-- **The norm of the transported tensor field.** -/
theorem cghSupTensor_norm (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (k : ℕ) (A : Tensor0SField (I := I3) (M := (X.term (phi k)).M) (n := ∞) 2) (t : ℝ)
    (x : SourceDomain Phi k) :
    metricTensorNorm (supMetric (sourceMetric Phi hsrc htgt k t)) (cghSupTensor Phi k A) x =
      metricTensorNorm ((X.term (phi k)).S.base.metric t) A (Phi.map k (x : P.M)) := by
  have : SigmaCompactSpace (SourceDomain Phi k) := sourceDomSigmaOf Phi k (hsrc k)
  unfold cghSupTensor supMetric
  rw [metricTensorNorm_pullbackCross, sourceMetric_eq_vector_pullback, cghTensor,
    metricTensorNorm_pullbackCross, metricTensorNorm_restrictOpen]
  rfl

end BryantVerification.TensorChart
