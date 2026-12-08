import BryantSymmetry.CommonMetricSpatialJets
import DifferentialGeometry.Geometry.Metric.Convergence.Coordinates.JetOperators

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

omit [T2Space M] [SigmaCompactSpace M] in
theorem smooth_metric_gram_spatial_jets_continuous
    (g : ℝ → SmoothRiemannianMetric I M) {D : RealTimeInterval} (hg : MetricFamilySmoothOn D g)
    {J : Set ℝ} (hJreg : J ⊆ D.regular) (α : M) (i j : Fin (Module.finrank ℝ E)) (r : ℕ) :
    ContinuousOn (fun z : ℝ × E => iteratedFDeriv ℝ r (chartGramOnE (g z.1) α i j) z.2)
      (J ×ˢ (extChartAt I α).target) := by
  have hh := ((hg.chartGramOnE_contDiffOn hJreg α i j).iteratedFDeriv_snd
    (G := fun t y => chartGramOnE (g t) α i j y) isOpen_interior r (m := 0) (n := ∞)
      (by simpa only [zero_add] using
        (show (r : WithTop ℕ∞) ≤ ∞ from WithTop.coe_le_coe.mpr le_top))).continuousOn
  rwa [(isOpen_extChartAt_target (I := I) α).interior_eq] at hh

variable (R : SmoothRiemannianMetric I M) (G : ℕ → ℝ → SmoothRiemannianMetric I M)
    (g : ℝ → SmoothRiemannianMetric I M) {D : RealTimeInterval} (hg : MetricFamilySmoothOn D g)
    {J : Set ℝ} (hJreg : J ⊆ D.regular) (hJ : IsCompact J)
    (hconv : ∀ K : Set M, IsCompact K → ∀ r : ℕ, ∀ ε : ℝ, 0 < ε →
      ∃ N : ℕ, ∀ n ≥ N, ∀ t ∈ J, metricDerivNormSupOn K r (G n t) (g t) R < ε)
    (α : M) {K : Set E} (hK : IsCompact K) (hKt : K ⊆ (extChartAt I α).target)

include R hg hJreg hJ hconv hK hKt

theorem common_inverse_metric_jets_converge (i j : Fin (Module.finrank ℝ E)) (r : ℕ) :
    ∀ ε : ℝ, 0 < ε → ∃ N : ℕ, ∀ n ≥ N, ∀ t ∈ J, ∀ y ∈ K,
      ‖iteratedFDeriv ℝ r (chartInvGramOnE (G n t) α i j) y-
        iteratedFDeriv ℝ r (chartInvGramOnE (g t) α i j) y‖ ≤ ε := by
  apply uniform_spatial_jets_chartInvGram_of_gram hJ.isSeqCompact G g α
    (isOpen_extChartAt_target (I := I) α) Subset.rfl _ _ i j hK hKt r
  · intro i j Q hQ hQt r ε hε
    exact chartGram_jets_uniform_of_metric_convergence G g R hconv α i j hQ hQt r hε
  · exact fun i j r => smooth_metric_gram_spatial_jets_continuous g hg hJreg α i j r

theorem common_connection_jets_converge (i j k : Fin (Module.finrank ℝ E)) (r : ℕ) :
    ∀ ε : ℝ, 0 < ε → ∃ N : ℕ, ∀ n ≥ N, ∀ t ∈ J, ∀ y ∈ K,
      ‖iteratedFDeriv ℝ r (chartChristoffel (G n t) α i j k) y-
        iteratedFDeriv ℝ r (chartChristoffel (g t) α i j k) y‖ ≤ ε := by
  apply uniform_spatial_jets_chartChristoffel_of_gram hJ.isSeqCompact G g α
    (isOpen_extChartAt_target (I := I) α) Subset.rfl _ _ i j k hK hKt r
  · intro i j Q hQ hQt r ε hε
    exact chartGram_jets_uniform_of_metric_convergence G g R hconv α i j hQ hQt r hε
  · exact fun i j r => smooth_metric_gram_spatial_jets_continuous g hg hJreg α i j r

theorem common_Ricci_jets_converge (i j : Fin (Module.finrank ℝ E)) (r : ℕ) :
    ∀ ε : ℝ, 0 < ε → ∃ N : ℕ, ∀ n ≥ N, ∀ t ∈ J, ∀ y ∈ K,
      ‖iteratedFDeriv ℝ r (chartRicciTensor (G n t) α i j) y-
        iteratedFDeriv ℝ r (chartRicciTensor (g t) α i j) y‖ ≤ ε := by
  apply uniform_spatial_jets_chartRicci_of_gram hJ.isSeqCompact G g α
    (isOpen_extChartAt_target (I := I) α) Subset.rfl _ _ i j hK hKt r
  · intro i j Q hQ hQt r ε hε
    exact chartGram_jets_uniform_of_metric_convergence G g R hconv α i j hQ hQt r hε
  · exact fun i j r => smooth_metric_gram_spatial_jets_continuous g hg hJreg α i j r

end BryantVerification.ParabolicLp
