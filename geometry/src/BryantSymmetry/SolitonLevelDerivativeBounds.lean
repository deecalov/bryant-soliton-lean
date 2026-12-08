import BryantSymmetry.SolitonLevelDecay
import BryantSymmetry.SolitonLevelSmoothFamily
import BryantSymmetry.PullbackNorm

/-!
# The bounds of all orders of the derivative of the rescaled level metrics

On the steady soliton let `γ_s = G_s / (c u_s)` be the rescaled level metrics of Part 70
(`G_s = ι_s^* g`, `u_s = r + s + 1 - F(p)`) and `h_s = ∂_s γ_s` their derivative (Part 81).
With

* the ambient tensor `T = 2 η(F) Ric / |∇F|² - g / u` of Part 84, for which
  `h_s = ι_s^* T / (c u_s)` (`levelDerivTensor_on_level` and Part 81),
* the Gauss formula in all orders `∇_{G_s}^a (ι_s^* T) = ι_s^* (𝒟^a T)` (Part 82),
* the bounds `|𝒟^a T| ≤ K u^(-1 - a/2)` (Part 84),
* the norm of a pullback and the scaling of the norms (`PullbackNorm`),

the covariant derivatives of all orders of `h_s` with respect to `γ_s` satisfy

  `|∇_{γ_s}^a h_s|_{γ_s} ≤ C_a / u_s`  for `s > 0`

(`levelFamily_pullback_bound`, `levelFamily_evolving_bounds`,
`steady_levelFamily_evolving_bounds`).  This is equation (8) of Section 3 of
[Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264), `‖∂_r γ_r‖_{C^l(γ_r)} ≤ O(r^(-1))`,
in all orders.  The rate `1/u_s` is the borderline one: the integrable rates needed by the
evolving bounds of Part 80 come from the interpolation with the bound of order zero.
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
open BryantVerification.TensorPullback
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯}

/-- The embedding `ι_s` maps the level `{F = r}` into the level `{F = r + s}`. -/
theorem iota_level {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ r : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) (har : a₁ < r)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧
      IsMIntegralCurve γ (fun y : M ↦ transportSection (g := g) hcrit hp h01 y))
    {s : ℝ} (hs : a₁ < r + s) (z : LevelSetSpace (paperPotential f) r) :
    paperPotential f
      (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s z) = r + s := by
  have hz : paperPotential f z.1 = r := z.2
  change paperPotential f (flow (transportSection (g := g) hcrit hp h01) hc s z.1) = r + s
  rw [transport_flow_shift hcrit hp h01 hc z.1 s (by rw [hz]; exact har)
    (by rw [hz]; exact hs), hz]

