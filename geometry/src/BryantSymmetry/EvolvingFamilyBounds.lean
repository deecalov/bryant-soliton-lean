import BryantSymmetry.EvolvingBootstrap
import DifferentialGeometry.Geometry.Metric.Convergence.Window.AllPoints
import DifferentialGeometry.Geometry.Metric.Convergence.CovariantDerivative.Norm.Continuity

/-!
# The bounds of a family of metrics from integrable evolving bounds

The abstract form of the analytic content of Proposition 3.1 of
[Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264).  Let `γ_s`, `s ≥ s₀ > 0`, be a family
of Riemannian metrics on a compact manifold with `∂_s γ_s = h_s`, such that for every order `l`
the covariant derivatives of `h_s` of the orders `≤ l`, taken and measured with `γ_s`, are bounded
by `A s^(-1-ε)` (`A`, `ε > 0` depending on `l`), and by `A₁ s^(-1-ε₀)` for the orders `≤ 1`.
Then (`family_bounds_of_evolving`) there is `S ≥ s₀` such that for every `s₀' ≥ S` and every
reference metric the family `γ_s`, `s ≥ s₀'`, has

* bounded covariant derivatives of every order,
* a uniform lower bound, and
* `C⁰` and `C¹` tails `O(s^(-ε₀))`:

the three hypotheses of the limit theorems of Parts 72-77.  The proof: the bootstrap of Part 79
with the fixed metric `γ_{s₁}`, the change of the reference metric
(`exists_reference_change`, by the library comparison of the covariant derivatives of two metrics
on a compact manifold), and the compactness of the interval of the parameters before `s₁`.
-/

noncomputable section
open Set Bundle Manifold Filter DifferentialGeometry DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.Geometry.Operator
open scoped Manifold ContDiff BigOperators Topology

namespace BryantVerification.MetricLimit

