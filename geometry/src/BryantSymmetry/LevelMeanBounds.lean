import BryantSymmetry.LevelVarianceBounds

/-!
Bounds of the terms of the derivative of the weighted mean on a compact space.

With the notation of `LevelVarianceBounds` (`n = √(C - R)`, `w = 1 / n`, `A = ∫ n`,
`m = ∫ R n / A`, `V = ∫ (R - m)² n`) write `W = ∫ w`, `S = ∫ R w` and `D = ∫ (R - m) w`. Then
`C W = A + S`, `S = m W + D`, `0 ≤ S ≤ hi W`, `|∫ e w| ≤ K hi² √hi W` when
`|e| ≤ K R² √R`, and `∫ w³ N ≤ ∫ w N / (C - hi)` for `N ≥ 0`.

The derivative of the mean satisfies `m' A = -m S + E + P / 2` with `E = ∫ e w` and
`P = ∫ w³ |∇^Σ R|²`. The real lemmas `mean_ode_upper` and `mean_ode_lower` turn these bounds,
on a level where `R` lies in `[lo, hi]` with `C / (2 u) ≤ lo` and `hi ≤ 2 C / u`, into
`-(C m' / m²) ≤ 1 + 4 / u + 8 (u V / A) / C² + 32 K √(2 C / u)` and
`-(C m' / m²) ≥ 1 - 32 K √(2 C / u) - (4 / C²) u² V' / A
  - (4 / C²) ((24 + 2 K / C) u V / A + 64 K C⁴ / u²)`; the lower bound uses the identity of
the derivative of the variance and the bounds of its terms (Part 51).
-/

noncomputable section
open MeasureTheory
set_option maxHeartbeats 1600000

namespace BryantVerification.LevelGeometry

variable {X : Type*} [TopologicalSpace X] [CompactSpace X] [MeasurableSpace X]
  [OpensMeasurableSpace X] {μ : Measure X} [IsFiniteMeasureOnCompacts μ]
  {R : X → ℝ} {C lo hi : ℝ}

section Bounds
variable (hd : VarianceData μ R C lo hi)
include hd

/-- `C ∫ w = ∫ n + ∫ R w`. -/
theorem weight_area_identity :
    C * ∫ x, (Real.sqrt (C - R x))⁻¹ ∂μ =
      (∫ x, Real.sqrt (C - R x) ∂μ) + ∫ x, R x * (Real.sqrt (C - R x))⁻¹ ∂μ := by
  have i1 : Integrable (fun x => Real.sqrt (C - R x)) μ := cont_integrable hd.cn
  have i2 : Integrable (fun x => R x * (Real.sqrt (C - R x))⁻¹) μ :=
    cont_integrable (hd.cont.mul hd.cw)
  rw [← integral_const_mul, ← integral_add i1 i2]
  apply integral_congr_ae
  filter_upwards with x
  have hs := hd.sqrt_pos x
  have hss := Real.mul_self_sqrt (hd.gap_pos x).le
  have hne := hs.ne'
  have hval : C * (Real.sqrt (C - R x))⁻¹ =
      Real.sqrt (C - R x) + R x * (Real.sqrt (C - R x))⁻¹ := by
    rw [eq_comm, ← sub_eq_zero]
    have e : Real.sqrt (C - R x) + R x * (Real.sqrt (C - R x))⁻¹ -
        C * (Real.sqrt (C - R x))⁻¹ =
        (Real.sqrt (C - R x) * Real.sqrt (C - R x) - (C - R x)) *
          (Real.sqrt (C - R x))⁻¹ := by
      field_simp
      ring
    rw [e, hss, sub_self, zero_mul]
  exact hval

/-- `∫ R w = a ∫ w + ∫ (R - a) w`. -/
theorem mass_weight_split (a : ℝ) :
    ∫ x, R x * (Real.sqrt (C - R x))⁻¹ ∂μ =
      a * (∫ x, (Real.sqrt (C - R x))⁻¹ ∂μ) +
        ∫ x, (R x - a) * (Real.sqrt (C - R x))⁻¹ ∂μ := by
  have e : (fun x => (R x - a) * (Real.sqrt (C - R x))⁻¹) =
      fun x => R x * (Real.sqrt (C - R x))⁻¹ - a * (Real.sqrt (C - R x))⁻¹ := by
    funext x
    ring
  have i1 : Integrable (fun x => R x * (Real.sqrt (C - R x))⁻¹) μ :=
    cont_integrable (hd.cont.mul hd.cw)
  have i2 : Integrable (fun x => a * (Real.sqrt (C - R x))⁻¹) μ :=
    (cont_integrable hd.cw).const_mul a
  rw [e, integral_sub i1 i2, integral_const_mul]
  ring

