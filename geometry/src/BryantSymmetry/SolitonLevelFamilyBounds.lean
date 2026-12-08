import BryantSymmetry.SolitonLevelDerivativeBounds
import BryantSymmetry.InterpolatedRates
import BryantSymmetry.EvolvingFamilyBounds
import BryantSymmetry.SolitonLevelUmbilic
import BryantSymmetry.SolitonLevelCurvature

/-!
# The bounds of the rescaled level metrics of the soliton under `LevelGap`

This closes hypothesis (1) of Part 77 (`levelRotationFields_of_family_bounds`), the analytic
content of Proposition 3.1 of [Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264), up
to the roundness estimate `LevelGap` of Lemma 2.10.

* Order zero (`levelDerivTensor_tangent_bound`, `levelFamily_order_zero_bound`): under
  `LevelGap` the pointwise estimates of Parts 40 and 53 give
  `|T(v, w)| ≤ K u^((-5 + δ)/4) |v| |w|` for the ambient tensor
  `T = 2 Ric / |∇F|² - g / u` on vectors tangent to the levels, hence
  `|h_s|_{γ_s} ≤ A u_s^((-5 + δ)/4)` for the derivative `h_s = ∂_s γ_s` of the rescaled level
  metrics (equation (7) of the paper).
* All orders (Part 85): `|∇_{γ_s}^a h_s|_{γ_s} ≤ C_a / u_s` (equation (8)).
* Interpolation on the compact level (`InterpolatedRates`): integrable rates in all orders and
  the rate `s^(-9/8)` in the orders `0, 1` (with `δ = 1/5`).
* The evolving bounds of Part 80 (`family_bounds_of_evolving`) then give, for every reference
  metric on the level: all covariant derivatives of `γ_s` are bounded, `γ_s` is bounded below,
  and the orders `0, 1` converge with the rate `s^(-1/8)` (`levelFamily_bounds_of_gap`).
* With the accepted `levelRotationFields_of_gap_family_bounds` (Parts 77-78) the approximate
  rotation fields of Proposition 3.1 follow from `LevelGap` and the derivative bound of the
  lifted fields alone (`levelRotationFields_of_gap`).
-/

set_option autoImplicit false
noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.LevelLift
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Analysis.ODE DifferentialGeometry.Topology.Morse
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
open DifferentialGeometry.PDE.RicciFlow
open DifferentialGeometry.CheegerGromovCompactness DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Tensor.RSTensor DifferentialGeometry.Geometry.Tensor
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
open BryantVerification.Roundness BryantVerification.LevelGeometry BryantVerification.MetricLimit
open BryantVerification.TensorPullback BryantVerification.Interpolation
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

