import BryantSymmetry.TensorCrossNaturality
import BryantSymmetry.SolitonTensorAxisEquation

/-! The axis equation of two-tensors and its naturality.

The static equation along the axis (`parabolicSolitonTensor_axis_nabla`) is written as the
vanishing of one quantity, for an arbitrary model, so that it can be transported through the
diffeomorphisms and the restrictions of the Cheeger–Gromov–Hamilton maps as the tensor heat
equation was in Part 32:

* `tensorAxisDefect q A c x Z v w`: `(∇_Z A)(v, w) + c (Δ_L A (v, w) + A(Ric v, w) +
  A(v, Ric w))` for a metric `q`, a two-tensor field `A`, a number `c` and vectors at `x`;
* **`tensorAxisDefect_pullbackCross`**, **`tensorAxisDefect_restrictOpen`**: naturality under
  a diffeomorphism between two manifolds, possibly with different models, and under the
  restriction to an open subset (`covDerivOfField_pullbackCross`,
  `covDerivOfField_restrictOpen` of the library, and Part 32);
* `parabolicSolitonTensor_axisDefect`: the static equation along the axis in this form, with
  `c = (√L)⁻¹`. -/
noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RSTensor DifferentialGeometry.Tensor.Coordinates
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.EternalFlow
open BryantVerification.VectorTransport
open DifferentialGeometry.CheegerGromovCompactness
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1800000
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

section General
variable {E F H G M N : Type*}
  [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  [NormedAddCommGroup F] [NormedSpace ℝ F] [FiniteDimensional ℝ F]
  [TopologicalSpace H] [TopologicalSpace G]
  {I : ModelWithCorners ℝ E H} {J : ModelWithCorners ℝ F G} [I.Boundaryless] [J.Boundaryless]
  [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M] [T2Space M]
  [TopologicalSpace N] [ChartedSpace G N] [IsManifold J ∞ N] [T2Space N]

private local instance axisC1 : IsManifold I 1 M := IsManifold.of_le (n := ∞) (by decide)
private local instance axisC2 : IsManifold I 2 M := IsManifold.of_le (n := ∞) (by decide)
private local instance axisOpenC1 (U : TopologicalSpace.Opens M) : IsManifold I 1 U :=
  IsManifold.of_le (n := ∞) (by decide)
private local instance axisOpenC2 (U : TopologicalSpace.Opens M) : IsManifold I 2 U :=
  IsManifold.of_le (n := ∞) (by decide)
private local instance axisTargetC1 : IsManifold J 1 N := IsManifold.of_le (n := ∞) (by decide)

/-- The defect of the axis equation: the covariant derivative of a two-tensor field along a
vector plus `c` times the Lichnerowicz Laplacian and the two Ricci terms. -/
def tensorAxisDefect (q : SmoothRiemannianMetric I M)
    (A : Tensor0SField (I := I) (M := M) (n := ∞) 2) (c : ℝ) (x : M)
    (Z v w : TangentSpace I x) : ℝ :=
  covDerivOfField q A 1 x (Fin.cons Z (vec2 v w) : Fin 3 → TangentSpace I x) +
    c * (tensorLichnerowiczGen q A x v w + A x (vec2 (ricciSharp q x v) w) +
      A x (vec2 v (ricciSharp q x w)))

/-- **Naturality of the axis equation under a diffeomorphism between two manifolds.** -/
theorem tensorAxisDefect_pullbackCross (g : SmoothRiemannianMetric J N) (φ : M ≃ₘ⟮I,J⟯ N)
    (A : Tensor0SField (I := J) (M := N) (n := ∞) 2) (c : ℝ) (x : M)
    (Z v w : TangentSpace I x) :
    tensorAxisDefect (Diffeomorph.pullbackMetricCross g φ) (pullbackTensor02FieldCross φ A) c x
        Z v w =
      tensorAxisDefect g A c (φ x) (mfderiv I J φ x Z) (mfderiv I J φ x v)
        (mfderiv I J φ x w) := by
  have hjet := covDerivOfField_pullbackCross g φ (pullbackTensor02FieldCross φ A) A
    (pullbackTensor02FieldCross_apply φ A) 1 x (Fin.cons Z (vec2 v w) : Fin 3 → TangentSpace I x)
  have hslots : (fun q => mfderiv I J φ x
      ((Fin.cons Z (vec2 v w) : Fin 3 → TangentSpace I x) q)) =
      (Fin.cons (mfderiv I J φ x Z) (vec2 (mfderiv I J φ x v) (mfderiv I J φ x w)) :
        Fin 3 → TangentSpace J (φ x)) := by
    funext q
    fin_cases q <;> rfl
  unfold tensorAxisDefect
  rw [hjet, hslots, tensorLichnerowiczGen_pullbackCross, pullbackTensorCross_pair,
    pullbackTensorCross_pair, ricciSharp_pullbackMetricCross, ricciSharp_pullbackMetricCross]

/-- **The axis equation commutes with the restriction to an open subset.** -/
theorem tensorAxisDefect_restrictOpen (g : SmoothRiemannianMetric I M)
    (U : TopologicalSpace.Opens M) (A : Tensor0SField (I := I) (M := M) (n := ∞) 2) (c : ℝ)
    (x : U) (Z v w : TangentSpace I x) :
    tensorAxisDefect (g.restrictOpen U) (restrictOpen0S (I := I) 2 (V := U) A) c x Z v w =
      tensorAxisDefect g A c (x : M) Z v w := by
  have hjet := covDerivOfField_restrictOpen g U (restrictOpen0S (I := I) 2 (V := U) A) A
    (restrictOpenTensor02Field_apply U A) 1 x (Fin.cons Z (vec2 v w) : Fin 3 → TangentSpace I x)
  have hric (z : TangentSpace I x) : ricciSharp (g.restrictOpen U) x z = ricciSharp g (x : M) z := by
    have h := ricciSharp_restrictOpen g U x z
    rwa [mfderiv_subtype_val_apply, mfderiv_subtype_val_apply] at h
  unfold tensorAxisDefect
  rw [hjet, tensorLichnerowiczGen_restrictOpen, hric, hric]
  rfl

end General

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
local notation "I₃" => model 3
local notation "T₂" => Tensor0SField (I := I₃) (M := M) (n := ∞) 2
variable {g : SmoothRiemannianMetric I₃ M} {f : C^∞⟮I₃,M;ℝ⟯}

omit [SigmaCompactSpace M] in
/-- **The static equation along the axis as the vanishing of the axis defect.** -/
theorem parabolicSolitonTensor_axisDefect (flow : EternalRicciFlow g f) (H : T₂)
    (hH : tensorDriftField g f H = 0) {L : ℝ} (hl : 0 < L) (t : ℝ) (x : M)
    (v w : TangentSpace I₃ x) :
    tensorAxisDefect (normalizedSolitonMetric flow L hl t) (parabolicSolitonTensor flow L H t)
      (Real.sqrt L)⁻¹ x (normalizedSolitonAxis flow L t x) v w = 0 := by
  have h := parabolicSolitonTensor_axis_nabla flow H hH hl t x v w
  rw [metricNabla0S_eq_covDeriv_one, tensorLichnerowiczAt_eq_gen] at h
  unfold tensorAxisDefect
  rw [h]
  ring

end BryantVerification.Killing
