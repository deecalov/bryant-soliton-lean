import BryantSymmetry.LimitMetricRates
import BryantSymmetry.SolitonLevelFrame

/-!
# The rescaled level metrics of the soliton and the rates (10) and (12)

On the steady soliton, with the transported level metrics `G_s = ι_s^* g` on a compact regular
level `Σ = {F = r}` (Part 70) and `u_s = r + s + 1 - F(p)` the shifted potential on the level
`r + s`, the rescaled level metrics are `γ_s = G_s / (c u_s)` (`levelFamily`; `γ_r = F_r^* g / (2r)`
of Section 3 of [Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264), with a general
normalising constant `c`).

If the family `γ_s` has reference-independent bounds (all covariant derivatives bounded, a
uniform lower bound, `C⁰` and `C¹` tails `O(s^(-ε))`, for every reference metric), then
(`steady_level_rates`) there is a smooth metric `γ̄` on `Σ` with

* `|∇̄^a (γ_s - γ̄)|_γ̄ ≤ A s^(-ε)` for `a = 0, 1` (Part 74);
* `|G_s(a, b) - c u_s γ̄(a, b)| ≤ A u_s^(1-ε) |a|_γ̄ |b|_γ̄` (the convergence (10)), and
* for every Killing field `Ū` of `γ̄`: `|L_Ū G_s (a, b)| ≤ C u_s^(-ε) |a|_{G_s} |b|_{G_s}`
  (equation (12)),

for all levels `s ≥ s₀` (Part 74 with `L_Ū (k γ) = k L_Ū γ` of Part 73).  With `ε = 1/8` these
are the hypotheses (10) and (12) of Part 71.
-/

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.LevelLift
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Analysis.ODE DifferentialGeometry.Topology.Morse
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
open DifferentialGeometry.CheegerGromovCompactness
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
open BryantVerification.Roundness BryantVerification.LevelGeometry BryantVerification.MetricLimit
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯}

/-- The level `u_s = r + s + 1 - F(p)`, cut below at one. -/
def levelScale (f : C^∞⟮model 3, M; ℝ⟯) (p : M) (r s : ℝ) : ℝ :=
  max 1 (r + s + (1 - paperPotential f p))

omit [IsManifold (model 3) ∞ M] [T2Space M] in
theorem levelScale_pos (f : C^∞⟮model 3, M; ℝ⟯) (p : M) (r s : ℝ) : 0 < levelScale f p r s :=
  lt_of_lt_of_le one_pos (le_max_left _ _)

