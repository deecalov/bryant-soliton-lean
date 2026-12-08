import BryantSymmetry.BasisConnectionBounds

noncomputable section
set_option autoImplicit false
open Bundle Manifold Set
open scoped Manifold ContDiff BigOperators Matrix
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Tensor.Coordinates
open BryantVerification.UpstreamAdapter
set_option maxHeartbeats 2400000
set_option synthInstance.maxHeartbeats 200000
set_option backward.isDefEq.respectTransparency false
local notation "E" => Model 3
local notation "Idx" => Fin (Module.finrank ℝ E)

def basisColumns : Matrix (Fin 3) Idx ℝ := fun k i => chartModelBasis E i k
def basisCoordinates : Matrix Idx (Fin 3) ℝ := fun i k => (chartModelBasis E).repr (localModelBasis k) i

theorem basisColumns_mul_coordinates : basisColumns*basisCoordinates = 1 := by
  ext k l
  change (∑ i : Idx, (chartModelBasis E i k)*(chartModelBasis E).repr (localModelBasis l) i) = _
  have hh := congrArg (fun v : E => v k) ((chartModelBasis E).sum_repr (localModelBasis l))
  simpa only [Finset.sum_apply,Pi.smul_apply,smul_eq_mul,localModelBasis,Pi.single_apply,
    Matrix.one_apply,mul_comm,eq_comm] using hh

theorem basisCoordinates_mul_columns : basisCoordinates*basisColumns = 1 := by
  ext i j
  have hh := congrArg (fun v : E => (chartModelBasis E).repr v i) (localModelBasis_sum (chartModelBasis E j))
  simpa only [basisCoordinates,basisColumns,Matrix.mul_apply,map_sum,map_smul,Finsupp.coe_finsetSum,
    Finset.sum_apply,Finsupp.coe_smul,Pi.smul_apply,smul_eq_mul,Module.Basis.repr_self,
    Finsupp.single_apply,Matrix.one_apply,mul_comm,eq_comm] using hh

variable {M : Type*} [TopologicalSpace M] [ChartedSpace E M] [IsManifold (model 3) ∞ M] [T2Space M]
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup E)
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ E)

omit [T2Space M] in
theorem localMetricMatrix_native (g : SmoothRiemannianMetric (model 3) M) (α : M) (y : E) :
    localMetricMatrix g α y = basisCoordinates.transpose *
      chartGramMatrix g α ((extChartAt (model 3) α).symm y) * basisCoordinates := by
  rw [Matrix.mul_assoc]
  ext k l
  change g.inner _ (trivFromE (model 3) α _ (localModelBasis k))
    (trivFromE (model 3) α _ (localModelBasis l)) = _
  rw [← (chartModelBasis E).sum_repr (localModelBasis k),← (chartModelBasis E).sum_repr (localModelBasis l)]
  simp only [map_sum,map_smul,sum_apply,smul_apply,smul_eq_mul,Matrix.mul_apply,
    Matrix.transpose_apply,Finset.mul_sum]
  conv_lhs => rw [Finset.sum_comm]
  apply Finset.sum_congr rfl; intro i _
  apply Finset.sum_congr rfl; intro j _
  change _ = (chartModelBasis E).repr (localModelBasis k) i *
    (g.inner ((extChartAt (model 3) α).symm y)
      (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (chartModelBasis E i))
      (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (chartModelBasis E j)) *
        (chartModelBasis E).repr (localModelBasis l) j)
  ring

omit [T2Space M] in
theorem localMetricMatrix_inverse_native (g : SmoothRiemannianMetric (model 3) M) (α : M)
    {y : E} (hy : y ∈ (extChartAt (model 3) α).target) :
    (localMetricMatrix g α y)⁻¹ = basisColumns *
      (chartGramMatrix g α ((extChartAt (model 3) α).symm y))⁻¹ * basisColumns.transpose := by
  let G := chartGramMatrix g α ((extChartAt (model 3) α).symm y)
  have hbase : (extChartAt (model 3) α).symm y ∈
      (trivializationAt E (TangentSpace (model 3)) α).baseSet := by
    rw [trivializationAt_baseSet_eq_chartAt_source,← extChartAt_source_eq_chartAt_source (I := model 3)]
    exact (extChartAt (model 3) α).map_target hy
  have hu : IsUnit G.det := isUnit_iff_ne_zero.mpr (ne_of_gt (chartGramMatrix_posDef g α hbase).det_pos)
  have hm : (localMetricMatrix g α y)*(basisColumns*G⁻¹*basisColumns.transpose) = 1 := by
    rw [localMetricMatrix_native]
    calc
      _ = basisCoordinates.transpose*(G*(basisCoordinates*basisColumns)*G⁻¹)*basisColumns.transpose := by
        simp only [Matrix.mul_assoc]
        rfl
      _ = basisCoordinates.transpose*basisColumns.transpose := by
        rw [basisCoordinates_mul_columns,Matrix.mul_one,Matrix.mul_nonsing_inv G hu,Matrix.mul_one]
      _ = 1 := by rw [← Matrix.transpose_mul,basisColumns_mul_coordinates,Matrix.transpose_one]
  exact Matrix.inv_eq_right_inv hm

end BryantVerification.VectorTransport
