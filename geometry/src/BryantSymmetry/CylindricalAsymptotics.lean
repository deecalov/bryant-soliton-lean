import BryantSymmetry.CylindricalGradient
import BryantSymmetry.LevelRoundness

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold Topology ContDiff
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 600000
namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.Topology.Morse
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.LevelGeometry BryantVerification.CylinderGradient
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

/-- Uniform C0 convergence in necks with any prescribed axial length. -/
theorem steady_cylindrical_gradient_convergence (h : SteadyNoncollapsed3 g f kappa) :
    ∃ C : ℝ, 0 < C ∧
      (∀ x : M, metricScalarAt g x +
        g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C) ∧
      ∀ δ L : ℝ, 0 < δ → 0 < L → ∃ ε : ℝ, 0 < ε ∧ ε ≤ 1 / 10000 ∧ L ≤ ε⁻¹ ∧
        ∃ a : ℝ, ∀ p : M, a ≤ paperPotential f p → ∃ mark : SpatialNeckSphere,
        ∃ V : SpatialNeckWitness (r17ThreeMetric g) mark p ε,
        ∃ σ : ℝ, (σ = 1 ∨ σ = -1) ∧ ∀ x ∈ spatialNeckClosedCore ε,
          (unitCylinderMetric.restrictOpen (spatialNeckBuffer ε)).inner x
            (neckPotentialGradient V (threePaperPotential f) C x -
              σ • restrictedCylinderAxis (spatialNeckBuffer ε) x)
            (neckPotentialGradient V (threePaperPotential f) C x -
              σ • restrictedCylinderAxis (spatialNeckBuffer ε) x) < δ := by
  obtain ⟨C, η, hC, hη, hid, he⟩ := steady_cylindrical_gradient_estimate h
  refine ⟨C, hC, hid, fun δ L hδ hL => ?_⟩
  let ε := min (1 / 10000 : ℝ) (min (1 / (L + 1)) (δ / 20744))
  have hε : 0 < ε := by dsimp [ε]; positivity
  have hεsmall : ε ≤ 1 / 10000 := min_le_left _ _
  have hεL : ε ≤ 1 / (L + 1) := (min_le_right _ _).trans (min_le_left _ _)
  have hεδ : ε ≤ δ / 20744 := (min_le_right _ _).trans (min_le_right _ _)
  have hlength : L ≤ ε⁻¹ := by
    rw [inv_eq_one_div, le_div_iff₀ hε]
    have hh := (le_div_iff₀ (show 0 < L + 1 by linarith)).mp hεL
    nlinarith
  obtain ⟨aN, haN⟩ := he ε hε hεsmall
  have hA : 0 < 2 + 8 * η := by linarith
  obtain ⟨aR, haR⟩ := steady_scalar_small_on_high_potential h
    (show 0 < δ * C / (4 * (2 + 8 * η)) by positivity)
  refine ⟨ε, hε, hεsmall, hlength, max aN aR, fun p hp => ?_⟩
  obtain ⟨mark, V, σ, hσ, hbound⟩ := haN p ((le_max_left _ _).trans hp)
  have hr := haR p ((le_max_right _ _).trans hp)
  have hr' := (le_div_iff₀ (show 0 < 4 * (2 + 8 * η) by positivity)).mp hr
  have hquarter : (2 + 8 * η) * metricScalarAt g p / C ≤ δ / 4 :=
    (div_le_iff₀ hC).mpr (by nlinarith)
  refine ⟨mark, V, σ, hσ, fun x hx => (hbound x hx).trans_lt ?_⟩
  linarith

/-- Relative pinching of the actual induced Gaussian curvature, uniformly over every high level. -/
theorem steady_level_relative_roundness (h : SteadyNoncollapsed3 g f kappa)
    {δ : ℝ} (hδ : 0 < δ) :
    ∃ a : ℝ, ∀ c : ℝ, a ≤ c →
      ∃ hreg : ∀ z : M, paperPotential f z = c →
          ¬ IsCriticalPointAt (model 3) (paperPotential f) z,
        letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) c
          (paperPotential f).contMDiff hreg
        letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) c
          (paperPotential f).contMDiff hreg
        let G := regularLevelMetric (model 3) g (paperPotential f) c
          (paperPotential f).contMDiff hreg
        ∀ (x : LevelSetSpace (paperPotential f) c)
          (u v : TangentSpace 𝓘(ℝ, MorseModel 2) x),
          G.inner x u u = 1 → G.inner x v v = 1 → G.inner x u v = 0 →
          |2 * metricRm04StandardAt G x u v v u / metricScalarAt g x.1 - 1| ≤ δ := by
  obtain ⟨D, hD, aK, haK⟩ := steady_level_curvature_roundness h
  obtain ⟨aR, haR⟩ := steady_scalar_small_on_high_potential h
    (show 0 < δ / (2 * D) by positivity)
  refine ⟨max aK aR, fun c hc => ?_⟩
  obtain ⟨hreg, hbound⟩ := haK c ((le_max_left _ _).trans hc)
  refine ⟨hreg, ?_⟩
  let _ := manifoldLevelSetChartedSpace (model 3) (paperPotential f) c (paperPotential f).contMDiff hreg
  let _ := manifoldLevelSetIsManifold (model 3) (paperPotential f) c (paperPotential f).contMDiff hreg
  let G := regularLevelMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg
  change ∀ (x : LevelSetSpace (paperPotential f) c)
    (u v : TangentSpace 𝓘(ℝ, MorseModel 2) x),
    G.inner x u u = 1 → G.inner x v v = 1 → G.inner x u v = 0 →
    |2 * metricRm04StandardAt G x u v v u / metricScalarAt g x.1 - 1| ≤ δ
  intro x u v hu hv huv
  have hR := steady_scalar_positive h x.1
  have hh := hbound x u v hu hv huv
  have hr := haR x.1 (by rw [x.2]; exact (le_max_right _ _).trans hc)
  have hr' := (le_div_iff₀ (show 0 < 2 * D by positivity)).mp hr
  have hscaled : 2 * |metricRm04StandardAt G x u v v u - metricScalarAt g x.1 / 2| ≤
      δ * metricScalarAt g x.1 := by
    have hm := mul_le_mul_of_nonneg_right hr' hR.le
    nlinarith
  have heq : 2 * metricRm04StandardAt G x u v v u / metricScalarAt g x.1 - 1 =
      2 * (metricRm04StandardAt G x u v v u - metricScalarAt g x.1 / 2) / metricScalarAt g x.1 := by
    field_simp
  rw [heq, abs_div, abs_mul, abs_of_pos hR]
  norm_num
  exact (div_le_iff₀ hR).mpr hscaled

end BryantVerification.Symmetry
