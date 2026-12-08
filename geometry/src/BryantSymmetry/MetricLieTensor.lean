import BryantSymmetry.TensorDriftIntrinsic
import DifferentialGeometry.Geometry.Connection.TensorNabla.TotalPullback
import DifferentialGeometry.Geometry.Metric.LieDerivative.Cartan

noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1200000

namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RSTensor
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.DeTurck
open DifferentialGeometry.PDE.RicciFlow.Pullback
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {E H M : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
  [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M] [T2Space M]

/-- Lowering a smooth vector field using the actual metric. -/
def metricFlatTensor (g : SmoothRiemannianMetric I M)
    (W : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯) :
    Tensor0SField (I := I) (M := M) (n := ∞) 1 :=
  tensorInsertField (metricTensorField g) W

omit [T2Space M] in
@[simp] theorem metricFlatTensor_apply (g : SmoothRiemannianMetric I M)
    (W : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯) (x : M)
    (v : Fin 1 → TangentSpace I x) :
    metricFlatTensor g W x v = g.inner x (W x) (v 0) := by
  simp [metricFlatTensor, metricTensorField_apply]

theorem metricNabla_flat_apply [I.Boundaryless] (g : SmoothRiemannianMetric I M)
    (W : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯) (x : M)
    (X Y : TangentSpace I x) :
    metricNabla0S g (metricFlatTensor g W) x (vec2 X Y) =
      g.inner x (LeviCivita g W x X) Y := by
  obtain ⟨Z, hZ⟩ := ContMDiffSection.exists_eq_at
    (I := I) (F := E) (V := TangentSpace I) (n := (⊤ : ℕ∞)) x Y
  have hm := (LeviCivita_isMetricCompatible g) W.mdifferentiableAt
    Z.mdifferentiableAt (Set.mem_univ x) X
  obtain ⟨V, hV⟩ := ContMDiffSection.exists_eq_at
    (I := I) (F := E) (V := TangentSpace I) (n := (⊤ : ℕ∞)) x X
  have hc := nabla0SFun_eval_smooth_slots (LeviCivita g) V
    (fun _ : Fin 1 => Z) (metricFlatTensor g W) x
  have hslots : vec2 X Y = Fin.cons X (fun _ : Fin 1 => Y) := by
    funext i
    fin_cases i <;> rfl
  rw [hslots]
  rw [metricNabla0S_apply]
  change totalNabla0SFun 1 (LeviCivita g) (metricFlatTensor g W) x
    (Fin.cons X (fun _ : Fin 1 => Y)) = _
  rw [← hZ, ← hV, totalNabla0SFun_apply_section]
  simp only [Fin.sum_univ_one, metricFlatTensor_apply,
    Function.update_self] at hc
  rw [hc]
  rw [hV]
  change mvfderiv (I := I) (fun y => g.inner y (W y) (Z y)) x X = _ at hm
  rw [hm]
  ring

theorem metricNabla_flat_eval [I.Boundaryless] (g : SmoothRiemannianMetric I M)
    (W : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯) (x : M)
    (v : Fin 2 → TangentSpace I x) :
    metricNabla0S g (metricFlatTensor g W) x v =
      g.inner x (LeviCivita g W x (v 0)) (v 1) := by
  have hv : v = vec2 (v 0) (v 1) := by
    funext i
    fin_cases i <;> rfl
  rw [hv, metricNabla_flat_apply]
  rfl

/-- A smooth covariant two-tensor realizing the metric Lie derivative. -/
def metricLieTensor (g : SmoothRiemannianMetric I M)
    (W : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯) :
    Tensor0SField (I := I) (M := M) (n := ∞) 2 :=
  let A := metricNabla0S g (metricFlatTensor g W)
  A + Tensor0SField.domDomCongr ∞ (Equiv.swap 0 1) A

theorem metricLieTensor_apply [I.Boundaryless] (g : SmoothRiemannianMetric I M)
    (W : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯) (x : M)
    (X Y : TangentSpace I x) :
    metricLieTensor g W x (vec2 X Y) = lieDerivMetric g W x X Y := by
  rw [cartan_formula_for_lie_deriv_metric g W x X Y]
  change metricNabla0S g (metricFlatTensor g W) x (vec2 X Y) +
    metricNabla0S g (metricFlatTensor g W) x
      (fun i => vec2 X Y ((Equiv.swap 0 1) i)) = _
  have hv : (fun i : Fin 2 => vec2 X Y ((Equiv.swap 0 1) i)) = vec2 Y X := by
    funext i
    fin_cases i <;> simp [vec2]
  rw [hv, metricNabla_flat_apply, metricNabla_flat_apply]
  rw [g.symm x (LeviCivita g W x Y) X]

end BryantVerification.Killing
