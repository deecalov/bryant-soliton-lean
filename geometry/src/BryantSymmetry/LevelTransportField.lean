import BryantSymmetry.SolitonLevelUmbilic
import DifferentialGeometry.Analysis.ODE.LinearGrowthComplete
import DifferentialGeometry.Analysis.ODE.Flow.Complete
import Mathlib.Analysis.SpecialFunctions.SmoothTransition

/-!
The vector field that transports the levels of the potential: `X = η(F) ∇F / |∇F|²`.

The cutoff `η` vanishes below `a₀` and equals one above `a₁`, with `F(p) < a₀ < a₁`, so `X` is
smooth on the whole soliton (it vanishes near the critical point `p`). `dF(X) = η(F)`, so the
flow of `X` raises the potential at unit speed above `a₁`. When `|∇F|² ≥ C / 2` above `a₀`,
`|X| ≤ √(2 / C)`; the soliton is complete, so `X` has global integral curves (library
`exists_globalIntegralCurve_of_linearGrowth`). This is the field `X / |X|²` of Section 3 of
Brendle, arXiv 1202.1264, cut off near the critical point.
-/

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold Topology ContDiff
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000
namespace BryantVerification.Roundness
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Analysis.ODE
open DifferentialGeometry.Topology.Morse
open BryantVerification.UpstreamAdapter BryantVerification.LevelGeometry
open BryantVerification.Symmetry BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

/-- The cutoff `η(t) = smoothTransition ((t - a₀) / (a₁ - a₀))`. -/
def levelCutoff (a₀ a₁ t : ℝ) : ℝ := Real.smoothTransition ((t - a₀) / (a₁ - a₀))

theorem levelCutoff_contDiff (a₀ a₁ : ℝ) : ContDiff ℝ ∞ (levelCutoff a₀ a₁) :=
  Real.smoothTransition.contDiff.comp ((contDiff_id.sub contDiff_const).div_const _)

theorem levelCutoff_eq_zero {a₀ a₁ t : ℝ} (h01 : a₀ < a₁) (ht : t ≤ a₀) :
    levelCutoff a₀ a₁ t = 0 :=
  Real.smoothTransition.zero_of_nonpos (div_nonpos_of_nonpos_of_nonneg (by linarith)
    (by linarith))

theorem levelCutoff_eq_one {a₀ a₁ t : ℝ} (h01 : a₀ < a₁) (ht : a₁ ≤ t) :
    levelCutoff a₀ a₁ t = 1 :=
  Real.smoothTransition.one_of_one_le (by rw [le_div_iff₀ (by linarith)]; linarith)

theorem levelCutoff_nonneg (a₀ a₁ t : ℝ) : 0 ≤ levelCutoff a₀ a₁ t := Real.smoothTransition.nonneg _

theorem levelCutoff_le_one (a₀ a₁ t : ℝ) : levelCutoff a₀ a₁ t ≤ 1 :=
  Real.smoothTransition.le_one _

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

/-- The coefficient `η(F) / |∇F|²` of the transport field. -/
def transportCoeff (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯)
    (a₀ a₁ : ℝ) (x : M) : ℝ :=
  levelCutoff a₀ a₁ (paperPotential f x) / normGradSqFun g (paperPotential f) x

/-- The transport field `X = η(F) ∇F / |∇F|²`. -/
def transportField (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯)
    (a₀ a₁ : ℝ) (x : M) : TangentSpace (model 3) x :=
  transportCoeff g f a₀ a₁ x • gradFun g (paperPotential f) x

omit [T2Space M] [SigmaCompactSpace M] in
/-- Away from the critical point `|∇F|² ≠ 0`. -/
theorem normGradSq_ne_zero_of_ne {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {x : M} (hx : x ≠ p) : normGradSqFun g (paperPotential f) x ≠ 0 :=
  fun h0 => hx (hcrit x (normGradSqFun_eq_zero_iff.mp h0))

omit [T2Space M] [SigmaCompactSpace M] in
/-- The coefficient of the transport field is smooth. -/
theorem transportCoeff_smooth {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) :
    ContMDiff (model 3) 𝓘(ℝ, ℝ) ∞ (transportCoeff g f a₀ a₁) := by
  intro x
  have hF := (paperPotential f).contMDiff
  have hη : ContMDiff (model 3) 𝓘(ℝ, ℝ) ∞ (fun y : M => levelCutoff a₀ a₁ (paperPotential f y)) :=
    (levelCutoff_contDiff a₀ a₁).comp_contMDiff hF
  by_cases hx : paperPotential f x < a₀
  · have hev : transportCoeff g f a₀ a₁ =ᶠ[𝓝 x] fun _ => (0 : ℝ) := by
      filter_upwards [(isOpen_lt hF.continuous continuous_const).mem_nhds hx] with y hy
      have hy' : paperPotential f y < a₀ := hy
      simp only [transportCoeff, levelCutoff_eq_zero h01 hy'.le, zero_div]
    exact contMDiffAt_const.congr_of_eventuallyEq hev
  · have hxp : x ≠ p := by
      intro hxp
      rw [hxp] at hx
      exact hx hp
    exact (hη x).div₀ ((normGradSqFun_contMDiff g hF) x) (normGradSq_ne_zero_of_ne hcrit hxp)

omit [T2Space M] [SigmaCompactSpace M] in
/-- The transport field is a smooth section. -/
theorem transportField_smooth {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) :
    ContMDiff (model 3) ((model 3).prod 𝓘(ℝ, Model 3)) ∞
      (fun x : M => (⟨x, transportField g f a₀ a₁ x⟩ : TangentBundle (model 3) M)) :=
  (transportCoeff_smooth hcrit hp h01).smul_section
    (Connection.gradFun_contMDiff_total_section g (paperPotential f).contMDiff)

omit [T2Space M] [SigmaCompactSpace M] in
/-- `dF(X) = η(F)`. -/
theorem transportField_potential {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) (x : M) :
    (show ℝ from mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f) x (transportField g f a₀ a₁ x)) =
      levelCutoff a₀ a₁ (paperPotential f x) := by
  have he : (show ℝ from mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f) x
      (transportField g f a₀ a₁ x)) =
      g.inner x (gradFun g (paperPotential f) x) (transportField g f a₀ a₁ x) :=
    (inner_gradFun g (paperPotential f) x _).symm
  rw [he]
  unfold transportField
  rw [map_smul, smul_eq_mul]
  change transportCoeff g f a₀ a₁ x * normGradSqFun g (paperPotential f) x = _
  unfold transportCoeff
  by_cases hxp : x = p
  · subst hxp
    rw [levelCutoff_eq_zero h01 hp.le, zero_div, zero_mul]
  · have hne := normGradSq_ne_zero_of_ne (g := g) hcrit hxp
    field_simp

