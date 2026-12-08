import DifferentialGeometry.Geometry.Metric.Convergence.Compactness.ComponentSubsequence
import DifferentialGeometry.Geometry.Metric.Convergence.Metric.Compactness
import DifferentialGeometry.Geometry.Metric.Convergence.CovariantDerivative.Continuity
import DifferentialGeometry.Geometry.Metric.Convergence.CovariantDerivative.Algebra
import DifferentialGeometry.Geometry.Metric.Convergence.Time.Lipschitz
import DifferentialGeometry.Geometry.Metric.TensorInner.Tensor0S.Scaling

/-!
# The smooth limit of a family of metrics with tail bounds

The limit metric `γ̄` of Proposition 3.1 of
[Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264) in an abstract form.  Let `γ_s`,
`s ≥ s₀`, be smooth Riemannian metrics on a compact manifold with

* uniform bounds of all covariant derivatives with respect to a reference metric `g_ref` and a
  uniform lower bound `c g_ref ≤ γ_s`, and
* tail bounds `|∇^a_ref (γ_s - γ_t)| ≤ ρ_a(s)` for `t ≥ s` in each order `a`.

Then there is a smooth Riemannian metric `γ̄` with `|∇^a_ref (γ_s - γ̄)| ≤ ρ_a(s)` in every order
(`exists_limit_metric_of_tail_bounds`): it is the `C^∞` limit of a subsequence (library
`metricPreconvInf`, Arzelà–Ascoli), and the tail bounds pass to the limit.

A tail bound follows from a bound `|∂_s ∇^a_ref γ_s| ≤ A s^(-1-ε)` of the derivative in the
parameter: `|∇^a_ref (γ_s - γ_t)| ≤ (A/ε) s^(-ε)` (`tail_of_deriv_rpow`; library
`timeLipschitz_of_hasDerivAt` after the change of parameter `τ = s^(-ε)`).  With the rate
`r^(-9/8)` of Proposition 3.1 this is the convergence `|γ_r - γ̄| ≤ O(r^(-1/8))` of (10).
-/

set_option autoImplicit false
noncomputable section
open Set Bundle Manifold Filter DifferentialGeometry DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.CheegerGromovCompactness
open scoped Manifold ContDiff BigOperators Topology

namespace BryantVerification.MetricLimit

