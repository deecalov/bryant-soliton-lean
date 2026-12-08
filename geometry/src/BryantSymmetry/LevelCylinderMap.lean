import BryantSymmetry.CylinderLevelTransfer
import BryantSymmetry.LimitTensorField
import BryantSymmetry.CGHAxisParallel

/-! The map of the model cylinder onto a manifold identified with the scalar-one shrinking
cylinder, in the level normalization.

Let `N` be a manifold with Euclidean charts, `q` a metric on it and `e` a diffeomorphism of
the model cylinder onto `N` with `e^* q` the scalar-one shrinking cylinder metric at the time
`t` (the limit manifold of the accepted data with a limit metric `co.gInf t`). The tensor
fields of Part 36 live on `N` with the charts with values in `Model 3`, and the metric there
is `supMetric q`.

* `supCylinderMap e`: `e` as a diffeomorphism onto `N` with the charts with values in
  `Model 3`; `supCylinderMap_pullback`: the pullback of `supMetric q` by it is `e^* q`;
  `supCylinderMap_mfderiv`: its differential is that of `e`;
* `levelCylinderMap e c`: the axial scaling by `√c` followed by `supCylinderMap e`;
* **`levelCylinderMap_metric`**: if `1 - t = c (1 - s)`, the pullback of
  `c⁻¹ supMetric q` by `levelCylinderMap e c` is the shrinking cylinder metric
  `2 (1 - s) round + dz²` of Part 21 at the time `s`;
* `levelCylinderMap_axis`: the image of the axial field under the level map is the image
  under `e` of `√c` times the axial vector;
* `covDeriv_one_eq_zero_of_frame`: a covariant derivative along a vector which vanishes on
  all pairs of coordinate vectors of a chart vanishes on all pairs of vectors. -/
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
open BryantVerification.CGHCoordinates BryantVerification.CylinderTensor
open BryantVerification.CylinderVector BryantVerification.Angular
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩
local notation "Cyl" => SpatialNeckCylinder
local notation "Ic" => SpatialNeckCylinderModel
local notation "e₃" => localModelBasis
attribute [local instance] cghSupCharted cghSup_isManifold

section Model3
variable {N : Type*} [TopologicalSpace N] [ChartedSpace (Model 3) N]
  [IsManifold (model 3) ∞ N] [T2Space N]

/-- **A covariant derivative along a vector which vanishes on the pairs of coordinate vectors
of a chart vanishes on all pairs of vectors.** -/
theorem covDeriv_one_eq_zero_of_frame (q : SmoothRiemannianMetric (model 3) N)
    (T : Tensor0SField (I := model 3) (M := N) (n := ∞) 2) (α : N) {x : N}
    (hx : x ∈ (trivializationAt (Model 3) (TangentSpace (model 3)) α).baseSet)
    (Z : TangentSpace (model 3) x)
    (h0 : ∀ a b : Fin 3, covDerivOfField q T 1 x
      (Fin.cons Z (vec2 (trivFromE (model 3) α x (e₃ a)) (trivFromE (model 3) α x (e₃ b))) :
        Fin 3 → TangentSpace (model 3) x) = 0)
    (v w : TangentSpace (model 3) x) :
    covDerivOfField q T 1 x (Fin.cons Z (vec2 v w) : Fin 3 → TangentSpace (model 3) x) = 0 := by
  -- the two-tensor obtained by fixing the first slot (the tangent spaces carry no norm here,
  -- so it is assembled from the multilinear map and the continuity of the evaluation)
  let T2 : Tensor0SSpace 2 (model 3) x :=
    { toMultilinearMap := (covDerivOfField q T 1 x).toMultilinearMap.curryLeft Z
      cont := (covDerivOfField q T 1 x).cont.comp (continuous_pi fun i => by
        refine Fin.cases ?_ (fun j => ?_) i
        · exact continuous_const
        · exact continuous_apply j) }
  have hT2 : ∀ u : Fin 2 → TangentSpace (model 3) x,
      T2 u = covDerivOfField q T 1 x (Fin.cons Z u) := fun u => rfl
  have hsum := tensor_eq_sum_frame (I := model 3) (Pi.basisFun ℝ (Fin 3)) α hx T2 v w
  rw [← hT2, hsum]
  refine Finset.sum_eq_zero fun ij _ => ?_
  rw [hT2, basisFun_eq_localModelBasis, basisFun_eq_localModelBasis, h0, zero_mul]