/-- `0 ≤ ∫ R w ≤ hi ∫ w`. -/
theorem mass_weight_bounds :
    0 ≤ ∫ x, R x * (Real.sqrt (C - R x))⁻¹ ∂μ ∧
      ∫ x, R x * (Real.sqrt (C - R x))⁻¹ ∂μ ≤ hi * ∫ x, (Real.sqrt (C - R x))⁻¹ ∂μ := by
  constructor
  · refine integral_nonneg (fun x => ?_)
    exact mul_nonneg (le_trans hd.lo_nonneg (hd.lower x)) (inv_nonneg.mpr (Real.sqrt_nonneg _))
  · rw [← integral_const_mul]
    refine integral_mono (cont_integrable (hd.cont.mul hd.cw))
      ((cont_integrable hd.cw).const_mul hi) (fun x => ?_)
    exact mul_le_mul_of_nonneg_right (hd.upper x) (inv_nonneg.mpr (Real.sqrt_nonneg _))

/-- `|∫ e w| ≤ K hi² √hi ∫ w` when `|e| ≤ K R² √R`. -/
theorem error_mean_bound {e : X → ℝ} (he : Continuous e) {K : ℝ} (hK : 0 ≤ K)
    (hb : ∀ x, |e x| ≤ K * (R x ^ 2 * Real.sqrt (R x))) :
    |∫ x, e x * (Real.sqrt (C - R x))⁻¹ ∂μ| ≤
      K * (hi ^ 2 * Real.sqrt hi) * ∫ x, (Real.sqrt (C - R x))⁻¹ ∂μ := by
  rw [← integral_const_mul]
  refine (abs_integral_le_integral_abs).trans (integral_mono
    (cont_integrable ((he.mul hd.cw).abs)) ((cont_integrable hd.cw).const_mul _) (fun x => ?_))
  have hw0 : 0 < (Real.sqrt (C - R x))⁻¹ := inv_pos.mpr (hd.sqrt_pos x)
  have hR0 : 0 ≤ R x := le_trans hd.lo_nonneg (hd.lower x)
  have hmono : R x ^ 2 * Real.sqrt (R x) ≤ hi ^ 2 * Real.sqrt hi :=
    mul_le_mul (pow_le_pow_left₀ hR0 (hd.upper x) 2) (Real.sqrt_le_sqrt (hd.upper x))
      (Real.sqrt_nonneg _) (sq_nonneg _)
  change |e x * (Real.sqrt (C - R x))⁻¹| ≤
    K * (hi ^ 2 * Real.sqrt hi) * (Real.sqrt (C - R x))⁻¹
  rw [abs_mul, abs_of_pos hw0]
  exact mul_le_mul_of_nonneg_right ((hb x).trans (mul_le_mul_of_nonneg_left hmono hK)) hw0.le