variable {E H N : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  [CompleteSpace E] [TopologicalSpace H] {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  [TopologicalSpace N] [ChartedSpace H N] [IsManifold I ∞ N] [T2Space N] [SigmaCompactSpace N]
  [IsManifold I 1 N] [IsManifold I 2 N]

/-- `K s^(-ε) ≤ 1/4` for all large `s`. -/
theorem exists_rpow_small (K : ℝ) {ε : ℝ} (hε : 0 < ε) (s₀ : ℝ) :
    ∃ S : ℝ, s₀ ≤ S ∧ ∀ s, S ≤ s → K * s ^ (-ε) ≤ 1 / 4 := by
  have h := (tendsto_rpow_neg_atTop hε).const_mul K
  rw [mul_zero] at h
  have hev := h.eventually (Iic_mem_nhds (by norm_num : (0 : ℝ) < 1 / 4))
  obtain ⟨a, ha⟩ := Filter.eventually_atTop.mp hev
  exact ⟨max a s₀, le_max_right _ _, fun s hs => ha s (le_trans (le_max_left _ _) hs)⟩

/-- A sum of `p + 1` terms bounded by `c`. -/
theorem sum_range_le_mul (p : ℕ) (f : ℕ → ℝ) (c : ℝ) (hf : ∀ j, j ≤ p → f j ≤ c) :
    ∑ j ∈ Finset.range (p + 1), f j ≤ (p + 1) * c := by
  calc ∑ j ∈ Finset.range (p + 1), f j ≤ ∑ _j ∈ Finset.range (p + 1), c :=
        Finset.sum_le_sum fun j hj => hf j (by have := Finset.mem_range.mp hj; omega)
    _ = (p + 1) * c := by
        rw [Finset.sum_const, Finset.card_range, nsmul_eq_mul]
        push_cast
        ring

omit [I.Boundaryless] [SigmaCompactSpace N] [IsManifold I 1 N] [IsManifold I 2 N] in
/-- One metric is bounded by a multiple of another on a compact manifold. -/
theorem exists_metric_le_of_compact [CompactSpace N] [NeZero (Module.finrank ℝ E)] (a b : SmoothRiemannianMetric I N) :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ (x : N) (v : TangentSpace I x),
      b.inner x v v ≤ (1 + C) * a.inner x v v := by
  obtain ⟨Ca, hCa⟩ := metricCovDerivNorm_le_of_isCompact (I := I) 0 a a (isCompact_univ (X := N))
  obtain ⟨Cb, hCb⟩ := metricCovDerivNorm_le_of_isCompact (I := I) 0 b a (isCompact_univ (X := N))
  refine ⟨max (Ca + Cb) 0, le_max_right _ _, fun x v => ?_⟩
  have h1 := inner_sub_le a b a x v v
  have hq0 := metric_diag_nonneg a x v
  rw [Real.mul_self_sqrt hq0] at h1
  have h2 := derivNorm_le_cov_add (I := I) 0 a b a x
  have h3 : metricDerivNorm 0 a b a x ≤ max (Ca + Cb) 0 :=
    (h2.trans (add_le_add (hCa x (mem_univ x)) (hCb x (mem_univ x)))).trans (le_max_left _ _)
  have h4 := (abs_le.mp (h1.trans (mul_le_mul_of_nonneg_right h3 hq0))).1
  linarith

omit [I.Boundaryless] [SigmaCompactSpace N] [IsManifold I 1 N] [IsManifold I 2 N] in
/-- Two metrics on a compact manifold are uniformly equivalent. -/
theorem exists_metric_equiv_of_compact [CompactSpace N] [NeZero (Module.finrank ℝ E)] (a b : SmoothRiemannianMetric I N) :
    ∃ C : ℝ, 1 ≤ C ∧ ∀ (x : N) (v : TangentSpace I x),
      C⁻¹ * a.inner x v v ≤ b.inner x v v ∧ b.inner x v v ≤ C * a.inner x v v := by
  obtain ⟨C₁, hC₁, h1⟩ := exists_metric_le_of_compact a b
  obtain ⟨C₂, hC₂, h2⟩ := exists_metric_le_of_compact b a
  have hC : 1 ≤ max (1 + C₁) (1 + C₂) := le_trans (by linarith) (le_max_left _ _)
  have hC0 : 0 < max (1 + C₁) (1 + C₂) := lt_of_lt_of_le one_pos hC
  refine ⟨max (1 + C₁) (1 + C₂), hC, fun x v => ⟨?_, ?_⟩⟩
  · rw [inv_mul_le_iff₀ hC0]
    exact (h2 x v).trans (mul_le_mul_of_nonneg_right (le_max_right _ _) (metric_diag_nonneg b x v))
  · exact (h1 x v).trans (mul_le_mul_of_nonneg_right (le_max_left _ _) (metric_diag_nonneg a x v))

omit [I.Boundaryless] [SigmaCompactSpace N] [IsManifold I 2 N] in
/-- The distance of two metrics as the norm of the difference of their tensor fields. -/
theorem metricDerivNorm_eq_tensor02_sub (g₁ g₂ gRef : SmoothRiemannianMetric I N) (r : ℕ)
    (x : N) :
    metricDerivNorm r g₁ g₂ gRef x =
      tensor02CovDerivNormWith r (metricTensorField g₁ - metricTensorField g₂) gRef gRef x := by
  unfold metricDerivNorm metricDiffCovDerivAt tensor02CovDerivNormWith
  rw [tensor02_cov_deriv_eq_cov_deriv_of_field, covDerivOfField_sub]
  rfl

omit [I.Boundaryless] [SigmaCompactSpace N] [IsManifold I 2 N] in
/-- **The change of the reference metric** on a compact manifold: the `C^p` distance of two
metrics in the reference `g_ref` is bounded by their `C^p` distance in the reference `ref`. -/
theorem exists_reference_change [CompactSpace N] [NeZero (Module.finrank ℝ E)]
    (ref gRef : SmoothRiemannianMetric I N)
    (p : ℕ) :
    ∃ D : ℝ, 0 ≤ D ∧ ∀ (g₁ g₂ : SmoothRiemannianMetric I N) (r : ℕ), r ≤ p → ∀ x : N,
      metricDerivNorm r g₁ g₂ gRef x ≤
        D * ∑ j ∈ Finset.range (p + 1), metricDerivNorm j g₁ g₂ ref x := by
  classical
  obtain ⟨C, hC, hCeq⟩ := exists_metric_equiv_of_compact ref gRef
  choose Cb hCb using fun j : ℕ =>
    metricCovDerivNorm_le_of_isCompact (I := I) j gRef ref (isCompact_univ (X := N))
  have hB0 : 0 ≤ ∑ j ∈ Finset.range (p + 1), |Cb j| := Finset.sum_nonneg fun j _ => abs_nonneg _
  obtain ⟨D, hD, hlib⟩ := exists_uniform_tensor02_covariant_norm_reference_bound
    (I := I) (M := N) p (C := C)
    (B := Real.sqrt (C ^ (2 + p)) * ∑ j ∈ Finset.range (p + 1), |Cb j|) hC
    (mul_nonneg (Real.sqrt_nonneg _) hB0)
  refine ⟨D, hD, fun g₁ g₂ r hr x => ?_⟩
  have hb : ∀ z ∈ (univ : Set N), ∀ i : ℕ, 1 ≤ i → i ≤ p →
      Real.sqrt (normSq0S gRef z (2 + i) (iterCov ref 2 (metricTensorField gRef) i z)) ≤
        Real.sqrt (C ^ (2 + p)) * ∑ j ∈ Finset.range (p + 1), |Cb j| := by
    intro z _ i _ hip
    have hc := sqrt_normSq0S_le_of_metric_equiv ref gRef z (2 + i) hC (hCeq z)
      (iterCov ref 2 (metricTensorField gRef) i z)
    have hd : Real.sqrt (normSq0S ref z (2 + i) (iterCov ref 2 (metricTensorField gRef) i z)) ≤
        ∑ j ∈ Finset.range (p + 1), |Cb j| := by
      rw [← tensor02_norm_eq_iterCov_arity, ← metricCovDerivNorm_eq_tensor02]
      exact ((hCb i z (mem_univ z)).trans (le_abs_self _)).trans
        (Finset.single_le_sum (f := fun j => |Cb j|) (fun j _ => abs_nonneg _)
          (Finset.mem_range.mpr (by omega)))
    exact hc.trans (mul_le_mul (Real.sqrt_le_sqrt
      (pow_le_pow_right₀ hC (by omega))) hd (Real.sqrt_nonneg _) (Real.sqrt_nonneg _))
  have h := hlib univ isOpen_univ ref gRef (fun z _ v => hCeq z v) hb
    (metricTensorField g₁ - metricTensorField g₂) r hr x (mem_univ x)
  rw [metricDerivNorm_eq_tensor02_sub]
  refine h.trans (le_of_eq ?_)
  congr 1
  exact Finset.sum_congr rfl fun j _ => (metricDerivNorm_eq_tensor02_sub g₁ g₂ ref j x).symm

omit [I.Boundaryless] [SigmaCompactSpace N] [IsManifold I 2 N] in
/-- **The bounds of a family of metrics from integrable evolving bounds.** -/
theorem family_bounds_of_evolving [CompactSpace N] [NeZero (Module.finrank ℝ E)]
    (γ : ℝ → SmoothRiemannianMetric I N)
    (h : ℝ → Tensor0SField (I := I) (M := N) ∞ 2) {s₀ : ℝ} (hs₀ : 0 < s₀)
    (hderiv : ∀ (gRef : SmoothRiemannianMetric I N) (a : ℕ) (x : N) (s : ℝ), s₀ ≤ s →
      ∀ v : Fin (a + 2) → TangentSpace I x,
        HasDerivAt (fun r : ℝ => metricCovDeriv (I := I) (γ r) gRef a x v)
          ((covDerivOfField (I := I) gRef (h s) a) x v) s)
    (hcont : ∀ (g₀ gRef : SmoothRiemannianMetric I N) (a : ℕ),
      ContinuousOn (fun q : ℝ × N => metricDerivNorm a (γ q.1) g₀ gRef q.2) (Ici s₀ ×ˢ univ))
    (hevAll : ∀ l : ℕ, ∃ A ε : ℝ, 0 ≤ A ∧ 0 < ε ∧ ∀ s, s₀ ≤ s → ∀ x : N, ∀ j, j ≤ l →
      tensor02CovDerivNormWith j (h s) (γ s) (γ s) x ≤ A * s ^ (-(1 + ε)))
    {A₁ ε₀ : ℝ} (hA₁ : 0 ≤ A₁) (hε₀ : 0 < ε₀)
    (hev1 : ∀ s, s₀ ≤ s → ∀ x : N, ∀ j, j ≤ 1 →
      tensor02CovDerivNormWith j (h s) (γ s) (γ s) x ≤ A₁ * s ^ (-(1 + ε₀))) :
    ∃ S : ℝ, s₀ ≤ S ∧ ∀ s₀' : ℝ, S ≤ s₀' → ∀ gRef : SmoothRiemannianMetric I N,
      (∀ q : ℕ, ∃ C : ℝ, ∀ s, s₀' ≤ s → ∀ x : N, metricCovDerivNorm q (γ s) gRef x ≤ C) ∧
      (∃ c : ℝ, 0 < c ∧ ∀ s, s₀' ≤ s → ∀ (x : N) (v : TangentSpace I x),
        c * gRef.inner x v v ≤ (γ s).inner x v v) ∧
      (∃ A' : ℝ, ∀ a : ℕ, a ≤ 1 → ∀ s t, s₀' ≤ s → s ≤ t → ∀ x : N,
        metricDerivNorm a (γ s) (γ t) gRef x ≤ A' * s ^ (-ε₀)) := by
  classical
  obtain ⟨D₁, hD₁, hboot1⟩ := evolving_bootstrap γ h hs₀ hderiv hcont 1 hA₁ hε₀ hev1
  obtain ⟨S, hS, hSsmall⟩ := exists_rpow_small (D₁ * ((((1 : ℕ) : ℝ) + 1) * A₁) / ε₀) hε₀ s₀
  refine ⟨S, hS, fun s₀' hs₀' gRef => ?_⟩
  have hs₀s₀' : s₀ ≤ s₀' := hS.trans hs₀'
  have hs₀'0 : 0 < s₀' := lt_of_lt_of_le hs₀ hs₀s₀'
  have hb1 := hboot1 s₀' hs₀s₀' (hSsmall s₀' hs₀')
  have hK₁0 : 0 ≤ D₁ * ((((1 : ℕ) : ℝ) + 1) * A₁) / ε₀ :=
    div_nonneg (mul_nonneg hD₁ (mul_nonneg (by positivity) hA₁)) hε₀.le
  refine ⟨fun q => ?_, ?_, ?_⟩
  · -- all covariant derivatives are bounded
    obtain ⟨A, ε, hA, hε, hev⟩ := hevAll q
    obtain ⟨D, hD, hboot⟩ := evolving_bootstrap γ h hs₀ hderiv hcont q hA hε hev
    obtain ⟨s₁, hs₁, hs₁small⟩ := exists_rpow_small (D * (((q : ℝ) + 1) * A) / ε) hε s₀'
    have hb := hboot s₁ (hs₀s₀'.trans hs₁) (hs₁small s₁ le_rfl)
    obtain ⟨D', hD', hch⟩ := exists_reference_change (γ s₁) gRef q
    obtain ⟨C₀, hC₀⟩ := metricCovDerivNorm_le_of_isCompact (I := I) q (γ s₁) gRef
      (isCompact_univ (X := N))
    obtain ⟨C₂, hC₂⟩ := (isCompact_Icc.prod (isCompact_univ (X := N))).exists_bound_of_continuousOn
      ((hcont (γ s₁) gRef q).mono
        (prod_mono (fun s (hs : s ∈ Icc s₀' s₁) => hs₀s₀'.trans hs.1) le_rfl))
    refine ⟨C₀ + max (D' * (((q : ℝ) + 1) * (1 / 4))) C₂, fun s hs x => ?_⟩
    have h1 := covNorm_le_add q (γ s) (γ s₁) gRef x
    have h2 : metricDerivNorm q (γ s) (γ s₁) gRef x ≤ max (D' * (((q : ℝ) + 1) * (1 / 4))) C₂ := by
      rcases le_total s s₁ with hle | hge
      · have := hC₂ (s, x) ⟨⟨hs, hle⟩, mem_univ x⟩
        rw [Real.norm_eq_abs] at this
        exact ((le_abs_self _).trans this).trans (le_max_right _ _)
      · rw [metricDerivNorm_symm q (γ s) (γ s₁) gRef x]
        refine ((hch (γ s₁) (γ s) q le_rfl x).trans
          (mul_le_mul_of_nonneg_left ?_ hD')).trans (le_max_left _ _)
        refine sum_range_le_mul q _ _ fun j hj => ?_
        exact (hb s₁ s le_rfl hge x j hj).trans (hs₁small s₁ le_rfl)
    linarith [hC₀ x (mem_univ x)]
  · -- the lower bound
    obtain ⟨C, hC, hCeq⟩ := exists_metric_equiv_of_compact gRef (γ s₀')
    have hC0 : 0 < C := lt_of_lt_of_le one_pos hC
    refine ⟨3 / 4 * C⁻¹, by positivity, fun s hs x v => ?_⟩
    have h0 := (hb1 s₀' s le_rfl hs x 0 (by norm_num)).trans (hSsmall s₀' hs₀')
    have h1 := inner_sub_le (γ s₀') (γ s) (γ s₀') x v v
    have hq0 := metric_diag_nonneg (γ s₀') x v
    rw [Real.mul_self_sqrt hq0] at h1
    have h2 := (abs_le.mp (h1.trans (mul_le_mul_of_nonneg_right h0 hq0))).2
    have h3 := (hCeq x v).1
    calc 3 / 4 * C⁻¹ * gRef.inner x v v = 3 / 4 * (C⁻¹ * gRef.inner x v v) := by ring
      _ ≤ 3 / 4 * (γ s₀').inner x v v := mul_le_mul_of_nonneg_left h3 (by norm_num)
      _ ≤ (γ s).inner x v v := by linarith
  · -- the tails of the orders zero and one
    obtain ⟨D', hD', hch⟩ := exists_reference_change (γ s₀') gRef 1
    refine ⟨D' * ((((1 : ℕ) : ℝ) + 1) * (D₁ * ((((1 : ℕ) : ℝ) + 1) * A₁) / ε₀)),
      fun a ha s t hs hst x => ?_⟩
    have h1 := hch (γ s) (γ t) a ha x
    have h2 := sum_range_le_mul 1 (fun j => metricDerivNorm j (γ s) (γ t) (γ s₀') x)
      (D₁ * ((((1 : ℕ) : ℝ) + 1) * A₁) / ε₀ * s ^ (-ε₀)) fun j hj => hb1 s t hs hst x j hj
    calc metricDerivNorm a (γ s) (γ t) gRef x
        ≤ D' * ∑ j ∈ Finset.range (1 + 1), metricDerivNorm j (γ s) (γ t) (γ s₀') x := h1
      _ ≤ D' * ((((1 : ℕ) : ℝ) + 1) * (D₁ * ((((1 : ℕ) : ℝ) + 1) * A₁) / ε₀ * s ^ (-ε₀))) :=
          mul_le_mul_of_nonneg_left h2 hD'
      _ = D' * ((((1 : ℕ) : ℝ) + 1) * (D₁ * ((((1 : ℕ) : ℝ) + 1) * A₁) / ε₀)) * s ^ (-ε₀) := by
          ring

end BryantVerification.MetricLimit
