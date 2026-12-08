import BryantSymmetry.SolitonLevelRates
import BryantSymmetry.LimitCurvature
import BryantSymmetry.RoundSurfaceKilling

/-!
# `LevelRotationFields` from the bounds of the rescaled level metrics

The assembly of Parts 63 and 69-76 on the steady soliton.  Let `Σ = {F = r}` be a compact, simply
connected regular level, and `γ_s = G_s / (c u_s)` the rescaled level metrics of Part 75.  Assume

* the reference-independent bounds of the family `γ_s`, `s ≥ s₀`, with the `C⁰` and `C¹` rate
  `s^(-1/8)` (Proposition 3.1 of [Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264));
* the normalised curvatures of `γ_s` tend to one.

Then (`levelRotationFields_of_family_bounds`) there is a frame `Ū_1, Ū_2, Ū_3` of Killing fields
of the smooth limit metric `γ̄` of curvature one (Parts 74-76, 63) such that, if the lifted fields
`U_k` (Parts 67-68, cut off between the levels `r` and `r + s₀`) satisfy the derivative bound of
step 5, `|∇ L_{U_k} g| ≤ C u^(-9/16)`, then `LevelRotationFields g f p` holds (Part 71 with the
rates (10) and (12) of Part 75), hence the goal of the program by Part 62.
-/

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.LevelLift
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Analysis.ODE DifferentialGeometry.Topology.Morse
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
open DifferentialGeometry.PDE.RicciFlow
open DifferentialGeometry.CheegerGromovCompactness
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
open BryantVerification.Roundness BryantVerification.LevelGeometry BryantVerification.MetricLimit
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯}

/-- A bound with a constant `C₁ ≤ C` and nonnegative factors is a bound with `C`. -/
theorem le_of_const_le {B C₁ C X Y : ℝ} (h : B ≤ C₁ * X * Y) (hC : C₁ ≤ C) (hX : 0 ≤ X)
    (hY : 0 ≤ Y) : B ≤ C * X * Y :=
  h.trans (mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right hC hX) hY)

