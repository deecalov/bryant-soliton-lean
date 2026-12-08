import BryantSymmetry.MetricFamilyLimit
import DifferentialGeometry.Geometry.Metric.Convergence.CovariantDerivative.Norm.TensorReference
import DifferentialGeometry.Geometry.Compactness.CheegerGromov.ApproximateIsometry.MetricApproximation.Identity
import DifferentialGeometry.Geometry.Operator.Laplacian.Rough

/-!
# Reference bounds of a tensor from its bounds in a nearby metric

Let `g` and `g_ref` be Riemannian metrics with `g_ref / 2 ≤ g ≤ 2 g_ref` and
`|∇_ref^j g|_ref ≤ 1` for `1 ≤ j ≤ p`.  Then for every symmetric-or-not `(0, 2)` tensor field `A`
and `r ≤ p`

`|∇_ref^r A|_ref ≤ D Σ_{j ≤ p} |∇_g^j A|_g`

with a constant `D` depending only on `p` and the dimension
(`exists_reference_bound_of_evolving`).  This is the step of Hamilton's conversion of bounds in an
evolving metric into bounds in a fixed metric: the library comparison
`exists_uniform_tensor02_covariant_norm_reference_bound` is applied twice, first to the reference
metric itself (whose own covariant derivatives vanish) to bound `∇_g^j g_ref`, then to `A` with
the roles of the two metrics exchanged.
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

omit [I.Boundaryless] [SigmaCompactSpace N] [IsManifold I 2 N] in
/-- The norm of the `j`-th covariant derivative of a `(0, 2)` field, with the arity `2 + j`. -/
theorem tensor02_norm_eq_iterCov_arity (A : Tensor0SField (I := I) (M := N) ∞ 2)
    (g : SmoothRiemannianMetric I N) (j : ℕ) (x : N) :
    tensor02CovDerivNormWith j A g g x =
      Real.sqrt (normSq0S g x (2 + j) (iterCov g 2 A j x)) := by
  classical
  obtain ⟨b, hb⟩ := exists_orthonormal_basis g x
  exact tensor02CovDerivNormWith_eq_iterCov A g j b
    (metricInverseInBasis_identity_of_orthonormal g b hb)

omit [I.Boundaryless] [SigmaCompactSpace N] [IsManifold I 1 N] [IsManifold I 2 N] in
/-- The norm of the covariant derivatives of a metric is the norm of the covariant derivatives of
its tensor field. -/
theorem metricCovDerivNorm_eq_tensor02 (g gRef : SmoothRiemannianMetric I N) (j : ℕ) (x : N) :
    metricCovDerivNorm j g gRef x =
      tensor02CovDerivNormWith j (metricTensorField g) gRef gRef x := by
  unfold metricCovDerivNorm tensor02CovDerivNormWith
  rw [tensor02_cov_deriv_eq_cov_deriv_of_field]
  rfl

