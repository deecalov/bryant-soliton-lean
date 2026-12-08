import BryantSymmetry.TensorDriftIntrinsic
import DifferentialGeometry.Geometry.Metric.TensorInner.Tensor0S.Scaling
import DifferentialGeometry.Geometry.Metric.TensorInner.FiberMetric.Tensor0SMetricIneq

noncomputable section
open Bundle Manifold
open scoped Manifold ContDiff
set_option backward.isDefEq.respectTransparency false

namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {E H M : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
  [I.Boundaryless] [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]
  [T2Space M]

/-- The metric Hilbert--Schmidt norm of the actual covariant two-tensor. -/
def metricTensorNorm (g : SmoothRiemannianMetric I M)
    (A : Tensor0SField (I := I) (M := M) (n := ∞) 2) (x : M) : ℝ :=
  Real.sqrt (normSq0S g x 2 (A x))

omit [I.Boundaryless] [T2Space M] in
theorem metricTensorNorm_zero (g : SmoothRiemannianMetric I M) (x : M) :
    metricTensorNorm g 0 x = 0 := by
  have hz : normSq0S g x 2 (0 : Tensor0SSpace 2 I x) = 0 :=
    (normSq0S_eq_zero_iff g x 2 0).mpr rfl
  change Real.sqrt (normSq0S g x 2 (0 : Tensor0SSpace 2 I x)) = 0
  rw [hz, Real.sqrt_zero]

omit [I.Boundaryless] [T2Space M] in
theorem metricTensorNorm_smul (g : SmoothRiemannianMetric I M) (c : ℝ)
    (A : Tensor0SField (I := I) (M := M) (n := ∞) 2) (x : M) :
    metricTensorNorm g (c • A) x = |c| * metricTensorNorm g A x :=
  sqrt_normSq0S_smul g x 2 c (A x)

omit [I.Boundaryless] [T2Space M] in
theorem metricTensorNorm_add_le (g : SmoothRiemannianMetric I M)
    (A B : Tensor0SField (I := I) (M := M) (n := ∞) 2) (x : M) :
    metricTensorNorm g (A + B) x ≤ metricTensorNorm g A x + metricTensorNorm g B x :=
  _root_.Tensor0SBundle.sqrt_normSq0S_add_le g x 2 (A x) (B x)

/-- For the soliton application use `u = F - Fmin + 1 ≥ 1`, `epsilon > 0`.
The bound is global; compact regions can be absorbed in its constant. -/
def TensorPowerDecay (g : SmoothRiemannianMetric I M) (u : M → ℝ) (epsilon : ℝ)
    (A : Tensor0SField (I := I) (M := M) (n := ∞) 2) : Prop :=
  ∃ C : ℝ, 0 ≤ C ∧ ∀ x, metricTensorNorm g A x ≤ C * (u x) ^ (-epsilon)

/-- Fixed-rate decay is a vector subspace, with no uniform constant across fields. -/
def tensorDecaySubmodule (g : SmoothRiemannianMetric I M) (u : M → ℝ)
    (epsilon : ℝ) : Submodule ℝ (Tensor0SField (I := I) (M := M) (n := ∞) 2) where
  carrier := TensorPowerDecay g u epsilon
  zero_mem' := by
    refine ⟨0, le_rfl, fun x => ?_⟩
    simp only [metricTensorNorm_zero, zero_mul, le_refl]
  add_mem' := by
    rintro A B ⟨CA, hCA, hA⟩ ⟨CB, hCB, hB⟩
    refine ⟨CA + CB, add_nonneg hCA hCB, fun x => ?_⟩
    calc metricTensorNorm g (A + B) x
        ≤ metricTensorNorm g A x + metricTensorNorm g B x := metricTensorNorm_add_le g A B x
      _ ≤ CA * (u x) ^ (-epsilon) + CB * (u x) ^ (-epsilon) := add_le_add (hA x) (hB x)
      _ = (CA + CB) * (u x) ^ (-epsilon) := by ring
  smul_mem' := by
    rintro c A ⟨C, hC, hA⟩
    refine ⟨|c| * C, mul_nonneg (abs_nonneg c) hC, fun x => ?_⟩
    rw [metricTensorNorm_smul]
    simpa only [mul_assoc] using mul_le_mul_of_nonneg_left (hA x) (abs_nonneg c)

def symmetricTensorSubmodule : Submodule ℝ
    (Tensor0SField (I := I) (M := M) (n := ∞) 2) where
  carrier := {A | ∀ x v w, A x (vec2 v w) = A x (vec2 w v)}
  zero_mem' := by
    change ∀ (x : M) (v w : TangentSpace I x), (0 : ℝ) = 0
    intro x v w
    rfl
  add_mem' := by
    intro A B hA hB x v w
    change A x (vec2 v w) + B x (vec2 v w) = A x (vec2 w v) + B x (vec2 w v)
    rw [hA x v w, hB x v w]
  smul_mem' := by
    intro c A hA x v w
    change c * A x (vec2 v w) = c * A x (vec2 w v)
    rw [hA x v w]

/-- The relevant kernel restricts both symmetry and decay. Its equality with
`span {Ric}` is an open theorem; this definition asserts no rigidity certificate. -/
def decayingSymmetricTensorKernel (g : SmoothRiemannianMetric I M)
    (f : C^∞⟮I, M; ℝ⟯) (u : M → ℝ) (epsilon : ℝ) :
    Submodule ℝ (Tensor0SField (I := I) (M := M) (n := ∞) 2) :=
  tensorDriftKernel g f ⊓ symmetricTensorSubmodule ⊓ tensorDecaySubmodule g u epsilon

theorem mem_decayingSymmetricTensorKernel_iff (g : SmoothRiemannianMetric I M)
    (f : C^∞⟮I, M; ℝ⟯) (u : M → ℝ) (epsilon : ℝ)
    (A : Tensor0SField (I := I) (M := M) (n := ∞) 2) :
    A ∈ decayingSymmetricTensorKernel g f u epsilon ↔
      tensorDriftField g f A = 0 ∧
        (∀ x v w, A x (vec2 v w) = A x (vec2 w v)) ∧ TensorPowerDecay g u epsilon A := by
  simp only [decayingSymmetricTensorKernel, Submodule.mem_inf,
    ← tensorDriftField_eq_zero_iff]
  exact and_assoc

end BryantVerification.Killing
