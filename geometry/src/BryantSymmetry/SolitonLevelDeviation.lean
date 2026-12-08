import BryantSymmetry.SolitonLevelMean

/-!
The integral over a level of the squared deviation of `R` from `C / u`, with the weight
`1 / |∇F|`, under Lemma 2.10 (`LevelGap`).

On a high level `(R - C / u)² ≤ 2 (R - m)² + 2 (m - C / u)²`. With `w = 1 / √(C - R)` and
`R ≤ 2 C / u`: `∫ (R - m)² w ≤ V / (C - hi)`, `∫ w ≤ A / (C - hi)` (Part 51), and under
`LevelGap` `V = O(u^(-2 + δ))` (Part 51), `|m - C / u| = O(u^(-3/2))` (Part 52) and
`A = O(u^(1 + δ))` (Part 50). So `∫_{F = c} (R - C / u)² / |∇F| = O(u^(-2 + δ))`. This is the
derivative in the level of the integral of `(R - C / u)²` over the sublevels (Part 47), the
form in which the bound is used for the pointwise estimate.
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

/-- `(R - a)² ≤ 2 (R - m)² + 2 (m - a)²`. -/
theorem deviation_split_real (R m a : ℝ) : (R - a) ^ 2 ≤ 2 * (R - m) ^ 2 + 2 * (m - a) ^ 2 := by
  nlinarith [sq_nonneg (R - 2 * m + a)]

/-- `u^(1 + δ) / u³ = u^(-2 + δ)`. -/
theorem rpow_shift_real {u δ : ℝ} (hu : 0 < u) : u ^ (1 + δ) / u ^ 3 = u ^ (-2 + δ) := by
  rw [show (u ^ 3 : ℝ) = u ^ (3 : ℝ) by norm_cast, ← Real.rpow_sub hu]
  ring_nf

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]

private local instance : MeasurableSpace M := borel M
private local instance : BorelSpace M := ⟨rfl⟩
private local instance (F : M → ℝ) (a : ℝ) : MeasurableSpace (LevelSetSpace F a) :=
  borel (LevelSetSpace F a)
private local instance (F : M → ℝ) (a : ℝ) : BorelSpace (LevelSetSpace F a) := ⟨rfl⟩

