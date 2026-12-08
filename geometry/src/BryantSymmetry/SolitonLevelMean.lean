import BryantSymmetry.SolitonLevelMass
import BryantSymmetry.SolitonVarianceODE
import BryantSymmetry.LevelMeanBounds
import BryantSymmetry.MeanInverseBound

/-!
The weighted mean of the scalar curvature on the levels: `m(c) = C / u + O(u^(-3/2))` under
Lemma 2.10 (`LevelGap`), with `u = c + 1 - F(p)`.

On a high level `R u ∈ [C/2, 3C/2]` (Part 50), so `R` and `m` lie in `[C / (2 u), 2 C / u]`.
The derivative of the mean (`SolitonLevelMass`), the bounds of `LevelMeanBounds`, Lemma 2.9
(Part 45) and the identity of the derivative of the variance (Part 49) give, on every high
level, `-(C m' / m²) ≤ 1 + 4 / u + 8 (u V / A) / C² + 32 K √(2 C / u)` and
`-(C m' / m²) ≥ 1 - 32 K √(2 C / u) - (4 / C²) u² V' / A - (4 / C²) ((24 + 2 K / C) u V / A
+ 64 K C⁴ / u²)`, and `u A' ≤ 4 A`. Under `LevelGap` the variance is `O(u^(-3/2))` (Part 51)
and the area is bounded below, so `u V / A = O(u^(-1/2))`; the integration of the two bounds
(`MeanInverseBound`) gives `|C / m - u| = O(√u)`, hence `|m - C / u| = O(u^(-3/2))`. This is
the integrated form of `⟨X, ∇(1/R - f)⟩ = O(r^(-1/4))` in the proof of Proposition 2.13 of
Brendle, arXiv 1202.1264, for the mean of `R` on the levels.
-/

noncomputable section
open DifferentialGeometry.Topology.Morse.Polymorphic (levelSetMetric)
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold Topology ContDiff
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 3200000
namespace BryantVerification.Roundness
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Topology.Morse DifferentialGeometry.Integral.DivergenceTheorem
open BryantVerification.UpstreamAdapter BryantVerification.LevelGeometry
open BryantVerification.Symmetry BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

/-- `u A' ≤ 4 A` from `A' ≤ hi W`, `W ≤ A / (C - hi)` and `hi ≤ 2 C / u`. -/
theorem area_derivative_real {C u hi A S W : ℝ} (hC : 0 < C) (hu : 4 ≤ u) (hhi0 : 0 ≤ hi)
    (hhi : hi ≤ 2 * C / u) (hA : 0 ≤ A) (hSW : S ≤ hi * W) (hWle : W ≤ A / (C - hi)) :
    u * S ≤ 4 * A := by
  have hu0 : 0 < u := by linarith
  have hhiu : hi * u ≤ 2 * C := (le_div_iff₀ hu0).mp hhi
  have hChi : C / 2 ≤ C - hi := by nlinarith
  have hChi0 : 0 < C - hi := by linarith
  have h1 : S ≤ hi * (A / (C - hi)) := hSW.trans (mul_le_mul_of_nonneg_left hWle hhi0)
  have h2 : hi * (A / (C - hi)) * u ≤ 4 * A := by
    have e : hi * (A / (C - hi)) * u = (hi * u) * A / (C - hi) := by ring
    rw [e, div_le_iff₀ hChi0]
    nlinarith
  nlinarith

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]

private local instance : MeasurableSpace M := borel M
private local instance : BorelSpace M := ⟨rfl⟩
private local instance (F : M → ℝ) (a : ℝ) : MeasurableSpace (LevelSetSpace F a) :=
  borel (LevelSetSpace F a)
private local instance (F : M → ℝ) (a : ℝ) : BorelSpace (LevelSetSpace F a) := ⟨rfl⟩

