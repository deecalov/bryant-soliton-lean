import BryantSymmetry.TensorComponentBounds
import BryantSymmetry.TensorNormEstimates
import DifferentialGeometry.Geometry.Metric.Convergence.Naturality.OpenTensorJets
import DifferentialGeometry.Geometry.Curvature.RicciRestriction
import DifferentialGeometry.Geometry.Curvature.Naturality.OpenRestriction

/-! Transport of the tensor heat equation along diffeomorphisms between manifolds with
different models, and restriction to open subsets.

Part 22 proves the naturality of `tensorLichnerowiczAt` for a diffeomorphism of one manifold
modelled on `model 3` (the flow of the soliton). The transport of tensors to the source
domains of the Cheeger–Gromov–Hamilton maps goes through the manifold with the Euclidean
charts (`𝓡 3`), an open subset of it, and a diffeomorphism onto the source domain; the
operator `tensorLichnerowiczAt` is defined for `model 3` only. Here the same formula is
written for an arbitrary model,

`tensorLichnerowiczGen q A x v w = (Δ A)(v, w) - 2 Rm(A)(v, w) - A(Ric v, w) - A(v, Ric w)`,

and the pullbacks of the library (`Diffeomorph.pullbackMetricCross`,
`pullbackTensor02FieldCross`, `restrictOpen0S`, `SmoothRiemannianMetric.restrictOpen`) are
shown to commute with it:

* `tensorLichnerowiczAt_eq_gen`: on `model 3` this is `tensorLichnerowiczAt`;
* `pullbackTensorCross_pair`: `(φ^* A)(v, w) = A(dφ v, dφ w)`;
* `tensorLichnerowiczGen_pullbackCross`: **the operator of `φ^* g` on `φ^* A` is the pullback
  of the operator of `g` on `A`**, for `φ : M ≃ N` between manifolds with different models;
* `tensorLichnerowiczGen_restrictOpen`: the operator of the restricted metric on the
  restricted tensor field is the restriction of the operator;
* `metricTensorNorm_pullbackCross`, `metricTensorNorm_restrictOpen`: the norms are preserved;
* `tensor_heat_pullbackCross`, `tensor_heat_restrictOpen`: solutions of
  `∂_t A = tensorLichnerowiczGen (G t) (A t)` are transported to solutions. -/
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

private local instance generalC1 : IsManifold I 1 M := IsManifold.of_le (n := ∞) (by decide)
private local instance generalC2 : IsManifold I 2 M := IsManifold.of_le (n := ∞) (by decide)
private local instance generalOpenC1 (U : TopologicalSpace.Opens M) : IsManifold I 1 U :=
  IsManifold.of_le (n := ∞) (by decide)
private local instance generalOpenC2 (U : TopologicalSpace.Opens M) : IsManifold I 2 U :=
  IsManifold.of_le (n := ∞) (by decide)

private local instance generalTargetC1 : IsManifold J 1 N := IsManifold.of_le (n := ∞) (by decide)

/-- The Lichnerowicz operator on covariant two-tensors for an arbitrary model, by the formula
of `tensorLichnerowiczAt`. -/
def tensorLichnerowiczGen (q : SmoothRiemannianMetric I M)
    (A : Tensor0SField (I := I) (M := M) (n := ∞) 2) (x : M) (v w : TangentSpace I x) : ℝ :=
  roughLap0SField q A x (vec2 v w) - 2*curvatureActionField q A x (vec2 v w) -
    A x (vec2 (ricciSharp q x v) w) - A x (vec2 v (ricciSharp q x w))

omit [I.Boundaryless] [J.Boundaryless] [T2Space N] in
/-- The pullback of a two-tensor field along a diffeomorphism between two manifolds. -/
theorem pullbackTensorCross_pair (φ : M ≃ₘ⟮I,J⟯ N)
    (A : Tensor0SField (I := J) (M := N) (n := ∞) 2) (x : M) (v w : TangentSpace I x) :
    pullbackTensor02FieldCross φ A x (vec2 v w) =
      A (φ x) (vec2 (mfderiv I J φ x v) (mfderiv I J φ x w)) := by
  rw [pullbackTensor02FieldCross_apply]
  congr 1
  funext i
  fin_cases i <;> rfl