end Model3

section LevelMap
variable {N : Type u} [TopologicalSpace N] [ChartedSpace (EuclideanSpace ℝ (Fin 3)) N]
  [IsManifold (𝓡 3) ∞ N] [T2Space N]

/-- The identification of the model cylinder with `N`, into the charts with values in
`Model 3`. -/
def supCylinderMap (e : Cyl ≃ₘ⟮Ic, 𝓡 3⟯ N) : Cyl ≃ₘ⟮Ic, model 3⟯ N :=
  e.trans (cghSupEquiv N).symm

omit [T2Space N] in
theorem supCylinderMap_apply (e : Cyl ≃ₘ⟮Ic, 𝓡 3⟯ N) (x : Cyl) : supCylinderMap e x = e x := rfl

/-- The pullback of `supMetric q` by the identification is the pullback of `q`. -/
theorem supCylinderMap_pullback (q : SmoothRiemannianMetric (𝓡 3) N) (e : Cyl ≃ₘ⟮Ic, 𝓡 3⟯ N) :
    Diffeomorph.pullbackMetricCross (supMetric q) (supCylinderMap e) =
      Diffeomorph.pullbackMetricCross q e := by
  have he : (supCylinderMap e).trans (cghSupEquiv N) = e := by
    apply _root_.Diffeomorph.ext
    intro x
    rfl
  unfold supMetric
  rw [Diffeomorph.pullbackMetricCross_trans, he]

omit [T2Space N] in
/-- The differential of the identification in the two families of charts. -/
theorem supCylinderMap_mfderiv (e : Cyl ≃ₘ⟮Ic, 𝓡 3⟯ N) (u : Cyl) (V : TangentSpace Ic u) :
    r17EuclideanEquiv (mfderiv Ic (model 3) (supCylinderMap e) u V) = mfderiv Ic (𝓡 3) e u V := by
  have hd := mfderiv_comp u ((cghSupEquiv N).contMDiff.mdifferentiableAt (by simp))
    ((supCylinderMap e).contMDiff.mdifferentiableAt (by simp))
  rw [cghSupEquiv_mfderiv] at hd
  have hfun : ((cghSupEquiv N : N → N) ∘ (supCylinderMap e : Cyl → N)) = (e : Cyl → N) := rfl
  rw [hfun] at hd
  rw [hd]
  rfl

