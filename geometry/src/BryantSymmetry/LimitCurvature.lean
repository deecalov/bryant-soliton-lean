import BryantSymmetry.LimitMetricRates
import DifferentialGeometry.Geometry.Curvature.SectionalPerturbation
import DifferentialGeometry.Geometry.Curvature.Bounds.RiemannTensorOperator

/-!
# The curvature of a `C²` limit of metrics

If metrics `g_n` converge to `γ̄` at a point `y` in `C²` (with `γ̄` itself as reference metric)
and their normalised sectional curvatures tend to one,
`Rm_{g_n}(X, Y, Y, X) - (g_n(X, X) g_n(Y, Y) - g_n(X, Y)²) → 0`, then
`Rm_γ̄(X, Y, Y, X) = γ̄(X, X) γ̄(Y, Y) - γ̄(X, Y)²` (`sectional_of_limit`): the curvature of `γ̄` is
one in the form required by the Killing frame of Part 63.  The perturbation of the curvature by
the `C²` distance is the library's (`riemann_difference_bound_of_small_metric_derivatives`,
`abs_metricRm04StandardAt_sub_le_of_riemannOp_sub_le`, `sqrt_inner_riemannOp_le`).

This identifies the limit metric of Proposition 3.1 of
[Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264) as a metric of curvature one once the
rescaled level metrics have curvature tending to one.
-/

noncomputable section
open Set Bundle Manifold Filter
open scoped Manifold ContDiff BigOperators Topology

namespace BryantVerification.MetricLimit
open DifferentialGeometry DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.CheegerGromovCompactness

