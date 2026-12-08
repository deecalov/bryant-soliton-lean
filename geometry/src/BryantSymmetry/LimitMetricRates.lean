import BryantSymmetry.MetricFamilyLimit
import BryantSymmetry.LieDerivativeReference
import BryantSymmetry.TensorDriftIntrinsic
import DifferentialGeometry.Geometry.Metric.TensorInner.FiberMetric.Tensor0SMetricContinuity

/-!
# Rates with respect to the limit metric, and the rates (10) and (12)

On a compact manifold, let `γ_s` (`s ≥ s₀ > 0`) be a family of smooth metrics whose bounds do not
depend on the reference metric: for every smooth reference metric `g_ref` the covariant
derivatives of all orders are bounded, `γ_s ≥ c g_ref`, and the `C⁰` and `C¹` tails are
`O(s^(-ε))`.  Then (`exists_limit_metric_self_rates`) there is a smooth metric `γ̄` with

  `|∇̄^a (γ_s - γ̄)|_γ̄ ≤ A s^(-ε)` for `a = 0, 1`, and `γ_s ≥ c γ̄`,

measured with `γ̄` itself: the limit theorem of Part 72 is applied twice, first with any
reference and then with the first limit as reference, and the two limits coincide since both are
pointwise limits of `γ_s`.

A smooth field `Ū` on a compact manifold has `|Ū|_γ̄ ≤ K₁` and `|∇̄_a Ū|_γ̄ ≤ K₂ |a|_γ̄`
(`field_bounds`: the tensors `γ̄(Ū, ·)` and `∇̄ γ̄(Ū, ·) = γ̄(∇̄ Ū, ·)` have continuous norms).
Hence for a Killing field `Ū` of `γ̄` (Part 73):

* `|γ_s(a, b) - γ̄(a, b)| ≤ A s^(-ε) |a|_γ̄ |b|_γ̄` (`metric_rate`, the rate (10));
* `|L_Ū γ_s (a, b)| ≤ C s^(-ε) |a|_{γ_s} |b|_{γ_s}` (`lie_rate_of_killing`, the rate (12)).

These are the rates of Proposition 3.1 of
[Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264) with `ε = 1/8`.
-/

noncomputable section
open Set Bundle Manifold Filter
open scoped Manifold ContDiff BigOperators Topology

namespace BryantVerification.MetricLimit
open DifferentialGeometry DifferentialGeometry.Tensor0SBundle DifferentialGeometry.TensorLieDeriv
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.DeTurck
open DifferentialGeometry.PDE.RicciFlow.Pullback

