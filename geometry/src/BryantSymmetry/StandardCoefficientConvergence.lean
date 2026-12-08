import BryantSymmetry.StandardPrincipalConvergence
import BryantSymmetry.BasisRicciBounds
import BryantSymmetry.CommonCoefficientConvergence

/-! Pointwise convergence of the analytic metric and Ricci coefficients.

`standard_principal_converges` passes the inverse metric matrix to the limit. The same
intrinsic smooth convergence is used here for the metric matrix itself and for the
Ricci endomorphism in the standard analytic basis, at one time and one chart point. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
namespace BryantVerification.CGHCoordinates
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Tensor.Coordinates DifferentialGeometry.CheegerGromovCompactness
open BryantVerification.UpstreamAdapter BryantVerification.VectorTransport BryantVerification.ParabolicLp
set_option maxHeartbeats 1000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E" => Model 3
local notation "Idx" => Fin (Module.finrank ℝ E)
variable {M : Type*} [TopologicalSpace M] [ChartedSpace E M] [IsManifold (model 3) ∞ M]
  [T2Space M] [SigmaCompactSpace M]

/-- Intrinsic smooth convergence gives convergence of every entry of the actual metric
matrix in the standard analytic basis. -/
theorem standard_metric_matrix_tendsto
    (R : SmoothRiemannianMetric (model 3) M) (G : ℕ → ℝ → SmoothRiemannianMetric (model 3) M)
    (g : ℝ → SmoothRiemannianMetric (model 3) M) {J : Set ℝ}
    (hconv : ∀ K : Set M, IsCompact K → ∀ r : ℕ, ∀ ε : ℝ, 0 < ε →
      ∃ N : ℕ, ∀ n ≥ N, ∀ t ∈ J, metricDerivNormSupOn K r (G n t) (g t) R < ε)
    (α : M) {y : E} (hy : y ∈ (extChartAt (model 3) α).target) {t : ℝ} (ht : t ∈ J)
    (k l : Fin 3) :
    Tendsto (fun n => localMetricMatrix (G n t) α y k l) atTop
      (𝓝 (localMetricMatrix (g t) α y k l)) := by
  have hgram (i j : Idx) : Tendsto (fun n => chartGramOnE (G n t) α i j y) atTop
      (𝓝 (chartGramOnE (g t) α i j y)) := by
    rw [Metric.tendsto_atTop]
    intro ε hε
    obtain ⟨N,hN⟩ := chartGram_jets_uniform_of_metric_convergence G g R hconv α i j
      (isCompact_singleton (x := y)) (singleton_subset_iff.mpr hy) 0 (half_pos hε)
    refine ⟨N,fun n hn => ?_⟩
    have hh := hN n hn t ht y rfl
    rw [Real.dist_eq]
    have hle : |chartGramOnE (G n t) α i j y-chartGramOnE (g t) α i j y| ≤ ε/2 := by
      simpa only [iteratedFDeriv_zero_eq_comp,Function.comp_apply,← map_sub,
        LinearIsometryEquiv.norm_map,Real.norm_eq_abs] using hh
    linarith
  simp only [localMetricMatrix_native,Matrix.mul_apply,Matrix.transpose_apply]
  refine tendsto_finsetSum _ fun j _ => ?_
  refine Tendsto.mul_const _ (tendsto_finsetSum _ fun i _ => ?_)
  exact (hgram i j).const_mul _

