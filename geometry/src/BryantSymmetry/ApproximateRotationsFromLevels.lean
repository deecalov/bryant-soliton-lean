import BryantSymmetry.LevelTangentLie
import BryantSymmetry.KillingFrameFromApproximate
import BryantSymmetry.RotationalSymmetryFromApproximate
import DifferentialGeometry.Geometry.Metric.Evaluation

/-!
# Proposition 3.2 from the level data of Section 3

The hypothesis `LevelRotationFields g f p` collects, on the soliton itself, what Section 3 of
[Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264) establishes about the fields
`U_1, U_2, U_3` before the proof of Proposition 3.2 (with `u` the shifted potential, `r` in the
paper, and constants `a₀`, `c > 0`, `C ≥ 0`), on the region `{F > a₀}`:

* `U_a` is tangent to the levels of `F` (construction of the `U_a`);
* `[U_a, ∇F]` is parallel to `∇F` (equation (13));
* `Σ_a g(U_a, v)² = c u |v|² + O(u^(7/8)) |v|²` for `v` tangent to the levels (equations (10)
  and (11), the third claim of Proposition 3.2 up to the normalising constant);
* the tangential part of `L_{U_a} g` is `O(u^(-1/8))` (equation (12) and step 1 of the proof);
* `|∇ L_{U_a} g| = O(u^(-9/16))` (step 5 of the proof, the interpolation).

From these, by Part 61 (normal components of `L_U g`, the bracket through `dR`) and the curvature
bounds of the accepted tree (`|Ric(∇F, ·)| ≤ K R^(3/2)`, `R ≤ b / u`, `|∇F|² → C`), together with
compactness of the sublevel sets for the region `{F ≤ a₂}`, this module proves
`ApproximateRotations g f p` at the critical point (Proposition 3.2 in the form of Part 56), and
then the goal of the program (Part 59).
-/

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RicciIdentity
open DifferentialGeometry.Tensor.RSTensor
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
open DifferentialGeometry.PDE.RicciFlow
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
open BryantVerification.Roundness
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

/-- **The level data of Section 3** (before the proof of Proposition 3.2), on `{F > a₀}`. -/
def LevelRotationFields (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯)
    (p : M) : Prop :=
  ∃ (U : Fin 3 → SmoothVectorField M) (a₀ c C : ℝ), 0 < c ∧ 0 ≤ C ∧
    (∀ i x, a₀ < paperPotential f x →
      g.inner x (U i x) (potentialGradientSection g f x) = 0) ∧
    (∀ i x, a₀ < paperPotential f x → ∃ φ : ℝ,
      VectorField.mlieBracket (model 3) (U i) (potentialGradientSection g f) x =
        φ • potentialGradientSection g f x) ∧
    (∀ x, a₀ < paperPotential f x → ∀ v,
      g.inner x (potentialGradientSection g f x) v = 0 →
      |∑ i, (g.inner x (U i x) v) ^ 2 - c * shiftedPotential f p x * g.inner x v v| ≤
        C * shiftedPotential f p x ^ (7 / 8 : ℝ) * g.inner x v v) ∧
    (∀ i x, a₀ < paperPotential f x → ∀ v w,
      g.inner x (potentialGradientSection g f x) v = 0 →
      g.inner x (potentialGradientSection g f x) w = 0 →
      |lieDerivMetric g (U i) x v w| ≤
        C * shiftedPotential f p x ^ (-(1 / 8 : ℝ)) *
          (Real.sqrt (g.inner x v v) * Real.sqrt (g.inner x w w))) ∧
    (∀ i x, a₀ < paperPotential f x → ∀ a b e,
      |metricNabla0S g (metricLieTensor g (U i)) x (vec3 a b e)| ≤
        C * shiftedPotential f p x ^ (-(9 / 16 : ℝ)) *
          (Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x b b) * Real.sqrt (g.inner x e e)))

