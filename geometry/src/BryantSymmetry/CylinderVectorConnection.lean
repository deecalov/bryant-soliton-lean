import BryantSymmetry.RoundAngularHeat
import DifferentialGeometry.Geometry.Connection.Cylinder
import DifferentialGeometry.Geometry.Connection.Laplacian.VectorBundleTrace
import DifferentialGeometry.Geometry.Connection.Laplacian.Scaling
import DifferentialGeometry.Geometry.Connection.Laplacian.Trivial
import DifferentialGeometry.Geometry.Operator.Product
import DifferentialGeometry.Geometry.Curvature.Cylinder

noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff BigOperators
namespace BryantVerification.CylinderVector
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.Geometry.VectorField
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.Angular

set_option maxHeartbeats 1800000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩

abbrev SphereVector := SmoothTangent (I := 𝓡 2) (M := SpatialNeckSphere)
abbrev CylinderSection := ContMDiffSection SpatialNeckCylinderModel
  (EuclideanSpace ℝ (Fin 2) × ℝ) ∞ (TangentSpace SpatialNeckCylinderModel : SpatialNeckCylinder → Type _)

def lineMetric : SmoothRiemannianMetric 𝓘(ℝ) ℝ where
  inner := (riemannianMetricVectorSpace ℝ).inner
  symm := (riemannianMetricVectorSpace ℝ).symm
  pos := (riemannianMetricVectorSpace ℝ).pos
  isVonNBounded := (riemannianMetricVectorSpace ℝ).isVonNBounded
  contMDiff := (riemannianMetricVectorSpace ℝ).contMDiff.of_le le_top

def horizontalLift (W : SphereVector) : CylinderSection :=
  productVectorField W (0 : ContMDiffSection 𝓘(ℝ) ℝ ∞ (TangentSpace 𝓘(ℝ) : ℝ → Type _))

def axisSection : CylinderSection := ⟨cylinderAxis,contMDiff_cylinderAxis⟩

@[simp] theorem horizontalLift_apply (W : SphereVector) (x : SpatialNeckCylinder) :
    horizontalLift W x = (W x.1,0) := rfl

@[simp] theorem axisSection_apply (x : SpatialNeckCylinder) : axisSection x = (0,1) := rfl

/-- The true product connection differentiates a horizontal lift only on the sphere. -/
theorem cylinder_cov_horizontal (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (W : SphereVector) (x : SpatialNeckCylinder) (v : TangentSpace SpatialNeckCylinderModel x) :
    LeviCivita (cylinderMetric g) (horizontalLift W) x v =
      (LeviCivita g W x.1 v.1,0) := by
  have hh := leviCivita_productVectorField_apply g lineMetric W
    (0 : ContMDiffSection 𝓘(ℝ) ℝ ∞ (TangentSpace 𝓘(ℝ) : ℝ → Type _)) x v
  have hg : g.prod lineMetric = cylinderMetric g := rfl
  rw [hg] at hh
  have hz := (LeviCivita lineMetric).zero
  change leviCivitaConnectionOfMetric lineMetric (0 : ℝ → ℝ) = 0 at hz
  change LeviCivita (cylinderMetric g) (horizontalLift W) x v =
    (LeviCivita g W x.1 v.1,LeviCivita lineMetric (0 : ℝ → ℝ) x.2 v.2) at hh
  rw [show LeviCivita lineMetric (0 : ℝ → ℝ) = 0 from hz] at hh
  exact hh

theorem cylinder_cov_axis (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (x : SpatialNeckCylinder) (v : TangentSpace SpatialNeckCylinderModel x) :
    LeviCivita (cylinderMetric g) axisSection x v = 0 :=
  leviCivita_cylinderAxis g x v

def sphereCovApply (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (W Y : SphereVector) : SphereVector :=
  ⟨fun x => LeviCivita g W x (Y x), by
    let : CovariantDerivative.ContMDiffCovariantDerivative (LeviCivita g) ∞ := by
      simpa [LeviCivita] using leviCivitaConnectionOfMetric_contMDiffCovariantDerivative g
    exact covApply_contMDiff (LeviCivita g) Y.contMDiff W.contMDiff⟩

/-- No derivative of a chosen product frame is suppressed in this identity. -/
theorem cylinder_second_horizontal
    (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere) (W Y : SphereVector)
    (x : SpatialNeckCylinder) :
    LeviCivita (cylinderMetric g)
        (fun y => LeviCivita (cylinderMetric g) (horizontalLift W) y (horizontalLift Y y))
        x (horizontalLift Y x) -
      LeviCivita (cylinderMetric g) (horizontalLift W) x
        (LeviCivita (cylinderMetric g) (horizontalLift Y) x (horizontalLift Y x)) =
      (LeviCivita g (fun y => LeviCivita g W y (Y y)) x.1 (Y x.1) -
        LeviCivita g W x.1 (LeviCivita g Y x.1 (Y x.1)),0) := by
  have he : (fun y => LeviCivita (cylinderMetric g) (horizontalLift W) y (horizontalLift Y y)) =
      horizontalLift (sphereCovApply g W Y) := by
    funext y
    rw [cylinder_cov_horizontal]
    rfl
  rw [he,cylinder_cov_horizontal,cylinder_cov_horizontal,cylinder_cov_horizontal]
  apply Prod.ext
  · rfl
  · change (0:ℝ)-0=0
    ring

theorem cylinder_second_axis
    (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere) (W : SphereVector)
    (x : SpatialNeckCylinder) :
    LeviCivita (cylinderMetric g)
        (fun y => LeviCivita (cylinderMetric g) (horizontalLift W) y (axisSection y))
        x (axisSection x) -
      LeviCivita (cylinderMetric g) (horizontalLift W) x
        (LeviCivita (cylinderMetric g) axisSection x (axisSection x)) = 0 := by
  have he : (fun y => LeviCivita (cylinderMetric g) (horizontalLift W) y (axisSection y)) = 0 := by
    funext y
    rw [cylinder_cov_horizontal]
    simp only [axisSection_apply,map_zero]
    rfl
  rw [he,cylinder_cov_axis]
  have hz := (LeviCivita (cylinderMetric g)).zero
  rw [hz]
  simp only [map_zero,sub_zero]
  rfl

end BryantVerification.CylinderVector
