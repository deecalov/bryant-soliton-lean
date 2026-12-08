import BryantSymmetry.SolitonLevelGreen
import BryantSymmetry.LevelLaplacianEquation

/-!
A lower bound for the derivative of the weighted variance on the high levels.

Lemma 2.9 of Brendle, arXiv 1202.1264 (Part 45) bounds `e = ⟨∇R, ∇F⟩ + Δ_Σ R + R²` by
`K R² √R`. With the identity of `SolitonLevelGreen` this gives, on every high level,
`V' ≥ ∫ (2 w + (R - m) w³) |∇^Σ R|² + ∫ (R (R - m)² - 2 (R - m) R²) w
      - 2 K ∫ |R - m| R² √R w`, with `w = 1 / √(C - R)`.
-/

noncomputable section
open DifferentialGeometry.Topology.Morse.Polymorphic (levelSetMetric)
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold Topology ContDiff
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.Roundness
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Topology.Morse DifferentialGeometry.Integral.DivergenceTheorem
open BryantVerification.UpstreamAdapter BryantVerification.LevelGeometry
open BryantVerification.Symmetry BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

/-- The pointwise bound of the error term. -/
theorem error_term_real {d e w B : ℝ} (hw : 0 ≤ w) (he : |e| ≤ B) :
    -(|d| * B * w) ≤ d * e * w := by
  have h1 : -(|d| * B) ≤ d * e := by
    have h2 : |d * e| ≤ |d| * B := by
      rw [abs_mul]
      exact mul_le_mul_of_nonneg_left he (abs_nonneg d)
    have h3 := neg_abs_le (d * e)
    linarith
  have h4 := mul_le_mul_of_nonneg_right h1 hw
  linarith

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

private local instance : MeasurableSpace M := borel M
private local instance : BorelSpace M := ⟨rfl⟩
private local instance (F : M → ℝ) (a : ℝ) : MeasurableSpace (LevelSetSpace F a) :=
  borel (LevelSetSpace F a)
private local instance (F : M → ℝ) (a : ℝ) : BorelSpace (LevelSetSpace F a) := ⟨rfl⟩

omit [SigmaCompactSpace M] in
/-- The metric of a level in the project and in the library are the same. -/
theorem regularLevelMetric_eq_levelSetMetric {c : ℝ}
    (hreg : ∀ x : M, paperPotential f x = c →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x) :
    regularLevelMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg =
      levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg :=
  rfl

