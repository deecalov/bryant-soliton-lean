import BryantSymmetry.ReferenceBoundOfEvolving
import BryantSymmetry.LieDerivativeReference

/-!
# The bootstrap for a family of metrics with integrable evolving bounds

Let `γ_s`, `s ≥ s₀ > 0`, be a family of Riemannian metrics on a compact manifold with
`∂_s γ_s = h_s`, such that the covariant derivatives of `h_s` of the orders `j ≤ p`, taken and
measured with the evolving metric `γ_s` itself, are bounded by `A s^(-1-ε)`.  Then
(`evolving_bootstrap`) there is a constant `D`, depending only on `p` and the dimension, such that
for every `s₁ ≥ s₀` with `K / ε · s₁^(-ε) ≤ 1/4`, `K = D (p + 1) A`, and all `s₁ ≤ s ≤ t`:

`|∇^j (γ_s - γ_t)| ≤ (K / ε) s^(-ε)`, `j ≤ p`,

with the covariant derivatives and the norm of the fixed metric `γ_{s₁}`.  This is Hamilton's
passage from bounds in the evolving metric to bounds in a fixed metric, by a continuity argument:
as long as `γ_s` stays within `1/2` of `γ_{s₁}` in `C^p`, the comparison of Part 79
(`exists_reference_bound_of_evolving`) bounds the derivative of the family in the fixed metric,
and the integrated bound `1/4` (`tail_of_deriv_rpow_on`) is better than the assumption.  The set
of the parameters where the assumption fails is closed (joint continuity and compactness), so its
infimum would be a member, which is impossible.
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

omit [FiniteDimensional ℝ E] [CompleteSpace E] [I.Boundaryless] [T2Space N] [SigmaCompactSpace N]
  [IsManifold I 1 N] [IsManifold I 2 N] in
/-- A Riemannian metric is nonnegative on the diagonal. -/
theorem metric_diag_nonneg (g : SmoothRiemannianMetric I N) (x : N) (v : TangentSpace I x) :
    0 ≤ g.inner x v v := by
  rcases eq_or_ne v 0 with hv | hv
  · rw [hv]
    simp
  · exact (g.pos x v hv).le

omit [I.Boundaryless] [SigmaCompactSpace N] [IsManifold I 2 N] in
/-- The covariant derivatives of positive order of a metric with respect to itself vanish. -/
theorem metricCovDerivNorm_self_pos (g : SmoothRiemannianMetric I N) (i : ℕ) (x : N)
    (hi : 1 ≤ i) : metricCovDerivNorm i g g x = 0 := by
  obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_le hi
  rw [metricCovDerivNorm_eq_tensor02, show 1 + k = k + 1 by ring]
  unfold tensor02CovDerivNormWith
  rw [tensor02CovDeriv_metric_eq_zero]
  have h0 : normSq0S g x (k + 1 + 2)
      ((0 : Tensor0SField (I := I) (M := N) ∞ (k + 1 + 2)) x) = 0 :=
    (normSq0S_eq_zero_iff g x (k + 1 + 2) _).mpr rfl
  rw [h0, Real.sqrt_zero]

