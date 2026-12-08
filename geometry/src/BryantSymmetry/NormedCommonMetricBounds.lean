import BryantSymmetry.CommonCoefficientConvergence
import BryantSymmetry.UniformFiniteBounds
import DifferentialGeometry.Geometry.Metric.Family.ChartCurvature.JointSmoothness

noncomputable section
set_option autoImplicit false
open Set Filter
open scoped Manifold ContDiff Topology
namespace BryantVerification.ParabolicLp
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.CheegerGromovCompactness
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]
  [T2Space M] [SigmaCompactSpace M]
variable (R : SmoothRiemannianMetric I M) (G : ℕ → ℝ → SmoothRiemannianMetric I M)
    (g : ℝ → SmoothRiemannianMetric I M) {D : RealTimeInterval} (hg : MetricFamilySmoothOn D g)
    {J : Set ℝ} (hJreg : J ⊆ D.regular) (hJ : IsCompact J)
    (hconv : ∀ K : Set M, IsCompact K → ∀ r : ℕ, ∀ ε : ℝ, 0 < ε →
      ∃ N : ℕ, ∀ n ≥ N, ∀ t ∈ J, metricDerivNormSupOn K r (G n t) (g t) R < ε)
    (α : M) {K : Set E} (hK : IsCompact K) (hKt : K ⊆ (extChartAt I α).target)
include R hg hJreg hJ hconv hK hKt

theorem normed_eventually_bounded_connection_jets (hJdiff : UniqueDiffOn ℝ J) (r : ℕ) :
    ∃ C : ℝ, 0 < C ∧ ∀ᶠ n in atTop, ∀ i j k : Fin (Module.finrank ℝ E),
      ∀ t ∈ J, ∀ y ∈ K, ‖iteratedFDeriv ℝ r (chartChristoffel (G n t) α i j k) y‖ ≤ C := by
  let : CompleteSpace E := FiniteDimensional.complete ℝ E
  have hKi : K ⊆ interior (extChartAt I α).target := by
    rw [(isOpen_extChartAt_target (I := I) α).interior_eq]; exact hKt
  obtain ⟨C,hC,hB⟩ := eventually_uniform_finite_bound (hJ.prod hK)
    (fun (s : Fin (Module.finrank ℝ E) × Fin (Module.finrank ℝ E) × Fin (Module.finrank ℝ E)) n (z : ℝ × E) =>
      iteratedFDeriv ℝ r (chartChristoffel (G n z.1) α s.1 s.2.1 s.2.2) z.2)
    (fun s z => iteratedFDeriv ℝ r (chartChristoffel (g z.1) α s.1 s.2.1 s.2.2) z.2)
    (by
      intro s
      have hh := ((hg.chartChristoffelOnE_contDiffOn hJreg hJdiff α s.1 s.2.1 s.2.2).iteratedFDeriv_snd
        (G := fun t y => chartChristoffel (g t) α s.1 s.2.1 s.2.2 y)
        isOpen_interior r (m := 0) (n := ∞)
        (by simpa only [zero_add] using (show (r : WithTop ℕ∞) ≤ ∞ from WithTop.coe_le_coe.mpr le_top))).continuousOn
      exact hh.mono (prod_mono_right hKi))
    (by
      intro s ε hε
      obtain ⟨N,hN⟩ := common_connection_jets_converge R G g hg hJreg hJ hconv α hK hKt s.1 s.2.1 s.2.2 r ε hε
      exact eventually_atTop.mpr ⟨N,fun n hn z hz => hN n hn z.1 hz.1 z.2 hz.2⟩)
  exact ⟨C,hC,hB.mono fun n hn i j k t ht y hy => hn (i,j,k) (t,y) ⟨ht,hy⟩⟩