/-- The actual Ricci endomorphism converges on every coordinate vector. -/
theorem standard_Ricci_endomorphism_tendsto
    (R : SmoothRiemannianMetric (model 3) M) (G : ℕ → ℝ → SmoothRiemannianMetric (model 3) M)
    (g : ℝ → SmoothRiemannianMetric (model 3) M) {D : RealTimeInterval}
    (hg : MetricFamilySmoothOn D g) {J : Set ℝ} (hJreg : J ⊆ D.regular) (hJ : IsCompact J)
    (hconv : ∀ K : Set M, IsCompact K → ∀ r : ℕ, ∀ ε : ℝ, 0 < ε →
      ∃ N : ℕ, ∀ n ≥ N, ∀ t ∈ J, metricDerivNormSupOn K r (G n t) (g t) R < ε)
    (α : M) {y : E} (hy : y ∈ (extChartAt (model 3) α).target) {t : ℝ} (ht : t ∈ J)
    (w : E) :
    Tendsto (fun n => localRicciEndomorphism (G n t) α y w) atTop
      (𝓝 (localRicciEndomorphism (g t) α y w)) := by
  have hKy : ({y} : Set E) ⊆ (extChartAt (model 3) α).target := singleton_subset_iff.mpr hy
  have hinv (i j : Idx) : Tendsto (fun n => chartInvGramOnE (G n t) α i j y) atTop
      (𝓝 (chartInvGramOnE (g t) α i j y)) := by
    rw [Metric.tendsto_atTop]
    intro ε hε
    obtain ⟨N,hN⟩ := common_inverse_metric_jets_converge R G g hg hJreg hJ hconv α
      (isCompact_singleton (x := y)) hKy i j 0 (ε/2) (half_pos hε)
    refine ⟨N,fun n hn => ?_⟩
    have hh := hN n hn t ht y rfl
    rw [Real.dist_eq]
    have hle : |chartInvGramOnE (G n t) α i j y-chartInvGramOnE (g t) α i j y| ≤ ε/2 := by
      simpa only [iteratedFDeriv_zero_eq_comp,Function.comp_apply,← map_sub,
        LinearIsometryEquiv.norm_map,Real.norm_eq_abs] using hh
    linarith
  have hric (i j : Idx) : Tendsto (fun n => chartRicciTensor (G n t) α i j y) atTop
      (𝓝 (chartRicciTensor (g t) α i j y)) := by
    rw [Metric.tendsto_atTop]
    intro ε hε
    obtain ⟨N,hN⟩ := common_Ricci_jets_converge R G g hg hJreg hJ hconv α
      (isCompact_singleton (x := y)) hKy i j 0 (ε/2) (half_pos hε)
    refine ⟨N,fun n hn => ?_⟩
    have hh := hN n hn t ht y rfl
    rw [Real.dist_eq]
    have hle : |chartRicciTensor (G n t) α i j y-chartRicciTensor (g t) α i j y| ≤ ε/2 := by
      simpa only [iteratedFDeriv_zero_eq_comp,Function.comp_apply,← map_sub,
        LinearIsometryEquiv.norm_map,Real.norm_eq_abs] using hh
    linarith
  have hentry (i k : Idx) : Tendsto (fun n => (chartModelBasis E).repr
      (localRicciEndomorphism (G n t) α y (chartModelBasis E i)) k) atTop
      (𝓝 ((chartModelBasis E).repr (localRicciEndomorphism (g t) α y (chartModelBasis E i)) k)) := by
    simp only [localRicciEndomorphism_native _ α hy]
    exact tendsto_finsetSum _ fun j _ => (hinv k j).mul (hric i j)
  have key (L : E →L[ℝ] E) : L w = ∑ i : Idx, ∑ k : Idx,
      ((chartModelBasis E).repr w i*(chartModelBasis E).repr (L (chartModelBasis E i)) k) •
        chartModelBasis E k := by
    conv_lhs => rw [← (chartModelBasis E).sum_repr w]
    rw [map_sum]
    apply Finset.sum_congr rfl
    intro i _
    rw [map_smul]
    conv_lhs => rw [← (chartModelBasis E).sum_repr (L (chartModelBasis E i))]
    rw [Finset.smul_sum]
    apply Finset.sum_congr rfl
    intro k _
    rw [smul_smul]
  rw [key (localRicciEndomorphism (g t) α y)]
  simp only [key (localRicciEndomorphism (G _ t) α y)]
  refine tendsto_finsetSum _ fun i _ => tendsto_finsetSum _ fun k _ => ?_
  exact ((hentry i k).const_mul _).smul_const _

end BryantVerification.CGHCoordinates
