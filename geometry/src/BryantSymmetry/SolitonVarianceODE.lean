import BryantSymmetry.SolitonVarianceBound
import BryantSymmetry.SolitonVarianceDecay
import BryantSymmetry.LevelVarianceBounds
import BryantSymmetry.VarianceODEReal
import BryantSymmetry.TailBound

/-!
Proposition 2.11 of Brendle, arXiv 1202.1264, from Lemma 2.10 taken as a hypothesis.

`LevelGap` is Lemma 2.10 in the weighted form of Parts 48-49: for every `δ₀ > 0`, on the
high levels `∫ w |∇^Σ R|² ≥ (2 - δ₀) V / u - K₁ u⁻⁴ A`, with `w = 1 / √(C - R)` and
`u = c + 1 - F(p)`. (The paper states `∫ |∇^Σ R|² ≥ (2/r) ∫ (R - μ)² - O(r⁻⁴)`; with the
normalization `C = 1` and the weights it gives the form above, with the error term weakened
from `O(u⁻⁴)` to `O(u⁻⁴ A)`.) Under this hypothesis the lower bound of Part 49, the bounds of
`LevelVarianceBounds` and `R u → C` give `V' ≥ -K u⁻⁴ A` on the high levels; with the
growth of the area (Part 50) and the tail bound this gives `V(c) ≤ K u^(-2 + δ)`.
-/

noncomputable section
open DifferentialGeometry.Topology.Morse.Polymorphic (levelSetMetric)
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold Topology ContDiff
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000
namespace BryantVerification.Roundness
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Topology.Morse DifferentialGeometry.Integral.DivergenceTheorem
open BryantVerification.UpstreamAdapter BryantVerification.LevelGeometry
open BryantVerification.Symmetry BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

/-- The coefficient of the area in the lower bound. -/
theorem error_coefficient_bound {C u K : ℝ} (hC : 0 < C) (hu : 3200 ≤ u) (hK : 0 < K) :
    K / (C / (100 * K * u)) * (101 * C / (100 * u)) ^ 5 / (C - 101 * C / (100 * u)) ≤
      400 * K ^ 2 * C ^ 3 * u ^ (-4 : ℝ) := by
  have hu0 : 0 < u := by linarith
  have e0 : u ^ (-4 : ℝ) = 1 / u ^ 4 := by
    rw [Real.rpow_neg hu0.le]
    norm_num
  rw [e0]
  have hhi : 101 * C / (100 * u) ≤ C / 2 := by
    rw [div_le_div_iff₀ (by positivity) (by norm_num)]
    nlinarith
  have hd : C / 2 ≤ C - 101 * C / (100 * u) := by linarith
  have hdpos : 0 < C - 101 * C / (100 * u) := by linarith
  have e1 : K / (C / (100 * K * u)) = 100 * K ^ 2 * u / C := by
    field_simp
  have hX : (101 * C / (100 * u)) ^ 5 ≤ 2 * (C / u) ^ 5 := by
    have e : 101 * C / (100 * u) = 101 / 100 * (C / u) := by ring
    rw [e, mul_pow]
    exact mul_le_mul_of_nonneg_right (by norm_num) (pow_nonneg (div_pos hC hu0).le 5)
  rw [e1]
  have hinv : 1 / (C - 101 * C / (100 * u)) ≤ 2 / C := by
    rw [div_le_div_iff₀ hdpos hC]
    linarith
  have hA : 0 ≤ 100 * K ^ 2 * u / C := by positivity
  calc 100 * K ^ 2 * u / C * (101 * C / (100 * u)) ^ 5 / (C - 101 * C / (100 * u))
      = 100 * K ^ 2 * u / C * (101 * C / (100 * u)) ^ 5 * (1 / (C - 101 * C / (100 * u))) := by
        ring
    _ ≤ 100 * K ^ 2 * u / C * (2 * (C / u) ^ 5) * (2 / C) := by
        apply mul_le_mul (mul_le_mul_of_nonneg_left hX hA) hinv (by positivity)
        exact mul_nonneg hA (by positivity)
    _ = 400 * K ^ 2 * C ^ 3 * (1 / u ^ 4) := by
        field_simp
        ring

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]

private local instance : MeasurableSpace M := borel M
private local instance : BorelSpace M := ⟨rfl⟩
private local instance (F : M → ℝ) (a : ℝ) : MeasurableSpace (LevelSetSpace F a) :=
  borel (LevelSetSpace F a)
private local instance (F : M → ℝ) (a : ℝ) : BorelSpace (LevelSetSpace F a) := ⟨rfl⟩