/-- **`LevelRotationFields` from the bounds of the rescaled level metrics**, the curvature of the
family tending to one, and the derivative bound of step 5 for the lifted Killing fields of the
limit metric. -/
theorem levelRotationFields_of_family_bounds {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ r : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) (har : a₁ < r)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧
      IsMIntegralCurve γ (fun y : M ↦ transportSection (g := g) hcrit hp h01 y))
    (hreg : ∀ x : M, paperPotential f x = r →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x)
    (hproper : IsProperMap (paperPotential f : M → ℝ))
    [CompactSpace (LevelSetSpace (paperPotential f) r)]
    [SimplyConnectedSpace (LevelSetSpace (paperPotential f) r)]
    [Nonempty (LevelSetSpace (paperPotential f) r)]
    {c s₀ : ℝ} (hc0 : 0 < c) (hs₀ : 0 < s₀) (hκ : 1 ≤ r + s₀ + (1 - paperPotential f p)) :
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
            (levelFamily g f hcrit hp h01 hc r hreg hc0 t) gRef y ≤ A * s ^ (-(1 / 8 : ℝ))) →
    (∀ (y : LevelSetSpace (paperPotential f) r) (X Y : TangentSpace 𝓘(ℝ, MorseModel 2) y),
      Tendsto (fun s => metricRm04StandardAt (levelFamily g f hcrit hp h01 hc r hreg hc0 s)
          y X Y Y X -
        ((levelFamily g f hcrit hp h01 hc r hreg hc0 s).inner y X X *
            (levelFamily g f hcrit hp h01 hc r hreg hc0 s).inner y Y Y -
          (levelFamily g f hcrit hp h01 hc r hreg hc0 s).inner y X Y *
            (levelFamily g f hcrit hp h01 hc r hreg hc0 s).inner y X Y)) atTop (𝓝 0)) →
    ∃ Ub : Fin 3 → Cₛ^∞⟮𝓘(ℝ, MorseModel 2); MorseModel 2,
      (TangentSpace 𝓘(ℝ, MorseModel 2) : LevelSetSpace (paperPotential f) r → Type _)⟯,
      (∃ C : ℝ, ∀ k x, r + s₀ < paperPotential f x → ∀ a b e,
        |metricNabla0S g (metricLieTensor g (liftField (transportSection (g := g) hcrit hp h01)
            hc har (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) har
            (lt_add_of_pos_right r hs₀) (Ub k))) x (vec3 a b e)| ≤
          C * shiftedPotential f p x ^ (-(9 / 16 : ℝ)) *
            (Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x b b) *
              Real.sqrt (g.inner x e e))) →
      LevelRotationFields g f p := by
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  intro hbdd hlow htail hcurv
  have hε : (0 : ℝ) < 1 / 8 := by norm_num
  obtain ⟨γbar, ⟨A₀, hrate⟩, ⟨A, hA⟩, hlie⟩ :=
    steady_level_rates hcrit hp h01 hc hreg hc0 hs₀ hε hκ hbdd hlow htail
  have hsec := limit_curvature_one inferInstance
    (fun s => levelFamily g f hcrit hp h01 hc r hreg hc0 s) γbar hε hbdd hlow htail
    (hrate 0 (Nat.zero_le _)) hcurv
  obtain ⟨Ub, hkill, hframe⟩ :=
    SphereKilling.killing_frame_of_curvature_one (by simp [MorseModel]) γbar hsec
  choose C₁ hC₁ using fun k : Fin 3 => hlie (Ub k) (hkill k)
  refine ⟨Ub, fun ⟨C₅, hC₅⟩ => ?_⟩
  set Cm := max |A| (max |C₁ 0| (max |C₁ 1| (max |C₁ 2| |C₅|))) with hCm
  have hA_le : A ≤ Cm := (le_abs_self A).trans (le_max_left _ _)
  have hC₁_le : ∀ k : Fin 3, C₁ k ≤ Cm := by
    intro k
    fin_cases k
    · exact (le_abs_self _).trans ((le_max_left _ _).trans (le_max_right _ _))
    · exact (le_abs_self _).trans
        ((le_max_left _ _).trans ((le_max_right _ _).trans (le_max_right _ _)))
    · exact (le_abs_self _).trans ((le_max_left _ _).trans
        ((le_max_right _ _).trans ((le_max_right _ _).trans (le_max_right _ _))))
  have hC₅_le : C₅ ≤ Cm := (le_abs_self _).trans ((le_max_right _ _).trans
    ((le_max_right _ _).trans ((le_max_right _ _).trans (le_max_right _ _))))
  have hCm0 : 0 ≤ Cm := (abs_nonneg A).trans (le_max_left _ _)
  -- the shifted potential on the level `r + s`
  have hu : ∀ s, s₀ ≤ s → ∀ y : LevelSetSpace (paperPotential f) r,
      shiftedPotential f p
        (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y) =
        r + s + (1 - paperPotential f p) := by
    intro s hs y
    have hy : paperPotential f y.1 = r := y.2
    change paperPotential f (flow (transportSection (g := g) hcrit hp h01) hc s y.1) +
      (1 - paperPotential f p) = _
    rw [transport_flow_shift hcrit hp h01 hc y.1 s (by rw [hy]; exact har)
      (by rw [hy]; linarith), hy]
  have e78 : (1 - 1 / 8 : ℝ) = 7 / 8 := by norm_num
  refine levelRotationFields_of_level_data hcrit hp h01 har hc hreg har
    (lt_add_of_pos_right r hs₀) hproper Ub γbar hframe hc0 hCm0 ?_ ?_ ?_
  · intro s hs y a b
    have hs' : s₀ ≤ s := by linarith
    rw [hu s hs' y]
    have h := hA s hs' y a b
    rw [e78] at h
    exact le_of_const_le h hA_le (Real.rpow_nonneg (by linarith) _)
      (mul_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _))
  · intro k s hs y a b
    have hs' : s₀ ≤ s := by linarith
    rw [hu s hs' y]
    exact le_of_const_le (hC₁ k s hs' y a b) (hC₁_le k) (Real.rpow_nonneg (by linarith) _)
      (mul_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _))
  · intro k x hx a b e
    have hx1 : 1 ≤ shiftedPotential f p x := by
      change 1 ≤ paperPotential f x + (1 - paperPotential f p)
      linarith
    exact le_of_const_le (hC₅ k x hx a b e) hC₅_le (Real.rpow_nonneg (by linarith) _)
      (by positivity)

end BryantVerification.LevelLift
