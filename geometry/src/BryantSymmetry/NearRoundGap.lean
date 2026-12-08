import BryantSymmetry.RoundSphereProjection
import BryantSymmetry.NearMetricComparison
import DifferentialGeometry.Analysis.Integration.ConformalScalarCurvature

/-!
# The spectral gap of a nearly round two-sphere with approximate conformal fields

Let `γ` be a Riemannian metric on the unit sphere `S²` with `(1 - ε) ρ² g₀ ≤ γ ≤ (1 + ε) ρ² g₀`,
and let `X_j` (`j = 0, 1, 2`) be conformal vector fields of `γ` whose divergences are close to
those of the conformal gradients of the round sphere, `div_γ X_j ≈ -2 x_j`, in the relative
`L²` sense `∫ (div_γ X_j + 2 x_j)² dμ_γ ≤ η² |S²|_γ`. Let `ψ` be a smooth function which differs
from the scalar curvature of `γ` by at most `β`.

* `integral_scalar_mul_divergence_eq_zero`: the Kazdan–Warner identity of the library in the form
  `∫ R_γ div_γ X dμ_γ = 0` (with the integration by parts of the library);
* `kw_moment_bound`: the first moments `b_j = ∫ x_j ψ dμ₀` satisfy
  `b_j² ≤ (6 η² + ε²) A₀ ∫ (ψ - t)² dμ₀ + (6 η² + 12) β² A₀²`, `t` the round mean of `ψ`:
  from `∫ (R_γ - t) div_γ X_j dμ_γ = 0` one gets
  `2 ρ² b_j = ∫ (R_γ - t) e_j dμ_γ - 2 ∫ (R_γ - ψ) x_j dμ_γ - 2 ∫ (θ - ρ²) (ψ - t) x_j dμ₀`
  (`e_j = div_γ X_j + 2 x_j`, `θ` the volume density of `γ` with respect to `g₀`), and each term
  is estimated by Cauchy–Schwarz;
* **`near_round_gap`**: for `ε, η ≤ 1/100`,
  `4 ∫ (ψ - t)² dμ_γ ≤ ρ² (∫ |∇ψ|²_γ dμ_γ + 650 β² A₀)`.
  With the round gap with defect of Part 93, `6 ∫ (ψ - t)² dμ₀ ≤ ∫ |∇ψ|²₀ dμ₀ + (18 / A₀) Σ b_j²`,
  the comparison of the energies `(1 - ε) ∫ |∇ψ|²₀ dμ₀ ≤ (1 + ε) ∫ |∇ψ|²_γ dμ_γ` and of the `L²`
  norms `∫ (ψ - t)² dμ_γ ≤ (1 + ε) ρ² ∫ (ψ - t)² dμ₀`.

On a level of the soliton with `ρ² = 2 u / C` this is the inequality of Lemma 2.10 of
[Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264) with the constant `2` in place of the
optimal `3`: the eigenvalue `6 / ρ²` of the round sphere leaves room for the errors.
-/

noncomputable section
open Bundle Manifold Set Metric MeasureTheory
open scoped Manifold ContDiff InnerProductSpace RealInnerProductSpace
set_option maxHeartbeats 1600000

namespace BryantVerification.RoundSphere
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Integral DifferentialGeometry.Integral.Measure
open DifferentialGeometry.Integral.DivergenceTheorem
open BryantVerification.NearRound

local notation "g₀" => roundMetric (E := E3) (n := 2)
local notation "μ₀" => riemannianVolumeMeasure (I := 𝓡 2) (M := S2) g₀
local notation "vol[" γ "]" => riemannianVolumeMeasure (I := 𝓡 2) (M := S2) γ

private local instance : MeasurableSpace S2 := borel S2
private local instance : BorelSpace S2 := ⟨rfl⟩

/-- A smooth vector field on the unit sphere. -/
abbrev SphereField : Type :=
  Cₛ^∞⟮𝓡 2; EuclideanSpace ℝ (Fin 2), (TangentSpace (𝓡 2) : S2 → Type _)⟯

/-- Continuous functions are integrable for the volume of any metric on the sphere. -/
theorem integrable_vol (γ : SmoothRiemannianMetric (𝓡 2) S2) {F : S2 → ℝ} (hF : Continuous F) :
    Integrable F vol[γ] := by
  have := riemannianVolumeMeasure_isFiniteMeasureOnCompacts (I := 𝓡 2) (M := S2) γ
  exact hF.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)

/-- **Kazdan–Warner**: `∫ R_γ div_γ X dμ_γ = 0` for a conformal vector field `X` of `γ`. -/
theorem integral_scalar_mul_divergence_eq_zero (γ : SmoothRiemannianMetric (𝓡 2) S2)
    (X : SphereField) (hX : IsConformalVectorField γ X) :
    ∫ x, metricScalarAt γ x * divergenceG γ X x ∂vol[γ] = 0 := by
  have h := kazdan_warner γ (by simp) X hX
  simp_rw [inner_gradientFun] at h
  have h' : ∫ x, tangentSectionAction X (metricScalarAt γ) x ∂vol[γ] = 0 := h
  rw [integral_tangentSectionAction_eq_neg_integral_smul_divergence γ (metricScalar_smooth γ) X
    (HasCompactSupport.of_compactSpace _)] at h'
  linarith

