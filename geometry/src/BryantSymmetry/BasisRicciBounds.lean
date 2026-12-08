import BryantSymmetry.BasisMetricMatrix
import DifferentialGeometry.Geometry.Curvature.CurvatureOperator.Ricci.Chart

noncomputable section
set_option autoImplicit false
open Bundle Manifold Set
open scoped Manifold ContDiff BigOperators
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Tensor.Coordinates
open BryantVerification.UpstreamAdapter
set_option maxHeartbeats 2400000
set_option synthInstance.maxHeartbeats 200000
set_option backward.isDefEq.respectTransparency false
local notation "E" => Model 3
local notation "Idx" => Fin (Module.finrank ℝ E)

theorem basisLinear_norm_bound (L : E →L[ℝ] E) {K : ℝ} (hK : 0 ≤ K)
    (h : ∀ i j : Idx, |(chartModelBasis E).repr (L (chartModelBasis E i)) j| ≤ K) :
    ‖L‖ ≤ (1+basisCoordBound*basisValueBound)*K := by
  have hB : 0 ≤ basisValueBound := Finset.sum_nonneg fun _ _ => norm_nonneg _
  have hD : 0 ≤ basisCoordBound := Finset.sum_nonneg fun _ _ => norm_nonneg _
  apply L.opNorm_le_bound (by positivity)
  intro v
  have hb (i : Idx) := basis_value_bound (L (chartModelBasis E i)) hK (h i)
  calc
    ‖L v‖ = ‖∑ i : Idx, (chartModelBasis E).repr v i • L (chartModelBasis E i)‖ := by
      conv_lhs => rw [← (chartModelBasis E).sum_repr v,map_sum]
      simp only [map_smul]
    _ ≤ ∑ i : Idx, ‖(chartModelBasis E).repr v i • L (chartModelBasis E i)‖ := norm_sum_le _ _
    _ ≤ ∑ i : Idx, (‖((chartModelBasis E).coord i).toContinuousLinearMap‖*‖v‖)*(basisValueBound*K) := by
      apply Finset.sum_le_sum; intro i _
      rw [norm_smul,Real.norm_eq_abs]
      exact mul_le_mul (((chartModelBasis E).coord i).toContinuousLinearMap.le_opNorm v) (hb i)
        (norm_nonneg _) (by positivity)
    _ = basisCoordBound*basisValueBound*K*‖v‖ := by
      simp only [basisCoordBound,Finset.sum_mul]
      apply Finset.sum_congr rfl; intro i _; ring
    _ ≤ ((1+basisCoordBound*basisValueBound)*K)*‖v‖ := by
      nlinarith [mul_nonneg hK (norm_nonneg v)]

variable {M : Type*} [TopologicalSpace M] [ChartedSpace E M] [IsManifold (model 3) ∞ M] [T2Space M]
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup E)
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ E)

theorem localRicciEndomorphism_native (g : SmoothRiemannianMetric (model 3) M) (α : M)
    {y : E} (hy : y ∈ (extChartAt (model 3) α).target) (i k : Idx) :
    (chartModelBasis E).repr (localRicciEndomorphism g α y (chartModelBasis E i)) k =
      ∑ j : Idx, chartInvGramOnE g α k j y*chartRicciTensor g α i j y := by
  have hx := (mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source (I := model 3) α _).mpr
    ((extChartAt (model 3) α).map_target hy)
  have hb := chartLeviCivitaGoodSet_mem_baseSet hx
  have he := (extChartAt (model 3) α).right_inv hy
  have hh := ricciSharp_chart g α hb (trivFromE (model 3) α _ (chartModelBasis E i))
  rw [trivToE_trivFromE (model 3) α hb] at hh
  simp only [Module.Basis.repr_self,Finsupp.single_apply,ite_mul,zero_mul,one_mul,
    Finset.sum_ite_eq,Finset.mem_univ,if_true] at hh
  change (chartModelBasis E).repr (trivToE (model 3) α _ (ricciSharp g _ (trivFromE (model 3) α _ (chartModelBasis E i)))) k = _
  rw [hh]
  simp only [map_sum,map_smul,Finsupp.coe_finsetSum,Finset.sum_apply,Finsupp.coe_smul,
    Pi.smul_apply,smul_eq_mul,Module.Basis.repr_self,Finsupp.single_apply,mul_ite,
    mul_one,mul_zero,Finset.sum_ite_eq',Finset.mem_univ,if_true]
  apply Finset.sum_congr rfl; intro j _
  rw [ricciTensor_chartBasisVec_alpha_eq g α i j hx,he]
  rfl

/-- A bound for the genuine Ricci endomorphism, in the analytic operator norm,
from the native inverse metric and Ricci tensor entries. -/
theorem localRicciEndomorphism_norm_of_native (g : SmoothRiemannianMetric (model 3) M) (α : M)
    {y : E} (hy : y ∈ (extChartAt (model 3) α).target) {A S : ℝ} (hA : 0 ≤ A) (hS : 0 ≤ S)
    (ha : ∀ i j : Idx, |chartInvGramOnE g α i j y| ≤ A)
    (hs : ∀ i j : Idx, |chartRicciTensor g α i j y| ≤ S) :
    ‖localRicciEndomorphism g α y‖ ≤
      (1+basisCoordBound*basisValueBound)*(Fintype.card Idx : ℝ)*A*S := by
  have hn : 0 ≤ (Fintype.card Idx : ℝ) := Nat.cast_nonneg _
  have hh := basisLinear_norm_bound (localRicciEndomorphism g α y)
    (K := (Fintype.card Idx : ℝ)*A*S) (by positivity) (by
      intro i k
      rw [localRicciEndomorphism_native g α hy]
      calc
        _ ≤ ∑ j : Idx, |chartInvGramOnE g α k j y*chartRicciTensor g α i j y| := Finset.abs_sum_le_sum_abs _ _
        _ ≤ ∑ _j : Idx, A*S := by
          apply Finset.sum_le_sum; intro j _
          rw [abs_mul]
          exact mul_le_mul (ha k j) (hs i j) (abs_nonneg _) hA
        _ = _ := by simp; ring)
  exact hh.trans_eq (by ring)

end BryantVerification.VectorTransport
