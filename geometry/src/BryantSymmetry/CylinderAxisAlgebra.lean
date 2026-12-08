import BryantSymmetry.GradientNormalization
import DifferentialGeometry.Geometry.Curvature.Cylinder
import DifferentialGeometry.Geometry.Curvature.RoundSphere
import DifferentialGeometry.Geometry.Curvature.RicciRestriction
import DifferentialGeometry.Geometry.Metric.RestrictedCylinderAxis
import DifferentialGeometry.Geometry.Metric.Convergence.Metric.UniformEquivalence
import DifferentialGeometry.Geometry.Flow.RicciFlow.Perelman.KappaSolutions.MetricRicciDifference

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold Topology ContDiff
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 600000
namespace BryantVerification.CylinderGradient
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2 + 1) := ⟨by simp⟩

theorem unitCylinderMetric_eq_cylinderMetric :
    unitCylinderMetric = cylinderMetric (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)) := by
  apply SmoothRiemannianMetric.ext_inner
  rintro ⟨y, z⟩ ⟨v, a⟩ ⟨w, b⟩
  rw [unitCylinderMetric_inner, cylinderMetric_inner]

theorem unitCylinder_ricci_quad (p : SpatialNeckCylinder) (v : TangentSpace SpatialNeckCylinderModel p) :
    ricciTensor unitCylinderMetric p v v = unitCylinderMetric.inner p v v - v.2 ^ 2 := by
  rw [unitCylinderMetric_eq_cylinderMetric, ricciTensor_cylinderMetric, ricciTensor_roundSphere,
    cylinderMetric_inner]
  norm_num
  ring

theorem restrictedUnitCylinder_ricci_quad (U : TopologicalSpace.Opens SpatialNeckCylinder)
    (p : U) (v : TangentSpace SpatialNeckCylinderModel p) :
    ricciTensor (unitCylinderMetric.restrictOpen U) p v v =
      (unitCylinderMetric.restrictOpen U).inner p v v - v.2 ^ 2 := by
  rw [ricciTensor_restrictOpen]
  simp only [mfderiv_subtype_val_apply, SmoothRiemannianMetric.restrictOpen_inner]
  exact unitCylinder_ricci_quad (p : SpatialNeckCylinder) v

theorem restrictedUnitCylinder_ricci_nonneg (U : TopologicalSpace.Opens SpatialNeckCylinder)
    (p : U) (v : TangentSpace SpatialNeckCylinderModel p) :
    0 ≤ ricciTensor (unitCylinderMetric.restrictOpen U) p v v := by
  rw [ricciTensor_restrictOpen, unitCylinderMetric_eq_cylinderMetric, ricciTensor_cylinderMetric,
    ricciTensor_roundSphere]
  norm_num

theorem restrictedUnitCylinder_axis_distance (U : TopologicalSpace.Opens SpatialNeckCylinder)
    (p : U) (v : TangentSpace SpatialNeckCylinderModel p) (σ : ℝ) :
    (unitCylinderMetric.restrictOpen U).inner p
      (v - σ • restrictedCylinderAxis U p) (v - σ • restrictedCylinderAxis U p) =
      (unitCylinderMetric.restrictOpen U).inner p v v + σ ^ 2 - 2 * σ * v.2 := by
  rcases p with ⟨⟨y, z⟩, hp⟩
  rcases v with ⟨V, a⟩
  simp only [SmoothRiemannianMetric.restrictOpen_inner]
  change unitCylinderMetric.inner (y, z) (V - σ • 0, a - σ * 1) (V - σ • 0, a - σ * 1) =
    unitCylinderMetric.inner (y, z) (V, a) (V, a) + σ ^ 2 - 2 * σ * a
  rw [unitCylinderMetric_inner, unitCylinderMetric_inner]
  simp only [smul_zero, sub_zero]
  ring

theorem signed_axis_algebra {q z a b : ℝ} (hq : |q - 1| ≤ a) (hR : 0 ≤ q - z ^ 2)
    (hRb : q - z ^ 2 ≤ b) :
    ∃ σ : ℝ, (σ = 1 ∨ σ = -1) ∧ q + σ ^ 2 - 2 * σ * z ≤ a + 2 * b := by
  have hqq := abs_le.mp hq
  have hb : 0 ≤ b := hR.trans hRb
  by_cases hz : 0 ≤ z
  · refine ⟨1, Or.inl rfl, ?_⟩
    by_cases hz1 : 1 ≤ z
    · nlinarith
    · have hzz := mul_nonneg hz (show 0 ≤ 1 - z by linarith)
      nlinarith
  · refine ⟨-1, Or.inr rfl, ?_⟩
    by_cases hz1 : z ≤ -1
    · nlinarith
    · have hzz := mul_nonneg (show 0 ≤ -z by linarith) (show 0 ≤ 1 + z by linarith)
      nlinarith

end BryantVerification.CylinderGradient

