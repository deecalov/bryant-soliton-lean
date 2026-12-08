import BryantSymmetry.CylinderTensorRestriction
noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff BigOperators Topology
namespace BryantVerification.CylinderTensor
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.Angular BryantVerification.CylinderVector BryantVerification.Killing
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 2400000
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩
local notation "S" => SpatialNeckSphere
local notation "Cyl" => SpatialNeckCylinder
local notation "Ic" => SpatialNeckCylinderModel
local notation "E₂" => EuclideanSpace ℝ (Fin 2)

def insertAxis {k : ℕ} (A : CylinderCov (k+1)) : CylinderCov k := tensorInsertField A axisSection

theorem insertAxis_apply {k : ℕ} (A : CylinderCov (k+1)) (x : Cyl) (v : Fin k → TangentSpace Ic x) :
    insertAxis A x v = A x (Fin.cons (axisSection x) v) := rfl

theorem heightInvariant_insertAxis {k : ℕ} (A : CylinderCov (k+1)) (hi : HeightInvariant A) :
    HeightInvariant (insertAxis A) := fun y z v => hi y z (Fin.cons (axisSection (y,z)) v)

theorem insertAxis_roughLap {k : ℕ} (g : SmoothRiemannianMetric (𝓡 2) S) (A : CylinderCov (k+1))
    (x : Cyl) (v : Fin k → TangentSpace Ic x) :
    roughLap0SField (cylinderMetric g) (insertAxis A) x v =
      roughLap0SField (cylinderMetric g) A x (Fin.cons (axisSection x) v) := by
  let G := cylinderMetric g
  let C := LeviCivita G
  let : CovariantDerivative.ContMDiffCovariantDerivative C ∞ := by
    simpa [C, LeviCivita] using leviCivitaConnectionOfMetric_contMDiffCovariantDerivative G
  let D := C.multilinear (k+1)
  let E := C.multilinear k
  let φ (y : Cyl) : Tensor0SSpace (k+1) Ic y →ₗ[ℝ] Tensor0SSpace k Ic y :=
    { toFun := fun T => T.curryLeft (axisSection y)
      map_add' := fun _ _ => rfl
      map_smul' := fun _ _ => rfl }
  have hh := CovariantDerivative.rawBundleConnLap_map D (C.multilinear_contMDiff (k+1)) E φ
    (fun T hT y X => by
      apply ContinuousMultilinearMap.ext
      intro w
      have hz := C.multilinear_apply_succ k ((hT y).mdifferentiableAt one_ne_zero)
        (axisSection.contMDiff.mdifferentiableAt (by simp)) X w
      rw [cylinder_cov_axis] at hz
      have hz0 : T y (Fin.cons 0 w) = 0 := (T y).map_coord_zero 0 (by simp)
      rw [hz0,sub_zero] at hz
      exact hz.symm) G (fun y => A y) (A.contMDiff.of_le (by decide)) x
  change rawBundleConnLap G ((LeviCivita G).multilinear k) (fun y => insertAxis A y) x =
    φ x (rawBundleConnLap G ((LeviCivita G).multilinear (k+1)) (fun y => A y) x) at hh
  rw [rawBundleConnLap_multilinear_eq_roughLap0SField,rawBundleConnLap_multilinear_eq_roughLap0SField] at hh
  exact congrArg (fun T => T v) hh

def sphereScalar (A : SphereCov 0) : C^∞⟮𝓡 2,S;ℝ⟯ :=
  ⟨fun y => A y Fin.elim0, by
    intro y
    have h := TensorMultilinear.contMDiffAt_section_apply
      (fun z => A z) (A.contMDiff y) (fun i => i.elim0) (fun i => i.elim0)
    apply h.congr_of_eventuallyEq
    exact Filter.Eventually.of_forall fun z => congrArg (fun w => A z w) (Subsingleton.elim _ _)⟩

theorem sphereScalar_roughLap (g : SmoothRiemannianMetric (𝓡 2) S) (A : SphereCov 0) (y : S) :
    roughLap0SField g A y Fin.elim0 = ΔG g (sphereScalar A) y := by
  let C := LeviCivita g
  let : CovariantDerivative.ContMDiffCovariantDerivative C ∞ := by
    simpa [C,LeviCivita] using leviCivitaConnectionOfMetric_contMDiffCovariantDerivative g
  let D := C.multilinear 0
  let E := CovariantDerivative.trivial (𝓡 2) S ℝ
  let φ (z : S) : Tensor0SSpace 0 (𝓡 2) z →ₗ[ℝ] ℝ :=
    { toFun := fun T => T Fin.elim0, map_add' := fun _ _ => rfl, map_smul' := fun _ _ => rfl }
  have hh := CovariantDerivative.rawBundleConnLap_map D (C.multilinear_contMDiff 0) E φ
    (fun T _ z X => (C.multilinear_apply_zero T z X Fin.elim0).symm) g
    (fun z => A z) (A.contMDiff.of_le (by decide)) y
  change rawBundleConnLap g E (fun z => sphereScalar A z) y =
    (rawBundleConnLap g ((LeviCivita g).multilinear 0) (fun z => A z) y) Fin.elim0 at hh
  rw [rawBundleConnLap_multilinear_eq_roughLap0SField, rawBundleConnLap_trivial_eq_laplacian g
    (((sphereScalar A).contMDiff y).of_le (by decide)), laplacian_levi_eq g (sphereScalar A).contMDiff] at hh
  exact hh.symm

theorem sphereTensor_roughLap_scaled {k : ℕ} (c : ℝ) (hc : 0<c)
    (g : SmoothRiemannianMetric (𝓡 2) S) (A : SphereCov k) (y : S) :
    roughLap0SField (scaleMetric c hc g) A y = c⁻¹ • roughLap0SField g A y := by
  let C := LeviCivita g
  let : CovariantDerivative.ContMDiffCovariantDerivative C ∞ := by
    simpa [C,LeviCivita] using leviCivitaConnectionOfMetric_contMDiffCovariantDerivative g
  let D := C.multilinear k
  have hD := C.multilinear_contMDiff k
  have h := rawBundleConnLap_scaleMetric c hc g D (σ := fun z => A z) (x := y)
    ((hD.contMDiffAt (m := 1) ((A.contMDiff y).of_le (by decide : (2 : WithTop ℕ∞) ≤ ∞)) (by norm_num)).mdifferentiableAt (by simp))
  rw [← rawBundleConnLap_multilinear_eq_roughLap0SField, ← rawBundleConnLap_multilinear_eq_roughLap0SField,
    show LeviCivita (scaleMetric c hc g) = C from lcConn_scaleMetric c hc g]
  exact h

def axialComponent (A : CylinderTwoTensor) := sphereScalar (sphereRestriction (insertAxis (insertAxis A)))
def mixedComponent (A : CylinderTwoTensor) : SphereCov 1 := sphereRestriction (insertAxis A)

end BryantVerification.CylinderTensor
