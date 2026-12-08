import BryantSymmetry.CommonCoefficientConvergence
import DifferentialGeometry.Geometry.Metric.Scaling

/-! Convergence of parabolically rescaled metrics in a chart.

The sequence with the base time `Tend` (Part 32) is, in the Euclidean charts, the parabolic
rescaling `c n⁻¹ X n (c n s)` of the accepted sequence `X n`, with ratios `c n` which converge
only along a subsequence. For metrics `G n` converging to a smooth family `g` in the
intrinsic norms, uniformly on compact sets of regular times, and numbers `c n → c'`:

* `chartGramOnE_scaleMetric_eq`: the Gram matrix of a scaled metric is the scaled Gram
  matrix;
* **`chartGram_jets_tendsto_rescaled_time`**: the spatial jets of the Gram matrices of
  `G n (c n s)` converge to those of `g (c' s)`, uniformly for `s` in a compact set `S` with
  `c' S` in the regular times and for coordinates in a compact subset of the chart
  (accepted uniform convergence at fixed times and the joint continuity of the jets of the
  limit);
* **`rescaled_chartGram_jets_tendsto`**: the same with the factors, for the jets multiplied
  by `a n → a'` — with `a n = (c n)⁻¹` these are the jets of the Gram matrices of the
  rescaled metrics `scaleMetric (c n)⁻¹ (G n (c n s))`. -/
noncomputable section
set_option autoImplicit false
open Set Filter
open scoped Manifold ContDiff Topology
namespace BryantVerification.TensorChart
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.CheegerGromovCompactness DifferentialGeometry.Tensor.Coordinates
open BryantVerification.ParabolicLp
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]
  [T2Space M] [SigmaCompactSpace M]

omit [I.Boundaryless] [T2Space M] [SigmaCompactSpace M] in
/-- The Gram matrix of a scaled metric. -/
theorem chartGramOnE_scaleMetric_eq (c : ℝ) (hc : 0 < c) (g : SmoothRiemannianMetric I M)
    (α : M) (i j : Fin (Module.finrank ℝ E)) :
    chartGramOnE (scaleMetric c hc g) α i j = fun y => c * chartGramOnE g α i j y := by
  funext y
  simp [chartGramOnE, chartGramMatrix_apply, scaleMetric_inner]

