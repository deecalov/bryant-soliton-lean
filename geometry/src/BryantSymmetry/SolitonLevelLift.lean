import BryantSymmetry.LevelLift
import BryantSymmetry.LevelTransportFlow
import BryantSymmetry.LevelTangentLie

/-!
# The lift of fields from a level of the soliton by the flow of `X / |X|²`

The transport field `Y = η(F) ∇F / |∇F|²` of Part 54 (with `η = 1` above `a₁`) moves the levels
of the potential by the time above `a₁`, also backwards (`transport_flow_shift`: the potential
grows at most at rate one along the flow, so going back by `t` from a point above `a₁ - t` stays
above `a₁`).  Hence the general lift of Part 67 applies to every regular level `{F = r}`,
`r > a₁`: every smooth vector field `Ū` on the level gives a smooth vector field `U` on the soliton
which is

* tangent to the levels: `g(U, ∇F) = 0` everywhere (`steady_lift_tangent`);
* subject to equation (13) of Section 3 of
  [Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264) above the cut-off:
  `[U, ∇F] = φ ∇F` (`steady_lift_bracket`), since `[U, Y] = 0` there (Part 67) and
  `∇F = |∇F|² Y` (Part 66).

These are the first two clauses of the hypothesis `LevelRotationFields` of Part 62.
-/

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold Topology ContDiff
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.LevelLift
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Analysis.ODE DifferentialGeometry.Topology.Morse
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
open BryantVerification.Roundness
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯}

/-- The transport field as a smooth section. -/
def transportSection {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) :
    Cₛ^∞⟮model 3; MorseModel (2 + 1), (TangentSpace (model 3) : M → Type _)⟯ :=
  ⟨transportField g f a₀ a₁, transportField_smooth hcrit hp h01⟩

omit [SigmaCompactSpace M] in
/-- **The transport flow moves the levels above `a₁` by the time**, forwards and backwards. -/
theorem transport_flow_shift {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧
      IsMIntegralCurve γ (fun y : M ↦ transportSection (g := g) hcrit hp h01 y)) :
    ∀ x t, a₁ < paperPotential f x → a₁ < paperPotential f x + t →
      paperPotential f (flow (transportSection (g := g) hcrit hp h01) hc t x) =
        paperPotential f x + t := by
  intro x t hx ht
  have hint : ∀ z : M, IsMIntegralCurve
      (fun s ↦ flow (transportSection (g := g) hcrit hp h01) hc s z) (transportField g f a₀ a₁) :=
    fun z ↦ curveAt_integralCurve _ hc z
  have hz0 : ∀ z : M, flow (transportSection (g := g) hcrit hp h01) hc 0 z = z :=
    flow_zero _ hc
  rcases le_or_gt 0 t with ht0 | ht0
  · have h := transport_potential_curve hcrit hp h01 (hint x) (by rw [hz0]; exact hx.le) ht0
    simpa only [hz0] using h
  · -- going back: the potential decreases at most at rate one
    set z := flow (transportSection (g := g) hcrit hp h01) hc t x with hzdef
    have hd : ∀ s, HasDerivAt
        (fun s ↦ paperPotential f (flow (transportSection (g := g) hcrit hp h01) hc s x))
        (levelCutoff a₀ a₁ (paperPotential f
          (flow (transportSection (g := g) hcrit hp h01) hc s x))) s := by
      intro s
      have h1 := hasDerivAt_df_comp_integralCurve (paperPotential f) (paperPotential f).contMDiff
        (transportField g f a₀ a₁) (hint x) s
      rw [show (mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f)
          (flow (transportSection (g := g) hcrit hp h01) hc s x))
          (transportField g f a₀ a₁ (flow (transportSection (g := g) hcrit hp h01) hc s x)) =
          levelCutoff a₀ a₁ (paperPotential f
            (flow (transportSection (g := g) hcrit hp h01) hc s x)) from
        transportField_potential hcrit hp h01 _] at h1
      exact h1
    have hbound := norm_image_sub_le_of_norm_deriv_le_segment'
      (f := fun s ↦ paperPotential f (flow (transportSection (g := g) hcrit hp h01) hc s x))
      (C := 1) (a := t) (b := 0) (fun s _ ↦ (hd s).hasDerivWithinAt)
      (fun s _ ↦ by
        rw [Real.norm_eq_abs, abs_of_nonneg (levelCutoff_nonneg _ _ _)]
        exact levelCutoff_le_one _ _ _) 0 ⟨ht0.le, le_rfl⟩
    rw [Real.norm_eq_abs, hz0] at hbound
    have hzlow : paperPotential f x + t ≤ paperPotential f z := by
      have := (abs_le.mp hbound).2
      linarith
    -- forward from `z`
    have h := transport_potential_curve hcrit hp h01 (hint z) (by rw [hz0]; linarith)
      (s := -t) (by linarith)
    rw [hz0, ← flow_add, show t + -t = 0 by ring, hz0] at h
    linarith

