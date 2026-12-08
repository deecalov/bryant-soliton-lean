import BryantSymmetry.LocalGeometricSmoothness
import BryantSymmetry.BasisMetricBounds
import BryantSymmetry.UniformPrincipalOscillation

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
local notation "ST" => WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))
variable {M : Type*} [TopologicalSpace M] [ChartedSpace E M] [IsManifold (model 3) ∞ M]
  [T2Space M] [SigmaCompactSpace M]

/-- Intrinsic smooth convergence gives uniform convergence of the actual
principal matrix in the standard analytic basis. -/
theorem standard_principal_converges
    (R : SmoothRiemannianMetric (model 3) M) (G : ℕ → ℝ → SmoothRiemannianMetric (model 3) M)
    (g : ℝ → SmoothRiemannianMetric (model 3) M) {D : RealTimeInterval} (hg : MetricFamilySmoothOn D g)
    {J : Set ℝ} (hJreg : J ⊆ D.regular) (hJ : IsCompact J)
    (hconv : ∀ K : Set M, IsCompact K → ∀ r : ℕ, ∀ ε : ℝ, 0 < ε →
      ∃ N : ℕ, ∀ n ≥ N, ∀ t ∈ J, metricDerivNormSupOn K r (G n t) (g t) R < ε)
    (α : M) {K : Set E} (hK : IsCompact K) (hKt : K ⊆ (extChartAt (model 3) α).target)
    {ε : ℝ} (hε : 0 < ε) :
    ∀ᶠ n in atTop, ∀ t ∈ J, ∀ y ∈ K, ∀ i j,
      |(localMetricMatrix (G n t) α y)⁻¹ i j-(localMetricMatrix (g t) α y)⁻¹ i j| ≤ ε := by
  let L : ℝ := (Fintype.card Idx : ℝ)^2*basisMatrixBound^2
  have hL : 0 < L := by
    have hc : 0 < (Fintype.card Idx : ℝ) := by norm_num [Model]
    exact mul_pos (sq_pos_of_pos hc) (sq_pos_of_pos basisMatrixBound_pos)
  have hu (i j : Idx) : ∀ᶠ n in atTop, ∀ t ∈ J, ∀ y ∈ K,
      |chartInvGramOnE (G n t) α i j y-chartInvGramOnE (g t) α i j y| ≤ ε/L := by
    obtain ⟨N,hN⟩ := common_inverse_metric_jets_converge R G g hg hJreg hJ hconv α hK hKt i j 0
      (ε/L) (div_pos hε hL)
    refine eventually_atTop.mpr ⟨N,fun n hn t ht y hy => ?_⟩
    simpa only [iteratedFDeriv_zero_eq_comp,Function.comp_apply,← map_sub,
      LinearIsometryEquiv.norm_map,Real.norm_eq_abs] using hN n hn t ht y hy
  have hu' : ∀ᶠ n in atTop, ∀ i j : Idx, ∀ t ∈ J, ∀ y ∈ K,
      |chartInvGramOnE (G n t) α i j y-chartInvGramOnE (g t) α i j y| ≤ ε/L := by
    simpa only [eventually_all] using hu
  filter_upwards [hu'] with n hn
  intro t ht y hy i j
  rw [localMetricMatrix_inverse_native (G n t) α (hKt hy),
    localMetricMatrix_inverse_native (g t) α (hKt hy)]
  let A := DifferentialGeometry.Tensor.Coordinates.chartGramMatrix (G n t) α ((extChartAt (model 3) α).symm y)
  let B := DifferentialGeometry.Tensor.Coordinates.chartGramMatrix (g t) α ((extChartAt (model 3) α).symm y)
  have he : basisColumns*A⁻¹*basisColumns.transpose-basisColumns*B⁻¹*basisColumns.transpose =
      basisColumns*(A⁻¹-B⁻¹)*basisColumns.transpose := by rw [Matrix.mul_sub,Matrix.sub_mul]
  change |(basisColumns*A⁻¹*basisColumns.transpose) i j-(basisColumns*B⁻¹*basisColumns.transpose) i j| ≤ ε
  rw [← Matrix.sub_apply,he]
  exact (rectangular_matrix_product_entry_bound _ _ _ basisMatrixBound_pos.le (div_pos hε hL).le
    basisMatrix_entries.1 (fun i j => hn i j t ht y hy) (fun i j => basisMatrix_entries.1 j i) i j).trans_eq
      (by change L*(ε/L) = ε; exact mul_div_cancel₀ ε hL.ne')

end BryantVerification.CGHCoordinates