/-- Lemma 2.10 of the paper in the weighted form, as a hypothesis on the soliton. -/
def LevelGap (G : SmoothRiemannianMetric (model 3) M) (φ : C^∞⟮model 3, M; ℝ⟯) (C : ℝ)
    (p : M)
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential φ : M → ℝ) q = 0 → q = p) :
    Prop :=
  ∀ δ₀ : ℝ, 0 < δ₀ → ∃ a₀ K₁ : ℝ, 0 ≤ K₁ ∧ ∀ c : ℝ, ∀ hc : paperPotential φ p < c, a₀ ≤ c →
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential φ) c
      (paperPotential φ).contMDiff (level_regular_of_unique_critical hcrit hc)
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential φ) c
      (paperPotential φ).contMDiff (level_regular_of_unique_critical hcrit hc)
    letI : SigmaCompactSpace (LevelSetSpace (paperPotential φ) c) :=
      (isClosed_eq (paperPotential φ).contMDiff.continuous continuous_const).sigmaCompactSpace
    (2 - δ₀) / (c + 1 - paperPotential φ p) * levelVariance G φ c -
        K₁ * (c + 1 - paperPotential φ p) ^ (-4 : ℝ) * levelArea G φ c ≤
      ∫ y : LevelSetSpace (paperPotential φ) c,
        (Real.sqrt (C - metricScalarAt G y.1))⁻¹ *
          normGradSqFun (levelSetMetric (model 3) G (paperPotential φ) c
            (paperPotential φ).contMDiff (level_regular_of_unique_critical hcrit hc))
            (fun z : LevelSetSpace (paperPotential φ) c => metricScalarAt G z.1) y
        ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
          (M := LevelSetSpace (paperPotential φ) c)
          (levelSetMetric (model 3) G (paperPotential φ) c
            (paperPotential φ).contMDiff (level_regular_of_unique_critical hcrit hc)))