/-- The real inequality behind the rate of order zero: with `N = C - R ≥ c₀ > 0`,
`|R - C/u| ≤ K₂ u^((-5+δ)/4)`, `R ≤ 2C/u` and `N |Ric - (R/2) G| ≤ K₁ u^(-3/2) P`,
`|2 Ric / N - G / u| ≤ K u^((-5+δ)/4) P`. -/
theorem tangent_bound_real {C R N u c₀ K₁ K₂ δ Ric G P : ℝ} (hc₀ : 0 < c₀) (hN : c₀ ≤ N)
    (hNeq : N = C - R) (hu : 1 ≤ u) (hR0 : 0 < R) (hC : 0 < C) (hδ : 0 < δ) (hδ1 : δ < 1)
    (hK₁ : 0 ≤ K₁) (hP : 0 ≤ P) (hG : |G| ≤ P)
    (hR : |R - C / u| ≤ K₂ * u ^ ((-5 + δ) / 4)) (hR2 : R ≤ 2 * C / u)
    (hric : N * |Ric - R / 2 * G| ≤ K₁ * u ^ (-(3 / 2 : ℝ)) * P) :
    |2 * (1 / N * Ric) - u⁻¹ * G| ≤
      (2 * K₁ / c₀ ^ 2 + (|K₂| + 2 * C) / c₀) * u ^ ((-5 + δ) / 4) * P := by
  have hN0 : 0 < N := lt_of_lt_of_le hc₀ hN
  have hu0 : 0 < u := by linarith
  have hNne : N ≠ 0 := hN0.ne'
  have hune : u ≠ 0 := hu0.ne'
  have hcne : c₀ ≠ 0 := hc₀.ne'
  set Ee : ℝ := u ^ ((-5 + δ) / 4) with hEe
  have hE0 : 0 < Ee := Real.rpow_pos_of_pos hu0 _
  have h32 : u ^ (-(3 / 2 : ℝ)) ≤ Ee := Real.rpow_le_rpow_of_exponent_le hu (by linarith)
  have hu2 : 1 / u ^ 2 ≤ Ee := by
    have h2 : u ^ (-(2 : ℝ)) ≤ Ee := Real.rpow_le_rpow_of_exponent_le hu (by linarith)
    have e : u ^ (-(2 : ℝ)) = 1 / u ^ 2 := by
      rw [Real.rpow_neg hu0.le]
      norm_num
    rwa [e] at h2
  have hinvN : 1 / N ≤ 1 / c₀ := one_div_le_one_div_of_le hc₀ hN
  have hinvN0 : 0 < 1 / N := one_div_pos.mpr hN0
  have hsplit : 2 * (1 / N * Ric) - u⁻¹ * G =
      2 * (1 / N) * (Ric - R / 2 * G) + (R * u - N) * (1 / N) * (1 / u) * G := by
    field_simp
    ring
  -- the first term
  have hX : |Ric - R / 2 * G| ≤ K₁ * Ee * P * (1 / c₀) := by
    have h1 : |Ric - R / 2 * G| = N * |Ric - R / 2 * G| * (1 / N) := by
      field_simp
    have h2 : N * |Ric - R / 2 * G| ≤ K₁ * Ee * P :=
      hric.trans (mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left h32 hK₁) hP)
    have h3 : 0 ≤ K₁ * Ee * P := mul_nonneg (mul_nonneg hK₁ hE0.le) hP
    rw [h1]
    exact mul_le_mul h2 hinvN hinvN0.le h3
  have ht1 : |2 * (1 / N) * (Ric - R / 2 * G)| ≤ 2 * K₁ / c₀ ^ 2 * Ee * P := by
    rw [abs_mul, abs_of_pos (by positivity : (0 : ℝ) < 2 * (1 / N))]
    have h4 : 2 * (1 / N) * |Ric - R / 2 * G| ≤ 2 * (1 / c₀) * (K₁ * Ee * P * (1 / c₀)) :=
      mul_le_mul (mul_le_mul_of_nonneg_left hinvN (by norm_num)) hX (abs_nonneg _)
        (by positivity)
    refine h4.trans_eq ?_
    field_simp
  -- the second term
  have hRu : |R * u - C| ≤ u * (|K₂| * Ee) := by
    have h1 : R * u - C = u * (R - C / u) := by
      field_simp
    rw [h1, abs_mul, abs_of_pos hu0]
    exact mul_le_mul_of_nonneg_left
      (hR.trans (mul_le_mul_of_nonneg_right (le_abs_self K₂) hE0.le)) hu0.le
  have hnum : |R * u - N| ≤ u * (|K₂| * Ee) + 2 * C / u := by
    have h1 : R * u - N = (R * u - C) + R := by rw [hNeq]; ring
    rw [h1]
    refine (abs_add_le _ _).trans (add_le_add hRu ?_)
    rw [abs_of_pos hR0]
    exact hR2
  have hnum0 : 0 ≤ u * (|K₂| * Ee) + 2 * C / u := (abs_nonneg _).trans hnum
  have ht2 : |(R * u - N) * (1 / N) * (1 / u) * G| ≤ (|K₂| + 2 * C) / c₀ * Ee * P := by
    rw [abs_mul, abs_mul, abs_mul, abs_of_pos hinvN0, abs_of_pos (one_div_pos.mpr hu0)]
    have h5 : |R * u - N| * (1 / N) ≤ (u * (|K₂| * Ee) + 2 * C / u) * (1 / c₀) :=
      mul_le_mul hnum hinvN hinvN0.le hnum0
    have h6 : |R * u - N| * (1 / N) * (1 / u) * |G| ≤
        (u * (|K₂| * Ee) + 2 * C / u) * (1 / c₀) * (1 / u) * P :=
      mul_le_mul (mul_le_mul_of_nonneg_right h5 (one_div_pos.mpr hu0).le) hG (abs_nonneg _)
        (by positivity)
    refine h6.trans ?_
    have h7 : (u * (|K₂| * Ee) + 2 * C / u) * (1 / c₀) * (1 / u) =
        |K₂| / c₀ * Ee + 2 * C / c₀ * (1 / u ^ 2) := by
      field_simp
    have h8 : 2 * C / c₀ * (1 / u ^ 2) ≤ 2 * C / c₀ * Ee :=
      mul_le_mul_of_nonneg_left hu2 (by positivity)
    rw [h7]
    have h9 : |K₂| / c₀ * Ee + 2 * C / c₀ * (1 / u ^ 2) ≤ (|K₂| + 2 * C) / c₀ * Ee := by
      have : (|K₂| + 2 * C) / c₀ * Ee = |K₂| / c₀ * Ee + 2 * C / c₀ * Ee := by ring
      rw [this]
      linarith
    exact mul_le_mul_of_nonneg_right h9 hP
  rw [hsplit]
  refine (abs_add_le _ _).trans ((add_le_add ht1 ht2).trans_eq ?_)
  ring

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯}