/-- The algebra of the first moments. -/
theorem kw_algebra {ρ b P Q S N A Aγ β η ε : ℝ} (hρ : 0 < ρ) (hA : 0 ≤ A) (hN : 0 ≤ N)
    (hAγ0 : 0 ≤ Aγ) (hAγ : Aγ ≤ 2 * ρ * A) (hε1 : ε ≤ 1)
    (hb : 2 * ρ * b = P - 2 * Q - 2 * S)
    (hP : P ^ 2 ≤ (2 * ((1 + ε) * ρ * N) + 2 * (β ^ 2 * Aγ)) * (η ^ 2 * Aγ))
    (hQ : Q ^ 2 ≤ (β ^ 2 * Aγ) * Aγ)
    (hS : S ^ 2 ≤ (ε ^ 2 * ρ ^ 2 * N) * (A / 3)) :
    b ^ 2 ≤ (6 * η ^ 2 + ε ^ 2) * A * N + (6 * η ^ 2 + 12) * β ^ 2 * A ^ 2 := by
  have h1 : 2 * ((1 + ε) * ρ * N) + 2 * (β ^ 2 * Aγ) ≤ 4 * ρ * N + 4 * ρ * β ^ 2 * A := by
    have : (1 + ε) * ρ * N ≤ 2 * ρ * N := by
      have := mul_nonneg (mul_nonneg (sub_nonneg.mpr hε1) hρ.le) hN
      nlinarith
    have : β ^ 2 * Aγ ≤ β ^ 2 * (2 * ρ * A) := mul_le_mul_of_nonneg_left hAγ (sq_nonneg β)
    nlinarith
  have h2 : η ^ 2 * Aγ ≤ η ^ 2 * (2 * ρ * A) := mul_le_mul_of_nonneg_left hAγ (sq_nonneg η)
  have hP' : P ^ 2 ≤ (4 * ρ * N + 4 * ρ * β ^ 2 * A) * (η ^ 2 * (2 * ρ * A)) :=
    hP.trans (mul_le_mul h1 h2 (mul_nonneg (sq_nonneg η) hAγ0) (by positivity))
  have hQ' : Q ^ 2 ≤ β ^ 2 * (2 * ρ * A) * (2 * ρ * A) := by
    refine hQ.trans ?_
    have := mul_le_mul_of_nonneg_left hAγ (sq_nonneg β)
    exact mul_le_mul this hAγ hAγ0 (by positivity)
  have h3 : (P - 2 * Q - 2 * S) ^ 2 ≤ 3 * (P ^ 2 + 4 * Q ^ 2 + 4 * S ^ 2) := by
    nlinarith [sq_nonneg (P + Q), sq_nonneg (P + S), sq_nonneg (Q - S),
      sq_nonneg (P + 2 * Q), sq_nonneg (P + 2 * S), sq_nonneg (2 * Q - 2 * S)]
  have h4 : 4 * ρ ^ 2 * b ^ 2 ≤ ρ ^ 2 * (4 * ((6 * η ^ 2 + ε ^ 2) * A * N +
      (6 * η ^ 2 + 12) * β ^ 2 * A ^ 2)) := by
    have e : 4 * ρ ^ 2 * b ^ 2 = (2 * ρ * b) ^ 2 := by ring
    rw [e, hb]
    refine h3.trans ?_
    nlinarith [hP', hQ', hS]
  have hρ2 : 0 < 4 * ρ ^ 2 := by positivity
  have h5 : 4 * ρ ^ 2 * b ^ 2 ≤ 4 * ρ ^ 2 * ((6 * η ^ 2 + ε ^ 2) * A * N +
      (6 * η ^ 2 + 12) * β ^ 2 * A ^ 2) := by
    calc 4 * ρ ^ 2 * b ^ 2 ≤ ρ ^ 2 * (4 * ((6 * η ^ 2 + ε ^ 2) * A * N +
        (6 * η ^ 2 + 12) * β ^ 2 * A ^ 2)) := h4
      _ = _ := by ring
  exact le_of_mul_le_mul_left h5 hρ2

/-- Continuous functions are integrable for a finite measure on the sphere. -/
theorem int_of_cont {μ : Measure S2} [IsFiniteMeasure μ] {F : S2 → ℝ} (hF : Continuous F) :
    Integrable F μ :=
  hF.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)