variable {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

/-- Under Lemma 2.10, `∫_{F = c} (R - C / u)² / |∇F| = O(u^(-2 + δ))` on the high levels. -/
theorem steady_level_deviation_of_gap (h : SteadyNoncollapsed3 g f kappa) {C : ℝ}
    (hCpos : 0 < C)
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    (hgap : LevelGap g f C p hcrit) {δ : ℝ} (hδ : 0 < δ) (hδ1 : δ < 1) :
    ∃ a K : ℝ, paperPotential f p < a ∧ 0 ≤ K ∧ ∀ c : ℝ, ∀ hc : paperPotential f p < c, a ≤ c →
      letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) c
        (paperPotential f).contMDiff (level_regular_of_unique_critical hcrit hc)
      letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) c
        (paperPotential f).contMDiff (level_regular_of_unique_critical hcrit hc)
      letI : SigmaCompactSpace (LevelSetSpace (paperPotential f) c) :=
        (isClosed_eq (paperPotential f).contMDiff.continuous continuous_const).sigmaCompactSpace
      ∫ y : LevelSetSpace (paperPotential f) c,
          (metricScalarAt g y.1 - C / (paperPotential f y.1 + 1 - paperPotential f p)) ^ 2 *
            (Real.sqrt (normGradSqFun g (paperPotential f) y.1))⁻¹
          ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
            (M := LevelSetSpace (paperPotential f) c)
            (levelSetMetric (model 3) g (paperPotential f) c
              (paperPotential f).contMDiff (level_regular_of_unique_critical hcrit hc))) ≤
        K * (c + 1 - paperPotential f p) ^ (-2 + δ) := by
  obtain ⟨aV, KV, hVdec⟩ := steady_levelVariance_decay_of_gap h hCpos hC hcrit hgap hδ hδ1
  obtain ⟨aM, L, hmean⟩ := steady_levelMean_of_gap h hCpos hC hcrit hgap
  obtain ⟨aA, KA, haA, hKA, harea⟩ := steady_levelArea_growth h hCpos hC hcrit hδ
  obtain ⟨A₁, hA₁⟩ := steady_scalar_mul_potential_uniform_at_critical h hCpos hC hcrit
    (ε := C / 2) (by positivity)
  set KV' : ℝ := max KV 0 with hKV'
  set a : ℝ := max (max aV aM) (max aA (max (A₁ + paperPotential f p) (4 + paperPotential f p)))
    with ha
  have h4a : 4 + paperPotential f p ≤ a :=
    ((le_max_right _ _).trans (le_max_right _ _)).trans (le_max_right _ _)
  refine ⟨a, 4 * KV' / C + 4 * L ^ 2 * KA / C, by linarith, by positivity,
    fun c hcp hc => ?_⟩
  have hcV : aV ≤ c := ((le_max_left _ _).trans (le_max_left _ _)).trans hc
  have hcM : aM ≤ c := ((le_max_right _ _).trans (le_max_left _ _)).trans hc
  have hcA : aA ≤ c := ((le_max_left _ _).trans (le_max_right _ _)).trans hc
  have hcA₁ : A₁ + paperPotential f p ≤ c :=
    (((le_max_left _ _).trans (le_max_right _ _)).trans (le_max_right _ _)).trans hc
  have hu4 : 4 ≤ c + 1 - paperPotential f p := by linarith
  have hu0 : 0 < c + 1 - paperPotential f p := by linarith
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
  have hmeanEq : levelMean g f c =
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
  have h2 := sq_deviation_weight_integral_le hdata
  have h3 := weight_integral_le hdata
  beta_reduce at h2 h3
  rw [← hmeanEq] at h2
  rw [← hV] at h2
  rw [← hA] at h3
  -- the pointwise bound
  have hchi : C / 2 ≤ C - 2 * C / (c + 1 - paperPotential f p) := by
    have : 2 * C / (c + 1 - paperPotential f p) ≤ C / 2 := by
      rw [div_le_div_iff₀ hu0 two_pos]
      nlinarith
    linarith
  have hchi0 : 0 < C - 2 * C / (c + 1 - paperPotential f p) := by linarith
  have i1 : Integrable (fun y : LevelSetSpace (paperPotential f) c =>
      (metricScalarAt g y.1 - levelMean g f c) ^ 2 * (Real.sqrt (C - metricScalarAt g y.1))⁻¹)
      (Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
        (M := LevelSetSpace (paperPotential f) c)
        (levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg)) :=
    cont_integrable (((hRS.continuous.sub continuous_const).pow 2).mul hdata.cw)
  have i2 : Integrable (fun y : LevelSetSpace (paperPotential f) c =>
      (Real.sqrt (C - metricScalarAt g y.1))⁻¹)
      (Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
        (M := LevelSetSpace (paperPotential f) c)
        (levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg)) :=
    cont_integrable hdata.cw
  have i0 : Integrable (fun y : LevelSetSpace (paperPotential f) c =>
      (metricScalarAt g y.1 - C / (paperPotential f y.1 + 1 - paperPotential f p)) ^ 2 *
        (Real.sqrt (normGradSqFun g (paperPotential f) y.1))⁻¹)
      (Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
        (M := LevelSetSpace (paperPotential f) c)
        (levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg)) := by
    have e : (fun y : LevelSetSpace (paperPotential f) c =>
        (metricScalarAt g y.1 - C / (paperPotential f y.1 + 1 - paperPotential f p)) ^ 2 *
          (Real.sqrt (normGradSqFun g (paperPotential f) y.1))⁻¹) =
        fun y : LevelSetSpace (paperPotential f) c =>
          (metricScalarAt g y.1 - C / (c + 1 - paperPotential f p)) ^ 2 *
            (Real.sqrt (C - metricScalarAt g y.1))⁻¹ := by
      funext y
      have hy2 : paperPotential f y.1 = c := y.2
      rw [hy2, hN y]
    rw [e]
    exact cont_integrable (((hRS.continuous.sub continuous_const).pow 2).mul hdata.cw)
  have hint : ∫ y : LevelSetSpace (paperPotential f) c,
        (metricScalarAt g y.1 - C / (paperPotential f y.1 + 1 - paperPotential f p)) ^ 2 *
          (Real.sqrt (normGradSqFun g (paperPotential f) y.1))⁻¹
        ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
          (M := LevelSetSpace (paperPotential f) c)
          (levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg)) ≤
      2 * (∫ y : LevelSetSpace (paperPotential f) c,
        (metricScalarAt g y.1 - levelMean g f c) ^ 2 * (Real.sqrt (C - metricScalarAt g y.1))⁻¹
        ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
          (M := LevelSetSpace (paperPotential f) c)
          (levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg))) +
      2 * (levelMean g f c - C / (c + 1 - paperPotential f p)) ^ 2 *
        ∫ y : LevelSetSpace (paperPotential f) c, (Real.sqrt (C - metricScalarAt g y.1))⁻¹
        ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
          (M := LevelSetSpace (paperPotential f) c)
          (levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg)) := by
    rw [← integral_const_mul, ← integral_const_mul, ← integral_add (i1.const_mul 2)
      (i2.const_mul _)]
    refine integral_mono i0 ((i1.const_mul 2).add (i2.const_mul _)) (fun y => ?_)
    have hy2 : paperPotential f y.1 = c := y.2
    have hw0 : 0 ≤ (Real.sqrt (C - metricScalarAt g y.1))⁻¹ :=
      inv_nonneg.mpr (Real.sqrt_nonneg _)
    have hs := deviation_split_real (metricScalarAt g y.1) (levelMean g f c)
      (C / (c + 1 - paperPotential f p))
    change (metricScalarAt g y.1 - C / (paperPotential f y.1 + 1 - paperPotential f p)) ^ 2 *
        (Real.sqrt (normGradSqFun g (paperPotential f) y.1))⁻¹ ≤
      2 * ((metricScalarAt g y.1 - levelMean g f c) ^ 2 *
        (Real.sqrt (C - metricScalarAt g y.1))⁻¹) +
      2 * (levelMean g f c - C / (c + 1 - paperPotential f p)) ^ 2 *
        (Real.sqrt (C - metricScalarAt g y.1))⁻¹
    rw [hy2, hN y]
    have := mul_le_mul_of_nonneg_right hs hw0
    linarith
  -- the bounds of the three quantities
  have hVc := hVdec c hcV
  have hmc := hmean c hcM
  have hAc := harea c hcA
  obtain ⟨e1, -⟩ := sqrt_scale_real hu0
  have hms : (levelMean g f c - C / (c + 1 - paperPotential f p)) ^ 2 ≤
      L ^ 2 / (c + 1 - paperPotential f p) ^ 3 := by
    have hL0 : 0 ≤ L / ((c + 1 - paperPotential f p) * Real.sqrt (c + 1 - paperPotential f p)) :=
      (abs_nonneg _).trans hmc
    have hsq := pow_le_pow_left₀ (abs_nonneg _) hmc 2
    rw [sq_abs] at hsq
    refine hsq.trans (le_of_eq ?_)
    have hss := Real.mul_self_sqrt hu0.le
    have hs0 := Real.sqrt_pos.mpr hu0
    field_simp
    rw [Real.sq_sqrt hu0.le]
  have hV0 : 0 ≤ levelVariance g f c := by
    rw [hV]
    exact integral_nonneg (fun y => mul_nonneg (sq_nonneg _) (Real.sqrt_nonneg _))
  have hrp : 0 < (c + 1 - paperPotential f p) ^ (-2 + δ) := Real.rpow_pos_of_pos hu0 _
  have t1 : 2 * (levelVariance g f c / (C - 2 * C / (c + 1 - paperPotential f p))) ≤
      4 * KV' / C * (c + 1 - paperPotential f p) ^ (-2 + δ) := by
    have hVK : levelVariance g f c ≤ KV' * (c + 1 - paperPotential f p) ^ (-2 + δ) :=
      hVc.trans (mul_le_mul_of_nonneg_right (le_max_left _ _) hrp.le)
    have : levelVariance g f c / (C - 2 * C / (c + 1 - paperPotential f p)) ≤
        levelVariance g f c / (C / 2) := div_le_div_of_nonneg_left hV0 (by positivity) hchi
    calc 2 * (levelVariance g f c / (C - 2 * C / (c + 1 - paperPotential f p)))
        ≤ 2 * (levelVariance g f c / (C / 2)) := by linarith
      _ = 4 / C * levelVariance g f c := by field_simp; ring
      _ ≤ 4 / C * (KV' * (c + 1 - paperPotential f p) ^ (-2 + δ)) :=
          mul_le_mul_of_nonneg_left hVK (by positivity)
      _ = 4 * KV' / C * (c + 1 - paperPotential f p) ^ (-2 + δ) := by ring
  have t2 : 2 * (levelMean g f c - C / (c + 1 - paperPotential f p)) ^ 2 *
      (levelArea g f c / (C - 2 * C / (c + 1 - paperPotential f p))) ≤
      4 * L ^ 2 * KA / C * (c + 1 - paperPotential f p) ^ (-2 + δ) := by
    have hA2 : levelArea g f c / (C - 2 * C / (c + 1 - paperPotential f p)) ≤
        2 / C * (KA * (c + 1 - paperPotential f p) ^ (1 + δ)) := by
      calc levelArea g f c / (C - 2 * C / (c + 1 - paperPotential f p))
          ≤ levelArea g f c / (C / 2) := div_le_div_of_nonneg_left hApos'.le (by positivity) hchi
        _ = 2 / C * levelArea g f c := by field_simp
        _ ≤ 2 / C * (KA * (c + 1 - paperPotential f p) ^ (1 + δ)) :=
            mul_le_mul_of_nonneg_left hAc (by positivity)
    have hrs := rpow_shift_real (δ := δ) hu0
    calc 2 * (levelMean g f c - C / (c + 1 - paperPotential f p)) ^ 2 *
          (levelArea g f c / (C - 2 * C / (c + 1 - paperPotential f p)))
        ≤ 2 * (L ^ 2 / (c + 1 - paperPotential f p) ^ 3) *
            (2 / C * (KA * (c + 1 - paperPotential f p) ^ (1 + δ))) := by
          apply mul_le_mul (mul_le_mul_of_nonneg_left hms (by norm_num)) hA2
            (div_nonneg hApos'.le hchi0.le) (by positivity)
      _ = 4 * L ^ 2 * KA / C * ((c + 1 - paperPotential f p) ^ (1 + δ) /
            (c + 1 - paperPotential f p) ^ 3) := by ring
      _ = 4 * L ^ 2 * KA / C * (c + 1 - paperPotential f p) ^ (-2 + δ) := by rw [hrs]
  have hW : ∫ y : LevelSetSpace (paperPotential f) c, (Real.sqrt (C - metricScalarAt g y.1))⁻¹
        ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
          (M := LevelSetSpace (paperPotential f) c)
          (levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg)) ≤
      levelArea g f c / (C - 2 * C / (c + 1 - paperPotential f p)) := h3
  have hms0 : 0 ≤ 2 * (levelMean g f c - C / (c + 1 - paperPotential f p)) ^ 2 := by positivity
  have t3 := mul_le_mul_of_nonneg_left hW hms0
  have t4 := mul_le_mul_of_nonneg_left h2 (by norm_num : (0 : ℝ) ≤ 2)
  have e5 : (4 * KV' / C + 4 * L ^ 2 * KA / C) * (c + 1 - paperPotential f p) ^ (-2 + δ) =
      4 * KV' / C * (c + 1 - paperPotential f p) ^ (-2 + δ) +
        4 * L ^ 2 * KA / C * (c + 1 - paperPotential f p) ^ (-2 + δ) := by ring
  rw [e5]
  linarith

end BryantVerification.Roundness