omit [T2Space M] in
/-- The tangent vectors of a surface in a level of the potential are orthogonal to the
gradient. -/
theorem level_tangent_orthogonal {N : Type*} [TopologicalSpace N] [ChartedSpace (MorseModel 2) N]
    [IsManifold 𝓘(ℝ, MorseModel 2) ∞ N] {ι : N → M}
    (hι : ContMDiff 𝓘(ℝ, MorseModel 2) (model 3) ∞ ι) {c : ℝ}
    (hlevel : ∀ z : N, paperPotential f (ι z) = c) (y : N)
    (v : TangentSpace 𝓘(ℝ, MorseModel 2) y) :
    g.inner (ι y) (gradFun g (paperPotential f) (ι y))
      (mfderiv 𝓘(ℝ, MorseModel 2) (model 3) ι y v) = 0 := by
  have hcomp : (paperPotential f : M → ℝ) ∘ ι = fun _ : N => c := funext hlevel
  rw [inner_gradFun]
  change mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f) (ι y)
    (mfderiv 𝓘(ℝ, MorseModel 2) (model 3) ι y v) = 0
  rw [← ContinuousLinearMap.comp_apply,
    ← mfderiv_comp y ((paperPotential f).contMDiff.mdifferentiable (by simp) _)
      (hι.mdifferentiable (by simp) _), hcomp]
  simp

/-- **The rate of order zero of the ambient tensor on the levels** under `LevelGap`:
`|T(v, w)| ≤ K u^((-5 + δ)/4) |v| |w|` for `v, w` tangent to the level, far out. -/
theorem levelDerivTensor_tangent_bound [SigmaCompactSpace M] {kappa : ℝ}
    (h : SteadyNoncollapsed3 g f kappa) {C : ℝ} (hCpos : 0 < C)
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    (hgap : LevelGap g f C p hcrit) {a₀ a₁ : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁)
    (hu : ∀ x : M, 1 ≤ shiftedPotential f p x) {c₀ : ℝ} (hc₀ : 0 < c₀)
    (hlow : ∀ x : M, a₁ ≤ paperPotential f x → c₀ ≤ normGradSqFun g (paperPotential f) x)
    {δ : ℝ} (hδ : 0 < δ) (hδ1 : δ < 1) :
    ∃ a K : ℝ, 0 ≤ K ∧ ∀ x : M, a₁ ≤ paperPotential f x → a ≤ shiftedPotential f p x →
      ∀ v w : TangentSpace (model 3) x,
        g.inner x (gradFun g (paperPotential f) x) v = 0 →
        g.inner x (gradFun g (paperPotential f) x) w = 0 →
        |levelDerivTensor (g := g) hcrit hp h01 hu x ![v, w]| ≤
          K * shiftedPotential f p x ^ ((-5 + δ) / 4) *
            (Real.sqrt (g.inner x v v) * Real.sqrt (g.inner x w w)) := by
  obtain ⟨a, K₁, K₂, _ha4, hK₁, hin⟩ := steady_umbilic_inputs_of_gap h hCpos hC hcrit hgap hδ hδ1
  refine ⟨a, 2 * K₁ / c₀ ^ 2 + (|K₂| + 2 * C) / c₀, by positivity, fun x hx hxa v w hv hw => ?_⟩
  obtain ⟨hR, hR2, hric⟩ := hin x hxa
  have hNeq : normGradSqFun g (paperPotential f) x = C - metricScalarAt g x := by
    have h1 := hC x
    change metricScalarAt g x + normGradSqFun g (paperPotential f) x = C at h1
    linarith
  rw [levelDerivTensor_pair, transportCoeff_eq_inv h01 hx]
  exact tangent_bound_real hc₀ (hlow x hx) hNeq (hu x) (steady_scalar_positive h x) hCpos hδ hδ1
    hK₁ (mul_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)) (abs_metric_inner_le g x v w) hR
    hR2 (hric v w hv hw)

