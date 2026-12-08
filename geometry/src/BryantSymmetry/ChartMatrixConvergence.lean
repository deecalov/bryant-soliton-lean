import BryantSymmetry.ChartGermTransfer
import BryantSymmetry.CommonCoefficientConvergence

/-! Pointwise convergence of the matrix fields of the tensor system from the convergence of
the metrics.

For metrics `G n t` converging to a smooth family `g t` in the intrinsic norms of the
library on compact sets, uniformly on compact sets of regular times, the accepted modules
give the convergence of the coordinate jets of the inverse Gram matrices, the Christoffel
symbols and the Ricci tensor. Through the identities of Part 27 this gives the hypotheses of
`limit_tensor_heat`:

* `chartGammaD1_native`: the coordinate derivatives of the connection matrices through the
  derivatives of the Christoffel symbols of the library;
* `geo_tendsto_of_convergence`: **at every point of space-time over a regular time and the
  chart, the five matrix fields `geoInv`, `geoGamma`, `geoGammaD1`, `geoRm`, `geoRic` of
  `G n` converge to those of `g`.** -/
noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
namespace BryantVerification.TensorChart
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Metric DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RSTensor
open DifferentialGeometry.Tensor.Coordinates
open BryantVerification.UpstreamAdapter BryantVerification.VectorTransport
open BryantVerification.ParabolicJets BryantVerification.ParabolicLp
set_option autoImplicit false
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ
local notation "Idx" => Fin (Module.finrank ℝ (Model 3))
local notation "e" => localModelBasis
local notation "cmb" => chartModelBasis (Model 3)
private local instance : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩

theorem tendsto_of_forall_abs_le {a : ℕ → ℝ} {l : ℝ}
    (h : ∀ ε : ℝ, 0 < ε → ∃ N : ℕ, ∀ n ≥ N, |a n - l| ≤ ε) : Tendsto a atTop (𝓝 l) := by
  rw [Metric.tendsto_atTop]
  intro ε hε
  obtain ⟨N, hN⟩ := h (ε/2) (by positivity)
  exact ⟨N, fun n hn => by
    rw [Real.dist_eq]
    exact (hN n hn).trans_lt (by linarith)⟩