/-- **Naturality of the Lichnerowicz operator under a diffeomorphism between two manifolds,
possibly with different models.** -/
theorem tensorLichnerowiczGen_pullbackCross (g : SmoothRiemannianMetric J N)
    (φ : M ≃ₘ⟮I,J⟯ N) (A : Tensor0SField (I := J) (M := N) (n := ∞) 2) (x : M)
    (v w : TangentSpace I x) :
    tensorLichnerowiczGen (Diffeomorph.pullbackMetricCross g φ) (pullbackTensor02FieldCross φ A)
        x v w =
      tensorLichnerowiczGen g A (φ x) (mfderiv I J φ x v) (mfderiv I J φ x w) := by
  classical
  let Gp := Diffeomorph.pullbackMetricCross g φ
  let P := pullbackTensor02FieldCross φ A
  let e := φ.mfderivToContinuousLinearEquiv (by decide : (∞ : ℕ∞ω) ≠ 0) x
  let D := mfderiv I J φ x
  have he (z : TangentSpace I x) : e z = D z :=
    congrArg (fun L : TangentSpace I x →L[ℝ] TangentSpace J (φ x) => L z)
      (φ.mfderivToContinuousLinearEquiv_coe (by decide))
  obtain ⟨b,hb⟩ := exists_orthonormal_basis Gp x
  let B := b.map e.toLinearEquiv
  have hB (i j) : g.inner (φ x) (B i) (B j) = if i=j then 1 else 0 := by
    change g.inner (φ x) (e (b i)) (e (b j)) = _
    rw [he,he]
    exact hb i j
  have hstep (i) : B i = D (b i) := he _
  have hjet := covDerivOfField_pullbackCross g φ P A (pullbackTensor02FieldCross_apply φ A) 2 x
  have hlap : roughLap0SField Gp P x (vec2 v w) = roughLap0SField g A (φ x) (vec2 (D v) (D w)) := by
    change metricTraceFirstTwo0STensor Gp (covDerivOfField Gp P 2 x) _ =
      metricTraceFirstTwo0STensor g (covDerivOfField g A 2 (φ x)) _
    rw [metricTrace_orthonormal Gp x b hb,metricTrace_orthonormal g (φ x) B hB]
    apply Finset.sum_congr rfl
    intro i _
    rw [hjet]
    apply congrArg (fun vs => covDerivOfField g A 2 (φ x) vs)
    funext j
    fin_cases j <;> first | exact (hstep i).symm | rfl
  have hcurv : curvatureActionField Gp P x (vec2 v w) =
      curvatureActionField g A (φ x) (vec2 (D v) (D w)) := by
    rw [curvatureActionField_apply Gp P x b hb,curvatureActionField_apply g A (φ x) B hB]
    apply Finset.sum_congr rfl
    intro i _
    apply Finset.sum_congr rfl
    intro j _
    rw [show Gp=Diffeomorph.pullbackMetricCross g φ from rfl,metricRm04At_cross,
      show P=pullbackTensor02FieldCross φ A from rfl,pullbackTensorCross_pair,hstep,hstep]
    congr 1
  unfold tensorLichnerowiczGen
  rw [hlap,hcurv,pullbackTensorCross_pair,pullbackTensorCross_pair,
    ricciSharp_pullbackMetricCross,ricciSharp_pullbackMetricCross]

omit [I.Boundaryless] [J.Boundaryless] [T2Space N] in
/-- **The norm of a pulled back tensor field with respect to the pulled back metric.** -/
theorem metricTensorNorm_pullbackCross [SigmaCompactSpace M] (g : SmoothRiemannianMetric J N)
    (φ : M ≃ₘ⟮I,J⟯ N) (A : Tensor0SField (I := J) (M := N) (n := ∞) 2) (x : M) :
    metricTensorNorm (Diffeomorph.pullbackMetricCross g φ) (pullbackTensor02FieldCross φ A) x =
      metricTensorNorm g A (φ x) := by
  classical
  obtain ⟨b,hb⟩ := exists_orthonormal_basis (Diffeomorph.pullbackMetricCross g φ) x
  unfold metricTensorNorm
  rw [normSq0S_pullbackCross_eval_of_orthonormal g φ x 2 b hb
    (pullbackTensor02FieldCross φ A x) (A (φ x)) (pullbackTensor02FieldCross_apply φ A x)]

/-- **The tensor heat equation is transported by a diffeomorphism between two manifolds.** -/
theorem tensor_heat_pullbackCross (Gm : ℝ → SmoothRiemannianMetric J N)
    (A : ℝ → Tensor0SField (I := J) (M := N) (n := ∞) 2) (φ : M ≃ₘ⟮I,J⟯ N) {t : ℝ} {x : M}
    (h : ∀ v w : TangentSpace J (φ x), HasDerivAt (fun s => A s (φ x) (vec2 v w))
      (tensorLichnerowiczGen (Gm t) (A t) (φ x) v w) t) (v w : TangentSpace I x) :
    HasDerivAt (fun s => pullbackTensor02FieldCross φ (A s) x (vec2 v w))
      (tensorLichnerowiczGen (Diffeomorph.pullbackMetricCross (Gm t) φ)
        (pullbackTensor02FieldCross φ (A t)) x v w) t := by
  rw [tensorLichnerowiczGen_pullbackCross]
  simp only [pullbackTensorCross_pair]
  exact h _ _