omit [I.Boundaryless] [SigmaCompactSpace N] [IsManifold I 2 N] in
/-- The covariant derivatives of a metric with respect to itself: the sum of their norms is at
most `√n`. -/
theorem metric_self_sum_le (g : SmoothRiemannianMetric I N) (p : ℕ) (x : N) :
    ∑ j ∈ Finset.range (p + 1), tensor02CovDerivNormWith j (metricTensorField g) g g x ≤
      Real.sqrt (Module.finrank ℝ E) := by
  classical
  rw [Finset.sum_range_succ']
  have hz : ∑ k ∈ Finset.range p,
      tensor02CovDerivNormWith (k + 1) (metricTensorField g) g g x = 0 := by
    apply Finset.sum_eq_zero
    intro k _
    unfold tensor02CovDerivNormWith
    rw [tensor02CovDeriv_metric_eq_zero]
    have h0 : normSq0S g x (k + 1 + 2)
        ((0 : Tensor0SField (I := I) (M := N) ∞ (k + 1 + 2)) x) = 0 :=
      (normSq0S_eq_zero_iff g x (k + 1 + 2) _).mpr rfl
    rw [h0, Real.sqrt_zero]
  rw [hz, zero_add]
  obtain ⟨b, hb⟩ := exists_orthonormal_basis g x
  have hcard := normSq0S_metricTensor0S_eq_card g b _
    (metricInverseInBasis_identity_of_orthonormal g b hb)
  have heq : metricTensor0S g x = metricTensorField g x := by
    ext v
    rw [metricTensor0S_apply, metricTensorField_apply]
  unfold tensor02CovDerivNormWith
  change Real.sqrt (normSq0S g x 2 (metricTensorField g x)) ≤ _
  rw [← heq, hcard, Fintype.card_fin]
  exact le_of_eq rfl

omit [I.Boundaryless] [SigmaCompactSpace N] [IsManifold I 2 N] in
/-- **Reference bounds of a tensor from its bounds in a nearby metric.** -/
theorem exists_reference_bound_of_evolving (p : ℕ) :
    ∃ D : ℝ, 0 ≤ D ∧ ∀ (gRef g : SmoothRiemannianMetric I N),
      (∀ (x : N) (v : TangentSpace I x),
        (2 : ℝ)⁻¹ * gRef.inner x v v ≤ g.inner x v v ∧ g.inner x v v ≤ 2 * gRef.inner x v v) →
      (∀ x : N, ∀ j : ℕ, 1 ≤ j → j ≤ p → metricCovDerivNorm j g gRef x ≤ 1) →
      ∀ (A : Tensor0SField (I := I) (M := N) ∞ 2), ∀ r : ℕ, r ≤ p → ∀ x : N,
        tensor02CovDerivNormWith r A gRef gRef x ≤
          D * ∑ j ∈ Finset.range (p + 1), tensor02CovDerivNormWith j A g g x := by
  classical
  obtain ⟨D₀, hD₀, h0⟩ := exists_uniform_tensor02_covariant_norm_reference_bound
    (I := I) (M := N) p (C := 2) (B := Real.sqrt (2 ^ (2 + p))) one_le_two (Real.sqrt_nonneg _)
  obtain ⟨D₁, hD₁, h1⟩ := exists_uniform_tensor02_covariant_norm_reference_bound
    (I := I) (M := N) p (C := 2)
    (B := Real.sqrt (2 ^ (2 + p)) * (D₀ * Real.sqrt (Module.finrank ℝ E))) one_le_two
    (mul_nonneg (Real.sqrt_nonneg _) (mul_nonneg hD₀ (Real.sqrt_nonneg _)))
  refine ⟨D₁, hD₁, fun gRef g heq hder A r hr x => ?_⟩
  have heq' : ∀ (y : N) (v : TangentSpace I y),
      (2 : ℝ)⁻¹ * g.inner y v v ≤ gRef.inner y v v ∧ gRef.inner y v v ≤ 2 * g.inner y v v := by
    intro y v
    obtain ⟨ha, hb⟩ := heq y v
    constructor <;> linarith
  have hpow : ∀ i : ℕ, i ≤ p →
      Real.sqrt ((2 : ℝ) ^ (2 + i)) ≤ Real.sqrt (2 ^ (2 + p)) := fun i hi =>
    Real.sqrt_le_sqrt (pow_le_pow_right₀ one_le_two (by omega))
  -- the derivatives of the reference metric with respect to `g`
  have hfirst : ∀ (y : N) (j : ℕ), j ≤ p →
      tensor02CovDerivNormWith j (metricTensorField gRef) g g y ≤
        D₀ * Real.sqrt (Module.finrank ℝ E) := by
    intro y j hj
    have hb : ∀ z ∈ (univ : Set N), ∀ i : ℕ, 1 ≤ i → i ≤ p →
        Real.sqrt (normSq0S g z (2 + i) (iterCov gRef 2 (metricTensorField g) i z)) ≤
          Real.sqrt (2 ^ (2 + p)) := by
      intro z _ i hi1 hip
      have hc := sqrt_normSq0S_le_of_metric_equiv gRef g z (2 + i) one_le_two (heq z)
        (iterCov gRef 2 (metricTensorField g) i z)
      have hd := hder z i hi1 hip
      rw [metricCovDerivNorm_eq_tensor02, tensor02_norm_eq_iterCov_arity] at hd
      calc Real.sqrt (normSq0S g z (2 + i) (iterCov gRef 2 (metricTensorField g) i z))
          ≤ Real.sqrt (2 ^ (2 + i)) *
            Real.sqrt (normSq0S gRef z (2 + i) (iterCov gRef 2 (metricTensorField g) i z)) := hc
        _ ≤ Real.sqrt (2 ^ (2 + i)) * 1 := mul_le_mul_of_nonneg_left hd (Real.sqrt_nonneg _)
        _ ≤ Real.sqrt (2 ^ (2 + p)) := by
            rw [mul_one]
            exact hpow i hip
    have h := h0 univ isOpen_univ gRef g (fun z _ v => heq z v) hb (metricTensorField gRef) j hj y
      (mem_univ y)
    exact h.trans (mul_le_mul_of_nonneg_left (metric_self_sum_le gRef p y) hD₀)
  -- the comparison with the roles of the metrics exchanged
  have hb1 : ∀ z ∈ (univ : Set N), ∀ i : ℕ, 1 ≤ i → i ≤ p →
      Real.sqrt (normSq0S gRef z (2 + i) (iterCov g 2 (metricTensorField gRef) i z)) ≤
        Real.sqrt (2 ^ (2 + p)) * (D₀ * Real.sqrt (Module.finrank ℝ E)) := by
    intro z _ i _ hip
    have hc := sqrt_normSq0S_le_of_metric_equiv g gRef z (2 + i) one_le_two (heq' z)
      (iterCov g 2 (metricTensorField gRef) i z)
    have hd := hfirst z i hip
    rw [tensor02_norm_eq_iterCov_arity] at hd
    exact hc.trans (mul_le_mul (hpow i hip) hd (Real.sqrt_nonneg _) (Real.sqrt_nonneg _))
  exact h1 univ isOpen_univ g gRef (fun z _ v => heq' z v) hb1 A r hr x (mem_univ x)

omit [I.Boundaryless] [SigmaCompactSpace N] [IsManifold I 2 N] in
/-- **A tail bound from a bound of the derivative in the parameter, on an interval**: the
statement of `tail_of_deriv_rpow` with the hypotheses only for the parameters in `[s₀, T]`. -/
theorem tail_of_deriv_rpow_on (a : ℕ) (gRef : SmoothRiemannianMetric I N)
    (γ : ℝ → SmoothRiemannianMetric I N)
    (Ev : ℝ → (x : N) → Tensor0SSpace (𝕜 := ℝ) (E := E) (H := H) (I := I) (M := N) (a + 2) x)
    {s₀ T A ε : ℝ} (hs₀ : 0 < s₀) (hε : 0 < ε) (hA : 0 ≤ A)
    (hev : ∀ x : N, ∀ s, s₀ ≤ s → s ≤ T → ∀ v : Fin (a + 2) → TangentSpace I x,
      HasDerivAt (fun r : ℝ => metricCovDeriv (I := I) (γ r) gRef a x v) (Ev s x v) s)
    (hbound : ∀ x : N, ∀ s, s₀ ≤ s → s ≤ T →
      Real.sqrt (normSq0S (I := I) gRef x (a + 2) (Ev s x)) ≤ A * s ^ (-(1 + ε))) :
    ∀ s t, s₀ ≤ s → s ≤ t → t ≤ T → ∀ x : N,
      metricDerivNorm a (γ s) (γ t) gRef x ≤ A / ε * s ^ (-ε) := by
  intro s t hs hst htT x
  have hs0 : 0 < s := lt_of_lt_of_le hs₀ hs
  have ht0 : 0 < t := lt_of_lt_of_le hs0 hst
  set β := t ^ (-ε) with hβ
  set ψ := s ^ (-ε) with hψ
  have hβ0 : 0 < β := Real.rpow_pos_of_pos ht0 _
  have hβψ : β ≤ ψ := Real.rpow_le_rpow_of_nonpos hs0 hst (by linarith)
  let r : ℝ → ℝ := fun τ => τ ^ (-(1 / ε))
  have hexp : -(1 / ε) ≤ 0 := by
    have : 0 < 1 / ε := by positivity
    linarith
  have hr_mem : ∀ τ ∈ Icc β ψ, s₀ ≤ r τ ∧ r τ ≤ T := by
    intro τ hτ
    have hτ0 : 0 < τ := lt_of_lt_of_le hβ0 hτ.1
    have h1 : ψ ^ (-(1 / ε)) ≤ τ ^ (-(1 / ε)) := Real.rpow_le_rpow_of_nonpos hτ0 hτ.2 hexp
    have h2 : ψ ^ (-(1 / ε)) = s := rpow_neg_inv_rpow hs0 hε
    have h3 : τ ^ (-(1 / ε)) ≤ β ^ (-(1 / ε)) := Real.rpow_le_rpow_of_nonpos hβ0 hτ.1 hexp
    have h4 : β ^ (-(1 / ε)) = t := rpow_neg_inv_rpow ht0 hε
    rw [h2] at h1
    rw [h4] at h3
    exact ⟨le_trans hs h1, le_trans h3 htT⟩
  have hr_deriv : ∀ τ ∈ Icc β ψ, HasDerivAt r (-(1 / ε) * τ ^ (-(1 / ε) - 1)) τ := by
    intro τ hτ
    have hτ0 : 0 < τ := lt_of_lt_of_le hβ0 hτ.1
    exact Real.hasDerivAt_rpow_const (Or.inl hτ0.ne')
  have hlip := timeLipschitz_of_hasDerivAt (I := I) gRef a (fun τ => γ (r τ))
    (fun τ y => (-(1 / ε) * τ ^ (-(1 / ε) - 1)) • Ev (r τ) y) {x} β ψ (A / ε)
    (fun y hy τ hτ v => by
      rw [mem_singleton_iff] at hy
      subst hy
      have h := (hev y (r τ) (hr_mem τ hτ).1 (hr_mem τ hτ).2 v).comp τ (hr_deriv τ hτ)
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
      have hb := hbound y (r τ) (hr_mem τ hτ).1 (hr_mem τ hτ).2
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