/-- The real inequality behind the frame bound: `C u^(7/8) ≤ c u / 2` once
`u ≥ (2C/c + 1)^8`. -/
theorem frame_real {c C u : ℝ} (hc : 0 < c) (hC : 0 ≤ C) (hu1 : 1 ≤ u)
    (hu : (2 * C / c + 1) ^ (8 : ℝ) ≤ u) :
    C * u ^ (7 / 8 : ℝ) ≤ c / 2 * u := by
  have hT0 : 0 < 2 * C / c + 1 := by positivity
  have hu0 : 0 < u := by linarith
  have h18 : 2 * C / c + 1 ≤ u ^ (8⁻¹ : ℝ) := by
    have h := Real.rpow_le_rpow (Real.rpow_nonneg hT0.le _) hu (by norm_num : (0 : ℝ) ≤ 8⁻¹)
    rwa [Real.rpow_rpow_inv hT0.le (by norm_num)] at h
  have hsplit : u = u ^ (7 / 8 : ℝ) * u ^ (8⁻¹ : ℝ) := by
    rw [← Real.rpow_add hu0]
    norm_num
  have h78 : 0 ≤ u ^ (7 / 8 : ℝ) := Real.rpow_nonneg hu0.le _
  have hcT : C ≤ c / 2 * (2 * C / c + 1) := by
    have : c / 2 * (2 * C / c + 1) = C + c / 2 := by
      field_simp
    rw [this]
    linarith
  calc C * u ^ (7 / 8 : ℝ) ≤ (c / 2 * (2 * C / c + 1)) * u ^ (7 / 8 : ℝ) :=
        mul_le_mul_of_nonneg_right hcT h78
    _ ≤ (c / 2 * u ^ (8⁻¹ : ℝ)) * u ^ (7 / 8 : ℝ) := by
        apply mul_le_mul_of_nonneg_right _ h78
        exact mul_le_mul_of_nonneg_left h18 (by positivity)
    _ = c / 2 * (u ^ (7 / 8 : ℝ) * u ^ (8⁻¹ : ℝ)) := by ring
    _ = c / 2 * u := by rw [← hsplit]

/-- A continuous function with a power bound on `{F ≥ a₂}` has a global power bound (the
sublevel sets of the potential are compact and `u ≥ 1`). -/
theorem steady_global_decay (h : SteadyNoncollapsed3 g f kappa) {p : M}
    (hu1 : ∀ x, 1 ≤ shiftedPotential f p x) {φ : M → ℝ} (hφ : Continuous φ) {ε D a₂ : ℝ}
    (hε : 0 ≤ ε) (hD : 0 ≤ D)
    (hout : ∀ x, a₂ ≤ paperPotential f x → φ x ≤ D * shiftedPotential f p x ^ (-ε)) :
    ∃ C', 0 ≤ C' ∧ ∀ x, φ x ≤ C' * shiftedPotential f p x ^ (-ε) := by
  obtain ⟨M₀, hM₀⟩ := (steady_potential_sublevel_compact h a₂).exists_bound_of_continuousOn
    hφ.continuousOn
  set A := max 1 (a₂ + (1 - paperPotential f p)) with hA
  have hA1 : 1 ≤ A := le_max_left _ _
  have hA0 : 0 < A := by linarith
  set M₁ := max M₀ 0 with hM₁def
  have hM₁ : 0 ≤ M₁ := le_max_right _ _
  refine ⟨max D (M₁ * A ^ ε), le_max_of_le_left hD, fun x => ?_⟩
  have hux : 0 < shiftedPotential f p x := lt_of_lt_of_le one_pos (hu1 x)
  have hpos : 0 ≤ shiftedPotential f p x ^ (-ε) := Real.rpow_nonneg hux.le _
  by_cases hx : a₂ ≤ paperPotential f x
  · calc φ x ≤ D * shiftedPotential f p x ^ (-ε) := hout x hx
      _ ≤ _ := mul_le_mul_of_nonneg_right (le_max_left _ _) hpos
  · have hlt := not_le.mp hx
    have hxS : x ∈ {x : M | paperPotential f x ≤ a₂} := le_of_lt hlt
    have h1 := hM₀ x hxS
    rw [Real.norm_eq_abs] at h1
    have hφx : φ x ≤ M₁ := (le_abs_self _).trans (h1.trans (le_max_left _ _))
    have huA : shiftedPotential f p x ≤ A := by
      have he : shiftedPotential f p x = paperPotential f x + (1 - paperPotential f p) := rfl
      rw [he]
      exact le_max_of_le_right (by linarith)
    have hrp : A ^ (-ε) ≤ shiftedPotential f p x ^ (-ε) :=
      Real.rpow_le_rpow_of_nonpos hux huA (by linarith)
    have hAA : A ^ ε * A ^ (-ε) = 1 := by
      rw [← Real.rpow_add hA0]
      simp
    calc φ x ≤ M₁ := hφx
      _ = M₁ * A ^ ε * A ^ (-ε) := by rw [mul_assoc, hAA, mul_one]
      _ ≤ M₁ * A ^ ε * shiftedPotential f p x ^ (-ε) :=
          mul_le_mul_of_nonneg_left hrp (mul_nonneg hM₁ (Real.rpow_nonneg hA0.le _))
      _ ≤ _ := mul_le_mul_of_nonneg_right (le_max_right _ _) hpos