/-- **Equation (7) of Section 3 under `LevelGap`**: the derivative of the rescaled level metrics
satisfies `|ι_s^* T / (c u_s)|_{γ_s} ≤ A u_s^((-5 + δ)/4)` far out. -/
theorem levelFamily_order_zero_bound [SigmaCompactSpace M] {kappa : ℝ}
    (h : SteadyNoncollapsed3 g f kappa) {C : ℝ} (hCpos : 0 < C)
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    (hgap : LevelGap g f C p hcrit)
    {a₀ a₁ r : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) (har : a₁ < r)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧
      IsMIntegralCurve γ (fun y : M ↦ transportSection (g := g) hcrit hp h01 y))
    (hreg : ∀ x : M, paperPotential f x = r →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x)
    {c : ℝ} (hc0 : 0 < c) (hu : ∀ x : M, 1 ≤ shiftedPotential f p x) {c₀ : ℝ} (hc₀ : 0 < c₀)
    (hlow : ∀ x : M, a₁ ≤ paperPotential f x → c₀ ≤ normGradSqFun g (paperPotential f) x)
    {δ : ℝ} (hδ : 0 < δ) (hδ1 : δ < 1) :
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    ∃ a A : ℝ, 0 ≤ A ∧ ∀ s : ℝ, 0 ≤ s → a ≤ r + s + (1 - paperPotential f p) →
      ∀ y : LevelSetSpace (paperPotential f) r,
        tensor02CovDerivNormWith (I := 𝓘(ℝ, MorseModel 2)) 0
            ((1 / (c * (r + s + (1 - paperPotential f p)))) •
              pullbackTensorField
                (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s)
                (iota_smooth (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
                  (paperPotential f).contMDiff hreg s)
                (levelDerivTensor (g := g) hcrit hp h01 hu))
            (levelFamily g f hcrit hp h01 hc r hreg hc0 s)
            (levelFamily g f hcrit hp h01 hc r hreg hc0 s) y ≤
          A * (r + s + (1 - paperPotential f p)) ^ ((-5 + δ) / 4) := by
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  let _ : NeZero (Module.finrank ℝ (MorseModel 2)) := ⟨by simp [MorseModel]⟩
  obtain ⟨a, K, hK, hT⟩ := levelDerivTensor_tangent_bound h hCpos hC hcrit hgap hp h01 hu hc₀ hlow
    hδ hδ1
  refine ⟨a, Real.sqrt ((Module.finrank ℝ (MorseModel 2) : ℝ) ^ 2) * K, by positivity,
    fun s hs hsa y => ?_⟩
  set us : ℝ := r + s + (1 - paperPotential f p) with hus
  have hus1 : 1 < us := by
    rw [hus]
    linarith
  have hus0 : 0 < us := by linarith
  have hlam : 0 < 1 / (c * us) := by positivity
  have hs' : a₁ < r + s := by linarith
  have hlevel := iota_level (g := g) hcrit hp h01 har hc hs'
  have hγ : levelFamily g f hcrit hp h01 hc r hreg hc0 s =
      scaleMetric (1 / (c * us)) hlam
        (levelMetric g (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
          (paperPotential f).contMDiff hreg s) := by
    have h1 : 1 / (c * levelScale f p r s) = 1 / (c * us) := by
      rw [show levelScale f p r s = us from max_eq_right hus1.le]
    exact scaleMetric_congr _ hlam h1 _
  rw [hγ, tensor02CovDerivNormWith_scale _ _ hlam 0 y, pow_zero, Real.sqrt_one, one_mul]
  have hueq : shiftedPotential f p
      (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y) = us := by
    rw [shiftedPotential_apply, hlevel y]
  unfold tensor02CovDerivNormWith
  rw [tensor02_cov_deriv_eq_cov_deriv_of_field]
  change Real.sqrt (normSq0S
    (levelMetric g (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
      (paperPotential f).contMDiff hreg s) y 2
    ((pullbackTensorField
      (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s)
      (iota_smooth (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
        (paperPotential f).contMDiff hreg s)
      (levelDerivTensor (g := g) hcrit hp h01 hu)) y)) ≤ _
  have hKE : 0 ≤ K * us ^ ((-5 + δ) / 4) := mul_nonneg hK (Real.rpow_nonneg hus0.le _)
  refine (sqrt_normSq0S_le_of_unit_bound _ y _ hKE (fun m hm => ?_)).trans_eq (by ring)
  rw [pullbackTensorField_apply]
  have hsl : (fun j : Fin 2 => mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
      (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y (m j)) =
      ![mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
          (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y (m 0),
        mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
          (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s) y (m 1)] := by
    funext i
    fin_cases i <;> rfl
  have hιs := iota_smooth (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
    (paperPotential f).contMDiff hreg s
  have hb := hT _ (by rw [hlevel y]; exact hs'.le) (by rw [hueq]; exact hsa) _ _
    (level_tangent_orthogonal (g := g) hιs hlevel y (m 0))
    (level_tangent_orthogonal (g := g) hιs hlevel y (m 1))
  rw [hueq,
    ← levelMetric_inner g (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
      (paperPotential f).contMDiff hreg s y (m 0) (m 0),
    ← levelMetric_inner g (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
      (paperPotential f).contMDiff hreg s y (m 1) (m 1),
    hm 0, hm 1, Real.sqrt_one, mul_one, mul_one] at hb
  rw [hsl]
  exact hb

/-- **The bounds of the rescaled level metrics under `LevelGap`**: hypothesis (1) of Part 77.
For the rescaled level metrics `γ_s = G_s / (c u_s)` of a compact level and every reference
metric, for `s` beyond some `S`: all covariant derivatives of `γ_s` are bounded, `γ_s` is
bounded below, and the orders `0, 1` converge with the rate `s^(-1/8)`. -/
theorem levelFamily_bounds_of_gap [SigmaCompactSpace M] {kappa : ℝ}
    (h : SteadyNoncollapsed3 g f kappa) {C : ℝ} (hCpos : 0 < C)
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    (hgap : LevelGap g f C p hcrit)
    {a₀ a₁ r : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) (har : a₁ < r)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧
      IsMIntegralCurve γ (fun y : M ↦ transportSection (g := g) hcrit hp h01 y))
    (hreg : ∀ x : M, paperPotential f x = r →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x)
    [CompactSpace (LevelSetSpace (paperPotential f) r)]
    {c : ℝ} (hc0 : 0 < c) {c₀ : ℝ} (hc₀ : 0 < c₀)
    (hlow : ∀ x : M, a₁ ≤ paperPotential f x → c₀ ≤ normGradSqFun g (paperPotential f) x) :
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    ∃ S : ℝ, 1 ≤ S ∧ ∀ s₀ : ℝ, S ≤ s₀ →
      ∀ gRef : SmoothRiemannianMetric 𝓘(ℝ, MorseModel 2) (LevelSetSpace (paperPotential f) r),
        (∀ q : ℕ, ∃ B : ℝ, ∀ s, s₀ ≤ s → ∀ y : LevelSetSpace (paperPotential f) r,
          metricCovDerivNorm q (levelFamily g f hcrit hp h01 hc r hreg hc0 s) gRef y ≤ B) ∧
        (∃ c' : ℝ, 0 < c' ∧ ∀ s, s₀ ≤ s → ∀ (y : LevelSetSpace (paperPotential f) r)
          (v : TangentSpace 𝓘(ℝ, MorseModel 2) y),
          c' * gRef.inner y v v ≤ (levelFamily g f hcrit hp h01 hc r hreg hc0 s).inner y v v) ∧
        (∃ A : ℝ, ∀ a : ℕ, a ≤ 1 → ∀ s t, s₀ ≤ s → s ≤ t →
          ∀ y : LevelSetSpace (paperPotential f) r,
            metricDerivNorm a (levelFamily g f hcrit hp h01 hc r hreg hc0 s)
              (levelFamily g f hcrit hp h01 hc r hreg hc0 t) gRef y ≤
                A * s ^ (-(1 / 8 : ℝ))) := by
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  let _ : NeZero (Module.finrank ℝ (MorseModel 2)) := ⟨by simp [MorseModel]⟩
  obtain ⟨hu, hRic, B, hB⟩ := steady_decay_inputs h hcrit
  obtain ⟨h', _hval, heq, hd, hcn⟩ :=
    levelFamily_evolving_data (g := g) hcrit hp h01 hc r hreg hc0
  -- the derivative is the pullback of the ambient tensor
  have hid : ∀ s : ℝ, 0 < s → h' s = (1 / (c * (r + s + (1 - paperPotential f p)))) •
      pullbackTensorField
        (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s)
        (iota_smooth (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
          (paperPotential f).contMDiff hreg s)
        (levelDerivTensor (g := g) hcrit hp h01 hu) := by
    intro s hs
    have hs' : a₁ < r + s := by linarith
    exact heq s hs (by linarith) (levelDerivTensor (g := g) hcrit hp h01 hu) (fun z a b =>
      levelDerivTensor_on_level h.steady hcrit hp h01 hu
        (iota_smooth (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
          (paperPotential f).contMDiff hreg s) hs'.le
        (iota_level (g := g) hcrit hp h01 har hc hs') z a b)
  obtain ⟨a, A₀, hA₀, h0⟩ := levelFamily_order_zero_bound h hCpos hC hcrit hgap hp h01 har hc hreg
    hc0 hu hc₀ hlow (δ := 1 / 5) (by norm_num) (by norm_num)
  set s₀ : ℝ := max 1 a with hs₀def
  have hs₀1 : 1 ≤ s₀ := le_max_left _ _
  have hs₀a : a ≤ s₀ := le_max_right _ _
  have hκ : 0 < r + (1 - paperPotential f p) := by linarith
  -- the rate of order zero
  have hr0 : RateBound (fun s => levelFamily g f hcrit hp h01 hc r hreg hc0 s) h' s₀ 0
      (1 / 5) := by
    refine ⟨A₀, hA₀, fun s hs y => ?_⟩
    have hs1 : 1 ≤ s := hs₀1.trans hs
    have hs0 : 0 < s := by linarith
    rw [hid s hs0]
    refine (h0 s hs0.le (by linarith) y).trans (mul_le_mul_of_nonneg_left ?_ hA₀)
    rw [show ((-5 + 1 / 5) / 4 : ℝ) = -(1 + 1 / 5) by norm_num]
    exact Real.rpow_le_rpow_of_nonpos hs0 (by linarith) (by norm_num)
  -- the borderline bounds of all orders
  have hrall : ∀ j : ℕ, RateBound (fun s => levelFamily g f hcrit hp h01 hc r hreg hc0 s) h' s₀
      j 0 := by
    intro j
    obtain ⟨Cj, hCj⟩ := levelFamily_pullback_bound h.steady hcrit hp h01 har hc hreg hc0 hu hB hc₀
      hlow hRic j
    refine ⟨|Cj|, abs_nonneg _, fun s hs y => ?_⟩
    have hs1 : 1 ≤ s := hs₀1.trans hs
    have hs0 : 0 < s := by linarith
    have hus0 : 0 < r + s + (1 - paperPotential f p) := by linarith
    rw [hid s hs0]
    refine (hCj s hs0.le y).trans ?_
    have h1 : Cj * (r + s + (1 - paperPotential f p)) ^ (-1 : ℝ) ≤
        |Cj| * (r + s + (1 - paperPotential f p)) ^ (-1 : ℝ) :=
      mul_le_mul_of_nonneg_right (le_abs_self _) (Real.rpow_nonneg hus0.le _)
    refine h1.trans (mul_le_mul_of_nonneg_left ?_ (abs_nonneg _))
    rw [show (-(1 + 0) : ℝ) = -1 by norm_num]
    exact Real.rpow_le_rpow_of_nonpos hs0 (by linarith) (by norm_num)
  obtain ⟨hevAll, A₁, hA₁, hev1⟩ := evolving_rates_of_interpolation
    (fun s => levelFamily g f hcrit hp h01 hc r hreg hc0 s) h' hs₀1
    (by norm_num : (0 : ℝ) < 1 / 5) hr0 hrall
  rw [show (5 * (1 / 5) / 8 : ℝ) = 1 / 8 by norm_num] at hev1
  have hs₀0 : 0 < s₀ := by linarith
  obtain ⟨S, hS, hfinal⟩ := family_bounds_of_evolving
    (fun s => levelFamily g f hcrit hp h01 hc r hreg hc0 s) h' hs₀0
    (fun gRef a x s hs v => hd gRef a x s (by linarith [hs₀1.trans hs]) v)
    (fun g₀ gRef a => (hcn g₀ gRef a).mono (prod_mono
      (fun s (hs : s₀ ≤ s) => by
        change 1 < r + s + (1 - paperPotential f p)
        linarith [hs₀1.trans hs]) le_rfl))
    hevAll hA₁ (by norm_num : (0 : ℝ) < 1 / 8) hev1
  exact ⟨S, hs₀1.trans hS, fun s₀' hs₀' gRef => hfinal s₀' hs₀' gRef⟩

/-- **`LevelRotationFields` under `LevelGap` and the derivative bound of the lifted fields.**
Hypothesis (1) of Part 77 is discharged: on a noncollapsed steady soliton with `LevelGap`, for a
compact simply connected level above a cut-off where `|∇F|² ≥ c₀ > 0`, there are `s₀ > 0` and
three vector fields on the level such that the bound `|∇(L_U g)| ≤ B u^(-9/16)` of the Lie
derivatives of their lifts beyond the level `r + s₀` gives the approximate rotation fields of
Proposition 3.1. -/
theorem levelRotationFields_of_gap [SigmaCompactSpace M] {kappa : ℝ}
    (h : SteadyNoncollapsed3 g f kappa) {C : ℝ} (hCpos : 0 < C)
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    (hgap : LevelGap g f C p hcrit)
    {a₀ a₁ r : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) (har : a₁ < r)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧
      IsMIntegralCurve γ (fun y : M ↦ transportSection (g := g) hcrit hp h01 y))
    (hreg : ∀ x : M, paperPotential f x = r →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x)
    (hproper : IsProperMap (paperPotential f : M → ℝ))
    [CompactSpace (LevelSetSpace (paperPotential f) r)]
    [SimplyConnectedSpace (LevelSetSpace (paperPotential f) r)]
    [Nonempty (LevelSetSpace (paperPotential f) r)]
    {c₀ : ℝ} (hc₀ : 0 < c₀)
    (hlow : ∀ x : M, a₁ ≤ paperPotential f x → c₀ ≤ normGradSqFun g (paperPotential f) x) :
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    ∃ (s₀ : ℝ) (hs₀ : 0 < s₀) (Ub : Fin 3 → Cₛ^∞⟮𝓘(ℝ, MorseModel 2); MorseModel 2,
        (TangentSpace 𝓘(ℝ, MorseModel 2) : LevelSetSpace (paperPotential f) r → Type _)⟯),
      (∃ B : ℝ, ∀ k x, r + s₀ < paperPotential f x → ∀ a b e,
        |metricNabla0S g (metricLieTensor g (liftField (transportSection (g := g) hcrit hp h01)
            hc har (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) har
            (lt_add_of_pos_right r hs₀) (Ub k))) x (vec3 a b e)| ≤
          B * shiftedPotential f p x ^ (-(9 / 16 : ℝ)) *
            (Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x b b) *
              Real.sqrt (g.inner x e e))) →
      LevelRotationFields g f p := by
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  obtain ⟨S, hS1, hfam⟩ := levelFamily_bounds_of_gap h hCpos hC hcrit hgap hp h01 har hc hreg
    (div_pos two_pos hCpos) hc₀ hlow
  have hS0 : 0 < S := by linarith
  have hκ : 1 ≤ r + S + (1 - paperPotential f p) := by linarith
  obtain ⟨Ub, hUb⟩ := levelRotationFields_of_gap_family_bounds h hCpos hC hcrit hgap hp h01 har
    hc hreg hproper hS0 hκ (fun gRef => (hfam S le_rfl gRef).1)
    (fun gRef => (hfam S le_rfl gRef).2.1) (fun gRef => (hfam S le_rfl gRef).2.2)
  exact ⟨S, hS0, Ub, hUb⟩
end BryantVerification.LevelLift