/-- **The Lichnerowicz operator commutes with the restriction to an open subset.** -/
theorem tensorLichnerowiczGen_restrictOpen (g : SmoothRiemannianMetric I M)
    (U : TopologicalSpace.Opens M) (A : Tensor0SField (I := I) (M := M) (n := ∞) 2) (x : U)
    (v w : TangentSpace I x) :
    tensorLichnerowiczGen (g.restrictOpen U) (restrictOpen0S (I := I) 2 (V := U) A) x v w =
      tensorLichnerowiczGen g A (x : M) v w := by
  classical
  let Gr := g.restrictOpen U
  let P := restrictOpen0S (I := I) 2 (V := U) A
  obtain ⟨b,hb⟩ := exists_orthonormal_basis Gr x
  have hB (i j) : g.inner (x : M) (b i) (b j) = if i=j then 1 else 0 := by
    have h := hb i j
    rwa [show Gr = g.restrictOpen U from rfl, SmoothRiemannianMetric.restrictOpen_inner] at h
  have hjet := covDerivOfField_restrictOpen g U P A (restrictOpenTensor02Field_apply U A) 2 x
  have hlap : roughLap0SField Gr P x (vec2 v w) = roughLap0SField g A (x : M) (vec2 v w) := by
    change metricTraceFirstTwo0STensor Gr (covDerivOfField Gr P 2 x) _ =
      metricTraceFirstTwo0STensor g (covDerivOfField g A 2 (x : M)) _
    rw [metricTrace_orthonormal Gr x b hb,metricTrace_orthonormal g (x : M) b hB]
    exact Finset.sum_congr rfl fun i _ => hjet _
  have hcurv : curvatureActionField Gr P x (vec2 v w) =
      curvatureActionField g A (x : M) (vec2 v w) := by
    rw [curvatureActionField_apply Gr P x b hb,curvatureActionField_apply g A (x : M) b hB]
    apply Finset.sum_congr rfl
    intro i _
    apply Finset.sum_congr rfl
    intro j _
    have h := metricRm04StandardAt_restrictOpen (I := I) g U x ((vec2 v w) 0) (b j)
      ((vec2 v w) 1) (b i)
    simp only [mfderiv_subtype_val_apply] at h
    have h' : metricRm04At Gr x (vec4 ((vec2 v w) 0) (b j) ((vec2 v w) 1) (b i)) =
        metricRm04At g (x : M) (vec4 ((vec2 v w) 0) (b j) ((vec2 v w) 1) (b i)) := h
    rw [h']
    rfl
  have hric (z : TangentSpace I x) : ricciSharp Gr x z = ricciSharp g (x : M) z := by
    have h := ricciSharp_restrictOpen g U x z
    rwa [mfderiv_subtype_val_apply,mfderiv_subtype_val_apply] at h
  unfold tensorLichnerowiczGen
  rw [hlap,hcurv,hric,hric]
  rfl

omit [I.Boundaryless] in
/-- **The norm of a restricted tensor field with respect to the restricted metric.** -/
theorem metricTensorNorm_restrictOpen (g : SmoothRiemannianMetric I M)
    (U : TopologicalSpace.Opens M) (A : Tensor0SField (I := I) (M := M) (n := ∞) 2) (x : U) :
    metricTensorNorm (g.restrictOpen U) (restrictOpen0S (I := I) 2 (V := U) A) x =
      metricTensorNorm g A (x : M) := by
  unfold metricTensorNorm
  rw [normSq0S_restrictOpen_apply g U 2 x]
  rfl

/-- **The tensor heat equation restricts to open subsets.** -/
theorem tensor_heat_restrictOpen (Gm : ℝ → SmoothRiemannianMetric I M)
    (A : ℝ → Tensor0SField (I := I) (M := M) (n := ∞) 2) (U : TopologicalSpace.Opens M)
    {t : ℝ} {x : U}
    (h : ∀ v w : TangentSpace I (x : M), HasDerivAt (fun s => A s (x : M) (vec2 v w))
      (tensorLichnerowiczGen (Gm t) (A t) (x : M) v w) t) (v w : TangentSpace I x) :
    HasDerivAt (fun s => restrictOpen0S (I := I) 2 (V := U) (A s) x (vec2 v w))
      (tensorLichnerowiczGen ((Gm t).restrictOpen U) (restrictOpen0S (I := I) 2 (V := U) (A t))
        x v w) t := by
  rw [tensorLichnerowiczGen_restrictOpen]
  exact h v w

end General

section Three
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
local notation "I₃" => model 3

/-- On manifolds modelled on `model 3` the general operator is `tensorLichnerowiczAt`. -/
theorem tensorLichnerowiczAt_eq_gen (q : SmoothRiemannianMetric I₃ M)
    (A : Tensor0SField (I := I₃) (M := M) (n := ∞) 2) (x : M) (v w : TangentSpace I₃ x) :
    tensorLichnerowiczAt q A x v w = tensorLichnerowiczGen q A x v w := rfl

end Three

end BryantVerification.Killing