variable {E H N : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  [CompleteSpace E] [TopologicalSpace H] {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  [TopologicalSpace N] [ChartedSpace H N] [IsManifold I ∞ N] [T2Space N] [SigmaCompactSpace N]
  [IsManifold I 1 N] [IsManifold I 2 N]

omit [I.Boundaryless] [IsManifold I 1 N] [IsManifold I 2 N] [SigmaCompactSpace N] in
/-- A family converging at a rate converges pointwise. -/
theorem inner_tendsto_of_rate (γ : ℝ → SmoothRiemannianMetric I N)
    (gL gR : SmoothRiemannianMetric I N) {s₀ ε B : ℝ} (hε : 0 < ε)
    (hB : ∀ s, s₀ ≤ s → ∀ x : N, metricDerivNorm 0 (γ s) gL gR x ≤ B * s ^ (-ε))
    (x : N) (v w : TangentSpace I x) :
    Tendsto (fun s => (γ s).inner x v w) atTop (𝓝 (gL.inner x v w)) := by
  have hdecay : Tendsto (fun s : ℝ => B * s ^ (-ε) *
      (Real.sqrt (gR.inner x v v) * Real.sqrt (gR.inner x w w))) atTop (𝓝 0) := by
    have h := ((tendsto_rpow_neg_atTop hε).const_mul B).mul_const
      (Real.sqrt (gR.inner x v v) * Real.sqrt (gR.inner x w w))
    simpa using h
  rw [tendsto_iff_norm_sub_tendsto_zero]
  refine squeeze_zero' (Eventually.of_forall fun s => norm_nonneg _) ?_ hdecay
  filter_upwards [eventually_ge_atTop s₀] with s hs
  rw [Real.norm_eq_abs]
  exact (inner_sub_le (γ s) gL gR x v w).trans
    (mul_le_mul_of_nonneg_right (hB s hs x) (by positivity))

/-- **Rates with respect to the limit metric itself.** -/
theorem exists_limit_metric_self_rates [CompactSpace N] (hne : Nonempty N)
    (gRef₀ : SmoothRiemannianMetric I N) (γ : ℝ → SmoothRiemannianMetric I N) {s₀ ε : ℝ}
    (hε : 0 < ε)
    (hbdd : ∀ gRef : SmoothRiemannianMetric I N, ∀ q : ℕ, ∃ C : ℝ, ∀ s, s₀ ≤ s → ∀ x : N,
      metricCovDerivNorm q (γ s) gRef x ≤ C)
    (hlow : ∀ gRef : SmoothRiemannianMetric I N, ∃ c : ℝ, 0 < c ∧ ∀ s, s₀ ≤ s →
      ∀ (x : N) (v : TangentSpace I x), c * gRef.inner x v v ≤ (γ s).inner x v v)
    (htail : ∀ gRef : SmoothRiemannianMetric I N, ∃ A : ℝ, ∀ a : ℕ, a ≤ 1 → ∀ s t, s₀ ≤ s →
      s ≤ t → ∀ x : N, metricDerivNorm a (γ s) (γ t) gRef x ≤ A * s ^ (-ε)) :
    ∃ (γbar : SmoothRiemannianMetric I N) (A c : ℝ), 0 < c ∧
      (∀ a : ℕ, a ≤ 1 → ∀ s, s₀ ≤ s → ∀ x : N,
        metricDerivNorm a (γ s) γbar γbar x ≤ A * s ^ (-ε)) ∧
      (∀ s, s₀ ≤ s → ∀ (x : N) (v : TangentSpace I x),
        c * γbar.inner x v v ≤ (γ s).inner x v v) ∧
      ∃ φ : ℕ → ℕ, StrictMono φ ∧
        MetricCInfConvergenceOnCompacts (fun k => γ (s₀ + φ k)) γbar gRef₀ := by
  classical
  have hρ : ∀ gRef : SmoothRiemannianMetric I N, ∃ (ρ : ℕ → ℝ → ℝ) (A : ℝ),
      (∀ a, a ≤ 1 → ∀ s, ρ a s = A * s ^ (-ε)) ∧
      ∀ a s t, s₀ ≤ s → s ≤ t → ∀ x : N, metricDerivNorm a (γ s) (γ t) gRef x ≤ ρ a s := by
    intro gRef
    obtain ⟨A, hA⟩ := htail gRef
    choose C hC using hbdd gRef
    refine ⟨fun a s => if a ≤ 1 then A * s ^ (-ε) else C a + C a, A,
      fun a ha s => if_pos ha, ?_⟩
    intro a s t hs hst x
    by_cases ha : a ≤ 1
    · simp only [if_pos ha]
      exact hA a ha s t hs hst x
    · simp only [if_neg ha]
      exact (derivNorm_le_cov_add a _ _ gRef x).trans
        (add_le_add (hC a s hs x) (hC a t (hs.trans hst) x))
  obtain ⟨ρ₀, A₀, hA₀, ht₀⟩ := hρ gRef₀
  obtain ⟨γ₀, hγ₀, φ, hφ, hconv⟩ :=
    exists_limit_metric_of_tail_bounds hne gRef₀ γ s₀ (hbdd gRef₀) (hlow gRef₀) ρ₀ ht₀
  obtain ⟨ρ₁, A₁, hA₁, ht₁⟩ := hρ γ₀
  obtain ⟨γ₁, hγ₁, -⟩ :=
    exists_limit_metric_of_tail_bounds hne γ₀ γ s₀ (hbdd γ₀) (hlow γ₀) ρ₁ ht₁
  have heq : γ₁ = γ₀ := SmoothRiemannianMetric.ext_inner fun x v w =>
    tendsto_nhds_unique
      (inner_tendsto_of_rate γ γ₁ γ₀ hε
        (fun s hs y => (hγ₁ 0 s hs y).trans_eq (hA₁ 0 (Nat.zero_le _) s)) x v w)
      (inner_tendsto_of_rate γ γ₀ gRef₀ hε
        (fun s hs y => (hγ₀ 0 s hs y).trans_eq (hA₀ 0 (Nat.zero_le _) s)) x v w)
  obtain ⟨c, hc, hlowc⟩ := hlow γ₀
  refine ⟨γ₀, A₁, c, hc, fun a ha s hs x => ?_, hlowc, φ, hφ, hconv⟩
  have h := hγ₁ a s hs x
  rw [heq, hA₁ a ha s] at h
  exact h

/-- The one-form `γ̄(Ū, ·)` of a smooth field. -/
def flatField (γbar : SmoothRiemannianMetric I N)
    (U : Cₛ^∞⟮I; E, (TangentSpace I : N → Type _)⟯) :
    Tensor0SField (I := I) (M := N) (n := ∞) 1 :=
  Killing.tensorInsertField (metricTensorField γbar) U

omit [CompleteSpace E] [I.Boundaryless] [SigmaCompactSpace N] [T2Space N] [IsManifold I 2 N] in
theorem flatField_apply (γbar : SmoothRiemannianMetric I N)
    (U : Cₛ^∞⟮I; E, (TangentSpace I : N → Type _)⟯) (x : N) (v : Fin 1 → TangentSpace I x) :
    flatField γbar U x v = γbar.inner x (U x) (v 0) := by
  unfold flatField
  rw [Killing.tensorInsertField_apply, metricTensorField_apply]
  rfl

omit [CompleteSpace E] [SigmaCompactSpace N] in
/-- `∇̄ γ̄(Ū, ·) = γ̄(∇̄ Ū, ·)`. -/
theorem nabla_flatField [NeZero (Module.finrank ℝ E)] (γbar : SmoothRiemannianMetric I N)
    (U : Cₛ^∞⟮I; E, (TangentSpace I : N → Type _)⟯) (x : N) (a b : TangentSpace I x) :
    metricNabla0S γbar (flatField γbar U) x ![a, b] =
      γbar.inner x ((LeviCivita γbar).toFun (U : Π x : N, TangentSpace I x) x a) b := by
  obtain ⟨A, hA⟩ := ContMDiffSection.exists_eq_at (I := I) (F := E) (V := TangentSpace I)
    (n := (⊤ : ℕ∞)) x a
  obtain ⟨B, hB⟩ := ContMDiffSection.exists_eq_at (I := I) (F := E) (V := TangentSpace I)
    (n := (⊤ : ℕ∞)) x b
  have hUd : MDiffAt (T% (U : Π x : N, TangentSpace I x)) x :=
    (U.contMDiff x).mdifferentiableAt (by simp)
  have hBd : MDiffAt (T% (B : Π x : N, TangentSpace I x)) x :=
    (B.contMDiff x).mdifferentiableAt (by simp)
  have hmc := metricCovDeriv_self_eq_zero γbar (X := (A : Π x : N, TangentSpace I x)) hUd hBd
  unfold DifferentialGeometry.Geometry.Connection.metricCovDeriv at hmc
  have h1 := totalNabla0SFun_apply_section 1 (metricCov γbar) A (flatField γbar U) x ![b]
  have h2 := nabla0SFun_eval_smooth_slots (metricCov γbar) A ![B] (flatField γbar U) x
  have hsl : (![b] : Fin 1 → TangentSpace I x) = fun i => (![B] i) x := by
    funext i
    fin_cases i
    exact hB.symm
  have hfun : (fun p : N => flatField γbar U p (fun i => (![B] i) p)) =
      fun p => γbar.inner p (U p) (B p) := by
    funext p
    rw [flatField_apply]
    rfl
  rw [metricNabla0S_apply]
  change totalNabla0SFun 1 (metricCov γbar) (flatField γbar U) x (Fin.cons a ![b]) = _
  rw [← hA, h1, hsl, h2, hfun, Fin.sum_univ_one, flatField_apply]
  simp only [Function.update_self]
  rw [← hB]
  change _ - γbar.inner x (U x) ((LeviCivita γbar).toFun (fun p => B p) x (A x)) = _
  have hmc' : mvfderiv (I := I) (fun p : N => γbar.inner p (U p) (B p)) x (A x) -
      γbar.inner x ((LeviCivita γbar).toFun (U : Π x : N, TangentSpace I x) x (A x)) (B x) -
      γbar.inner x (U x) ((LeviCivita γbar).toFun (fun p => B p) x (A x)) = 0 := hmc
  linarith

omit [SigmaCompactSpace N] [CompleteSpace E] in
/-- **Uniform bounds of a smooth field on a compact manifold**: `|Ū| ≤ K₁` and
`|∇̄_a Ū| ≤ K₂ |a|`. -/
theorem field_bounds [NeZero (Module.finrank ℝ E)] [CompactSpace N]
    (γbar : SmoothRiemannianMetric I N) (U : Cₛ^∞⟮I; E, (TangentSpace I : N → Type _)⟯) :
    ∃ K₁ K₂ : ℝ, 0 ≤ K₁ ∧ 0 ≤ K₂ ∧
      (∀ x : N, Real.sqrt (γbar.inner x (U x) (U x)) ≤ K₁) ∧
      ∀ (x : N) (a : TangentSpace I x),
        Real.sqrt (γbar.inner x ((LeviCivita γbar).toFun (U : Π x : N, TangentSpace I x) x a)
          ((LeviCivita γbar).toFun (U : Π x : N, TangentSpace I x) x a)) ≤
          K₂ * Real.sqrt (γbar.inner x a a) := by
  obtain ⟨C₁, hC₁⟩ := isCompact_univ.exists_bound_of_continuousOn
    (normSq0S_cont γbar (flatField γbar U)).continuousOn
  obtain ⟨C₂, hC₂⟩ := isCompact_univ.exists_bound_of_continuousOn
    (normSq0S_cont γbar (metricNabla0S γbar (flatField γbar U))).continuousOn
  refine ⟨Real.sqrt C₁, Real.sqrt C₂, Real.sqrt_nonneg _, Real.sqrt_nonneg _, fun x => ?_,
    fun x a => ?_⟩
  · have hn : Real.sqrt (normSq0S γbar x 1 (flatField γbar U x)) ≤ Real.sqrt C₁ := by
      apply Real.sqrt_le_sqrt
      have := hC₁ x (mem_univ x)
      rw [Real.norm_eq_abs] at this
      exact (le_abs_self _).trans this
    have hb := abs_apply_le_norm0S γbar x 1 (flatField γbar U x) ![U x]
    rw [flatField_apply, Fin.prod_univ_one] at hb
    simp only [Matrix.cons_val_zero] at hb
    set t := Real.sqrt (γbar.inner x (U x) (U x)) with ht
    have ht0 : 0 ≤ t := Real.sqrt_nonneg _
    have htt : t * t = γbar.inner x (U x) (U x) :=
      Real.mul_self_sqrt (metric_inner_self_nonneg γbar x (U x))
    have hle : t * t ≤ Real.sqrt (normSq0S γbar x 1 (flatField γbar U x)) * t := by
      rw [htt]
      exact (le_abs_self _).trans hb
    have hn0 := Real.sqrt_nonneg (normSq0S γbar x 1 (flatField γbar U x))
    nlinarith
  · set w := (LeviCivita γbar).toFun (U : Π x : N, TangentSpace I x) x a with hw
    have hn : Real.sqrt (normSq0S γbar x 2 (metricNabla0S γbar (flatField γbar U) x)) ≤
        Real.sqrt C₂ := by
      apply Real.sqrt_le_sqrt
      have := hC₂ x (mem_univ x)
      rw [Real.norm_eq_abs] at this
      exact (le_abs_self _).trans this
    have hb := abs_apply_le_norm0S γbar x 2 (metricNabla0S γbar (flatField γbar U) x) ![a, w]
    rw [nabla_flatField, Fin.prod_univ_two] at hb
    simp only [Matrix.cons_val_zero, Matrix.cons_val_one] at hb
    set t := Real.sqrt (γbar.inner x w w) with ht
    set r := Real.sqrt (γbar.inner x a a) with hr
    have ht0 : 0 ≤ t := Real.sqrt_nonneg _
    have hr0 : 0 ≤ r := Real.sqrt_nonneg _
    have htt : t * t = γbar.inner x w w := Real.mul_self_sqrt (metric_inner_self_nonneg γbar x w)
    set nB := Real.sqrt (normSq0S γbar x 2 (metricNabla0S γbar (flatField γbar U) x)) with hnB
    have hn0 : 0 ≤ nB := Real.sqrt_nonneg _
    have hle : t * t ≤ nB * (r * t) := by
      rw [htt]
      exact (le_abs_self _).trans hb
    have hle' : t * t ≤ Real.sqrt C₂ * r * t := by
      have := mul_le_mul_of_nonneg_right hn (mul_nonneg hr0 ht0)
      nlinarith
    rcases eq_or_lt_of_le ht0 with h0 | hpos
    · rw [← h0]
      positivity
    · nlinarith
omit [I.Boundaryless] [IsManifold I 1 N] [IsManifold I 2 N] [SigmaCompactSpace N] in
/-- **The rate (10)**: `|γ_s(a, b) - γ̄(a, b)| ≤ A s^(-ε) |a|_γ̄ |b|_γ̄`. -/
theorem metric_rate (γ : ℝ → SmoothRiemannianMetric I N) (γbar : SmoothRiemannianMetric I N)
    {s₀ ε A : ℝ}
    (hrate : ∀ s, s₀ ≤ s → ∀ x : N, metricDerivNorm 0 (γ s) γbar γbar x ≤ A * s ^ (-ε))
    {s : ℝ} (hs : s₀ ≤ s) (x : N) (a b : TangentSpace I x) :
    |(γ s).inner x a b - γbar.inner x a b| ≤
      A * s ^ (-ε) * (Real.sqrt (γbar.inner x a a) * Real.sqrt (γbar.inner x b b)) :=
  (inner_sub_le (γ s) γbar γbar x a b).trans
    (mul_le_mul_of_nonneg_right (hrate s hs x) (by positivity))

omit [SigmaCompactSpace N] in
/-- **The rate (12)**: for a Killing field `Ū` of the limit metric,
`|L_Ū γ_s (a, b)| ≤ C s^(-ε) |a|_{γ_s} |b|_{γ_s}`. -/
theorem lie_rate_of_killing [NeZero (Module.finrank ℝ E)] [CompactSpace N]
    (γ : ℝ → SmoothRiemannianMetric I N) (γbar : SmoothRiemannianMetric I N) {s₀ ε A c : ℝ}
    (hc : 0 < c)
    (hrate : ∀ a : ℕ, a ≤ 1 → ∀ s, s₀ ≤ s → ∀ x : N,
      metricDerivNorm a (γ s) γbar γbar x ≤ A * s ^ (-ε))
    (hlow : ∀ s, s₀ ≤ s → ∀ (x : N) (v : TangentSpace I x),
      c * γbar.inner x v v ≤ (γ s).inner x v v)
    (U : Cₛ^∞⟮I; E, (TangentSpace I : N → Type _)⟯)
    (hkill : ∀ (x : N) (v w : TangentSpace I x), lieDerivMetric γbar U x v w = 0) :
    ∃ C : ℝ, ∀ s, s₀ ≤ s → ∀ (x : N) (a b : TangentSpace I x),
      |lieDerivMetric (γ s) U x a b| ≤
        C * s ^ (-ε) * (Real.sqrt ((γ s).inner x a a) * Real.sqrt ((γ s).inner x b b)) := by
  obtain ⟨K₁, K₂, hK₁, hK₂, hU, hdU⟩ := field_bounds γbar U
  refine ⟨A * (K₁ + 2 * K₂) / c, fun s hs x a b => ?_⟩
  have h0 := hrate 0 (Nat.zero_le _) s hs x
  have h1 := hrate 1 le_rfl s hs x
  have hL := lie_le_of_killing (γ s) γbar γbar U hkill h0 h1 (hU x) (hdU x) a b
  have hε0 : 0 ≤ A * s ^ (-ε) := le_trans (Real.sqrt_nonneg _) h0
  -- the norms of `γ̄` and of `γ_s`
  have hsq : ∀ v : TangentSpace I x,
      Real.sqrt c * Real.sqrt (γbar.inner x v v) ≤ Real.sqrt ((γ s).inner x v v) := by
    intro v
    rw [← Real.sqrt_mul hc.le]
    exact Real.sqrt_le_sqrt (hlow s hs x v)
  have ha := hsq a
  have hb := hsq b
  have hsc : Real.sqrt c * Real.sqrt c = c := Real.mul_self_sqrt hc.le
  have hp0 := mul_nonneg (Real.sqrt_nonneg (γbar.inner x a a)) (Real.sqrt_nonneg (γbar.inner x b b))
  have hP : c * (Real.sqrt (γbar.inner x a a) * Real.sqrt (γbar.inner x b b)) ≤
      Real.sqrt ((γ s).inner x a a) * Real.sqrt ((γ s).inner x b b) := by
    rw [← hsc]
    calc Real.sqrt c * Real.sqrt c * (Real.sqrt (γbar.inner x a a) * Real.sqrt (γbar.inner x b b))
        = (Real.sqrt c * Real.sqrt (γbar.inner x a a)) *
            (Real.sqrt c * Real.sqrt (γbar.inner x b b)) := by ring
      _ ≤ _ := mul_le_mul ha hb (by positivity) (Real.sqrt_nonneg _)
  have hk : 0 ≤ A * s ^ (-ε) * (K₁ + 2 * K₂) := mul_nonneg hε0 (by positivity)
  calc |lieDerivMetric (γ s) U x a b|
      ≤ (A * s ^ (-ε) * K₁ + 2 * (A * s ^ (-ε)) * K₂) *
          (Real.sqrt (γbar.inner x a a) * Real.sqrt (γbar.inner x b b)) := hL
    _ = A * s ^ (-ε) * (K₁ + 2 * K₂) / c *
          (c * (Real.sqrt (γbar.inner x a a) * Real.sqrt (γbar.inner x b b))) := by
        field_simp
    _ ≤ A * s ^ (-ε) * (K₁ + 2 * K₂) / c *
          (Real.sqrt ((γ s).inner x a a) * Real.sqrt ((γ s).inner x b b)) :=
        mul_le_mul_of_nonneg_left hP (div_nonneg hk hc.le)
    _ = A * (K₁ + 2 * K₂) / c * s ^ (-ε) *
          (Real.sqrt ((γ s).inner x a a) * Real.sqrt ((γ s).inner x b b)) := by ring
end BryantVerification.MetricLimit