variable {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

/-- Under Lemma 2.10, `V' ≥ -K u⁻⁴ A` on the high levels. -/
theorem steady_levelVariance_deriv_of_gap (h : SteadyNoncollapsed3 g f kappa) {C : ℝ}
    (hCpos : 0 < C)
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    (hgap : LevelGap g f C p hcrit) :
    ∃ a K₂ : ℝ, paperPotential f p < a ∧ 0 ≤ K₂ ∧ ∀ c : ℝ, a < c →
      ∃ D : ℝ, HasDerivAt (levelVariance g f) D c ∧
        -(K₂ * (c + 1 - paperPotential f p) ^ (-4 : ℝ) * levelArea g f c) ≤ D := by
  obtain ⟨K₉, hK₉, a₉, hlow⟩ := steady_levelVariance_deriv_lower h
  obtain ⟨a₀, K₁, hK₁, hg⟩ := hgap (1 / 10) (by norm_num)
  obtain ⟨A₁, hA₁⟩ := steady_scalar_mul_potential_uniform_at_critical h hCpos hC hcrit
    (ε := C / 100) (by positivity)
  set a : ℝ := max (max a₉ a₀) (max (A₁ + paperPotential f p) (3200 + paperPotential f p))
    with ha
  have h32 : 3200 + paperPotential f p ≤ a := (le_max_right _ _).trans (le_max_right _ _)
  refine ⟨a, 2 * K₁ + 400 * K₉ ^ 2 * C ^ 3, by linarith, by positivity, fun c hc => ?_⟩
  have hca9 : a₉ ≤ c := ((le_max_left _ _).trans (le_max_left _ _)).trans hc.le
  have hca0 : a₀ ≤ c := ((le_max_right _ _).trans (le_max_left _ _)).trans hc.le
  have hcA : A₁ + paperPotential f p ≤ c :=
    ((le_max_left _ _).trans (le_max_right _ _)).trans hc.le
  have hcp : paperPotential f p < c := by linarith
  have hu32 : 3200 ≤ c + 1 - paperPotential f p := by linarith
  have hu0 : 0 < c + 1 - paperPotential f p := by linarith
  obtain ⟨D, hD, hDlow⟩ := hlow hC hcrit hcp hca9
  refine ⟨D, hD, ?_⟩
  have hreg : ∀ x : M, paperPotential f x = c →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x :=
    level_regular_of_unique_critical hcrit hcp
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) c
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) c
    (paperPotential f).contMDiff hreg
  let : SigmaCompactSpace (LevelSetSpace (paperPotential f) c) :=
    (isClosed_eq (paperPotential f).contMDiff.continuous continuous_const).sigmaCompactSpace
  have hgc := hg c hcp hca0
  have hK := steady_potential_sublevel_compact h c
  have hKl : IsCompact {x : M | paperPotential f x = c} :=
    hK.of_isClosed_subset (isClosed_eq (paperPotential f).contMDiff.continuous continuous_const)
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
    rw [levelFlux_eq_level_integral (model 3) g (paperPotential f) c hreg hK u hu']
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
      99 * C / (100 * (c + 1 - paperPotential f p)) ≤ metricScalarAt g y.1 ∧
        metricScalarAt g y.1 ≤ 101 * C / (100 * (c + 1 - paperPotential f p)) := by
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
  have hApos : 0 < ∫ y : LevelSetSpace (paperPotential f) c,
      Real.sqrt (C - metricScalarAt g y.1)
      ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
        (M := LevelSetSpace (paperPotential f) c)
        (levelSetMetric (model 3) g (paperPotential f) c
          (paperPotential f).contMDiff hreg)) := by
    rw [← hA]
    exact steady_levelArea_pos h hcp
  have hhiC : 101 * C / (100 * (c + 1 - paperPotential f p)) < C := by
    rw [div_lt_iff₀ (by positivity)]
    nlinarith
  have hdata : VarianceData (Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
      (M := LevelSetSpace (paperPotential f) c)
      (levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg))
      (fun y : LevelSetSpace (paperPotential f) c => metricScalarAt g y.1) C
      (99 * C / (100 * (c + 1 - paperPotential f p)))
      (101 * C / (100 * (c + 1 - paperPotential f p))) :=
    { cont := hRS.continuous
      lo_nonneg := by positivity
      lo_le_hi := by
        rw [div_le_div_iff_of_pos_right (by positivity)]
        linarith
      hi_lt := hhiC
      lower := fun y => (hRy y).1
      upper := fun y => (hRy y).2
      area_pos := hApos }
  have cN : Continuous (normGradSqFun
      (levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg)
      (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1)) :=
    normGradSqFun_continuous _ hRS
  have hG1 := gradient_term_lower hdata cN (fun y => normGradSqFun_nonneg _ _ y)
  have hG2 := curvature_term_lower hdata
  have hE := error_term_upper hdata (K := K₉)
    (η := C / (100 * K₉ * (c + 1 - paperPotential f p))) hK₉.le (by positivity)
  have hmm := hdata.mean_mem
  beta_reduce at hG1 hG2 hE hmm
  rw [← hmean] at hG1 hG2 hE hmm
  rw [← hV] at hG2
  rw [← hV, ← hA] at hE
  -- the factor of the gradient term
  have hσ0 : 0 ≤ (101 * C / (100 * (c + 1 - paperPotential f p)) -
      99 * C / (100 * (c + 1 - paperPotential f p))) /
      (C - 101 * C / (100 * (c + 1 - paperPotential f p))) := by
    apply div_nonneg _ (by linarith)
    rw [sub_nonneg, div_le_div_iff_of_pos_right (by positivity)]
    linarith
  have hσ2 : (101 * C / (100 * (c + 1 - paperPotential f p)) -
      99 * C / (100 * (c + 1 - paperPotential f p))) /
      (C - 101 * C / (100 * (c + 1 - paperPotential f p))) ≤ 2 := by
    have hQ := variance_coefficient_nonneg hCpos hu32 hK₉ (le_trans hdata.lo_nonneg hmm.1) hmm.2
    have hd : 0 < C - 101 * C / (100 * (c + 1 - paperPotential f p)) := by linarith
    rw [div_le_iff₀ hd]
    have h1 : 101 * C / (100 * (c + 1 - paperPotential f p)) ≤ C / 3 := by
      rw [div_le_div_iff₀ (by positivity) (by norm_num)]
      nlinarith
    have h2 : 0 ≤ 99 * C / (100 * (c + 1 - paperPotential f p)) := by positivity
    linarith
  have hQ := variance_coefficient_nonneg hCpos hu32 hK₉ (le_trans hdata.lo_nonneg hmm.1) hmm.2
  have hV0 : 0 ≤ levelVariance g f c := by
    rw [hV]
    exact integral_nonneg (fun y => mul_nonneg (sq_nonneg _) (Real.sqrt_nonneg _))
  have hA0 : 0 ≤ levelArea g f c := (steady_levelArea_pos h hcp).le
  have hP : 0 ≤ K₁ * (c + 1 - paperPotential f p) ^ (-4 : ℝ) :=
    mul_nonneg hK₁ (Real.rpow_nonneg hu0.le _)
  have hE' := le_of_le_of_eq hE (show _ =
      (K₉ * (C / (100 * K₉ * (c + 1 - paperPotential f p))) /
          (C - 101 * C / (100 * (c + 1 - paperPotential f p)))) * levelVariance g f c +
        (K₉ / (C / (100 * K₉ * (c + 1 - paperPotential f p))) *
            (101 * C / (100 * (c + 1 - paperPotential f p))) ^ 5 /
            (C - 101 * C / (100 * (c + 1 - paperPotential f p)))) * levelArea g f c by ring)
  have hcomb := variance_ode_combination hDlow hG1 (by linarith) (by linarith) hgc hG2
    hE' hQ hV0 hA0 hP
  have hT := error_coefficient_bound hCpos hu32 hK₉
  have hle : (2 * (K₁ * (c + 1 - paperPotential f p) ^ (-4 : ℝ)) +
      K₉ / (C / (100 * K₉ * (c + 1 - paperPotential f p))) *
        (101 * C / (100 * (c + 1 - paperPotential f p))) ^ 5 /
        (C - 101 * C / (100 * (c + 1 - paperPotential f p)))) * levelArea g f c ≤
      (2 * K₁ + 400 * K₉ ^ 2 * C ^ 3) * (c + 1 - paperPotential f p) ^ (-4 : ℝ) *
        levelArea g f c := by
    apply mul_le_mul_of_nonneg_right _ hA0
    linarith
  linarith