/-- **The jets of the Gram matrices at rescaled times converge.** -/
theorem chartGram_jets_tendsto_rescaled_time (R : SmoothRiemannianMetric I M)
    (G : ℕ → ℝ → SmoothRiemannianMetric I M) (g : ℝ → SmoothRiemannianMetric I M)
    {D : RealTimeInterval} (hg : MetricFamilySmoothOn D g)
    (hconv : ∀ T : Set ℝ, IsCompact T → T ⊆ D.regular → ∀ K : Set M, IsCompact K →
      ∀ r : ℕ, ∀ ε : ℝ, 0 < ε → ∃ N : ℕ, ∀ n ≥ N, ∀ t ∈ T,
        metricDerivNormSupOn K r (G n t) (g t) R < ε)
    (α : M) (i j : Fin (Module.finrank ℝ E)) {K : Set E} (hK : IsCompact K)
    (hKt : K ⊆ (extChartAt I α).target) (r : ℕ)
    {c : ℕ → ℝ} {c' : ℝ} (hc : Tendsto c atTop (𝓝 c')) {S : Set ℝ} (hS : IsCompact S)
    (hSreg : ∀ s ∈ S, c' * s ∈ D.regular) {ε : ℝ} (hε : 0 < ε) :
    ∀ᶠ n in atTop, ∀ s ∈ S, ∀ y ∈ K,
      ‖iteratedFDeriv ℝ r (chartGramOnE (G n (c n * s)) α i j) y -
        iteratedFDeriv ℝ r (chartGramOnE (g (c' * s)) α i j) y‖ ≤ ε := by
  classical
  obtain ⟨T₀, hT₀def⟩ : ∃ T₀ : Set ℝ, T₀ = (fun s => c' * s) '' S := ⟨_, rfl⟩
  have hT₀ : IsCompact T₀ := by
    rw [hT₀def]
    exact hS.image (continuous_const.mul continuous_id)
  have hT₀reg : T₀ ⊆ D.regular := by
    rw [hT₀def]
    rintro _ ⟨s, hs, rfl⟩
    exact hSreg s hs
  obtain ⟨δ, hδ, hδsub⟩ := hT₀.exists_cthickening_subset_open D.regular_isOpen hT₀reg
  have hT : IsCompact (Metric.cthickening δ T₀) := hT₀.cthickening
  obtain ⟨B, hB⟩ := hS.isBounded.exists_norm_le
  have hcont := (smooth_metric_gram_spatial_jets_continuous g hg hδsub α i j r).mono
    (prod_mono_right hKt)
  obtain ⟨η, hη, hηF⟩ := Metric.uniformContinuousOn_iff_le.mp
    ((hT.prod hK).uniformContinuousOn_of_continuous hcont) (ε/2) (half_pos hε)
  obtain ⟨N, hN⟩ := chartGram_jets_uniform_of_metric_convergence G g R
    (hconv _ hT hδsub) α i j hK hKt r (half_pos hε)
  have hlim : Tendsto (fun n => |c n - c'| * (B + 1)) atTop (𝓝 0) := by
    have h0 : Tendsto (fun n => c n - c') atTop (𝓝 0) := by
      simpa using hc.sub_const c'
    simpa using h0.abs.mul_const (B + 1)
  filter_upwards [hlim.eventually_le_const (lt_min hδ hη), eventually_ge_atTop N]
    with n hn hnN s hs y hy
  have hd : dist (c n * s) (c' * s) ≤ min δ η := by
    rw [Real.dist_eq, ← sub_mul, abs_mul]
    have hsB : |s| ≤ B + 1 := by
      have h1 := hB s hs
      rw [Real.norm_eq_abs] at h1
      linarith
    exact (mul_le_mul_of_nonneg_left hsB (abs_nonneg _)).trans hn
  have hmemT₀ : c' * s ∈ T₀ := by
    rw [hT₀def]
    exact ⟨s, hs, rfl⟩
  have hmemT : c n * s ∈ Metric.cthickening δ T₀ :=
    Metric.mem_cthickening_of_dist_le _ _ δ T₀ hmemT₀ (hd.trans (min_le_left _ _))
  have hmemT' : c' * s ∈ Metric.cthickening δ T₀ := Metric.self_subset_cthickening T₀ hmemT₀
  have h1 := hN n hnN (c n * s) hmemT y hy
  have h2 := hηF (c n * s, y) ⟨hmemT, hy⟩ (c' * s, y) ⟨hmemT', hy⟩ (by
    rw [Prod.dist_eq, dist_self, max_eq_left dist_nonneg]
    exact hd.trans (min_le_right _ _))
  rw [dist_eq_norm] at h2
  calc ‖iteratedFDeriv ℝ r (chartGramOnE (G n (c n * s)) α i j) y -
          iteratedFDeriv ℝ r (chartGramOnE (g (c' * s)) α i j) y‖
      ≤ ‖iteratedFDeriv ℝ r (chartGramOnE (G n (c n * s)) α i j) y -
            iteratedFDeriv ℝ r (chartGramOnE (g (c n * s)) α i j) y‖ +
          ‖iteratedFDeriv ℝ r (chartGramOnE (g (c n * s)) α i j) y -
            iteratedFDeriv ℝ r (chartGramOnE (g (c' * s)) α i j) y‖ :=
        norm_sub_le_norm_sub_add_norm_sub _ _ _
    _ ≤ ε/2 + ε/2 := add_le_add h1 h2
    _ = ε := add_halves ε

/-- **The jets of the Gram matrices of parabolically rescaled metrics converge**: the jets at
the rescaled times, multiplied by convergent factors. -/
theorem rescaled_chartGram_jets_tendsto (R : SmoothRiemannianMetric I M)
    (G : ℕ → ℝ → SmoothRiemannianMetric I M) (g : ℝ → SmoothRiemannianMetric I M)
    {D : RealTimeInterval} (hg : MetricFamilySmoothOn D g)
    (hconv : ∀ T : Set ℝ, IsCompact T → T ⊆ D.regular → ∀ K : Set M, IsCompact K →
      ∀ r : ℕ, ∀ ε : ℝ, 0 < ε → ∃ N : ℕ, ∀ n ≥ N, ∀ t ∈ T,
        metricDerivNormSupOn K r (G n t) (g t) R < ε)
    (α : M) (i j : Fin (Module.finrank ℝ E)) {K : Set E} (hK : IsCompact K)
    (hKt : K ⊆ (extChartAt I α).target) (r : ℕ)
    {c : ℕ → ℝ} {c' : ℝ} (hc : Tendsto c atTop (𝓝 c')) {a : ℕ → ℝ} {a' : ℝ}
    (ha : Tendsto a atTop (𝓝 a')) {S : Set ℝ} (hS : IsCompact S)
    (hSreg : ∀ s ∈ S, c' * s ∈ D.regular) {ε : ℝ} (hε : 0 < ε) :
    ∀ᶠ n in atTop, ∀ s ∈ S, ∀ y ∈ K,
      ‖a n • iteratedFDeriv ℝ r (chartGramOnE (G n (c n * s)) α i j) y -
        a' • iteratedFDeriv ℝ r (chartGramOnE (g (c' * s)) α i j) y‖ ≤ ε := by
  classical
  have hT₀ : IsCompact ((fun s => c' * s) '' S) := hS.image (continuous_const.mul continuous_id)
  have hT₀reg : (fun s => c' * s) '' S ⊆ D.regular := by
    rintro _ ⟨s, hs, rfl⟩
    exact hSreg s hs
  have hcont := (smooth_metric_gram_spatial_jets_continuous g hg hT₀reg α i j r).mono
    (prod_mono_right hKt)
  obtain ⟨Cg, hCg⟩ := (hT₀.prod hK).exists_bound_of_continuousOn hcont
  have hCg0 : 0 ≤ |Cg| := abs_nonneg Cg
  have hjets := chartGram_jets_tendsto_rescaled_time R G g hg hconv α i j hK hKt r hc hS hSreg
    (show 0 < ε/(2*(|a'| + 1)) by positivity)
  have hbd : ∀ᶠ n in atTop, |a n| ≤ |a'| + 1 := by
    have h1 : Tendsto (fun n => |a n|) atTop (𝓝 |a'|) := ha.abs
    exact h1.eventually_le_const (lt_add_one _)
  have hdiff : ∀ᶠ n in atTop, |a n - a'| * (|Cg| + 1) ≤ ε/2 := by
    have h0 : Tendsto (fun n => a n - a') atTop (𝓝 0) := by
      simpa using ha.sub_const a'
    have h1 : Tendsto (fun n => |a n - a'| * (|Cg| + 1)) atTop (𝓝 0) := by
      simpa using h0.abs.mul_const (|Cg| + 1)
    exact h1.eventually_le_const (half_pos hε)
  filter_upwards [hjets, hbd, hdiff] with n hn hna hnd s hs y hy
  have hJ : ‖iteratedFDeriv ℝ r (chartGramOnE (g (c' * s)) α i j) y‖ ≤ |Cg| + 1 := by
    have h1 := hCg (c' * s, y) ⟨⟨s, hs, rfl⟩, hy⟩
    exact h1.trans ((le_abs_self Cg).trans (by linarith))
  have h1 : ‖a n • (iteratedFDeriv ℝ r (chartGramOnE (G n (c n * s)) α i j) y -
      iteratedFDeriv ℝ r (chartGramOnE (g (c' * s)) α i j) y)‖ ≤ ε/2 := by
    rw [norm_smul, Real.norm_eq_abs]
    have h2 := mul_le_mul hna (hn s hs y hy) (norm_nonneg _) (by positivity : 0 ≤ |a'| + 1)
    have h3 : (|a'| + 1) * (ε/(2*(|a'| + 1))) = ε/2 := by
      field_simp
    linarith
  have h2 : ‖(a n - a') • iteratedFDeriv ℝ r (chartGramOnE (g (c' * s)) α i j) y‖ ≤ ε/2 := by
    rw [norm_smul, Real.norm_eq_abs]
    exact (mul_le_mul_of_nonneg_left hJ (abs_nonneg _)).trans hnd
  have hsplit : a n • iteratedFDeriv ℝ r (chartGramOnE (G n (c n * s)) α i j) y -
      a' • iteratedFDeriv ℝ r (chartGramOnE (g (c' * s)) α i j) y =
      a n • (iteratedFDeriv ℝ r (chartGramOnE (G n (c n * s)) α i j) y -
        iteratedFDeriv ℝ r (chartGramOnE (g (c' * s)) α i j) y) +
      (a n - a') • iteratedFDeriv ℝ r (chartGramOnE (g (c' * s)) α i j) y := by
    rw [smul_sub, sub_smul]
    abel
  rw [hsplit]
  exact (norm_add_le _ _).trans (by linarith)

end BryantVerification.TensorChart
