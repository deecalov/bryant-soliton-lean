import BryantSymmetry.SolitonLevelDeviation
import BryantSymmetry.SolitonBallBounds
import BryantSymmetry.SublevelCoareaDerivative

/-!
The pointwise bound `|R - C / u| = O(u^((-5 + δ) / 4))` under Lemma 2.10 (`LevelGap`),
with `u = F + 1 - F(p)`: Proposition 2.13 of Brendle, arXiv 1202.1264
(`f R = 1 + O(r^(-1/4))`), up to `δ`, and the first bound of Corollary 2.12.

The paper interpolates between the `L²` bound of Proposition 2.11 and the derivative bounds on
the levels. Here the interpolation is done on metric balls of the soliton. Let
`ε = |R(x) - C / u(x)|` and `ρ = θ ε u √u` with a small constant `θ`. On the ball `B(x, ρ)`:
`|R(y) - R(x)| ≤ K ρ / (u √u) ≤ ε / 4` and `|C / u(y) - C / u(x)| ≤ 2 C √C ρ / u² ≤ ε / 4`, so
`(R - C / u)² ≥ ε² / 4`; the ball lies in the band `{|F - F(x)| < 2 √C ρ}`; and it has volume
at least `κ ρ³` (kappa noncollapsing; `SolitonBallBounds`). The integral of `(R - C / u)²` over
the band is at most `4 √C ρ` times the largest derivative in the level of its integral over the
sublevels (the mean value theorem), and that derivative is the integral over the level with
the weight `1 / |∇F|` (Part 47), which is `O(u^(-2 + δ))` (`SolitonLevelDeviation`). Hence
`(ε² / 4) κ ρ³ ≤ 16 √C K ρ u^(-2 + δ)`, i.e. `ε⁴ ≤ K' u^(-5 + δ)`.
-/

noncomputable section
open DifferentialGeometry.Topology.Morse.Polymorphic (levelSetMetric)
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold Topology ContDiff ENNReal
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 3200000
namespace BryantVerification.Roundness
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Topology.Morse DifferentialGeometry.Integral.DivergenceTheorem
open BryantVerification.UpstreamAdapter BryantVerification.LevelGeometry
open BryantVerification.Symmetry BryantVerification.Killing BryantVerification.Kappa
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

/-- `v^(-2 + δ) ≤ 4 u^(-2 + δ)` for `v ≥ u / 2` and `0 ≤ δ ≤ 2`. -/
theorem rpow_neg_shift_real {v u δ : ℝ} (hu : 0 < u) (hv : u / 2 ≤ v) (hδ : 0 ≤ δ)
    (hδ2 : δ ≤ 2) : v ^ (-2 + δ) ≤ 4 * u ^ (-2 + δ) := by
  have hv0 : 0 < v := lt_of_lt_of_le (by positivity) hv
  rw [show (-2 + δ) = -(2 - δ) by ring, Real.rpow_neg hv0.le, Real.rpow_neg hu.le]
  have h1 : (u / 2) ^ (2 - δ) ≤ v ^ (2 - δ) := Real.rpow_le_rpow (by positivity) hv (by linarith)
  have h2 : (u / 2) ^ (2 - δ) = u ^ (2 - δ) / 2 ^ (2 - δ) := Real.div_rpow hu.le (by norm_num) _
  have h3 : (2 : ℝ) ^ (2 - δ) ≤ 4 := by
    have := (Real.rpow_le_rpow_left_iff (by norm_num : (1 : ℝ) < 2)).mpr
      (by linarith : 2 - δ ≤ (2 : ℝ))
    rwa [show (2 : ℝ) ^ (2 : ℝ) = 4 by rw [Real.rpow_two]; norm_num] at this
  have hu2 : 0 < u ^ (2 - δ) := Real.rpow_pos_of_pos hu _
  have h22 : 0 < (2 : ℝ) ^ (2 - δ) := Real.rpow_pos_of_pos (by norm_num) _
  calc (v ^ (2 - δ))⁻¹ ≤ ((u / 2) ^ (2 - δ))⁻¹ := inv_anti₀ (by rw [h2]; positivity) h1
    _ = 2 ^ (2 - δ) * (u ^ (2 - δ))⁻¹ := by rw [h2]; field_simp
    _ ≤ 4 * (u ^ (2 - δ))⁻¹ := mul_le_mul_of_nonneg_right h3 (by positivity)