/-- Proposition 2.11 of the paper from Lemma 2.10: under `LevelGap`, for every `δ ∈ (0, 1)`
the weighted variance of the scalar curvature on the levels is `O(u^(-2 + δ))`. -/
theorem steady_levelVariance_decay_of_gap (h : SteadyNoncollapsed3 g f kappa) {C : ℝ}
    (hCpos : 0 < C)
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    (hgap : LevelGap g f C p hcrit) {δ : ℝ} (hδ : 0 < δ) (hδ1 : δ < 1) :
    ∃ a K : ℝ, ∀ c : ℝ, a ≤ c →
      levelVariance g f c ≤ K * (c + 1 - paperPotential f p) ^ (-2 + δ) := by
  obtain ⟨aD, K₂, haD, hK₂, hderiv⟩ := steady_levelVariance_deriv_of_gap h hCpos hC hcrit hgap
  obtain ⟨aA, KA, haA, hKA, hgrowth⟩ := steady_levelArea_growth h hCpos hC hcrit hδ
  have hlim := steady_levelVariance_tendsto_zero h hCpos hC hcrit
  set s : ℝ := paperPotential f p - 1 with hs
  set b : ℝ := max aD aA - s with hb
  have hb0 : 0 ≤ b := by
    have := le_max_left aD aA
    rw [hb, hs]
    linarith
  set W : ℝ → ℝ := fun t => levelVariance g f (t + s) with hW
  have hWd : ∀ t, b < t → ∃ D, HasDerivAt W D t ∧ -((K₂ * KA) * t ^ (-(3 - δ))) ≤ D := by
    intro t ht
    have hc : aD < t + s := by
      have := le_max_left aD aA
      rw [hb] at ht
      linarith
    have hcA : aA ≤ t + s := by
      have := le_max_right aD aA
      rw [hb] at ht
      linarith
    obtain ⟨D, hD, hDl⟩ := hderiv (t + s) hc
    refine ⟨D, HasDerivAt.comp_add_const t s hD, ?_⟩
    have hu : t + s + 1 - paperPotential f p = t := by rw [hs]; ring
    rw [hu] at hDl
    have hA := hgrowth (t + s) hcA
    rw [hu] at hA
    have ht0 : 0 < t := lt_of_le_of_lt hb0 ht
    have hpow : t ^ (-4 : ℝ) * t ^ (1 + δ) = t ^ (-(3 - δ)) := by
      rw [← Real.rpow_add ht0]
      ring_nf
    have hle : K₂ * t ^ (-4 : ℝ) * levelArea g f (t + s) ≤ K₂ * KA * t ^ (-(3 - δ)) := by
      calc K₂ * t ^ (-4 : ℝ) * levelArea g f (t + s)
          ≤ K₂ * t ^ (-4 : ℝ) * (KA * t ^ (1 + δ)) :=
            mul_le_mul_of_nonneg_left hA (mul_nonneg hK₂ (Real.rpow_nonneg ht0.le _))
        _ = K₂ * KA * (t ^ (-4 : ℝ) * t ^ (1 + δ)) := by ring
        _ = K₂ * KA * t ^ (-(3 - δ)) := by rw [hpow]
    linarith
  have hWlim : Tendsto W atTop (𝓝 0) :=
    hlim.comp (tendsto_atTop_add_const_right _ s tendsto_id)
  have htail := tail_bound_of_deriv_lower (q := 3 - δ) (by linarith) hb0 hWd hWlim
  refine ⟨max aD aA + 1, K₂ * KA / (3 - δ - 1), fun c hc => ?_⟩
  have ht : b < c - s := by
    rw [hb]
    linarith
  have hfin := htail (c - s) ht
  have e1 : W (c - s) = levelVariance g f c := by
    simp only [hW, sub_add_cancel]
  have e2 : c - s = c + 1 - paperPotential f p := by rw [hs]; ring
  have e3 : (1 - (3 - δ)) = -2 + δ := by ring
  rw [e1, e2, e3] at hfin
  exact hfin

end BryantVerification.Roundness