variable {E H N : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  [CompleteSpace E] [TopologicalSpace H] {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  [TopologicalSpace N] [ChartedSpace H N] [IsManifold I ∞ N] [T2Space N] [SigmaCompactSpace N]
  [IsManifold I 1 N] [IsManifold I 2 N]

/-- **The smooth limit of a family of metrics with tail bounds** on a compact manifold. -/
theorem exists_limit_metric_of_tail_bounds [CompactSpace N] (hne : Nonempty N)
    (gRef : SmoothRiemannianMetric I N) (γ : ℝ → SmoothRiemannianMetric I N) (s₀ : ℝ)
    (hbdd : ∀ q : ℕ, ∃ C : ℝ, ∀ s, s₀ ≤ s → ∀ x : N, metricCovDerivNorm q (γ s) gRef x ≤ C)
    (hlow : ∃ c : ℝ, 0 < c ∧ ∀ s, s₀ ≤ s → ∀ (x : N) (v : TangentSpace I x),
      c * gRef.inner x v v ≤ (γ s).inner x v v)
    (ρ : ℕ → ℝ → ℝ)
    (htail : ∀ a : ℕ, ∀ s t, s₀ ≤ s → s ≤ t → ∀ x : N,
      metricDerivNorm a (γ s) (γ t) gRef x ≤ ρ a s) :
    ∃ γbar : SmoothRiemannianMetric I N,
      (∀ a : ℕ, ∀ s, s₀ ≤ s → ∀ x : N, metricDerivNorm a (γ s) γbar gRef x ≤ ρ a s) ∧
      ∃ φ : ℕ → ℕ, StrictMono φ ∧
        MetricCInfConvergenceOnCompacts (fun k => γ (s₀ + φ k)) γbar gRef := by
  classical
  let gSeq : ℕ → SmoothRiemannianMetric I N := fun k => γ (s₀ + k)
  have hk : ∀ k : ℕ, s₀ ≤ s₀ + k := fun k => by
    have := Nat.cast_nonneg (α := ℝ) k
    linarith
  obtain ⟨c, hc, hlow'⟩ := hlow
  obtain ⟨φ, hφ, γbar, hconv⟩ := metricPreconvInf hne gRef gSeq
    (fun q K _ => by
      obtain ⟨C, hC⟩ := hbdd q
      exact ⟨C, fun k z _ => hC _ (hk k) z⟩)
    ⟨c, hc, fun k x v => hlow' _ (hk k) x v⟩
  refine ⟨γbar, fun a s hs x => ?_, φ, hφ, hconv⟩
  have hpt : ∀ ε : ℝ, 0 < ε → ∀ᶠ k in atTop,
      metricDerivNorm a (gSeq (φ k)) γbar gRef x < ε := by
    intro ε hε
    obtain ⟨k₀, hk₀⟩ := hconv {x} isCompact_singleton a ε hε
    exact eventually_atTop.mpr ⟨k₀, fun k hk' =>
      (derivNorm_le_sup isCompact_singleton le_rfl _ _ _ (mem_singleton x)).trans_lt
        (hk₀ k hk')⟩
  have h1 : Tendsto (fun k => (φ k : ℝ)) atTop atTop :=
    tendsto_natCast_atTop_atTop.comp hφ.tendsto_atTop
  apply le_of_forall_pos_le_add
  intro ε hε
  obtain ⟨k, hk1, hk2⟩ := ((h1.eventually_ge_atTop (s - s₀)).and (hpt ε hε)).exists
  have hsk : s ≤ s₀ + (φ k : ℝ) := by linarith
  calc metricDerivNorm a (γ s) γbar gRef x
      ≤ metricDerivNorm a (γ s) (gSeq (φ k)) gRef x +
          metricDerivNorm a (gSeq (φ k)) γbar gRef x :=
        metricDerivNorm_triangle a _ _ _ _ x
    _ ≤ ρ a s + ε := add_le_add (htail a s _ hs hsk x) hk2.le

/-- The change of parameter `τ = s^(-ε)` and back. -/
theorem rpow_neg_inv_rpow {s ε : ℝ} (hs : 0 < s) (hε : 0 < ε) :
    (s ^ (-ε)) ^ (-(1 / ε)) = s := by
  rw [← Real.rpow_mul hs.le]
  have : -ε * -(1 / ε) = 1 := by field_simp
  rw [this, Real.rpow_one]

omit [I.Boundaryless] [SigmaCompactSpace N] [IsManifold I 2 N] in
/-- **A tail bound from a bound of the derivative in the parameter**:
`|∂_s ∇^a_ref γ_s| ≤ A s^(-1-ε)` gives `|∇^a_ref (γ_s - γ_t)| ≤ (A/ε) s^(-ε)` for `t ≥ s`. -/
theorem tail_of_deriv_rpow (a : ℕ) (gRef : SmoothRiemannianMetric I N)
    (γ : ℝ → SmoothRiemannianMetric I N)
    (Ev : ℝ → (x : N) → Tensor0SSpace (𝕜 := ℝ) (E := E) (H := H) (I := I) (M := N) (a + 2) x)
    {s₀ A ε : ℝ} (hs₀ : 0 < s₀) (hε : 0 < ε) (hA : 0 ≤ A)
    (hev : ∀ x : N, ∀ s, s₀ ≤ s → ∀ v : Fin (a + 2) → TangentSpace I x,
      HasDerivAt (fun r : ℝ => metricCovDeriv (I := I) (γ r) gRef a x v) (Ev s x v) s)
    (hbound : ∀ x : N, ∀ s, s₀ ≤ s →
      Real.sqrt (normSq0S (I := I) gRef x (a + 2) (Ev s x)) ≤ A * s ^ (-(1 + ε))) :
    ∀ s t, s₀ ≤ s → s ≤ t → ∀ x : N,
      metricDerivNorm a (γ s) (γ t) gRef x ≤ A / ε * s ^ (-ε) := by
  intro s t hs hst x
  have hs0 : 0 < s := lt_of_lt_of_le hs₀ hs
  have ht0 : 0 < t := lt_of_lt_of_le hs0 hst
  -- the reparametrized family `τ ↦ γ (τ ^ (-1/ε))` on `[t^(-ε), s^(-ε)]`
  set β := t ^ (-ε) with hβ
  set ψ := s ^ (-ε) with hψ
  have hβ0 : 0 < β := Real.rpow_pos_of_pos ht0 _
  have hβψ : β ≤ ψ := Real.rpow_le_rpow_of_nonpos hs0 hst (by linarith)
  let r : ℝ → ℝ := fun τ => τ ^ (-(1 / ε))
  have hr_mem : ∀ τ ∈ Icc β ψ, s₀ ≤ r τ := by
    intro τ hτ
    have hτ0 : 0 < τ := lt_of_lt_of_le hβ0 hτ.1
    have h1 : ψ ^ (-(1 / ε)) ≤ τ ^ (-(1 / ε)) :=
      Real.rpow_le_rpow_of_nonpos hτ0 hτ.2 (by
        have : 0 < 1 / ε := by positivity
        linarith)
    have h2 : ψ ^ (-(1 / ε)) = s := rpow_neg_inv_rpow hs0 hε
    rw [h2] at h1
    exact le_trans hs h1
  have hr_deriv : ∀ τ ∈ Icc β ψ, HasDerivAt r (-(1 / ε) * τ ^ (-(1 / ε) - 1)) τ := by
    intro τ hτ
    have hτ0 : 0 < τ := lt_of_lt_of_le hβ0 hτ.1
    exact Real.hasDerivAt_rpow_const (Or.inl hτ0.ne')
  have hlip := timeLipschitz_of_hasDerivAt (I := I) gRef a (fun τ => γ (r τ))
    (fun τ y => (-(1 / ε) * τ ^ (-(1 / ε) - 1)) • Ev (r τ) y) {x} β ψ (A / ε)
    (fun y hy τ hτ v => by
      rw [mem_singleton_iff] at hy
      subst hy
      have h := (hev y (r τ) (hr_mem τ hτ) v).comp τ (hr_deriv τ hτ)
      have e : Ev (r τ) y v * (-(1 / ε) * τ ^ (-(1 / ε) - 1)) =
          ((-(1 / ε) * τ ^ (-(1 / ε) - 1)) • Ev (r τ) y) v := by
        show _ = (-(1 / ε) * τ ^ (-(1 / ε) - 1)) * Ev (r τ) y v
        ring
      rw [e] at h
      exact h)
    (fun y hy τ hτ => by
      rw [mem_singleton_iff] at hy
      subst hy
      have hτ0 : 0 < τ := lt_of_lt_of_le hβ0 hτ.1
      rw [sqrt_normSq0S_smul]
      have hb := hbound y (r τ) (hr_mem τ hτ)
      have hr0 : 0 < r τ := Real.rpow_pos_of_pos hτ0 _
      have habs : |-(1 / ε) * τ ^ (-(1 / ε) - 1)| = 1 / ε * τ ^ (-(1 / ε) - 1) := by
        rw [abs_mul, abs_neg, abs_of_pos (by positivity : (0 : ℝ) < 1 / ε),
          abs_of_pos (Real.rpow_pos_of_pos hτ0 _)]
      rw [habs]
      have hpow : r τ ^ (-(1 + ε)) = τ ^ ((1 + ε) / ε) := by
        change (τ ^ (-(1 / ε))) ^ (-(1 + ε)) = _
        rw [← Real.rpow_mul hτ0.le]
        congr 1
        field_simp
      have hprod : τ ^ (-(1 / ε) - 1) * τ ^ ((1 + ε) / ε) = 1 := by
        rw [← Real.rpow_add hτ0]
        have : -(1 / ε) - 1 + (1 + ε) / ε = 0 := by field_simp; ring
        rw [this, Real.rpow_zero]
      calc 1 / ε * τ ^ (-(1 / ε) - 1) *
            Real.sqrt (normSq0S (I := I) gRef y (a + 2) (Ev (r τ) y))
          ≤ 1 / ε * τ ^ (-(1 / ε) - 1) * (A * r τ ^ (-(1 + ε))) :=
            mul_le_mul_of_nonneg_left hb (by positivity)
        _ = A / ε * (τ ^ (-(1 / ε) - 1) * τ ^ ((1 + ε) / ε)) := by rw [hpow]; ring
        _ = A / ε := by rw [hprod, mul_one])
  have h := hlip ψ ⟨hβψ, le_rfl⟩ β ⟨le_rfl, hβψ⟩ x (mem_singleton x)
  have hrψ : r ψ = s := rpow_neg_inv_rpow hs0 hε
  have hrβ : r β = t := rpow_neg_inv_rpow ht0 hε
  simp only [hrψ, hrβ] at h
  calc metricDerivNorm a (γ s) (γ t) gRef x ≤ A / ε * |ψ - β| := h
    _ ≤ A / ε * ψ := by
        apply mul_le_mul_of_nonneg_left _ (by positivity)
        rw [abs_of_nonneg (by linarith)]
        linarith
    _ = A / ε * s ^ (-ε) := rfl

end BryantVerification.MetricLimit