/-- `∫ w³ N ≤ ∫ w N / (C - hi)` for `N ≥ 0`. -/
theorem cube_weight_le {N : X → ℝ} (hN : Continuous N) (hN0 : ∀ x, 0 ≤ N x) :
    ∫ x, (Real.sqrt (C - R x))⁻¹ ^ 3 * N x ∂μ ≤
      (∫ x, (Real.sqrt (C - R x))⁻¹ * N x ∂μ) / (C - hi) := by
  have hChi : 0 < C - hi := by have := hd.hi_lt; linarith
  rw [div_eq_mul_inv, ← integral_mul_const]
  refine integral_mono (cont_integrable ((hd.cw.pow 3).mul hN))
    (cont_integrable ((hd.cw.mul hN).mul continuous_const)) (fun x => ?_)
  have hs := hd.sqrt_pos x
  have hss := Real.mul_self_sqrt (hd.gap_pos x).le
  have hw0 : 0 < (Real.sqrt (C - R x))⁻¹ := inv_pos.mpr hs
  have hww : (Real.sqrt (C - R x))⁻¹ * (Real.sqrt (C - R x))⁻¹ ≤ (C - hi)⁻¹ := by
    rw [← mul_inv, hss]
    exact inv_anti₀ hChi (by have := hd.upper x; linarith)
  change (Real.sqrt (C - R x))⁻¹ ^ 3 * N x ≤ (Real.sqrt (C - R x))⁻¹ * N x * (C - hi)⁻¹
  calc (Real.sqrt (C - R x))⁻¹ ^ 3 * N x
      = ((Real.sqrt (C - R x))⁻¹ * (Real.sqrt (C - R x))⁻¹) *
          ((Real.sqrt (C - R x))⁻¹ * N x) := by ring
    _ ≤ (C - hi)⁻¹ * ((Real.sqrt (C - R x))⁻¹ * N x) :=
        mul_le_mul_of_nonneg_right hww (mul_nonneg hw0.le (hN0 x))
    _ = (Real.sqrt (C - R x))⁻¹ * N x * (C - hi)⁻¹ := by ring

end Bounds

/-- Common real facts on a level with `C / (2 u) ≤ lo ≤ m ≤ hi ≤ 2 C / u`. -/
theorem level_scale_facts {C u lo hi m : ℝ} (hC : 0 < C) (hu : 4 ≤ u)
    (hlo : C / (2 * u) ≤ lo) (hhi : hi ≤ 2 * C / u) (hm1 : lo ≤ m) (hm2 : m ≤ hi) :
    0 < u ∧ 0 < m ∧ C ≤ 2 * u * m ∧ hi * u ≤ 2 * C ∧ C / 2 ≤ C - hi ∧ 0 < hi ∧
      hi ≤ 4 * m := by
  have hu0 : 0 < u := by linarith
  have hlo0 : 0 < C / (2 * u) := by positivity
  have hm0 : 0 < m := lt_of_lt_of_le hlo0 (hlo.trans hm1)
  have h2um : C ≤ 2 * u * m := by
    have := (div_le_iff₀ (by positivity : (0 : ℝ) < 2 * u)).mp (hlo.trans hm1)
    linarith
  have hhiu : hi * u ≤ 2 * C := (le_div_iff₀ hu0).mp hhi
  have hhi0 : 0 < hi := lt_of_lt_of_le hm0 hm2
  have hChi : C / 2 ≤ C - hi := by nlinarith
  have hhim : hi ≤ 4 * m := by nlinarith
  exact ⟨hu0, hm0, h2um, hhiu, hChi, hhi0, hhim⟩

/-- The bound of the error of the mean: `C |E| ≤ 32 K √(2 C / u) m² A`. -/
theorem mean_error_real {C u lo hi m A W E K : ℝ} (hC : 0 < C) (hu : 4 ≤ u)
    (hlo : C / (2 * u) ≤ lo) (hhi : hi ≤ 2 * C / u) (hm1 : lo ≤ m) (hm2 : m ≤ hi)
    (hA : 0 < A) (hK : 0 ≤ K) (hE : |E| ≤ K * (hi ^ 2 * Real.sqrt hi) * W)
    (hWle : W ≤ A / (C - hi)) :
    C * |E| ≤ 32 * K * Real.sqrt (2 * C / u) * (m ^ 2 * A) := by
  obtain ⟨hu0, hm0, _h2um, _hhiu, hChi, hhi0, hhim⟩ :=
    level_scale_facts hC hu hlo hhi hm1 hm2
  have hW2 : W ≤ 2 * A / C := by
    refine hWle.trans ?_
    calc A / (C - hi) ≤ A / (C / 2) :=
          div_le_div_of_nonneg_left hA.le (by positivity) hChi
      _ = 2 * A / C := by field_simp
  have hh2 : hi ^ 2 ≤ 16 * m ^ 2 := by nlinarith
  have hh : hi ^ 2 * Real.sqrt hi ≤ 16 * m ^ 2 * Real.sqrt (2 * C / u) :=
    mul_le_mul hh2 (Real.sqrt_le_sqrt hhi) (Real.sqrt_nonneg _) (by positivity)
  have hK2 : 0 ≤ K * (hi ^ 2 * Real.sqrt hi) := mul_nonneg hK (by positivity)
  calc C * |E| ≤ C * (K * (hi ^ 2 * Real.sqrt hi) * W) := mul_le_mul_of_nonneg_left hE hC.le
    _ ≤ C * (K * (hi ^ 2 * Real.sqrt hi) * (2 * A / C)) :=
        mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left hW2 hK2) hC.le
    _ ≤ C * (K * (16 * m ^ 2 * Real.sqrt (2 * C / u)) * (2 * A / C)) := by
        apply mul_le_mul_of_nonneg_left _ hC.le
        exact mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left hh hK) (by positivity)
    _ = 32 * K * Real.sqrt (2 * C / u) * (m ^ 2 * A) := by
        field_simp
        ring

