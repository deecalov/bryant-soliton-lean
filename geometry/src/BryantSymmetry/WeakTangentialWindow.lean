import BryantSymmetry.CylinderWindowEstimate
import BryantSymmetry.WeakScalarODE
import BryantSymmetry.VectorHeatRealization

/-! The tangential bound on a window for a field that is only weakly a solution.

`shrinking_vector_tangential_window` needs a family of tangent fields that is jointly smooth
and solves the split vector equation classically. A limit of rescaled fields is only
continuous and satisfies the equation in the weak sense. This module proves the same bound
for such a field, with no classical equation and no joint smoothness.

* A tangent field `W` on the sphere with continuous pairings against smooth fields and a
  bounded norm defines a bounded functional `S ↦ ∫ ⟨W, S♯⟩` on smooth `(0,1)`-tensors. Its
  Riesz vector `roughClass` is the `L²` class of `W` in the abstract completion `TensorL2`.
* If that class is the class of a smooth tensor `S`, then `W = S♯` at every point: the
  difference pairs to zero with every smooth field, and the Riemannian measure is positive
  on open sets.
* The eigen-coefficients `t ↦ ∫ ⟨W t, eᵢ♯⟩` of a weak solution are continuous and solve the
  linear ODE weakly, hence are explicit (`weak_scalar_ode`). So the class of `W t` is the
  shifted heat output of the class of `W (1/4)`, which has a smooth representative with a
  pointwise bound (`angularHeat_exists_smooth_bounded`), and `W t` equals it pointwise.
* The same argument in the time of an ancient limit, on the window `(1-λ, 0)`, gives the gain
  `(1-s)/λ` (`weak_vector_tangential_limit_window`). -/
noncomputable section
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology RealInnerProductSpace InnerProductSpace
namespace BryantVerification.CylinderVector
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Analysis.Elliptic DifferentialGeometry.Integral.L2
open DifferentialGeometry.Analysis.Spectral
open DifferentialGeometry.Analysis.Parabolic.TensorHeatEquation
open DifferentialGeometry.Analysis.Parabolic.TensorSpectral (eigenvectorSmooth eigenvectorSmooth_toL2
  tensorResolventHilbertEigenbasisSigma tensorResolventHilbertEigenbasisSigma_apply)
open DifferentialGeometry.Integral.DivergenceTheorem
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.Angular BryantVerification.CylinderHeat BryantVerification.ParabolicLp

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩
private local instance : MeasurableSpace SpatialNeckSphere := borel SpatialNeckSphere
private local instance : BorelSpace SpatialNeckSphere := ⟨rfl⟩
private local instance : ∀ y : SpatialNeckSphere, NormedAddCommGroup (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (EuclideanSpace ℝ (Fin 2)))
private local instance : ∀ y : SpatialNeckSphere, NormedSpace ℝ (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (EuclideanSpace ℝ (Fin 2)))

/-! ### The sharp of a smooth `(0,1)`-tensor is linear in the tensor -/

theorem tensorSharp_add' (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (S T : SmoothCcTensor g 0 1) (x : SpatialNeckSphere) :
    tensorSharp g (S+T) x = tensorSharp g S x + tensorSharp g T x := by
  rw [tensorSharp_inverse, tensorSharp_inverse, tensorSharp_inverse, ← map_add]
  rfl

theorem tensorSharp_smul' (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (c : ℝ) (S : SmoothCcTensor g 0 1) (x : SpatialNeckSphere) :
    tensorSharp g (c • S) x = c • tensorSharp g S x := by
  rw [tensorSharp_inverse, tensorSharp_inverse, ← map_smul]
  rfl

