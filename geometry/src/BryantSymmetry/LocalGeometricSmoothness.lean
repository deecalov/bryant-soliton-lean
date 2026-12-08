import BryantSymmetry.BasisLinearCoordinates
import BryantSymmetry.NormedCommonMetricBounds
import BryantSymmetry.GeometricHeatSystem

noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
namespace BryantVerification.CGHCoordinates
open DifferentialGeometry DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Tensor.Coordinates
open BryantVerification.UpstreamAdapter BryantVerification.VectorTransport
set_option maxHeartbeats 1000000
set_option synthInstance.maxHeartbeats 200000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E" => Model 3
local notation "Idx" => Fin (Module.finrank ℝ E)
private local instance : IsBoundedSMul ℝ (E →L[ℝ] E →L[ℝ] E) :=
  NormedSpace.toIsBoundedSMul (𝕜 := ℝ) («E» := E →L[ℝ] E →L[ℝ] E)
variable {M : Type*} [TopologicalSpace M] [ChartedSpace E M] [IsManifold (model 3) ∞ M] [T2Space M]
  (g : ℝ → SmoothRiemannianMetric (model 3) M) (α : M) {S : Set ℝ}
  (hgram : chartGramFamilyJointSmoothOn g α S) {t : ℝ} {y : E}
  (ht : t ∈ S) (hy : y ∈ (extChartAt (model 3) α).target)

include hgram ht hy

omit [T2Space M] in
theorem inverseMetric_joint_smooth (i j : Fin 3) :
    ContDiffAt ℝ ∞ (fun p : ℝ × E => (localMetricMatrix (g p.1) α p.2)⁻¹ i j) (t,y) := by
  have hh (i j : Idx) := chartInvGramOnE_joint_contDiffAt g α hgram i j ht
    (by rwa [(isOpen_extChartAt_target (I := model 3) α).interior_eq])
  have hpoly : ContDiffAt ℝ ∞ (fun p : ℝ × E =>
      (basisColumns*(Matrix.of fun i j => chartInvGramOnE (g p.1) α i j p.2)*basisColumns.transpose) i j) (t,y) := by
    simp only [Matrix.mul_apply,Matrix.of_apply]
    fun_prop
  apply hpoly.congr_of_eventuallyEq
  filter_upwards [continuous_snd.continuousAt.preimage_mem_nhds
    ((isOpen_extChartAt_target (I := model 3) α).mem_nhds hy)] with p hp
  exact congrFun (congrFun (localMetricMatrix_inverse_native (g p.1) α hp) i) j

theorem connection_joint_smooth :
    ContDiffAt ℝ ∞ (fun p : ℝ × E => localConnectionForm (g p.1) α p.2) (t,y) := by
  have hh (i j k : Idx) := chartChristoffel_joint_contDiffAt g α hgram i j k ht
    (by rwa [(isOpen_extChartAt_target (I := model 3) α).interior_eq])
  have hpoly : ContDiffAt ℝ ∞ (fun p : ℝ × E =>
      basisBilinear (fun i j k => chartChristoffel (g p.1) α i j k p.2)) (t,y) := by
    unfold basisBilinear
    exact ContDiffAt.sum fun i _ => ContDiffAt.sum fun j _ =>
      ContDiffAt.sum fun k _ => (hh i j k).smul contDiffAt_const
  apply hpoly.congr_of_eventuallyEq
  filter_upwards [continuous_snd.continuousAt.preimage_mem_nhds
    ((isOpen_extChartAt_target (I := model 3) α).mem_nhds hy)] with p hp
  exact localConnectionForm_eq_basisBilinear (g p.1) α hp

theorem ricciEndomorphism_joint_smooth :
    ContDiffAt ℝ ∞ (fun p : ℝ × E => localRicciEndomorphism (g p.1) α p.2) (t,y) := by
  have hi (i j : Idx) := chartInvGramOnE_joint_contDiffAt g α hgram i j ht
    (by rwa [(isOpen_extChartAt_target (I := model 3) α).interior_eq])
  have hr (i j : Idx) := chartRicciTensor_joint_contDiffAt g α hgram i j ht
    (by rwa [(isOpen_extChartAt_target (I := model 3) α).interior_eq])
  have hpoly : ContDiffAt ℝ ∞ (fun p : ℝ × E =>
      basisLinear (fun i k => ∑ j : Idx, chartInvGramOnE (g p.1) α k j p.2*
        chartRicciTensor (g p.1) α i j p.2)) (t,y) := by
    unfold basisLinear
    exact ContDiffAt.sum fun i _ => ContDiffAt.sum fun k _ =>
      (ContDiffAt.sum fun j _ => (hi k j).mul (hr i j)).smul contDiffAt_const
  apply hpoly.congr_of_eventuallyEq
  filter_upwards [continuous_snd.continuousAt.preimage_mem_nhds
    ((isOpen_extChartAt_target (I := model 3) α).mem_nhds hy)] with p hp
  rw [← basisLinear_reconstruct (localRicciEndomorphism (g p.1) α p.2)]
  congr 1
  funext i k
  exact localRicciEndomorphism_native (g p.1) α hp i k

end BryantVerification.CGHCoordinates
