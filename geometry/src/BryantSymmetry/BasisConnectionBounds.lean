import BryantSymmetry.BasisOperatorCoordinates
import BryantSymmetry.NormedCommonMetricBounds

noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Tensor.Coordinates
open BryantVerification.UpstreamAdapter
set_option maxHeartbeats 2400000
set_option synthInstance.maxHeartbeats 200000
set_option backward.isDefEq.respectTransparency false
local notation "E" => Model 3
local notation "Idx" => Fin (Module.finrank ℝ E)

def basisCoordBound : ℝ := ∑ i : Idx, ‖((chartModelBasis E).coord i).toContinuousLinearMap‖
def basisValueBound : ℝ := ∑ i : Idx, ‖chartModelBasis E i‖
def basisBilinearBound : ℝ := 1+basisCoordBound^2*basisValueBound

theorem basisBilinearBound_pos : 0 < basisBilinearBound := by
  have hB : 0 ≤ basisValueBound := Finset.sum_nonneg fun _ _ => norm_nonneg _
  unfold basisBilinearBound
  positivity

theorem basis_value_bound (z : E) {K : ℝ} (_hK : 0 ≤ K)
    (h : ∀ i : Idx, |(chartModelBasis E).repr z i| ≤ K) : ‖z‖ ≤ basisValueBound*K := by
  rw [← (chartModelBasis E).sum_repr z]
  calc
    _ ≤ ∑ i : Idx, ‖(chartModelBasis E).repr z i • chartModelBasis E i‖ := norm_sum_le _ _
    _ ≤ ∑ i : Idx, K*‖chartModelBasis E i‖ := by
      apply Finset.sum_le_sum; intro i _
      rw [norm_smul,Real.norm_eq_abs]
      exact mul_le_mul_of_nonneg_right (h i) (norm_nonneg _)
    _ = basisValueBound*K := by simp only [← Finset.mul_sum,basisValueBound]; ring

theorem basisBilinear_norm_bound (L : E →L[ℝ] E →L[ℝ] E) {K : ℝ}
    (hK : 0 ≤ K)
    (h : ∀ i j k : Idx, |(chartModelBasis E).repr (L (chartModelBasis E i) (chartModelBasis E j)) k| ≤ K) :
    ‖L‖ ≤ basisBilinearBound*K := by
  have hB : 0 ≤ basisValueBound := Finset.sum_nonneg fun _ _ => norm_nonneg _
  have hD : 0 ≤ basisCoordBound := Finset.sum_nonneg fun _ _ => norm_nonneg _
  have hc (i : Idx) (v : E) : |(chartModelBasis E).repr v i| ≤
      ‖((chartModelBasis E).coord i).toContinuousLinearMap‖*‖v‖ := by
    exact (((chartModelBasis E).coord i).toContinuousLinearMap.le_opNorm v)
  have hb (i j : Idx) : ‖L (chartModelBasis E i) (chartModelBasis E j)‖ ≤ basisValueBound*K :=
    basis_value_bound _ hK (h i j)
  apply L.opNorm_le_bound (mul_nonneg basisBilinearBound_pos.le hK)
  intro v
  apply (L v).opNorm_le_bound (mul_nonneg (mul_nonneg basisBilinearBound_pos.le hK) (norm_nonneg _))
  intro w
  have hex : L v w = ∑ i : Idx,∑ j : Idx,
      ((chartModelBasis E).repr v i * (chartModelBasis E).repr w j) •
        L (chartModelBasis E i) (chartModelBasis E j) := by
    conv_lhs => rw [← (chartModelBasis E).sum_repr v,← (chartModelBasis E).sum_repr w]
    simp only [map_sum,map_smul,sum_apply,smul_apply,Finset.smul_sum,smul_smul]
    rw [Finset.sum_comm]
    apply Finset.sum_congr rfl; intro i _
    apply Finset.sum_congr rfl; intro j _
    rw [mul_comm]
  rw [hex]
  calc
    _ ≤ ∑ i : Idx,∑ j : Idx, ‖((chartModelBasis E).repr v i * (chartModelBasis E).repr w j) •
        L (chartModelBasis E i) (chartModelBasis E j)‖ :=
      (norm_sum_le _ _).trans (Finset.sum_le_sum fun _ _ => norm_sum_le _ _)
    _ ≤ ∑ i : Idx,∑ j : Idx,
        (‖((chartModelBasis E).coord i).toContinuousLinearMap‖*‖v‖)*
        (‖((chartModelBasis E).coord j).toContinuousLinearMap‖*‖w‖)*(basisValueBound*K) := by
      apply Finset.sum_le_sum; intro i _
      apply Finset.sum_le_sum; intro j _
      rw [norm_smul,Real.norm_eq_abs,abs_mul]
      exact mul_le_mul (mul_le_mul (hc i v) (hc j w) (abs_nonneg _) (by positivity))
        (hb i j) (norm_nonneg _) (by positivity)
    _ = (basisCoordBound^2*basisValueBound)*K*‖v‖*‖w‖ := by
      simp only [basisCoordBound,pow_two,Finset.sum_mul,Finset.mul_sum]
      apply Finset.sum_congr rfl; intro i _
      apply Finset.sum_congr rfl; intro j _
      ring
    _ ≤ (basisBilinearBound*K*‖v‖)*‖w‖ := by
      unfold basisBilinearBound
      nlinarith [mul_nonneg hK (mul_nonneg (norm_nonneg v) (norm_nonneg w))]

