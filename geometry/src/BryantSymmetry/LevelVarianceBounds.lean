import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Function.LocallyIntegrable
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Analysis.SpecialFunctions.Pow.Real

/-!
Bounds of the terms of the derivative of the weighted variance on a compact space.

Let `R` be continuous with values in `[lo, hi]`, `0 ≤ lo`, `hi < C`, and let `n = √(C - R)`,
`w = 1 / n`, `A = ∫ n > 0`, `m = ∫ R n / A` and `V = ∫ (R - m)² n`. Then
* `∫ (R - m) w ≤ V / (C - hi)²` (because `∫ (R - m) n = 0`),
* `∫ (R - m)² w ≤ V / (C - hi)` and `∫ w ≤ A / (C - hi)`,
* `∫ (2 w + (R - m) w³) N ≥ (2 - (hi - lo) / (C - hi)) ∫ w N` for `N ≥ 0`,
* `∫ (R (R - m)² - 2 (R - m) R²) w ≥ -(2 m² / (C - hi)² + (3 m + (hi - lo)) / (C - hi)) V`,
* `2 K ∫ |R - m| R² √R w ≤ K η V / (C - hi) + (K / η) hi⁵ A / (C - hi)`.
These are the estimates of the proof of Proposition 2.11 of Brendle, arXiv 1202.1264, in the
weighted form of Parts 48 and 49.
-/

noncomputable section
open MeasureTheory

namespace BryantVerification.LevelGeometry

variable {X : Type*} [TopologicalSpace X] [CompactSpace X] [MeasurableSpace X]
  [OpensMeasurableSpace X] {μ : Measure X} [IsFiniteMeasureOnCompacts μ]

omit [OpensMeasurableSpace X] in
theorem cont_integrable [OpensMeasurableSpace X] {φ : X → ℝ} (hφ : Continuous φ) :
    Integrable φ μ :=
  hφ.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)

/-- The data of the variance with the bounds of `R`. -/
structure VarianceData (μ : Measure X) (R : X → ℝ) (C lo hi : ℝ) : Prop where
  cont : Continuous R
  lo_nonneg : 0 ≤ lo
  lo_le_hi : lo ≤ hi
  hi_lt : hi < C
  lower : ∀ x, lo ≤ R x
  upper : ∀ x, R x ≤ hi
  area_pos : 0 < ∫ x, Real.sqrt (C - R x) ∂μ

variable {R : X → ℝ} {C lo hi : ℝ}

namespace VarianceData

omit [CompactSpace X] [OpensMeasurableSpace X] [IsFiniteMeasureOnCompacts μ] in
theorem gap_pos (hd : VarianceData μ R C lo hi) (x : X) : 0 < C - R x := by
  have := hd.upper x
  have := hd.hi_lt
  linarith

omit [CompactSpace X] [OpensMeasurableSpace X] [IsFiniteMeasureOnCompacts μ] in
theorem sqrt_pos (hd : VarianceData μ R C lo hi) (x : X) : 0 < Real.sqrt (C - R x) :=
  Real.sqrt_pos.mpr (hd.gap_pos x)

omit [CompactSpace X] [OpensMeasurableSpace X] [IsFiniteMeasureOnCompacts μ] in
theorem cn (hd : VarianceData μ R C lo hi) : Continuous (fun x => Real.sqrt (C - R x)) :=
  (continuous_const.sub hd.cont).sqrt