theorem abs_sub_le_of_jet_zero {f f' : Model 3 → ℝ} {y : Model 3} {ε : ℝ}
    (h : ‖iteratedFDeriv ℝ 0 f y - iteratedFDeriv ℝ 0 f' y‖ ≤ ε) : |f y - f' y| ≤ ε := by
  simpa only [iteratedFDeriv_zero_eq_comp, Function.comp_apply, ← map_sub,
    LinearIsometryEquiv.norm_map, Real.norm_eq_abs] using h

theorem abs_fderiv_sub_le_of_jet_one {f f' : Model 3 → ℝ} {y v : Model 3} {ε : ℝ}
    (h : ‖iteratedFDeriv ℝ 1 f y - iteratedFDeriv ℝ 1 f' y‖ ≤ ε) :
    |fderiv ℝ f y v - fderiv ℝ f' y v| ≤ ε * ‖v‖ := by
  have he : ∀ F : Model 3 → ℝ, fderiv ℝ F y v = iteratedFDeriv ℝ 1 F y (fun _ => v) :=
    fun F => (iteratedFDeriv_one_apply (fun _ => v)).symm
  rw [he f, he f', ← sub_apply, ← Real.norm_eq_abs]
  refine ((iteratedFDeriv ℝ 1 f y - iteratedFDeriv ℝ 1 f' y).le_opNorm _).trans ?_
  rw [Fin.prod_univ_one]
  exact mul_le_mul_of_nonneg_right h (norm_nonneg _)

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))

omit [SigmaCompactSpace M] in
theorem chartChristoffel_differentiableAt (g : SmoothRiemannianMetric (model 3) M) (α : M)
    {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) (a b c : Idx) :
    DifferentiableAt ℝ (chartChristoffel g α a b c) y := by
  have hd : DifferentiableAt ℝ (fun z => ((cmb).coord c).toContinuousLinearMap
      (localConnectionForm g α z (cmb a) (cmb b))) y :=
    (((cmb).coord c).toContinuousLinearMap.differentiableAt).comp y
      ((((localConnectionForm_smoothAt g α hy).differentiableAt (by simp)).clm_apply
        (differentiableAt_const _)).clm_apply (differentiableAt_const _))
  refine hd.congr_of_eventuallyEq ?_
  filter_upwards [(isOpen_extChartAt_target (I := model 3) α).mem_nhds hy] with z hz
  exact (localConnectionForm_native_coefficients g α hz a b c).symm

omit [SigmaCompactSpace M] in
/-- The coordinate derivatives of the connection matrices through the derivatives of the
Christoffel symbols of the library. -/
theorem chartGammaD1_native (g : SmoothRiemannianMetric (model 3) M) (α : M) {y : Model 3}
    (hy : y ∈ (extChartAt (model 3) α).target) (k l i m : Fin 3) :
    chartGammaD1 g α y k l i m = ∑ c, ∑ b, ∑ a,
      ((cmb).repr (e i) b * cmb c m * (cmb).repr (e l) a) *
        fderiv ℝ (chartChristoffel g α a b c) y (e k) := by
  have hev : (fun y' => chartGamma g α y' l i m) =ᶠ[𝓝 y] fun y' => ∑ c, ∑ b, ∑ a,
      ((cmb).repr (e i) b * cmb c m * (cmb).repr (e l) a) * chartChristoffel g α a b c y' := by
    filter_upwards [(isOpen_extChartAt_target (I := model 3) α).mem_nhds hy] with y' hy'
    exact chartGamma_native g α hy' l i m
  have hD : HasFDerivAt (fun y' => ∑ c, ∑ b, ∑ a,
      ((cmb).repr (e i) b * cmb c m * (cmb).repr (e l) a) * chartChristoffel g α a b c y')
      (∑ c, ∑ b, ∑ a, ((cmb).repr (e i) b * cmb c m * (cmb).repr (e l) a) •
        fderiv ℝ (chartChristoffel g α a b c) y) y :=
    HasFDerivAt.fun_sum fun c _ => HasFDerivAt.fun_sum fun b _ => HasFDerivAt.fun_sum fun a _ =>
      (chartChristoffel_differentiableAt g α hy a b c).hasFDerivAt.const_mul _
  unfold chartGammaD1
  rw [hev.fderiv_eq, hD.fderiv]
  simp only [sum_apply, smul_apply, smul_eq_mul]

section Convergence
variable (R : SmoothRiemannianMetric (model 3) M)
  (G : ℕ → ℝ → SmoothRiemannianMetric (model 3) M) (g : ℝ → SmoothRiemannianMetric (model 3) M)
  {Dt : RealTimeInterval} (hg : MetricFamilySmoothOn Dt g)
  (hconv : ∀ T : Set ℝ, IsCompact T → T ⊆ Dt.regular → ∀ K : Set M, IsCompact K →
    ∀ r : ℕ, ∀ ε : ℝ, 0 < ε → ∃ N : ℕ, ∀ n ≥ N, ∀ t ∈ T,
      metricDerivNormSupOn K r (G n t) (g t) R < ε)
  (α : M) {t : ℝ} (ht : t ∈ Dt.regular) {y : Model 3}
  (hy : y ∈ (extChartAt (model 3) α).target)
include R hg hconv ht hy

theorem inv_tendsto (i j : Idx) : Tendsto (fun n => chartInvGramOnE (G n t) α i j y) atTop
    (𝓝 (chartInvGramOnE (g t) α i j y)) :=
  tendsto_of_forall_abs_le fun ε hε => by
    obtain ⟨N, hN⟩ := common_inverse_metric_jets_converge R G g hg
      (singleton_subset_iff.mpr ht) isCompact_singleton
      (hconv _ isCompact_singleton (singleton_subset_iff.mpr ht)) α isCompact_singleton
      (singleton_subset_iff.mpr hy) i j 0 ε hε
    exact ⟨N, fun n hn => abs_sub_le_of_jet_zero
      (hN n hn t (mem_singleton t) y (mem_singleton y))⟩

theorem ric_tendsto (i j : Idx) : Tendsto (fun n => chartRicciTensor (G n t) α i j y) atTop
    (𝓝 (chartRicciTensor (g t) α i j y)) :=
  tendsto_of_forall_abs_le fun ε hε => by
    obtain ⟨N, hN⟩ := common_Ricci_jets_converge R G g hg
      (singleton_subset_iff.mpr ht) isCompact_singleton
      (hconv _ isCompact_singleton (singleton_subset_iff.mpr ht)) α isCompact_singleton
      (singleton_subset_iff.mpr hy) i j 0 ε hε
    exact ⟨N, fun n hn => abs_sub_le_of_jet_zero
      (hN n hn t (mem_singleton t) y (mem_singleton y))⟩

theorem chr_tendsto (i j k : Idx) :
    Tendsto (fun n => chartChristoffel (G n t) α i j k y) atTop
      (𝓝 (chartChristoffel (g t) α i j k y)) :=
  tendsto_of_forall_abs_le fun ε hε => by
    obtain ⟨N, hN⟩ := common_connection_jets_converge R G g hg
      (singleton_subset_iff.mpr ht) isCompact_singleton
      (hconv _ isCompact_singleton (singleton_subset_iff.mpr ht)) α isCompact_singleton
      (singleton_subset_iff.mpr hy) i j k 0 ε hε
    exact ⟨N, fun n hn => abs_sub_le_of_jet_zero
      (hN n hn t (mem_singleton t) y (mem_singleton y))⟩

theorem chr_fderiv_tendsto (i j k : Idx) (v : Model 3) :
    Tendsto (fun n => fderiv ℝ (chartChristoffel (G n t) α i j k) y v) atTop
      (𝓝 (fderiv ℝ (chartChristoffel (g t) α i j k) y v)) :=
  tendsto_of_forall_abs_le fun ε hε => by
    have hc : 0 < ‖v‖ + 1 := by positivity
    obtain ⟨N, hN⟩ := common_connection_jets_converge R G g hg
      (singleton_subset_iff.mpr ht) isCompact_singleton
      (hconv _ isCompact_singleton (singleton_subset_iff.mpr ht)) α isCompact_singleton
      (singleton_subset_iff.mpr hy) i j k 1 (ε / (‖v‖ + 1)) (by positivity)
    refine ⟨N, fun n hn => ?_⟩
    have h1 := abs_fderiv_sub_le_of_jet_one (v := v)
      (hN n hn t (mem_singleton t) y (mem_singleton y))
    have h2 : ε / (‖v‖ + 1) * ‖v‖ ≤ ε / (‖v‖ + 1) * (‖v‖ + 1) :=
      mul_le_mul_of_nonneg_left (by linarith) (by positivity)
    rw [div_mul_cancel₀ ε hc.ne'] at h2
    exact h1.trans h2

omit hg in
theorem gram_tendsto (i j : Idx) : Tendsto (fun n => chartGramOnE (G n t) α i j y) atTop
    (𝓝 (chartGramOnE (g t) α i j y)) :=
  tendsto_of_forall_abs_le fun ε hε => by
    obtain ⟨N, hN⟩ := chartGram_jets_uniform_of_metric_convergence G g R
      (hconv _ isCompact_singleton (singleton_subset_iff.mpr ht)) α i j isCompact_singleton
      (singleton_subset_iff.mpr hy) 0 hε
    exact ⟨N, fun n hn => abs_sub_le_of_jet_zero
      (hN n hn t (mem_singleton t) y (mem_singleton y))⟩

theorem riem_tendsto (i j k l : Idx) :
    Tendsto (fun n => chartRiemannTensor (G n t) α i j k l y) atTop
      (𝓝 (chartRiemannTensor (g t) α i j k l y)) := by
  have hd := chr_fderiv_tendsto R G g hg hconv α ht hy
  have hc := chr_tendsto R G g hg hconv α ht hy
  simp only [chartRiemannTensor_def, partialDeriv]
  exact ((hd i k l (cmb j)).sub (hd i j l (cmb k))).add
    (tendsto_finsetSum _ fun m _ => ((hc j m l).mul (hc i k m)).sub ((hc k m l).mul (hc i j m)))

/-- **The matrix fields of the tensor system of the metrics `G n` converge to those of the
limit family at every point over a regular time and the chart.** -/
theorem chart_geometry_tendsto :
    Tendsto (fun n => (localMetricMatrix (G n t) α y)⁻¹) atTop
        (𝓝 ((localMetricMatrix (g t) α y)⁻¹)) ∧
      Tendsto (fun n => chartGamma (G n t) α y) atTop (𝓝 (chartGamma (g t) α y)) ∧
      Tendsto (fun n => chartGammaD1 (G n t) α y) atTop (𝓝 (chartGammaD1 (g t) α y)) ∧
      Tendsto (fun n => chartRm (G n t) α y) atTop (𝓝 (chartRm (g t) α y)) ∧
      Tendsto (fun n => chartRic (G n t) α y) atTop (𝓝 (chartRic (g t) α y)) := by
  have hi := inv_tendsto R G g hg hconv α ht hy
  have hr := ric_tendsto R G g hg hconv α ht hy
  have hc := chr_tendsto R G g hg hconv α ht hy
  have hd := chr_fderiv_tendsto R G g hg hconv α ht hy
  have hgm := gram_tendsto R G g hconv α ht hy
  have hrm := riem_tendsto R G g hg hconv α ht hy
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · refine tendsto_pi_nhds.mpr fun i => tendsto_pi_nhds.mpr fun j => ?_
    simp only [geoInv_native _ α hy]
    exact tendsto_finsetSum _ fun b _ =>
      (tendsto_finsetSum _ fun a _ => (hi a b).const_mul _).mul_const _
  · refine tendsto_pi_nhds.mpr fun l => tendsto_pi_nhds.mpr fun i => tendsto_pi_nhds.mpr
      fun m => ?_
    simp only [chartGamma_native _ α hy]
    exact tendsto_finsetSum _ fun c _ => tendsto_finsetSum _ fun b _ =>
      tendsto_finsetSum _ fun a _ => (hc a b c).const_mul _
  · refine tendsto_pi_nhds.mpr fun k => tendsto_pi_nhds.mpr fun l => tendsto_pi_nhds.mpr
      fun i => tendsto_pi_nhds.mpr fun m => ?_
    simp only [chartGammaD1_native _ α hy]
    exact tendsto_finsetSum _ fun c _ => tendsto_finsetSum _ fun b _ =>
      tendsto_finsetSum _ fun a _ => (hd a b c (e k)).const_mul _
  · refine tendsto_pi_nhds.mpr fun a => tendsto_pi_nhds.mpr fun b => tendsto_pi_nhds.mpr
      fun p => tendsto_pi_nhds.mpr fun q => ?_
    simp only [chartRm_native _ α hy]
    exact tendsto_finsetSum _ fun i _ => tendsto_finsetSum _ fun j _ =>
      tendsto_finsetSum _ fun k _ => tendsto_finsetSum _ fun l _ =>
        (tendsto_finsetSum _ fun m _ => (hrm k i j m).mul (hgm m l)).const_mul _
  · refine tendsto_pi_nhds.mpr fun a => tendsto_pi_nhds.mpr fun m => ?_
    simp only [chartRic_native _ α hy]
    exact tendsto_finsetSum _ fun j _ => tendsto_finsetSum _ fun i _ =>
      (tendsto_finsetSum _ fun b _ => (hi j b).mul (hr i b)).const_mul _

end Convergence

/-- **The hypotheses of `limit_tensor_heat` on the matrix fields from the convergence of the
metrics.** -/
theorem geo_tendsto_of_convergence (R : SmoothRiemannianMetric (model 3) M)
    (G : ℕ → ℝ → SmoothRiemannianMetric (model 3) M) (g : ℝ → SmoothRiemannianMetric (model 3) M)
    {Dt : RealTimeInterval} (hg : MetricFamilySmoothOn Dt g)
    (hconv : ∀ T : Set ℝ, IsCompact T → T ⊆ Dt.regular → ∀ K : Set M, IsCompact K →
      ∀ r : ℕ, ∀ ε : ℝ, 0 < ε → ∃ N : ℕ, ∀ n ≥ N, ∀ t ∈ T,
        metricDerivNormSupOn K r (G n t) (g t) R < ε)
    (α : M) {z : ST3} (ht : (stCoord z).1 ∈ Dt.regular)
    (hy : (stCoord z).2 ∈ (extChartAt (model 3) α).target) :
    Tendsto (fun n => geoInv (G n) α z) atTop (𝓝 (geoInv g α z)) ∧
      Tendsto (fun n => geoGamma (G n) α z) atTop (𝓝 (geoGamma g α z)) ∧
      Tendsto (fun n => geoGammaD1 (G n) α z) atTop (𝓝 (geoGammaD1 g α z)) ∧
      Tendsto (fun n => geoRm (G n) α z) atTop (𝓝 (geoRm g α z)) ∧
      Tendsto (fun n => geoRic (G n) α z) atTop (𝓝 (geoRic g α z)) :=
  chart_geometry_tendsto R G g hg hconv α ht hy

end BryantVerification.TensorChart