/-- **The rescaled level metrics** `γ_s = G_s / (c u_s)`. -/
def levelFamily (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯) {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧
      IsMIntegralCurve γ (fun y : M ↦ transportSection (g := g) hcrit hp h01 y))
    (r : ℝ) (hreg : ∀ x : M, paperPotential f x = r →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x)
    {c : ℝ} (hc0 : 0 < c) (s : ℝ) :
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    SmoothRiemannianMetric 𝓘(ℝ, MorseModel 2) (LevelSetSpace (paperPotential f) r) := by
  letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  exact scaleMetric (1 / (c * levelScale f p r s))
    (by have := levelScale_pos f p r s; positivity)
    (levelMetric g (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
      (paperPotential f).contMDiff hreg s)

omit [IsManifold (model 3) ∞ M] [T2Space M] in
theorem levelScale_eq {f : C^∞⟮model 3, M; ℝ⟯} {p : M} {r s₀ s : ℝ}
    (hκ : 1 ≤ r + s₀ + (1 - paperPotential f p)) (hs : s₀ ≤ s) :
    levelScale f p r s = r + s + (1 - paperPotential f p) :=
  max_eq_right (by linarith)

theorem levelFamily_inner (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯)
    {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧
      IsMIntegralCurve γ (fun y : M ↦ transportSection (g := g) hcrit hp h01 y))
    (r : ℝ) (hreg : ∀ x : M, paperPotential f x = r →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x)
    {c : ℝ} (hc0 : 0 < c) (s : ℝ) :
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    ∀ (y : LevelSetSpace (paperPotential f) r) (a b : TangentSpace 𝓘(ℝ, MorseModel 2) y),
      (levelFamily g f hcrit hp h01 hc r hreg hc0 s).inner y a b =
        1 / (c * levelScale f p r s) *
          (levelMetric g (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
            (paperPotential f).contMDiff hreg s).inner y a b := by
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  intro y a b
  exact scaleMetric_inner _ _ _ y a b

/-- `s^(-ε) ≤ L u^(-ε)` for `u = r + s + κ` and `s ≥ s₀ > 0`. -/
theorem rpow_neg_le_of_level {r κ s₀ s ε : ℝ} (hs₀ : 0 < s₀) (hε : 0 < ε) (hs : s₀ ≤ s)
    (hu : 0 < r + s + κ) :
    s ^ (-ε) ≤ (1 + |r + κ| / s₀) ^ ε * (r + s + κ) ^ (-ε) := by
  have hs0 : 0 < s := lt_of_lt_of_le hs₀ hs
  set L := 1 + |r + κ| / s₀ with hLdef
  have hq : 0 ≤ |r + κ| / s₀ := by positivity
  have hL : 1 ≤ L := by linarith
  have hle : r + s + κ ≤ L * s := by
    have h1 : r + κ ≤ |r + κ| := le_abs_self _
    have h2 : |r + κ| ≤ |r + κ| / s₀ * s := by
      have : |r + κ| / s₀ * s₀ = |r + κ| := div_mul_cancel₀ _ hs₀.ne'
      nlinarith
    nlinarith
  have h3 : (L * s) ^ (-ε) ≤ (r + s + κ) ^ (-ε) :=
    Real.rpow_le_rpow_of_nonpos hu hle (by linarith)
  rw [Real.mul_rpow (by linarith) hs0.le] at h3
  have hLε : L ^ ε * L ^ (-ε) = 1 := by
    rw [← Real.rpow_add (by linarith)]
    simp
  calc s ^ (-ε) = L ^ ε * (L ^ (-ε) * s ^ (-ε)) := by rw [← mul_assoc, hLε, one_mul]
    _ ≤ L ^ ε * (r + s + κ) ^ (-ε) := mul_le_mul_of_nonneg_left h3 (by positivity)

/-- `k √x √y = √(k x) √(k y)`. -/
theorem mul_sqrt_mul_sqrt {k x y : ℝ} (hk : 0 ≤ k) :
    k * (Real.sqrt x * Real.sqrt y) = Real.sqrt (k * x) * Real.sqrt (k * y) := by
  rw [Real.sqrt_mul hk, Real.sqrt_mul hk]
  have := Real.mul_self_sqrt hk
  calc k * (Real.sqrt x * Real.sqrt y) = (Real.sqrt k * Real.sqrt k) * (Real.sqrt x * Real.sqrt y) := by
        rw [this]
    _ = _ := by ring

/-- **The rates (10) and (12) for the rescaled level metrics of the soliton** from
reference-independent bounds of the family `γ_s = G_s / (c u_s)`. -/
theorem steady_level_rates {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ r : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧
      IsMIntegralCurve γ (fun y : M ↦ transportSection (g := g) hcrit hp h01 y))
    (hreg : ∀ x : M, paperPotential f x = r →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x)
    [CompactSpace (LevelSetSpace (paperPotential f) r)]
    [Nonempty (LevelSetSpace (paperPotential f) r)]
    {c s₀ ε : ℝ} (hc0 : 0 < c) (hs₀ : 0 < s₀) (hε : 0 < ε)
    (hκ : 1 ≤ r + s₀ + (1 - paperPotential f p)) :
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    (∀ gRef : SmoothRiemannianMetric 𝓘(ℝ, MorseModel 2) (LevelSetSpace (paperPotential f) r),
      ∀ q : ℕ, ∃ C : ℝ, ∀ s, s₀ ≤ s → ∀ y : LevelSetSpace (paperPotential f) r,
        metricCovDerivNorm q (levelFamily g f hcrit hp h01 hc r hreg hc0 s) gRef y ≤ C) →
    (∀ gRef : SmoothRiemannianMetric 𝓘(ℝ, MorseModel 2) (LevelSetSpace (paperPotential f) r),
      ∃ c' : ℝ, 0 < c' ∧ ∀ s, s₀ ≤ s → ∀ (y : LevelSetSpace (paperPotential f) r)
        (v : TangentSpace 𝓘(ℝ, MorseModel 2) y),
        c' * gRef.inner y v v ≤ (levelFamily g f hcrit hp h01 hc r hreg hc0 s).inner y v v) →
    (∀ gRef : SmoothRiemannianMetric 𝓘(ℝ, MorseModel 2) (LevelSetSpace (paperPotential f) r),
      ∃ A : ℝ, ∀ a : ℕ, a ≤ 1 → ∀ s t, s₀ ≤ s → s ≤ t →
        ∀ y : LevelSetSpace (paperPotential f) r,
          metricDerivNorm a (levelFamily g f hcrit hp h01 hc r hreg hc0 s)
            (levelFamily g f hcrit hp h01 hc r hreg hc0 t) gRef y ≤ A * s ^ (-ε)) →
    ∃ γbar : SmoothRiemannianMetric 𝓘(ℝ, MorseModel 2) (LevelSetSpace (paperPotential f) r),
      (∃ A : ℝ, ∀ a : ℕ, a ≤ 1 → ∀ s, s₀ ≤ s → ∀ y : LevelSetSpace (paperPotential f) r,
        metricDerivNorm a (levelFamily g f hcrit hp h01 hc r hreg hc0 s) γbar γbar y ≤
          A * s ^ (-ε)) ∧
      (∃ A : ℝ, ∀ s, s₀ ≤ s → ∀ (y : LevelSetSpace (paperPotential f) r)
        (a b : TangentSpace 𝓘(ℝ, MorseModel 2) y),
        |(levelMetric g (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
            (paperPotential f).contMDiff hreg s).inner y a b -
          c * (r + s + (1 - paperPotential f p)) * γbar.inner y a b| ≤
          A * (r + s + (1 - paperPotential f p)) ^ (1 - ε) *
            (Real.sqrt (γbar.inner y a a) * Real.sqrt (γbar.inner y b b))) ∧
      ∀ U : Cₛ^∞⟮𝓘(ℝ, MorseModel 2); MorseModel 2,
        (TangentSpace 𝓘(ℝ, MorseModel 2) : LevelSetSpace (paperPotential f) r → Type _)⟯,
        (∀ (y : LevelSetSpace (paperPotential f) r) (v w : TangentSpace 𝓘(ℝ, MorseModel 2) y),
          lieDerivMetric γbar U y v w = 0) →
        ∃ C : ℝ, ∀ s, s₀ ≤ s → ∀ (y : LevelSetSpace (paperPotential f) r)
          (a b : TangentSpace 𝓘(ℝ, MorseModel 2) y),
          |lieDerivMetric (levelMetric g (transportSection (g := g) hcrit hp h01) hc
              (paperPotential f) r (paperPotential f).contMDiff hreg s) U y a b| ≤
            C * (r + s + (1 - paperPotential f p)) ^ (-ε) *
              (Real.sqrt ((levelMetric g (transportSection (g := g) hcrit hp h01) hc
                  (paperPotential f) r (paperPotential f).contMDiff hreg s).inner y a a) *
                Real.sqrt ((levelMetric g (transportSection (g := g) hcrit hp h01) hc
                  (paperPotential f) r (paperPotential f).contMDiff hreg s).inner y b b)) := by
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  intro hbdd hlow htail
  have : NeZero (Module.finrank ℝ (MorseModel 2)) := ⟨by simp [MorseModel]⟩
  obtain ⟨γbar, A, c', hc', hrate, hlowγ, -⟩ :=
    exists_limit_metric_self_rates (inferInstance)
      (levelFamily g f hcrit hp h01 hc r hreg hc0 s₀)
      (fun s => levelFamily g f hcrit hp h01 hc r hreg hc0 s) hε hbdd hlow htail
  set κ := 1 - paperPotential f p with hκdef
  set L := (1 + |r + κ| / s₀) ^ ε with hLdef
  have hL0 : 0 ≤ L := by positivity
  have hu : ∀ s, s₀ ≤ s → 0 < r + s + κ := fun s hs => by linarith
  -- `G_s = c u_s γ_s`
  have hG : ∀ s, s₀ ≤ s → ∀ (y : LevelSetSpace (paperPotential f) r)
      (a b : TangentSpace 𝓘(ℝ, MorseModel 2) y),
      (levelMetric g (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
        (paperPotential f).contMDiff hreg s).inner y a b =
        c * (r + s + κ) * (levelFamily g f hcrit hp h01 hc r hreg hc0 s).inner y a b := by
    intro s hs y a b
    rw [levelFamily_inner g f hcrit hp h01 hc r hreg hc0 s y a b, levelScale_eq hκ hs, ← hκdef]
    have := hu s hs
    field_simp
  have hA0 : 0 ≤ A := by
    obtain ⟨y₀⟩ := ‹Nonempty (LevelSetSpace (paperPotential f) r)›
    have h := le_trans (Real.sqrt_nonneg _) (hrate 0 (Nat.zero_le _) s₀ le_rfl y₀)
    have hpos : 0 < s₀ ^ (-ε) := Real.rpow_pos_of_pos hs₀ _
    by_contra hneg
    push Not at hneg
    have : A * s₀ ^ (-ε) < 0 := mul_neg_of_neg_of_pos hneg hpos
    linarith
  refine ⟨γbar, ⟨A, hrate⟩, ⟨c * A * L, fun s hs y a b => ?_⟩, fun U hkill => ?_⟩
  · -- the rate (10)
    have hm := metric_rate (fun s => levelFamily g f hcrit hp h01 hc r hreg hc0 s) γbar
      (hrate 0 (Nat.zero_le _)) hs y a b
    have hsl := rpow_neg_le_of_level hs₀ hε hs (hu s hs)
    have hus := hu s hs
    rw [hG s hs y a b]
    have hP := mul_nonneg (Real.sqrt_nonneg (γbar.inner y a a)) (Real.sqrt_nonneg (γbar.inner y b b))
    have hsplit : (r + s + κ) ^ (1 - ε) = (r + s + κ) * (r + s + κ) ^ (-ε) := by
      rw [sub_eq_add_neg, Real.rpow_add hus, Real.rpow_one]
    rw [hsplit]
    calc |c * (r + s + κ) * (levelFamily g f hcrit hp h01 hc r hreg hc0 s).inner y a b -
          c * (r + s + κ) * γbar.inner y a b|
        = c * (r + s + κ) * |(levelFamily g f hcrit hp h01 hc r hreg hc0 s).inner y a b -
            γbar.inner y a b| := by
          rw [← mul_sub, abs_mul, abs_of_pos (by positivity)]
      _ ≤ c * (r + s + κ) * (A * s ^ (-ε) *
            (Real.sqrt (γbar.inner y a a) * Real.sqrt (γbar.inner y b b))) :=
          mul_le_mul_of_nonneg_left hm (by positivity)
      _ ≤ c * (r + s + κ) * (A * (L * (r + s + κ) ^ (-ε)) *
            (Real.sqrt (γbar.inner y a a) * Real.sqrt (γbar.inner y b b))) := by
          apply mul_le_mul_of_nonneg_left _ (by positivity)
          apply mul_le_mul_of_nonneg_right _ hP
          exact mul_le_mul_of_nonneg_left hsl hA0
      _ = c * A * L * ((r + s + κ) * (r + s + κ) ^ (-ε)) *
            (Real.sqrt (γbar.inner y a a) * Real.sqrt (γbar.inner y b b)) := by ring
  · -- the rate (12)
    obtain ⟨C₀, hC₀⟩ := lie_rate_of_killing
      (fun s => levelFamily g f hcrit hp h01 hc r hreg hc0 s) γbar hc' hrate hlowγ U hkill
    refine ⟨max C₀ 0 * L, fun s hs y a b => ?_⟩
    have hus := hu s hs
    have hk : 0 < c * (r + s + κ) := by positivity
    -- `G_s` is the rescaled `γ_s`
    have hGeq : levelMetric g (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
        (paperPotential f).contMDiff hreg s =
        scaleMetric (c * (r + s + κ)) hk (levelFamily g f hcrit hp h01 hc r hreg hc0 s) :=
      SmoothRiemannianMetric.ext_inner fun z v w => by
        rw [scaleMetric_inner, hG s hs z v w]
    have hl := hC₀ s hs y a b
    have hsl := rpow_neg_le_of_level hs₀ hε hs hus
    rw [hGeq, lieDerivMetric_scale, scaleMetric_inner, scaleMetric_inner, abs_mul,
      abs_of_pos hk]
    rw [← mul_sqrt_mul_sqrt hk.le] at *
    have hQ := mul_nonneg (Real.sqrt_nonneg ((levelFamily g f hcrit hp h01 hc r hreg hc0 s).inner y a a))
      (Real.sqrt_nonneg ((levelFamily g f hcrit hp h01 hc r hreg hc0 s).inner y b b))
    have hs0 : 0 ≤ s ^ (-ε) := Real.rpow_nonneg (by linarith) _
    have hmax : C₀ * s ^ (-ε) ≤ max C₀ 0 * s ^ (-ε) :=
      mul_le_mul_of_nonneg_right (le_max_left _ _) hs0
    have hm0 : 0 ≤ max C₀ 0 := le_max_right _ _
    calc c * (r + s + κ) * |lieDerivMetric (levelFamily g f hcrit hp h01 hc r hreg hc0 s) U y a b|
        ≤ c * (r + s + κ) * (C₀ * s ^ (-ε) *
            (Real.sqrt ((levelFamily g f hcrit hp h01 hc r hreg hc0 s).inner y a a) *
              Real.sqrt ((levelFamily g f hcrit hp h01 hc r hreg hc0 s).inner y b b))) :=
          mul_le_mul_of_nonneg_left hl hk.le
      _ ≤ c * (r + s + κ) * (max C₀ 0 * L * (r + s + κ) ^ (-ε) *
            (Real.sqrt ((levelFamily g f hcrit hp h01 hc r hreg hc0 s).inner y a a) *
              Real.sqrt ((levelFamily g f hcrit hp h01 hc r hreg hc0 s).inner y b b))) := by
          apply mul_le_mul_of_nonneg_left _ hk.le
          apply mul_le_mul_of_nonneg_right _ hQ
          calc C₀ * s ^ (-ε) ≤ max C₀ 0 * s ^ (-ε) := hmax
            _ ≤ max C₀ 0 * (L * (r + s + κ) ^ (-ε)) := mul_le_mul_of_nonneg_left hsl hm0
            _ = max C₀ 0 * L * (r + s + κ) ^ (-ε) := by ring
      _ = max C₀ 0 * L * (r + s + κ) ^ (-ε) *
            (c * (r + s + κ) *
              (Real.sqrt ((levelFamily g f hcrit hp h01 hc r hreg hc0 s).inner y a a) *
                Real.sqrt ((levelFamily g f hcrit hp h01 hc r hreg hc0 s).inner y b b))) := by
          ring

end BryantVerification.LevelLift