/-- The fibre norm of a smooth `(0,1)`-tensor is the metric norm of its sharp. -/
theorem sharp_fiber_norm (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (S : SmoothCcTensor g 0 1) (x : SpatialNeckSphere) :
    riemannianFiberNormSq g 0 1 x (S.toSection x) =
      g.inner x (tensorSharp g S x) (tensorSharp g S x) := by
  rw [riemannianFiberNormSq_eq_tensorInnerPointwise]
  change tensorInnerPointwise g 0 1 x (S.toFun x) (S.toFun x) = _
  rw [tensor_pointwise_sharp_pair]

/-! ### Rough tangent fields and their `L²` class -/

/-- A tangent field on the sphere with no regularity built in. -/
abbrev RoughSphereVector : Type := (y : SpatialNeckSphere) → TangentSpace (𝓡 2) y

/-- Weak continuity: the pairing with every smooth field is continuous. -/
def WeaklyContinuousField (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (W : RoughSphereVector) : Prop :=
  ∀ Y : SphereVector, Continuous fun x => g.inner x (W x) (Y x)

theorem smooth_weaklyContinuous (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (W : SphereVector) : WeaklyContinuousField g (fun x => W x) :=
  fun Y => (Metric.contMDiff_metric_inner g W Y).continuous

theorem WeaklyContinuousField.integrable {g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere}
    {W : RoughSphereVector} (hW : WeaklyContinuousField g W) (Y : SphereVector) :
    Integrable (fun x => g.inner x (W x) (Y x))
      (DifferentialGeometry.Integral.Measure.riemannianVolumeMeasure
        (I := 𝓡 2) (M := SpatialNeckSphere) g) :=
  (hW Y).integrable_of_hasCompactSupport_riemannianVolumeMeasure g
    (HasCompactSupport.of_compactSpace _)

/-- The pairing of a rough field with a smooth `(0,1)`-tensor. -/
def roughPairing (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (W : RoughSphereVector) (S : SmoothCcTensor g 0 1) : ℝ :=
  ∫ x, g.inner x (W x) (tensorSharp g S x)
    ∂(DifferentialGeometry.Integral.Measure.riemannianVolumeMeasure
      (I := 𝓡 2) (M := SpatialNeckSphere) g)

/-- The pairing as a linear functional on smooth tensors. -/
def roughPairingLinear (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (W : RoughSphereVector) (hW : WeaklyContinuousField g W) :
    SmoothCcTensor g 0 1 →ₗ[ℝ] ℝ where
  toFun := roughPairing g W
  map_add' S T := by
    unfold roughPairing
    rw [← integral_add (hW.integrable _) (hW.integrable _)]
    apply integral_congr_ae
    refine Filter.Eventually.of_forall (fun x => ?_)
    change g.inner x (W x) (tensorSharp g (S+T) x) =
      g.inner x (W x) (tensorSharp g S x) + g.inner x (W x) (tensorSharp g T x)
    rw [tensorSharp_add', map_add]
  map_smul' c S := by
    change roughPairing g W (c • S) = c * roughPairing g W S
    unfold roughPairing
    rw [← integral_const_mul]
    apply integral_congr_ae
    refine Filter.Eventually.of_forall (fun x => ?_)
    change g.inner x (W x) (tensorSharp g (c • S) x) = c * g.inner x (W x) (tensorSharp g S x)
    rw [tensorSharp_smul', map_smul, smul_eq_mul]

/-- **Cauchy–Schwarz for the pairing.** No measurability of `|W|²` is used: the pointwise
inequality `2λ⟨W, Y⟩ ≤ |W|² + λ²|Y|²` is integrated against the bound of `|W|²`. -/
theorem roughPairing_sq_le (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (W : RoughSphereVector) (hW : WeaklyContinuousField g W) {B : ℝ}
    (hB : ∀ x, g.inner x (W x) (W x) ≤ B) (S : SmoothCcTensor g 0 1) :
    (roughPairing g W S)^2 ≤
      B*(DifferentialGeometry.Integral.Measure.riemannianVolumeMeasure
        (I := 𝓡 2) (M := SpatialNeckSphere) g).real univ*‖(S : TensorL2 0 1 g)‖^2 := by
  let μ := DifferentialGeometry.Integral.Measure.riemannianVolumeMeasure
    (I := 𝓡 2) (M := SpatialNeckSphere) g
  have hμ : IsFiniteMeasure μ :=
    DifferentialGeometry.Integral.Measure.riemannianVolumeMeasure_isFiniteMeasure_of_compactSpace g
  let Y : SphereVector := tensorSharp g S
  have hWY : Integrable (fun x => g.inner x (W x) (Y x)) μ := hW.integrable Y
  have hYY : Integrable (fun x => g.inner x (Y x) (Y x)) μ :=
    (Metric.contMDiff_metric_inner g Y Y).continuous.integrable_of_hasCompactSupport_riemannianVolumeMeasure g
      (HasCompactSupport.of_compactSpace _)
  have hn : ‖(S : TensorL2 0 1 g)‖^2 = ∫ x, g.inner x (Y x) (Y x) ∂μ := by
    rw [← real_inner_self_eq_norm_sq, tensor_l2_sharp_pair]
  have hP : roughPairing g W S = ∫ x, g.inner x (W x) (Y x) ∂μ := rfl
  have key : ∀ lam : ℝ, 2*lam*roughPairing g W S ≤
      B*μ.real univ + lam^2*‖(S : TensorL2 0 1 g)‖^2 := by
    intro lam
    have hpt : ∀ x, 2*lam*g.inner x (W x) (Y x) ≤ B + lam^2*g.inner x (Y x) (Y x) := by
      intro x
      have h0 := metric_inner_self_nonneg g x (W x - lam • Y x)
      have hexp : g.inner x (W x - lam • Y x) (W x - lam • Y x) =
          g.inner x (W x) (W x) - 2*lam*g.inner x (W x) (Y x) +
            lam^2*g.inner x (Y x) (Y x) := by
        simp only [map_sub, map_smul, sub_apply, smul_apply, smul_eq_mul]
        rw [g.symm x (Y x) (W x)]
        ring
      rw [hexp] at h0
      linarith [hB x]
    have hsum : Integrable (fun x => B + lam^2*g.inner x (Y x) (Y x)) μ :=
      (integrable_const B).add (hYY.const_mul (lam^2))
    have hint := integral_mono (hWY.const_mul (2*lam)) hsum hpt
    rw [integral_const_mul, integral_add (integrable_const B) (hYY.const_mul (lam^2)),
      integral_const, integral_const_mul, ← hn, ← hP, smul_eq_mul] at hint
    linarith
  have hn2 : 0 ≤ ‖(S : TensorL2 0 1 g)‖^2 := sq_nonneg _
  rcases hn2.eq_or_lt with hz | hpos
  · -- the norm vanishes: the pairing vanishes
    rw [← hz, mul_zero]
    have hPz : roughPairing g W S = 0 := by
      by_contra hne
      have h := key ((|B*μ.real univ|+1)/roughPairing g W S)
      rw [← hz, mul_zero, add_zero, mul_assoc, div_mul_cancel₀ _ hne] at h
      linarith [le_abs_self (B*μ.real univ), abs_nonneg (B*μ.real univ)]
    rw [hPz]
    norm_num
  · have h := key (roughPairing g W S/‖(S : TensorL2 0 1 g)‖^2)
    have e1 : 2*(roughPairing g W S/‖(S : TensorL2 0 1 g)‖^2)*roughPairing g W S =
        2*((roughPairing g W S)^2/‖(S : TensorL2 0 1 g)‖^2) := by ring
    have e2 : (roughPairing g W S/‖(S : TensorL2 0 1 g)‖^2)^2*‖(S : TensorL2 0 1 g)‖^2 =
        (roughPairing g W S)^2/‖(S : TensorL2 0 1 g)‖^2 := by
      field_simp
    rw [e1, e2] at h
    have h3 : (roughPairing g W S)^2/‖(S : TensorL2 0 1 g)‖^2 ≤ B*μ.real univ := by linarith
    exact (div_le_iff₀ hpos).mp h3

/-- The inclusion of smooth tensors into the completion, as a linear map. -/
def toL2Lin (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere) :
    SmoothCcTensor g 0 1 →ₗ[ℝ] TensorL2 0 1 g :=
  (SmoothCcTensor.toL2 (g := g) (r := 0) (s := 1)).toLinearMap

theorem toL2Lin_apply (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (S : SmoothCcTensor g 0 1) : toL2Lin g S = (S : TensorL2 0 1 g) :=
  SmoothCcTensor.toL2_apply S

theorem denseRange_toL2Lin (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere) :
    DenseRange (toL2Lin g) :=
  SmoothCcTensor.denseRange_toL2 (g := g) (r := 0) (s := 1)

theorem rough_bound_nonneg (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (W : RoughSphereVector) {B : ℝ} (hB : ∀ x, g.inner x (W x) (W x) ≤ B) :
    0 ≤ B*(DifferentialGeometry.Integral.Measure.riemannianVolumeMeasure
      (I := 𝓡 2) (M := SpatialNeckSphere) g).real univ := by
  let p : SpatialNeckSphere := Classical.arbitrary SpatialNeckSphere
  exact mul_nonneg ((metric_inner_self_nonneg g p (W p)).trans (hB p)) measureReal_nonneg

theorem roughPairing_norm_le (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (W : RoughSphereVector) (hW : WeaklyContinuousField g W) {B : ℝ}
    (hB : ∀ x, g.inner x (W x) (W x) ≤ B) (S : SmoothCcTensor g 0 1) :
    ‖roughPairingLinear g W hW S‖ ≤
      Real.sqrt (B*(DifferentialGeometry.Integral.Measure.riemannianVolumeMeasure
        (I := 𝓡 2) (M := SpatialNeckSphere) g).real univ)*‖toL2Lin g S‖ := by
  rw [toL2Lin_apply, Real.norm_eq_abs]
  change |roughPairing g W S| ≤ _
  have h := Real.abs_le_sqrt (roughPairing_sq_le g W hW hB S)
  rw [Real.sqrt_mul (rough_bound_nonneg g W hB), Real.sqrt_sq (norm_nonneg _)] at h
  exact h

/-- **The `L²` class of a weakly continuous bounded field**: the Riesz vector of the pairing,
extended to the completion. -/
def roughClass (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (W : RoughSphereVector) (hW : WeaklyContinuousField g W) : TensorL2 0 1 g :=
  (InnerProductSpace.toDual ℝ (TensorL2 0 1 g)).symm
    ((roughPairingLinear g W hW).extendOfNorm (toL2Lin g))

theorem roughClass_inner (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (W : RoughSphereVector) (hW : WeaklyContinuousField g W) {B : ℝ}
    (hB : ∀ x, g.inner x (W x) (W x) ≤ B) (S : SmoothCcTensor g 0 1) :
    inner ℝ (roughClass g W hW) (S : TensorL2 0 1 g) = roughPairing g W S := by
  unfold roughClass
  rw [InnerProductSpace.toDual_symm_apply]
  have h := LinearMap.extendOfNorm_eq (f := roughPairingLinear g W hW) (e := toL2Lin g)
    (denseRange_toL2Lin g) ⟨_, roughPairing_norm_le g W hW hB⟩ S
  rw [toL2Lin_apply] at h
  exact h

theorem roughClass_norm_sq_le (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (W : RoughSphereVector) (hW : WeaklyContinuousField g W) {B : ℝ}
    (hB : ∀ x, g.inner x (W x) (W x) ≤ B) :
    ‖roughClass g W hW‖^2 ≤
      B*(DifferentialGeometry.Integral.Measure.riemannianVolumeMeasure
        (I := 𝓡 2) (M := SpatialNeckSphere) g).real univ := by
  have h1 : ‖roughClass g W hW‖ = ‖(roughPairingLinear g W hW).extendOfNorm (toL2Lin g)‖ :=
    LinearIsometryEquiv.norm_map _ _
  have h2 := LinearMap.opNorm_extendOfNorm_le (f := roughPairingLinear g W hW) (e := toL2Lin g)
    (denseRange_toL2Lin g) (Real.sqrt_nonneg _) (roughPairing_norm_le g W hW hB)
  rw [← h1] at h2
  have h3 := pow_le_pow_left₀ (norm_nonneg _) h2 2
  rw [Real.sq_sqrt (rough_bound_nonneg g W hB)] at h3
  exact h3

/-- The coefficient of the class against the eigenbasis is the pairing with the smooth
eigen-tensor. -/
theorem roughClass_coeff (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (W : RoughSphereVector) (hW : WeaklyContinuousField g W) {B : ℝ}
    (hB : ∀ x, g.inner x (W x) (W x) ≤ B) (i : TensorEigenIdx g 0 1) :
    inner ℝ (tensorResolventHilbertEigenbasisSigma (tensorResolventL2_isCompactOperator g 0 1) i)
      (roughClass g W hW) = roughPairing g W (eigenvectorSmooth g 0 1 i) := by
  rw [tensorResolventHilbertEigenbasisSigma_apply, ← eigenvectorSmooth_toL2, real_inner_comm]
  exact roughClass_inner g W hW hB _

/-- The class of a smooth field is its class in the completion. -/
theorem roughClass_smooth (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (W : SphereVector) :
    roughClass g (fun x => W x) (smooth_weaklyContinuous g W) =
      (vectorFlatCc g W : TensorL2 0 1 g) := by
  obtain ⟨B, hB⟩ : ∃ B : ℝ, ∀ x, g.inner x (W x) (W x) ≤ B := by
    have hc : Continuous fun x => g.inner x (W x) (W x) :=
      (Metric.contMDiff_metric_inner g W W).continuous
    obtain ⟨x0, _, hx0⟩ := isCompact_univ.exists_isMaxOn univ_nonempty hc.continuousOn
    exact ⟨_, fun x => hx0 (mem_univ x)⟩
  apply ext_inner_right ℝ
  intro V
  refine UniformSpace.Completion.induction_on V ?_ ?_
  · exact isClosed_eq (continuous_const.inner continuous_id) (continuous_const.inner continuous_id)
  · intro S
    rw [roughClass_inner g _ _ hB, tensor_l2_sharp_pair, tensorSharp_flat]
    rfl

/-- **A weakly continuous field whose class is smooth is that smooth field at every point.** -/
theorem rough_eq_sharp_of_class_eq (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (W : RoughSphereVector) (hW : WeaklyContinuousField g W) {B : ℝ}
    (hB : ∀ x, g.inner x (W x) (W x) ≤ B) (S : SmoothCcTensor g 0 1)
    (h : roughClass g W hW = (S : TensorL2 0 1 g)) (p : SpatialNeckSphere) :
    W p = tensorSharp g S p := by
  let μ := DifferentialGeometry.Integral.Measure.riemannianVolumeMeasure
    (I := 𝓡 2) (M := SpatialNeckSphere) g
  have hμ : IsFiniteMeasure μ :=
    DifferentialGeometry.Integral.Measure.riemannianVolumeMeasure_isFiniteMeasure_of_compactSpace g
  have hpos : μ.IsOpenPosMeasure :=
    DifferentialGeometry.Integral.Measure.riemannianVolumeMeasure_isOpenPosMeasure g
  apply SmoothRiemannianMetric.eq_of_inner_eq g
  intro w
  let Y : SphereVector := smoothExtensionTangentSection (I := 𝓡 2) (M := SpatialNeckSphere) p w
  have hYp : Y p = w :=
    DifferentialGeometry.Geometry.Curvature.smoothExtensionTangent_eq (I := 𝓡 2) p w
  let f : SpatialNeckSphere → ℝ := fun x =>
    g.inner x (W x) (Y x) - g.inner x (tensorSharp g S x) (Y x)
  have hf : Continuous f :=
    (hW Y).sub (Metric.contMDiff_metric_inner g (tensorSharp g S) Y).continuous
  have hzero : ∀ ψ : SpatialNeckSphere → ℝ, ContMDiff (𝓡 2) 𝓘(ℝ, ℝ) ∞ ψ →
      HasCompactSupport ψ → ∫ x, ψ x • f x ∂μ = 0 := by
    intro ψ hψ _
    let Z : SphereVector := ⟨fun x => ψ x • Y x, hψ.smul_section Y.contMDiff⟩
    have h1 := roughClass_inner g W hW hB (vectorFlatCc g Z)
    rw [h, tensor_l2_sharp_pair] at h1
    unfold roughPairing at h1
    rw [tensorSharp_flat] at h1
    have hi1 : Integrable (fun x => g.inner x (W x) (Z x)) μ := hW.integrable Z
    have hi2 : Integrable (fun x => g.inner x (tensorSharp g S x) (Z x)) μ :=
      (Metric.contMDiff_metric_inner g (tensorSharp g S) Z).continuous.integrable_of_hasCompactSupport_riemannianVolumeMeasure g
        (HasCompactSupport.of_compactSpace _)
    have hpt : ∀ x, ψ x • f x =
        g.inner x (W x) (Z x) - g.inner x (tensorSharp g S x) (Z x) := by
      intro x
      have e1 : g.inner x (W x) (Z x) = ψ x * g.inner x (W x) (Y x) := by
        change g.inner x (W x) (ψ x • Y x) = _
        rw [map_smul, smul_eq_mul]
      have e2 : g.inner x (tensorSharp g S x) (Z x) =
          ψ x * g.inner x (tensorSharp g S x) (Y x) := by
        change g.inner x (tensorSharp g S x) (ψ x • Y x) = _
        rw [map_smul, smul_eq_mul]
      rw [e1, e2, smul_eq_mul]
      change ψ x * (g.inner x (W x) (Y x) - g.inner x (tensorSharp g S x) (Y x)) = _
      ring
    rw [integral_congr_ae (Filter.Eventually.of_forall hpt), integral_sub hi1 hi2, h1, sub_self]
  have hae := ae_eq_zero_of_integral_contMDiff_smul_eq_zero (𝓡 2) hf.locallyIntegrable hzero
  have hfz : f = fun _ => 0 := Measure.eq_of_ae_eq hae hf continuous_const
  have hp := congrFun hfz p
  change g.inner p (W p) (Y p) - g.inner p (tensorSharp g S p) (Y p) = 0 at hp
  rw [hYp] at hp
  linarith

/-! ### The logarithmic time as an integral -/

theorem cylinderLogTime_hasDerivAt {s : ℝ} (hs : s < 1) :
    HasDerivAt cylinderLogTime (1/(2*(1-s))) s := by
  have h1s : (1:ℝ)-s ≠ 0 := (sub_pos.mpr hs).ne'
  have hp : (4/3:ℝ)*(1-s) ≠ 0 := mul_ne_zero (by norm_num) h1s
  have h1 : HasDerivAt (fun r : ℝ => (4/3:ℝ)*(1-r)) (-(4/3:ℝ)) s := by
    have h := ((hasDerivAt_id s).const_sub 1).const_mul (4/3:ℝ)
    simpa using h
  have h2 := ((h1.log hp).neg).div_const 2
  have h3 : HasDerivAt (fun r : ℝ => -Real.log ((4/3)*(1-r))/2) (1/(2*(1-s))) s := by
    refine h2.congr_deriv ?_
    field_simp
  exact h3

theorem cylinderLogTime_quarter : cylinderLogTime (1/4) = 0 := by
  unfold cylinderLogTime
  rw [show (4/3:ℝ)*(1-1/4) = 1 by norm_num, Real.log_one]
  norm_num

theorem integral_logTime_rate (a : ℝ) {t : ℝ} (ht4 : 1/4 ≤ t) (ht : t < 1) :
    ∫ s in (1/4:ℝ)..t, a/(2*(1-s)) = a*cylinderLogTime t := by
  have hsub : ∀ s ∈ Set.uIcc (1/4:ℝ) t, s < 1 := by
    intro s hs
    rw [Set.uIcc_of_le ht4] at hs
    exact hs.2.trans_lt ht
  have hd : ∀ s ∈ Set.uIcc (1/4:ℝ) t,
      HasDerivAt (fun r => a*cylinderLogTime r) (a/(2*(1-s))) s := by
    intro s hs
    exact ((cylinderLogTime_hasDerivAt (hsub s hs)).const_mul a).congr_deriv (by ring)
  have hc : ContinuousOn (fun s : ℝ => a/(2*(1-s))) (Set.uIcc (1/4:ℝ) t) := by
    have hden : ContinuousOn (fun s : ℝ => 2*(1-s)) (Set.uIcc (1/4:ℝ) t) := by fun_prop
    refine continuousOn_const.div₀ hden (fun s hs => ?_)
    have h1 := hsub s hs
    have h2 : 0 < 2*(1-s) := by linarith
    exact h2.ne'
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt hd hc.intervalIntegrable,
    cylinderLogTime_quarter]
  ring

theorem integral_shrinking_rate (a : ℝ) {s₀ s : ℝ} (h₀ : s₀ < 1) (h : s < 1) :
    ∫ r in s₀..s, a/(2*(1-r)) = a*((Real.log (1-s₀) - Real.log (1-s))/2) := by
  have hsub : ∀ r ∈ Set.uIcc s₀ s, r < 1 := by
    intro r hr
    exact lt_of_le_of_lt hr.2 (sup_lt_iff.mpr ⟨h₀, h⟩)
  have hd : ∀ r ∈ Set.uIcc s₀ s,
      HasDerivAt (fun x => a*(-Real.log (1-x)/2)) (a/(2*(1-r))) r := by
    intro r hr
    have h1r : (1:ℝ)-r ≠ 0 := (sub_pos.mpr (hsub r hr)).ne'
    have h1 : HasDerivAt (fun x : ℝ => 1-x) (-1) r := by
      simpa using (hasDerivAt_id r).const_sub 1
    have h2 := (((h1.log h1r).neg).div_const 2).const_mul a
    refine h2.congr_deriv ?_
    field_simp
  have hc : ContinuousOn (fun r : ℝ => a/(2*(1-r))) (Set.uIcc s₀ s) := by
    have hden : ContinuousOn (fun r : ℝ => 2*(1-r)) (Set.uIcc s₀ s) := by fun_prop
    refine continuousOn_const.div₀ hden (fun r hr => ?_)
    have h1 := hsub r hr
    have h2 : 0 < 2*(1-r) := by linarith
    exact h2.ne'
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt hd hc.intervalIntegrable]
  ring

/-! ### The tangential bound for a weak solution -/

/-- **The core, with no time variable.** Two weakly continuous bounded fields whose
eigen-coefficients are related by the shifted heat multiplier `e^{-(λ-1)τ}` at a logarithmic
time `τ > 1/8`. The later field is bounded pointwise by the size of the earlier one. -/
theorem rough_heat_output_bound :
    ∃ K : ℝ, 0 ≤ K ∧ ∀ (W₀ W₁ : RoughSphereVector),
      WeaklyContinuousField roundAngularMetric W₀ →
      WeaklyContinuousField roundAngularMetric W₁ → ∀ {A B τ : ℝ},
      (∀ q, roundAngularMetric.inner q (W₀ q) (W₀ q) ≤ B) →
      (∀ q, roundAngularMetric.inner q (W₁ q) (W₁ q) ≤ A) → 1/8 < τ →
      (∀ i : TensorEigenIdx roundAngularMetric 0 1,
        roughPairing roundAngularMetric W₁ (eigenvectorSmooth roundAngularMetric 0 1 i) =
          roughPairing roundAngularMetric W₀ (eigenvectorSmooth roundAngularMetric 0 1 i) *
            Real.exp (-((TensorEigenIdx.lambda i - 1)*τ))) →
      ∀ y, roundAngularMetric.inner y (W₁ y) (W₁ y) ≤ K*B := by
  obtain ⟨C,hC,hreal⟩ := angularHeat_exists_smooth_bounded
    (by simp : Module.finrank ℝ (EuclideanSpace ℝ (Fin 2))=2)
    roundAngularMetric roundAngular_ricci (δ := 1/8) (by norm_num) (by norm_num)
  refine ⟨C ^ 2*roundAngularVolume, mul_nonneg (sq_nonneg C) roundAngularVolume_nonneg, ?_⟩
  intro W₀ W₁ h₀ h₁ A B τ hB hA hτ8 hcoef y
  have hU : ‖roughClass roundAngularMetric W₀ h₀‖^2 ≤ B*roundAngularVolume :=
    roughClass_norm_sq_le roundAngularMetric _ _ hB
  obtain ⟨S, hS, hSb⟩ := hreal τ hτ8 (roughClass roundAngularMetric W₀ h₀)
  have hτ : 0 ≤ τ := by linarith
  have hclass : roughClass roundAngularMetric W₁ h₁ =
      (S : TensorL2 0 1 roundAngularMetric) := by
    apply (tensorResolventHilbertEigenbasisSigma
      (tensorResolventL2_isCompactOperator roundAngularMetric 0 1)).repr.injective
    ext i
    simp only [HilbertBasis.repr_apply_apply]
    rw [hS, real_inner_smul_right, tensorHeatSemigroup_inner_eigenbasis roundAngularMetric 0 1 hτ,
      roughClass_coeff roundAngularMetric _ _ hA i,
      roughClass_coeff roundAngularMetric _ _ hB i]
    have he : Real.exp τ * Real.exp (-TensorEigenIdx.lambda i*τ) =
        Real.exp (-((TensorEigenIdx.lambda i-1)*τ)) := by
      rw [← Real.exp_add]
      congr 1
      ring
    rw [hcoef i, ← mul_assoc, he, mul_comm]
  have hpt := rough_eq_sharp_of_class_eq roundAngularMetric W₁ h₁ hA S hclass y
  have hb := hSb y
  rw [sharp_fiber_norm, ← hpt] at hb
  exact hb.trans ((mul_le_mul_of_nonneg_left hU (sq_nonneg C)).trans (le_of_eq (by ring)))

/-- **The tangential bound on a window, weak form.** `W t` is a tangent field on the round
sphere for each time of the window `(0, T)`, with continuous pairings against smooth fields
and a bounded norm at each time. Its eigen-coefficients are continuous in time and solve
`c' = -(λ-1)/(2(1-t))·c` weakly. Then the size of `W` at the time `1/4` controls it at every
later time `t ∈ [1/2, T)`, at every point. -/
theorem weak_vector_tangential_window :
    ∃ K : ℝ, 0 ≤ K ∧ ∀ {T : ℝ} (_ : T ≤ 1) (W : ℝ → RoughSphereVector),
      (∀ t ∈ Ioo (0:ℝ) T, WeaklyContinuousField roundAngularMetric (W t)) →
      (∀ t ∈ Ioo (0:ℝ) T, ∃ A : ℝ, ∀ q, roundAngularMetric.inner q (W t q) (W t q) ≤ A) →
      (∀ i : TensorEigenIdx roundAngularMetric 0 1, ContinuousOn
        (fun t => roughPairing roundAngularMetric (W t)
          (eigenvectorSmooth roundAngularMetric 0 1 i)) (Ioo 0 T)) →
      (∀ (i : TensorEigenIdx roundAngularMetric 0 1) (χ : ℝ → ℝ), ContDiff ℝ ∞ χ →
        HasCompactSupport χ → tsupport χ ⊆ Ioo 0 T →
        ∫ s, roughPairing roundAngularMetric (W s)
            (eigenvectorSmooth roundAngularMetric 0 1 i) * deriv χ s =
          ∫ s, (TensorEigenIdx.lambda i - 1)/(2*(1-s)) *
            roughPairing roundAngularMetric (W s)
              (eigenvectorSmooth roundAngularMetric 0 1 i) * χ s) →
      ∀ {B : ℝ}, (∀ q, roundAngularMetric.inner q (W (1/4) q) (W (1/4) q) ≤ B) →
      ∀ t ∈ Ico (1/2:ℝ) T, ∀ y, roundAngularMetric.inner y (W t y) (W t y) ≤ K*B := by
  obtain ⟨K,hK,hcore⟩ := rough_heat_output_bound
  refine ⟨K, hK, ?_⟩
  intro T hT W hcont hbdd hcoeff hweak B hinit t ht y
  have ht1 : t ∈ Ico (1/2:ℝ) 1 := ⟨ht.1, ht.2.trans_le hT⟩
  have h4 : (1/4:ℝ) ∈ Ioo (0:ℝ) T := ⟨by norm_num, by linarith [ht.1, ht.2]⟩
  have htT : t ∈ Ioo (0:ℝ) T := ⟨by linarith [ht.1], ht.2⟩
  obtain ⟨A, hA⟩ := hbdd t htT
  have hcoef : ∀ i : TensorEigenIdx roundAngularMetric 0 1,
      roughPairing roundAngularMetric (W t) (eigenvectorSmooth roundAngularMetric 0 1 i) =
        roughPairing roundAngularMetric (W (1/4)) (eigenvectorSmooth roundAngularMetric 0 1 i) *
          Real.exp (-((TensorEigenIdx.lambda i - 1)*cylinderLogTime t)) := by
    intro i
    have hk : ContDiffOn ℝ ∞ (fun s : ℝ => (TensorEigenIdx.lambda i - 1)/(2*(1-s))) (Ioo 0 T) := by
      apply ContDiffOn.div contDiffOn_const (by fun_prop)
      intro s hs
      have h1 : s < 1 := hs.2.trans_le hT
      have h2 : 0 < 2*(1-s) := by linarith
      exact h2.ne'
    have hode := weak_scalar_ode
      (c := fun s => roughPairing roundAngularMetric (W s)
        (eigenvectorSmooth roundAngularMetric 0 1 i))
      (k := fun s => (TensorEigenIdx.lambda i - 1)/(2*(1-s)))
      (hcoeff i) hk (hweak i) h4 htT
    beta_reduce at hode
    rw [integral_logTime_rate _ (by linarith [ht.1]) ht1.2] at hode
    exact hode
  exact hcore (W (1/4)) (W t) (hcont _ h4) (hcont t htT) hinit hA
    (cylinderLogTime_lower ht1) hcoef y

/-- **The tangential bound in the time of an ancient limit, weak form.** The window is
`(1-λ, 0)`, where the limit cylinder is `2(1-s)·round + dz²`. A bound `B` of `2(1-s)|W|²` on
the early part `(1-λ, 1-λ/2]` gives `2(1-s)|W|² ≤ K·B·(1-s)/λ` on `[1-λ/2, 0)`: the same gain
as for a smooth classical solution, for a field that is only a weak solution. The equation is
used directly in the limit time; no change of the time variable is needed. -/
theorem weak_vector_tangential_limit_window :
    ∃ K : ℝ, 0 ≤ K ∧ ∀ {lam : ℝ} (_ : 1 < lam) (W : ℝ → RoughSphereVector),
      (∀ s ∈ Ioo (1-lam) 0, WeaklyContinuousField roundAngularMetric (W s)) →
      (∀ s ∈ Ioo (1-lam) 0, ∃ A : ℝ, ∀ q, roundAngularMetric.inner q (W s q) (W s q) ≤ A) →
      (∀ i : TensorEigenIdx roundAngularMetric 0 1, ContinuousOn
        (fun s => roughPairing roundAngularMetric (W s)
          (eigenvectorSmooth roundAngularMetric 0 1 i)) (Ioo (1-lam) 0)) →
      (∀ (i : TensorEigenIdx roundAngularMetric 0 1) (χ : ℝ → ℝ), ContDiff ℝ ∞ χ →
        HasCompactSupport χ → tsupport χ ⊆ Ioo (1-lam) 0 →
        ∫ s, roughPairing roundAngularMetric (W s)
            (eigenvectorSmooth roundAngularMetric 0 1 i) * deriv χ s =
          ∫ s, (TensorEigenIdx.lambda i - 1)/(2*(1-s)) *
            roughPairing roundAngularMetric (W s)
              (eigenvectorSmooth roundAngularMetric 0 1 i) * χ s) →
      ∀ {B : ℝ}, (∀ s ∈ Ioc (1-lam) (1-lam/2), ∀ y,
        2*(1-s)*roundAngularMetric.inner y (W s y) (W s y) ≤ B) →
      ∀ s ∈ Ico (1-lam/2) 0, ∀ y,
        2*(1-s)*roundAngularMetric.inner y (W s y) (W s y) ≤ K*B*((1-s)/lam) := by
  obtain ⟨K,hK,hcore⟩ := rough_heat_output_bound
  refine ⟨4*K/3, by positivity, ?_⟩
  intro lam hlam W hcont hbdd hcoeff hweak B hearly s hs y
  have hl2 : 2 < lam := by linarith [hs.1, hs.2]
  have hl0 : 0 < lam := by linarith
  have hs0 : (1-3*lam/4) ∈ Ioo (1-lam) 0 := ⟨by linarith, by linarith⟩
  have hs0e : (1-3*lam/4) ∈ Ioc (1-lam) (1-lam/2) := ⟨by linarith, by linarith⟩
  have hsI : s ∈ Ioo (1-lam) 0 := ⟨by linarith [hs.1], hs.2⟩
  obtain ⟨A, hA⟩ := hbdd s hsI
  have hinit : ∀ q, roundAngularMetric.inner q (W (1-3*lam/4) q) (W (1-3*lam/4) q) ≤
      2*B/(3*lam) := by
    intro q
    have hh := hearly _ hs0e q
    rw [show 2*(1-(1-3*lam/4)) = 3*lam/2 by ring] at hh
    rw [le_div_iff₀ (by linarith : (0:ℝ) < 3*lam)]
    nlinarith [hh]
  have h1s : 0 < 1-s := by linarith [hs.2]
  have hτ : 1/8 < (Real.log (1-(1-3*lam/4)) - Real.log (1-s))/2 := by
    have h0 : (0:ℝ) < 1-(1-3*lam/4) := by linarith
    have hx : 0 < (1-(1-3*lam/4))/(1-s) := div_pos h0 h1s
    have hlog := Real.one_sub_inv_le_log_of_pos hx
    rw [Real.log_div h0.ne' h1s.ne'] at hlog
    have hinv : ((1-(1-3*lam/4))/(1-s))⁻¹ ≤ 2/3 := by
      rw [inv_div, div_le_iff₀ h0]
      linarith [hs.1]
    linarith
  have hcoef : ∀ i : TensorEigenIdx roundAngularMetric 0 1,
      roughPairing roundAngularMetric (W s) (eigenvectorSmooth roundAngularMetric 0 1 i) =
        roughPairing roundAngularMetric (W (1-3*lam/4))
            (eigenvectorSmooth roundAngularMetric 0 1 i) *
          Real.exp (-((TensorEigenIdx.lambda i - 1)*
            ((Real.log (1-(1-3*lam/4)) - Real.log (1-s))/2))) := by
    intro i
    have hk : ContDiffOn ℝ ∞ (fun r : ℝ => (TensorEigenIdx.lambda i - 1)/(2*(1-r)))
        (Ioo (1-lam) 0) := by
      apply ContDiffOn.div contDiffOn_const (by fun_prop)
      intro r hr
      have h2 : 0 < 2*(1-r) := by linarith [hr.2]
      exact h2.ne'
    have hode := weak_scalar_ode
      (c := fun r => roughPairing roundAngularMetric (W r)
        (eigenvectorSmooth roundAngularMetric 0 1 i))
      (k := fun r => (TensorEigenIdx.lambda i - 1)/(2*(1-r)))
      (hcoeff i) hk (hweak i) hs0 hsI
    beta_reduce at hode
    rw [integral_shrinking_rate _ (by linarith) (by linarith [hs.2])] at hode
    exact hode
  have htang := hcore (W (1-3*lam/4)) (W s) (hcont _ hs0) (hcont s hsI) hinit hA hτ hcoef y
  have h2 : 0 ≤ 2*(1-s) := by linarith
  have hmul := mul_le_mul_of_nonneg_left htang h2
  have hrew : 2*(1-s)*(K*(2*B/(3*lam))) = 4*K/3*B*((1-s)/lam) := by
    field_simp
    ring
  rw [hrew] at hmul
  exact hmul

end BryantVerification.CylinderVector