variable {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

/-- The two bounds of the derivative of `C / m` on every high level. -/
theorem steady_level_mean_ode (h : SteadyNoncollapsed3 g f kappa) {C : ℝ} (hCpos : 0 < C)
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p) :
    ∃ a K : ℝ, 4 + paperPotential f p ≤ a ∧ 0 ≤ K ∧ ∀ c : ℝ, a < c →
      C / (2 * (c + 1 - paperPotential f p)) ≤ levelMean g f c ∧
      levelMean g f c ≤ 2 * C / (c + 1 - paperPotential f p) ∧
      0 < levelArea g f c ∧ 0 ≤ levelVariance g f c ∧
      HasDerivAt (levelMean g f) (deriv (levelMean g f) c) c ∧
      HasDerivAt (levelArea g f) (deriv (levelArea g f) c) c ∧
      HasDerivAt (levelVariance g f) (deriv (levelVariance g f) c) c ∧
      (c + 1 - paperPotential f p) * deriv (levelArea g f) c ≤ 4 * levelArea g f c ∧
      -(C * deriv (levelMean g f) c / levelMean g f c ^ 2) ≤
        1 + 4 / (c + 1 - paperPotential f p) +
          8 * ((c + 1 - paperPotential f p) * levelVariance g f c / levelArea g f c) / C ^ 2 +
          32 * K * Real.sqrt (2 * C / (c + 1 - paperPotential f p)) ∧
      1 - 32 * K * Real.sqrt (2 * C / (c + 1 - paperPotential f p)) -
          4 / C ^ 2 * ((c + 1 - paperPotential f p) * (c + 1 - paperPotential f p) *
            deriv (levelVariance g f) c / levelArea g f c) -
          4 / C ^ 2 * ((24 + 2 * K / C) *
              ((c + 1 - paperPotential f p) * levelVariance g f c / levelArea g f c) +
            64 * K * C ^ 4 / (c + 1 - paperPotential f p) ^ 2) ≤
        -(C * deriv (levelMean g f) c / levelMean g f c ^ 2) := by
  obtain ⟨K, hK, a₉, hE9⟩ := steady_level_laplacian_scalar_equation h
  obtain ⟨A₁, hA₁⟩ := steady_scalar_mul_potential_uniform_at_critical h hCpos hC hcrit
    (ε := C / 2) (by positivity)
  set a : ℝ := max (max a₉ (A₁ + paperPotential f p)) (4 + paperPotential f p) with ha
  have h4a : 4 + paperPotential f p ≤ a := le_max_right _ _
  refine ⟨a, K, h4a, hK.le, fun c hc => ?_⟩
  have hca9 : a₉ ≤ c := ((le_max_left _ _).trans (le_max_left _ _)).trans hc.le
  have hcA : A₁ + paperPotential f p ≤ c :=
    ((le_max_right _ _).trans (le_max_left _ _)).trans hc.le
  have hcp : paperPotential f p < c := by linarith
  have hu4 : 4 ≤ c + 1 - paperPotential f p := by linarith
  have hu0 : 0 < c + 1 - paperPotential f p := by linarith
  obtain ⟨_hreg', hbound⟩ := hE9 c hca9
  have hreg : ∀ x : M, paperPotential f x = c →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x :=
    level_regular_of_unique_critical hcrit hcp
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) c
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) c
    (paperPotential f).contMDiff hreg
  let : SigmaCompactSpace (LevelSetSpace (paperPotential f) c) :=
    (isClosed_eq (paperPotential f).contMDiff.continuous continuous_const).sigmaCompactSpace
  have hK0 := steady_potential_sublevel_compact h c
  have hKl : IsCompact {x : M | paperPotential f x = c} :=
    hK0.of_isClosed_subset (isClosed_eq (paperPotential f).contMDiff.continuous continuous_const)
      (fun x hx => le_of_eq hx)
  have : CompactSpace (LevelSetSpace (paperPotential f) c) := isCompact_iff_compactSpace.mp hKl
  have := Integral.Measure.riemannianVolumeMeasure_isFiniteMeasureOnCompacts
    (levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg)
  have hR := metricScalar_smooth g
  have hι : ContMDiff 𝓘(ℝ, MorseModel 2) (model 3) ∞
      (fun y : LevelSetSpace (paperPotential f) c => y.1) :=
    contMDiff_levelSetInclusion (model 3) (paperPotential f) c (paperPotential f).contMDiff hreg
  have hRS : ContMDiff 𝓘(ℝ, MorseModel 2) 𝓘(ℝ, ℝ) ∞
      (fun y : LevelSetSpace (paperPotential f) c => metricScalarAt g y.1) := hR.comp hι
  have hN (y : LevelSetSpace (paperPotential f) c) :
      normGradSqFun g (paperPotential f) y.1 = C - metricScalarAt g y.1 := by
    have hy := hC y.1
    change g.inner y.1 (gradFun g (paperPotential f) y.1)
      (gradFun g (paperPotential f) y.1) = _
    linarith
  have hlev {u : M → ℝ} (hu' : ContMDiff (model 3) 𝓘(ℝ, ℝ) ∞ u) :
      levelFlux (model 3) g (paperPotential f) u c =
        ∫ y : LevelSetSpace (paperPotential f) c,
          u y.1 * Real.sqrt (C - metricScalarAt g y.1)
          ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
            (M := LevelSetSpace (paperPotential f) c)
            (levelSetMetric (model 3) g (paperPotential f) c
              (paperPotential f).contMDiff hreg)) := by
    rw [levelFlux_eq_level_integral (model 3) g (paperPotential f) c hreg hK0 u hu']
    apply integral_congr_ae
    filter_upwards with y
    rw [hN y]
  have hA : levelArea g f c =
      ∫ y : LevelSetSpace (paperPotential f) c, Real.sqrt (C - metricScalarAt g y.1)
        ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
          (M := LevelSetSpace (paperPotential f) c)
          (levelSetMetric (model 3) g (paperPotential f) c
            (paperPotential f).contMDiff hreg)) := by
    unfold levelArea
    rw [hlev (u := fun _ : M => (1 : ℝ)) contMDiff_const]
    simp only [one_mul]
  have hB : levelMass g f c =
      ∫ y : LevelSetSpace (paperPotential f) c,
        metricScalarAt g y.1 * Real.sqrt (C - metricScalarAt g y.1)
        ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
          (M := LevelSetSpace (paperPotential f) c)
          (levelSetMetric (model 3) g (paperPotential f) c
            (paperPotential f).contMDiff hreg)) := hlev hR
  have hmean : levelMean g f c =
      (∫ y : LevelSetSpace (paperPotential f) c,
        metricScalarAt g y.1 * Real.sqrt (C - metricScalarAt g y.1)
        ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
          (M := LevelSetSpace (paperPotential f) c)
          (levelSetMetric (model 3) g (paperPotential f) c
            (paperPotential f).contMDiff hreg))) /
      ∫ y : LevelSetSpace (paperPotential f) c, Real.sqrt (C - metricScalarAt g y.1)
        ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
          (M := LevelSetSpace (paperPotential f) c)
          (levelSetMetric (model 3) g (paperPotential f) c
            (paperPotential f).contMDiff hreg)) := by
    unfold levelMean
    rw [hA, hB]
  have hV := steady_levelVariance_eq h hC hcrit hcp
  -- the values of `R` on the level
  have hRy (y : LevelSetSpace (paperPotential f) c) :
      C / (2 * (c + 1 - paperPotential f p)) ≤ metricScalarAt g y.1 ∧
        metricScalarAt g y.1 ≤ 2 * C / (c + 1 - paperPotential f p) := by
    have hy2 : paperPotential f y.1 = c := y.2
    have hu_y : shiftedPotential f p y.1 = c + 1 - paperPotential f p := by
      rw [shiftedPotential_apply, hy2]
      ring
    have hb := hA₁ y.1 (by rw [hu_y]; linarith)
    rw [hu_y] at hb
    have hb' := abs_le.mp hb
    constructor
    · rw [div_le_iff₀ (by positivity)]
      linarith [hb'.1]
    · rw [le_div_iff₀ (by positivity)]
      linarith [hb'.2]
  have hApos' : 0 < levelArea g f c := steady_levelArea_pos h hcp
  have hApos : 0 < ∫ y : LevelSetSpace (paperPotential f) c,
      Real.sqrt (C - metricScalarAt g y.1)
      ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
        (M := LevelSetSpace (paperPotential f) c)
        (levelSetMetric (model 3) g (paperPotential f) c
          (paperPotential f).contMDiff hreg)) := by
    rw [← hA]
    exact hApos'
  have hhiC : 2 * C / (c + 1 - paperPotential f p) < C := by
    rw [div_lt_iff₀ hu0]
    nlinarith
  have hdata : VarianceData (Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
      (M := LevelSetSpace (paperPotential f) c)
      (levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg))
      (fun y : LevelSetSpace (paperPotential f) c => metricScalarAt g y.1) C
      (C / (2 * (c + 1 - paperPotential f p))) (2 * C / (c + 1 - paperPotential f p)) :=
    { cont := hRS.continuous
      lo_nonneg := by positivity
      lo_le_hi := by
        rw [div_le_div_iff₀ (by positivity) hu0]
        nlinarith
      hi_lt := hhiC
      lower := fun y => (hRy y).1
      upper := fun y => (hRy y).2
      area_pos := hApos }
  set G := levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg
    with hGdef
  have cR : Continuous (fun y : LevelSetSpace (paperPotential f) c => metricScalarAt g y.1) :=
    hRS.continuous
  have cN : Continuous (normGradSqFun G
      (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1)) :=
    normGradSqFun_continuous _ hRS
  have hN0 (y : LevelSetSpace (paperPotential f) c) :
      0 ≤ normGradSqFun G (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1) y :=
    normGradSqFun_nonneg _ _ y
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
  have cE : Continuous (fun y : LevelSetSpace (paperPotential f) c =>
      g.inner y.1 (gradFun g (fun z : M => metricScalarAt g z) y.1)
          (gradFun g (paperPotential f) y.1) +
        laplacian (LeviCivita G) G
          (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1) y +
        metricScalarAt g y.1 ^ 2) := (cP.add cL).add (cR.pow 2)
  have hb (y : LevelSetSpace (paperPotential f) c) :
      |g.inner y.1 (gradFun g (fun z : M => metricScalarAt g z) y.1)
          (gradFun g (paperPotential f) y.1) +
        laplacian (LeviCivita G) G
          (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1) y +
        metricScalarAt g y.1 ^ 2| ≤
        K * (metricScalarAt g y.1 ^ 2 * Real.sqrt (metricScalarAt g y.1)) := hbound y
  -- the bounds of the terms
  have hsplit := mass_weight_split hdata (levelMean g f c)
  have hWA := weight_area_identity hdata
  have hDb := deviation_weight_integral_bounds hdata
  have hSb := mass_weight_bounds hdata
  have hEb := error_mean_bound hdata cE hK.le hb
  have hWle := weight_integral_le hdata
  have hPle := cube_weight_le hdata cN hN0
  have hG1 := gradient_term_lower hdata cN hN0
  have hG2 := curvature_term_lower hdata
  have hE51 := error_term_upper hdata (K := K) (η := 1 / (c + 1 - paperPotential f p)) hK.le
    (by positivity)
  have hmm := hdata.mean_mem
  beta_reduce at hsplit hWA hDb hSb hEb hWle hPle hG1 hG2 hE51 hmm
  rw [← hmean] at hDb hG1 hG2 hE51 hmm
  rw [← hV] at hDb hG2
  rw [← hV, ← hA] at hE51
  rw [← hA] at hWA hWle
  -- the error term of the variance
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
    cont_integrable (((cR.sub continuous_const).mul cE).mul hdata.cw)
  have iB : Integrable (fun y : LevelSetSpace (paperPotential f) c =>
      -(|metricScalarAt g y.1 - levelMean g f c| *
        (metricScalarAt g y.1 ^ 2 * Real.sqrt (metricScalarAt g y.1)) *
        (Real.sqrt (C - metricScalarAt g y.1))⁻¹))
      (Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
        (M := LevelSetSpace (paperPotential f) c) G) :=
    cont_integrable ((((cR.sub continuous_const).abs.mul ((cR.pow 2).mul cR.sqrt)).mul
      hdata.cw).neg)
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
    have hw0 : 0 ≤ (Real.sqrt (C - metricScalarAt g y.1))⁻¹ :=
      inv_nonneg.mpr (Real.sqrt_nonneg _)
    have hpt := error_term_real (d := metricScalarAt g y.1 - levelMean g f c) hw0 (hb y)
    change -(|metricScalarAt g y.1 - levelMean g f c| *
        (metricScalarAt g y.1 ^ 2 * Real.sqrt (metricScalarAt g y.1)) *
        (Real.sqrt (C - metricScalarAt g y.1))⁻¹) * K ≤ _
    calc _ = -(|metricScalarAt g y.1 - levelMean g f c| *
          (K * (metricScalarAt g y.1 ^ 2 * Real.sqrt (metricScalarAt g y.1))) *
          (Real.sqrt (C - metricScalarAt g y.1))⁻¹) := by ring
      _ ≤ _ := hpt
  rw [integral_neg] at hmono
  -- the derivatives
  have hmd := steady_levelMean_hasDerivAt h hC hcrit hcp
  have hAd := steady_levelArea_hasDerivAt h hC hcrit hcp
  have hVd := steady_levelVariance_hasDerivAt_green h hC hcrit hcp
  have hP0 : 0 ≤ ∫ y : LevelSetSpace (paperPotential f) c,
      (Real.sqrt (C - metricScalarAt g y.1))⁻¹ ^ 3 *
        normGradSqFun G (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1) y
      ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
        (M := LevelSetSpace (paperPotential f) c) G) :=
    integral_nonneg (fun y => mul_nonneg (pow_nonneg (inv_nonneg.mpr (Real.sqrt_nonneg _)) 3)
      (hN0 y))
  have hN10 : 0 ≤ ∫ y : LevelSetSpace (paperPotential f) c,
      (Real.sqrt (C - metricScalarAt g y.1))⁻¹ *
        normGradSqFun G (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1) y
      ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
        (M := LevelSetSpace (paperPotential f) c) G) :=
    integral_nonneg (fun y => mul_nonneg (inv_nonneg.mpr (Real.sqrt_nonneg _)) (hN0 y))
  have hV0 : 0 ≤ levelVariance g f c := by
    rw [hV]
    exact integral_nonneg (fun y => mul_nonneg (sq_nonneg _) (Real.sqrt_nonneg _))
  have hder : deriv (levelMean g f) c * levelArea g f c =
      -(levelMean g f c * ∫ y : LevelSetSpace (paperPotential f) c,
          metricScalarAt g y.1 * (Real.sqrt (C - metricScalarAt g y.1))⁻¹
          ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
            (M := LevelSetSpace (paperPotential f) c) G)) +
        (∫ y : LevelSetSpace (paperPotential f) c,
          (g.inner y.1 (gradFun g (fun z : M => metricScalarAt g z) y.1)
              (gradFun g (paperPotential f) y.1) +
            laplacian (LeviCivita G) G
              (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1) y +
            metricScalarAt g y.1 ^ 2) *
          (Real.sqrt (C - metricScalarAt g y.1))⁻¹
          ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
            (M := LevelSetSpace (paperPotential f) c) G)) +
        (∫ y : LevelSetSpace (paperPotential f) c,
          (Real.sqrt (C - metricScalarAt g y.1))⁻¹ ^ 3 *
            normGradSqFun G (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1) y
          ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
            (M := LevelSetSpace (paperPotential f) c) G)) / 2 := by
    rw [hmd.deriv]
    field_simp
    ring
  have hV' := hVd.deriv
  have herr : -(2 * ∫ y : LevelSetSpace (paperPotential f) c,
        (metricScalarAt g y.1 - levelMean g f c) *
          (g.inner y.1 (gradFun g (fun z : M => metricScalarAt g z) y.1)
              (gradFun g (paperPotential f) y.1) +
            laplacian (LeviCivita G) G
              (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1) y +
            metricScalarAt g y.1 ^ 2) *
          (Real.sqrt (C - metricScalarAt g y.1))⁻¹
        ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
          (M := LevelSetSpace (paperPotential f) c) G)) ≤
      K * (1 / (c + 1 - paperPotential f p)) *
          (levelVariance g f c / (C - 2 * C / (c + 1 - paperPotential f p))) +
        K / (1 / (c + 1 - paperPotential f p)) * (2 * C / (c + 1 - paperPotential f p)) ^ 5 *
          (levelArea g f c / (C - 2 * C / (c + 1 - paperPotential f p))) := by
    linarith
  have hup := mean_ode_upper hCpos hu4 le_rfl le_rfl hmm.1 hmm.2 hApos' hK.le hsplit hWA
    hDb.1 hDb.2 hSb.2 hEb hWle hP0 hder
  have hlow := mean_ode_lower hCpos hu4 le_rfl le_rfl hmm.1 hmm.2 hApos' hK.le hsplit hWA
    hDb.1 hSb.1 hEb hWle hV0 hPle hN10 hG1 hV' hG2 herr hder
  have hAu := area_derivative_real hCpos hu4 (by positivity) le_rfl hApos'.le hSb.2 hWle
  rw [← hAd.deriv] at hAu
  exact ⟨hmm.1, hmm.2, hApos', hV0, hmd.differentiableAt.hasDerivAt,
    hAd.differentiableAt.hasDerivAt, hVd.differentiableAt.hasDerivAt, hAu, hup, hlow⟩