theorem normed_eventually_bounded_inverse_metric_entries :
    ∃ C : ℝ, 0 < C ∧ ∀ᶠ n in atTop, ∀ i j : Fin (Module.finrank ℝ E),
      ∀ t ∈ J, ∀ y ∈ K, |chartInvGramOnE (G n t) α i j y| ≤ C := by
  let : CompleteSpace E := FiniteDimensional.complete ℝ E
  have hKi : K ⊆ interior (extChartAt I α).target := by
    rw [(isOpen_extChartAt_target (I := I) α).interior_eq]; exact hKt
  obtain ⟨C,hC,hB⟩ := eventually_uniform_finite_bound (hJ.prod hK)
    (fun (s : Fin (Module.finrank ℝ E) × Fin (Module.finrank ℝ E)) n (z : ℝ × E) =>
      chartInvGramOnE (G n z.1) α s.1 s.2 z.2)
    (fun s z => chartInvGramOnE (g z.1) α s.1 s.2 z.2)
    (fun s => (hg.chartInvGramOnE_continuousOn hJreg α s.1 s.2).mono (prod_mono_right hKi))
    (by
      intro s ε hε
      obtain ⟨N,hN⟩ := common_inverse_metric_jets_converge R G g hg hJreg hJ hconv α hK hKt s.1 s.2 0 ε hε
      refine eventually_atTop.mpr ⟨N,fun n hn z hz => ?_⟩
      have hh := hN n hn z.1 hz.1 z.2 hz.2
      simpa only [iteratedFDeriv_zero_eq_comp, Function.comp_apply, ← map_sub,
        LinearIsometryEquiv.norm_map] using hh)
  refine ⟨C,hC,hB.mono ?_⟩
  intro n hn i j t ht y hy
  simpa only [Real.norm_eq_abs] using hn (i,j) (t,y) ⟨ht,hy⟩

theorem normed_eventually_bounded_Ricci_entries :
    ∃ C : ℝ, 0 < C ∧ ∀ᶠ n in atTop, ∀ i j : Fin (Module.finrank ℝ E),
      ∀ t ∈ J, ∀ y ∈ K, |chartRicciTensor (G n t) α i j y| ≤ C := by
  have hKi : K ⊆ interior (extChartAt I α).target := by
    rw [(isOpen_extChartAt_target (I := I) α).interior_eq]; exact hKt
  have hgram : chartGramFamilyJointSmoothOn g α D.regular := by
    intro i j t y ht hy
    exact (hg.chartGramOnE_contDiffOn Subset.rfl α i j (t,y) ⟨ht,hy⟩).contDiffAt
      (prod_mem_nhds (D.regular_isOpen.mem_nhds ht) (isOpen_interior.mem_nhds hy))
  obtain ⟨C,hC,hB⟩ := eventually_uniform_finite_bound (hJ.prod hK)
    (fun (s : Fin (Module.finrank ℝ E) × Fin (Module.finrank ℝ E)) n (z : ℝ × E) =>
      chartRicciTensor (G n z.1) α s.1 s.2 z.2)
    (fun s z => chartRicciTensor (g z.1) α s.1 s.2 z.2)
    (by
      intro s
      have hh : ContinuousOn (fun z : ℝ × E => chartRicciTensor (g z.1) α s.1 s.2 z.2)
          (J ×ˢ interior (extChartAt I α).target) :=
        fun z hz => (chartRicciTensor_joint_contDiffAt g α hgram s.1 s.2 (hJreg hz.1) hz.2).continuousAt.continuousWithinAt
      exact hh.mono (prod_mono_right hKi))
    (by
      intro s ε hε
      obtain ⟨N,hN⟩ := common_Ricci_jets_converge R G g hg hJreg hJ hconv α hK hKt s.1 s.2 0 ε hε
      refine eventually_atTop.mpr ⟨N,fun n hn z hz => ?_⟩
      have hh := hN n hn z.1 hz.1 z.2 hz.2
      simpa only [iteratedFDeriv_zero_eq_comp, Function.comp_apply, ← map_sub,
        LinearIsometryEquiv.norm_map] using hh)
  refine ⟨C,hC,hB.mono ?_⟩
  intro n hn i j t ht y hy
  simpa only [Real.norm_eq_abs] using hn (i,j) (t,y) ⟨ht,hy⟩

end BryantVerification.ParabolicLp
