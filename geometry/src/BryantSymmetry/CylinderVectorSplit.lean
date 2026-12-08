import BryantSymmetry.CylinderVerticalConnection

noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff BigOperators
namespace BryantVerification.CylinderVector
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩
private local instance : NeZero (Module.finrank ℝ (EuclideanSpace ℝ (Fin 2) × ℝ)) := ⟨by simp⟩

def splitField (W : SphereVector) (u : C^∞⟮𝓡 2,SpatialNeckSphere;ℝ⟯) : CylinderSection :=
  horizontalLift W+verticalLift u

@[simp] theorem splitField_apply (W : SphereVector) (u : C^∞⟮𝓡 2,SpatialNeckSphere;ℝ⟯)
    (x : SpatialNeckCylinder) : splitField W u x=(W x.1,u x.1) := by
  change horizontalLift W x+verticalLift u x=_
  rw [horizontalLift_apply,verticalLift_apply]
  change ((W x.1,(0:ℝ))+((0:TangentSpace (𝓡 2) x.1),u x.1) :
    TangentSpace (𝓡 2) x.1 × ℝ)=(W x.1,u x.1)
  simp

theorem cylinder_rawLap_add
    (G : SmoothRiemannianMetric SpatialNeckCylinderModel SpatialNeckCylinder)
    (U V : CylinderSection) (x : SpatialNeckCylinder) :
    rawBundleConnLap G (LeviCivita G) (U+V) x =
      rawBundleConnLap G (LeviCivita G) U x+rawBundleConnLap G (LeviCivita G) V x := by
  let cov := LeviCivita G
  let : CovariantDerivative.ContMDiffCovariantDerivative cov ∞ := by
    simpa [cov,LeviCivita] using leviCivitaConnectionOfMetric_contMDiffCovariantDerivative G
  have hsum (y : SpatialNeckCylinder) : cov (U+V) y=cov U y+cov V y :=
    cov.isCovariantDerivativeOnUniv.add (U.contMDiff.mdifferentiable (by simp) y)
      (V.contMDiff.mdifferentiable (by simp) y)
  have hfirst (Y : CylinderSection) :
      (fun y => cov (U+V) y (Y y))=(fun y => cov U y (Y y)+cov V y (Y y)) := by
    funext y
    rw [hsum]
    rfl
  have hreg (Z Y : CylinderSection) : ContMDiff SpatialNeckCylinderModel
      (SpatialNeckCylinderModel.prod 𝓘(ℝ,EuclideanSpace ℝ (Fin 2) × ℝ)) ∞
      (fun y => TotalSpace.mk' (EuclideanSpace ℝ (Fin 2) × ℝ) y (cov Z y (Y y))) :=
    covApply_contMDiff cov Y.contMDiff Z.contMDiff
  unfold rawBundleConnLap
  rw [← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro i _
  let Y : CylinderSection := ⟨smoothOrthoFrame G x i,smoothOrthoFrame_smooth G x i⟩
  change cov (fun y => cov (U+V) y (Y y)) x (Y x)-cov (U+V) x (LeviCivita G Y x (Y x)) =
    (cov (fun y => cov U y (Y y)) x (Y x)-cov U x (LeviCivita G Y x (Y x)))+
    (cov (fun y => cov V y (Y y)) x (Y x)-cov V x (LeviCivita G Y x (Y x)))
  rw [hfirst Y,hsum]
  have hsecond := cov.isCovariantDerivativeOnUniv.add
    ((hreg U Y).mdifferentiable (by simp) x) ((hreg V Y).mdifferentiable (by simp) x)
  change cov (fun y => cov U y (Y y)+cov V y (Y y)) x =
    cov (fun y => cov U y (Y y)) x+cov (fun y => cov V y (Y y)) x at hsecond
  rw [hsecond]
  simp only [add_apply]
  abel

theorem cylinder_split_rawLap
    (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (W : SphereVector) (u : C^∞⟮𝓡 2,SpatialNeckSphere;ℝ⟯) (x : SpatialNeckCylinder) :
    rawBundleConnLap (cylinderMetric g) (LeviCivita (cylinderMetric g)) (splitField W u) x =
      (rawBundleConnLap g (LeviCivita g) W x.1,ΔG g u x.1) := by
  have hh := cylinder_rawLap_add (cylinderMetric g) (horizontalLift W) (verticalLift u) x
  rw [cylinder_horizontal_rawLap,cylinder_vertical_rawLap] at hh
  change rawBundleConnLap (cylinderMetric g) (LeviCivita (cylinderMetric g)) (splitField W u) x =
    (rawBundleConnLap g (LeviCivita g) W x.1,(0:ℝ))+
      ((0:TangentSpace (𝓡 2) x.1),ΔG g u x.1) at hh
  rw [hh]
  change ((rawBundleConnLap g (LeviCivita g) W x.1,(0:ℝ))+
    ((0:TangentSpace (𝓡 2) x.1),ΔG g u x.1) :
    TangentSpace (𝓡 2) x.1 × ℝ) = _
  simp only [Prod.mk_add_mk,add_zero,zero_add]

theorem cylinder_ricciSharp
    (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (x : SpatialNeckCylinder) (v : TangentSpace SpatialNeckCylinderModel x) :
    ricciSharp (cylinderMetric g) x v=(ricciSharp g x.1 v.1,0) := by
  apply SmoothRiemannianMetric.eq_of_inner_eq (cylinderMetric g)
  intro w
  rw [inner_ricciSharp,ricciTensor_cylinderMetric,cylinderMetric_inner,inner_ricciSharp]
  simp

theorem cylinder_vector_operator_split
    (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (W : SphereVector) (u : C^∞⟮𝓡 2,SpatialNeckSphere;ℝ⟯) (x : SpatialNeckCylinder) :
    rawBundleConnLap (cylinderMetric g) (LeviCivita (cylinderMetric g)) (splitField W u) x+
      ricciSharp (cylinderMetric g) x (splitField W u x) =
      (rawBundleConnLap g (LeviCivita g) W x.1+ricciSharp g x.1 (W x.1),ΔG g u x.1) := by
  rw [cylinder_split_rawLap,cylinder_ricciSharp,splitField_apply]
  change ((rawBundleConnLap g (LeviCivita g) W x.1,ΔG g u x.1)+
    (ricciSharp g x.1 (W x.1),0) : TangentSpace (𝓡 2) x.1 × ℝ) = _
  simp only [Prod.mk_add_mk,add_zero]

end BryantVerification.CylinderVector