variable {M : Type*} [TopologicalSpace M] [ChartedSpace E M] [IsManifold (model 3) ∞ M] [T2Space M]
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup E)
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ E)

theorem localConnectionForm_norm_of_native (g : SmoothRiemannianMetric (model 3) M) (α : M)
    {y : E} (hy : y ∈ (extChartAt (model 3) α).target) {K : ℝ} (hK : 0 ≤ K)
    (h : ∀ i j k : Idx, |chartChristoffel g α i j k y| ≤ K) :
    ‖localConnectionForm g α y‖ ≤ basisBilinearBound*K := by
  apply basisBilinear_norm_bound _ hK
  intro i j k
  rw [localConnectionForm_native_coefficients g α hy]
  exact h i j k

theorem localConnectionForm_derivative_native (g : SmoothRiemannianMetric (model 3) M) (α : M)
    {y : E} (hy : y ∈ (extChartAt (model 3) α).target) (v : E) (i j k : Idx) :
    (chartModelBasis E).repr ((fderiv ℝ (localConnectionForm g α) y v) (chartModelBasis E i) (chartModelBasis E j)) k =
      fderiv ℝ (chartChristoffel g α i j k) y v := by
  let c := ((chartModelBasis E).coord k).toContinuousLinearMap
  have hc (w : E) : c w = (chartModelBasis E).repr w k := rfl
  have hd := (localConnectionForm_smoothAt g α hy).differentiableAt (by simp)
  have hh := c.hasFDerivAt.comp y
    ((hd.hasFDerivAt.clm_apply (hasFDerivAt_const (chartModelBasis E i) y)).clm_apply
      (hasFDerivAt_const (chartModelBasis E j) y))
  have he : (fun z => c (localConnectionForm g α z (chartModelBasis E i) (chartModelBasis E j))) =ᶠ[𝓝 y]
      chartChristoffel g α i j k := by
    filter_upwards [(isOpen_extChartAt_target (I := model 3) α).mem_nhds hy] with z hz
    exact localConnectionForm_native_coefficients g α hz i j k
  simp only [Function.comp_def] at hh
  have hh' := he.fderiv_eq (𝕜 := ℝ)
  rw [hh.fderiv] at hh'
  simpa only [ContinuousLinearMap.comp_apply,add_apply,zero_apply,map_zero,add_zero,zero_add,ContinuousLinearMap.flip_apply,hc]
    using congrArg (fun L : E →L[ℝ] ℝ => L v) hh'

theorem localConnectionForm_derivative_bound_of_native (g : SmoothRiemannianMetric (model 3) M) (α : M)
    {y : E} (hy : y ∈ (extChartAt (model 3) α).target) {K : ℝ} (hK : 0 ≤ K)
    (h : ∀ i j k : Idx, ‖fderiv ℝ (chartChristoffel g α i j k) y‖ ≤ K) (v w : E) :
    ‖(fderiv ℝ (localConnectionForm g α) y v) w‖ ≤ (basisBilinearBound*K)*‖v‖*‖w‖ := by
  have hh : ‖fderiv ℝ (localConnectionForm g α) y v‖ ≤ basisBilinearBound*(K*‖v‖) := by
    apply basisBilinear_norm_bound _ (mul_nonneg hK (norm_nonneg _))
    intro i j k
    rw [localConnectionForm_derivative_native g α hy]
    simpa only [Real.norm_eq_abs] using
      ((fderiv ℝ (chartChristoffel g α i j k) y).le_opNorm v).trans
        (mul_le_mul_of_nonneg_right (h i j k) (norm_nonneg _))
  exact ((fderiv ℝ (localConnectionForm g α) y v).le_opNorm w).trans
    ((mul_le_mul_of_nonneg_right hh (norm_nonneg _)).trans_eq (by ring))

end BryantVerification.VectorTransport