variable {E H N : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  [CompleteSpace E] [TopologicalSpace H] {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  [TopologicalSpace N] [ChartedSpace H N] [IsManifold I ∞ N] [T2Space N]

/-- **The sectional curvature of a `C²` limit.** -/
theorem sectional_of_limit (g : ℕ → SmoothRiemannianMetric I N)
    (γbar : SmoothRiemannianMetric I N) (y : N)
    (hconv : ∀ k : ℕ, k ≤ 2 →
      Tendsto (fun n => metricDerivNorm k (g n) γbar γbar y) atTop (𝓝 0))
    (X Y : TangentSpace I y)
    (hcurv : Tendsto (fun n => metricRm04StandardAt (g n) y X Y Y X -
      ((g n).inner y X X * (g n).inner y Y Y - (g n).inner y X Y * (g n).inner y X Y))
      atTop (𝓝 0)) :
    metricRm04StandardAt γbar y X Y Y X =
      1 * (γbar.inner y X X * γbar.inner y Y Y - γbar.inner y X Y * γbar.inner y X Y) := by
  -- the inner products converge
  have hin : ∀ u v : TangentSpace I y,
      Tendsto (fun n => (g n).inner y u v) atTop (𝓝 (γbar.inner y u v)) := by
    intro u v
    rw [tendsto_iff_norm_sub_tendsto_zero]
    have hd := ((hconv 0 (Nat.zero_le _)).mul_const
      (Real.sqrt (γbar.inner y u u) * Real.sqrt (γbar.inner y v v)))
    rw [zero_mul] at hd
    refine squeeze_zero (fun n => norm_nonneg _) (fun n => ?_) hd
    rw [Real.norm_eq_abs]
    exact inner_sub_le (g n) γbar γbar y u v
  have hQ : Tendsto (fun n => (g n).inner y X X * (g n).inner y Y Y -
      (g n).inner y X Y * (g n).inner y X Y) atTop
      (𝓝 (γbar.inner y X X * γbar.inner y Y Y - γbar.inner y X Y * γbar.inner y X Y)) :=
    ((hin X X).mul (hin Y Y)).sub ((hin X Y).mul (hin X Y))
  -- the curvatures converge
  set ε : ℕ → ℝ := fun n => max (metricDerivNorm 0 (g n) γbar γbar y)
    (max (metricDerivNorm 1 (g n) γbar γbar y) (metricDerivNorm 2 (g n) γbar γbar y)) with hεdef
  have hε : Tendsto ε atTop (𝓝 0) := by
    have h0 := hconv 0 (Nat.zero_le _)
    have h1 := hconv 1 (by norm_num)
    have h2 := hconv 2 le_rfl
    have := h0.max (h1.max h2)
    simpa [max_self] using this
  set K := Real.sqrt (normSq0S γbar y 4 (metricRm04At γbar y)) with hK
  have hK0 : 0 ≤ K := Real.sqrt_nonneg _
  have hbound : ∀ᶠ n in atTop, |metricRm04StandardAt (g n) y X Y Y X -
      metricRm04StandardAt γbar y X Y Y X| ≤
      ((1 + ε n) * (240 * ε n) + ε n * K) * γbar.inner y X X * γbar.inner y Y Y := by
    filter_upwards [hε.eventually (ge_mem_nhds (by norm_num : (0 : ℝ) < 1 / 2))] with n hn
    have hsmall : ∀ k : ℕ, k ≤ 2 → metricDerivNorm k (g n) γbar γbar y ≤ ε n := by
      intro k hk
      interval_cases k
      · exact le_max_left _ _
      · exact (le_max_left _ _).trans (le_max_right _ _)
      · exact (le_max_right _ _).trans (le_max_right _ _)
    have hε0 : 0 ≤ ε n := (Real.sqrt_nonneg _).trans (hsmall 0 (Nat.zero_le _))
    have hmetric : ∀ u v : TangentSpace I y,
        |(g n).inner y u v - γbar.inner y u v| ≤
          ε n * Real.sqrt (γbar.inner y u u) * Real.sqrt (γbar.inner y v v) := by
      intro u v
      have := (inner_sub_le (g n) γbar γbar y u v).trans
        (mul_le_mul_of_nonneg_right (hsmall 0 (Nat.zero_le _)) (by positivity))
      calc _ ≤ _ := this
        _ = _ := by ring
    exact abs_metricRm04StandardAt_sub_le_of_riemannOp_sub_le (g n) γbar y hε0 hmetric
      (riemann_difference_bound_of_small_metric_derivatives (g n) γbar y (ε n) hn hsmall)
      (fun u v w => sqrt_inner_riemannOp_le γbar y u v w) X Y
  have hR : Tendsto (fun n => metricRm04StandardAt (g n) y X Y Y X) atTop
      (𝓝 (metricRm04StandardAt γbar y X Y Y X)) := by
    rw [tendsto_iff_norm_sub_tendsto_zero]
    have hdec : Tendsto (fun n => ((1 + ε n) * (240 * ε n) + ε n * K) * γbar.inner y X X *
        γbar.inner y Y Y) atTop (𝓝 0) := by
      have : Tendsto (fun n => ((1 + ε n) * (240 * ε n) + ε n * K)) atTop (𝓝 0) := by
        have := (((tendsto_const_nhds (x := (1 : ℝ))).add hε).mul (hε.const_mul 240)).add
          (hε.mul_const K)
        simpa using this
      simpa using (this.mul_const (γbar.inner y X X)).mul_const (γbar.inner y Y Y)
    refine squeeze_zero' (Eventually.of_forall fun n => norm_nonneg _) ?_ hdec
    filter_upwards [hbound] with n hn
    rw [Real.norm_eq_abs]
    exact hn
  have hlim := hR.sub hQ
  have := tendsto_nhds_unique hlim hcurv
  linarith

variable [SigmaCompactSpace N] [IsManifold I 1 N] [IsManifold I 2 N]

/-- **`C^∞` convergence to the limit metric relative to itself** along a sequence of parameters
tending to infinity, for a family with reference-independent bounds converging to `γ̄` in `C⁰`. -/
theorem exists_seq_cinf_self [CompactSpace N] (hne : Nonempty N)
    (γ : ℝ → SmoothRiemannianMetric I N) (γbar : SmoothRiemannianMetric I N) {s₀ ε A : ℝ}
    (hε : 0 < ε)
    (hbdd : ∀ gRef : SmoothRiemannianMetric I N, ∀ q : ℕ, ∃ C : ℝ, ∀ s, s₀ ≤ s → ∀ x : N,
      metricCovDerivNorm q (γ s) gRef x ≤ C)
    (hlow : ∀ gRef : SmoothRiemannianMetric I N, ∃ c : ℝ, 0 < c ∧ ∀ s, s₀ ≤ s →
      ∀ (x : N) (v : TangentSpace I x), c * gRef.inner x v v ≤ (γ s).inner x v v)
    (htail : ∀ gRef : SmoothRiemannianMetric I N, ∃ A : ℝ, ∀ a : ℕ, a ≤ 1 → ∀ s t, s₀ ≤ s →
      s ≤ t → ∀ x : N, metricDerivNorm a (γ s) (γ t) gRef x ≤ A * s ^ (-ε))
    (hrate : ∀ s, s₀ ≤ s → ∀ x : N, metricDerivNorm 0 (γ s) γbar γbar x ≤ A * s ^ (-ε)) :
    ∃ σ : ℕ → ℝ, Tendsto σ atTop atTop ∧ ∀ (k : ℕ) (y : N),
      Tendsto (fun n => metricDerivNorm k (γ (σ n)) γbar γbar y) atTop (𝓝 0) := by
  classical
  obtain ⟨A₁, hA₁⟩ := htail γbar
  choose C hC using hbdd γbar
  let ρ : ℕ → ℝ → ℝ := fun a s => if a ≤ 1 then A₁ * s ^ (-ε) else C a + C a
  have ht : ∀ a s t, s₀ ≤ s → s ≤ t → ∀ x : N, metricDerivNorm a (γ s) (γ t) γbar x ≤ ρ a s := by
    intro a s t hs hst x
    by_cases ha : a ≤ 1
    · simp only [ρ, if_pos ha]
      exact hA₁ a ha s t hs hst x
    · simp only [ρ, if_neg ha]
      exact (derivNorm_le_cov_add a _ _ γbar x).trans
        (add_le_add (hC a s hs x) (hC a t (hs.trans hst) x))
  obtain ⟨γ₂, hγ₂, φ, hφ, hconv⟩ :=
    exists_limit_metric_of_tail_bounds hne γbar γ s₀ (hbdd γbar) (hlow γbar) ρ ht
  have heq : γ₂ = γbar := SmoothRiemannianMetric.ext_inner fun x v w =>
    tendsto_nhds_unique
      (inner_tendsto_of_rate γ γ₂ γbar (B := A₁) hε
        (fun s hs y => (hγ₂ 0 s hs y).trans_eq (if_pos (Nat.zero_le 1))) x v w)
      (inner_tendsto_of_rate γ γbar γbar hε hrate x v w)
  rw [heq] at hconv
  refine ⟨fun n => s₀ + φ n, ?_, fun k y => ?_⟩
  · exact tendsto_atTop_add_const_left _ _
      (tendsto_natCast_atTop_atTop.comp hφ.tendsto_atTop)
  · rw [Metric.tendsto_atTop]
    intro δ hδ
    obtain ⟨n₀, hn₀⟩ := hconv {y} isCompact_singleton k δ hδ
    refine ⟨n₀, fun n hn => ?_⟩
    have h1 := (derivNorm_le_sup isCompact_singleton le_rfl (γ (s₀ + φ n)) γbar γbar
      (mem_singleton y)).trans_lt (hn₀ n hn)
    rw [Real.dist_eq, sub_zero]
    exact (abs_of_nonneg (le_trans (Real.sqrt_nonneg _)
      (le_refl (metricDerivNorm k (γ (s₀ + φ n)) γbar γbar y)))).trans_lt h1

/-- **The limit metric has curvature one** when the normalised curvatures of the family tend to
one. -/
theorem limit_curvature_one [CompactSpace N] (hne : Nonempty N)
    (γ : ℝ → SmoothRiemannianMetric I N) (γbar : SmoothRiemannianMetric I N) {s₀ ε A : ℝ}
    (hε : 0 < ε)
    (hbdd : ∀ gRef : SmoothRiemannianMetric I N, ∀ q : ℕ, ∃ C : ℝ, ∀ s, s₀ ≤ s → ∀ x : N,
      metricCovDerivNorm q (γ s) gRef x ≤ C)
    (hlow : ∀ gRef : SmoothRiemannianMetric I N, ∃ c : ℝ, 0 < c ∧ ∀ s, s₀ ≤ s →
      ∀ (x : N) (v : TangentSpace I x), c * gRef.inner x v v ≤ (γ s).inner x v v)
    (htail : ∀ gRef : SmoothRiemannianMetric I N, ∃ A : ℝ, ∀ a : ℕ, a ≤ 1 → ∀ s t, s₀ ≤ s →
      s ≤ t → ∀ x : N, metricDerivNorm a (γ s) (γ t) gRef x ≤ A * s ^ (-ε))
    (hrate : ∀ s, s₀ ≤ s → ∀ x : N, metricDerivNorm 0 (γ s) γbar γbar x ≤ A * s ^ (-ε))
    (hcurv : ∀ (y : N) (X Y : TangentSpace I y),
      Tendsto (fun s => metricRm04StandardAt (γ s) y X Y Y X -
        ((γ s).inner y X X * (γ s).inner y Y Y - (γ s).inner y X Y * (γ s).inner y X Y))
        atTop (𝓝 0)) :
    ∀ (y : N) (X Y : TangentSpace I y),
      metricRm04StandardAt γbar y X Y Y X =
        1 * (γbar.inner y X X * γbar.inner y Y Y - γbar.inner y X Y * γbar.inner y X Y) := by
  obtain ⟨σ, hσ, hconv⟩ := exists_seq_cinf_self hne γ γbar hε hbdd hlow htail hrate
  intro y X Y
  exact sectional_of_limit (fun n => γ (σ n)) γbar y (fun k _ => hconv k y) X Y
    ((hcurv y X Y).comp hσ)

end BryantVerification.MetricLimit