/-- **The covariant derivatives of all orders of `ι_s^* T / (c u_s)` with respect to the
rescaled level metrics are bounded by `C / u_s`.** -/
theorem levelFamily_pullback_bound (hsol : gradientRicciSoliton g f 0) {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ r : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) (har : a₁ < r)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧
      IsMIntegralCurve γ (fun y : M ↦ transportSection (g := g) hcrit hp h01 y))
    (hreg : ∀ x : M, paperPotential f x = r →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x)
    {c : ℝ} (hc0 : 0 < c) (hu : ∀ x : M, 1 ≤ shiftedPotential f p x) {B : ℝ}
    (hB : ∀ x : M, Real.sqrt (normGradSqFun g (paperPotential f) x) ≤ B)
    {c₀ : ℝ} (hc₀ : 0 < c₀)
    (hlow : ∀ x : M, a₁ ≤ paperPotential f x → c₀ ≤ normGradSqFun g (paperPotential f) x)
    (hRic : Decay g (fun x : M => shiftedPotential f p x) univ 1 (metricRicci g)) (a : ℕ) :
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    ∃ C : ℝ, ∀ s : ℝ, 0 ≤ s → ∀ y : LevelSetSpace (paperPotential f) r,
      tensor02CovDerivNormWith (I := 𝓘(ℝ, MorseModel 2)) a
          ((1 / (c * (r + s + (1 - paperPotential f p)))) •
            pullbackTensorField
              (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s)
              (iota_smooth (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
                (paperPotential f).contMDiff hreg s)
              (levelDerivTensor (g := g) hcrit hp h01 hu))
          (levelFamily g f hcrit hp h01 hc r hreg hc0 s)
          (levelFamily g f hcrit hp h01 hc r hreg hc0 s) y ≤
        C * (r + s + (1 - paperPotential f p)) ^ (-1 : ℝ) := by
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  obtain ⟨K, hK⟩ := steady_gaussIter_bound hsol hcrit hp h01 hu hB hc₀ hlow hRic a
  refine ⟨Real.sqrt (c ^ a) *
    (Real.sqrt ((Module.finrank ℝ (MorseModel 2) : ℝ) ^ (a + 2)) * |K|), fun s hs y => ?_⟩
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
  rw [hγ, tensor02CovDerivNormWith_scale _ _ hlam a y]
  have hpull := tensor02CovDerivNormWith_pullback_le
    (levelMetric g (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
      (paperPotential f).contMDiff hreg s) g
    (iota_smooth (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
      (paperPotential f).contMDiff hreg s)
    (fun z u v => (levelMetric_inner g (transportSection (g := g) hcrit hp h01) hc
      (paperPotential f) r (paperPotential f).contMDiff hreg s z u v).symm)
    (levelDerivTensor (g := g) hcrit hp h01 hu) a
    (gaussIter g (metricRicci g) (transportSection (g := g) hcrit hp h01)
      (levelDerivTensor (g := g) hcrit hp h01 hu) a)
    (levelDerivTensor_covDeriv_pullback hsol hcrit hp h01 har hc hreg hu hs' a) y
  have hb := hK (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y)
    (by rw [hlevel y]; exact hs')
  have hueq : shiftedPotential f p
      (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y) = us := by
    rw [shiftedPotential_apply, hlevel y]
  rw [hueq] at hb
  have hinv : (1 / (c * us))⁻¹ = c * us := by rw [one_div, inv_inv]
  have hsq : Real.sqrt ((c * us) ^ a) = Real.sqrt (c ^ a) * Real.sqrt (us ^ a) := by
    rw [mul_pow, Real.sqrt_mul (pow_nonneg hc0.le a)]
  have hpow : Real.sqrt (us ^ a) * us ^ (-(1 + (a : ℝ) / 2)) = us ^ (-1 : ℝ) := by
    rw [Real.sqrt_eq_rpow, ← Real.rpow_natCast, ← Real.rpow_mul hus0.le, ← Real.rpow_add hus0]
    congr 1
    ring
  have hKabs : K * us ^ (-(1 + (a : ℝ) / 2)) ≤ |K| * us ^ (-(1 + (a : ℝ) / 2)) :=
    mul_le_mul_of_nonneg_right (le_abs_self K) (Real.rpow_nonneg hus0.le _)
  rw [hinv, hsq]
  refine (mul_le_mul_of_nonneg_left
    (hpull.trans (mul_le_mul_of_nonneg_left (hb.trans hKabs) (Real.sqrt_nonneg _)))
    (mul_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _))).trans_eq ?_
  rw [← hpow]
  ring

/-- **The derivative of the rescaled level metrics and its bounds of all orders.**  There is a
family `h_s` of smooth symmetric tensor fields on the level with `∂_s γ_s = h_s` in all reference
covariant derivatives, with jointly continuous derivative norms, and with

  `|∇_{γ_s}^a h_s|_{γ_s} ≤ C_a / u_s`  for `s > 0` and every order `a`. -/
theorem levelFamily_evolving_bounds [SigmaCompactSpace M] (hsol : gradientRicciSoliton g f 0)
    {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ r : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) (har : a₁ < r)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧
      IsMIntegralCurve γ (fun y : M ↦ transportSection (g := g) hcrit hp h01 y))
    (hreg : ∀ x : M, paperPotential f x = r →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x)
    {c : ℝ} (hc0 : 0 < c) (hu : ∀ x : M, 1 ≤ shiftedPotential f p x) {B : ℝ}
    (hB : ∀ x : M, Real.sqrt (normGradSqFun g (paperPotential f) x) ≤ B)
    {c₀ : ℝ} (hc₀ : 0 < c₀)
    (hlow : ∀ x : M, a₁ ≤ paperPotential f x → c₀ ≤ normGradSqFun g (paperPotential f) x)
    (hRic : Decay g (fun x : M => shiftedPotential f p x) univ 1 (metricRicci g)) :
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    ∃ h : ℝ → Tensor0SField (I := 𝓘(ℝ, MorseModel 2))
        (M := LevelSetSpace (paperPotential f) r) ∞ 2,
      (∀ (gRef : SmoothRiemannianMetric 𝓘(ℝ, MorseModel 2) (LevelSetSpace (paperPotential f) r))
        (a : ℕ) (y : LevelSetSpace (paperPotential f) r) (s : ℝ),
        1 < r + s + (1 - paperPotential f p) →
        ∀ v : Fin (a + 2) → TangentSpace 𝓘(ℝ, MorseModel 2) y,
          HasDerivAt (fun r' : ℝ => metricCovDeriv (I := 𝓘(ℝ, MorseModel 2))
              (levelFamily g f hcrit hp h01 hc r hreg hc0 r') gRef a y v)
            ((covDerivOfField (I := 𝓘(ℝ, MorseModel 2)) gRef (h s) a) y v) s) ∧
      (∀ (g₀ gRef : SmoothRiemannianMetric 𝓘(ℝ, MorseModel 2)
          (LevelSetSpace (paperPotential f) r)) (a : ℕ),
        ContinuousOn (fun q : ℝ × LevelSetSpace (paperPotential f) r =>
            metricDerivNorm a (levelFamily g f hcrit hp h01 hc r hreg hc0 q.1) g₀ gRef q.2)
          ({s : ℝ | 1 < r + s + (1 - paperPotential f p)} ×ˢ
            (univ : Set (LevelSetSpace (paperPotential f) r)))) ∧
      ∀ a : ℕ, ∃ C : ℝ, ∀ s : ℝ, 0 < s → ∀ y : LevelSetSpace (paperPotential f) r,
        tensor02CovDerivNormWith (I := 𝓘(ℝ, MorseModel 2)) a (h s)
            (levelFamily g f hcrit hp h01 hc r hreg hc0 s)
            (levelFamily g f hcrit hp h01 hc r hreg hc0 s) y ≤
          C * (r + s + (1 - paperPotential f p)) ^ (-1 : ℝ) := by
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  obtain ⟨h, _hval, heq, hd, hcn⟩ :=
    levelFamily_evolving_data (g := g) hcrit hp h01 hc r hreg hc0
  refine ⟨h, hd, hcn, fun a => ?_⟩
  obtain ⟨C, hC⟩ := levelFamily_pullback_bound hsol hcrit hp h01 har hc hreg hc0 hu hB hc₀
    hlow hRic a
  refine ⟨C, fun s hs y => ?_⟩
  have hs1 : 1 < r + s + (1 - paperPotential f p) := by linarith
  have hs' : a₁ < r + s := by linarith
  rw [heq s hs hs1 (levelDerivTensor (g := g) hcrit hp h01 hu) (fun z a b =>
    levelDerivTensor_on_level hsol hcrit hp h01 hu
      (iota_smooth (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
        (paperPotential f).contMDiff hreg s) hs'.le
      (iota_level (g := g) hcrit hp h01 har hc hs') z a b)]
  exact hC s hs.le y

/-- **The inputs of the weight calculus on a noncollapsed steady soliton**, with `u` the
potential shifted at the critical point: `u ≥ 1`, the Ricci tensor has weight one and the
gradient of the potential is bounded. -/
theorem steady_decay_inputs [SigmaCompactSpace M] {kappa : ℝ}
    (h : SteadyNoncollapsed3 g f kappa) {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p) :
    (∀ x : M, 1 ≤ shiftedPotential f p x) ∧
      Decay g (fun x : M => shiftedPotential f p x) univ 1 (metricRicci g) ∧
      ∃ B : ℝ, ∀ x : M, Real.sqrt (normGradSqFun g (paperPotential f) x) ≤ B := by
  obtain ⟨q, hu, hRic⟩ := steady_ricci_decay h
  obtain ⟨p₀, hp₀, hmin, _⟩ := steady_unique_potential_minimum h
  have hp₀p : p₀ = p := hcrit p₀ hp₀
  have hqp : q = p := by
    by_contra hne
    have h1 := hmin q (by rw [hp₀p]; exact hne)
    have h2 := hu p₀
    rw [shiftedPotential_apply] at h2
    linarith
  rw [hqp] at hu hRic
  obtain ⟨B, _hB, hgrad⟩ := steady_gradient_bounded h
  refine ⟨hu, hRic, B, fun x => ?_⟩
  rw [normGradSq_paperPotential]
  exact hgrad x

/-- **Equation (8) of Section 3 in all orders on a noncollapsed steady soliton**: the derivative
`h_s` of the rescaled level metrics satisfies `|∇_{γ_s}^a h_s|_{γ_s} ≤ C_a / u_s` for `s > 0`,
for the levels above a cut-off `a₁` where `|∇F|² ≥ c₀ > 0`. -/
theorem steady_levelFamily_evolving_bounds [SigmaCompactSpace M] {kappa : ℝ}
    (h : SteadyNoncollapsed3 g f kappa) {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ r : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) (har : a₁ < r)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧
      IsMIntegralCurve γ (fun y : M ↦ transportSection (g := g) hcrit hp h01 y))
    (hreg : ∀ x : M, paperPotential f x = r →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x)
    {c : ℝ} (hc0 : 0 < c) {c₀ : ℝ} (hc₀ : 0 < c₀)
    (hlow : ∀ x : M, a₁ ≤ paperPotential f x → c₀ ≤ normGradSqFun g (paperPotential f) x) :
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    ∃ h' : ℝ → Tensor0SField (I := 𝓘(ℝ, MorseModel 2))
        (M := LevelSetSpace (paperPotential f) r) ∞ 2,
      (∀ (gRef : SmoothRiemannianMetric 𝓘(ℝ, MorseModel 2) (LevelSetSpace (paperPotential f) r))
        (a : ℕ) (y : LevelSetSpace (paperPotential f) r) (s : ℝ),
        1 < r + s + (1 - paperPotential f p) →
        ∀ v : Fin (a + 2) → TangentSpace 𝓘(ℝ, MorseModel 2) y,
          HasDerivAt (fun r' : ℝ => metricCovDeriv (I := 𝓘(ℝ, MorseModel 2))
              (levelFamily g f hcrit hp h01 hc r hreg hc0 r') gRef a y v)
            ((covDerivOfField (I := 𝓘(ℝ, MorseModel 2)) gRef (h' s) a) y v) s) ∧
      (∀ (g₀ gRef : SmoothRiemannianMetric 𝓘(ℝ, MorseModel 2)
          (LevelSetSpace (paperPotential f) r)) (a : ℕ),
        ContinuousOn (fun q : ℝ × LevelSetSpace (paperPotential f) r =>
            metricDerivNorm a (levelFamily g f hcrit hp h01 hc r hreg hc0 q.1) g₀ gRef q.2)
          ({s : ℝ | 1 < r + s + (1 - paperPotential f p)} ×ˢ
            (univ : Set (LevelSetSpace (paperPotential f) r)))) ∧
      ∀ a : ℕ, ∃ C : ℝ, ∀ s : ℝ, 0 < s → ∀ y : LevelSetSpace (paperPotential f) r,
        tensor02CovDerivNormWith (I := 𝓘(ℝ, MorseModel 2)) a (h' s)
            (levelFamily g f hcrit hp h01 hc r hreg hc0 s)
            (levelFamily g f hcrit hp h01 hc r hreg hc0 s) y ≤
          C * (r + s + (1 - paperPotential f p)) ^ (-1 : ℝ) := by
  obtain ⟨hu, hRic, B, hB⟩ := steady_decay_inputs h hcrit
  exact levelFamily_evolving_bounds h.steady hcrit hp h01 har hc hreg hc0 hu hB hc₀ hlow hRic

end BryantVerification.LevelLift