/-- **Proposition 3.2 from the level data of Section 3**, at the critical point. -/
theorem approximateRotations_of_levelRotations (h : SteadyNoncollapsed3 g f kappa) {p : M}
    (hp : mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) p = 0)
    (hL : LevelRotationFields g f p) : ApproximateRotations g f p := by
  obtain ⟨U, a₀, c, C, hc, hC, htan, hbr, hframe, hlie, hnabla⟩ := hL
  -- the critical point is the minimum, so `u ≥ 1`
  obtain ⟨p₀, -, hmin₀, huniq⟩ := steady_unique_potential_minimum h
  have hpp : p = p₀ := huniq p hp
  have hmin : ∀ x, paperPotential f p ≤ paperPotential f x := by
    intro x
    by_cases hx : x = p₀
    · rw [hx, hpp]
    · rw [hpp]
      exact (hmin₀ x hx).le
  have hu1 : ∀ x, 1 ≤ shiftedPotential f p x := by
    intro x
    have he : shiftedPotential f p x = paperPotential f x + (1 - paperPotential f p) := rfl
    rw [he]
    linarith [hmin x]
  have hu0 : ∀ x, 0 < shiftedPotential f p x := fun x => lt_of_lt_of_le one_pos (hu1 x)
  -- `0 ≤ R ≤ b / u`
  obtain ⟨p', a, b, ha, hb, hu', hRb⟩ := steady_scalar_potential_comparison h
  have hFp' : paperPotential f p' = paperPotential f p := by
    have h1 := hu' p
    have h2 := hmin p'
    have he : shiftedPotential f p' p = paperPotential f p + (1 - paperPotential f p') := rfl
    rw [he] at h1
    linarith
  have hR : ∀ x, 0 ≤ metricScalarAt g x ∧
      metricScalarAt g x ≤ b / shiftedPotential f p x := by
    intro x
    have hux : shiftedPotential f p' x = shiftedPotential f p x := by
      change paperPotential f x + (1 - paperPotential f p') =
        paperPotential f x + (1 - paperPotential f p)
      rw [hFp']
    obtain ⟨hl, hr⟩ := hRb x
    rw [hux] at hl hr
    exact ⟨le_trans (div_nonneg ha.le (hu0 x).le) hl, hr⟩
  -- `|∇F|² ≥ C_s / 2` on high levels
  obtain ⟨Cs, hCs, -, hconv⟩ := steady_potential_gradient_energy h
  obtain ⟨a₁, ha₁⟩ := hconv (Cs / 2) (by positivity)
  have hXpos : ∀ x, a₁ ≤ paperPotential f x →
      Cs / 2 ≤ g.inner x (potentialGradientSection g f x) (potentialGradientSection g f x) := by
    intro x hx
    have h' := (abs_le.mp (ha₁ x hx)).1
    change Cs / 2 ≤
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x)
    linarith
  obtain ⟨K, hK, hRic⟩ := steady_ricci_gradient_scalar_bound h
  -- tangency near every point of `{F > a₀}`
  have hFc : Continuous (paperPotential f : M → ℝ) := (paperPotential f).contMDiff.continuous
  have hev : ∀ i x, a₀ < paperPotential f x →
      (fun y => g.inner y (U i y) (potentialGradientSection g f y)) =ᶠ[𝓝 x]
        fun _ => (0 : ℝ) := by
    intro i x hx
    exact Filter.eventually_of_mem ((isOpen_lt continuous_const hFc).mem_nhds hx)
      (fun y hy => htan i y hy)
  -- `|U_i|² ≤ (c + C) u`
  have hUn : ∀ i x, a₀ < paperPotential f x →
      g.inner x (U i x) (U i x) ≤ (c + C) * shiftedPotential f p x := by
    intro i x hx
    have hT : g.inner x (potentialGradientSection g f x) (U i x) = 0 := by
      rw [g.symm]
      exact htan i x hx
    have hfr := hframe x hx (U i x) hT
    have hs0 : 0 ≤ g.inner x (U i x) (U i x) := metric_self_nonneg g x _
    have hsum : (g.inner x (U i x) (U i x)) ^ 2 ≤ ∑ j, (g.inner x (U j x) (U i x)) ^ 2 :=
      Finset.single_le_sum (f := fun j => (g.inner x (U j x) (U i x)) ^ 2)
        (fun j _ => sq_nonneg _) (Finset.mem_univ i)
    have h78 : shiftedPotential f p x ^ (7 / 8 : ℝ) ≤ shiftedPotential f p x := by
      have h' := Real.rpow_le_rpow_of_exponent_le (hu1 x) (by norm_num : (7 / 8 : ℝ) ≤ 1)
      rwa [Real.rpow_one] at h'
    have hup : ∑ j, (g.inner x (U j x) (U i x)) ^ 2 ≤
        (c + C) * shiftedPotential f p x * g.inner x (U i x) (U i x) := by
      have h1 := (abs_le.mp hfr).2
      have h2 : C * shiftedPotential f p x ^ (7 / 8 : ℝ) * g.inner x (U i x) (U i x) ≤
          C * shiftedPotential f p x * g.inner x (U i x) (U i x) :=
        mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left h78 hC) hs0
      linarith
    rcases hs0.eq_or_lt with h0 | hpos
    · rw [← h0]
      exact mul_nonneg (by linarith) (hu0 x).le
    · have hss : g.inner x (U i x) (U i x) * g.inner x (U i x) (U i x) ≤
          ((c + C) * shiftedPotential f p x) * g.inner x (U i x) (U i x) := by
        nlinarith
      exact le_of_mul_le_mul_right hss hpos
  -- `|dR(U_i)| ≤ K₁ / u`
  obtain ⟨K₁, hK₁0, hdR⟩ : ∃ K₁ : ℝ, 0 ≤ K₁ ∧ ∀ i x, a₀ < paperPotential f x →
      |(show ℝ from mfderiv (model 3) 𝓘(ℝ) (fun y : M => metricScalarAt g y) x (U i x))| ≤
        K₁ * (shiftedPotential f p x)⁻¹ := by
    refine ⟨2 * K * b * Real.sqrt (b * (c + C)), by positivity, fun i x hx => ?_⟩
    have h2 := ricci_gradient_scalar g f h.steady x (U i x)
    change 2 * ricciTensor g x (gradFun g (paperPotential f) x) (U i x) = _ at h2
    have hval : (show ℝ from mfderiv (model 3) 𝓘(ℝ) (fun y : M => metricScalarAt g y) x
        (U i x)) = -(2 * ricciTensor g x (gradFun g (paperPotential f) x) (U i x)) := by
      linarith
    rw [hval, abs_neg, abs_mul, abs_two]
    have hric := hRic x (U i x)
    obtain ⟨hR0, hRu⟩ := hR x
    have hbu : 0 ≤ b / shiftedPotential f p x := div_nonneg hb.le (hu0 x).le
    have hRR : metricScalarAt g x * Real.sqrt (metricScalarAt g x) ≤
        b / shiftedPotential f p x * Real.sqrt (b / shiftedPotential f p x) :=
      mul_le_mul hRu (Real.sqrt_le_sqrt hRu) (Real.sqrt_nonneg _) hbu
    have hUs : Real.sqrt (g.inner x (U i x) (U i x)) ≤
        Real.sqrt ((c + C) * shiftedPotential f p x) := Real.sqrt_le_sqrt (hUn i x hx)
    have hprod : Real.sqrt (b / shiftedPotential f p x) *
        Real.sqrt ((c + C) * shiftedPotential f p x) = Real.sqrt (b * (c + C)) := by
      rw [← Real.sqrt_mul hbu]
      congr 1
      field_simp [(hu0 x).ne']
    have hstep : K * (metricScalarAt g x * Real.sqrt (metricScalarAt g x)) *
        Real.sqrt (g.inner x (U i x) (U i x)) ≤
        K * (b / shiftedPotential f p x * Real.sqrt (b / shiftedPotential f p x)) *
          Real.sqrt ((c + C) * shiftedPotential f p x) :=
      mul_le_mul (mul_le_mul_of_nonneg_left hRR hK.le) hUs (Real.sqrt_nonneg _)
        (mul_nonneg hK.le (mul_nonneg hbu (Real.sqrt_nonneg _)))
    calc 2 * |ricciTensor g x (gradFun g (paperPotential f) x) (U i x)| ≤
        2 * (K * (b / shiftedPotential f p x * Real.sqrt (b / shiftedPotential f p x)) *
          Real.sqrt ((c + C) * shiftedPotential f p x)) := by linarith
      _ = 2 * K * (b / shiftedPotential f p x) * (Real.sqrt (b / shiftedPotential f p x) *
          Real.sqrt ((c + C) * shiftedPotential f p x)) := by ring
      _ = 2 * K * b * Real.sqrt (b * (c + C)) * (shiftedPotential f p x)⁻¹ := by
          rw [hprod, div_eq_mul_inv]
          ring
  -- the frame bound
  have hframe_low : ∀ x, max (a₀ + 1) ((2 * C / c + 1) ^ (8 : ℝ) +
      2 * |paperPotential f p| + 2) ≤ paperPotential f x → ∀ v,
      g.inner x (potentialGradientSection g f x) v = 0 →
      (c / 4 * paperPotential f x) * g.inner x v v ≤ ∑ i, (g.inner x (U i x) v) ^ 2 := by
    intro x hx v hv
    have hmx := le_max_left (a₀ + 1)
      ((2 * C / c + 1) ^ (8 : ℝ) + 2 * |paperPotential f p| + 2)
    have hx0 : a₀ < paperPotential f x := by linarith
    have hx1 : (2 * C / c + 1) ^ (8 : ℝ) + 2 * |paperPotential f p| + 2 ≤
        paperPotential f x := le_trans (le_max_right _ _) hx
    have hfr := hframe x hx0 v hv
    have hvv := metric_self_nonneg g x v
    have he : shiftedPotential f p x = paperPotential f x + (1 - paperPotential f p) := rfl
    have hab := le_abs_self (paperPotential f p)
    have hab0 := abs_nonneg (paperPotential f p)
    have hT0 : 0 ≤ (2 * C / c + 1) ^ (8 : ℝ) := Real.rpow_nonneg (by positivity) _
    have huT : (2 * C / c + 1) ^ (8 : ℝ) ≤ shiftedPotential f p x := by
      rw [he]
      linarith
    have hhalf : paperPotential f x / 2 ≤ shiftedPotential f p x := by
      rw [he]
      linarith
    have hreal := frame_real hc hC (hu1 x) huT
    have h1 := (abs_le.mp hfr).1
    have h2 : C * shiftedPotential f p x ^ (7 / 8 : ℝ) * g.inner x v v ≤
        c / 2 * shiftedPotential f p x * g.inner x v v := mul_le_mul_of_nonneg_right hreal hvv
    have h3 : c / 4 * paperPotential f x * g.inner x v v ≤
        c / 2 * shiftedPotential f p x * g.inner x v v := by
      apply mul_le_mul_of_nonneg_right _ hvv
      have := mul_le_mul_of_nonneg_left hhalf (by positivity : (0 : ℝ) ≤ c / 2)
      linarith
    linarith
  -- the outer region
  have hout : ∀ x, max (a₀ + 1) a₁ ≤ paperPotential f x →
      a₀ < paperPotential f x ∧ 0 < g.inner x (potentialGradientSection g f x)
        (potentialGradientSection g f x) ∧
      Cs / 2 ≤ g.inner x (potentialGradientSection g f x) (potentialGradientSection g f x) := by
    intro x hx
    have hx0 : a₀ < paperPotential f x := by linarith [le_max_left (a₀ + 1) a₁]
    have hx1 : a₁ ≤ paperPotential f x := le_trans (le_max_right _ _) hx
    have hXx := hXpos x hx1
    exact ⟨hx0, by linarith, hXx⟩
  -- the decay of `L_U g`
  have hdec : ∀ i, TensorPowerDecay g (shiftedPotential f p) (1 / 32) (metricLieTensor g (U i)) := by
    intro i
    have hcont : Continuous fun x => metricTensorNorm g (metricLieTensor g (U i)) x :=
      Real.continuous_sqrt.comp (normSq0S_cont g (metricLieTensor g (U i)))
    have hb' : ∀ x, max (a₀ + 1) a₁ ≤ paperPotential f x →
        metricTensorNorm g (metricLieTensor g (U i)) x ≤
          (3 * (C + 2 * K₁ / Cs)) * shiftedPotential f p x ^ (-(1 / 32 : ℝ)) := by
      intro x hx
      obtain ⟨hx0, hXp, hXx⟩ := hout x hx
      obtain ⟨φ, hφ⟩ := hbr i x hx0
      have hux := hu0 x
      have hb1 := lieTensor_norm_le_of_level_tangent g f h.steady (U i) (hev i x hx0) hφ hXp
        (K := C * shiftedPotential f p x ^ (-(1 / 8 : ℝ)))
        (L := 2 * K₁ / Cs * (shiftedPotential f p x)⁻¹) (by positivity) (by positivity)
        (hlie i x hx0) (by
          calc _ ≤ K₁ * (shiftedPotential f p x)⁻¹ := hdR i x hx0
            _ = 2 * K₁ / Cs * (shiftedPotential f p x)⁻¹ * (Cs / 2) := by
                field_simp
            _ ≤ 2 * K₁ / Cs * (shiftedPotential f p x)⁻¹ *
                g.inner x (potentialGradientSection g f x) (potentialGradientSection g f x) :=
                mul_le_mul_of_nonneg_left hXx (by positivity))
      have e1 : shiftedPotential f p x ^ (-(1 / 8 : ℝ)) ≤
          shiftedPotential f p x ^ (-(1 / 32 : ℝ)) :=
        Real.rpow_le_rpow_of_exponent_le (hu1 x) (by norm_num)
      have e2 : (shiftedPotential f p x)⁻¹ ≤ shiftedPotential f p x ^ (-(1 / 32 : ℝ)) := by
        rw [← Real.rpow_neg_one]
        exact Real.rpow_le_rpow_of_exponent_le (hu1 x) (by norm_num)
      calc _ ≤ 3 * (C * shiftedPotential f p x ^ (-(1 / 8 : ℝ)) +
            2 * K₁ / Cs * (shiftedPotential f p x)⁻¹) := hb1
        _ ≤ 3 * (C * shiftedPotential f p x ^ (-(1 / 32 : ℝ)) +
            2 * K₁ / Cs * shiftedPotential f p x ^ (-(1 / 32 : ℝ))) := by gcongr
        _ = _ := by ring
    obtain ⟨C', hC', hb⟩ := steady_global_decay h hu1 hcont (by norm_num) (by positivity) hb'
    exact ⟨C', hC', hb⟩
  -- the drift
  have hdrift : ∀ i, ∃ B : ℝ, 0 ≤ B ∧ ∀ x,
      Real.sqrt (g.inner x (vectorDrift g f (U i) x) (vectorDrift g f (U i) x)) ≤
        B * shiftedPotential f p x ^ (-(9 / 16 : ℝ)) := by
    intro i
    have hcont : Continuous fun x =>
        Real.sqrt (g.inner x (vectorDrift g f (U i) x) (vectorDrift g f (U i) x)) := by
      have h1 := (Metric.contMDiff_metric_inner g (vectorDriftField g f (U i))
        (vectorDriftField g f (U i))).continuous
      have h2 : (fun x => g.inner x (vectorDriftField g f (U i) x)
          (vectorDriftField g f (U i) x)) =
          fun x => g.inner x (vectorDrift g f (U i) x) (vectorDrift g f (U i) x) := by
        funext x
        rw [vectorDriftField_apply]
      rw [h2] at h1
      exact Real.continuous_sqrt.comp h1
    have ha' : ∀ x, max (a₀ + 1) a₁ ≤ paperPotential f x →
        Real.sqrt (g.inner x (vectorDrift g f (U i) x) (vectorDrift g f (U i) x)) ≤
          (9 / 2 * C + K₁ / Real.sqrt (Cs / 2)) *
            shiftedPotential f p x ^ (-(9 / 16 : ℝ)) := by
      intro x hx
      obtain ⟨hx0, hXp, hXx⟩ := hout x hx
      obtain ⟨φ, hφ⟩ := hbr i x hx0
      have hux := hu0 x
      have hd := drift_norm_le_of_level_tangent g f h.steady (U i) (hev i x hx0) hφ hXp
        (K := C * shiftedPotential f p x ^ (-(9 / 16 : ℝ))) (hnabla i x hx0)
      have hsq : 0 < Real.sqrt (Cs / 2) := Real.sqrt_pos.mpr (by positivity)
      have hq : |(show ℝ from mfderiv (model 3) 𝓘(ℝ) (fun y : M => metricScalarAt g y) x
            (U i x))| /
          Real.sqrt (g.inner x (potentialGradientSection g f x)
            (potentialGradientSection g f x)) ≤
          K₁ * (shiftedPotential f p x)⁻¹ / Real.sqrt (Cs / 2) := by
        gcongr
        exact hdR i x hx0
      have e : (shiftedPotential f p x)⁻¹ ≤ shiftedPotential f p x ^ (-(9 / 16 : ℝ)) := by
        rw [← Real.rpow_neg_one]
        exact Real.rpow_le_rpow_of_exponent_le (hu1 x) (by norm_num)
      calc _ ≤ 9 / 2 * (C * shiftedPotential f p x ^ (-(9 / 16 : ℝ))) +
            K₁ * (shiftedPotential f p x)⁻¹ / Real.sqrt (Cs / 2) := by linarith
        _ ≤ 9 / 2 * (C * shiftedPotential f p x ^ (-(9 / 16 : ℝ))) +
            K₁ * shiftedPotential f p x ^ (-(9 / 16 : ℝ)) / Real.sqrt (Cs / 2) := by gcongr
        _ = _ := by ring
    exact steady_global_decay h hu1 hcont (by norm_num) (by positivity) ha'
  choose B hB0 hB using hdrift
  refine ⟨U, ∑ i, B i, c / 4,
    max (a₀ + 1) ((2 * C / c + 1) ^ (8 : ℝ) + 2 * |paperPotential f p| + 2),
    Finset.sum_nonneg (fun i _ => hB0 i), by positivity, ?_, hdec, hframe_low⟩
  intro i x
  calc _ ≤ B i * shiftedPotential f p x ^ (-(9 / 16 : ℝ)) := hB i x
    _ ≤ (∑ j, B j) * shiftedPotential f p x ^ (-(9 / 16 : ℝ)) :=
        mul_le_mul_of_nonneg_right
          (Finset.single_le_sum (fun j _ => hB0 j) (Finset.mem_univ i))
          (Real.rpow_nonneg (hu0 x).le _)

end BryantVerification.Killing

namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open BryantVerification.UpstreamAdapter BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [MetricSpace M] [CompleteSpace M]
  [ChartedSpace (Model 3) M] [IsManifold (model 3) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace (model 3) p)]
  [IsContMDiffRiemannianBundle (model 3) ∞ (Model 3) (fun p : M => TangentSpace (model 3) p)]
  [IsRiemannianManifold (model 3) M] [SigmaCompactSpace M]

/-- **The goal of the program under the level data of Section 3** at the critical point of
every steady noncollapsed soliton. -/
theorem rotationalSymmetryGoal_of_levelRotations (f : C^∞⟮model 3, M; ℝ⟯) (kappa : ℝ)
    (hlev : SteadyNoncollapsed3 (smoothMetric (N := 3) (M := M)) f kappa → ∀ p : M,
      mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) p = 0 →
        LevelRotationFields (smoothMetric (N := 3) (M := M)) f p) :
    RotationalSymmetryGoal f kappa :=
  rotationalSymmetryGoal_of_approximate f kappa fun h p hp =>
    approximateRotations_of_levelRotations h hp (hlev h p hp)

end BryantVerification.Symmetry