omit [I.Boundaryless] [SigmaCompactSpace N] [IsManifold I 2 N] in
/-- **The bootstrap**: bounds in the evolving metric give bounds in the fixed metric `γ_{s₁}`. -/
theorem evolving_bootstrap [CompactSpace N] (γ : ℝ → SmoothRiemannianMetric I N)
    (h : ℝ → Tensor0SField (I := I) (M := N) ∞ 2) {s₀ : ℝ} (hs₀ : 0 < s₀)
    (hderiv : ∀ (gRef : SmoothRiemannianMetric I N) (a : ℕ) (x : N) (s : ℝ), s₀ ≤ s →
      ∀ v : Fin (a + 2) → TangentSpace I x,
        HasDerivAt (fun r : ℝ => metricCovDeriv (I := I) (γ r) gRef a x v)
          ((covDerivOfField (I := I) gRef (h s) a) x v) s)
    (hcont : ∀ (g₀ gRef : SmoothRiemannianMetric I N) (a : ℕ),
      ContinuousOn (fun q : ℝ × N => metricDerivNorm a (γ q.1) g₀ gRef q.2) (Ici s₀ ×ˢ univ))
    (p : ℕ) {A ε : ℝ} (hA : 0 ≤ A) (hε : 0 < ε)
    (hev : ∀ s, s₀ ≤ s → ∀ x : N, ∀ j, j ≤ p →
      tensor02CovDerivNormWith j (h s) (γ s) (γ s) x ≤ A * s ^ (-(1 + ε))) :
    ∃ D : ℝ, 0 ≤ D ∧ ∀ s₁, s₀ ≤ s₁ → D * ((p + 1) * A) / ε * s₁ ^ (-ε) ≤ 1 / 4 →
      ∀ s t, s₁ ≤ s → s ≤ t → ∀ x : N, ∀ j, j ≤ p →
        metricDerivNorm j (γ s) (γ t) (γ s₁) x ≤ D * ((p + 1) * A) / ε * s ^ (-ε) := by
  classical
  obtain ⟨D, hD, hcmp⟩ := exists_reference_bound_of_evolving (I := I) (N := N) p
  refine ⟨D, hD, fun s₁ hs₁ hsmall => ?_⟩
  have hK0 : 0 ≤ D * ((p + 1) * A) := mul_nonneg hD (mul_nonneg (by positivity) hA)
  have hs₁0 : 0 < s₁ := lt_of_lt_of_le hs₀ hs₁
  -- the improvement on an interval
  have himp : ∀ T, (∀ s, s₁ ≤ s → s ≤ T → ∀ x : N, ∀ j, j ≤ p →
        metricDerivNorm j (γ s) (γ s₁) (γ s₁) x ≤ 1 / 2) →
      ∀ s t, s₁ ≤ s → s ≤ t → t ≤ T → ∀ x : N, ∀ j, j ≤ p →
        metricDerivNorm j (γ s) (γ t) (γ s₁) x ≤ D * ((p + 1) * A) / ε * s ^ (-ε) := by
    intro T hass s t hs hst htT x j hj
    refine tail_of_deriv_rpow_on j (γ s₁) γ (fun r y => (covDerivOfField (I := I) (γ s₁) (h r) j) y)
      (T := T) hs₁0 hε hK0 (fun y r hr _ v => hderiv (γ s₁) j y r (hs₁.trans hr) v)
      (fun y r hr hrT => ?_) s t hs hst htT x
    have heq : ∀ (z : N) (v : TangentSpace I z),
        (2 : ℝ)⁻¹ * (γ s₁).inner z v v ≤ (γ r).inner z v v ∧
          (γ r).inner z v v ≤ 2 * (γ s₁).inner z v v := by
      intro z v
      have h0 := hass r hr hrT z 0 (Nat.zero_le _)
      have h1 := inner_sub_le (γ r) (γ s₁) (γ s₁) z v v
      have hq0 := metric_diag_nonneg (γ s₁) z v
      rw [Real.mul_self_sqrt hq0] at h1
      have h2 := abs_le.mp (h1.trans (mul_le_mul_of_nonneg_right h0 hq0))
      constructor
      · linarith [h2.1]
      · linarith [h2.2]
    have hder : ∀ z : N, ∀ i : ℕ, 1 ≤ i → i ≤ p → metricCovDerivNorm i (γ r) (γ s₁) z ≤ 1 := by
      intro z i hi1 hip
      have h0 := hass r hr hrT z i hip
      have h1 := covNorm_le_add i (γ r) (γ s₁) (γ s₁) z
      have h2 := metricCovDerivNorm_self_pos (γ s₁) i z hi1
      linarith
    have hc := hcmp (γ s₁) (γ r) heq hder (h r) j hj y
    have hsum : ∑ i ∈ Finset.range (p + 1), tensor02CovDerivNormWith i (h r) (γ r) (γ r) y ≤
        (p + 1) * (A * r ^ (-(1 + ε))) := by
      calc ∑ i ∈ Finset.range (p + 1), tensor02CovDerivNormWith i (h r) (γ r) (γ r) y
          ≤ ∑ _i ∈ Finset.range (p + 1), A * r ^ (-(1 + ε)) :=
            Finset.sum_le_sum fun i hi => hev r (hs₁.trans hr) y i
              (by have := Finset.mem_range.mp hi; omega)
        _ = (p + 1) * (A * r ^ (-(1 + ε))) := by
            rw [Finset.sum_const, Finset.card_range, nsmul_eq_mul]
            push_cast
            ring
    have hnorm : Real.sqrt (normSq0S (I := I) (γ s₁) y (j + 2)
        ((covDerivOfField (I := I) (γ s₁) (h r) j) y)) =
        tensor02CovDerivNormWith j (h r) (γ s₁) (γ s₁) y := by
      unfold tensor02CovDerivNormWith
      rw [tensor02_cov_deriv_eq_cov_deriv_of_field]
    rw [hnorm]
    calc tensor02CovDerivNormWith j (h r) (γ s₁) (γ s₁) y
        ≤ D * ∑ i ∈ Finset.range (p + 1), tensor02CovDerivNormWith i (h r) (γ r) (γ r) y := hc
      _ ≤ D * ((p + 1) * (A * r ^ (-(1 + ε)))) := mul_le_mul_of_nonneg_left hsum hD
      _ = D * ((p + 1) * A) * r ^ (-(1 + ε)) := by ring
  -- the set of the parameters where the assumption fails
  let F : ℕ → ℝ × N → ℝ := fun j q => metricDerivNorm j (γ q.1) (γ s₁) (γ s₁) q.2
  have hFcont : ∀ j, ContinuousOn (F j) (Ici s₁ ×ˢ (univ : Set N)) := fun j =>
    (hcont (γ s₁) (γ s₁) j).mono (prod_mono (Ici_subset_Ici.mpr hs₁) le_rfl)
  let V : Set ℝ := ⋃ j ∈ Finset.range (p + 1),
    Prod.fst '' ((Ici s₁ ×ˢ (univ : Set N)) ∩ F j ⁻¹' Ici (1 / 2))
  have hVclosed : IsClosed V := by
    refine isClosed_biUnion_finset fun j _ => ?_
    exact isClosedMap_fst_of_compactSpace _
      ((hFcont j).preimage_isClosed_of_isClosed (isClosed_Ici.prod isClosed_univ) isClosed_Ici)
  have hVmem : ∀ s, s₁ ≤ s → ∀ x : N, ∀ j, j ≤ p →
      1 / 2 ≤ metricDerivNorm j (γ s) (γ s₁) (γ s₁) x → s ∈ V := by
    intro s hs x j hj hge
    refine mem_iUnion₂.mpr ⟨j, Finset.mem_range.mpr (by omega), (s, x), ⟨⟨hs, mem_univ x⟩, hge⟩, rfl⟩
  have hVempty : V = ∅ := by
    by_contra hne
    have hVne : V.Nonempty := nonempty_iff_ne_empty.mpr hne
    have hVbdd : BddBelow V := by
      refine ⟨s₁, fun s hs => ?_⟩
      obtain ⟨j, -, q, ⟨⟨hq1, -⟩, -⟩, rfl⟩ := mem_iUnion₂.mp hs
      exact hq1
    have hSmem := hVclosed.csInf_mem hVne hVbdd
    obtain ⟨j, hjr, q, ⟨⟨hq1, -⟩, hqF⟩, hqS⟩ := mem_iUnion₂.mp hSmem
    have hj : j ≤ p := by have := Finset.mem_range.mp hjr; omega
    have hqF' : 1 / 2 ≤ metricDerivNorm j (γ q.1) (γ s₁) (γ s₁) q.2 := hqF
    have hlt : s₁ < q.1 := by
      rcases eq_or_lt_of_le (show s₁ ≤ q.1 from hq1) with he | hl
      · rw [← he, metricDerivNorm_self] at hqF'
        norm_num at hqF'
      · exact hl
    -- below the infimum the assumption holds
    have hbelow : ∀ s, s₁ ≤ s → s < q.1 → ∀ x : N, ∀ i, i ≤ p →
        metricDerivNorm i (γ s) (γ s₁) (γ s₁) x ≤ 1 / 2 := by
      intro s hs hsq x i hi
      by_contra hc
      push Not at hc
      have hsV := hVmem s hs x i hi hc.le
      have := csInf_le hVbdd hsV
      rw [← hqS] at this
      linarith
    have hquarter : ∀ T ∈ Ico s₁ q.1, metricDerivNorm j (γ T) (γ s₁) (γ s₁) q.2 ≤ 1 / 4 := by
      intro T hT
      have h1 := himp T (fun s hs hsT x i hi => hbelow s hs (lt_of_le_of_lt hsT hT.2) x i hi)
        s₁ T le_rfl hT.1 le_rfl q.2 j hj
      have hsym : metricDerivNorm j (γ T) (γ s₁) (γ s₁) q.2 =
          metricDerivNorm j (γ s₁) (γ T) (γ s₁) q.2 := metricDerivNorm_symm j _ _ _ _
      exact hsym.le.trans (h1.trans hsmall)
    have hcl : metricDerivNorm j (γ q.1) (γ s₁) (γ s₁) q.2 ≤ 1 / 4 := by
      have hfc : ContinuousOn (fun T : ℝ => metricDerivNorm j (γ T) (γ s₁) (γ s₁) q.2)
          (closure (Ico s₁ q.1)) := by
        rw [closure_Ico hlt.ne]
        have hmap : MapsTo (fun T : ℝ => ((T, q.2) : ℝ × N)) (Icc s₁ q.1)
            (Ici s₁ ×ˢ (univ : Set N)) := fun T hT => ⟨hT.1, mem_univ _⟩
        have hpair : ContinuousOn (fun T : ℝ => ((T, q.2) : ℝ × N)) (Icc s₁ q.1) :=
          (continuous_id.prodMk continuous_const).continuousOn
        show ContinuousOn (F j ∘ fun T : ℝ => ((T, q.2) : ℝ × N)) (Icc s₁ q.1)
        exact (hFcont j).comp hpair hmap
      exact le_on_closure hquarter hfc continuousOn_const
        (by rw [closure_Ico hlt.ne]; exact ⟨hlt.le, le_rfl⟩)
    linarith
  -- the assumption holds for all parameters
  have hall : ∀ s, s₁ ≤ s → ∀ x : N, ∀ j, j ≤ p →
      metricDerivNorm j (γ s) (γ s₁) (γ s₁) x ≤ 1 / 2 := by
    intro s hs x j hj
    by_contra hc
    push Not at hc
    have hsV := hVmem s hs x j hj hc.le
    rw [hVempty] at hsV
    exact hsV
  intro s t hs hst x j hj
  exact himp t (fun r hr _ y i hi => hall r hr y i hi) s t hs hst le_rfl x j hj

end BryantVerification.MetricLimit
