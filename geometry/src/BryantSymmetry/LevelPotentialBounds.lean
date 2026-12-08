import BryantSymmetry.ScalarPotentialComparison
import BryantSymmetry.LevelRoundness

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1200000

namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Topology.Morse
open BryantVerification.UpstreamAdapter BryantVerification.LevelGeometry BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

/-- Quantitative intrinsic curvature pinching on every point of every high level.
This does not assert convergence of the entire level metric in a common marking. -/
theorem steady_level_potential_curvature_bounds (h : SteadyNoncollapsed3 g f kappa) :
    ∃ p : M, (∀ x : M, 1 ≤ shiftedPotential f p x) ∧
      ∃ D E : ℝ, 0 < D ∧ 0 < E ∧ ∃ A : ℝ, ∀ c : ℝ, A ≤ c →
      ∃ hreg : ∀ z : M, paperPotential f z = c →
          ¬ IsCriticalPointAt (model 3) (paperPotential f) z,
        letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) c
          (paperPotential f).contMDiff hreg
        letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) c
          (paperPotential f).contMDiff hreg
        let G := regularLevelMetric (model 3) g (paperPotential f) c
          (paperPotential f).contMDiff hreg
        ∀ (x : LevelSetSpace (paperPotential f) c)
          (v w : TangentSpace 𝓘(ℝ, MorseModel 2) x),
          G.inner x v v = 1 → G.inner x w w = 1 → G.inner x v w = 0 →
          |metricRm04StandardAt G x v w w v - metricScalarAt g x.1 / 2| ≤
            D / shiftedPotential f p x.1 ^ 2 ∧
          |2 * metricRm04StandardAt G x v w w v / metricScalarAt g x.1 - 1| ≤
            E / shiftedPotential f p x.1 := by
  obtain ⟨p, a, B, _ha, hB, hu, hb⟩ := steady_scalar_potential_comparison h
  obtain ⟨D, hD, A, hlevel⟩ := steady_level_curvature_roundness h
  refine ⟨p, hu, D * B ^ 2, 2 * D * B, by positivity, by positivity, A,
    fun c hc => ?_⟩
  obtain ⟨hreg, hpinch⟩ := hlevel c hc
  refine ⟨hreg, ?_⟩
  let _ := manifoldLevelSetChartedSpace (model 3) (paperPotential f) c
    (paperPotential f).contMDiff hreg
  let _ := manifoldLevelSetIsManifold (model 3) (paperPotential f) c
    (paperPotential f).contMDiff hreg
  let G := regularLevelMetric (model 3) g (paperPotential f) c
    (paperPotential f).contMDiff hreg
  change ∀ (x : LevelSetSpace (paperPotential f) c)
    (v w : TangentSpace 𝓘(ℝ, MorseModel 2) x),
    G.inner x v v = 1 → G.inner x w w = 1 → G.inner x v w = 0 →
    |metricRm04StandardAt G x v w w v - metricScalarAt g x.1 / 2| ≤
      D * B ^ 2 / shiftedPotential f p x.1 ^ 2 ∧
    |2 * metricRm04StandardAt G x v w w v / metricScalarAt g x.1 - 1| ≤
      2 * D * B / shiftedPotential f p x.1
  intro x v w hv hw hvw
  have hk := hpinch x v w hv hw hvw
  have hr : 0 < metricScalarAt g x.1 := steady_scalar_positive h x.1
  have hs : metricScalarAt g x.1 ^ 2 ≤ (B / shiftedPotential f p x.1)^2 :=
    pow_le_pow_left₀ hr.le (hb x.1).2 2
  constructor
  · exact hk.trans ((mul_le_mul_of_nonneg_left hs hD.le).trans_eq (by
      rw [div_pow, mul_div_assoc]))
  · have heq : 2 * metricRm04StandardAt G x v w w v / metricScalarAt g x.1 - 1 =
        2 * (metricRm04StandardAt G x v w w v - metricScalarAt g x.1 / 2) /
          metricScalarAt g x.1 := by field_simp
    rw [heq, abs_div, abs_mul, abs_of_pos hr]
    norm_num
    have hd : 2 * |metricRm04StandardAt G x v w w v - metricScalarAt g x.1 / 2| /
        metricScalarAt g x.1 ≤ 2 * D * metricScalarAt g x.1 := by
      apply (div_le_iff₀ hr).mpr
      nlinarith
    exact hd.trans ((mul_le_mul_of_nonneg_left (hb x.1).2
      (by positivity : 0 ≤ 2 * D)).trans_eq (by ring))

end BryantVerification.Symmetry
