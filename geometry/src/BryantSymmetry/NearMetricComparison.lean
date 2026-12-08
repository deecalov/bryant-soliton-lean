import DifferentialGeometry.Analysis.Integration.Measure.VolumeDensity
import DifferentialGeometry.Geometry.Operator.Gradient.NormSquared

/-!
# Comparison of two pointwise comparable Riemannian metrics

For two smooth Riemannian metrics `g`, `h` on the same manifold:

* `quad_disc`, `metric_inner_sq_le`, `integral_mul_sq_le`: the Cauchy–Schwarz inequalities for a
  Riemannian metric and for integrals (from the nonnegativity of a quadratic polynomial);
* `volumeDensity_le_of_inner_le`, `volumeDensity_ge_of_inner_le`: if `h ≤ Q g`, the density of the
  volume of `h` with respect to that of `g` is at most `√(Q^n)`; if `g ≤ Q h`, it is at least
  `1 / √(Q^n)` (library `chartDensity_le`, `riemannianVolumeDensity_mul_swap`);
* `volumeDensity_bounds_of_close`: in dimension two, if
  `(1 - ε) ρ² g ≤ h ≤ (1 + ε) ρ² g`, the density lies in `[(1 - ε) ρ², (1 + ε) ρ²]`;
* `integral_eq_integral_density_mul`: `∫ F dμ_h = ∫ θ F dμ_g` with the density `θ`;
* `normGradSqFun_le_of_inner_le`: if `h ≤ Q g` at a point, `|∇f|²_g ≤ Q |∇f|²_h` there.

These are the tools for the comparison of the Dirichlet energies and of the `L²` norms on a
nearly round level with those on the round sphere (Lemma 2.10 of
[Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264)).
-/

noncomputable section
open Bundle Manifold Set MeasureTheory
open scoped Manifold ContDiff
set_option maxHeartbeats 1600000

namespace BryantVerification.NearRound
open DifferentialGeometry DifferentialGeometry.Integral.Measure DifferentialGeometry.Geometry.Operator

/-- The discriminant of a nonnegative quadratic polynomial. -/
theorem quad_disc {A B c : ℝ} (hA : 0 ≤ A) (h : ∀ r : ℝ, 0 ≤ B - 2 * r * c + r ^ 2 * A) :
    c ^ 2 ≤ A * B := by
  rcases eq_or_lt_of_le hA with hA0 | hApos
  · by_contra hlt
    have hlt' : A * B < c ^ 2 := not_le.mp hlt
    rw [← hA0, zero_mul] at hlt'
    have hc : c ≠ 0 := by
      intro hc
      rw [hc] at hlt'
      norm_num at hlt'
    have h1 := h ((B + 1) / (2 * c))
    have e : B - 2 * ((B + 1) / (2 * c)) * c + ((B + 1) / (2 * c)) ^ 2 * A = -1 := by
      rw [← hA0]
      field_simp
      ring
    linarith
  · have h1 := h (c / A)
    have e : B - 2 * (c / A) * c + (c / A) ^ 2 * A = B - c ^ 2 / A := by
      field_simp
      ring
    rw [e] at h1
    have h2 : c ^ 2 / A ≤ B := by linarith
    rw [div_le_iff₀ hApos] at h2
    linarith

/-- The Cauchy–Schwarz inequality for integrals. -/
theorem integral_mul_sq_le {α : Type*} [MeasurableSpace α] {μ : Measure α} {F G : α → ℝ}
    (hF : Integrable (fun x => F x ^ 2) μ) (hG : Integrable (fun x => G x ^ 2) μ)
    (hFG : Integrable (fun x => F x * G x) μ) :
    (∫ x, F x * G x ∂μ) ^ 2 ≤ (∫ x, F x ^ 2 ∂μ) * ∫ x, G x ^ 2 ∂μ := by
  rw [mul_comm]
  apply quad_disc (integral_nonneg fun x => sq_nonneg (G x))
  intro r
  have hexp : ∀ x, (F x - r * G x) ^ 2 = F x ^ 2 - 2 * r * (F x * G x) + r ^ 2 * G x ^ 2 := by
    intro x
    ring
  have h0 : 0 ≤ ∫ x, (F x - r * G x) ^ 2 ∂μ := integral_nonneg fun x => sq_nonneg _
  simp only [hexp] at h0
  have i1 : Integrable (fun x => 2 * r * (F x * G x)) μ := hFG.const_mul _
  have i2 : Integrable (fun x => F x ^ 2 - 2 * r * (F x * G x)) μ := hF.sub i1
  have i3 : Integrable (fun x => r ^ 2 * G x ^ 2) μ := hG.const_mul _
  rw [integral_add i2 i3, integral_sub hF i1, integral_const_mul, integral_const_mul] at h0
  linarith

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
  {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]

