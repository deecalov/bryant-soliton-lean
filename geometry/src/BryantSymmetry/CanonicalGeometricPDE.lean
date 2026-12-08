import BryantSymmetry.LocalGeometricMatrixPDE
import BryantSymmetry.LocalMetricPositivity
import BryantSymmetry.CanonicalCoefficientBounds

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

def canonicalVectorOperator (a : Matrix (Fin 3) (Fin 3) ℝ)
    (Γ : Model 3 → Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3)
    (R : Model 3 →L[ℝ] Model 3) (u : Model 3 → Model 3) (y : Model 3) : Model 3 :=
  (∑ i, ∑ j, a i j • localHessianPrincipal u (localModelBasis i) (localModelBasis j) y) +
    (∑ j, canonicalConnectionFirst a (Γ y) j (fderiv ℝ u y (localModelBasis j))) +
    canonicalConnectionZero a Γ R y (u y)

theorem connectionVectorOperator_eq_canonical {ι : Type*} [Fintype ι]
    (Γ : Model 3 → Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3)
    (A : ι → Model 3) (R : Model 3 →L[ℝ] Model 3) (u : Model 3 → Model 3) (y : Model 3) :
    connectionVectorOperator Γ A R u y = canonicalVectorOperator (connectionPrincipalMatrix A) Γ R u y := by
  unfold connectionVectorOperator canonicalVectorOperator
  simp_rw [connectionFirstCoefficient_eq_principal_contraction, connectionZeroCoefficient_eq_canonical]

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))

theorem localHeatOperator_eq_canonical (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (σ : SmoothVectorField M) {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) :
    localHeatOperator g α (localVectorCoordinates α σ) y =
      canonicalVectorOperator (localMetricMatrix g α y)⁻¹ (localConnectionForm g α)
        (localRicciEndomorphism g α y) (localVectorCoordinates α σ) y := by
  rw [localHeatOperator_eq_matrix g α σ hy, connectionVectorOperator_eq_canonical,
    local_principal_eq_inverse_metric g α hy]

theorem normalizedSoliton_canonical_coordinate_PDE
    {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯}
    (flow : EternalRicciFlow g f) (hs : gradientRicciSoliton g f 0)
    (V : SmoothVectorField M) (r : ℝ) (hr : 0 < r) (d : ℝ) (α : M)
    (t : ℝ) {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) :
    HasDerivAt (fun s => localVectorCoordinates α (normalizedSolitonVector flow r d V s) y)
      (canonicalVectorOperator (localMetricMatrix (normalizedSolitonMetric flow r hr t) α y)⁻¹
          (localConnectionForm (normalizedSolitonMetric flow r hr t) α)
          (localRicciEndomorphism (normalizedSolitonMetric flow r hr t) α y)
          (localVectorCoordinates α (normalizedSolitonVector flow r d V t)) y -
        localVectorCoordinates α (normalizedSolitonSource flow r d V t) y) t := by
  have hh := normalizedSoliton_local_coordinate_PDE flow hs V r hr d α t hy
  rw [localHeatOperator_eq_canonical (normalizedSolitonMetric flow r hr t) α
    (normalizedSolitonVector flow r d V t) hy] at hh
  exact hh

end BryantVerification.VectorTransport