/-- `ε⁴ ≤ K u^s` gives `ε ≤ K^(1/4) u^(s/4)`. -/
theorem root_bound_real {ε K u s : ℝ} (hε : 0 ≤ ε) (hK : 0 ≤ K) (hu : 0 < u)
    (h : ε ^ 4 ≤ K * u ^ s) : ε ≤ K ^ (1 / 4 : ℝ) * u ^ (s / 4) := by
  have e1 : (ε ^ 4) ^ (((4 : ℕ) : ℝ)⁻¹) = ε := Real.pow_rpow_inv_natCast hε (by norm_num)
  have hpow : (ε ^ 4) ^ (((4 : ℕ) : ℝ)⁻¹) ≤ (K * u ^ s) ^ (((4 : ℕ) : ℝ)⁻¹) :=
    Real.rpow_le_rpow (by positivity) h (by positivity)
  have ex1 : (((4 : ℕ) : ℝ)⁻¹) = (1 / 4 : ℝ) := by norm_num
  have ex2 : s * (((4 : ℕ) : ℝ)⁻¹) = s / 4 := by rw [ex1]; ring
  have e2 : (K * u ^ s) ^ (((4 : ℕ) : ℝ)⁻¹) = K ^ (1 / 4 : ℝ) * u ^ (s / 4) := by
    rw [Real.mul_rpow hK (Real.rpow_nonneg hu.le _), ← Real.rpow_mul hu.le, ex2, ex1]
  rw [e1, e2] at hpow
  exact hpow

/-- The arithmetic of the pointwise bound. -/
theorem pointwise_real {ε κ θ u ρ S K δ : ℝ} (hε : 0 < ε) (hκ : 0 < κ) (hθ : 0 < θ)
    (hu : 0 < u) (hρ : ρ = θ * ε * (u * Real.sqrt u))
    (hmain : ε ^ 2 / 4 * (κ * ρ ^ 3) ≤ 2 * (2 * (S * ρ)) * (K * (4 * u ^ (-2 + δ)))) :
    ε ^ 4 ≤ 64 * S * K / (κ * θ ^ 2) * u ^ (-5 + δ) := by
  have hs := Real.sqrt_pos.mpr hu
  have hss := Real.mul_self_sqrt hu.le
  have hρ0 : 0 < ρ := by rw [hρ]; positivity
  have h1 : ε ^ 2 / 4 * (κ * ρ ^ 2) ≤ 16 * S * K * u ^ (-2 + δ) := by
    have e1 : ε ^ 2 / 4 * (κ * ρ ^ 3) = (ε ^ 2 / 4 * (κ * ρ ^ 2)) * ρ := by ring
    have e2 : 2 * (2 * (S * ρ)) * (K * (4 * u ^ (-2 + δ))) = (16 * S * K * u ^ (-2 + δ)) * ρ := by
      ring
    rw [e1, e2] at hmain
    exact le_of_mul_le_mul_right hmain hρ0
  have hρ2 : ρ ^ 2 = θ ^ 2 * ε ^ 2 * u ^ 3 := by
    rw [hρ]
    have : (u * Real.sqrt u) ^ 2 = u ^ 3 := by
      rw [mul_pow, sq (Real.sqrt u), hss]
      ring
    rw [mul_pow, mul_pow, this]
  rw [hρ2] at h1
  have hu3 : 0 < u ^ 3 := by positivity
  have e3 : u ^ (-5 + δ) = u ^ (-2 + δ) / u ^ 3 := by
    rw [show (u ^ 3 : ℝ) = u ^ (3 : ℝ) by norm_cast, ← Real.rpow_sub hu]
    ring_nf
  rw [e3]
  have hden : 0 < κ * θ ^ 2 := by positivity
  rw [show 64 * S * K / (κ * θ ^ 2) * (u ^ (-2 + δ) / u ^ 3) =
      (64 * S * K * u ^ (-2 + δ)) / (κ * θ ^ 2 * u ^ 3) by field_simp]
  rw [le_div_iff₀ (by positivity)]
  nlinarith

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]

private local instance : MeasurableSpace M := borel M
private local instance : BorelSpace M := ⟨rfl⟩
private local instance (F : M → ℝ) (a : ℝ) : MeasurableSpace (LevelSetSpace F a) :=
  borel (LevelSetSpace F a)
private local instance (F : M → ℝ) (a : ℝ) : BorelSpace (LevelSetSpace F a) := ⟨rfl⟩