/-- A Riemannian metric is nonnegative on the diagonal. -/
theorem metric_nonneg (h : SmoothRiemannianMetric I M) (x : M) (v : TangentSpace I x) :
    0 ≤ h.inner x v v := by
  rcases eq_or_ne v 0 with hv | hv
  · rw [hv]
    simp
  · exact (h.pos x v hv).le

/-- The Cauchy–Schwarz inequality for a Riemannian metric. -/
theorem metric_inner_sq_le (h : SmoothRiemannianMetric I M) (x : M) (a b : TangentSpace I x) :
    h.inner x a b ^ 2 ≤ h.inner x a a * h.inner x b b := by
  apply quad_disc (metric_nonneg h x a)
  intro r
  have h0 := metric_nonneg h x (b - r • a)
  have e : h.inner x (b - r • a) (b - r • a) =
      h.inner x b b - 2 * r * h.inner x a b + r ^ 2 * h.inner x a a := by
    simp only [map_sub, map_smul, sub_apply, smul_apply, smul_eq_mul]
    rw [h.symm x b a]
    ring
  rw [e] at h0
  exact h0

variable [FiniteDimensional ℝ E]

/-- **The gradient for two comparable metrics**: if `h ≤ Q g` at `x`, then
`|∇f|²_g ≤ Q |∇f|²_h` at `x`. -/
theorem normGradSqFun_le_of_inner_le (g h : SmoothRiemannianMetric I M) {Q : ℝ} (hQ : 0 < Q)
    {x : M} (hcomp : ∀ v : TangentSpace I x, h.inner x v v ≤ Q * g.inner x v v) (f : M → ℝ) :
    normGradSqFun g f x ≤ Q * normGradSqFun h f x := by
  set a := gradFun g f x with ha
  set b := gradFun h f x with hb
  have hX : g.inner x a a = h.inner x b a := by
    rw [ha, hb, inner_gradFun g f x, inner_gradFun h f x]
  have hcs := metric_inner_sq_le h x b a
  have hle := hcomp a
  have hY := metric_nonneg h x b
  have hX0 := metric_nonneg g x a
  change g.inner x a a ≤ Q * h.inner x b b
  rw [← hX] at hcs
  have key : g.inner x a a * g.inner x a a ≤ (Q * h.inner x b b) * g.inner x a a := by
    calc g.inner x a a * g.inner x a a = g.inner x a a ^ 2 := by ring
      _ ≤ h.inner x b b * h.inner x a a := hcs
      _ ≤ h.inner x b b * (Q * g.inner x a a) := mul_le_mul_of_nonneg_left hle hY
      _ = (Q * h.inner x b b) * g.inner x a a := by ring
  rcases eq_or_lt_of_le hX0 with h0 | hpos
  · rw [← h0]
    exact mul_nonneg hQ.le hY
  · exact le_of_mul_le_mul_right key hpos

variable [T2Space M] [SigmaCompactSpace M]

private local instance : MeasurableSpace M := borel M
private local instance : BorelSpace M := ⟨rfl⟩

/-- If `h ≤ Q g`, the volume density of `h` with respect to `g` is at most `√(Q^n)`. -/
theorem volumeDensity_le_of_inner_le (g h : SmoothRiemannianMetric I M) {Q : ℝ} (hQ : 0 < Q)
    (hcomp : ∀ (x : M) (v : TangentSpace I x), h.inner x v v ≤ Q * g.inner x v v) (x : M) :
    riemannianVolumeDensity g h x ≤ Real.sqrt (Q ^ Module.finrank ℝ E) := by
  rw [riemannianVolumeDensity_apply_of_mem_chart_source g h x (mem_chart_source H x)]
  have hpos := chartDensity_pos (I := I) g x (mem_chart_source H x)
  rw [div_le_iff₀ hpos]
  exact chartDensity_le g h hQ x
    (show x ∈ (trivializationAt E (TangentSpace I) x).baseSet from mem_chart_source H x)
    (hcomp x)