/-- **The first moments, abstract form**: the estimate of `kw_moment_bound` for continuous
functions `R` (scalar curvature), `ψ`, `D` (divergence), `x_j`, `θ` (volume density) and two
finite measures related by `θ`. -/
theorem kw_moment_core {μγ ν₀ : Measure S2} [IsFiniteMeasure μγ] [IsFiniteMeasure ν₀]
    {R ψ D xj θ : S2 → ℝ} {t ρ ε η β A : ℝ}
    (cR : Continuous R) (cψ : Continuous ψ) (cD : Continuous D) (cx : Continuous xj)
    (cθ : Continuous θ)
    (hρ : 0 < ρ) (hA : 0 < A) (hε0 : 0 ≤ ε) (hε1 : ε ≤ 1)
    (conv : ∀ F : S2 → ℝ, ∫ x, F x ∂μγ = ∫ x, θ x * F x ∂ν₀)
    (hθ : ∀ x, (1 - ε) * ρ ≤ θ x ∧ θ x ≤ (1 + ε) * ρ)
    (hA₀ : Measure.real ν₀ univ = A)
    (KW1 : ∫ x, R x * D x ∂μγ = 0) (KW2 : ∫ x, D x ∂μγ = 0)
    (hx0 : ∫ x, xj x ∂ν₀ = 0) (hx2 : ∫ x, xj x ^ 2 ∂ν₀ = A / 3) (hx1 : ∀ x, |xj x| ≤ 1)
    (hgauss : ∀ x, |R x - ψ x| ≤ β)
    (hdiv : ∫ x, (D x + 2 * xj x) ^ 2 ∂μγ ≤ η ^ 2 * Measure.real μγ univ) :
    (∫ x, xj x * ψ x ∂ν₀) ^ 2 ≤
      (6 * η ^ 2 + ε ^ 2) * A * ∫ x, (ψ x - t) ^ 2 ∂ν₀ +
        (6 * η ^ 2 + 12) * β ^ 2 * A ^ 2 := by
  have cψt : Continuous (fun x => ψ x - t) := cψ.sub continuous_const
  -- the area of `μγ`
  have hAγθ : Measure.real μγ univ = ∫ x, θ x ∂ν₀ := by
    have h := conv (fun _ => (1 : ℝ))
    rw [integral_const, smul_eq_mul, mul_one] at h
    rw [h]
    simp only [mul_one]
  have hAγle : Measure.real μγ univ ≤ 2 * ρ * A := by
    rw [hAγθ]
    calc ∫ x, θ x ∂ν₀ ≤ ∫ _x, (1 + ε) * ρ ∂ν₀ :=
          integral_mono (int_of_cont cθ) (integrable_const _) (fun x => (hθ x).2)
      _ = (1 + ε) * ρ * A := by rw [integral_const, smul_eq_mul, hA₀]; ring
      _ ≤ 2 * ρ * A := by
          have := mul_nonneg (mul_nonneg (sub_nonneg.mpr hε1) hρ.le) hA.le
          nlinarith
  have hAγ0 : 0 ≤ Measure.real μγ univ := measureReal_nonneg
  -- `∫ (ψ - t) x_j dν₀ = b`
  have hb' : ∫ x, (ψ x - t) * xj x ∂ν₀ = ∫ x, xj x * ψ x ∂ν₀ := by
    have e : ∀ x, (ψ x - t) * xj x = xj x * ψ x - t * xj x := fun x => by ring
    have i1 : Integrable (fun x => xj x * ψ x) ν₀ := int_of_cont (cx.mul cψ)
    have i2 : Integrable (fun x => t * xj x) ν₀ := int_of_cont (continuous_const.mul cx)
    simp only [e]
    rw [integral_sub i1 i2, integral_const_mul, hx0, mul_zero, sub_zero]
  -- `∫ (ψ - t) x_j dμγ = ρ b + S`
  have hfx : ∫ x, (ψ x - t) * xj x ∂μγ =
      ρ * ∫ x, xj x * ψ x ∂ν₀ + ∫ x, ((θ x - ρ) * (ψ x - t)) * xj x ∂ν₀ := by
    rw [conv]
    have e : ∀ x, θ x * ((ψ x - t) * xj x) =
        ρ * ((ψ x - t) * xj x) + ((θ x - ρ) * (ψ x - t)) * xj x := fun x => by ring
    have i1 : Integrable (fun x => ρ * ((ψ x - t) * xj x)) ν₀ :=
      int_of_cont (continuous_const.mul (cψt.mul cx))
    have i2 : Integrable (fun x => ((θ x - ρ) * (ψ x - t)) * xj x) ν₀ :=
      int_of_cont (((cθ.sub continuous_const).mul cψt).mul cx)
    simp only [e]
    rw [integral_add i1 i2, integral_const_mul, hb']
  -- the identity `2 ρ b = P - 2 Q - 2 S`
  have hid : 2 * ρ * ∫ x, xj x * ψ x ∂ν₀ =
      (∫ x, (R x - t) * (D x + 2 * xj x) ∂μγ) - 2 * (∫ x, (R x - ψ x) * xj x ∂μγ) -
        2 * ∫ x, ((θ x - ρ) * (ψ x - t)) * xj x ∂ν₀ := by
    have e : ∀ x, (R x - t) * (D x + 2 * xj x) =
        (R x * D x - t * D x) + (2 * ((R x - ψ x) * xj x) + 2 * ((ψ x - t) * xj x)) :=
      fun x => by ring
    have i1 : Integrable (fun x => R x * D x - t * D x) μγ :=
      int_of_cont ((cR.mul cD).sub (continuous_const.mul cD))
    have i2 : Integrable (fun x => 2 * ((R x - ψ x) * xj x) + 2 * ((ψ x - t) * xj x)) μγ :=
      int_of_cont ((continuous_const.mul ((cR.sub cψ).mul cx)).add
        (continuous_const.mul (cψt.mul cx)))
    have i3 : Integrable (fun x => R x * D x) μγ := int_of_cont (cR.mul cD)
    have i4 : Integrable (fun x => t * D x) μγ := int_of_cont (continuous_const.mul cD)
    have i5 : Integrable (fun x => 2 * ((R x - ψ x) * xj x)) μγ :=
      int_of_cont (continuous_const.mul ((cR.sub cψ).mul cx))
    have i6 : Integrable (fun x => 2 * ((ψ x - t) * xj x)) μγ :=
      int_of_cont (continuous_const.mul (cψt.mul cx))
    have hP2 : ∫ x, (R x - t) * (D x + 2 * xj x) ∂μγ =
        (∫ x, R x * D x ∂μγ - t * ∫ x, D x ∂μγ) +
          (2 * (∫ x, (R x - ψ x) * xj x ∂μγ) + 2 * ∫ x, (ψ x - t) * xj x ∂μγ) := by
      simp only [e]
      rw [integral_add i1 i2, integral_sub i3 i4, integral_add i5 i6, integral_const_mul,
        integral_const_mul, integral_const_mul]
    rw [hP2, KW1, KW2, hfx]
    ring
  -- the pointwise bound `|R - ψ| ≤ β`
  have hRψ2 : ∀ x, (R x - ψ x) ^ 2 ≤ β ^ 2 := fun x => by
    rw [← sq_abs]
    exact pow_le_pow_left₀ (abs_nonneg _) (hgauss x) 2
  have hRψ : ∫ x, (R x - ψ x) ^ 2 ∂μγ ≤ β ^ 2 * Measure.real μγ univ := by
    calc ∫ x, (R x - ψ x) ^ 2 ∂μγ ≤ ∫ _x, β ^ 2 ∂μγ :=
          integral_mono (int_of_cont ((cR.sub cψ).pow 2)) (integrable_const _) hRψ2
      _ = β ^ 2 * Measure.real μγ univ := by rw [integral_const, smul_eq_mul]; ring
  -- the bound on `P`
  have hψt : ∫ x, (ψ x - t) ^ 2 ∂μγ ≤ (1 + ε) * ρ * ∫ x, (ψ x - t) ^ 2 ∂ν₀ := by
    rw [conv, ← integral_const_mul]
    refine integral_mono (int_of_cont (cθ.mul (cψt.pow 2)))
      (int_of_cont (continuous_const.mul (cψt.pow 2))) (fun x => ?_)
    exact mul_le_mul_of_nonneg_right (hθ x).2 (sq_nonneg _)
  have hRt : ∫ x, (R x - t) ^ 2 ∂μγ ≤
      2 * ((1 + ε) * ρ * ∫ x, (ψ x - t) ^ 2 ∂ν₀) + 2 * (β ^ 2 * Measure.real μγ univ) := by
    have hpt : ∀ x, (R x - t) ^ 2 ≤ 2 * (ψ x - t) ^ 2 + 2 * (R x - ψ x) ^ 2 := fun x => by
      nlinarith [sq_nonneg (R x - ψ x - (ψ x - t))]
    have i1 : Integrable (fun x => 2 * (ψ x - t) ^ 2) μγ :=
      int_of_cont (continuous_const.mul (cψt.pow 2))
    have i2 : Integrable (fun x => 2 * (R x - ψ x) ^ 2) μγ :=
      int_of_cont (continuous_const.mul ((cR.sub cψ).pow 2))
    have i3 : Integrable (fun x => 2 * (ψ x - t) ^ 2 + 2 * (R x - ψ x) ^ 2) μγ := i1.add i2
    have hm := integral_mono (int_of_cont ((cR.sub continuous_const).pow 2)) i3 hpt
    refine hm.trans ?_
    rw [integral_add i1 i2, integral_const_mul, integral_const_mul]
    linarith
  have hN0 : 0 ≤ ∫ x, (ψ x - t) ^ 2 ∂ν₀ := integral_nonneg fun x => sq_nonneg _
  have hPb : (∫ x, (R x - t) * (D x + 2 * xj x) ∂μγ) ^ 2 ≤
      (2 * ((1 + ε) * ρ * ∫ x, (ψ x - t) ^ 2 ∂ν₀) + 2 * (β ^ 2 * Measure.real μγ univ)) *
        (η ^ 2 * Measure.real μγ univ) := by
    have hcs := integral_mul_sq_le (μ := μγ) (F := fun x => R x - t)
      (G := fun x => D x + 2 * xj x)
      (int_of_cont ((cR.sub continuous_const).pow 2))
      (int_of_cont ((cD.add (continuous_const.mul cx)).pow 2))
      (int_of_cont ((cR.sub continuous_const).mul (cD.add (continuous_const.mul cx))))
    refine hcs.trans (mul_le_mul hRt hdiv (integral_nonneg fun x => sq_nonneg _) ?_)
    have h1 : 0 ≤ (1 + ε) * ρ * ∫ x, (ψ x - t) ^ 2 ∂ν₀ :=
      mul_nonneg (mul_nonneg (by linarith) hρ.le) hN0
    have h2 : 0 ≤ β ^ 2 * Measure.real μγ univ := mul_nonneg (sq_nonneg _) hAγ0
    linarith
  -- the bound on `Q`
  have hQb : (∫ x, (R x - ψ x) * xj x ∂μγ) ^ 2 ≤
      (β ^ 2 * Measure.real μγ univ) * Measure.real μγ univ := by
    have hcs := integral_mul_sq_le (μ := μγ) (F := fun x => R x - ψ x) (G := xj)
      (int_of_cont ((cR.sub cψ).pow 2)) (int_of_cont (cx.pow 2))
      (int_of_cont ((cR.sub cψ).mul cx))
    refine hcs.trans (mul_le_mul hRψ ?_ (integral_nonneg fun x => sq_nonneg _)
      (mul_nonneg (sq_nonneg _) hAγ0))
    have hpt2 : ∀ x, xj x ^ 2 ≤ 1 := fun x => by
      rw [← sq_abs]
      calc |xj x| ^ 2 ≤ 1 ^ 2 := pow_le_pow_left₀ (abs_nonneg _) (hx1 x) 2
        _ = 1 := by norm_num
    calc ∫ x, xj x ^ 2 ∂μγ ≤ ∫ _x, (1 : ℝ) ∂μγ :=
          integral_mono (int_of_cont (cx.pow 2)) (integrable_const _) hpt2
      _ = Measure.real μγ univ := by rw [integral_const, smul_eq_mul, mul_one]
  -- the bound on `S`
  have hSb : (∫ x, ((θ x - ρ) * (ψ x - t)) * xj x ∂ν₀) ^ 2 ≤
      (ε ^ 2 * ρ ^ 2 * ∫ x, (ψ x - t) ^ 2 ∂ν₀) * (A / 3) := by
    have hcs := integral_mul_sq_le (μ := ν₀) (F := fun x => (θ x - ρ) * (ψ x - t)) (G := xj)
      (int_of_cont (((cθ.sub continuous_const).mul cψt).pow 2))
      (int_of_cont (cx.pow 2))
      (int_of_cont (((cθ.sub continuous_const).mul cψt).mul cx))
    rw [hx2] at hcs
    refine hcs.trans (mul_le_mul_of_nonneg_right ?_ (by positivity))
    rw [← integral_const_mul]
    refine integral_mono (int_of_cont (((cθ.sub continuous_const).mul cψt).pow 2))
      (int_of_cont (continuous_const.mul (cψt.pow 2))) (fun x => ?_)
    have h1 : |θ x - ρ| ≤ ε * ρ := by
      rw [abs_le]
      constructor <;> nlinarith [(hθ x).1, (hθ x).2]
    have h2 : (θ x - ρ) ^ 2 ≤ (ε * ρ) ^ 2 := by
      rw [← sq_abs]
      exact pow_le_pow_left₀ (abs_nonneg _) h1 2
    calc ((θ x - ρ) * (ψ x - t)) ^ 2 = (θ x - ρ) ^ 2 * (ψ x - t) ^ 2 := by ring
      _ ≤ (ε * ρ) ^ 2 * (ψ x - t) ^ 2 := mul_le_mul_of_nonneg_right h2 (sq_nonneg _)
      _ = ε ^ 2 * ρ ^ 2 * (ψ x - t) ^ 2 := by ring
  exact kw_algebra hρ hA.le hN0 hAγ0 hAγle hε1 hid hPb hQb hSb

/-- **The first moments of `ψ` are small** (Kazdan–Warner with approximate conformal fields). -/
theorem kw_moment_bound (γ : SmoothRiemannianMetric (𝓡 2) S2) {ρsq ε η β : ℝ}
    (hρ : 0 < ρsq) (hε0 : 0 ≤ ε) (hε1 : ε ≤ 1)
    (hθ : ∀ x, (1 - ε) * ρsq ≤ riemannianVolumeDensity g₀ γ x ∧
      riemannianVolumeDensity g₀ γ x ≤ (1 + ε) * ρsq)
    (X : SphereField) (hX : IsConformalVectorField γ X) (j : Fin (2 + 1))
    (hdiv : ∫ x, (divergenceG γ X x + 2 * ⟪e3 j, (x : E3)⟫) ^ 2 ∂vol[γ] ≤
      η ^ 2 * Measure.real vol[γ] univ)
    (ψ : C^∞⟮𝓡 2, S2; ℝ⟯) (hgauss : ∀ x, |metricScalarAt γ x - ψ x| ≤ β) :
    (∫ y, ⟪e3 j, (y : E3)⟫ * ψ y ∂μ₀) ^ 2 ≤
      (6 * η ^ 2 + ε ^ 2) * roundArea * ∫ y, (ψ y - (∫ z, ψ z ∂μ₀) / roundArea) ^ 2 ∂μ₀ +
        (6 * η ^ 2 + 12) * β ^ 2 * roundArea ^ 2 := by
  have := riemannianVolumeMeasure_isFiniteMeasure_of_compactSpace (I := 𝓡 2) (M := S2) γ
  have := riemannianVolumeMeasure_isFiniteMeasure_of_compactSpace (I := 𝓡 2) (M := S2) g₀
  exact kw_moment_core (μγ := vol[γ]) (ν₀ := μ₀) (R := fun x => metricScalarAt γ x)
    (ψ := fun x => ψ x) (D := fun x => divergenceG γ X x) (xj := fun y => ⟪e3 j, (y : E3)⟫)
    (θ := riemannianVolumeDensity g₀ γ)
    (metricScalar_smooth γ).continuous ψ.contMDiff.continuous
    (divergence_g_contMDiff γ X).continuous (continuous_coord (e3 j))
    (riemannianVolumeDensity_contMDiff g₀ γ).continuous
    hρ roundArea_pos hε0 hε1 (fun F => integral_eq_integral_density_mul g₀ γ F) hθ rfl
    (integral_scalar_mul_divergence_eq_zero γ X hX) (integral_divergence_eq_zero_of_compact γ X)
    (integral_coord (e3 j)) (integral_coord_sq j)
    (fun x => abs_coord_le_one (e3 j) (e3.orthonormal.1 j) x) hgauss hdiv

/-- The final algebra of the nearly round gap. -/
theorem near_round_algebra {ρ ε η N E0 Eγ L β A Sb : ℝ} (hρ : 0 < ρ) (hε0 : 0 ≤ ε)
    (hε : ε ≤ 1 / 100) (hη0 : 0 ≤ η) (hη : η ≤ 1 / 100) (hN : 0 ≤ N) (hA : 0 < A)
    (h6 : 6 * N ≤ E0 + 18 / A * Sb)
    (hSb : Sb ≤ 3 * ((6 * η ^ 2 + ε ^ 2) * A * N + (6 * η ^ 2 + 12) * β ^ 2 * A ^ 2))
    (hE : (1 - ε) * E0 ≤ (1 + ε) * Eγ)
    (hL : L ≤ (1 + ε) * ρ * N) :
    4 * L ≤ ρ * (Eγ + 650 * β ^ 2 * A) := by
  have h18 : 18 / A * Sb ≤ 54 * (6 * η ^ 2 + ε ^ 2) * N + 54 * (6 * η ^ 2 + 12) * β ^ 2 * A := by
    have h := mul_le_mul_of_nonneg_left hSb (div_nonneg (by norm_num : (0 : ℝ) ≤ 18) hA.le)
    refine h.trans (le_of_eq ?_)
    field_simp
    ring
  have hη2 : η ^ 2 ≤ 1 / 10000 := by nlinarith
  have hε2 : ε ^ 2 ≤ 1 / 10000 := by nlinarith
  have hc1 : 54 * (6 * η ^ 2 + ε ^ 2) * N ≤ 378 / 10000 * N := by
    apply mul_le_mul_of_nonneg_right _ hN
    nlinarith
  have hβA : 0 ≤ β ^ 2 * A := by positivity
  have hc2 : 54 * (6 * η ^ 2 + 12) * β ^ 2 * A ≤ 649 * (β ^ 2 * A) := by
    have : 54 * (6 * η ^ 2 + 12) ≤ 649 := by nlinarith
    calc 54 * (6 * η ^ 2 + 12) * β ^ 2 * A = 54 * (6 * η ^ 2 + 12) * (β ^ 2 * A) := by ring
      _ ≤ 649 * (β ^ 2 * A) := mul_le_mul_of_nonneg_right this hβA
  have hE0 : (6 - 378 / 10000) * N - 649 * (β ^ 2 * A) ≤ E0 := by linarith
  have hkey : 4 * (1 + ε) * N ≤ Eγ + 650 * β ^ 2 * A := by
    have h1 : (1 - ε) * ((6 - 378 / 10000) * N - 649 * (β ^ 2 * A)) ≤ (1 + ε) * Eγ :=
      (mul_le_mul_of_nonneg_left hE0 (by linarith)).trans hE
    have hpos : 0 < 1 + ε := by linarith
    have h2 : (1 + ε) * (4 * (1 + ε) * N) ≤ (1 + ε) * (Eγ + 650 * β ^ 2 * A) := by
      nlinarith [mul_nonneg hε0 hN, mul_nonneg hε0 hβA, mul_nonneg (mul_nonneg hε0 hε0) hN]
    exact le_of_mul_le_mul_left h2 hpos
  calc 4 * L ≤ 4 * ((1 + ε) * ρ * N) := by linarith
    _ = ρ * (4 * (1 + ε) * N) := by ring
    _ ≤ ρ * (Eγ + 650 * β ^ 2 * A) := mul_le_mul_of_nonneg_left hkey hρ.le

/-- **The spectral gap of a nearly round sphere**: for `(1 - ε) ρ² g₀ ≤ γ ≤ (1 + ε) ρ² g₀`,
conformal fields `X_j` of `γ` with `∫ (div_γ X_j + 2 x_j)² dμ_γ ≤ η² |S²|_γ`, `ε, η ≤ 1/100`,
and `|R_γ - ψ| ≤ β`: `4 ∫ (ψ - t)² dμ_γ ≤ ρ² (∫ |∇ψ|²_γ dμ_γ + 650 β² A₀)`, `t` the round
mean of `ψ`. -/
theorem near_round_gap (γ : SmoothRiemannianMetric (𝓡 2) S2) {ρsq ε η β : ℝ}
    (hρ : 0 < ρsq) (hε0 : 0 ≤ ε) (hε : ε ≤ 1 / 100) (hη0 : 0 ≤ η) (hη : η ≤ 1 / 100)
    (hclose : ∀ (x : S2) (v : TangentSpace (𝓡 2) x),
      (1 - ε) * ρsq * (g₀).inner x v v ≤ γ.inner x v v ∧
        γ.inner x v v ≤ (1 + ε) * ρsq * (g₀).inner x v v)
    (X : Fin (2 + 1) → SphereField) (hconf : ∀ j, IsConformalVectorField γ (X j))
    (hdiv : ∀ j, ∫ x, (divergenceG γ (X j) x + 2 * ⟪e3 j, (x : E3)⟫) ^ 2 ∂vol[γ] ≤
      η ^ 2 * Measure.real vol[γ] univ)
    (ψ : C^∞⟮𝓡 2, S2; ℝ⟯) (hgauss : ∀ x, |metricScalarAt γ x - ψ x| ≤ β) :
    4 * ∫ x, (ψ x - (∫ z, ψ z ∂μ₀) / roundArea) ^ 2 ∂vol[γ] ≤
      ρsq * (∫ x, normGradSqFun γ ψ x ∂vol[γ] + 650 * β ^ 2 * roundArea) := by
  have hA0 : 0 < roundArea := roundArea_pos
  set A := roundArea with hA
  set t := (∫ z, ψ z ∂μ₀) / A with ht
  obtain ⟨θ, hθdef⟩ : ∃ θ : S2 → ℝ, θ = riemannianVolumeDensity g₀ γ := ⟨_, rfl⟩
  have hθ' : ∀ x, (1 - ε) * ρsq ≤ riemannianVolumeDensity g₀ γ x ∧
      riemannianVolumeDensity g₀ γ x ≤ (1 + ε) * ρsq :=
    volumeDensity_bounds_of_close (by simp) g₀ γ hρ hε0 (by linarith) hclose
  have hθ : ∀ x, (1 - ε) * ρsq ≤ θ x ∧ θ x ≤ (1 + ε) * ρsq := by
    rw [hθdef]
    exact hθ'
  have cψ : Continuous (fun y : S2 => ψ y) := ψ.contMDiff.continuous
  have cθ : Continuous θ := by
    rw [hθdef]
    exact (riemannianVolumeDensity_contMDiff g₀ γ).continuous
  have conv : ∀ F : S2 → ℝ, ∫ x, F x ∂vol[γ] = ∫ x, θ x * F x ∂μ₀ := by
    rw [hθdef]
    exact fun F => integral_eq_integral_density_mul g₀ γ F
  set N := ∫ y, (ψ y - t) ^ 2 ∂μ₀ with hN
  have hN0 : 0 ≤ N := integral_nonneg fun x => sq_nonneg _
  -- the moments
  have hmom : ∀ j, (∫ y, ⟪e3 j, (y : E3)⟫ * ψ y ∂μ₀) ^ 2 ≤
      (6 * η ^ 2 + ε ^ 2) * A * N + (6 * η ^ 2 + 12) * β ^ 2 * A ^ 2 := fun j =>
    kw_moment_bound γ hρ hε0 (by linarith) hθ' (X j) (hconf j) j (hdiv j) ψ hgauss
  have hsum : ∑ j, (∫ y, ⟪e3 j, (y : E3)⟫ * ψ y ∂μ₀) ^ 2 ≤
      3 * ((6 * η ^ 2 + ε ^ 2) * A * N + (6 * η ^ 2 + 12) * β ^ 2 * A ^ 2) := by
    calc ∑ j, (∫ y, ⟪e3 j, (y : E3)⟫ * ψ y ∂μ₀) ^ 2 ≤
        ∑ _j : Fin (2 + 1), ((6 * η ^ 2 + ε ^ 2) * A * N + (6 * η ^ 2 + 12) * β ^ 2 * A ^ 2) :=
          Finset.sum_le_sum fun j _ => hmom j
      _ = 3 * ((6 * η ^ 2 + ε ^ 2) * A * N + (6 * η ^ 2 + 12) * β ^ 2 * A ^ 2) := by
          rw [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
          norm_num
  -- the round gap with defect
  have h6 := round_sphere_gap_defect ψ
  -- the energies
  have hE : (1 - ε) * ∫ y, normGradSqFun g₀ ψ y ∂μ₀ ≤
      (1 + ε) * ∫ x, normGradSqFun γ ψ x ∂vol[γ] := by
    rw [conv, ← integral_const_mul, ← integral_const_mul]
    have c1 := normGradSqFun_continuous g₀ ψ.contMDiff
    have c2 := normGradSqFun_continuous γ ψ.contMDiff
    refine integral_mono (integrable_of_continuous (continuous_const.mul c1))
      (integrable_of_continuous (continuous_const.mul (cθ.mul c2))) (fun x => ?_)
    have hQ : 0 < (1 + ε) * ρsq := mul_pos (by linarith) hρ
    have hg := normGradSqFun_le_of_inner_le g₀ γ hQ (fun v => (hclose x v).2) (ψ : S2 → ℝ)
    have hγ0 := normGradSqFun_nonneg γ (ψ : S2 → ℝ) x
    have h1 : (1 - ε) * ρsq * normGradSqFun γ ψ x ≤ θ x * normGradSqFun γ ψ x :=
      mul_le_mul_of_nonneg_right (hθ x).1 hγ0
    have h2 : 0 ≤ 1 - ε := by linarith
    calc (1 - ε) * normGradSqFun g₀ ψ x
        ≤ (1 - ε) * ((1 + ε) * ρsq * normGradSqFun γ ψ x) := mul_le_mul_of_nonneg_left hg h2
      _ = (1 + ε) * ((1 - ε) * ρsq * normGradSqFun γ ψ x) := by ring
      _ ≤ (1 + ε) * (θ x * normGradSqFun γ ψ x) :=
          mul_le_mul_of_nonneg_left h1 (by linarith)
  -- the `L²` norms
  have hL : ∫ x, (ψ x - t) ^ 2 ∂vol[γ] ≤ (1 + ε) * ρsq * N := by
    rw [conv, hN, ← integral_const_mul]
    refine integral_mono (integrable_of_continuous (cθ.mul ((cψ.sub continuous_const).pow 2)))
      (integrable_of_continuous (continuous_const.mul ((cψ.sub continuous_const).pow 2)))
      (fun x => ?_)
    exact mul_le_mul_of_nonneg_right (hθ x).2 (sq_nonneg _)
  exact near_round_algebra hρ hε0 hε hη0 hη hN0 hA0 h6 hsum hE hL

/-- The area of a nearly round sphere: `(1 - ε) ρ² A₀ ≤ |S²|_γ ≤ (1 + ε) ρ² A₀`. -/
theorem near_round_area (γ : SmoothRiemannianMetric (𝓡 2) S2) {ρsq ε : ℝ}
    (hρ : 0 < ρsq) (hε0 : 0 ≤ ε) (hε1 : ε < 1)
    (hclose : ∀ (x : S2) (v : TangentSpace (𝓡 2) x),
      (1 - ε) * ρsq * (g₀).inner x v v ≤ γ.inner x v v ∧
        γ.inner x v v ≤ (1 + ε) * ρsq * (g₀).inner x v v) :
    (1 - ε) * ρsq * roundArea ≤ Measure.real vol[γ] univ ∧
      Measure.real vol[γ] univ ≤ (1 + ε) * ρsq * roundArea := by
  have := riemannianVolumeMeasure_isFiniteMeasure_of_compactSpace (I := 𝓡 2) (M := S2) γ
  have := riemannianVolumeMeasure_isFiniteMeasure_of_compactSpace (I := 𝓡 2) (M := S2) g₀
  have hθ := volumeDensity_bounds_of_close (by simp) g₀ γ hρ hε0 hε1 hclose
  have cθ : Continuous (riemannianVolumeDensity g₀ γ) :=
    (riemannianVolumeDensity_contMDiff g₀ γ).continuous
  have h := integral_eq_integral_density_mul g₀ γ (fun _ => (1 : ℝ))
  rw [integral_const, smul_eq_mul, mul_one] at h
  simp only [mul_one] at h
  rw [h]
  constructor
  · calc (1 - ε) * ρsq * roundArea = ∫ _x, (1 - ε) * ρsq ∂μ₀ := by
          rw [integral_const, smul_eq_mul, roundArea]; ring
      _ ≤ ∫ x, riemannianVolumeDensity g₀ γ x ∂μ₀ :=
          integral_mono (integrable_const _) (integrable_of_continuous cθ) (fun x => (hθ x).1)
  · calc ∫ x, riemannianVolumeDensity g₀ γ x ∂μ₀ ≤ ∫ _x, (1 + ε) * ρsq ∂μ₀ :=
          integral_mono (integrable_of_continuous cθ) (integrable_const _) (fun x => (hθ x).2)
      _ = (1 + ε) * ρsq * roundArea := by rw [integral_const, smul_eq_mul, roundArea]; ring

end BryantVerification.RoundSphere
