import BryantSymmetry.SolitonAreaGrowth

/-!
The weighted variance of the scalar curvature on the levels tends to zero.

On the level `{F = c}`, `R u_c ∈ [C/2, 3C/2]` for large `c`, the weighted mean lies in the same
interval, so `(R - m)² ≤ (C / u_c)²` and `V(c) ≤ (C / u_c)² A(c) ≤ C² K u_c^(-1/2)` by the
growth of the area with `δ = 1/2`.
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

/-- A weighted mean of values in an interval lies in the interval. -/
theorem weighted_mean_bounds {X : Type*} [MeasurableSpace X] {μ : Measure X} {n r : X → ℝ}
    {lo hi : ℝ} (hn : Integrable n μ) (hrn : Integrable (fun x => r x * n x) μ)
    (hn0 : ∀ x, 0 ≤ n x) (hlo : ∀ x, lo ≤ r x) (hhi : ∀ x, r x ≤ hi)
    (hA : 0 < ∫ x, n x ∂μ) :
    lo ≤ (∫ x, r x * n x ∂μ) / ∫ x, n x ∂μ ∧ (∫ x, r x * n x ∂μ) / ∫ x, n x ∂μ ≤ hi := by
  have h1 : lo * ∫ x, n x ∂μ ≤ ∫ x, r x * n x ∂μ := by
    rw [← integral_const_mul]
    exact integral_mono (hn.const_mul lo) hrn
      (fun x => mul_le_mul_of_nonneg_right (hlo x) (hn0 x))
  have h2 : ∫ x, r x * n x ∂μ ≤ hi * ∫ x, n x ∂μ := by
    rw [← integral_const_mul]
    exact integral_mono hrn (hn.const_mul hi)
      (fun x => mul_le_mul_of_nonneg_right (hhi x) (hn0 x))
  constructor
  · rw [le_div_iff₀ hA]
    linarith
  · rw [div_le_iff₀ hA]
    linarith

/-- The pointwise bound of the deviation. -/
theorem deviation_real {R m C u : ℝ} (hu : 0 < u) (hR1 : C / 2 / u ≤ R) (hR2 : R ≤ 3 * C / 2 / u)
    (hm1 : C / 2 / u ≤ m) (hm2 : m ≤ 3 * C / 2 / u) : (R - m) ^ 2 ≤ (C / u) ^ 2 := by
  have h1 : |R - m| ≤ C / u := by
    rw [abs_le]
    have e : C / u = 3 * C / 2 / u - C / 2 / u := by field_simp; ring
    constructor <;> linarith
  have h2 := sq_abs (R - m)
  rw [← h2]
  exact pow_le_pow_left₀ (abs_nonneg _) h1 2

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

private local instance : MeasurableSpace M := borel M
private local instance : BorelSpace M := ⟨rfl⟩
private local instance (F : M → ℝ) (a : ℝ) : MeasurableSpace (LevelSetSpace F a) :=
  borel (LevelSetSpace F a)
private local instance (F : M → ℝ) (a : ℝ) : BorelSpace (LevelSetSpace F a) := ⟨rfl⟩

