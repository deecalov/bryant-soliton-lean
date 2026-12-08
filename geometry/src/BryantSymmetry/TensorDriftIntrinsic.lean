import BryantSymmetry.TensorDriftOperator
import DifferentialGeometry.Geometry.Operator.CovariantTensor
import DifferentialGeometry.Tensor.RSTensor.Coordinates.Field
import Mathlib.LinearAlgebra.Multilinear.Basis

noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1200000

namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Tensor.RSTensor DifferentialGeometry.PDE.RicciFlow

variable {E H M : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
  [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M] [T2Space M]

private def curvatureActionSlots : Equiv.Perm (Fin 6) where
  toFun := ![4, 0, 5, 2, 1, 3]
  invFun := ![1, 4, 3, 5, 0, 2]
  left_inv := by decide
  right_inv := by decide

/-- The curvature action is a smooth tensor field, defined by two intrinsic metric
traces. No choice of pointwise orthonormal frame enters this definition. -/
def curvatureActionField (g : SmoothRiemannianMetric I M)
    (A : Tensor0SField (I := I) (M := M) (n := ∞) 2) :
    Tensor0SField (I := I) (M := M) (n := ∞) 2 :=
  metricTraceFirstTwoField g (metricTraceFirstTwoField g
    (Tensor0SField.domDomCongr ∞ curvatureActionSlots
      (tensor0SFieldProduct ∞ (metricRm04 g) A)))

omit [T2Space M] in
theorem metricTrace_orthonormal {s : ℕ} (g : SmoothRiemannianMetric I M) (x : M)
    {Idx : Type*} [Fintype Idx] [DecidableEq Idx]
    (B : Module.Basis Idx ℝ (TangentSpace I x))
    (hB : ∀ i j, g.inner x (B i) (B j) = if i = j then 1 else 0)
    (A : Tensor0SSpace (s + 2) I x) (v : Fin s → TangentSpace I x) :
    metricTraceFirstTwo0STensor g A v =
      ∑ i, A (Fin.cons (B i) (Fin.cons (B i) v)) := by
  have hinv := metricInverseInBasis_identity_of_orthonormal g B hB
  rw [metricTraceFirstTwo0STensor_apply,
    metricTraceFirstTwo0SAt_eq_sum_basis g B identityInvMetric hinv]
  simp only [metricTrace0S2InBasis, identityInvMetric, diagonalInvMetric,
    ite_mul, one_mul, zero_mul]
  apply Finset.sum_congr rfl
  intro i _
  rw [Finset.sum_eq_single i]
  · simp only [if_true]
    rfl
  · intro j _ hji
    simp [Ne.symm hji]
  · simp

theorem curvatureActionField_apply (g : SmoothRiemannianMetric I M)
    (A : Tensor0SField (I := I) (M := M) (n := ∞) 2) (x : M)
    {Idx : Type*} [Fintype Idx] [DecidableEq Idx]
    (B : Module.Basis Idx ℝ (TangentSpace I x))
    (hB : ∀ i j, g.inner x (B i) (B j) = if i = j then 1 else 0)
    (v : Fin 2 → TangentSpace I x) :
    curvatureActionField g A x v =
      ∑ i, ∑ j, metricRm04At g x (vec4 (v 0) (B j) (v 1) (B i)) *
        A x (vec2 (B j) (B i)) := by
  simp only [curvatureActionField, metricTraceFirstTwoField_apply]
  rw [metricTrace_orthonormal g x B hB]
  apply Finset.sum_congr rfl
  intro i _
  rw [metricTrace_orthonormal g x B hB]
  apply Finset.sum_congr rfl
  intro j _
  simp only [Tensor0SField.domDomCongr_apply, Tensor0SSpace.domDomCongr_apply]
  have hv : (fun k : Fin 6 => (Fin.cons (B j) (Fin.cons (B j) (Fin.cons (B i)
      (Fin.cons (B i) v))) : Fin 6 → TangentSpace I x) (curvatureActionSlots k)) =
      ![v 0, B j, v 1, B i, B j, B i] := by
    funext k
    fin_cases k <;> rfl
  rw [hv]
  rw [tensor0SField_product_apply]
  congr 1
  · congr 1
    funext k
    fin_cases k <;> rfl

/-- Intrinsic tensor-valued realization of the previously defined components. -/
def tensorDriftAt (g : SmoothRiemannianMetric I M) (f : C^∞⟮I, M; ℝ⟯)
    (A : Tensor0SField (I := I) (M := M) (n := ∞) 2) (x : M) :
    Tensor0SSpace 2 I x :=
  weightedRoughLaplacian0S g f A x - (2 : ℝ) • curvatureActionField g A x

omit [T2Space M] [FiniteDimensional ℝ E] in
theorem raised02CompAt_identity {x : M} {Idx : Type*} [Fintype Idx] [DecidableEq Idx]
    (B : Module.Basis Idx ℝ (TangentSpace I x)) (A : Tensor0SSpace 2 I x) (i j : Idx) :
    raised02CompAt B identityInvMetric A i j = A (vec2 (B i) (B j)) := by
  simp [raised02CompAt, identityInvMetric, diagonalInvMetric]

theorem curvatureActionField_eq_rm04Contraction (g : SmoothRiemannianMetric I M)
    (A : Tensor0SField (I := I) (M := M) (n := ∞) 2) (x : M)
    {Idx : Type*} [Fintype Idx] [DecidableEq Idx]
    (B : Module.Basis Idx ℝ (TangentSpace I x))
    (hB : ∀ i j, g.inner x (B i) (B j) = if i = j then 1 else 0) (a b : Idx) :
    curvatureActionField g A x (vec2 (B a) (B b)) =
      rm04RicciContractionAt B (metricRm04At g x) identityInvMetric (A x) a b := by
  rw [curvatureActionField_apply g A x B hB, Finset.sum_comm]
  simp [rm04RicciContractionAt, raised02CompAt_identity, vec2]

theorem tensorDriftAt_components (g : SmoothRiemannianMetric I M)
    (f : C^∞⟮I, M; ℝ⟯) (A : Tensor0SField (I := I) (M := M) (n := ∞) 2)
    (x : M) (a b : Fin (Module.finrank ℝ E)) :
    tensorDriftAt g f A x (vec2 (smoothOrthoFrameBasis g x a)
      (smoothOrthoFrameBasis g x b)) = tensorDriftComponents g f A x a b := by
  let _ : NeZero (Module.finrank ℝ E) :=
    ⟨Nat.ne_of_gt (lt_of_le_of_lt (Nat.zero_le a.val) a.isLt)⟩
  have hB : ∀ i j, g.inner x (smoothOrthoFrameBasis g x i)
      (smoothOrthoFrameBasis g x j) = if i = j then (1 : ℝ) else 0 := by
    intro i j
    simp only [smoothOrthoFrameBasis_apply]
    exact smoothOrthoFrame_orthonormal_at_center g x i j
  change weightedRoughLaplacian0S g f A x _ - 2 * curvatureActionField g A x _ = _
  rw [curvatureActionField_eq_rm04Contraction g A x _ hB]
  rfl

/-- Inserting a smooth vector field in the first slot preserves smoothness. -/
def tensorInsertField {s : ℕ}
    (A : Tensor0SField (I := I) (M := M) (n := ∞) (s + 1))
    (W : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯) :
    Tensor0SField (I := I) (M := M) (n := ∞) s :=
  ⟨fun x => tensor0SCurry s x (A x) (W x),
    A.contMDiff.multilinear_bundle_curry_left.clm_bundle_apply W.contMDiff⟩

omit [T2Space M] in
@[simp] theorem tensorInsertField_apply {s : ℕ}
    (A : Tensor0SField (I := I) (M := M) (n := ∞) (s + 1))
    (W : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯) (x : M)
    (v : Fin s → TangentSpace I x) :
    tensorInsertField A W x v = A x (Fin.cons (W x) v) := rfl

/-- Smooth realization of the weighted rough Laplacian, with the same sign
convention as `weightedRoughLaplacian0S`. -/
def weightedRoughLaplacianField [I.Boundaryless] (g : SmoothRiemannianMetric I M)
    (f : C^∞⟮I, M; ℝ⟯) {s : ℕ}
    (A : Tensor0SField (I := I) (M := M) (n := ∞) s) :
    Tensor0SField (I := I) (M := M) (n := ∞) s :=
  roughLap0SField g A - tensorInsertField (metricNabla0S g A) (gradG g f)

@[simp] theorem weightedRoughLaplacianField_apply [I.Boundaryless]
    (g : SmoothRiemannianMetric I M) (f : C^∞⟮I, M; ℝ⟯) {s : ℕ}
    (A : Tensor0SField (I := I) (M := M) (n := ∞) s) (x : M) :
    weightedRoughLaplacianField g f A x = weightedRoughLaplacian0S g f A x := rfl

/-- The actual operator T, as an endomorphism of smooth covariant two-tensors. -/
def tensorDriftField [I.Boundaryless] (g : SmoothRiemannianMetric I M)
    (f : C^∞⟮I, M; ℝ⟯) (A : Tensor0SField (I := I) (M := M) (n := ∞) 2) :
    Tensor0SField (I := I) (M := M) (n := ∞) 2 :=
  weightedRoughLaplacianField g f A - (2 : ℝ) • curvatureActionField g A

@[simp] theorem tensorDriftField_apply [I.Boundaryless]
    (g : SmoothRiemannianMetric I M) (f : C^∞⟮I, M; ℝ⟯)
    (A : Tensor0SField (I := I) (M := M) (n := ∞) 2) (x : M) :
    tensorDriftField g f A x = tensorDriftAt g f A x := rfl

omit [T2Space M] [FiniteDimensional ℝ E] in
theorem tensor02_eq_zero_of_basis {x : M} {Idx : Type*}
    (B : Module.Basis Idx ℝ (TangentSpace I x)) (A : Tensor0SSpace 2 I x)
    (hA : ∀ a b, A (vec2 (B a) (B b)) = 0) : A = 0 := by
  apply (tensor0SSpaceFiberContinuousLinearEquiv (I := I) 2 x).injective
  apply ContinuousMultilinearMap.toMultilinearMap_injective
  apply Module.Basis.ext_multilinear (fun _ : Fin 2 => B)
  intro v
  change A (fun i => B (v i)) = 0
  have hv : (fun i : Fin 2 => B (v i)) = vec2 (B (v 0)) (B (v 1)) := by
    funext i
    fin_cases i <;> rfl
  rw [hv, hA]

theorem tensorDriftAt_eq_zero_iff (g : SmoothRiemannianMetric I M)
    (f : C^∞⟮I, M; ℝ⟯) (A : Tensor0SField (I := I) (M := M) (n := ∞) 2) (x : M) :
    tensorDriftAt g f A x = 0 ↔ ∀ a b, tensorDriftComponents g f A x a b = 0 := by
  constructor
  · intro h a b
    rw [← tensorDriftAt_components, h]
    rfl
  · intro h
    apply tensor02_eq_zero_of_basis (smoothOrthoFrameBasis g x)
    intro a b
    rw [tensorDriftAt_components, h]

theorem tensorDriftField_eq_zero_iff [I.Boundaryless] (g : SmoothRiemannianMetric I M)
    (f : C^∞⟮I, M; ℝ⟯) (A : Tensor0SField (I := I) (M := M) (n := ∞) 2) :
    tensorDriftField g f A = 0 ↔ A ∈ tensorDriftKernel g f := by
  constructor
  · intro h
    change tensorDriftLinearMap g f A = 0
    funext x a b
    exact (tensorDriftAt_eq_zero_iff g f A x).mp (DFunLike.congr_fun h x) a b
  · intro h
    apply DFunLike.ext
    intro x
    apply (tensorDriftAt_eq_zero_iff g f A x).mpr
    intro a b
    exact congrFun (congrFun (congrFun h x) a) b

theorem tensorDriftField_Ricci [I.Boundaryless]
    {g : SmoothRiemannianMetric I M} {f : C^∞⟮I, M; ℝ⟯}
    (hs : gradientRicciSoliton g f 0) : tensorDriftField g f (metricRicci g) = 0 := by
  apply DFunLike.ext
  intro x
  apply (tensorDriftAt_eq_zero_iff g f (metricRicci g) x).mpr
  exact fun a b => tensorDriftComponents_Ricci hs x a b

end BryantVerification.Killing