variable {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

/-- The integral of a smooth function over a band of levels above the critical point is at
most the width of the band times the largest integral over a level with the weight
`1 / |∇F|` (the coarea derivative of Part 47 and the mean value theorem). -/
theorem steady_band_integral_bound (h : SteadyNoncollapsed3 g f kappa) {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {q : M → ℝ} (hq : ContMDiff (model 3) 𝓘(ℝ, ℝ) ∞ q) {B c t : ℝ} (ht : 0 < t)
    (hct : paperPotential f p < c - t)
    (hder : ∀ ξ : ℝ, ∀ hξ : paperPotential f p < ξ, c - t ≤ ξ → ξ ≤ c + t →
      letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) ξ
        (paperPotential f).contMDiff (level_regular_of_unique_critical hcrit hξ)
      letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) ξ
        (paperPotential f).contMDiff (level_regular_of_unique_critical hcrit hξ)
      letI : SigmaCompactSpace (LevelSetSpace (paperPotential f) ξ) :=
        (isClosed_eq (paperPotential f).contMDiff.continuous continuous_const).sigmaCompactSpace
      ∫ y : LevelSetSpace (paperPotential f) ξ,
          q y.1 * (Real.sqrt (normGradSqFun g (paperPotential f) y.1))⁻¹
          ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
            (M := LevelSetSpace (paperPotential f) ξ)
            (levelSetMetric (model 3) g (paperPotential f) ξ
              (paperPotential f).contMDiff (level_regular_of_unique_critical hcrit hξ))) ≤ B) :
    ∫ y in {y : M | c - t < paperPotential f y ∧ paperPotential f y ≤ c + t}, q y
        ∂(Integral.Measure.riemannianVolumeMeasure (I := model 3) (M := M) g) ≤ 2 * t * B := by
  have hfin := Integral.Measure.riemannianVolumeMeasure_isFiniteMeasureOnCompacts
    (I := model 3) (M := M) g
  set Φ : ℝ → ℝ := fun c' => ∫ y in {y : M | paperPotential f y ≤ c'}, q y
    ∂(Integral.Measure.riemannianVolumeMeasure (I := model 3) (M := M) g) with hΦ
  -- the derivative of `Φ` above the critical point
  have hd : ∀ ξ : ℝ, ∀ hξ : paperPotential f p < ξ,
      letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) ξ
        (paperPotential f).contMDiff (level_regular_of_unique_critical hcrit hξ)
      letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) ξ
        (paperPotential f).contMDiff (level_regular_of_unique_critical hcrit hξ)
      letI : SigmaCompactSpace (LevelSetSpace (paperPotential f) ξ) :=
        (isClosed_eq (paperPotential f).contMDiff.continuous continuous_const).sigmaCompactSpace
      HasDerivAt Φ (∫ y : LevelSetSpace (paperPotential f) ξ,
          q y.1 * (Real.sqrt (normGradSqFun g (paperPotential f) y.1))⁻¹
          ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
            (M := LevelSetSpace (paperPotential f) ξ)
            (levelSetMetric (model 3) g (paperPotential f) ξ
              (paperPotential f).contMDiff (level_regular_of_unique_critical hcrit hξ)))) ξ := by
    intro ξ hξ
    have hband : ∀ c' : ℝ, (paperPotential f p + ξ) / 2 ≤ c' → c' ≤ ξ + 1 →
        ∀ x : M, paperPotential f x = c' →
          ¬ IsCriticalPointAt (model 3) (paperPotential f) x :=
      fun c' h1 _ => level_regular_of_unique_critical hcrit (by linarith)
    exact sublevel_integral_hasDerivAt_level (model 3) g (paperPotential f) hq hband
      (steady_potential_sublevel_compact h (ξ + 1)) (by linarith) (by linarith)
  have hd' : ∀ ξ : ℝ, paperPotential f p < ξ → HasDerivAt Φ (deriv Φ ξ) ξ :=
    fun ξ hξ => (hd ξ hξ).differentiableAt.hasDerivAt
  -- the mean value theorem
  obtain ⟨ξ, hξm, hξd⟩ := exists_hasDerivAt_eq_slope Φ (deriv Φ) (by linarith : c - t < c + t)
    (fun y hy => (hd' y (by linarith [hy.1])).continuousAt.continuousWithinAt)
    (fun y hy => hd' y (by linarith [hy.1]))
  have hξ : paperPotential f p < ξ := by linarith [hξm.1]
  have hBξ : deriv Φ ξ ≤ B := by
    rw [(hd ξ hξ).deriv]
    exact hder ξ hξ hξm.1.le hξm.2.le
  have hdiff : Φ (c + t) - Φ (c - t) ≤ 2 * t * B := by
    have hne : c + t - (c - t) ≠ 0 := by
      have : (0 : ℝ) < c + t - (c - t) := by linarith
      exact this.ne'
    have e : Φ (c + t) - Φ (c - t) = deriv Φ ξ * (c + t - (c - t)) := by
      rw [hξd, div_mul_cancel₀ _ hne]
    rw [e]
    nlinarith
  -- the band as a difference of sublevels
  have hK := steady_potential_sublevel_compact h (c + t)
  have hK' := steady_potential_sublevel_compact h (c - t)
  have hF := (paperPotential f).contMDiff.continuous
  have hmeas : MeasurableSet {y : M | c - t < paperPotential f y ∧ paperPotential f y ≤ c + t} :=
    (isOpen_lt continuous_const hF).measurableSet.inter (isClosed_le hF continuous_const).measurableSet
  have hunion : {y : M | paperPotential f y ≤ c + t} =
      {y : M | paperPotential f y ≤ c - t} ∪
        {y : M | c - t < paperPotential f y ∧ paperPotential f y ≤ c + t} := by
    ext y
    simp only [Set.mem_ofPred_eq, Set.mem_union]
    constructor
    · intro hy
      by_cases h1 : paperPotential f y ≤ c - t
      · exact Or.inl h1
      · exact Or.inr ⟨lt_of_not_ge h1, hy⟩
    · rintro (h1 | ⟨_, h2⟩)
      · linarith
      · exact h2
  have hdisj : Disjoint {y : M | paperPotential f y ≤ c - t}
      {y : M | c - t < paperPotential f y ∧ paperPotential f y ≤ c + t} := by
    rw [Set.disjoint_left]
    intro y h1 h2
    have h1' : paperPotential f y ≤ c - t := h1
    have h2' := h2.1
    linarith
  have hint : IntegrableOn q {y : M | paperPotential f y ≤ c + t}
      (Integral.Measure.riemannianVolumeMeasure (I := model 3) (M := M) g) :=
    hq.continuous.continuousOn.integrableOn_compact hK
  have hsplit := setIntegral_union hdisj hmeas (hint.mono_set (by
      intro y hy
      have : paperPotential f y ≤ c - t := hy
      show paperPotential f y ≤ c + t
      linarith))
    (hint.mono_set (fun y hy => hy.2))
  rw [← hunion] at hsplit
  have e : ∫ y in {y : M | c - t < paperPotential f y ∧ paperPotential f y ≤ c + t}, q y
        ∂(Integral.Measure.riemannianVolumeMeasure (I := model 3) (M := M) g) =
      Φ (c + t) - Φ (c - t) := by
    simp only [hΦ]
    linarith
  rw [e]
  exact hdiff

/-- Proposition 2.13 of the paper from Lemma 2.10, up to `δ`: under `LevelGap`, for every
`δ ∈ (0, 1)`, `|R - C / u| ≤ K u^((-5 + δ) / 4)` wherever the shifted potential `u` is large. -/
theorem steady_scalar_pointwise_of_gap (h : SteadyNoncollapsed3 g f kappa) {C : ℝ}
    (hCpos : 0 < C)
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    (hgap : LevelGap g f C p hcrit) {δ : ℝ} (hδ : 0 < δ) (hδ1 : δ < 1) :
    ∃ a K : ℝ, ∀ x : M, a ≤ shiftedPotential f p x →
      |metricScalarAt g x - C / shiftedPotential f p x| ≤
        K * shiftedPotential f p x ^ ((-5 + δ) / 4) := by
  obtain ⟨aT, KT, _haT, hKT, hdev⟩ := steady_level_deviation_of_gap h hCpos hC hcrit hgap hδ hδ1
  obtain ⟨Ab, Kb, hAb, hKb, hball⟩ := steady_scalar_ball h hCpos hC hcrit
  obtain ⟨Av, c₀, hAv, hc₀, hvol⟩ := steady_ball_volume h hCpos hC hcrit
  obtain ⟨A₁, hA₁⟩ := steady_scalar_mul_potential_uniform_at_critical h hCpos hC hcrit
    (ε := C / 2) (by positivity)
  obtain ⟨p₀, hp₀, hmin0, -⟩ := steady_unique_potential_minimum h
  have hpp : p₀ = p := hcrit p₀ hp₀
  subst hpp
  have hFmin : ∀ y : M, paperPotential f p₀ ≤ paperPotential f y := by
    intro y
    by_cases hy : y = p₀
    · rw [hy]
    · exact (hmin0 y hy).le
  have hfin := Integral.Measure.riemannianVolumeMeasure_isFiniteMeasureOnCompacts
    (I := model 3) (M := M) g
  have hκ : 0 < kappa := h.kappa_pos
  have hsC := Real.sqrt_pos.mpr hCpos
  -- the smooth function `(R - C / u)²`
  set q : M → ℝ := fun y => (metricScalarAt g y -
    C / (paperPotential f y + 1 - paperPotential f p₀)) ^ 2 with hqdef
  have hupos : ∀ y : M, 0 < paperPotential f y + 1 - paperPotential f p₀ := fun y => by
    linarith [hFmin y]
  have hq : ContMDiff (model 3) 𝓘(ℝ, ℝ) ∞ q := by
    have hu : ContMDiff (model 3) 𝓘(ℝ, ℝ) ∞
        (fun y : M => paperPotential f y + 1 - paperPotential f p₀) :=
      ((paperPotential f).contMDiff.add contMDiff_const).sub contMDiff_const
    exact ((metricScalar_smooth g).sub (contMDiff_const.div₀ hu (fun y => (hupos y).ne'))).pow 2
  -- the constants
  set cm : ℝ := min (Real.sqrt c₀) (1 / (8 * Real.sqrt C)) with hcm
  have hcm0 : 0 < cm := lt_min (Real.sqrt_pos.mpr hc₀) (by positivity)
  set θ : ℝ := min (min (1 / (4 * Kb)) (cm / (4 * C))) (1 / (8 * C * Real.sqrt C)) with hθ
  have hθ0 : 0 < θ := lt_min (lt_min (by positivity) (by positivity)) (by positivity)
  have hθ1 : θ ≤ 1 / (4 * Kb) := (min_le_left _ _).trans (min_le_left _ _)
  have hθ2 : θ ≤ cm / (4 * C) := (min_le_left _ _).trans (min_le_right _ _)
  have hθ3 : θ ≤ 1 / (8 * C * Real.sqrt C) := min_le_right _ _
  set X : ℝ := max (aT + 1 - paperPotential f p₀) 0 with hX
  refine ⟨max (max (max Ab Av) A₁) (max 2 (2 * X)),
    (64 * Real.sqrt C * KT / (kappa * θ ^ 2)) ^ (1 / 4 : ℝ), fun x hx => ?_⟩
  have hxb : Ab ≤ shiftedPotential f p₀ x :=
    (((le_max_left _ _).trans (le_max_left _ _)).trans (le_max_left _ _)).trans hx
  have hxv : Av ≤ shiftedPotential f p₀ x :=
    (((le_max_right _ _).trans (le_max_left _ _)).trans (le_max_left _ _)).trans hx
  have hxA : A₁ ≤ shiftedPotential f p₀ x :=
    ((le_max_right _ _).trans (le_max_left _ _)).trans hx
  have hx2 : 2 ≤ shiftedPotential f p₀ x :=
    ((le_max_left _ _).trans (le_max_right _ _)).trans hx
  have hxX : 2 * X ≤ shiftedPotential f p₀ x :=
    ((le_max_right _ _).trans (le_max_right _ _)).trans hx
  set u : ℝ := shiftedPotential f p₀ x with hudef
  have hu_eq : u = paperPotential f x + 1 - paperPotential f p₀ := by
    rw [hudef, shiftedPotential_apply]
    ring
  have hu0 : 0 < u := by linarith
  have hsu := Real.sqrt_pos.mpr hu0
  have hsuu : Real.sqrt u ≤ u := by
    have := Real.mul_self_sqrt hu0.le
    have h1 : 1 ≤ Real.sqrt u := Real.one_le_sqrt.mpr (by linarith)
    nlinarith
  set ε : ℝ := |metricScalarAt g x - C / u| with hεdef
  have hKroot : 0 ≤ (64 * Real.sqrt C * KT / (kappa * θ ^ 2)) ^ (1 / 4 : ℝ) :=
    Real.rpow_nonneg (by positivity) _
  rcases (abs_nonneg (metricScalarAt g x - C / u)).eq_or_lt with hε0 | hε0
  · have hε00 : ε = 0 := by rw [hεdef]; exact hε0.symm
    rw [hε00]
    exact mul_nonneg hKroot (Real.rpow_nonneg hu0.le _)
  have hune : u ≠ 0 := hu0.ne'
  have hCne : C ≠ 0 := hCpos.ne'
  have hsune : Real.sqrt u ≠ 0 := hsu.ne'
  have hsCne : Real.sqrt C ≠ 0 := hsC.ne'
  -- the size of `ε`
  have hRx : metricScalarAt g x ≤ 3 * C / (2 * u) := by
    have hb := (abs_le.mp (hA₁ x hxA)).2
    rw [le_div_iff₀ (by positivity)]
    linarith
  have hεu : ε ≤ 4 * C / u := by
    have hR0 := (steady_scalar_positive h x).le
    have hCu : 0 < C / u := by positivity
    have e1 : 3 * C / (2 * u) = 3 / 2 * (C / u) := by ring
    have e2 : 4 * C / u = 4 * (C / u) := by ring
    rw [e1] at hRx
    rw [hεdef, abs_le, e2]
    constructor <;> linarith
  -- the radius
  set ρ : ℝ := θ * ε * (u * Real.sqrt u) with hρdef
  have hρ0 : 0 < ρ := by rw [hρdef]; positivity
  have hρcm : ρ ≤ cm * Real.sqrt u := by
    calc ρ = θ * ε * (u * Real.sqrt u) := rfl
      _ ≤ cm / (4 * C) * (4 * C / u) * (u * Real.sqrt u) := by
          apply mul_le_mul_of_nonneg_right _ (by positivity)
          exact mul_le_mul hθ2 hεu hε0.le (by positivity)
      _ = cm * Real.sqrt u := by field_simp
  have hρ2 : ρ ^ 2 ≤ c₀ * u := by
    have h1 : cm ≤ Real.sqrt c₀ := min_le_left _ _
    have h2 : ρ ≤ Real.sqrt c₀ * Real.sqrt u :=
      hρcm.trans (mul_le_mul_of_nonneg_right h1 hsu.le)
    calc ρ ^ 2 ≤ (Real.sqrt c₀ * Real.sqrt u) ^ 2 := pow_le_pow_left₀ hρ0.le h2 2
      _ = c₀ * u := by rw [mul_pow, Real.sq_sqrt hc₀.le, Real.sq_sqrt hu0.le]
  have hρt : Real.sqrt C * ρ ≤ u / 8 := by
    have h1 : cm ≤ 1 / (8 * Real.sqrt C) := min_le_right _ _
    calc Real.sqrt C * ρ ≤ Real.sqrt C * (1 / (8 * Real.sqrt C) * Real.sqrt u) :=
          mul_le_mul_of_nonneg_left (hρcm.trans (mul_le_mul_of_nonneg_right h1 hsu.le))
            hsC.le
      _ = Real.sqrt u / 8 := by field_simp
      _ ≤ u / 8 := by linarith
  set t : ℝ := Real.sqrt C * ρ with htdef
  have ht0 : 0 < t := by rw [htdef]; positivity
  -- on the ball `(R - C / u)² ≥ ε² / 4`, and the ball lies in the band
  have hon : ∀ y : M, riemannianEDistOf g x y < ENNReal.ofReal ρ →
      ε ^ 2 / 4 ≤ q y ∧ paperPotential f x - 2 * t < paperPotential f y ∧
        paperPotential f y ≤ paperPotential f x + 2 * t := by
    intro y hy
    obtain ⟨_, hRy⟩ := hball x y ρ hxb (by linarith) hy
    have hFy := steady_potential_ball h hC x y hy
    have hFy' := abs_le.mp hFy
    have hRb : Kb * ρ / (u * Real.sqrt u) ≤ ε / 4 := by
      have e : Kb * ρ / (u * Real.sqrt u) = Kb * θ * ε := by
        rw [hρdef]
        field_simp
      rw [e]
      have := mul_le_mul_of_nonneg_left hθ1 hKb.le
      have h2 : Kb * (1 / (4 * Kb)) = 1 / 4 := by
        rw [mul_one_div, div_eq_div_iff (by positivity) (by norm_num)]
        ring
      nlinarith
    have huy : u / 2 ≤ paperPotential f y + 1 - paperPotential f p₀ := by
      rw [hu_eq] at hρt ⊢
      linarith
    have huy0 : 0 < paperPotential f y + 1 - paperPotential f p₀ := hupos y
    have hCdiff : |C / (paperPotential f y + 1 - paperPotential f p₀) - C / u| ≤ ε / 4 := by
      have e : C / (paperPotential f y + 1 - paperPotential f p₀) - C / u =
          C * (u - (paperPotential f y + 1 - paperPotential f p₀)) /
            ((paperPotential f y + 1 - paperPotential f p₀) * u) := by
        rw [div_sub_div _ _ huy0.ne' hu0.ne']
        ring
      have e' : u - (paperPotential f y + 1 - paperPotential f p₀) =
          paperPotential f x - paperPotential f y := by
        rw [hu_eq]
        ring
      rw [e, e', abs_div, abs_mul, abs_of_pos hCpos, abs_of_pos (mul_pos huy0 hu0), abs_sub_comm]
      have h1 : C * |paperPotential f y - paperPotential f x| ≤ C * t :=
        mul_le_mul_of_nonneg_left hFy hCpos.le
      have h2 : u / 2 * u ≤ (paperPotential f y + 1 - paperPotential f p₀) * u :=
        mul_le_mul_of_nonneg_right huy hu0.le
      have h3 : C * |paperPotential f y - paperPotential f x| /
          ((paperPotential f y + 1 - paperPotential f p₀) * u) ≤ C * t / (u / 2 * u) :=
        div_le_div₀ (by positivity) h1 (by positivity) h2
      have h4 : C * t / (u / 2 * u) ≤ ε / 4 := by
        rw [div_le_iff₀ (by positivity)]
        have hθ' : 8 * C * Real.sqrt C * θ ≤ 1 := by
          have := mul_le_mul_of_nonneg_left hθ3 (by positivity : (0 : ℝ) ≤ 8 * C * Real.sqrt C)
          have e3 : 8 * C * Real.sqrt C * (1 / (8 * C * Real.sqrt C)) = 1 :=
            mul_one_div_cancel (by positivity)
          linarith
        have hεuu : 0 ≤ ε * u * Real.sqrt u := by positivity
        have hεu2 : ε * u * Real.sqrt u ≤ ε * u * u :=
          mul_le_mul_of_nonneg_left hsuu (by positivity)
        calc C * t = (8 * C * Real.sqrt C * θ) * (ε * u * Real.sqrt u) / 8 := by
              rw [htdef, hρdef]
              ring
          _ ≤ 1 * (ε * u * Real.sqrt u) / 8 :=
              div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_right hθ' hεuu) (by norm_num)
          _ ≤ ε * u * u / 8 := div_le_div_of_nonneg_right (by linarith) (by norm_num)
          _ = ε / 4 * (u / 2 * u) := by ring
      linarith
    refine ⟨?_, by linarith [hFy'.1], by linarith [hFy'.2]⟩
    -- `|ψ(y)| ≥ ε / 2`
    have hψ : ε / 2 ≤ |metricScalarAt g y - C / (paperPotential f y + 1 - paperPotential f p₀)| := by
      have htri : |metricScalarAt g x - C / u| ≤
          |metricScalarAt g y - C / (paperPotential f y + 1 - paperPotential f p₀)| +
            |metricScalarAt g y - metricScalarAt g x| +
            |C / (paperPotential f y + 1 - paperPotential f p₀) - C / u| := by
        have e : metricScalarAt g x - C / u =
            (metricScalarAt g y - C / (paperPotential f y + 1 - paperPotential f p₀)) -
              (metricScalarAt g y - metricScalarAt g x) +
              (C / (paperPotential f y + 1 - paperPotential f p₀) - C / u) := by ring
        rw [e]
        exact (abs_add_le _ _).trans (add_le_add (abs_sub _ _) le_rfl)
      rw [← hεdef] at htri
      linarith
    have hsq := pow_le_pow_left₀ (by positivity) hψ 2
    rw [sq_abs] at hsq
    calc ε ^ 2 / 4 = (ε / 2) ^ 2 := by ring
      _ ≤ q y := hsq
  -- the measure of the ball and the band
  have hband_sub : paperPotential f p₀ < paperPotential f x - 2 * t := by
    rw [hu_eq] at hρt hx2
    linarith
  set band : Set M := {y : M | paperPotential f x - 2 * t < paperPotential f y ∧
    paperPotential f y ≤ paperPotential f x + 2 * t} with hband
  set S : Set M := {y : M | ε ^ 2 / 4 ≤ q y} with hS
  have hSmeas : MeasurableSet S := (isClosed_le continuous_const hq.continuous).measurableSet
  have hballsub : metricBall g x ρ ⊆ S ∩ band := by
    intro y hy
    have hy' : riemannianEDistOf g x y < ENNReal.ofReal ρ := hy
    obtain ⟨h1, h2, h3⟩ := hon y hy'
    exact ⟨h1, h2, h3⟩
  have hKc := steady_potential_sublevel_compact h (paperPotential f x + 2 * t)
  have hSbfin : Integral.Measure.riemannianVolumeMeasure (model 3) M g (S ∩ band) ≠ ⊤ :=
    (lt_of_le_of_lt (measure_mono (fun y hy => hy.2.2)) hKc.measure_lt_top).ne
  have hv := hvol x ρ hxv hρ0 (by linarith) hρ2
  have hvb : ENNReal.ofReal kappa * ENNReal.ofReal ρ ^ 3 ≤
      Integral.Measure.riemannianVolumeMeasure (model 3) M g (S ∩ band) :=
    hv.trans (measure_mono hballsub)
  have hκρ : kappa * ρ ^ 3 ≤
      (Integral.Measure.riemannianVolumeMeasure (model 3) M g (S ∩ band)).toReal := by
    have := ENNReal.toReal_mono hSbfin hvb
    rwa [ENNReal.toReal_mul, ENNReal.toReal_ofReal hκ.le, ENNReal.toReal_pow,
      ENNReal.toReal_ofReal hρ0.le] at this
  -- Markov's inequality on the band
  have hintband : Integrable q ((Integral.Measure.riemannianVolumeMeasure (model 3) M g).restrict
      band) :=
    (hq.continuous.continuousOn.integrableOn_compact hKc).mono_set (fun y hy => hy.2)
  have hmk := mul_meas_ge_le_integral_of_nonneg
    (μ := (Integral.Measure.riemannianVolumeMeasure (model 3) M g).restrict band)
    (Filter.Eventually.of_forall (fun y => sq_nonneg _)) hintband (ε ^ 2 / 4)
  rw [measureReal_def, Measure.restrict_apply hSmeas] at hmk
  -- the band integral
  have hbandint := steady_band_integral_bound h hcrit hq (c := paperPotential f x)
    (t := 2 * t) (B := KT * (4 * u ^ (-2 + δ))) (by positivity) hband_sub (fun ξ hξ h1 h2 => by
      have hξu : u / 2 ≤ ξ + 1 - paperPotential f p₀ := by
        rw [hu_eq] at hρt ⊢
        linarith
      have hξa : aT ≤ ξ := by
        have : aT + 1 - paperPotential f p₀ ≤ X := le_max_left _ _
        rw [hu_eq] at hρt hxX
        linarith
      have hdξ := hdev ξ hξ hξa
      have hsh := rpow_neg_shift_real (δ := δ) hu0 hξu hδ.le (by linarith)
      exact hdξ.trans (mul_le_mul_of_nonneg_left hsh hKT))
  have hmain : ε ^ 2 / 4 * (kappa * ρ ^ 3) ≤
      2 * (2 * (Real.sqrt C * ρ)) * (KT * (4 * u ^ (-2 + δ))) := by
    have h1 : ε ^ 2 / 4 * (kappa * ρ ^ 3) ≤ ε ^ 2 / 4 *
        (Integral.Measure.riemannianVolumeMeasure (model 3) M g (S ∩ band)).toReal :=
      mul_le_mul_of_nonneg_left hκρ (by positivity)
    have h2 : (S ∩ band) = S ∩ band := rfl
    calc ε ^ 2 / 4 * (kappa * ρ ^ 3) ≤ _ := h1
      _ ≤ ∫ y in band, q y ∂(Integral.Measure.riemannianVolumeMeasure (model 3) M g) := hmk
      _ ≤ 2 * (2 * t) * (KT * (4 * u ^ (-2 + δ))) := hbandint
      _ = 2 * (2 * (Real.sqrt C * ρ)) * (KT * (4 * u ^ (-2 + δ))) := by rw [htdef]
  have h4 := pointwise_real hε0 hκ hθ0 hu0 hρdef hmain
  have h5 := root_bound_real hε0.le (by positivity) hu0 h4
  exact h5

end BryantVerification.Roundness