/-- The upper bound of the derivative of `C / m`. -/
theorem mean_ode_upper {C u lo hi m A W S D E P K V m' : ℝ} (hC : 0 < C) (hu : 4 ≤ u)
    (hlo : C / (2 * u) ≤ lo) (hhi : hi ≤ 2 * C / u) (hm1 : lo ≤ m) (hm2 : m ≤ hi)
    (hA : 0 < A) (hK : 0 ≤ K)
    (hS : S = m * W + D) (hW : C * W = A + S) (hD0 : 0 ≤ D)
    (hD : D ≤ V / ((C - hi) * (C - hi))) (hSW : S ≤ hi * W)
    (hE : |E| ≤ K * (hi ^ 2 * Real.sqrt hi) * W) (hWle : W ≤ A / (C - hi))
    (hP : 0 ≤ P) (hder : m' * A = -(m * S) + E + P / 2) :
    -(C * m' / m ^ 2) ≤ 1 + 4 / u + 8 * (u * V / A) / C ^ 2 +
      32 * K * Real.sqrt (2 * C / u) := by
  obtain ⟨hu0, hm0, h2um, hhiu, hChi, hhi0, _hhim⟩ :=
    level_scale_facts hC hu hlo hhi hm1 hm2
  have hChi0 : 0 < C - hi := by linarith
  have hV0 : 0 ≤ V := by
    have := hD0.trans hD
    have hp : 0 < (C - hi) * (C - hi) := mul_pos hChi0 hChi0
    rwa [le_div_iff₀ hp, zero_mul] at this
  have hCS : C * S = m * (A + S) + C * D := by linear_combination C * hS + m * hW
  -- `m² S ≤ (4 / u) m² A`
  have hS4 : S ≤ 4 / u * A := by
    have h1 : S ≤ hi * (A / (C - hi)) := hSW.trans (mul_le_mul_of_nonneg_left hWle hhi0.le)
    have h2 : hi / (C - hi) ≤ 4 / u := by
      rw [div_le_div_iff₀ hChi0 hu0]
      linarith
    calc S ≤ hi * (A / (C - hi)) := h1
      _ = hi / (C - hi) * A := by ring
      _ ≤ 4 / u * A := mul_le_mul_of_nonneg_right h2 hA.le
  have b1 : m ^ 2 * S ≤ 4 / u * (m ^ 2 * A) := by
    calc m ^ 2 * S ≤ m ^ 2 * (4 / u * A) := mul_le_mul_of_nonneg_left hS4 (sq_nonneg m)
      _ = 4 / u * (m ^ 2 * A) := by ring
  -- `C m D ≤ 8 (u V / A) / C² m² A`
  have hD4 : D ≤ 4 * V / C ^ 2 := by
    refine hD.trans ?_
    calc V / ((C - hi) * (C - hi)) ≤ V / ((C / 2) * (C / 2)) :=
          div_le_div_of_nonneg_left hV0 (by positivity) (mul_le_mul hChi hChi (by positivity)
            hChi0.le)
      _ = 4 * V / C ^ 2 := by field_simp; ring
  have b2 : C * m * D ≤ 8 * (u * V / A) / C ^ 2 * (m ^ 2 * A) := by
    have e : 8 * (u * V / A) / C ^ 2 * (m ^ 2 * A) = 8 * u * V * m ^ 2 / C ^ 2 := by
      field_simp
    rw [e]
    calc C * m * D ≤ C * m * (4 * V / C ^ 2) :=
          mul_le_mul_of_nonneg_left hD4 (mul_nonneg hC.le hm0.le)
      _ = 4 * m * V * C / C ^ 2 := by field_simp
      _ ≤ 8 * u * V * m ^ 2 / C ^ 2 := by
          apply div_le_div_of_nonneg_right _ (by positivity)
          nlinarith [mul_nonneg (mul_nonneg hm0.le hV0) (sub_nonneg.mpr h2um)]
  have b4 := mean_error_real hC hu hlo hhi hm1 hm2 hA hK hE hWle
  have hE' : -(C * E) ≤ C * |E| := by
    have := mul_le_mul_of_nonneg_left (neg_le_abs E) hC.le
    linarith
  have key : C * (m * S - E - P / 2) ≤ m ^ 2 * A + 4 / u * (m ^ 2 * A) +
      8 * (u * V / A) / C ^ 2 * (m ^ 2 * A) + 32 * K * Real.sqrt (2 * C / u) * (m ^ 2 * A) := by
    have hexp : C * (m * S - E - P / 2) =
        m ^ 2 * A + m ^ 2 * S + C * m * D - C * E - C * P / 2 := by
      linear_combination m * hCS
    have hP2 : 0 ≤ C * P / 2 := by positivity
    rw [hexp]
    linarith
  have hm'eq : m' = (-(m * S) + E + P / 2) / A := by
    rw [eq_div_iff hA.ne']
    exact hder
  have hval : -(C * m' / m ^ 2) = C * (m * S - E - P / 2) / (m ^ 2 * A) := by
    rw [hm'eq]
    field_simp
    ring
  rw [hval, div_le_iff₀ (by positivity)]
  calc C * (m * S - E - P / 2) ≤ _ := key
    _ = (1 + 4 / u + 8 * (u * V / A) / C ^ 2 + 32 * K * Real.sqrt (2 * C / u)) *
          (m ^ 2 * A) := by ring

/-- The lower bound of the derivative of `C / m`. -/
theorem mean_ode_lower {C u lo hi m A W S D E P N Gr Cu Er K V V' m' : ℝ} (hC : 0 < C)
    (hu : 4 ≤ u) (hlo : C / (2 * u) ≤ lo) (hhi : hi ≤ 2 * C / u) (hm1 : lo ≤ m) (hm2 : m ≤ hi)
    (hA : 0 < A) (hK : 0 ≤ K)
    (hS : S = m * W + D) (hW : C * W = A + S) (hD0 : 0 ≤ D) (hS0 : 0 ≤ S)
    (hE : |E| ≤ K * (hi ^ 2 * Real.sqrt hi) * W) (hWle : W ≤ A / (C - hi))
    (hV0 : 0 ≤ V) (hP : P ≤ N / (C - hi)) (hN : 0 ≤ N)
    (hgrad : (2 - (hi - lo) / (C - hi)) * N ≤ Gr) (hV' : V' = Gr + Cu + Er)
    (hcurv : -((2 * m ^ 2 / ((C - hi) * (C - hi)) + (3 * m + (hi - lo)) / (C - hi)) * V) ≤ Cu)
    (herr : -Er ≤ K * (1 / u) * (V / (C - hi)) + K / (1 / u) * hi ^ 5 * (A / (C - hi)))
    (hder : m' * A = -(m * S) + E + P / 2) :
    1 - 32 * K * Real.sqrt (2 * C / u) - 4 / C ^ 2 * (u * u * V' / A) -
        4 / C ^ 2 * ((24 + 2 * K / C) * (u * V / A) + 64 * K * C ^ 4 / u ^ 2) ≤
      -(C * m' / m ^ 2) := by
  obtain ⟨hu0, hm0, h2um, hhiu, hChi, hhi0, hhim⟩ :=
    level_scale_facts hC hu hlo hhi hm1 hm2
  have hChi0 : 0 < C - hi := by linarith
  have hlohi : lo ≤ hi := hm1.trans hm2
  have hlo0 : 0 ≤ lo := (by positivity : (0 : ℝ) ≤ C / (2 * u)).trans hlo
  -- the gradient term dominates `N`
  have hσ : (hi - lo) / (C - hi) ≤ 1 := by
    rw [div_le_one hChi0]
    linarith
  have hNG : N ≤ Gr := by
    have h1 : 0 ≤ (1 - (hi - lo) / (C - hi)) * N := mul_nonneg (by linarith) hN
    have e : (2 - (hi - lo) / (C - hi)) * N = N + (1 - (hi - lo) / (C - hi)) * N := by ring
    linarith
  -- the coefficient of the variance
  have hκ1 : 2 * m ^ 2 / ((C - hi) * (C - hi)) ≤ 8 / u := by
    rw [div_le_div_iff₀ (mul_pos hChi0 hChi0) hu0]
    have hmu : m * u ≤ 2 * C := by
      have := mul_le_mul_of_nonneg_right hm2 hu0.le
      linarith
    have hCC : C / 2 * (C / 2) ≤ (C - hi) * (C - hi) :=
      mul_le_mul hChi hChi (by positivity) hChi0.le
    have hmC : m ≤ C / 2 := by linarith
    calc 2 * m ^ 2 * u = 2 * m * (m * u) := by ring
      _ ≤ 2 * m * (2 * C) := mul_le_mul_of_nonneg_left hmu (by positivity)
      _ ≤ 2 * (C / 2) * (2 * C) :=
          mul_le_mul_of_nonneg_right (by linarith) (by positivity)
      _ = 8 * (C / 2 * (C / 2)) := by ring
      _ ≤ 8 * ((C - hi) * (C - hi)) := by linarith
  have hκ2 : (3 * m + (hi - lo)) / (C - hi) ≤ 16 / u := by
    rw [div_le_div_iff₀ hChi0 hu0]
    have hmu : m * u ≤ hi * u := mul_le_mul_of_nonneg_right hm2 hu0.le
    have hdu : (hi - lo) * u ≤ hi * u := mul_le_mul_of_nonneg_right (by linarith) hu0.le
    have e : (3 * m + (hi - lo)) * u = 3 * (m * u) + (hi - lo) * u := by ring
    rw [e]
    linarith
  have hκ : (2 * m ^ 2 / ((C - hi) * (C - hi)) + (3 * m + (hi - lo)) / (C - hi)) * V ≤
      24 / u * V := by
    have e : (24 : ℝ) / u = 8 / u + 16 / u := by ring
    exact mul_le_mul_of_nonneg_right (by rw [e]; linarith) hV0
  have he1 : K * (1 / u) * (V / (C - hi)) ≤ 2 * K / C / u * V := by
    have : V / (C - hi) ≤ 2 * V / C := by
      calc V / (C - hi) ≤ V / (C / 2) := div_le_div_of_nonneg_left hV0 (by positivity) hChi
        _ = 2 * V / C := by field_simp
    calc K * (1 / u) * (V / (C - hi)) ≤ K * (1 / u) * (2 * V / C) :=
          mul_le_mul_of_nonneg_left this (by positivity)
      _ = 2 * K / C / u * V := by field_simp
  have he2 : K / (1 / u) * hi ^ 5 * (A / (C - hi)) ≤ 64 * K * C ^ 4 * A / u ^ 4 := by
    have hh5 : hi ^ 5 ≤ (2 * C / u) ^ 5 := pow_le_pow_left₀ hhi0.le hhi 5
    have hA2 : A / (C - hi) ≤ 2 * A / C := by
      calc A / (C - hi) ≤ A / (C / 2) := div_le_div_of_nonneg_left hA.le (by positivity) hChi
        _ = 2 * A / C := by field_simp
    calc K / (1 / u) * hi ^ 5 * (A / (C - hi)) ≤ K / (1 / u) * (2 * C / u) ^ 5 * (2 * A / C) :=
          mul_le_mul (mul_le_mul_of_nonneg_left hh5 (by positivity)) hA2 (by positivity)
            (by positivity)
      _ = 64 * K * C ^ 4 * A / u ^ 4 := by field_simp; ring
  -- `N ≤ Z`
  have hNZ : N ≤ V' + (24 + 2 * K / C) / u * V + 64 * K * C ^ 4 * A / u ^ 4 := by
    have e : (24 + 2 * K / C) / u * V = 24 / u * V + 2 * K / C / u * V := by ring
    rw [e]
    linarith
  -- `C P / 2 ≤ N`
  have hPN : C * P / 2 ≤ N := by
    have h1 : C * P / 2 ≤ C * (N / (C - hi)) / 2 := by
      have := mul_le_mul_of_nonneg_left hP hC.le
      linarith
    have h2 : C * (N / (C - hi)) / 2 ≤ N := by
      rw [div_le_iff₀ two_pos, mul_div_assoc']
      rw [div_le_iff₀ hChi0]
      nlinarith [mul_nonneg hN (by linarith : (0 : ℝ) ≤ 2 * (C - hi) - C)]
    linarith
  -- the scale of `m`
  have hmscale : 1 ≤ 4 * u ^ 2 * m ^ 2 / C ^ 2 := by
    rw [le_div_iff₀ (by positivity), one_mul]
    have := mul_le_mul h2um h2um hC.le (by positivity : (0 : ℝ) ≤ 2 * u * m)
    nlinarith
  have hZ0 : 0 ≤ V' + (24 + 2 * K / C) / u * V + 64 * K * C ^ 4 * A / u ^ 4 := hN.trans hNZ
  have hNm : N ≤ (V' + (24 + 2 * K / C) / u * V + 64 * K * C ^ 4 * A / u ^ 4) *
      (4 * u ^ 2 * m ^ 2 / C ^ 2) := by
    calc N ≤ V' + (24 + 2 * K / C) / u * V + 64 * K * C ^ 4 * A / u ^ 4 := hNZ
      _ = (V' + (24 + 2 * K / C) / u * V + 64 * K * C ^ 4 * A / u ^ 4) * 1 := by ring
      _ ≤ _ := mul_le_mul_of_nonneg_left hmscale hZ0
  have b4 := mean_error_real hC hu hlo hhi hm1 hm2 hA hK hE hWle
  have hE' : C * E ≤ C * |E| := mul_le_mul_of_nonneg_left (le_abs_self E) hC.le
  have hCS : C * S = m * (A + S) + C * D := by linear_combination C * hS + m * hW
  have hmS : m ^ 2 * A ≤ C * m * S := by
    have : C * m * S = m ^ 2 * A + m ^ 2 * S + C * m * D := by linear_combination m * hCS
    rw [this]
    have h1 : 0 ≤ m ^ 2 * S := mul_nonneg (sq_nonneg m) hS0
    have h2 : 0 ≤ C * m * D := mul_nonneg (mul_nonneg hC.le hm0.le) hD0
    linarith
  have key : m ^ 2 * A - 32 * K * Real.sqrt (2 * C / u) * (m ^ 2 * A) -
      (V' + (24 + 2 * K / C) / u * V + 64 * K * C ^ 4 * A / u ^ 4) *
        (4 * u ^ 2 * m ^ 2 / C ^ 2) ≤ C * (m * S - E - P / 2) := by
    have e : C * (m * S - E - P / 2) = C * m * S - C * E - C * P / 2 := by ring
    rw [e]
    linarith
  have hm'eq : m' = (-(m * S) + E + P / 2) / A := by
    rw [eq_div_iff hA.ne']
    exact hder
  have hval : -(C * m' / m ^ 2) = C * (m * S - E - P / 2) / (m ^ 2 * A) := by
    rw [hm'eq]
    field_simp
    ring
  rw [hval, le_div_iff₀ (by positivity)]
  calc (1 - 32 * K * Real.sqrt (2 * C / u) - 4 / C ^ 2 * (u * u * V' / A) -
        4 / C ^ 2 * ((24 + 2 * K / C) * (u * V / A) + 64 * K * C ^ 4 / u ^ 2)) * (m ^ 2 * A)
      = m ^ 2 * A - 32 * K * Real.sqrt (2 * C / u) * (m ^ 2 * A) -
          (V' + (24 + 2 * K / C) / u * V + 64 * K * C ^ 4 * A / u ^ 4) *
            (4 * u ^ 2 * m ^ 2 / C ^ 2) := by
        field_simp
        ring
    _ ≤ _ := key

end BryantVerification.LevelGeometry