/-- **The level map**: the axial scaling by `√c` followed by the identification. -/
def levelCylinderMap (e : Cyl ≃ₘ⟮Ic, 𝓡 3⟯ N) (c : ℝ) (hc : 0 < c) : Cyl ≃ₘ⟮Ic, model 3⟯ N :=
  (cylinderAxialScale (Real.sqrt c) (Real.sqrt_pos.mpr hc).ne').trans (supCylinderMap e)

omit [T2Space N] in
theorem levelCylinderMap_apply (e : Cyl ≃ₘ⟮Ic, 𝓡 3⟯ N) (c : ℝ) (hc : 0 < c) (x : Cyl) :
    levelCylinderMap e c hc x = e (x.1, Real.sqrt c * x.2) := rfl

/-- **The metric of the level normalization on the model cylinder.** If `e^* q` is the
scalar-one shrinking cylinder at the time `t` and `1 - t = c (1 - s)`, then the pullback of
`c⁻¹ supMetric q` by the level map is the shrinking cylinder metric at the time `s`. -/
theorem levelCylinderMap_metric (q : SmoothRiemannianMetric (𝓡 3) N) (e : Cyl ≃ₘ⟮Ic, 𝓡 3⟯ N)
    {c s t : ℝ} (hc : 0 < c) (hs : s < 1) (ht : t < 1)
    (hq : Diffeomorph.pullbackMetricCross q e = scalarOneShrinkingCylinderMetric t ht)
    (hts : 1 - t = c*(1-s)) :
    Diffeomorph.pullbackMetricCross (scaleMetric c⁻¹ (inv_pos.mpr hc) (supMetric q))
        (levelCylinderMap e c hc) = shrinkingCylinderMetric s hs := by
  have hsq : Real.sqrt c * Real.sqrt c = c := Real.mul_self_sqrt hc.le
  unfold levelCylinderMap
  rw [Diffeomorph.pullbackMetricCross_scaleMetric, ← Diffeomorph.pullbackMetricCross_trans,
    supCylinderMap_pullback, hq]
  apply SmoothRiemannianMetric.ext_inner
  rintro ⟨y, z⟩ ⟨v, a⟩ ⟨w, b⟩
  rw [scaleMetric_inner, Diffeomorph.pullbackMetricCross_inner, cylinderAxialScale_mfderiv,
    cylinderAxialScale_mfderiv]
  change c⁻¹ * (scalarOneShrinkingCylinderMetric t ht).inner (y, Real.sqrt c * z)
    (v, Real.sqrt c * a) (w, Real.sqrt c * b) =
    (cylinderMetric (scaleMetric (2*(1-s)) (by linarith) roundAngularMetric)).inner (y, z)
      (v, a) (w, b)
  rw [scalarOneShrinkingCylinderMetric_inner, cylinderMetric_inner, scaleMetric_inner, hts]
  have h1 : Real.sqrt c * a * (Real.sqrt c * b) = c*(a*b) := by
    calc Real.sqrt c * a * (Real.sqrt c * b) = (Real.sqrt c * Real.sqrt c)*(a*b) := by ring
      _ = c*(a*b) := by rw [hsq]
  rw [h1]
  have hcne : c ≠ 0 := hc.ne'
  field_simp

omit [T2Space N] in
/-- **The image of the axial field under the level map.** -/
theorem levelCylinderMap_axis (e : Cyl ≃ₘ⟮Ic, 𝓡 3⟯ N) (c : ℝ) (hc : 0 < c) (x : Cyl) :
    r17EuclideanEquiv (mfderiv Ic (model 3) (levelCylinderMap e c hc) x (axisSection x)) =
      mfderiv Ic (𝓡 3) e (x.1, Real.sqrt c * x.2)
        ((0, Real.sqrt c) : TangentSpace Ic (x.1, Real.sqrt c * x.2)) := by
  have hd := mfderiv_comp x ((supCylinderMap e).contMDiff.mdifferentiableAt (by simp))
    ((cylinderAxialScale (Real.sqrt c) (Real.sqrt_pos.mpr hc).ne').contMDiff.mdifferentiableAt
      (by simp))
  have hfun : ((supCylinderMap e : Cyl → N) ∘
      (cylinderAxialScale (Real.sqrt c) (Real.sqrt_pos.mpr hc).ne' : Cyl → Cyl)) =
      (levelCylinderMap e c hc : Cyl → N) := rfl
  rw [hfun] at hd
  rw [hd]
  change r17EuclideanEquiv (mfderiv Ic (model 3) (supCylinderMap e)
    (cylinderAxialScale (Real.sqrt c) (Real.sqrt_pos.mpr hc).ne' x)
    (mfderiv Ic Ic (cylinderAxialScale (Real.sqrt c) (Real.sqrt_pos.mpr hc).ne') x
      (axisSection x))) = _
  rw [supCylinderMap_mfderiv, cylinderAxialScale_mfderiv, axisSection_apply]
  simp only [mul_one]
  rfl

end LevelMap

end BryantVerification.TensorChart
