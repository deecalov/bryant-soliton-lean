import BryantSymmetry.MetricLieTensor
import BryantSymmetry.VectorDriftOperator
import DifferentialGeometry.Geometry.Metric.TensorInner.Cotangent.InverseMetricField

noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1200000

namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Tensor.RSTensor DifferentialGeometry.PDE.RicciFlow
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]

def covariantVectorSection (g : SmoothRiemannianMetric (model 3) M)
    (W Y : SmoothVectorField M) : SmoothVectorField M :=
  ⟨fun x => LeviCivita g W x (Y x), by
    have hcov : CovariantDerivative.ContMDiffCovariantDerivative (LeviCivita g) ∞ := by
      simpa [LeviCivita] using leviCivitaConnectionOfMetric_contMDiffCovariantDerivative g
    intro x
    exact (hcov.contMDiffAt (m := ⊤) (W.contMDiff x) (by simp)).clm_bundle_apply
      (Y.contMDiff x)⟩

theorem metricNabla_flat_second_frame (g : SmoothRiemannianMetric (model 3) M)
    (W E Y : SmoothVectorField M) (x : M) :
    metricNabla0S g (metricNabla0S g (metricFlatTensor g W)) x
      (Fin.cons (E x) (Fin.cons (E x) (fun _ : Fin 1 => Y x))) =
    g.inner x
      (LeviCivita g (covariantVectorSection g W E) x (E x) -
        LeviCivita g W x (LeviCivita g E x (E x))) (Y x) := by
  have hc := nabla0SFun_eval_smooth_slots (LeviCivita g) E
    ![E, Y] (metricNabla0S g (metricFlatTensor g W)) x
  have hm := (LeviCivita_isMetricCompatible g)
    (covariantVectorSection g W E).mdifferentiableAt Y.mdifferentiableAt
    (Set.mem_univ x) (E x)
  change mvfderiv (I := model 3)
    (fun y => g.inner y (covariantVectorSection g W E y) (Y y)) x (E x) = _ at hm
  simp only [Fin.sum_univ_two, metricNabla_flat_eval g W] at hc
  simp only [Matrix.cons_val_zero, Matrix.cons_val_one, Function.update_self,
    Function.update_of_ne (by decide : (0 : Fin 2) ≠ 1),
    Function.update_of_ne (by decide : (1 : Fin 2) ≠ 0)] at hc
  change totalNabla0SFun 2 (LeviCivita g) (metricNabla0S g (metricFlatTensor g W)) x
    (Fin.cons (E x) (Fin.cons (E x) (fun _ : Fin 1 => Y x))) = _
  rw [totalNabla0SFun_apply_section]
  have hslots : (fun i : Fin 2 => (![E, Y] i) x) =
      Fin.cons (E x) (fun _ : Fin 1 => Y x) := by
    funext i
    fin_cases i <;> rfl
  rw [← hslots]
  rw [hc]
  change mvfderiv (I := model 3)
    (fun y => g.inner y (covariantVectorSection g W E y) (Y y)) x (E x) - _ = _
  rw [hm]
  simp only [covariantVectorSection, ContMDiffSection.coeFn_mk, map_sub, sub_apply]
  ring

theorem roughLap_flat_apply (g : SmoothRiemannianMetric (model 3) M)
    (W : SmoothVectorField M) (x : M) (Y : TangentSpace (model 3) x) :
    roughLap0SField g (metricFlatTensor g W) x (fun _ : Fin 1 => Y) =
      g.inner x (rawBundleConnLap g (LeviCivita g) W x) Y := by
  let _ : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩
  have hB : ∀ i j, g.inner x (smoothOrthoFrameBasis g x i)
      (smoothOrthoFrameBasis g x j) = if i = j then (1 : ℝ) else 0 := by
    intro i j
    simp only [smoothOrthoFrameBasis_apply]
    exact smoothOrthoFrame_orthonormal_at_center g x i j
  obtain ⟨Z, hZ⟩ := ContMDiffSection.exists_eq_at
    (I := model 3) (F := Model 3) (V := TangentSpace (model 3))
    (n := (⊤ : ℕ∞)) x Y
  change metricTraceFirstTwo0STensor g
    (metricNabla0S g (metricNabla0S g (metricFlatTensor g W)) x) _ = _
  rw [metricTrace_orthonormal g x (smoothOrthoFrameBasis g x) hB, ← hZ]
  simp only [rawBundleConnLap, map_sum, sum_apply]
  apply Finset.sum_congr rfl
  intro i _
  let E : SmoothVectorField M :=
    ⟨smoothOrthoFrame g x i, smoothOrthoFrame_smooth g x i⟩
  unfold DifferentialGeometry.Geometry.Curvature.covApply
  simpa only [E, ContMDiffSection.coeFn_mk, covariantVectorSection,
    smoothOrthoFrameBasis_apply] using metricNabla_flat_second_frame g W E Z x

theorem weightedRoughLap_flat_apply (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (W : SmoothVectorField M) (x : M)
    (Y : TangentSpace (model 3) x) :
    weightedRoughLaplacianField g f (metricFlatTensor g W) x (fun _ : Fin 1 => Y) =
      g.inner x (vectorDrift g f W x) Y := by
  change roughLap0SField g (metricFlatTensor g W) x (fun _ : Fin 1 => Y) -
    metricNabla0S g (metricFlatTensor g W) x
      (Fin.cons (gradFun g f x) (fun _ : Fin 1 => Y)) = _
  rw [roughLap_flat_apply, metricNabla_flat_eval g W]
  simp only [Fin.cons_zero, Fin.cons_one]
  have hg : gradFun g (paperPotential f) x = -gradFun g f x :=
    paperPotential_gradient (g := g) (f := f) x
  rw [vectorDrift, hg]
  simp only [map_neg, map_add, add_apply, neg_apply, sub_eq_add_neg]

/-- Smooth bundle-valued realization of the actual vector drift operator. -/
def vectorDriftField (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (W : SmoothVectorField M) : SmoothVectorField M :=
  ⟨fun x => inverseMetricSharpFib g x
      (weightedRoughLaplacianField g f (metricFlatTensor g W) x),
    (inverseMetricSharpField g).contMDiff.clm_bundle_apply
      (weightedRoughLaplacianField g f (metricFlatTensor g W)).contMDiff⟩

@[simp] theorem vectorDriftField_apply (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (W : SmoothVectorField M) (x : M) :
    vectorDriftField g f W x = vectorDrift g f W x := by
  apply metricFlatLinear_injective g x
  ext Y
  change g.inner x (inverseMetricSharpFib g x
    (weightedRoughLaplacianField g f (metricFlatTensor g W) x)) Y = _
  rw [inverseMetricSharpFib_inner]
  exact weightedRoughLap_flat_apply g f W x Y

end BryantVerification.Killing
