import BryantSymmetry.SolitonLevelVariance
import BryantSymmetry.ScalarPotentialUniform
import BryantSymmetry.GrowthBound

/-!
The growth of the weighted area of the levels of the potential.

With `R u → C` (`u` the shifted potential, `u = c + 1 - F(p)` on the level `{F = c}`), the
derivative `A' = ∫ R / √(C - R)` of the weighted area `A = ∫ √(C - R)` is at most
`(1 + δ) A / u` on the high levels, so `A(c) ≤ K (c + 1 - F(p))^(1 + δ)` for every `δ > 0`.
The sharp bound `A = O(c)` of Brendle's paper (from the closeness of the levels to round
spheres) is not proved here.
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

/-- The pointwise inequality of the logarithmic derivative of the area. -/
theorem area_growth_real {R C δ u : ℝ} (hC : 0 < C) (hδ : 0 < δ)
    (hu : 2 * (1 + δ) * (C + C * δ / 2) / (C * δ) ≤ u) (hu0 : 0 < u)
    (hRu : R * u ≤ C + C * δ / 2) (hCR : 0 < C - R) :
    R * (Real.sqrt (C - R))⁻¹ ≤ (1 + δ) / u * Real.sqrt (C - R) := by
  have hs := Real.sqrt_pos.mpr hCR
  have hss := Real.mul_self_sqrt hCR.le
  have hCd : 0 < C * δ := mul_pos hC hδ
  have h1 : 2 * (1 + δ) * (C + C * δ / 2) ≤ C * δ * u := by
    rw [div_le_iff₀ hCd] at hu
    linarith
  have h2 : R * (1 + δ) * u ≤ C * δ / 2 * u := by
    have h3 : R * u * (1 + δ) ≤ (C + C * δ / 2) * (1 + δ) :=
      mul_le_mul_of_nonneg_right hRu (by linarith)
    have h4 : R * u ≤ C + C * δ / 2 := hRu
    nlinarith
  have h5 : R * (1 + δ) ≤ C * δ / 2 := le_of_mul_le_mul_right h2 hu0
  have h6 : R * u ≤ (1 + δ) * (C - R) := by nlinarith
  have h7 : R ≤ (1 + δ) / u * (Real.sqrt (C - R) * Real.sqrt (C - R)) := by
    rw [hss, div_mul_eq_mul_div, le_div_iff₀ hu0]
    linarith
  rw [← div_eq_mul_inv, div_le_iff₀ hs]
  calc R ≤ (1 + δ) / u * (Real.sqrt (C - R) * Real.sqrt (C - R)) := h7
    _ = (1 + δ) / u * Real.sqrt (C - R) * Real.sqrt (C - R) := by ring

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

private local instance : MeasurableSpace M := borel M
private local instance : BorelSpace M := ⟨rfl⟩
private local instance (F : M → ℝ) (a : ℝ) : MeasurableSpace (LevelSetSpace F a) :=
  borel (LevelSetSpace F a)
private local instance (F : M → ℝ) (a : ℝ) : BorelSpace (LevelSetSpace F a) := ⟨rfl⟩

omit [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M] in
/-- The shifted potential is the potential plus a constant. -/
theorem shiftedPotential_apply (p x : M) :
    shiftedPotential f p x = paperPotential f x + (1 - paperPotential f p) := rfl

/-- `R u → C` uniformly, with `u` shifted at the unique critical point. -/
theorem steady_scalar_mul_potential_uniform_at_critical (h : SteadyNoncollapsed3 g f kappa)
    {C : ℝ} (hCpos : 0 < C)
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {ε : ℝ} (hε : 0 < ε) :
    ∃ A : ℝ, ∀ x : M, A ≤ shiftedPotential f p x →
      |metricScalarAt g x * shiftedPotential f p x - C| ≤ ε := by
  obtain ⟨p₀, hp₀, hmin0, _⟩ := steady_unique_potential_minimum h
  have hpp : p₀ = p := hcrit p₀ hp₀
  subst hpp
  obtain ⟨p₁, a, b, ha, hb, hu1, hab⟩ := steady_scalar_potential_comparison h
  have hF : paperPotential f p₁ = paperPotential f p₀ := by
    have h1 := hu1 p₀
    rw [shiftedPotential_apply] at h1
    have hle : paperPotential f p₁ ≤ paperPotential f p₀ := by linarith
    by_cases heq : p₁ = p₀
    · rw [heq]
    · have := hmin0 p₁ heq
      linarith
  have hshift : ∀ x : M, shiftedPotential f p₁ x = shiftedPotential f p₀ x := by
    intro x
    rw [shiftedPotential_apply, shiftedPotential_apply, hF]
  have hid : ∀ z, metricScalarAt g z + g.inner z (gradFun g f z) (gradFun g f z) = C := by
    intro z
    have hz := hC z
    rw [paperPotential_gradient] at hz
    simpa only [map_neg, neg_apply, neg_neg] using hz
  obtain ⟨A, hA⟩ := steady_scalar_mul_potential_uniform h p₁ ha hb.le hCpos hid
    (fun z => (hab z).1) (fun z => ⟨(steady_scalar_positive h z).le, (hab z).2⟩) hε
  refine ⟨A, fun x hx => ?_⟩
  rw [← hshift x] at hx ⊢
  exact hA x hx