omit [CompactSpace X] [OpensMeasurableSpace X] [IsFiniteMeasureOnCompacts μ] in
theorem cw (hd : VarianceData μ R C lo hi) :
    Continuous (fun x => (Real.sqrt (C - R x))⁻¹) :=
  hd.cn.inv₀ (fun x => (hd.sqrt_pos x).ne')

/-- The weighted mean lies in `[lo, hi]`. -/
theorem mean_mem (hd : VarianceData μ R C lo hi) :
    lo ≤ (∫ x, R x * Real.sqrt (C - R x) ∂μ) / ∫ x, Real.sqrt (C - R x) ∂μ ∧
      (∫ x, R x * Real.sqrt (C - R x) ∂μ) / ∫ x, Real.sqrt (C - R x) ∂μ ≤ hi := by
  have hn := cont_integrable (μ := μ) hd.cn
  have hrn : Integrable (fun x => R x * Real.sqrt (C - R x)) μ :=
    cont_integrable (hd.cont.mul hd.cn)
  have h1 : lo * ∫ x, Real.sqrt (C - R x) ∂μ ≤ ∫ x, R x * Real.sqrt (C - R x) ∂μ := by
    rw [← integral_const_mul]
    exact integral_mono (hn.const_mul lo) hrn
      (fun x => mul_le_mul_of_nonneg_right (hd.lower x) (Real.sqrt_nonneg _))
  have h2 : ∫ x, R x * Real.sqrt (C - R x) ∂μ ≤ hi * ∫ x, Real.sqrt (C - R x) ∂μ := by
    rw [← integral_const_mul]
    exact integral_mono hrn (hn.const_mul hi)
      (fun x => mul_le_mul_of_nonneg_right (hd.upper x) (Real.sqrt_nonneg _))
  constructor
  · rw [le_div_iff₀ hd.area_pos]
    linarith
  · rw [div_le_iff₀ hd.area_pos]
    linarith

end VarianceData

section Bounds
variable (hd : VarianceData μ R C lo hi)
include hd

/-- `∫ (R - m) n = 0` for the weighted mean. -/
theorem deviation_integral_zero :
    ∫ x, (R x - (∫ y, R y * Real.sqrt (C - R y) ∂μ) / ∫ y, Real.sqrt (C - R y) ∂μ) *
      Real.sqrt (C - R x) ∂μ = 0 := by
  have hn := cont_integrable (μ := μ) hd.cn
  have hrn : Integrable (fun x => R x * Real.sqrt (C - R x)) μ :=
    cont_integrable (hd.cont.mul hd.cn)
  have e : (fun x => (R x - (∫ y, R y * Real.sqrt (C - R y) ∂μ) /
      ∫ y, Real.sqrt (C - R y) ∂μ) * Real.sqrt (C - R x)) =
      fun x => R x * Real.sqrt (C - R x) + (-((∫ y, R y * Real.sqrt (C - R y) ∂μ) /
        ∫ y, Real.sqrt (C - R y) ∂μ)) * Real.sqrt (C - R x) := by
    funext x
    ring
  rw [e, integral_add hrn (hn.const_mul _), integral_const_mul]
  field_simp [hd.area_pos.ne']
  ring

/-- `0 ≤ ∫ (R - m) w ≤ V / (C - hi)²`. -/
theorem deviation_weight_integral_bounds :
    0 ≤ ∫ x, (R x - (∫ y, R y * Real.sqrt (C - R y) ∂μ) / ∫ y, Real.sqrt (C - R y) ∂μ) *
        (Real.sqrt (C - R x))⁻¹ ∂μ ∧
      ∫ x, (R x - (∫ y, R y * Real.sqrt (C - R y) ∂μ) / ∫ y, Real.sqrt (C - R y) ∂μ) *
          (Real.sqrt (C - R x))⁻¹ ∂μ ≤
        (∫ x, (R x - (∫ y, R y * Real.sqrt (C - R y) ∂μ) / ∫ y, Real.sqrt (C - R y) ∂μ) ^ 2 *
          Real.sqrt (C - R x) ∂μ) / ((C - hi) * (C - hi)) := by
  set m := (∫ y, R y * Real.sqrt (C - R y) ∂μ) / ∫ y, Real.sqrt (C - R y) ∂μ with hm
  obtain ⟨hm1, hm2⟩ := hd.mean_mem
  rw [← hm] at hm1 hm2
  have hCm : 0 < C - m := by have := hd.hi_lt; linarith
  have hChi : 0 < C - hi := by have := hd.hi_lt; linarith
  -- pointwise decomposition
  have hpt (x : X) : (R x - m) * (Real.sqrt (C - R x))⁻¹ =
      (R x - m) ^ 2 * Real.sqrt (C - R x) / ((C - R x) * (C - m)) +
        (R x - m) * Real.sqrt (C - R x) / (C - m) := by
    have hs := hd.sqrt_pos x
    have hss := Real.mul_self_sqrt (hd.gap_pos x).le
    have hg := hd.gap_pos x
    have hinv : (Real.sqrt (C - R x))⁻¹ = Real.sqrt (C - R x) / (C - R x) := by
      rw [eq_div_iff hg.ne']
      have e : (Real.sqrt (C - R x))⁻¹ * (C - R x) =
          (Real.sqrt (C - R x))⁻¹ * (Real.sqrt (C - R x) * Real.sqrt (C - R x)) := by
        rw [hss]
      rw [e]
      exact inv_mul_cancel_left₀ hs.ne' _
    rw [hinv]
    have hgne := hg.ne'
    have hCmne := hCm.ne'
    field_simp
    ring
  have i1 : Integrable (fun x => (R x - m) ^ 2 * Real.sqrt (C - R x) / ((C - R x) * (C - m)))
      μ := cont_integrable (((hd.cont.sub continuous_const).pow 2).mul hd.cn |>.div
        ((continuous_const.sub hd.cont).mul continuous_const)
        (fun x => (mul_pos (hd.gap_pos x) hCm).ne'))
  have i2 : Integrable (fun x => (R x - m) * Real.sqrt (C - R x) / (C - m)) μ :=
    cont_integrable (((hd.cont.sub continuous_const).mul hd.cn).div_const _)
  have hsplit : ∫ x, (R x - m) * (Real.sqrt (C - R x))⁻¹ ∂μ =
      ∫ x, (R x - m) ^ 2 * Real.sqrt (C - R x) / ((C - R x) * (C - m)) ∂μ := by
    rw [integral_congr_ae (Filter.Eventually.of_forall hpt), integral_add i1 i2]
    have h0 : ∫ x, (R x - m) * Real.sqrt (C - R x) / (C - m) ∂μ = 0 := by
      rw [integral_div, deviation_integral_zero hd, zero_div]
    rw [h0, add_zero]
  rw [hsplit]
  constructor
  · refine integral_nonneg (fun x => ?_)
    exact div_nonneg (mul_nonneg (sq_nonneg _) (Real.sqrt_nonneg _))
      (mul_pos (hd.gap_pos x) hCm).le
  · rw [div_eq_mul_inv _ ((C - hi) * (C - hi)), ← integral_mul_const]
    refine integral_mono i1 (cont_integrable ((((hd.cont.sub continuous_const).pow 2).mul
      hd.cn).mul continuous_const)) (fun x => ?_)
    have hg := hd.gap_pos x
    have hle : (C - hi) * (C - hi) ≤ (C - R x) * (C - m) := by
      have h1 : C - hi ≤ C - R x := by have := hd.upper x; linarith
      have h2 : C - hi ≤ C - m := by linarith
      exact mul_le_mul h1 h2 hChi.le hg.le
    have hnum : 0 ≤ (R x - m) ^ 2 * Real.sqrt (C - R x) :=
      mul_nonneg (sq_nonneg _) (Real.sqrt_nonneg _)
    rw [← div_eq_mul_inv]
    exact div_le_div_of_nonneg_left hnum (mul_pos hChi hChi) hle

/-- `∫ (R - m)² w ≤ V / (C - hi)`. -/
theorem sq_deviation_weight_integral_le :
    ∫ x, (R x - (∫ y, R y * Real.sqrt (C - R y) ∂μ) / ∫ y, Real.sqrt (C - R y) ∂μ) ^ 2 *
        (Real.sqrt (C - R x))⁻¹ ∂μ ≤
      (∫ x, (R x - (∫ y, R y * Real.sqrt (C - R y) ∂μ) / ∫ y, Real.sqrt (C - R y) ∂μ) ^ 2 *
        Real.sqrt (C - R x) ∂μ) / (C - hi) := by
  set m := (∫ y, R y * Real.sqrt (C - R y) ∂μ) / ∫ y, Real.sqrt (C - R y) ∂μ with hm
  have hChi : 0 < C - hi := by have := hd.hi_lt; linarith
  rw [div_eq_mul_inv, ← integral_mul_const]
  refine integral_mono (cont_integrable (((hd.cont.sub continuous_const).pow 2).mul hd.cw))
    (cont_integrable ((((hd.cont.sub continuous_const).pow 2).mul hd.cn).mul continuous_const))
    (fun x => ?_)
  have hs := hd.sqrt_pos x
  have hss := Real.mul_self_sqrt (hd.gap_pos x).le
  have hw : (Real.sqrt (C - R x))⁻¹ ≤ Real.sqrt (C - R x) * (C - hi)⁻¹ := by
    rw [inv_le_iff_one_le_mul₀' hs, ← mul_assoc, hss]
    rw [← div_eq_mul_inv, one_le_div hChi]
    have := hd.upper x
    linarith
  calc (R x - m) ^ 2 * (Real.sqrt (C - R x))⁻¹
      ≤ (R x - m) ^ 2 * (Real.sqrt (C - R x) * (C - hi)⁻¹) :=
        mul_le_mul_of_nonneg_left hw (sq_nonneg _)
    _ = (R x - m) ^ 2 * Real.sqrt (C - R x) * (C - hi)⁻¹ := by ring

/-- `∫ w ≤ A / (C - hi)`. -/
theorem weight_integral_le :
    ∫ x, (Real.sqrt (C - R x))⁻¹ ∂μ ≤ (∫ x, Real.sqrt (C - R x) ∂μ) / (C - hi) := by
  have hChi : 0 < C - hi := by have := hd.hi_lt; linarith
  rw [div_eq_mul_inv, ← integral_mul_const]
  refine integral_mono (cont_integrable hd.cw) (cont_integrable (hd.cn.mul continuous_const))
    (fun x => ?_)
  have hs := hd.sqrt_pos x
  have hss := Real.mul_self_sqrt (hd.gap_pos x).le
  change (Real.sqrt (C - R x))⁻¹ ≤ Real.sqrt (C - R x) * (C - hi)⁻¹
  rw [inv_le_iff_one_le_mul₀' hs, ← mul_assoc, hss]
  rw [← div_eq_mul_inv, one_le_div hChi]
  have := hd.upper x
  linarith

/-- The gradient term: `∫ (2 w + (R - m) w³) N ≥ (2 - (hi - lo) / (C - hi)) ∫ w N`. -/
theorem gradient_term_lower {N : X → ℝ} (hN : Continuous N) (hN0 : ∀ x, 0 ≤ N x) :
    (2 - (hi - lo) / (C - hi)) * ∫ x, (Real.sqrt (C - R x))⁻¹ * N x ∂μ ≤
      ∫ x, (2 * (Real.sqrt (C - R x))⁻¹ +
          (R x - (∫ y, R y * Real.sqrt (C - R y) ∂μ) / ∫ y, Real.sqrt (C - R y) ∂μ) *
            (Real.sqrt (C - R x))⁻¹ ^ 3) * N x ∂μ := by
  set m := (∫ y, R y * Real.sqrt (C - R y) ∂μ) / ∫ y, Real.sqrt (C - R y) ∂μ with hm
  obtain ⟨hm1, hm2⟩ := hd.mean_mem
  rw [← hm] at hm1 hm2
  have hChi : 0 < C - hi := by have := hd.hi_lt; linarith
  rw [← integral_const_mul]
  refine integral_mono (cont_integrable (continuous_const.mul (hd.cw.mul hN)))
    (cont_integrable (((continuous_const.mul hd.cw).add
      ((hd.cont.sub continuous_const).mul (hd.cw.pow 3))).mul hN)) (fun x => ?_)
  have hs := hd.sqrt_pos x
  have hss := Real.mul_self_sqrt (hd.gap_pos x).le
  set w := (Real.sqrt (C - R x))⁻¹ with hwdef
  have hw0 : 0 < w := inv_pos.mpr hs
  have hww : w * w ≤ (C - hi)⁻¹ := by
    rw [hwdef, ← mul_inv, hss]
    exact inv_anti₀ hChi (by have := hd.upper x; linarith)
  have hdev : |R x - m| ≤ hi - lo := by
    rw [abs_le]
    constructor <;> linarith [hd.lower x, hd.upper x]
  have hkey : -((hi - lo) / (C - hi)) * w ≤ (R x - m) * w ^ 3 := by
    have h1 : |(R x - m) * (w * w)| ≤ (hi - lo) * (C - hi)⁻¹ := by
      rw [abs_mul, abs_of_pos (mul_pos hw0 hw0)]
      exact mul_le_mul hdev hww (mul_pos hw0 hw0).le (le_trans (abs_nonneg _) hdev)
    have h2 := neg_abs_le ((R x - m) * (w * w))
    have h3 : -((hi - lo) * (C - hi)⁻¹) * w ≤ (R x - m) * (w * w) * w :=
      mul_le_mul_of_nonneg_right (by linarith) hw0.le
    calc -((hi - lo) / (C - hi)) * w = -((hi - lo) * (C - hi)⁻¹) * w := by ring
      _ ≤ (R x - m) * (w * w) * w := h3
      _ = (R x - m) * w ^ 3 := by ring
  have := mul_le_mul_of_nonneg_right hkey (hN0 x)
  nlinarith [hN0 x]

/-- The curvature term:
`∫ (R (R - m)² - 2 (R - m) R²) w ≥ -(2 m² / (C - hi)² + (3 m + (hi - lo)) / (C - hi)) V`. -/
theorem curvature_term_lower :
    -((2 * ((∫ y, R y * Real.sqrt (C - R y) ∂μ) / ∫ y, Real.sqrt (C - R y) ∂μ) ^ 2 /
          ((C - hi) * (C - hi)) +
        (3 * ((∫ y, R y * Real.sqrt (C - R y) ∂μ) / ∫ y, Real.sqrt (C - R y) ∂μ) +
          (hi - lo)) / (C - hi)) *
      ∫ x, (R x - (∫ y, R y * Real.sqrt (C - R y) ∂μ) / ∫ y, Real.sqrt (C - R y) ∂μ) ^ 2 *
        Real.sqrt (C - R x) ∂μ) ≤
      ∫ x, (R x * (R x - (∫ y, R y * Real.sqrt (C - R y) ∂μ) / ∫ y, Real.sqrt (C - R y) ∂μ) ^ 2 -
          2 * (R x - (∫ y, R y * Real.sqrt (C - R y) ∂μ) / ∫ y, Real.sqrt (C - R y) ∂μ) *
            R x ^ 2) * (Real.sqrt (C - R x))⁻¹ ∂μ := by
  have h1 := deviation_weight_integral_bounds hd
  have h2 := sq_deviation_weight_integral_le hd
  set m := (∫ y, R y * Real.sqrt (C - R y) ∂μ) / ∫ y, Real.sqrt (C - R y) ∂μ with hm
  set V := ∫ x, (R x - m) ^ 2 * Real.sqrt (C - R x) ∂μ with hV
  obtain ⟨hm1, hm2⟩ := hd.mean_mem
  rw [← hm] at hm1 hm2
  have hm0 : 0 ≤ m := le_trans hd.lo_nonneg hm1
  have hChi : 0 < C - hi := by have := hd.hi_lt; linarith
  have hV0 : 0 ≤ V := integral_nonneg (fun x => mul_nonneg (sq_nonneg _) (Real.sqrt_nonneg _))
  set I1 := ∫ x, (R x - m) * (Real.sqrt (C - R x))⁻¹ ∂μ with hI1
  set I2 := ∫ x, (R x - m) ^ 2 * (Real.sqrt (C - R x))⁻¹ ∂μ with hI2
  have i1 : Integrable (fun x => (R x - m) * (Real.sqrt (C - R x))⁻¹) μ :=
    cont_integrable ((hd.cont.sub continuous_const).mul hd.cw)
  have i2 : Integrable (fun x => (R x - m) ^ 2 * (Real.sqrt (C - R x))⁻¹) μ :=
    cont_integrable (((hd.cont.sub continuous_const).pow 2).mul hd.cw)
  have i3 : Integrable (fun x => (R x - m) ^ 3 * (Real.sqrt (C - R x))⁻¹) μ :=
    cont_integrable (((hd.cont.sub continuous_const).pow 3).mul hd.cw)
  -- the cubic term
  have h3 : -((hi - lo) * I2) ≤ -∫ x, (R x - m) ^ 3 * (Real.sqrt (C - R x))⁻¹ ∂μ := by
    rw [neg_le_neg_iff, hI2, ← integral_const_mul]
    refine integral_mono i3 (i2.const_mul _) (fun x => ?_)
    have hw0 : 0 ≤ (Real.sqrt (C - R x))⁻¹ := inv_nonneg.mpr (Real.sqrt_nonneg _)
    have hdev : |R x - m| ≤ hi - lo := by
      rw [abs_le]
      constructor <;> linarith [hd.lower x, hd.upper x]
    have hc : (R x - m) ^ 3 ≤ (hi - lo) * (R x - m) ^ 2 := by
      have e : (R x - m) ^ 3 = (R x - m) * (R x - m) ^ 2 := by ring
      rw [e]
      exact mul_le_mul_of_nonneg_right ((le_abs_self _).trans hdev) (sq_nonneg _)
    change (R x - m) ^ 3 * (Real.sqrt (C - R x))⁻¹ ≤
      (hi - lo) * ((R x - m) ^ 2 * (Real.sqrt (C - R x))⁻¹)
    rw [← mul_assoc]
    exact mul_le_mul_of_nonneg_right hc hw0
  -- the decomposition
  have hdec : ∫ x, (R x * (R x - m) ^ 2 - 2 * (R x - m) * R x ^ 2) *
      (Real.sqrt (C - R x))⁻¹ ∂μ =
      (-(2 * m ^ 2)) * I1 + (-(3 * m)) * I2 +
        -∫ x, (R x - m) ^ 3 * (Real.sqrt (C - R x))⁻¹ ∂μ := by
    have e : (fun x => (R x * (R x - m) ^ 2 - 2 * (R x - m) * R x ^ 2) *
        (Real.sqrt (C - R x))⁻¹) =
        fun x => (-(2 * m ^ 2)) * ((R x - m) * (Real.sqrt (C - R x))⁻¹) +
          (-(3 * m)) * ((R x - m) ^ 2 * (Real.sqrt (C - R x))⁻¹) +
          (-1) * ((R x - m) ^ 3 * (Real.sqrt (C - R x))⁻¹) := by
      funext x
      ring
    have hs12 : Integrable (fun x => (-(2 * m ^ 2)) * ((R x - m) * (Real.sqrt (C - R x))⁻¹) +
        (-(3 * m)) * ((R x - m) ^ 2 * (Real.sqrt (C - R x))⁻¹)) μ :=
      (i1.const_mul _).add (i2.const_mul _)
    rw [e, integral_add hs12 (i3.const_mul _), integral_add (i1.const_mul _) (i2.const_mul _),
      integral_const_mul, integral_const_mul, integral_const_mul]
    ring
  rw [hdec]
  have hI1le : I1 ≤ V / ((C - hi) * (C - hi)) := h1.2
  have hI2le : I2 ≤ V / (C - hi) := h2
  have hI20 : 0 ≤ I2 := integral_nonneg (fun x => mul_nonneg (sq_nonneg _)
    (inv_nonneg.mpr (Real.sqrt_nonneg _)))
  have hhl : 0 ≤ hi - lo := by linarith
  have t1 : -(2 * m ^ 2) * (V / ((C - hi) * (C - hi))) ≤ -(2 * m ^ 2) * I1 :=
    mul_le_mul_of_nonpos_left hI1le (by nlinarith)
  have t2 : -(3 * m) * (V / (C - hi)) ≤ -(3 * m) * I2 :=
    mul_le_mul_of_nonpos_left hI2le (by linarith)
  have t3 : -((hi - lo) * (V / (C - hi))) ≤ -((hi - lo) * I2) := by
    have := mul_le_mul_of_nonneg_left hI2le hhl
    linarith
  have e2 : -((2 * m ^ 2 / ((C - hi) * (C - hi)) + (3 * m + (hi - lo)) / (C - hi)) * V) =
      -(2 * m ^ 2) * (V / ((C - hi) * (C - hi))) + -(3 * m) * (V / (C - hi)) +
        -((hi - lo) * (V / (C - hi))) := by
    field_simp
    ring
  rw [e2]
  linarith

/-- The error term: `2 K ∫ |R - m| R² √R w ≤ K η V / (C - hi) + (K / η) hi⁵ A / (C - hi)`. -/
theorem error_term_upper {K η : ℝ} (hK : 0 ≤ K) (hη : 0 < η) :
    2 * K * ∫ x, |R x - (∫ y, R y * Real.sqrt (C - R y) ∂μ) / ∫ y, Real.sqrt (C - R y) ∂μ| *
        (R x ^ 2 * Real.sqrt (R x)) * (Real.sqrt (C - R x))⁻¹ ∂μ ≤
      K * η * ((∫ x, (R x - (∫ y, R y * Real.sqrt (C - R y) ∂μ) /
          ∫ y, Real.sqrt (C - R y) ∂μ) ^ 2 * Real.sqrt (C - R x) ∂μ) / (C - hi)) +
        K / η * hi ^ 5 * ((∫ x, Real.sqrt (C - R x) ∂μ) / (C - hi)) := by
  have h2 := sq_deviation_weight_integral_le hd
  have h3 := weight_integral_le hd
  set m := (∫ y, R y * Real.sqrt (C - R y) ∂μ) / ∫ y, Real.sqrt (C - R y) ∂μ with hm
  have hR0 (x : X) : 0 ≤ R x := le_trans hd.lo_nonneg (hd.lower x)
  have i0 : Integrable (fun x => |R x - m| * (R x ^ 2 * Real.sqrt (R x)) *
      (Real.sqrt (C - R x))⁻¹) μ :=
    cont_integrable ((((hd.cont.sub continuous_const).abs).mul
      ((hd.cont.pow 2).mul hd.cont.sqrt)).mul hd.cw)
  have i2 : Integrable (fun x => (R x - m) ^ 2 * (Real.sqrt (C - R x))⁻¹) μ :=
    cont_integrable (((hd.cont.sub continuous_const).pow 2).mul hd.cw)
  have iw : Integrable (fun x => (Real.sqrt (C - R x))⁻¹) μ := cont_integrable hd.cw
  have hpt : ∫ x, |R x - m| * (R x ^ 2 * Real.sqrt (R x)) * (Real.sqrt (C - R x))⁻¹ ∂μ ≤
      ∫ x, (η / 2 * ((R x - m) ^ 2 * (Real.sqrt (C - R x))⁻¹) +
        hi ^ 5 / (2 * η) * (Real.sqrt (C - R x))⁻¹) ∂μ := by
    refine integral_mono i0 ((i2.const_mul _).add (iw.const_mul _)) (fun x => ?_)
    have hw0 : 0 ≤ (Real.sqrt (C - R x))⁻¹ := inv_nonneg.mpr (Real.sqrt_nonneg _)
    have hB2 : (R x ^ 2 * Real.sqrt (R x)) ^ 2 ≤ hi ^ 5 := by
      have hs := Real.sq_sqrt (hR0 x)
      have e : (R x ^ 2 * Real.sqrt (R x)) ^ 2 = R x ^ 5 := by
        rw [mul_pow, hs]
        ring
      rw [e]
      exact pow_le_pow_left₀ (hR0 x) (hd.upper x) 5
    have hyoung : |R x - m| * (R x ^ 2 * Real.sqrt (R x)) ≤
        η / 2 * (R x - m) ^ 2 + hi ^ 5 / (2 * η) := by
      have hsq := sq_abs (R x - m)
      have h0 : 0 ≤ (η * |R x - m| - R x ^ 2 * Real.sqrt (R x)) ^ 2 := sq_nonneg _
      have e : η / 2 * (R x - m) ^ 2 + hi ^ 5 / (2 * η) -
          |R x - m| * (R x ^ 2 * Real.sqrt (R x)) =
          ((η * |R x - m| - R x ^ 2 * Real.sqrt (R x)) ^ 2 +
            (hi ^ 5 - (R x ^ 2 * Real.sqrt (R x)) ^ 2)) / (2 * η) := by
        rw [← hsq]
        field_simp
        ring
      have hnum : 0 ≤ ((η * |R x - m| - R x ^ 2 * Real.sqrt (R x)) ^ 2 +
          (hi ^ 5 - (R x ^ 2 * Real.sqrt (R x)) ^ 2)) / (2 * η) :=
        div_nonneg (by linarith) (by linarith)
      linarith
    have := mul_le_mul_of_nonneg_right hyoung hw0
    calc |R x - m| * (R x ^ 2 * Real.sqrt (R x)) * (Real.sqrt (C - R x))⁻¹
        ≤ (η / 2 * (R x - m) ^ 2 + hi ^ 5 / (2 * η)) * (Real.sqrt (C - R x))⁻¹ := this
      _ = η / 2 * ((R x - m) ^ 2 * (Real.sqrt (C - R x))⁻¹) +
          hi ^ 5 / (2 * η) * (Real.sqrt (C - R x))⁻¹ := by ring
  rw [integral_add (i2.const_mul _) (iw.const_mul _), integral_const_mul,
    integral_const_mul] at hpt
  have hhi5 : 0 ≤ hi ^ 5 := pow_nonneg (le_trans hd.lo_nonneg hd.lo_le_hi) 5
  have hKη : 0 ≤ K * η := mul_nonneg hK hη.le
  have hKh : 0 ≤ K / η * hi ^ 5 := mul_nonneg (div_nonneg hK hη.le) hhi5
  calc 2 * K * ∫ x, |R x - m| * (R x ^ 2 * Real.sqrt (R x)) * (Real.sqrt (C - R x))⁻¹ ∂μ
      ≤ 2 * K * (η / 2 * (∫ x, (R x - m) ^ 2 * (Real.sqrt (C - R x))⁻¹ ∂μ) +
          hi ^ 5 / (2 * η) * ∫ x, (Real.sqrt (C - R x))⁻¹ ∂μ) :=
        mul_le_mul_of_nonneg_left hpt (by positivity)
    _ = K * η * (∫ x, (R x - m) ^ 2 * (Real.sqrt (C - R x))⁻¹ ∂μ) +
          K / η * hi ^ 5 * ∫ x, (Real.sqrt (C - R x))⁻¹ ∂μ := by
        field_simp
    _ ≤ _ := add_le_add (mul_le_mul_of_nonneg_left h2 hKη) (mul_le_mul_of_nonneg_left h3 hKh)

end Bounds

end BryantVerification.LevelGeometry