/-- The derivative of the weighted variance on the high levels is at least
`∫ (2 w + (R - m) w³) |∇^Σ R|² + ∫ (R (R - m)² - 2 (R - m) R²) w - 2 K ∫ |R - m| R² √R w`. -/
theorem steady_levelVariance_deriv_lower (h : SteadyNoncollapsed3 g f kappa) :
    ∃ K : ℝ, 0 < K ∧ ∃ a : ℝ, ∀ {C : ℝ},
      (∀ x : M, metricScalarAt g x +
        g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C) →
      ∀ {p : M}
      (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
      {c : ℝ} (hc : paperPotential f p < c), a ≤ c →
      letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) c
        (paperPotential f).contMDiff (level_regular_of_unique_critical hcrit hc)
      letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) c
        (paperPotential f).contMDiff (level_regular_of_unique_critical hcrit hc)
      letI : SigmaCompactSpace (LevelSetSpace (paperPotential f) c) :=
        (isClosed_eq (paperPotential f).contMDiff.continuous continuous_const).sigmaCompactSpace
      ∃ D : ℝ, HasDerivAt (levelVariance g f) D c ∧
        (∫ y : LevelSetSpace (paperPotential f) c,
            (2 * (Real.sqrt (C - metricScalarAt g y.1))⁻¹ +
                (metricScalarAt g y.1 - levelMean g f c) *
                  (Real.sqrt (C - metricScalarAt g y.1))⁻¹ ^ 3) *
              normGradSqFun (levelSetMetric (model 3) g (paperPotential f) c
                (paperPotential f).contMDiff (level_regular_of_unique_critical hcrit hc))
                (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1) y
            ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
              (M := LevelSetSpace (paperPotential f) c)
              (levelSetMetric (model 3) g (paperPotential f) c
                (paperPotential f).contMDiff (level_regular_of_unique_critical hcrit hc)))) +
          (∫ y : LevelSetSpace (paperPotential f) c,
            (metricScalarAt g y.1 * (metricScalarAt g y.1 - levelMean g f c) ^ 2 -
                2 * (metricScalarAt g y.1 - levelMean g f c) * metricScalarAt g y.1 ^ 2) *
              (Real.sqrt (C - metricScalarAt g y.1))⁻¹
            ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
              (M := LevelSetSpace (paperPotential f) c)
              (levelSetMetric (model 3) g (paperPotential f) c
                (paperPotential f).contMDiff (level_regular_of_unique_critical hcrit hc)))) -
          2 * K * ∫ y : LevelSetSpace (paperPotential f) c,
            |metricScalarAt g y.1 - levelMean g f c| *
              (metricScalarAt g y.1 ^ 2 * Real.sqrt (metricScalarAt g y.1)) *
              (Real.sqrt (C - metricScalarAt g y.1))⁻¹
            ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
              (M := LevelSetSpace (paperPotential f) c)
              (levelSetMetric (model 3) g (paperPotential f) c
                (paperPotential f).contMDiff (level_regular_of_unique_critical hcrit hc))) ≤
          D := by
  obtain ⟨K, hK, a, hE⟩ := steady_level_laplacian_scalar_equation h
  refine ⟨K, hK, a, fun {C} hC {p} hcrit {c} hc hca => ?_⟩
  obtain ⟨hreg', hbound⟩ := hE c hca
  have hreg := level_regular_of_unique_critical hcrit hc
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) c
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) c
    (paperPotential f).contMDiff hreg
  let : SigmaCompactSpace (LevelSetSpace (paperPotential f) c) :=
    (isClosed_eq (paperPotential f).contMDiff.continuous continuous_const).sigmaCompactSpace
  have hι : ContMDiff 𝓘(ℝ, MorseModel 2) (model 3) ∞
      (fun y : LevelSetSpace (paperPotential f) c => y.1) :=
    contMDiff_levelSetInclusion (model 3) (paperPotential f) c (paperPotential f).contMDiff hreg
  have hR := metricScalar_smooth g
  have hRS : ContMDiff 𝓘(ℝ, MorseModel 2) 𝓘(ℝ, ℝ) ∞
      (fun y : LevelSetSpace (paperPotential f) c => metricScalarAt g y.1) := hR.comp hι
  have hpos (y : LevelSetSpace (paperPotential f) c) : 0 < C - metricScalarAt g y.1 :=
    level_gradient_sq_pos hC hreg y.1 y.2
  set G := levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg
    with hGdef
  have cR : Continuous (fun y : LevelSetSpace (paperPotential f) c => metricScalarAt g y.1) :=
    hRS.continuous
  have cw : Continuous (fun y : LevelSetSpace (paperPotential f) c =>
      (Real.sqrt (C - metricScalarAt g y.1))⁻¹) :=
    ((continuous_const.sub cR).sqrt).inv₀ (fun y => (Real.sqrt_pos.mpr (hpos y)).ne')
  have cP : Continuous (fun y : LevelSetSpace (paperPotential f) c =>
      g.inner y.1 (gradFun g (fun z : M => metricScalarAt g z) y.1)
        (gradFun g (paperPotential f) y.1)) := by
    have hsw : (fun x : M => g.inner x (gradFun g (fun z : M => metricScalarAt g z) x)
        (gradFun g (paperPotential f) x)) =
        fun x : M => g.inner x (gradFun g (paperPotential f) x)
          (gradFun g (fun z : M => metricScalarAt g z) x) :=
      funext (fun x => g.symm x _ _)
    have hc0 := inner_gradient_continuous (g := g) (f := f) hR
    rw [← hsw] at hc0
    exact hc0.comp continuous_subtype_val
  have cL : Continuous (fun y : LevelSetSpace (paperPotential f) c =>
      laplacian (LeviCivita G) G
        (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1) y) := by
    have hfun : (fun y : LevelSetSpace (paperPotential f) c =>
        laplacian (LeviCivita G) G
          (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1) y) =
        fun y : LevelSetSpace (paperPotential f) c =>
          ΔG G ⟨fun y : LevelSetSpace (paperPotential f) c => metricScalarAt g y.1, hRS⟩ y :=
      funext (fun y => laplacian_levi_eq G hRS y)
    rw [hfun]
    exact (divergence_g_contMDiff G _).continuous
  have iE : Integrable (fun y : LevelSetSpace (paperPotential f) c =>
      (metricScalarAt g y.1 - levelMean g f c) *
        (g.inner y.1 (gradFun g (fun z : M => metricScalarAt g z) y.1)
            (gradFun g (paperPotential f) y.1) +
          laplacian (LeviCivita G) G
            (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1) y +
          metricScalarAt g y.1 ^ 2) *
        (Real.sqrt (C - metricScalarAt g y.1))⁻¹)
      (Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
        (M := LevelSetSpace (paperPotential f) c) G) :=
    level_integrable h hreg (((cR.sub continuous_const).mul ((cP.add cL).add (cR.pow 2))).mul cw)
  have iB : Integrable (fun y : LevelSetSpace (paperPotential f) c =>
      -(|metricScalarAt g y.1 - levelMean g f c| *
        (metricScalarAt g y.1 ^ 2 * Real.sqrt (metricScalarAt g y.1)) *
        (Real.sqrt (C - metricScalarAt g y.1))⁻¹))
      (Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
        (M := LevelSetSpace (paperPotential f) c) G) :=
    level_integrable h hreg
      ((((cR.sub continuous_const).abs.mul ((cR.pow 2).mul cR.sqrt)).mul cw).neg)
  have hmono : (∫ y : LevelSetSpace (paperPotential f) c,
      -(|metricScalarAt g y.1 - levelMean g f c| *
        (metricScalarAt g y.1 ^ 2 * Real.sqrt (metricScalarAt g y.1)) *
        (Real.sqrt (C - metricScalarAt g y.1))⁻¹)
      ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
        (M := LevelSetSpace (paperPotential f) c) G)) * K ≤
      ∫ y : LevelSetSpace (paperPotential f) c,
        (metricScalarAt g y.1 - levelMean g f c) *
          (g.inner y.1 (gradFun g (fun z : M => metricScalarAt g z) y.1)
              (gradFun g (paperPotential f) y.1) +
            laplacian (LeviCivita G) G
              (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1) y +
            metricScalarAt g y.1 ^ 2) *
          (Real.sqrt (C - metricScalarAt g y.1))⁻¹
        ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
          (M := LevelSetSpace (paperPotential f) c) G) := by
    rw [← integral_mul_const]
    refine integral_mono (iB.mul_const K) iE (fun y => ?_)
    have hb := hbound y
    have hw0 : 0 ≤ (Real.sqrt (C - metricScalarAt g y.1))⁻¹ :=
      inv_nonneg.mpr (Real.sqrt_nonneg _)
    have hb' : |g.inner y.1 (gradFun g (fun z : M => metricScalarAt g z) y.1)
          (gradFun g (paperPotential f) y.1) +
        laplacian (LeviCivita G) G
          (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1) y +
        metricScalarAt g y.1 ^ 2| ≤
        K * (metricScalarAt g y.1 ^ 2 * Real.sqrt (metricScalarAt g y.1)) := hb
    have hpt := error_term_real (d := metricScalarAt g y.1 - levelMean g f c) hw0 hb'
    change -(|metricScalarAt g y.1 - levelMean g f c| *
        (metricScalarAt g y.1 ^ 2 * Real.sqrt (metricScalarAt g y.1)) *
        (Real.sqrt (C - metricScalarAt g y.1))⁻¹) * K ≤ _
    calc _ = -(|metricScalarAt g y.1 - levelMean g f c| *
          (K * (metricScalarAt g y.1 ^ 2 * Real.sqrt (metricScalarAt g y.1))) *
          (Real.sqrt (C - metricScalarAt g y.1))⁻¹) := by ring
      _ ≤ _ := hpt
  refine ⟨_, steady_levelVariance_hasDerivAt_green h hC hcrit hc, ?_⟩
  rw [integral_neg] at hmono
  linarith

end BryantVerification.Roundness