/-- `√u / u² = 1 / (u √u)` and `u / √u = √u` for `u > 0`. -/
theorem sqrt_scale_real {u : ℝ} (hu : 0 < u) :
    Real.sqrt u / u ^ 2 = 1 / (u * Real.sqrt u) ∧ u / Real.sqrt u = Real.sqrt u := by
  have hs := Real.sqrt_pos.mpr hu
  have hss := Real.mul_self_sqrt hu.le
  constructor
  · rw [div_eq_div_iff (by positivity) (by positivity)]
    calc Real.sqrt u * (u * Real.sqrt u) = u * (Real.sqrt u * Real.sqrt u) := by ring
      _ = 1 * u ^ 2 := by rw [hss]; ring
  · rw [div_eq_iff hs.ne']
    exact hss.symm

/-- Under Lemma 2.10, `|C / m - u| = O(√u)` on the high levels, `u = c + 1 - F(p)`. -/
theorem steady_levelMean_inverse_of_gap (h : SteadyNoncollapsed3 g f kappa) {C : ℝ}
    (hCpos : 0 < C)
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    (hgap : LevelGap g f C p hcrit) :
    ∃ a L : ℝ, 0 ≤ L ∧ paperPotential f p < a ∧ ∀ c : ℝ, a ≤ c →
      |C / levelMean g f c - (c + 1 - paperPotential f p)| ≤
        L * Real.sqrt (c + 1 - paperPotential f p) := by
  obtain ⟨a₁, K, ha₁, hK, hlev⟩ := steady_level_mean_ode h hCpos hC hcrit
  obtain ⟨aV, KV, hVdec⟩ := steady_levelVariance_decay_of_gap h hCpos hC hcrit hgap
    (δ := 1 / 2) (by norm_num) (by norm_num)
  set s : ℝ := 1 - paperPotential f p with hs
  set c₀ : ℝ := max a₁ aV with hc₀
  have hc₀a : a₁ ≤ c₀ := le_max_left _ _
  have hc₀V : aV ≤ c₀ := le_max_right _ _
  -- the area is bounded below
  set A₀ : ℝ := levelArea g f (c₀ + 1) with hA₀
  have hA₀pos : 0 < A₀ := (hlev (c₀ + 1) (by linarith)).2.2.1
  have hmonoA := steady_levelArea_monotoneOn h hC hcrit
  have hAlow : ∀ c, c₀ + 1 ≤ c → A₀ ≤ levelArea g f c := fun c hc =>
    hmonoA (show paperPotential f p < c₀ + 1 by linarith)
      (show paperPotential f p < c by linarith) hc
  set KV' : ℝ := max KV 0 with hKV'
  have hKV'0 : 0 ≤ KV' := le_max_right _ _
  set K₃ : ℝ := KV' / A₀ with hK₃
  have hK₃0 : 0 ≤ K₃ := div_nonneg hKV'0 hA₀pos.le
  set a : ℝ := c₀ + 1 with ha
  have has : 0 ≤ a + s := by rw [ha, hs]; linarith
  -- the scale facts on `(a, ∞)`
  have hu1 : ∀ c, a < c → 1 ≤ c + s := fun c hc => by rw [hs]; rw [ha] at hc; linarith
  have hVA : ∀ c, a < c →
      (c + s) * levelVariance g f c / levelArea g f c ≤ K₃ / Real.sqrt (c + s) := by
    intro c hc
    have hc' : a₁ < c := by rw [ha] at hc; linarith
    obtain ⟨_, _, hApos, hV0, -⟩ := hlev c hc'
    have hu0 : 0 < c + s := by linarith [hu1 c hc]
    have hVc := hVdec c (by rw [ha] at hc; linarith)
    have hus : c + 1 - paperPotential f p = c + s := by rw [hs]; ring
    rw [hus] at hVc
    have hpow : (c + s) ^ (-2 + 1 / 2 : ℝ) = Real.sqrt (c + s) / (c + s) ^ 2 := by
      rw [Real.rpow_add hu0, Real.sqrt_eq_rpow, Real.rpow_neg hu0.le]
      norm_num
      ring
    rw [hpow] at hVc
    have hVc' : levelVariance g f c ≤ KV' * (Real.sqrt (c + s) / (c + s) ^ 2) :=
      hVc.trans (mul_le_mul_of_nonneg_right (le_max_left _ _) (by positivity))
    have hAc := hAlow c (by rw [ha] at hc; linarith)
    obtain ⟨e1, e2⟩ := sqrt_scale_real hu0
    calc (c + s) * levelVariance g f c / levelArea g f c
        ≤ (c + s) * levelVariance g f c / A₀ :=
          div_le_div_of_nonneg_left (mul_nonneg hu0.le hV0) hA₀pos hAc
      _ ≤ (c + s) * (KV' * (Real.sqrt (c + s) / (c + s) ^ 2)) / A₀ := by
          apply div_le_div_of_nonneg_right _ hA₀pos.le
          exact mul_le_mul_of_nonneg_left hVc' hu0.le
      _ = K₃ * ((c + s) * (Real.sqrt (c + s) / (c + s) ^ 2)) := by rw [hK₃]; ring
      _ = K₃ / Real.sqrt (c + s) := by
          rw [e1]
          have hs0 := Real.sqrt_pos.mpr hu0
          field_simp
  -- the upper bound of the derivative of `C / m`
  set Kup : ℝ := 4 + 8 * K₃ / C ^ 2 + 32 * K * Real.sqrt (2 * C) with hKup
  have hKup0 : 0 ≤ Kup := by positivity
  have hup : ∀ c, a < c → -(C * deriv (levelMean g f) c / levelMean g f c ^ 2) ≤
      1 + Kup / Real.sqrt (c + s) := by
    intro c hc
    have hc' : a₁ < c := by rw [ha] at hc; linarith
    obtain ⟨_, _, _, _, _, _, _, _, hU, -⟩ := hlev c hc'
    have hus : c + 1 - paperPotential f p = c + s := by rw [hs]; ring
    rw [hus] at hU
    have hu0 : 0 < c + s := by linarith [hu1 c hc]
    have hs0 := Real.sqrt_pos.mpr hu0
    have hsq1 : 1 ≤ Real.sqrt (c + s) := Real.one_le_sqrt.mpr (hu1 c hc)
    have hsu : Real.sqrt (c + s) ≤ c + s := by
      have := Real.mul_self_sqrt hu0.le
      nlinarith
    have t1 : 4 / (c + s) ≤ 4 / Real.sqrt (c + s) :=
      div_le_div_of_nonneg_left (by norm_num) hs0 hsu
    have t2 : 8 * ((c + s) * levelVariance g f c / levelArea g f c) / C ^ 2 ≤
        8 * (K₃ / Real.sqrt (c + s)) / C ^ 2 := by
      apply div_le_div_of_nonneg_right _ (by positivity)
      exact mul_le_mul_of_nonneg_left (hVA c hc) (by norm_num)
    have t3 : Real.sqrt (2 * C / (c + s)) = Real.sqrt (2 * C) / Real.sqrt (c + s) :=
      Real.sqrt_div (by positivity) _
    have e : 1 + Kup / Real.sqrt (c + s) = 1 + 4 / Real.sqrt (c + s) +
        8 * (K₃ / Real.sqrt (c + s)) / C ^ 2 +
        32 * K * (Real.sqrt (2 * C) / Real.sqrt (c + s)) := by
      rw [hKup]
      field_simp
      ring
    rw [e, ← t3]
    linarith
  -- the lower bound of the derivative of `C / m`
  set K₅ : ℝ := 4 / C ^ 2 with hK₅
  have hK₅0 : 0 ≤ K₅ := by positivity
  set K₄ : ℝ := 32 * K * Real.sqrt (2 * C) +
    4 / C ^ 2 * ((24 + 2 * K / C) * K₃ + 64 * K * C ^ 4) with hK₄
  have hK₄0 : 0 ≤ K₄ := by positivity
  have hlow : ∀ c, a < c →
      1 - K₄ / Real.sqrt (c + s) -
          K₅ * ((c + s) * (c + s) * deriv (levelVariance g f) c / levelArea g f c) ≤
        -(C * deriv (levelMean g f) c / levelMean g f c ^ 2) := by
    intro c hc
    have hc' : a₁ < c := by rw [ha] at hc; linarith
    obtain ⟨_, _, _, _, _, _, _, _, _, hL⟩ := hlev c hc'
    have hus : c + 1 - paperPotential f p = c + s := by rw [hs]; ring
    rw [hus] at hL
    have hu0 : 0 < c + s := by linarith [hu1 c hc]
    have hs0 := Real.sqrt_pos.mpr hu0
    have hsq1 : 1 ≤ Real.sqrt (c + s) := Real.one_le_sqrt.mpr (hu1 c hc)
    have hsu : Real.sqrt (c + s) ≤ (c + s) ^ 2 := by
      have := Real.mul_self_sqrt hu0.le
      nlinarith [hu1 c hc]
    have t1 : 64 * K * C ^ 4 / (c + s) ^ 2 ≤ 64 * K * C ^ 4 / Real.sqrt (c + s) :=
      div_le_div_of_nonneg_left (by positivity) hs0 hsu
    have t2 : (24 + 2 * K / C) * ((c + s) * levelVariance g f c / levelArea g f c) ≤
        (24 + 2 * K / C) * (K₃ / Real.sqrt (c + s)) :=
      mul_le_mul_of_nonneg_left (hVA c hc) (by positivity)
    have t3 : Real.sqrt (2 * C / (c + s)) = Real.sqrt (2 * C) / Real.sqrt (c + s) :=
      Real.sqrt_div (by positivity) _
    have t4 : 4 / C ^ 2 * ((24 + 2 * K / C) * ((c + s) * levelVariance g f c /
          levelArea g f c) + 64 * K * C ^ 4 / (c + s) ^ 2) ≤
        4 / C ^ 2 * ((24 + 2 * K / C) * (K₃ / Real.sqrt (c + s)) +
          64 * K * C ^ 4 / Real.sqrt (c + s)) :=
      mul_le_mul_of_nonneg_left (by linarith) (by positivity)
    have e : K₄ / Real.sqrt (c + s) = 32 * K * (Real.sqrt (2 * C) / Real.sqrt (c + s)) +
        4 / C ^ 2 * ((24 + 2 * K / C) * (K₃ / Real.sqrt (c + s)) +
          64 * K * C ^ 4 / Real.sqrt (c + s)) := by
      rw [hK₄]
      field_simp
    rw [e, hK₅, ← t3]
    linarith
  -- the integration
  have hm : ∀ c, a < c → 0 < levelMean g f c := fun c hc => by
    have hc' : a₁ < c := by rw [ha] at hc; linarith
    obtain ⟨h1, -⟩ := hlev c hc'
    have hu0 : 0 < c + 1 - paperPotential f p := by linarith
    exact lt_of_lt_of_le (by positivity) h1
  have hA : ∀ c, a < c → 0 < levelArea g f c := fun c hc =>
    (hlev c (by rw [ha] at hc; linarith)).2.2.1
  have hmd : ∀ c, a < c → HasDerivAt (levelMean g f) (deriv (levelMean g f) c) c :=
    fun c hc => (hlev c (by rw [ha] at hc; linarith)).2.2.2.2.1
  have hAd : ∀ c, a < c → HasDerivAt (levelArea g f) (deriv (levelArea g f) c) c :=
    fun c hc => (hlev c (by rw [ha] at hc; linarith)).2.2.2.2.2.1
  have hVd : ∀ c, a < c → HasDerivAt (levelVariance g f) (deriv (levelVariance g f) c) c :=
    fun c hc => (hlev c (by rw [ha] at hc; linarith)).2.2.2.2.2.2.1
  have hV0 : ∀ c, a < c → 0 ≤ levelVariance g f c :=
    fun c hc => (hlev c (by rw [ha] at hc; linarith)).2.2.2.1
  have hA' : ∀ c, a < c → (c + s) * deriv (levelArea g f) c ≤ 4 * levelArea g f c := by
    intro c hc
    have h1 := (hlev c (by rw [ha] at hc; linarith)).2.2.2.2.2.2.2.1
    have hus : c + 1 - paperPotential f p = c + s := by rw [hs]; ring
    rwa [hus] at h1
  have hU := inverse_upper_of_deriv has hm hmd hup
  have hL := inverse_lower_of_deriv has (by norm_num) hK₅0 hm hA hmd hAd hVd hV0 hA' hVA hlow
  set c₁ : ℝ := a + 1 with hc₁
  set K₆ : ℝ := K₄ + K₅ * 4 * K₃ with hK₆
  have hK₆0 : 0 ≤ K₆ := by positivity
  set X₁ : ℝ := C / levelMean g f c₁ - c₁ - 2 * Kup * Real.sqrt (c₁ + s) - s with hX₁
  set X₂ : ℝ := C / levelMean g f c₁ - c₁ +
    K₅ * ((c₁ + s) * (c₁ + s) * levelVariance g f c₁ / levelArea g f c₁) +
    2 * K₆ * Real.sqrt (c₁ + s) - s with hX₂
  refine ⟨c₁, |X₁| + |X₂| + 2 * Kup + K₅ * K₃ + 2 * K₆, by positivity, ?_, fun c hc => ?_⟩
  · rw [hc₁, ha]
    linarith
  have hac₁ : a < c₁ := by rw [hc₁]; linarith
  have hac : a < c := lt_of_lt_of_le hac₁ hc
  have hus : c + 1 - paperPotential f p = c + s := by rw [hs]; ring
  rw [hus]
  have hu0 : 0 < c + s := by linarith [hu1 c hac]
  have hsq1 : 1 ≤ Real.sqrt (c + s) := Real.one_le_sqrt.mpr (hu1 c hac)
  have hup' := hU c₁ c hac₁ hc
  have hlow' := hL c₁ c hac₁ hc
  -- `u² V / A ≤ K₃ √u`
  have hΘ : (c + s) * (c + s) * levelVariance g f c / levelArea g f c ≤
      K₃ * Real.sqrt (c + s) := by
    obtain ⟨_, e2⟩ := sqrt_scale_real hu0
    calc (c + s) * (c + s) * levelVariance g f c / levelArea g f c =
        (c + s) * ((c + s) * levelVariance g f c / levelArea g f c) := by ring
      _ ≤ (c + s) * (K₃ / Real.sqrt (c + s)) := mul_le_mul_of_nonneg_left (hVA c hac) hu0.le
      _ = K₃ * ((c + s) / Real.sqrt (c + s)) := by ring
      _ = K₃ * Real.sqrt (c + s) := by rw [e2]
  have hX₁le : X₁ ≤ |X₁| * Real.sqrt (c + s) := by
    have := le_abs_self X₁
    nlinarith [abs_nonneg X₁]
  have hX₂le : -X₂ ≤ |X₂| * Real.sqrt (c + s) := by
    have := neg_le_abs X₂
    nlinarith [abs_nonneg X₂]
  have hK₅Θ : K₅ * ((c + s) * (c + s) * levelVariance g f c / levelArea g f c) ≤
      K₅ * K₃ * Real.sqrt (c + s) := by
    have := mul_le_mul_of_nonneg_left hΘ hK₅0
    linarith

  have hsq0 : 0 ≤ Real.sqrt (c + s) := Real.sqrt_nonneg _
  have e : (|X₁| + |X₂| + 2 * Kup + K₅ * K₃ + 2 * K₆) * Real.sqrt (c + s) =
      |X₁| * Real.sqrt (c + s) + |X₂| * Real.sqrt (c + s) + 2 * Kup * Real.sqrt (c + s) +
        K₅ * K₃ * Real.sqrt (c + s) + 2 * K₆ * Real.sqrt (c + s) := by ring
  have n1 : 0 ≤ |X₁| * Real.sqrt (c + s) := mul_nonneg (abs_nonneg _) hsq0
  have n2 : 0 ≤ |X₂| * Real.sqrt (c + s) := mul_nonneg (abs_nonneg _) hsq0
  have n3 : 0 ≤ 2 * Kup * Real.sqrt (c + s) := mul_nonneg (by linarith) hsq0
  have n4 : 0 ≤ K₅ * K₃ * Real.sqrt (c + s) := mul_nonneg (mul_nonneg hK₅0 hK₃0) hsq0
  have n5 : 0 ≤ 2 * K₆ * Real.sqrt (c + s) := mul_nonneg (by linarith) hsq0
  rw [abs_le, e]
  constructor
  · linarith
  · linarith

/-- Under Lemma 2.10, `|m - C / u| = O(u^(-3/2))` on the high levels: the weighted mean of
the scalar curvature on the level `{F = c}` is `C / u + O(u^(-3/2))`, `u = c + 1 - F(p)`. -/
theorem steady_levelMean_of_gap (h : SteadyNoncollapsed3 g f kappa) {C : ℝ}
    (hCpos : 0 < C)
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    (hgap : LevelGap g f C p hcrit) :
    ∃ a L : ℝ, ∀ c : ℝ, a ≤ c →
      |levelMean g f c - C / (c + 1 - paperPotential f p)| ≤
        L / ((c + 1 - paperPotential f p) * Real.sqrt (c + 1 - paperPotential f p)) := by
  obtain ⟨a, L, hL0, _hap, hinv⟩ := steady_levelMean_inverse_of_gap h hCpos hC hcrit hgap
  obtain ⟨a₁, _K, ha₁, _hK, hlev⟩ := steady_level_mean_ode h hCpos hC hcrit
  refine ⟨max a (a₁ + 1), 2 * C * L, fun c hc => ?_⟩
  have hca : a ≤ c := (le_max_left _ _).trans hc
  have hca₁ : a₁ < c := by linarith [(le_max_right a (a₁ + 1)).trans hc]
  obtain ⟨hm1, hm2, -⟩ := hlev c hca₁
  have hu0 : 0 < c + 1 - paperPotential f p := by linarith
  have hm0 : 0 < levelMean g f c := lt_of_lt_of_le (by positivity) hm1
  have h1 := mean_close_of_inverse_close hm0 hu0 (hinv c hca)
  obtain ⟨e1, -⟩ := sqrt_scale_real hu0
  refine h1.trans ?_
  calc levelMean g f c * (L * Real.sqrt (c + 1 - paperPotential f p)) /
        (c + 1 - paperPotential f p)
      ≤ 2 * C / (c + 1 - paperPotential f p) * (L * Real.sqrt (c + 1 - paperPotential f p)) /
          (c + 1 - paperPotential f p) := by
        apply div_le_div_of_nonneg_right _ hu0.le
        exact mul_le_mul_of_nonneg_right hm2 (by positivity)
    _ = 2 * C * L * (Real.sqrt (c + 1 - paperPotential f p) /
          (c + 1 - paperPotential f p) ^ 2) := by
        field_simp
    _ = 2 * C * L / ((c + 1 - paperPotential f p) * Real.sqrt (c + 1 - paperPotential f p)) := by
        rw [e1]
        ring

end BryantVerification.Roundness
