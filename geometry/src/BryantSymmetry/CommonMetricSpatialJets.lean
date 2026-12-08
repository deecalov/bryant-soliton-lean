import DifferentialGeometry.Geometry.Metric.Convergence.Coordinates.UniformParameter
import DifferentialGeometry.Geometry.Metric.Family.ChartCurvature.CompactBounds

noncomputable section
set_option autoImplicit false
open Set Filter
open scoped Manifold ContDiff Topology BigOperators
namespace BryantVerification.ParabolicLp
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.CheegerGromovCompactness
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]
  [T2Space M] [SigmaCompactSpace M]

/-- Uniform intrinsic metric convergence gives one bound for all spatial
coordinate jets up to a prescribed order, uniformly in time and index. -/
theorem eventually_bounded_metric_spatial_jets
    (R : SmoothRiemannianMetric I M) (G : ℕ → ℝ → SmoothRiemannianMetric I M)
    (g : ℝ → SmoothRiemannianMetric I M) {D : RealTimeInterval} (hg : MetricFamilySmoothOn D g)
    {J : Set ℝ} (hJreg : J ⊆ D.regular) (hJ : IsCompact J)
    (hconv : ∀ K : Set M, IsCompact K → ∀ r : ℕ, ∀ ε : ℝ, 0 < ε →
      ∃ N : ℕ, ∀ n ≥ N, ∀ t ∈ J, metricDerivNormSupOn K r (G n t) (g t) R < ε)
    (α : M) {K : Set E} (hK : IsCompact K) (hKt : K ⊆ (extChartAt I α).target) (order : ℕ) :
    ∃ C : ℝ, 0 < C ∧ ∀ᶠ n in atTop, ∀ r ≤ order, ∀ i j : Fin (Module.finrank ℝ E),
      ∀ t ∈ J, ∀ y ∈ K, ‖iteratedFDeriv ℝ r (chartGramOnE (G n t) α i j) y‖ ≤ C := by
  classical
  have hKi : K ⊆ interior (extChartAt I α).target := by
    rw [(isOpen_extChartAt_target (I := I) α).interior_eq]
    exact hKt
  have hb (r : Fin (order+1)) : ∃ C : ℝ, 0 < C ∧ ∀ᶠ n in atTop,
      ∀ i j : Fin (Module.finrank ℝ E), ∀ t ∈ J, ∀ y ∈ K,
        ‖iteratedFDeriv ℝ r.val (chartGramOnE (G n t) α i j) y‖ ≤ C := by
    obtain ⟨C, hC, hB⟩ := MetricFamilySmoothOn.exists_chartGram_jet_bound_on_compact hg hJreg hJ
      (fun _ : Unit => α) (fun _ => K) (fun _ => hK) (fun _ => hKi) r.val
    have he (i j : Fin (Module.finrank ℝ E)) : ∀ᶠ n in atTop, ∀ t ∈ J, ∀ y ∈ K,
        ‖iteratedFDeriv ℝ r.val (chartGramOnE (G n t) α i j) y -
          iteratedFDeriv ℝ r.val (chartGramOnE (g t) α i j) y‖ ≤ 1 := by
      obtain ⟨N, hN⟩ := chartGram_jets_uniform_of_metric_convergence G g R hconv α i j hK hKt r.val  (by norm_num : (0:ℝ) < 1)
      exact eventually_atTop.mpr ⟨N,hN⟩
    have hall : ∀ᶠ n in atTop, ∀ i j : Fin (Module.finrank ℝ E), ∀ t ∈ J, ∀ y ∈ K,
        ‖iteratedFDeriv ℝ r.val (chartGramOnE (G n t) α i j) y -
          iteratedFDeriv ℝ r.val (chartGramOnE (g t) α i j) y‖ ≤ 1 :=
      eventually_all.mpr (fun i => eventually_all.mpr (he i))
    refine ⟨C+1, by linarith, hall.mono ?_⟩
    intro n hn i j t ht y hy
    exact (norm_le_norm_sub_add _ _).trans ((add_le_add (hn i j t ht y hy)
      (hB () i j t ht y hy)).trans_eq (by ring))
  choose C hC hB using hb
  refine ⟨1+∑ r, C r, ?_, ?_⟩
  · have hs : 0 ≤ ∑ r, C r := Finset.sum_nonneg (fun r _ => (hC r).le)
    linarith
  filter_upwards [eventually_all.mpr hB] with n hn
  intro r hr i j t ht y hy
  let q : Fin (order+1) := ⟨r, by omega⟩
  have hs : C q ≤ ∑ r, C r := Finset.single_le_sum (fun r _ => (hC r).le) (Finset.mem_univ q)
  exact (hn q i j t ht y hy).trans (by linarith)

end BryantVerification.ParabolicLp
