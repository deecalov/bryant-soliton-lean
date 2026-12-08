import BryantSymmetry.SolitonLiftLevelBounds
import BryantSymmetry.NormalSplitBounds

/-!
# The derivative bound of the Lie derivative along the lifted Killing fields

Hypothesis (3) of Part 77.  Let `U` be the lift of a Killing field `Ū` of the limit `γ̄` of the
rescaled level metrics `γ_s` of a noncollapsed steady soliton (the convergence in `C¹` with the
rate `s^(-1/8)` and the bounds in every `C^q`).  Then beyond the cut-off of the lift

  `|∇(L_U g)| ≤ C u^(-9/16)`  (`steady_lift_derivative_bound`),

the estimate `sup |D h_a| ≤ O(r^(-9/16))`, `h_a = L_{U_a} g`, in the proof of Proposition 3.2 of
[Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264).  (The paper interpolates between
`|h_a| ≤ O(r^(-1/8))` and `|D^l h_a| ≤ O(r^(-l/2))` on the soliton; here the components tangent
to the levels are interpolated on the levels and the components along `∇F` are computed.)

The proof.  The curvature and the one-form `σ = -2 Ric(∇F, ·) / |∇F|²` have the weights of
Part 84 as pointwise bounds (`steady_curvature_pointwise`).  At a point where the components of
`D U` and of `∇(L_U g)` tangent to the level are bounded by `C_T` and `P`, and `|U| ≤ c' √u`,
the full derivative is bounded by `P + K_Q / u` (`nabla_lie_bound_of_components`: the
components with a slot along `∇F` from Part 87, the splitting of the vectors).  On the far
levels the tangential bounds are those of the rescaled level metrics, with
`P ≤ C s^(-1/16) (c u)^(-1/2) ≤ C' u^(-9/16)` (`steady_lift_derivative_far`); on the remaining
compact region the smooth tensor `∇(L_U g)` is bounded (`exists_pnorm_bound_on`).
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

/-! ### Real inequalities for the weights -/

/-- The weights `u⁻¹`, `u^(-3/2)` and `√u` through `ρ = u^(-1/2)`. -/
theorem rpow_weight_facts {u : ℝ} (hu : 1 ≤ u) :
    0 < u ^ (-(1 / 2 : ℝ)) ∧ u ^ (-(1 / 2 : ℝ)) ≤ 1 ∧
    u ^ (-(1 + ((0 : ℕ) : ℝ) / 2)) = (u ^ (-(1 / 2 : ℝ))) ^ 2 ∧
    u ^ (-(1 + ((1 : ℕ) : ℝ) / 2)) = (u ^ (-(1 / 2 : ℝ))) ^ 3 ∧
    Real.sqrt u * u ^ (-(1 / 2 : ℝ)) = 1 ∧
    (u ^ (-(1 / 2 : ℝ))) ^ 2 ≤ u ^ (-(9 / 16 : ℝ)) ∧
    u ^ (-(1 / 16 : ℝ)) * u ^ (-(1 / 2 : ℝ)) = u ^ (-(9 / 16 : ℝ)) := by
  have hu0 : 0 < u := lt_of_lt_of_le one_pos hu
  refine ⟨Real.rpow_pos_of_pos hu0 _, Real.rpow_le_one_of_one_le_of_nonpos hu (by norm_num),
    ?_, ?_, ?_, ?_, ?_⟩
  · rw [← Real.rpow_natCast, ← Real.rpow_mul hu0.le]
    congr 1
    norm_num
  · rw [← Real.rpow_natCast, ← Real.rpow_mul hu0.le]
    congr 1
    norm_num
  · rw [Real.sqrt_eq_rpow, ← Real.rpow_add hu0]
    have h0 : (1 / 2 + -(1 / 2) : ℝ) = 0 := by norm_num
    rw [h0, Real.rpow_zero]
  · rw [← Real.rpow_natCast, ← Real.rpow_mul hu0.le]
    exact Real.rpow_le_rpow_of_exponent_le hu (by norm_num)
  · rw [← Real.rpow_add hu0]
    congr 1
    norm_num

/-- The rate in `s` is a rate in `u` when `u ≤ L s`. -/
theorem rate_shift {s u L : ℝ} (hs : 1 ≤ s) (hL : 1 ≤ L) (hu : 1 ≤ u) (hle : u ≤ L * s) :
    s ^ (-(1 / 16 : ℝ)) ≤ L ^ (1 / 16 : ℝ) * u ^ (-(1 / 16 : ℝ)) := by
  have hs0 : 0 < s := lt_of_lt_of_le one_pos hs
  have hL0 : 0 < L := lt_of_lt_of_le one_pos hL
  have hu0 : 0 < u := lt_of_lt_of_le one_pos hu
  have h1 : (L * s) ^ (-(1 / 16 : ℝ)) ≤ u ^ (-(1 / 16 : ℝ)) :=
    Real.rpow_le_rpow_of_nonpos hu0 hle (by norm_num)
  rw [Real.mul_rpow hL0.le hs0.le] at h1
  have h2 : L ^ (1 / 16 : ℝ) * L ^ (-(1 / 16 : ℝ)) = 1 := by
    rw [← Real.rpow_add hL0]
    have h0 : (1 / 16 + -(1 / 16) : ℝ) = 0 := by norm_num
    rw [h0, Real.rpow_zero]
  have h3 : s ^ (-(1 / 16 : ℝ)) =
      L ^ (1 / 16 : ℝ) * (L ^ (-(1 / 16 : ℝ)) * s ^ (-(1 / 16 : ℝ))) := by
    rw [← mul_assoc, h2, one_mul]
  rw [h3]
  exact mul_le_mul_of_nonneg_left h1 (Real.rpow_nonneg hL0.le _)

/-! ### The pointwise bounds of the curvature -/

