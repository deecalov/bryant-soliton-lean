import BryantSymmetry.LocalHeatCoordinates
import BryantSymmetry.LocalMatrixOperator

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
open BryantVerification.Killing BryantVerification.EternalFlow
set_option maxHeartbeats 2400000
set_option synthInstance.maxHeartbeats 200000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))

theorem localHeatOperator_eq_matrix (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (σ : SmoothVectorField M) {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) :
    localHeatOperator g α (localVectorCoordinates α σ) y =
      connectionVectorOperator (localConnectionForm g α) (localMetricFrameCoordinates g α y)
        (localRicciEndomorphism g α y) (localVectorCoordinates α σ) y :=
  (connectionVectorOperator_eq_trace (localConnectionForm g α) (localMetricFrameCoordinates g α y)
    (localRicciEndomorphism g α y) (localVectorCoordinates α σ) y
    (localVectorCoordinates_smoothAt α σ σ.contMDiff hy)
    ((localConnectionForm_smoothAt g α hy).differentiableAt (by simp))).symm

theorem normalizedSoliton_local_matrix_PDE
    {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯}
    (flow : EternalRicciFlow g f) (hs : gradientRicciSoliton g f 0)
    (V : SmoothVectorField M) (r : ℝ) (hr : 0 < r) (d : ℝ) (α : M)
    (t : ℝ) {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) :
    HasDerivAt (fun s => localVectorCoordinates α (normalizedSolitonVector flow r d V s) y)
      (connectionVectorOperator (localConnectionForm (normalizedSolitonMetric flow r hr t) α)
          (localMetricFrameCoordinates (normalizedSolitonMetric flow r hr t) α y)
          (localRicciEndomorphism (normalizedSolitonMetric flow r hr t) α y)
          (localVectorCoordinates α (normalizedSolitonVector flow r d V t)) y -
        localVectorCoordinates α (normalizedSolitonSource flow r d V t) y) t := by
  have hh := normalizedSoliton_local_coordinate_PDE flow hs V r hr d α t hy
  rw [localHeatOperator_eq_matrix (normalizedSolitonMetric flow r hr t) α
    (normalizedSolitonVector flow r d V t) hy] at hh
  exact hh

end BryantVerification.VectorTransport
