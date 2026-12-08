import BryantSymmetry.CylinderVectorLaplacian
import BryantSymmetry.CylinderScalarLaplacian
import DifferentialGeometry.Geometry.Connection.Laplacian.Map

noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff BigOperators
namespace BryantVerification.CylinderVector
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions

set_option maxHeartbeats 1800000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩

def verticalLift (u : C^∞⟮𝓡 2,SpatialNeckSphere;ℝ⟯) : CylinderSection :=
  ⟨fun x => u x.1 • axisSection x,
    (u.contMDiff.comp contMDiff_fst).smul_section axisSection.contMDiff⟩

@[simp] theorem verticalLift_apply (u : C^∞⟮𝓡 2,SpatialNeckSphere;ℝ⟯)
    (x : SpatialNeckCylinder) : verticalLift u x = (0,u x.1) := by
  change u x.1 • ((0:EuclideanSpace ℝ (Fin 2)),(1:ℝ)) = _
  simp

theorem cylinder_scalar_fst_derivative (u : C^∞⟮𝓡 2,SpatialNeckSphere;ℝ⟯)
    (x : SpatialNeckCylinder) (v : TangentSpace SpatialNeckCylinderModel x) :
    mvfderiv SpatialNeckCylinderModel (fun y : SpatialNeckCylinder => u y.1) x v =
      mvfderiv (𝓡 2) u x.1 v.1 := by
  have hh := mvfderiv_comp_apply x
    (u.contMDiff.mdifferentiableAt (by simp)) mdifferentiableAt_fst v
  rw [mfderiv_fst] at hh
  exact hh

theorem cylinder_cov_vertical (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (u : C^∞⟮𝓡 2,SpatialNeckSphere;ℝ⟯) (x : SpatialNeckCylinder)
    (v : TangentSpace SpatialNeckCylinderModel x) :
    LeviCivita (cylinderMetric g) (verticalLift u) x v =
      (0,mvfderiv (𝓡 2) u x.1 v.1) := by
  have hh := congrArg (fun L => L v)
    ((LeviCivita (cylinderMetric g)).isCovariantDerivativeOnUniv.leibniz
      (axisSection.contMDiff.mdifferentiableAt (by simp))
      ((u.contMDiff.comp contMDiff_fst).mdifferentiableAt (by simp)))
  change LeviCivita (cylinderMetric g) (verticalLift u) x v = _ at hh
  simp only [add_apply,ContinuousLinearMap.smulRight_apply,
    smul_apply,cylinder_cov_axis,smul_zero,zero_add] at hh
  change LeviCivita (cylinderMetric g) (verticalLift u) x v =
    mvfderiv SpatialNeckCylinderModel (fun y : SpatialNeckCylinder => u y.1) x v • axisSection x at hh
  rw [cylinder_scalar_fst_derivative] at hh
  rw [hh]
  change _ • ((0:EuclideanSpace ℝ (Fin 2)),(1:ℝ)) = _
  simp

/-- Multiplication by the genuinely parallel axis commutes with the rough Laplacian. -/
theorem cylinder_vertical_rawLap
    (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (u : C^∞⟮𝓡 2,SpatialNeckSphere;ℝ⟯) (x : SpatialNeckCylinder) :
    rawBundleConnLap (cylinderMetric g) (LeviCivita (cylinderMetric g)) (verticalLift u) x =
      (0,ΔG g u x.1) := by
  let D := CovariantDerivative.trivial SpatialNeckCylinderModel SpatialNeckCylinder ℝ
  have hD : CovariantDerivative.ContMDiffCovariantDerivative D ∞ :=
    CovariantDerivative.trivial_contMDiff SpatialNeckCylinderModel SpatialNeckCylinder ℝ ∞
  let C := LeviCivita (cylinderMetric g)
  let φ (y : SpatialNeckCylinder) : ℝ →ₗ[ℝ] TangentSpace SpatialNeckCylinderModel y :=
    { toFun := fun a => a • axisSection y
      map_add' := by intro a b; exact add_smul a b _
      map_smul' := by intro a b; exact mul_smul a b _ }
  have hmap (S : SpatialNeckCylinder → ℝ)
      (hS : ContMDiff SpatialNeckCylinderModel (SpatialNeckCylinderModel.prod 𝓘(ℝ,ℝ)) 1
        (fun y => TotalSpace.mk' ℝ y (S y)))
      (y : SpatialNeckCylinder) (X : TangentSpace SpatialNeckCylinderModel y) :
      C (fun z => φ z (S z)) y X=φ y (D S y X) := by
    have hSd : MDifferentiableAt SpatialNeckCylinderModel 𝓘(ℝ,ℝ) S y :=
      ((contMDiffAt_section (F := ℝ) (E := Bundle.Trivial SpatialNeckCylinder ℝ) y).mp
        (hS y)).mdifferentiableAt one_ne_zero
    have hh := congrArg (fun L => L X)
      (C.isCovariantDerivativeOnUniv.leibniz
        (axisSection.contMDiff.mdifferentiableAt (by simp)) hSd)
    change C (fun z => S z • axisSection z) y X =
      S y • C axisSection y X+mvfderiv SpatialNeckCylinderModel S y X • axisSection y at hh
    rw [cylinder_cov_axis,smul_zero,zero_add] at hh
    exact hh
  have hu : ContMDiff SpatialNeckCylinderModel 𝓘(ℝ,ℝ) ∞
      (fun y : SpatialNeckCylinder => u y.1) := u.contMDiff.comp contMDiff_fst
  have hR : ContMDiff SpatialNeckCylinderModel (SpatialNeckCylinderModel.prod 𝓘(ℝ,ℝ)) 2
      (fun y : SpatialNeckCylinder => TotalSpace.mk' ℝ y (u y.1)) := by
    intro y
    exact (contMDiffAt_section (F := ℝ) (E := Bundle.Trivial SpatialNeckCylinder ℝ) y).mpr
      ((hu y).of_le (by decide))
  have hh := CovariantDerivative.rawBundleConnLap_map D hD C φ hmap (cylinderMetric g)
    (fun y : SpatialNeckCylinder => u y.1) hR x
  change rawBundleConnLap (cylinderMetric g) (LeviCivita (cylinderMetric g)) (verticalLift u) x =
    rawBundleConnLap (cylinderMetric g) D (fun y : SpatialNeckCylinder => u y.1) x • axisSection x at hh
  rw [rawBundleConnLap_trivial_eq_laplacian (cylinderMetric g) ((hu x).of_le (by decide)),
    laplacian_levi_eq (cylinderMetric g) hu x,cylinder_scalar_laplacian] at hh
  rw [hh]
  change _ • ((0:EuclideanSpace ℝ (Fin 2)),(1:ℝ)) = _
  simp

end BryantVerification.CylinderVector