/-- **The curvature of a noncollapsed steady soliton as pointwise bounds**: with
`ρ = u^(-1/2)`, above the cut-off `|Ric| ≤ K ρ²`, `|∇Ric| ≤ K ρ³`, and the one-form
`σ = -2 Ric(∇F, ·) / |∇F|²` satisfies `|σ| ≤ K ρ²`, `|∇σ| ≤ K ρ³`. -/
theorem steady_curvature_pointwise [SigmaCompactSpace M] {kappa : ℝ}
    (h : SteadyNoncollapsed3 g f kappa) {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) {c₀ : ℝ} (hc₀ : 0 < c₀)
    (hlow : ∀ x : M, a₁ ≤ paperPotential f x → c₀ ≤ normGradSqFun g (paperPotential f) x) :
    (∀ x : M, 1 ≤ shiftedPotential f p x) ∧
    ∃ (σ : Tensor0SField (I := model 3) (M := M) (n := ∞) 1) (K B : ℝ), 0 ≤ K ∧ 0 ≤ B ∧
      (∀ y : M, a₁ ≤ paperPotential f y → ∀ v : TangentSpace (model 3) y,
        σ y (fun _ : Fin 1 => v) *
          g.inner y (potentialGradientSection g f y) (potentialGradientSection g f y) =
          -2 * ricciTensor g y (potentialGradientSection g f y) v) ∧
      (∀ x : M, Real.sqrt (g.inner x (potentialGradientSection g f x)
        (potentialGradientSection g f x)) ≤ B) ∧
      ∀ x : M, a₁ < paperPotential f x →
        (∀ a b : TangentSpace (model 3) x, |ricciTensor g x a b| ≤
          K * (shiftedPotential f p x ^ (-(1 / 2 : ℝ))) ^ 2 *
            (Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x b b))) ∧
        (∀ a b e : TangentSpace (model 3) x,
          |metricNabla0S g (metricRicci g) x (vec3 a b e)| ≤
            K * (shiftedPotential f p x ^ (-(1 / 2 : ℝ))) ^ 3 *
              (Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x b b) *
                Real.sqrt (g.inner x e e))) ∧
        (∀ a : TangentSpace (model 3) x, |σ x (fun _ : Fin 1 => a)| ≤
          K * (shiftedPotential f p x ^ (-(1 / 2 : ℝ))) ^ 2 * Real.sqrt (g.inner x a a)) ∧
        (∀ a b : TangentSpace (model 3) x, |metricNabla0S g σ x (vec2 a b)| ≤
          K * (shiftedPotential f p x ^ (-(1 / 2 : ℝ))) ^ 3 *
            (Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x b b))) := by
  obtain ⟨hu, hRic, B, hB⟩ := steady_decay_inputs h hcrit
  have hs := h.steady
  refine ⟨hu, ?_⟩
  have hu₁ : ∀ x ∈ {x : M | a₁ < paperPotential f x}, 1 ≤ shiftedPotential f p x :=
    fun x _ => hu x
  have hRic₁ : Decay g (fun x : M => shiftedPotential f p x) {x : M | a₁ < paperPotential f x} 1
      (metricRicci g) := fun j => (hRic j).imp fun K hK x _ => hK x (mem_univ x)
  have hθ := ricciGrad_decay hs hu₁ hB hRic₁
  have htc := transportCoeff_decay hs hcrit hp h01 hu₁ hc₀ hlow hθ
  have hσ₀ := Decay.smulFun (transportCoeff_smooth (g := g) hcrit hp h01)
    (fun x hx => lt_of_lt_of_le one_pos (hu₁ x hx)) htc hθ
  rw [zero_add] at hσ₀
  have hσ := Decay.smul (-2 : ℝ) hσ₀
  obtain ⟨K0, hK0⟩ := hRic 0
  obtain ⟨K1, hK1⟩ := hRic 1
  obtain ⟨L0, hL0⟩ := hσ 0
  obtain ⟨L1, hL1⟩ := hσ 1
  have hBabs : ∀ x : M, Real.sqrt (g.inner x (potentialGradientSection g f x)
      (potentialGradientSection g f x)) ≤ |B| := fun x => (hB x).trans (le_abs_self B)
  refine ⟨(-2 : ℝ) • tensor0SFieldSmulByFun (I := model 3) (M := M) (∞ : WithTop ℕ∞)
      (transportCoeff g f a₀ a₁) (transportCoeff_smooth hcrit hp h01) (ricciGrad g f),
    |K0| + |K1| + |L0| + |L1|, |B|, by positivity, abs_nonneg B, ?_, hBabs, ?_⟩
  · intro y hy v
    have hN : normGradSqFun g (paperPotential f) y ≠ 0 :=
      (lt_of_lt_of_le hc₀ (hlow y hy)).ne'
    have hv : (fun _ : Fin 1 => v) = ![v] := by
      funext i
      fin_cases i
      rfl
    change (-2 : ℝ) * (transportCoeff g f a₀ a₁ y * ricciGrad g f y (fun _ : Fin 1 => v)) *
      normGradSqFun g (paperPotential f) y =
        -2 * ricciTensor g y (gradFun g (paperPotential f) y) v
    rw [hv, ricciGrad_apply, transportCoeff_eq_inv h01 hy]
    field_simp
  · intro x hx
    obtain ⟨hρ0, hρ1, hw0, hw1, -, -, -⟩ := rpow_weight_facts (hu x)
    set ρ := shiftedPotential f p x ^ (-(1 / 2 : ℝ)) with hρdef
    have hKle0 : |K0| ≤ |K0| + |K1| + |L0| + |L1| := by
      linarith [abs_nonneg K1, abs_nonneg L0, abs_nonneg L1]
    have hKle1 : |K1| ≤ |K0| + |K1| + |L0| + |L1| := by
      linarith [abs_nonneg K0, abs_nonneg L0, abs_nonneg L1]
    have hKle2 : |L0| ≤ |K0| + |K1| + |L0| + |L1| := by
      linarith [abs_nonneg K0, abs_nonneg K1, abs_nonneg L1]
    have hKle3 : |L1| ≤ |K0| + |K1| + |L0| + |L1| := by
      linarith [abs_nonneg K0, abs_nonneg K1, abs_nonneg L0]
    -- the norms of the tensors at the point
    have n0 : pnorm g (metricRicci g) 0 x ≤ (|K0| + |K1| + |L0| + |L1|) * ρ ^ 2 := by
      have h0 := hK0 x (mem_univ x)
      rw [hw0] at h0
      exact h0.trans ((mul_le_mul_of_nonneg_right (le_abs_self K0) (by positivity)).trans
        (mul_le_mul_of_nonneg_right hKle0 (by positivity)))
    have n1 : pnorm g (metricRicci g) 1 x ≤ (|K0| + |K1| + |L0| + |L1|) * ρ ^ 3 := by
      have h0 := hK1 x (mem_univ x)
      rw [hw1] at h0
      exact h0.trans ((mul_le_mul_of_nonneg_right (le_abs_self K1) (by positivity)).trans
        (mul_le_mul_of_nonneg_right hKle1 (by positivity)))
    have m0 : pnorm g ((-2 : ℝ) • tensor0SFieldSmulByFun (I := model 3) (M := M)
        (∞ : WithTop ℕ∞) (transportCoeff g f a₀ a₁) (transportCoeff_smooth hcrit hp h01)
        (ricciGrad g f)) 0 x ≤ (|K0| + |K1| + |L0| + |L1|) * ρ ^ 2 := by
      have h0 := hL0 x hx
      rw [hw0] at h0
      exact h0.trans ((mul_le_mul_of_nonneg_right (le_abs_self L0) (by positivity)).trans
        (mul_le_mul_of_nonneg_right hKle2 (by positivity)))
    have m1 : pnorm g ((-2 : ℝ) • tensor0SFieldSmulByFun (I := model 3) (M := M)
        (∞ : WithTop ℕ∞) (transportCoeff g f a₀ a₁) (transportCoeff_smooth hcrit hp h01)
        (ricciGrad g f)) 1 x ≤ (|K0| + |K1| + |L0| + |L1|) * ρ ^ 3 := by
      have h0 := hL1 x hx
      rw [hw1] at h0
      exact h0.trans ((mul_le_mul_of_nonneg_right (le_abs_self L1) (by positivity)).trans
        (mul_le_mul_of_nonneg_right hKle3 (by positivity)))
    refine ⟨fun a b => ?_, fun a b e => ?_, fun a => ?_, fun a b => ?_⟩
    · have h0 := abs_apply_le_pnorm g (metricRicci g) x (vec2 a b)
      rw [Fin.prod_univ_two, metricRicci_vec2] at h0
      exact h0.trans (mul_le_mul_of_nonneg_right n0
        (mul_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)))
    · have h0 := abs_covStep_le_pnorm g (metricRicci g) x (vec3 a b e)
      rw [Fin.prod_univ_three] at h0
      exact h0.trans (mul_le_mul_of_nonneg_right n1 (mul_nonneg
        (mul_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)) (Real.sqrt_nonneg _)))
    · have h0 := abs_apply_le_pnorm g ((-2 : ℝ) • tensor0SFieldSmulByFun (I := model 3)
        (M := M) (∞ : WithTop ℕ∞) (transportCoeff g f a₀ a₁)
        (transportCoeff_smooth hcrit hp h01) (ricciGrad g f)) x (fun _ : Fin 1 => a)
      rw [Fin.prod_univ_one] at h0
      exact h0.trans (mul_le_mul_of_nonneg_right m0 (Real.sqrt_nonneg _))
    · have h0 := abs_covStep_le_pnorm g ((-2 : ℝ) • tensor0SFieldSmulByFun (I := model 3)
        (M := M) (∞ : WithTop ℕ∞) (transportCoeff g f a₀ a₁)
        (transportCoeff_smooth hcrit hp h01) (ricciGrad g f)) x (vec2 a b)
      rw [Fin.prod_univ_two] at h0
      exact h0.trans (mul_le_mul_of_nonneg_right m1
        (mul_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)))