/-- If `g ≤ Q h`, the volume density of `h` with respect to `g` is at least `1 / √(Q^n)`. -/
theorem volumeDensity_ge_of_inner_le (g h : SmoothRiemannianMetric I M) {Q : ℝ} (hQ : 0 < Q)
    (hcomp : ∀ (x : M) (v : TangentSpace I x), g.inner x v v ≤ Q * h.inner x v v) (x : M) :
    1 / Real.sqrt (Q ^ Module.finrank ℝ E) ≤ riemannianVolumeDensity g h x := by
  have h1 := volumeDensity_le_of_inner_le h g hQ hcomp x
  have h2 := riemannianVolumeDensity_mul_swap g h x
  have hpos' := riemannianVolumeDensity_pos g h x
  rw [div_le_iff₀ (Real.sqrt_pos.mpr (pow_pos hQ _))]
  calc (1 : ℝ) = riemannianVolumeDensity g h x * riemannianVolumeDensity h g x := h2.symm
    _ ≤ riemannianVolumeDensity g h x * Real.sqrt (Q ^ Module.finrank ℝ E) :=
      mul_le_mul_of_nonneg_left h1 hpos'.le

/-- **The volume density of a nearly scaled metric** in dimension two: if
`(1 - ε) ρ² g ≤ h ≤ (1 + ε) ρ² g`, the density of `h` with respect to `g` lies in
`[(1 - ε) ρ², (1 + ε) ρ²]`. -/
theorem volumeDensity_bounds_of_close (hn : Module.finrank ℝ E = 2)
    (g h : SmoothRiemannianMetric I M) {ρsq ε : ℝ} (hρ : 0 < ρsq) (hε0 : 0 ≤ ε) (hε1 : ε < 1)
    (hclose : ∀ (x : M) (v : TangentSpace I x),
      (1 - ε) * ρsq * g.inner x v v ≤ h.inner x v v ∧
        h.inner x v v ≤ (1 + ε) * ρsq * g.inner x v v) (x : M) :
    (1 - ε) * ρsq ≤ riemannianVolumeDensity g h x ∧
      riemannianVolumeDensity g h x ≤ (1 + ε) * ρsq := by
  have hQ1 : 0 < (1 + ε) * ρsq := mul_pos (by linarith) hρ
  have hQ2 : 0 < (1 - ε) * ρsq := mul_pos (by linarith) hρ
  constructor
  · have hQ : 0 < ((1 - ε) * ρsq)⁻¹ := inv_pos.mpr hQ2
    have hc : ∀ (x : M) (v : TangentSpace I x),
        g.inner x v v ≤ ((1 - ε) * ρsq)⁻¹ * h.inner x v v := by
      intro x v
      rw [inv_mul_eq_div, le_div_iff₀ hQ2]
      linarith [(hclose x v).1]
    have := volumeDensity_ge_of_inner_le g h hQ hc x
    rw [hn, Real.sqrt_sq hQ.le, one_div, inv_inv] at this
    exact this
  · have := volumeDensity_le_of_inner_le g h hQ1 (fun x v => (hclose x v).2) x
    rw [hn, Real.sqrt_sq hQ1.le] at this
    exact this

/-- `∫ F dμ_h = ∫ θ F dμ_g` for the volume density `θ` of `h` with respect to `g`. -/
theorem integral_eq_integral_density_mul (g h : SmoothRiemannianMetric I M) (F : M → ℝ) :
    ∫ x, F x ∂(riemannianVolumeMeasure (I := I) (M := M) h) =
      ∫ x, riemannianVolumeDensity g h x * F x ∂(riemannianVolumeMeasure (I := I) (M := M) g) := by
  rw [integral_riemannianVolumeMeasure_eq_integral_volumeDensity_smul g h F]
  simp only [smul_eq_mul]

end BryantVerification.NearRound