/-- The weighted area of the levels grows at most like `(c + 1 - F(p))^(1 + δ)`. -/
theorem steady_levelArea_growth (h : SteadyNoncollapsed3 g f kappa) {C : ℝ} (hCpos : 0 < C)
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {δ : ℝ} (hδ : 0 < δ) :
    ∃ a K : ℝ, paperPotential f p < a ∧ 0 < K ∧ ∀ c : ℝ, a ≤ c →
      levelArea g f c ≤ K * (c + 1 - paperPotential f p) ^ (1 + δ) := by
  obtain ⟨A₀, hA₀⟩ := steady_scalar_mul_potential_uniform_at_critical h hCpos hC hcrit
    (ε := C * δ / 2) (by positivity)
  set T : ℝ := max (max A₀ 2) (2 * (1 + δ) * (C + C * δ / 2) / (C * δ)) with hT
  have hT2 : 2 ≤ T := (le_max_right _ _).trans (le_max_left _ _)
  have hTA : A₀ ≤ T := (le_max_left _ _).trans (le_max_left _ _)
  have hTd : 2 * (1 + δ) * (C + C * δ / 2) / (C * δ) ≤ T := le_max_right _ _
  set s : ℝ := paperPotential f p - 1 with hs
  set a₁ : ℝ := T + paperPotential f p with ha₁
  have hsa : s ≤ a₁ := by rw [hs, ha₁]; linarith
  have hpos : ∀ c, a₁ < c → 0 < levelArea g f c :=
    fun c hc => steady_levelArea_pos h (p := p) (by rw [ha₁] at hc; linarith)
  have hd : ∀ c, a₁ < c → ∃ D, HasDerivAt (levelArea g f) D c ∧
      D ≤ (1 + δ) * levelArea g f c / (c - s) := by
    intro c hc
    have hcp : paperPotential f p < c := by rw [ha₁] at hc; linarith
    have hreg := level_regular_of_unique_critical hcrit hcp
    let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) c
      (paperPotential f).contMDiff hreg
    let := manifoldLevelSetIsManifold (model 3) (paperPotential f) c
      (paperPotential f).contMDiff hreg
    let : SigmaCompactSpace (LevelSetSpace (paperPotential f) c) :=
      (isClosed_eq (paperPotential f).contMDiff.continuous continuous_const).sigmaCompactSpace
    have hderiv := steady_levelFlux_hasDerivAt h hC hcrit
      (u := fun _ : M => (1 : ℝ)) contMDiff_const hcp
    refine ⟨_, hderiv, ?_⟩
    have hK := steady_potential_sublevel_compact h c
    have hR := metricScalar_smooth g
    have hu_c : 0 < c - s := by rw [hs]; rw [ha₁] at hc; linarith
    have hpos' (y : LevelSetSpace (paperPotential f) c) : 0 < C - metricScalarAt g y.1 :=
      level_gradient_sq_pos hC hreg y.1 y.2
    have hN (y : LevelSetSpace (paperPotential f) c) :
        normGradSqFun g (paperPotential f) y.1 = C - metricScalarAt g y.1 := by
      have hy := hC y.1
      change g.inner y.1 (gradFun g (paperPotential f) y.1)
        (gradFun g (paperPotential f) y.1) = _
      linarith
    have hAeq : levelArea g f c =
        ∫ y : LevelSetSpace (paperPotential f) c, Real.sqrt (C - metricScalarAt g y.1)
          ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
            (M := LevelSetSpace (paperPotential f) c)
            (levelSetMetric (model 3) g (paperPotential f) c
              (paperPotential f).contMDiff hreg)) := by
      unfold levelArea
      rw [levelFlux_eq_level_integral (model 3) g (paperPotential f) c hreg hK _ contMDiff_const]
      apply integral_congr_ae
      filter_upwards with y
      rw [hN y]
      simp only [one_mul]
    have cR : Continuous (fun y : LevelSetSpace (paperPotential f) c => metricScalarAt g y.1) :=
      hR.continuous.comp continuous_subtype_val
    have cs : Continuous (fun y : LevelSetSpace (paperPotential f) c =>
        Real.sqrt (C - metricScalarAt g y.1)) := (continuous_const.sub cR).sqrt
    have cw : Continuous (fun y : LevelSetSpace (paperPotential f) c =>
        (Real.sqrt (C - metricScalarAt g y.1))⁻¹) :=
      cs.inv₀ (fun y => (Real.sqrt_pos.mpr (hpos' y)).ne')
    have cI : Continuous (fun x : M => g.inner x (gradFun g (paperPotential f) x)
        (gradFun g (fun _ : M => (1 : ℝ)) x)) := inner_gradient_continuous contMDiff_const
    have i1 : Integrable (fun y : LevelSetSpace (paperPotential f) c =>
        ((fun _ : M => (1 : ℝ)) y.1 * metricScalarAt g y.1 +
          g.inner y.1 (gradFun g (paperPotential f) y.1)
            (gradFun g (fun _ : M => (1 : ℝ)) y.1)) *
          (Real.sqrt (C - metricScalarAt g y.1))⁻¹)
        (Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
          (M := LevelSetSpace (paperPotential f) c)
          (levelSetMetric (model 3) g (paperPotential f) c
            (paperPotential f).contMDiff hreg)) :=
      level_integrable h hreg (((continuous_const.mul cR).add
        (cI.comp continuous_subtype_val)).mul cw)
    have i2 : Integrable (fun y : LevelSetSpace (paperPotential f) c =>
        (1 + δ) / (c - s) * Real.sqrt (C - metricScalarAt g y.1))
        (Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
          (M := LevelSetSpace (paperPotential f) c)
          (levelSetMetric (model 3) g (paperPotential f) c
            (paperPotential f).contMDiff hreg)) :=
      level_integrable h hreg (continuous_const.mul cs)
    have hmono := integral_mono i1 i2 (fun y => by
      have hy2 : paperPotential f y.1 = c := y.2
      have hu_y : shiftedPotential f p y.1 = c - s := by
        rw [shiftedPotential_apply, hy2, hs]
        ring
      have hbound := hA₀ y.1 (by rw [hu_y, hs]; rw [ha₁] at hc; linarith)
      rw [hu_y] at hbound
      have hRu : metricScalarAt g y.1 * (c - s) ≤ C + C * δ / 2 := by
        have := (abs_le.mp hbound).2
        linarith
      have hTc : T < c - s := by
        rw [hs]
        rw [ha₁] at hc
        linarith
      have hreal := area_growth_real hCpos hδ (hTd.trans hTc.le) hu_c hRu (hpos' y)
      have hzero := inner_gradient_const (g := g) (f := f) y.1
      change ((1 : ℝ) * metricScalarAt g y.1 +
          g.inner y.1 (gradFun g (paperPotential f) y.1)
            (gradFun g (fun _ : M => (1 : ℝ)) y.1)) *
          (Real.sqrt (C - metricScalarAt g y.1))⁻¹ ≤ _
      rw [hzero, add_zero, one_mul]
      exact hreal)
    rw [integral_const_mul, ← hAeq] at hmono
    calc _ ≤ (1 + δ) / (c - s) * levelArea g f c := hmono
      _ = (1 + δ) * levelArea g f c / (c - s) := by ring
  have hgrowth := growth_bound_of_log_deriv hsa hpos hd
  set c₀ : ℝ := a₁ + 1 with hc₀
  have hc₀s : 0 < c₀ - s := by rw [hc₀, hs, ha₁]; linarith
  refine ⟨c₀, levelArea g f c₀ / (c₀ - s) ^ (1 + δ), by rw [hc₀, ha₁]; linarith,
    div_pos (hpos c₀ (by rw [hc₀]; linarith)) (Real.rpow_pos_of_pos hc₀s _), fun c hc => ?_⟩
  have hcs : 0 < c - s := by linarith
  have hg := hgrowth c₀ c (by rw [hc₀]; linarith) hc
  have heq : c + 1 - paperPotential f p = c - s := by rw [hs]; ring
  rw [heq]
  calc levelArea g f c ≤ levelArea g f c₀ * ((c - s) / (c₀ - s)) ^ (1 + δ) := hg
    _ = levelArea g f c₀ / (c₀ - s) ^ (1 + δ) * (c - s) ^ (1 + δ) := by
      rw [Real.div_rpow hcs.le hc₀s.le]
      ring

end BryantVerification.Roundness