/-! ### From the components to the full derivative -/

/-- **The full derivative of the Lie derivative from its tangential components.**  The
constant `K_Q` depends only on the constants of the curvature, of the gradient and of the field,
and the bound is `P + K_Q ρ²` with `P` the bound of the components tangent to the level. -/
theorem nabla_lie_bound_of_components (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (hs : gradientRicciSoliton g f 0) {c₀ K B CT c' : ℝ}
    (hc₀ : 0 < c₀) (hK : 0 ≤ K) (hB0 : 0 ≤ B) (hCT : 0 ≤ CT) (hc' : 0 ≤ c') :
    ∃ KQ : ℝ, 0 ≤ KQ ∧ ∀ (U : SmoothVectorField M)
      (σ : Tensor0SField (I := model 3) (M := M) (n := ∞) 1) {x : M} {ρ P : ℝ},
      ((fun z => g.inner z (U z) (potentialGradientSection g f z)) =ᶠ[𝓝 x]
        fun _ => (0 : ℝ)) →
      (∀ᶠ y in 𝓝 x, ∃ φ : ℝ,
        VectorField.mlieBracket (model 3) U (potentialGradientSection g f) y =
          φ • potentialGradientSection g f y) →
      (∀ᶠ y in 𝓝 x, ∀ v : TangentSpace (model 3) y, σ y (fun _ : Fin 1 => v) *
        g.inner y (potentialGradientSection g f y) (potentialGradientSection g f y) =
          -2 * ricciTensor g y (potentialGradientSection g f y) v) →
      (∀ᶠ y in 𝓝 x, c₀ ≤
        g.inner y (potentialGradientSection g f y) (potentialGradientSection g f y)) →
      0 < ρ → ρ ≤ 1 → 0 ≤ P →
      (∀ a b : TangentSpace (model 3) x, |ricciTensor g x a b| ≤
        K * ρ ^ 2 * (Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x b b))) →
      (∀ a b e : TangentSpace (model 3) x,
        |metricNabla0S g (metricRicci g) x (vec3 a b e)| ≤
          K * ρ ^ 3 * (Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x b b) *
            Real.sqrt (g.inner x e e))) →
      (∀ a : TangentSpace (model 3) x, |σ x (fun _ : Fin 1 => a)| ≤
        K * ρ ^ 2 * Real.sqrt (g.inner x a a)) →
      (∀ a b : TangentSpace (model 3) x, |metricNabla0S g σ x (vec2 a b)| ≤
        K * ρ ^ 3 * (Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x b b))) →
      Real.sqrt (g.inner x (potentialGradientSection g f x)
        (potentialGradientSection g f x)) ≤ B →
      Real.sqrt (g.inner x (U x) (U x)) ≤ c' * ρ⁻¹ →
      (∀ a b : TangentSpace (model 3) x,
        g.inner x a (potentialGradientSection g f x) = 0 →
        g.inner x b (potentialGradientSection g f x) = 0 →
        |g.inner x (LeviCivita g U x a) b| ≤
          CT * (Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x b b))) →
      (∀ a b e : TangentSpace (model 3) x,
        g.inner x a (potentialGradientSection g f x) = 0 →
        g.inner x b (potentialGradientSection g f x) = 0 →
        g.inner x e (potentialGradientSection g f x) = 0 →
        |metricNabla0S g (metricLieTensor g U) x (vec3 a b e)| ≤
          P * (Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x b b) *
            Real.sqrt (g.inner x e e))) →
      ∀ a b e : TangentSpace (model 3) x,
        |metricNabla0S g (metricLieTensor g U) x (vec3 a b e)| ≤
          (P + KQ * ρ ^ 2) * (Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x b b) *
            Real.sqrt (g.inner x e e)) := by
  have hs0 : 0 < Real.sqrt c₀ := Real.sqrt_pos.mpr hc₀
  set C1 : ℝ := CT + (K * c' + (K * c' + K * c' * B)) / Real.sqrt c₀ with hC1def
  have hC10 : 0 ≤ C1 := by positivity
  set KQ0 : ℝ := 5 * (K * c' + K * C1) * B + 5 * (K * c' * K) + 6 * (C1 * K) + 6 * (K * c')
    with hKQ0def
  have hKQ00 : 0 ≤ KQ0 := by positivity
  refine ⟨3 * KQ0 / Real.sqrt c₀, by positivity, ?_⟩
  intro U σ x ρ P hU hbr hσ hNev hρ hρ1 hP hR1 hR2 hS0 hS1 hB hC0 hD1T hTTT a b e
  set X := potentialGradientSection g f with hXdef
  have hN : c₀ ≤ g.inner x (X x) (X x) := hNev.self_of_nhds
  have hNne_ev : ∀ᶠ y in 𝓝 x, g.inner y (X y) (X y) ≠ 0 :=
    hNev.mono fun y hy => (lt_of_lt_of_le hc₀ hy).ne'
  have hρi : ρ * ρ⁻¹ = 1 := mul_inv_cancel₀ hρ.ne'
  have hn : ∀ v : TangentSpace (model 3) x, 0 ≤ Real.sqrt (g.inner x v v) :=
    fun v => Real.sqrt_nonneg _
  -- `Ric` on the field
  have hRicU : ∀ v : TangentSpace (model 3) x, |ricciTensor g x v (U x)| ≤
      K * c' * Real.sqrt (g.inner x v v) := by
    intro v
    refine (hR1 v (U x)).trans ?_
    have h1 : K * ρ ^ 2 * (Real.sqrt (g.inner x v v) * Real.sqrt (g.inner x (U x) (U x))) ≤
        K * ρ ^ 2 * (Real.sqrt (g.inner x v v) * (c' * ρ⁻¹)) :=
      mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left hC0 (hn v)) (by positivity)
    refine h1.trans ?_
    have h2 : K * ρ ^ 2 * (Real.sqrt (g.inner x v v) * (c' * ρ⁻¹)) =
        K * c' * Real.sqrt (g.inner x v v) * ρ * (ρ * ρ⁻¹) := by ring
    rw [h2, hρi, mul_one]
    have h3 : 0 ≤ K * c' * Real.sqrt (g.inner x v v) :=
      mul_nonneg (mul_nonneg hK hc') (hn v)
    nlinarith
  -- the covariant derivative of the field on all vectors
  have hC1 : ∀ u w : TangentSpace (model 3) x, |g.inner x (LeviCivita g U x u) w| ≤
      C1 * (Real.sqrt (g.inner x u u) * Real.sqrt (g.inner x w w)) := by
    refine bilinear_split_bound g x (fun u w => g.inner x (LeviCivita g U x u) w) ?_ ?_ (X x)
      hc₀ hN hCT (mul_nonneg hK hc') hD1T ?_ ?_
    · intro u w v c
      simp only [map_add, map_smul, add_apply, smul_apply, smul_eq_mul]
    · intro u v w c
      simp only [map_add, map_smul, smul_eq_mul]
    · intro u hu
      rw [tangent_cov_gradient g f hs U hU u, abs_neg]
      exact hRicU u
    · intro w
      rw [flat_nabla_gradient_first hs U σ hU hbr.self_of_nhds hσ.self_of_nhds
        hNne_ev.self_of_nhds w]
      refine (abs_add_le _ _).trans ?_
      have t1 : |ricciTensor g x (U x) w| ≤ K * c' * Real.sqrt (g.inner x w w) := by
        rw [ricciTensor_symm g x (U x) w]
        exact hRicU w
      have t2 : |σ x (fun _ : Fin 1 => U x) * g.inner x (X x) w| ≤
          K * c' * B * Real.sqrt (g.inner x w w) := by
        rw [abs_mul]
        have s1 : |σ x (fun _ : Fin 1 => U x)| ≤ K * c' := by
          refine (hS0 (U x)).trans ?_
          have h1 : K * ρ ^ 2 * Real.sqrt (g.inner x (U x) (U x)) ≤ K * ρ ^ 2 * (c' * ρ⁻¹) :=
            mul_le_mul_of_nonneg_left hC0 (by positivity)
          refine h1.trans ?_
          have h2 : K * ρ ^ 2 * (c' * ρ⁻¹) = K * c' * ρ * (ρ * ρ⁻¹) := by ring
          rw [h2, hρi, mul_one]
          have h3 : 0 ≤ K * c' := mul_nonneg hK hc'
          nlinarith
        have s2 : |g.inner x (X x) w| ≤ B * Real.sqrt (g.inner x w w) :=
          (abs_metric_inner_le g x (X x) w).trans (mul_le_mul_of_nonneg_right hB (hn w))
        calc _ ≤ K * c' * (B * Real.sqrt (g.inner x w w)) :=
              mul_le_mul s1 s2 (abs_nonneg _) (mul_nonneg hK hc')
          _ = _ := by ring
      calc _ ≤ K * c' * Real.sqrt (g.inner x w w) + K * c' * B * Real.sqrt (g.inner x w w) :=
            add_le_add t1 t2
        _ = _ := by ring
  -- the components with a slot along the gradient
  have hQ := nabla_lie_gradient_bounds hs U σ hU hbr hσ hNne_ev
    (R1 := K * ρ ^ 2) (R2 := K * ρ ^ 3) (S0 := K * ρ ^ 2) (S1 := K * ρ ^ 3) (B := B)
    (C0 := c' * ρ⁻¹) (C1 := C1) (by positivity) (by positivity) (by positivity) (by positivity)
    hB0 (by positivity) hC10 hR1 hR2 hS0 hS1 hB hC0 hC1
  have hQle : 5 * (K * ρ ^ 3 * (c' * ρ⁻¹) + K * ρ ^ 2 * C1) * B +
      5 * (K * ρ ^ 2 * (c' * ρ⁻¹) * (K * ρ ^ 2)) + 6 * (C1 * (K * ρ ^ 2)) +
      6 * (K * ρ ^ 3 * (c' * ρ⁻¹)) ≤ KQ0 * ρ ^ 2 := by
    have h1 : 5 * (K * ρ ^ 3 * (c' * ρ⁻¹) + K * ρ ^ 2 * C1) * B +
        5 * (K * ρ ^ 2 * (c' * ρ⁻¹) * (K * ρ ^ 2)) + 6 * (C1 * (K * ρ ^ 2)) +
        6 * (K * ρ ^ 3 * (c' * ρ⁻¹)) =
        5 * (K * c' * ρ ^ 2 * (ρ * ρ⁻¹) + K * ρ ^ 2 * C1) * B +
        5 * (K * c' * K * ρ ^ 3 * (ρ * ρ⁻¹)) + 6 * (C1 * (K * ρ ^ 2)) +
        6 * (K * c' * ρ ^ 2 * (ρ * ρ⁻¹)) := by ring
    rw [h1, hρi, hKQ0def]
    have h2 : 0 ≤ K * c' * K * (ρ ^ 2 * (1 - ρ)) :=
      mul_nonneg (mul_nonneg (mul_nonneg hK hc') hK)
        (mul_nonneg (sq_nonneg ρ) (sub_nonneg.mpr hρ1))
    nlinarith
  have hQ0 : 0 ≤ 5 * (K * ρ ^ 3 * (c' * ρ⁻¹) + K * ρ ^ 2 * C1) * B +
      5 * (K * ρ ^ 2 * (c' * ρ⁻¹) * (K * ρ ^ 2)) + 6 * (C1 * (K * ρ ^ 2)) +
      6 * (K * ρ ^ 3 * (c' * ρ⁻¹)) := by positivity
  have hfin := trilinear_split_bound g x (metricNabla0S g (metricLieTensor g U) x) (X x)
    hc₀ hN hP hQ0 hTTT (fun u w => (hQ u w).1) (fun u w => (hQ u w).2.1)
    (fun u w => (hQ u w).2.2) a b e
  refine hfin.trans (mul_le_mul_of_nonneg_right ?_ (mul_nonneg (mul_nonneg (hn a) (hn b)) (hn e)))
  have h3 : 3 * (5 * (K * ρ ^ 3 * (c' * ρ⁻¹) + K * ρ ^ 2 * C1) * B +
      5 * (K * ρ ^ 2 * (c' * ρ⁻¹) * (K * ρ ^ 2)) + 6 * (C1 * (K * ρ ^ 2)) +
      6 * (K * ρ ^ 3 * (c' * ρ⁻¹))) / Real.sqrt c₀ ≤ 3 * (KQ0 * ρ ^ 2) / Real.sqrt c₀ :=
    div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_left hQle (by norm_num)) hs0.le
  have h4 : 3 * (KQ0 * ρ ^ 2) / Real.sqrt c₀ = 3 * KQ0 / Real.sqrt c₀ * ρ ^ 2 := by ring
  linarith

/-! ### The compact part -/

/-- On a compact set the covariant derivatives of a smooth tensor field are bounded. -/
theorem exists_pnorm_bound_on (g : SmoothRiemannianMetric (model 3) M) {k : ℕ}
    (T : Tensor0SField (I := model 3) (M := M) (n := ∞) k) (j : ℕ) {Kset : Set M}
    (hK : IsCompact Kset) : ∃ C : ℝ, ∀ x ∈ Kset, pnorm g T j x ≤ C := by
  have hcont : Continuous (fun x : M => pnorm g T j x) :=
    Real.continuous_sqrt.comp
      (normSq0S_smooth (I := model 3) g (iterCov (I := model 3) g k T j)).continuous
  obtain ⟨C, hC⟩ := hK.exists_bound_of_continuousOn hcont.continuousOn
  refine ⟨C, fun x hx => ?_⟩
  have h := hC x hx
  rw [Real.norm_eq_abs] at h
  exact (le_abs_self _).trans h

/-! ### The far levels and the bound beyond the cut-off -/

/-- **The derivative bound on the far levels**: `|∇(L_U g)| ≤ C u^(-9/16)` beyond a level
`r + S`. -/
theorem steady_lift_derivative_far [SigmaCompactSpace M] {kappa : ℝ}
    (h : SteadyNoncollapsed3 g f kappa) {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ r : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) (har : a₁ < r)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧
      IsMIntegralCurve γ (fun y : M ↦ transportSection (g := g) hcrit hp h01 y))
    (hreg : ∀ x : M, paperPotential f x = r →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x)
    (hproper : IsProperMap (paperPotential f : M → ℝ))
    [CompactSpace (LevelSetSpace (paperPotential f) r)]
    {c₀ : ℝ} (hc₀ : 0 < c₀)
    (hlow : ∀ x : M, a₁ ≤ paperPotential f x → c₀ ≤ normGradSqFun g (paperPotential f) x)
    {c s₀ : ℝ} (hc0 : 0 < c) (hs₀ : 0 < s₀) (hκ : 1 ≤ r + s₀ + (1 - paperPotential f p)) :
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    ∀ (γbar : SmoothRiemannianMetric 𝓘(ℝ, MorseModel 2) (LevelSetSpace (paperPotential f) r))
      (Ub : Cₛ^∞⟮𝓘(ℝ, MorseModel 2); MorseModel 2,
        (TangentSpace 𝓘(ℝ, MorseModel 2) : LevelSetSpace (paperPotential f) r → Type _)⟯)
      {A : ℝ},
    (∀ (y : LevelSetSpace (paperPotential f) r) (v w : TangentSpace 𝓘(ℝ, MorseModel 2) y),
      lieDerivMetric γbar Ub y v w = 0) →
    (∀ a : ℕ, a ≤ 1 → ∀ s, s₀ ≤ s → ∀ y : LevelSetSpace (paperPotential f) r,
      metricDerivNorm a (levelFamily g f hcrit hp h01 hc r hreg hc0 s) γbar γbar y ≤
        A * s ^ (-(1 / 8 : ℝ))) →
    (∀ q : ℕ, ∃ C : ℝ, ∀ s, s₀ ≤ s → ∀ y : LevelSetSpace (paperPotential f) r,
      metricCovDerivNorm q (levelFamily g f hcrit hp h01 hc r hreg hc0 s) γbar y ≤ C) →
    ∃ S C : ℝ, s₀ < S ∧ ∀ x : M, r + S ≤ paperPotential f x →
      ∀ a b e : TangentSpace (model 3) x,
      |metricNabla0S g (metricLieTensor g (liftField (transportSection (g := g) hcrit hp h01)
          hc har (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) har
          (lt_add_of_pos_right r hs₀) Ub)) x (vec3 a b e)| ≤
        C * shiftedPotential f p x ^ (-(9 / 16 : ℝ)) *
          (Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x b b) *
            Real.sqrt (g.inner x e e)) := by
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  intro γbar Ub A hkill hrate hbdd
  have hsol := h.steady
  obtain ⟨S, CT, hS0, hS1, hCT, hT⟩ := steady_lift_tangential_ambient hsol hcrit hp h01 har hc
    hreg hproper hc0 hs₀ hκ γbar Ub hkill hrate hbdd
  obtain ⟨hu, σ, K, B, hK, hB0, hσid, hB, hcurv⟩ :=
    steady_curvature_pointwise h hcrit hp h01 hc₀ hlow
  obtain ⟨KQ, hKQ, hmain⟩ := nabla_lie_bound_of_components g f hsol (K := K) (B := B)
    (CT := CT) (c' := Real.sqrt (CT * c)) hc₀ hK hB0 hCT (Real.sqrt_nonneg _)
  set L : ℝ := 1 + |r + (1 - paperPotential f p)| with hLdef
  have hL1 : 1 ≤ L := by
    rw [hLdef]
    linarith [abs_nonneg (r + (1 - paperPotential f p))]
  refine ⟨S, CT * L ^ (1 / 16 : ℝ) * (Real.sqrt c)⁻¹ + KQ, hS0, fun x hx a b e => ?_⟩
  have hx0 : r + s₀ < paperPotential f x := by linarith
  have hx1 : a₁ < paperPotential f x := by linarith
  have hs1 : 1 ≤ paperPotential f x - r := by linarith
  have hu1 := hu x
  have hu0 : 0 < shiftedPotential f p x := lt_of_lt_of_le one_pos hu1
  obtain ⟨hρ0, hρ1, -, -, hwρ, hρ9, hρ16⟩ := rpow_weight_facts hu1
  obtain ⟨hTU, hTD, hTT⟩ := hT x hx
  obtain ⟨hc1, hc2, hc3, hc4⟩ := hcurv x hx1
  -- the hypotheses near the point
  have hopen : ∀ᶠ z in 𝓝 x, r + s₀ < paperPotential f z :=
    (isOpen_lt continuous_const (paperPotential f).contMDiff.continuous).mem_nhds hx0
  have hUev : (fun z => g.inner z
      (liftField (transportSection (g := g) hcrit hp h01) hc har (paperPotential f).contMDiff
        hreg (transport_flow_shift hcrit hp h01 hc) har (lt_add_of_pos_right r hs₀) Ub z)
      (potentialGradientSection g f z)) =ᶠ[𝓝 x] fun _ => (0 : ℝ) :=
    Filter.Eventually.of_forall (fun z => steady_lift_tangent hcrit hp h01 har hc hreg har
      (lt_add_of_pos_right r hs₀) Ub z)
  have hbr : ∀ᶠ z in 𝓝 x, ∃ φ : ℝ, VectorField.mlieBracket (model 3)
      (liftField (transportSection (g := g) hcrit hp h01) hc har (paperPotential f).contMDiff
        hreg (transport_flow_shift hcrit hp h01 hc) har (lt_add_of_pos_right r hs₀) Ub)
      (potentialGradientSection g f) z = φ • potentialGradientSection g f z :=
    hopen.mono fun z hz => steady_lift_bracket hcrit hp h01 har hc hreg har
      (lt_add_of_pos_right r hs₀) Ub hz
  have hσev : ∀ᶠ z in 𝓝 x, ∀ v : TangentSpace (model 3) z, σ z (fun _ : Fin 1 => v) *
      g.inner z (potentialGradientSection g f z) (potentialGradientSection g f z) =
        -2 * ricciTensor g z (potentialGradientSection g f z) v :=
    hopen.mono fun z hz => hσid z (by linarith)
  have hNev : ∀ᶠ z in 𝓝 x, c₀ ≤
      g.inner z (potentialGradientSection g f z) (potentialGradientSection g f z) :=
    hopen.mono fun z hz => hlow z (by linarith)
  -- the length of the field
  have hsu : Real.sqrt (shiftedPotential f p x) =
      (shiftedPotential f p x ^ (-(1 / 2 : ℝ)))⁻¹ := eq_inv_of_mul_eq_one_left hwρ
  have hC0 : Real.sqrt (g.inner x
      (liftField (transportSection (g := g) hcrit hp h01) hc har (paperPotential f).contMDiff
        hreg (transport_flow_shift hcrit hp h01 hc) har (lt_add_of_pos_right r hs₀) Ub x)
      (liftField (transportSection (g := g) hcrit hp h01) hc har (paperPotential f).contMDiff
        hreg (transport_flow_shift hcrit hp h01 hc) har (lt_add_of_pos_right r hs₀) Ub x)) ≤
      Real.sqrt (CT * c) * (shiftedPotential f p x ^ (-(1 / 2 : ℝ)))⁻¹ := by
    rw [← hsu, ← Real.sqrt_mul (mul_nonneg hCT hc0.le)]
    refine Real.sqrt_le_sqrt ?_
    linarith
  have hP0 : 0 ≤ CT * (paperPotential f x - r) ^ (-(1 / 16 : ℝ)) *
      Real.sqrt (1 / (c * shiftedPotential f p x)) :=
    mul_nonneg (mul_nonneg hCT (Real.rpow_nonneg (by linarith) _)) (Real.sqrt_nonneg _)
  have hfin := hmain _ σ hUev hbr hσev hNev hρ0 hρ1 hP0 hc1 hc2 hc3 hc4 (hB x) hC0 hTD hTT
    a b e
  refine hfin.trans (mul_le_mul_of_nonneg_right ?_ (mul_nonneg (mul_nonneg
    (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)) (Real.sqrt_nonneg _)))
  -- the rate of the tangential part
  have hule : shiftedPotential f p x ≤ L * (paperPotential f x - r) := by
    change paperPotential f x + (1 - paperPotential f p) ≤ _
    rw [hLdef]
    nlinarith [le_abs_self (r + (1 - paperPotential f p)),
      abs_nonneg (r + (1 - paperPotential f p)),
      mul_le_mul_of_nonneg_left hs1 (abs_nonneg (r + (1 - paperPotential f p)))]
  have hrs := rate_shift hs1 hL1 hu1 hule
  have hsq : Real.sqrt (1 / (c * shiftedPotential f p x)) =
      (Real.sqrt c)⁻¹ * shiftedPotential f p x ^ (-(1 / 2 : ℝ)) := by
    rw [one_div, Real.sqrt_inv, Real.sqrt_mul hc0.le, mul_inv, hsu, inv_inv]
  have hPle : CT * (paperPotential f x - r) ^ (-(1 / 16 : ℝ)) *
      Real.sqrt (1 / (c * shiftedPotential f p x)) ≤
      CT * L ^ (1 / 16 : ℝ) * (Real.sqrt c)⁻¹ * shiftedPotential f p x ^ (-(9 / 16 : ℝ)) := by
    rw [hsq, ← hρ16]
    calc CT * (paperPotential f x - r) ^ (-(1 / 16 : ℝ)) *
          ((Real.sqrt c)⁻¹ * shiftedPotential f p x ^ (-(1 / 2 : ℝ)))
        ≤ CT * (L ^ (1 / 16 : ℝ) * shiftedPotential f p x ^ (-(1 / 16 : ℝ))) *
          ((Real.sqrt c)⁻¹ * shiftedPotential f p x ^ (-(1 / 2 : ℝ))) :=
          mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left hrs hCT)
            (mul_nonneg (inv_nonneg.mpr (Real.sqrt_nonneg _)) hρ0.le)
      _ = _ := by ring
  have hQle : KQ * (shiftedPotential f p x ^ (-(1 / 2 : ℝ))) ^ 2 ≤
      KQ * shiftedPotential f p x ^ (-(9 / 16 : ℝ)) := mul_le_mul_of_nonneg_left hρ9 hKQ
  linarith

/-- **Hypothesis (3) of Part 77: the derivative bound of the Lie derivative along the lifted
Killing fields.**  On a noncollapsed steady soliton, for a compact level above the cut-off and
a Killing field `Ū` of the limit `γ̄` of the rescaled level metrics (convergence in `C¹` with
the rate `s^(-1/8)`, bounds in every `C^q`), the lift `U` of `Ū` satisfies
`|∇(L_U g)| ≤ C u^(-9/16)` beyond the level `r + s₀`. -/
theorem steady_lift_derivative_bound [SigmaCompactSpace M] {kappa : ℝ}
    (h : SteadyNoncollapsed3 g f kappa) {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ r : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) (har : a₁ < r)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧
      IsMIntegralCurve γ (fun y : M ↦ transportSection (g := g) hcrit hp h01 y))
    (hreg : ∀ x : M, paperPotential f x = r →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x)
    (hproper : IsProperMap (paperPotential f : M → ℝ))
    [CompactSpace (LevelSetSpace (paperPotential f) r)]
    {c₀ : ℝ} (hc₀ : 0 < c₀)
    (hlow : ∀ x : M, a₁ ≤ paperPotential f x → c₀ ≤ normGradSqFun g (paperPotential f) x)
    {c s₀ : ℝ} (hc0 : 0 < c) (hs₀ : 0 < s₀) (hκ : 1 ≤ r + s₀ + (1 - paperPotential f p)) :
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    ∀ (γbar : SmoothRiemannianMetric 𝓘(ℝ, MorseModel 2) (LevelSetSpace (paperPotential f) r))
      (Ub : Cₛ^∞⟮𝓘(ℝ, MorseModel 2); MorseModel 2,
        (TangentSpace 𝓘(ℝ, MorseModel 2) : LevelSetSpace (paperPotential f) r → Type _)⟯)
      {A : ℝ},
    (∀ (y : LevelSetSpace (paperPotential f) r) (v w : TangentSpace 𝓘(ℝ, MorseModel 2) y),
      lieDerivMetric γbar Ub y v w = 0) →
    (∀ a : ℕ, a ≤ 1 → ∀ s, s₀ ≤ s → ∀ y : LevelSetSpace (paperPotential f) r,
      metricDerivNorm a (levelFamily g f hcrit hp h01 hc r hreg hc0 s) γbar γbar y ≤
        A * s ^ (-(1 / 8 : ℝ))) →
    (∀ q : ℕ, ∃ C : ℝ, ∀ s, s₀ ≤ s → ∀ y : LevelSetSpace (paperPotential f) r,
      metricCovDerivNorm q (levelFamily g f hcrit hp h01 hc r hreg hc0 s) γbar y ≤ C) →
    ∃ C : ℝ, ∀ x : M, r + s₀ < paperPotential f x → ∀ a b e : TangentSpace (model 3) x,
      |metricNabla0S g (metricLieTensor g (liftField (transportSection (g := g) hcrit hp h01)
          hc har (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) har
          (lt_add_of_pos_right r hs₀) Ub)) x (vec3 a b e)| ≤
        C * shiftedPotential f p x ^ (-(9 / 16 : ℝ)) *
          (Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x b b) *
            Real.sqrt (g.inner x e e)) := by
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  intro γbar Ub A hkill hrate hbdd
  obtain ⟨S, Cf, hS0, hfar⟩ := steady_lift_derivative_far h hcrit hp h01 har hc hreg hproper
    hc₀ hlow hc0 hs₀ hκ γbar Ub hkill hrate hbdd
  obtain ⟨hu, -, -⟩ := steady_decay_inputs h hcrit
  have hcomp : IsCompact ((paperPotential f : M → ℝ) ⁻¹' Set.Icc (r + s₀) (r + S)) :=
    hproper.isCompact_preimage isCompact_Icc
  obtain ⟨Kc, hKc⟩ := exists_pnorm_bound_on g
    (metricLieTensor g (liftField (transportSection (g := g) hcrit hp h01) hc har
      (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) har
      (lt_add_of_pos_right r hs₀) Ub)) 1 hcomp
  set umax : ℝ := r + S + (1 - paperPotential f p) with humaxdef
  have humax1 : 1 ≤ umax := by
    rw [humaxdef]
    linarith
  have humax0 : 0 < umax := lt_of_lt_of_le one_pos humax1
  have hpow0 : 0 ≤ umax ^ (9 / 16 : ℝ) := Real.rpow_nonneg humax0.le _
  refine ⟨|Cf| + |Kc| * umax ^ (9 / 16 : ℝ), fun x hx a b e => ?_⟩
  have hu1 := hu x
  have hu0 : 0 < shiftedPotential f p x := lt_of_lt_of_le one_pos hu1
  have hw0 : 0 ≤ shiftedPotential f p x ^ (-(9 / 16 : ℝ)) := Real.rpow_nonneg hu0.le _
  have hP : 0 ≤ Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x b b) *
      Real.sqrt (g.inner x e e) :=
    mul_nonneg (mul_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)) (Real.sqrt_nonneg _)
  rcases le_or_gt (r + S) (paperPotential f x) with hfarx | hnear
  · refine (hfar x hfarx a b e).trans ?_
    have h1 : Cf ≤ |Cf| + |Kc| * umax ^ (9 / 16 : ℝ) :=
      (le_abs_self Cf).trans (le_add_of_nonneg_right (mul_nonneg (abs_nonneg _) hpow0))
    exact mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right h1 hw0) hP
  · have hmem : x ∈ (paperPotential f : M → ℝ) ⁻¹' Set.Icc (r + s₀) (r + S) :=
      ⟨hx.le, hnear.le⟩
    have hk := hKc x hmem
    have h0 := abs_covStep_le_pnorm g
      (metricLieTensor g (liftField (transportSection (g := g) hcrit hp h01) hc har
        (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) har
        (lt_add_of_pos_right r hs₀) Ub)) x (vec3 a b e)
    rw [Fin.prod_univ_three] at h0
    have hule : shiftedPotential f p x ≤ umax := by
      change paperPotential f x + (1 - paperPotential f p) ≤ _
      rw [humaxdef]
      linarith
    have hw : umax ^ (-(9 / 16 : ℝ)) ≤ shiftedPotential f p x ^ (-(9 / 16 : ℝ)) :=
      Real.rpow_le_rpow_of_nonpos hu0 hule (by norm_num)
    have hone : umax ^ (9 / 16 : ℝ) * umax ^ (-(9 / 16 : ℝ)) = 1 := by
      rw [← Real.rpow_add humax0]
      have h0 : (9 / 16 + -(9 / 16) : ℝ) = 0 := by norm_num
      rw [h0, Real.rpow_zero]
    have h1 : |Kc| ≤ |Kc| * umax ^ (9 / 16 : ℝ) * shiftedPotential f p x ^ (-(9 / 16 : ℝ)) := by
      have h2 : |Kc| * umax ^ (9 / 16 : ℝ) * umax ^ (-(9 / 16 : ℝ)) ≤
          |Kc| * umax ^ (9 / 16 : ℝ) * shiftedPotential f p x ^ (-(9 / 16 : ℝ)) :=
        mul_le_mul_of_nonneg_left hw (mul_nonneg (abs_nonneg _) hpow0)
      rw [mul_assoc, hone, mul_one] at h2
      exact h2
    have h2 : |Kc| * umax ^ (9 / 16 : ℝ) * shiftedPotential f p x ^ (-(9 / 16 : ℝ)) ≤
        (|Cf| + |Kc| * umax ^ (9 / 16 : ℝ)) * shiftedPotential f p x ^ (-(9 / 16 : ℝ)) :=
      mul_le_mul_of_nonneg_right (le_add_of_nonneg_left (abs_nonneg _)) hw0
    exact (h0.trans (mul_le_mul_of_nonneg_right (hk.trans (le_abs_self _)) hP)).trans
      (mul_le_mul_of_nonneg_right (h1.trans h2) hP)

end BryantVerification.LevelLift
