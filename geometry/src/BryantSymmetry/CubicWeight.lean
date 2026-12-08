import BryantSymmetry.TensorNormEstimates
import BryantSymmetry.DriftMaximum

noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Integral.DivergenceTheorem
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
private local instance : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩

omit [T2Space M] in
/-- The gradient is the metric dual of the differential. -/
theorem inner_gradFun_differential (g : SmoothRiemannianMetric (model 3) M) (φ : M → ℝ)
    (x : M) (v : TangentSpace (model 3) x) :
    g.inner x (gradFun g φ x) v = mvfderiv (I := model 3) φ x v :=
  inner_gradFun g φ x v

/-- The product rule for the differential of smooth real functions. -/
theorem smooth_mul_differential (a b : C^∞⟮model 3, M; ℝ⟯) (x : M)
    (v : TangentSpace (model 3) x) :
    mvfderiv (I := model 3) (fun y => a y * b y) x v =
      mvfderiv (I := model 3) a x v * b x + a x * mvfderiv (I := model 3) b x v := by
  obtain ⟨Z, hZ⟩ := ContMDiffSection.exists_eq_at
    (I := model 3) (F := Model 3) (V := TangentSpace (model 3)) (n := (⊤ : ℕ∞)) x v
  subst hZ
  exact tangentSectionAction_mul (I := model 3) Z a.contMDiff b.contMDiff x

theorem inner_gradFun_mul (g : SmoothRiemannianMetric (model 3) M)
    (a b : C^∞⟮model 3, M; ℝ⟯) (x : M) (v : TangentSpace (model 3) x) :
    g.inner x (gradFun g ((a * b : C^∞⟮model 3, M; ℝ⟯) : M → ℝ) x) v =
      g.inner x (gradFun g a x) v * b x + a x * g.inner x (gradFun g b x) v := by
  change g.inner x (gradFun g (fun y => a y * b y) x) v = _
  rw [inner_gradFun_differential, smooth_mul_differential, inner_gradFun_differential,
    inner_gradFun_differential]

/-- The affine function `c - u` of a smooth function `u`. -/
def affineWeight (u : C^∞⟮model 3, M; ℝ⟯) (c : ℝ) : C^∞⟮model 3, M; ℝ⟯ :=
  ContMDiffMap.const c + (-1 : ℝ) • u

omit [IsManifold (model 3) ∞ M] [T2Space M] in
theorem affineWeight_apply (u : C^∞⟮model 3, M; ℝ⟯) (c : ℝ) (x : M) :
    affineWeight u c x = c - u x := by
  change c + (-1 : ℝ) * u x = _
  ring

omit [T2Space M] in
theorem affineWeight_gradient (g : SmoothRiemannianMetric (model 3) M)
    (u : C^∞⟮model 3, M; ℝ⟯) (c : ℝ) (x : M) :
    gradFun g (affineWeight u c) x = -gradFun g u x := by
  have hu : MDifferentiableAt (model 3) 𝓘(ℝ, ℝ) (u : M → ℝ) x :=
    (u.contMDiff x).mdifferentiableAt (by simp)
  have h1 : gradFun g (affineWeight u c) x =
      gradFun g (fun _ : M => c) x + gradFun g ((-1 : ℝ) • (u : M → ℝ)) x := by
    change gradFun g ((fun _ : M => c) + ((-1 : ℝ) • (u : M → ℝ))) x = _
    exact Operator.gradFun_add g mdifferentiableAt_const (hu.const_smul (-1 : ℝ))
  have h2 : gradFun g ((-1 : ℝ) • (u : M → ℝ)) x = (-1 : ℝ) • gradFun g u x :=
    Operator.gradFun_const_smul g (-1 : ℝ) hu
  have h3 : gradFun g (fun _ : M => c) x = 0 := Operator.gradFun_const g c x
  rw [h1, h2, h3, zero_add, neg_one_smul]

theorem affineWeight_weightedLaplacian (g : SmoothRiemannianMetric (model 3) M)
    (f u : C^∞⟮model 3, M; ℝ⟯) (c : ℝ) (x : M) :
    weightedLaplacian g f (affineWeight u c) x = -weightedLaplacian g f u x := by
  rw [affineWeight, weightedLaplacian_add, weightedLaplacian_const,
    weightedLaplacian_const_smul]
  ring

/-- The weight `(c - u)² u`: nonnegative, zero on the level `u = c`, comparable to `u` in
the middle of the sublevel. -/
def cubicWeight (u : C^∞⟮model 3, M; ℝ⟯) (c : ℝ) : C^∞⟮model 3, M; ℝ⟯ :=
  (affineWeight u c * affineWeight u c) * u

omit [IsManifold (model 3) ∞ M] [T2Space M] in
theorem cubicWeight_apply (u : C^∞⟮model 3, M; ℝ⟯) (c : ℝ) (x : M) :
    cubicWeight u c x = (c - u x) ^ 2 * u x := by
  change affineWeight u c x * affineWeight u c x * u x = _
  rw [affineWeight_apply]
  ring

theorem cubicWeight_gradient_inner (g : SmoothRiemannianMetric (model 3) M)
    (u : C^∞⟮model 3, M; ℝ⟯) (c : ℝ) (x : M) (v : TangentSpace (model 3) x) :
    g.inner x (gradFun g (cubicWeight u c) x) v =
      (c - u x) * (c - 3 * u x) * g.inner x (gradFun g u x) v := by
  have hww : (affineWeight u c * affineWeight u c) x = (c - u x) * (c - u x) := by
    change affineWeight u c x * affineWeight u c x = _
    rw [affineWeight_apply]
  rw [cubicWeight, inner_gradFun_mul, inner_gradFun_mul, affineWeight_gradient, hww,
    affineWeight_apply]
  simp only [map_neg, neg_apply]
  ring

theorem cubicWeight_weightedLaplacian (g : SmoothRiemannianMetric (model 3) M)
    (f u : C^∞⟮model 3, M; ℝ⟯) (c : ℝ) (x : M) :
    weightedLaplacian g f (cubicWeight u c) x =
      (c - u x) ^ 2 * weightedLaplacian g f u x -
        2 * u x * (c - u x) * weightedLaplacian g f u x +
          (2 * u x - 4 * (c - u x)) * g.inner x (gradFun g u x) (gradFun g u x) := by
  have hww : (affineWeight u c * affineWeight u c) x = (c - u x) * (c - u x) := by
    change affineWeight u c x * affineWeight u c x = _
    rw [affineWeight_apply]
  have hq : weightedLaplacian g f (affineWeight u c * affineWeight u c) x =
      -2 * (c - u x) * weightedLaplacian g f u x +
        2 * g.inner x (gradFun g u x) (gradFun g u x) := by
    rw [weightedLaplacian_mul, affineWeight_weightedLaplacian, affineWeight_gradient,
      affineWeight_apply]
    simp only [map_neg, neg_apply, neg_neg]
    ring
  rw [cubicWeight, weightedLaplacian_mul, hq, inner_gradFun_mul, affineWeight_gradient, hww,
    affineWeight_apply]
  simp only [map_neg, neg_apply]
  ring

end BryantVerification.Killing