omit [T2Space M] [SigmaCompactSpace M] in
/-- `|X| ≤ √(2 / C)` when `|∇F|² ≥ C / 2` above `a₀`. -/
theorem transportField_norm_le {a₀ a₁ C : ℝ} (hCpos : 0 < C) (h01 : a₀ < a₁)
    (hN : ∀ x : M, a₀ ≤ paperPotential f x → C / 2 ≤ normGradSqFun g (paperPotential f) x)
    (x : M) :
    Real.sqrt (g.inner x (transportField g f a₀ a₁ x) (transportField g f a₀ a₁ x)) ≤
      Real.sqrt (2 / C) := by
  apply Real.sqrt_le_sqrt
  unfold transportField
  rw [map_smul, smul_eq_mul, map_smul, smul_apply, smul_eq_mul]
  change transportCoeff g f a₀ a₁ x * (transportCoeff g f a₀ a₁ x *
    normGradSqFun g (paperPotential f) x) ≤ 2 / C
  unfold transportCoeff
  by_cases hx : paperPotential f x ≤ a₀
  · rw [levelCutoff_eq_zero h01 hx, zero_div, zero_mul]
    positivity
  · have hx' : a₀ ≤ paperPotential f x := le_of_lt (lt_of_not_ge hx)
    have hNx := hN x hx'
    have hN0 : 0 < normGradSqFun g (paperPotential f) x := by linarith
    have hη0 := levelCutoff_nonneg a₀ a₁ (paperPotential f x)
    have hη1 := levelCutoff_le_one a₀ a₁ (paperPotential f x)
    have e : levelCutoff a₀ a₁ (paperPotential f x) / normGradSqFun g (paperPotential f) x *
        (levelCutoff a₀ a₁ (paperPotential f x) / normGradSqFun g (paperPotential f) x *
          normGradSqFun g (paperPotential f) x) =
        levelCutoff a₀ a₁ (paperPotential f x) ^ 2 / normGradSqFun g (paperPotential f) x := by
      field_simp
    rw [e, div_le_div_iff₀ hN0 hCpos]
    have h2 : levelCutoff a₀ a₁ (paperPotential f x) ^ 2 ≤ 1 := by nlinarith
    nlinarith

/-- The transport field has global integral curves. -/
theorem transportField_complete (h : SteadyNoncollapsed3 g f kappa) {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ C : ℝ} (hCpos : 0 < C) (hp : paperPotential f p < a₀) (h01 : a₀ < a₁)
    (hN : ∀ x : M, a₀ ≤ paperPotential f x → C / 2 ≤ normGradSqFun g (paperPotential f) x) :
    ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (transportField g f a₀ a₁) := by
  have : ConnectedSpace M := h.connected
  let _ : T2Space (TangentBundle (model 3) M) :=
    BryantVerification.GlobalRadialChart.tangentBundle_t2Space
  refine exists_globalIntegralCurve_of_linearGrowth g h.complete (transportField g f a₀ a₁)
    (transportField_smooth hcrit hp h01) p (A := Real.sqrt (2 / C)) (Real.sqrt_nonneg _)
    (fun x => ?_)
  refine (transportField_norm_le hCpos h01 hN x).trans ?_
  have h1 : (1 : ℝ) ≤ 1 + (riemannianEDistOf g p x).toReal := by
    have := ENNReal.toReal_nonneg (a := riemannianEDistOf g p x)
    linarith
  exact le_mul_of_one_le_right (Real.sqrt_nonneg _) h1

end BryantVerification.Roundness