/-- The weighted variance of the scalar curvature on the levels tends to zero. -/
theorem steady_levelVariance_tendsto_zero (h : SteadyNoncollapsed3 g f kappa) {C : ℝ}
    (hCpos : 0 < C)
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p) :
    Tendsto (levelVariance g f) atTop (𝓝 0) := by
  obtain ⟨a₀, K, ha₀, hK, hgrowth⟩ := steady_levelArea_growth h hCpos hC hcrit
    (δ := 1 / 2) (by norm_num)
  obtain ⟨A₁, hA₁⟩ := steady_scalar_mul_potential_uniform_at_critical h hCpos hC hcrit
    (ε := C / 2) (by positivity)
  set a₂ : ℝ := max a₀ (A₁ + paperPotential f p) with ha₂
  have hbound : ∀ c, a₂ ≤ c → 0 ≤ levelVariance g f c ∧
      levelVariance g f c ≤ C ^ 2 * K * (c + 1 - paperPotential f p) ^ (-(1 / 2 : ℝ)) := by
    intro c hc
    have hca₀ : a₀ ≤ c := (le_max_left _ _).trans hc
    have hcp : paperPotential f p < c := lt_of_lt_of_le ha₀ hca₀
    have hcA : A₁ + paperPotential f p ≤ c := (le_max_right _ _).trans hc
    have hreg := level_regular_of_unique_critical hcrit hcp
    let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) c
      (paperPotential f).contMDiff hreg
    let := manifoldLevelSetIsManifold (model 3) (paperPotential f) c
      (paperPotential f).contMDiff hreg
    let : SigmaCompactSpace (LevelSetSpace (paperPotential f) c) :=
      (isClosed_eq (paperPotential f).contMDiff.continuous continuous_const).sigmaCompactSpace
    have hu : 0 < c + 1 - paperPotential f p := by linarith
    have hK' := steady_potential_sublevel_compact h c
    have hR := metricScalar_smooth g
    have hpos' (y : LevelSetSpace (paperPotential f) c) : 0 < C - metricScalarAt g y.1 :=
      level_gradient_sq_pos hC hreg y.1 y.2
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
      rw [levelFlux_eq_level_integral (model 3) g (paperPotential f) c hreg hK' u hu']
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
    have cR : Continuous (fun y : LevelSetSpace (paperPotential f) c => metricScalarAt g y.1) :=
      hR.continuous.comp continuous_subtype_val
    have cs : Continuous (fun y : LevelSetSpace (paperPotential f) c =>
        Real.sqrt (C - metricScalarAt g y.1)) := (continuous_const.sub cR).sqrt
    -- the values of `R` on the level
    have hRy (y : LevelSetSpace (paperPotential f) c) :
        C / 2 / (c + 1 - paperPotential f p) ≤ metricScalarAt g y.1 ∧
          metricScalarAt g y.1 ≤ 3 * C / 2 / (c + 1 - paperPotential f p) := by
      have hy2 : paperPotential f y.1 = c := y.2
      have hu_y : shiftedPotential f p y.1 = c + 1 - paperPotential f p := by
        rw [shiftedPotential_apply, hy2]
        ring
      have hb := hA₁ y.1 (by rw [hu_y]; linarith)
      rw [hu_y] at hb
      have hb' := abs_le.mp hb
      constructor
      · rw [div_le_iff₀ hu]
        linarith [hb'.1]
      · rw [le_div_iff₀ hu]
        linarith [hb'.2]
    have hApos : 0 < ∫ y : LevelSetSpace (paperPotential f) c,
        Real.sqrt (C - metricScalarAt g y.1)
        ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
          (M := LevelSetSpace (paperPotential f) c)
          (levelSetMetric (model 3) g (paperPotential f) c
            (paperPotential f).contMDiff hreg)) := by
      rw [← hA]
      exact steady_levelArea_pos h hcp
    have hmean := weighted_mean_bounds (level_integrable h hreg cs)
      (level_integrable h hreg (cR.mul cs)) (fun y => Real.sqrt_nonneg _)
      (fun y => (hRy y).1) (fun y => (hRy y).2) hApos
    rw [← hA, ← hB] at hmean
    have hV := steady_levelVariance_eq h hC hcrit hcp
    have hmeanv : levelMean g f c = levelMass g f c / levelArea g f c := rfl
    have hVle : levelVariance g f c ≤ (C / (c + 1 - paperPotential f p)) ^ 2 * levelArea g f c := by
      rw [hV, hA, ← integral_const_mul]
      refine integral_mono (level_integrable h hreg
        (((cR.sub continuous_const).pow 2).mul cs))
        (level_integrable h hreg (continuous_const.mul cs)) (fun y => ?_)
      exact mul_le_mul_of_nonneg_right
        (deviation_real hu (hRy y).1 (hRy y).2 (hmeanv ▸ hmean.1) (hmeanv ▸ hmean.2))
        (Real.sqrt_nonneg _)
    have hV0 : 0 ≤ levelVariance g f c := by
      rw [hV]
      exact integral_nonneg (fun y => mul_nonneg (sq_nonneg _) (Real.sqrt_nonneg _))
    refine ⟨hV0, ?_⟩
    have hgc := hgrowth c hca₀
    have hpow : (c + 1 - paperPotential f p) ^ (1 + 1 / 2 : ℝ) =
        (c + 1 - paperPotential f p) ^ (2 : ℝ) * (c + 1 - paperPotential f p) ^ (-(1 / 2 : ℝ)) := by
      rw [← Real.rpow_add hu]
      norm_num
    have hsq : (c + 1 - paperPotential f p) ^ (2 : ℝ) = (c + 1 - paperPotential f p) ^ 2 := by
      exact_mod_cast Real.rpow_natCast (c + 1 - paperPotential f p) 2
    calc levelVariance g f c
        ≤ (C / (c + 1 - paperPotential f p)) ^ 2 * levelArea g f c := hVle
      _ ≤ (C / (c + 1 - paperPotential f p)) ^ 2 *
          (K * (c + 1 - paperPotential f p) ^ (1 + 1 / 2 : ℝ)) :=
        mul_le_mul_of_nonneg_left hgc (sq_nonneg _)
      _ = C ^ 2 * K * (c + 1 - paperPotential f p) ^ (-(1 / 2 : ℝ)) := by
        rw [hpow, hsq]
        field_simp
  have hlim : Tendsto (fun c : ℝ => C ^ 2 * K * (c + 1 - paperPotential f p) ^ (-(1 / 2 : ℝ)))
      atTop (𝓝 0) := by
    have h1 : Tendsto (fun c : ℝ => c + 1 - paperPotential f p) atTop atTop :=
      tendsto_atTop_add_const_right _ _ (tendsto_atTop_add_const_right _ _ tendsto_id)
    have h2 := (tendsto_rpow_neg_atTop (y := (1 / 2 : ℝ)) (by norm_num)).comp h1
    have h3 := h2.const_mul (C ^ 2 * K)
    simpa using h3
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds hlim ?_ ?_
  · filter_upwards [eventually_ge_atTop a₂] with c hc
    exact (hbound c hc).1
  · filter_upwards [eventually_ge_atTop a₂] with c hc
    exact (hbound c hc).2

end BryantVerification.Roundness
