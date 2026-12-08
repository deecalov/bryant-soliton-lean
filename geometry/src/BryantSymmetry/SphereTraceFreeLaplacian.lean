import BryantSymmetry.CylinderCurvatureBlocks
import DifferentialGeometry.Geometry.Connection.MetricTrace.Higher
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

open DifferentialGeometry.Tensor.RSTensor DifferentialGeometry.Tensor.Coordinates

def sphereTrace (A : SphereCov 2) : C^∞⟮𝓡 2,S;ℝ⟯ :=
  ⟨fun y => metricTracePair0SAt roundAngularMetric (A y), trace02_smooth roundAngularMetric A⟩

def halfTrace (A : SphereCov 2) : C^∞⟮𝓡 2,S;ℝ⟯ :=
  ⟨fun y => (1/2:ℝ) * sphereTrace A y, contMDiff_const.mul (sphereTrace A).contMDiff⟩

def conformalSphere (f : C^∞⟮𝓡 2,S;ℝ⟯) : SphereCov 2 :=
  tensor0SFieldSmulByFun (n := ∞) (s := 2) f f.contMDiff (metricTensorField roundAngularMetric)

def sphereTraceFree (A : SphereCov 2) : SphereCov 2 := A - conformalSphere (halfTrace A)

theorem sphereTraceFree_apply (A : SphereCov 2) (y : S) (v w : TangentSpace (𝓡 2) y) :
    sphereTraceFree A y (vec2 v w) =
      A y (vec2 v w) - (1/2:ℝ)*sphereTrace A y*roundAngularMetric.inner y v w := by
  change _ - ((1/2:ℝ)*sphereTrace A y)*metricTensorField roundAngularMetric y (vec2 v w) = _
  rw [metricTensorField_apply]
  rfl

theorem sphereTrace_roughLap (A : SphereCov 2) (y : S) :
    ΔG roundAngularMetric (sphereTrace A) y = sphereTrace (roughLap0SField roundAngularMetric A) y := by
  classical
  let g := roundAngularMetric
  let C := metricCov g
  let hC := metricCov_smooth g
  have hmc : IsMetricCompatible C g := leviCivitaConnectionOfMetric_isMetricCompatible g
  let f := sphereTrace A
  let H := hessianSec C hC (fun z => f z) f.contMDiff
  have hL : ΔG g f y = metricTracePair0SAt g (H y) := by
    refine (laplacian_levi_eq g f.contMDiff y).symm.trans ?_
    exact ScalarLaplacianRealizesTraceAt.eq_trace C g f _
      (scalarLap_smooth C hC g hmc f f.contMDiff)
  obtain ⟨b,hb⟩ := exists_orthonormal_basis g y
  let N := metricNabla0S g (metricNabla0S g A)
  have hH (i) : H y (vec2 (b i) (b i)) = ∑ j, N y (vec4 (b i) (b i) (b j) (b j)) := by
    have hh := nabla2Trace02 C hC g hmc A b _ (metricInverseInBasis_identity_of_orthonormal g b hb)
      (b i) (b i)
    change H y (vec2 (b i) (b i)) = ∑ j, ∑ k, identityInvMetric j k *
      N y (vec4 (b i) (b i) (b j) (b k)) at hh
    simpa [identityInvMetric, diagonalInvMetric] using hh
  change ΔG g f y = metricTracePair0SAt g (roughLap0SField g A y)
  rw [hL, sphereTrace_sum g y b hb, sphereTrace_sum g y b hb]
  simp_rw [hH]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro j _
  change _ = metricTraceFirstTwo0STensor g (N y) (vec2 (b j) (b j))
  rw [metricTrace_orthonormal g y b hb]
  apply Finset.sum_congr rfl
  intro i _
  congr 1
  funext k
  fin_cases k <;> rfl

private theorem zeroWeight_roughLap {k : ℕ} (A : SphereCov k) (y : S) :
    weightedRoughLaplacian0S roundAngularMetric (ContMDiffMap.const 0) A y =
      roughLap0SField roundAngularMetric A y := by
  change _ - tensor0SCurry k y _ (gradFun roundAngularMetric (fun _ : S => 0) y) = _
  rw [DifferentialGeometry.Geometry.Operator.gradFun_const, map_zero, sub_zero]
  rfl

private theorem conformalSphere_roughLap (u : C^∞⟮𝓡 2,S;ℝ⟯) (y : S) :
    roughLap0SField roundAngularMetric (conformalSphere u) y =
      (ΔG roundAngularMetric u y) • metricTensorField roundAngularMetric y := by
  rw [← zeroWeight_roughLap, conformalSphere, weightedRoughLaplacian0S_smul_metric, weightedLaplacian_apply]
  change (_ - roundAngularMetric.inner y (gradFun roundAngularMetric (fun _ : S => 0) y) _) • _ = _
  rw [DifferentialGeometry.Geometry.Operator.gradFun_const, map_zero, zero_apply, sub_zero]

theorem sphereTraceFree_roughLap (A : SphereCov 2) (y : S) (v w : TangentSpace (𝓡 2) y) :
    roughLap0SField roundAngularMetric (sphereTraceFree A) y (vec2 v w) =
      sphereTraceFree (roughLap0SField roundAngularMetric A) y (vec2 v w) := by
  rw [sphereTraceFree, roughLap0SField, metricNabla0S_sub, covDiv0SField_sub]
  change roughLap0SField roundAngularMetric A y (vec2 v w) -
    roughLap0SField roundAngularMetric (conformalSphere (halfTrace A)) y (vec2 v w) = _
  rw [conformalSphere_roughLap, sphereTraceFree_apply]
  have hh : ΔG roundAngularMetric (halfTrace A) y = (1/2:ℝ)*ΔG roundAngularMetric (sphereTrace A) y :=
    BryantVerification.CylinderHeat.smooth_laplacian_const_mul roundAngularMetric _ (sphereTrace A).contMDiff (1/2) y
  rw [hh, sphereTrace_roughLap]
  change _ - _ * metricTensorField roundAngularMetric y (vec2 v w) = _
  rw [metricTensorField_apply]
  rfl

end BryantVerification.CylinderTensor