omit [SigmaCompactSpace M] in
/-- **The lifted fields are tangent to the levels**: `g(U, ∇F) = 0`. -/
theorem steady_lift_tangent {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ r : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) (har : a₁ < r)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧
      IsMIntegralCurve γ (fun y : M ↦ transportSection (g := g) hcrit hp h01 y))
    (hreg : ∀ x : M, paperPotential f x = r →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x)
    {a₂ a₃ : ℝ} (h2 : a₁ < a₂) (h23 : a₂ < a₃) :
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    ∀ (Ub : Cₛ^∞⟮𝓘(ℝ, MorseModel 2); MorseModel 2,
      (TangentSpace 𝓘(ℝ, MorseModel 2) : LevelSetSpace (paperPotential f) r → Type _)⟯) (x : M),
    g.inner x (liftField (transportSection (g := g) hcrit hp h01) hc har
      (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) h2 h23 Ub x)
      (potentialGradientSection g f x) = 0 := by
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  intro Ub x
  have h := liftField_tangent (transportSection (g := g) hcrit hp h01) hc har
    (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) h2 h23 Ub x
  rw [g.symm]
  change g.inner x (gradFun g (paperPotential f) x) _ = 0
  rw [inner_gradFun]
  exact h

omit [SigmaCompactSpace M] in
/-- **Equation (13) for the lifted fields**: above the cut-off `[U, ∇F] = φ ∇F`. -/
theorem steady_lift_bracket {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ r : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) (har : a₁ < r)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧
      IsMIntegralCurve γ (fun y : M ↦ transportSection (g := g) hcrit hp h01 y))
    (hreg : ∀ x : M, paperPotential f x = r →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x)
    {a₂ a₃ : ℝ} (h2 : a₁ < a₂) (h23 : a₂ < a₃) :
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    ∀ (Ub : Cₛ^∞⟮𝓘(ℝ, MorseModel 2); MorseModel 2,
      (TangentSpace 𝓘(ℝ, MorseModel 2) : LevelSetSpace (paperPotential f) r → Type _)⟯) {x : M},
    a₃ < paperPotential f x → ∃ φ : ℝ,
      VectorField.mlieBracket (model 3) (liftField (transportSection (g := g) hcrit hp h01) hc har
        (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) h2 h23 Ub)
        (potentialGradientSection g f) x = φ • potentialGradientSection g f x := by
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  intro Ub x hx
  set Y := transportSection (g := g) hcrit hp h01 with hYdef
  set U := liftField Y hc har (paperPotential f).contMDiff hreg
    (transport_flow_shift hcrit hp h01 hc) h2 h23 Ub with hUdef
  have hcomm := liftField_bracket g Y hc har (paperPotential f).contMDiff hreg
    (transport_flow_shift hcrit hp h01 hc) h2 h23 Ub hx
  have hxp : x ≠ p := by
    intro hxp
    rw [hxp] at hx
    linarith
  have hN : normGradSqFun g (paperPotential f) x ≠ 0 := normGradSq_ne_zero_of_ne hcrit hxp
  -- `∇F = |∇F|² Y` near `x`
  have hXY : (fun y : M ↦ potentialGradientSection g f y) =ᶠ[𝓝 x]
      fun y ↦ normGradSqFun g (paperPotential f) y • Y y := by
    filter_upwards [(isOpen_lt continuous_const (paperPotential f).contMDiff.continuous).mem_nhds
      (show a₁ < paperPotential f x by linarith)] with y hy
    have hyp : y ≠ p := by
      intro hyp
      rw [hyp] at hy
      linarith
    have hNy : normGradSqFun g (paperPotential f) y ≠ 0 := normGradSq_ne_zero_of_ne hcrit hyp
    change gradFun g (paperPotential f) y = normGradSqFun g (paperPotential f) y •
      transportField g f a₀ a₁ y
    unfold transportField transportCoeff
    rw [levelCutoff_eq_one h01 hy.le, smul_smul, mul_one_div_cancel hNy, one_smul]
  have hd : MDifferentiableAt (model 3) 𝓘(ℝ, ℝ) (normGradSqFun g (paperPotential f)) x :=
    ((normGradSqFun_contMDiff g (paperPotential f).contMDiff) x).mdifferentiableAt (by simp)
  have hYd : MDifferentiableAt (model 3) (model 3).tangent
      (fun y ↦ (⟨y, Y y⟩ : TangentBundle (model 3) M)) x :=
    (Y.contMDiff x).mdifferentiableAt (by simp)
  exact ⟨_, Interpolation.bracket_parallel_of_commute (fun y ↦ U y)
    (fun y ↦ potentialGradientSection g f y) (fun y ↦ Y y) (normGradSqFun g (paperPotential f)) x
    hd hYd hXY hN hcomm⟩

end BryantVerification.LevelLift
