import BryantVerification.RadialSmoothSlope
import BryantVerification.RadialSquaredRadiusRegularity

/-! # Regular squared-radius representatives of smooth even functions

The integral construction gives every finite order of two-sided regularity.
Only its values on the nonnegative half-line describe the original profile.
-/

namespace BryantVerification

open Set Filter MeasureTheory
open scoped Topology ContDiff

set_option backward.isDefEq.respectTransparency false

theorem deriv_even_odd {a : ℝ → ℝ} (ha : ContDiff ℝ ∞ a)
    (heven : ∀ r, a (-r) = a r) (r : ℝ) : deriv a (-r) = -deriv a r := by
  have hd := (ha.differentiable (by simp) (-r)).hasDerivAt.comp r (hasDerivAt_neg r)
  have heq : (fun t => a (-t)) = a := funext heven
  change HasDerivAt (fun t => a (-t)) (deriv a (-r) * (-1)) r at hd
  rw [heq] at hd
  have h := hd.unique (ha.differentiable (by simp) r).hasDerivAt
  linarith

theorem deriv_even_zero {a : ℝ → ℝ} (ha : ContDiff ℝ ∞ a)
    (heven : ∀ r, a (-r) = a r) : deriv a 0 = 0 := by
  have h := deriv_even_odd ha heven 0
  simp only [neg_zero] at h
  linarith

noncomputable def squareRadiusDerivative (a : ℝ → ℝ) (r : ℝ) : ℝ :=
  dslope (deriv a) 0 r / 2

theorem squareRadiusDerivative_contDiff {a : ℝ → ℝ} (ha : ContDiff ℝ ∞ a) :
    ContDiff ℝ ∞ (squareRadiusDerivative a) :=
  (contDiff_dslope_zero (contDiff_infty_iff_deriv.mp ha).2).div_const 2

theorem squareRadiusDerivative_even {a : ℝ → ℝ} (ha : ContDiff ℝ ∞ a)
    (heven : ∀ r, a (-r) = a r) (r : ℝ) :
    squareRadiusDerivative a (-r) = squareRadiusDerivative a r := by
  by_cases hr : r = 0
  · subst r; rw [neg_zero]
  · unfold squareRadiusDerivative
    rw [dslope_of_ne _ (neg_ne_zero.mpr hr), dslope_of_ne _ hr,
      slope_def_field, slope_def_field, deriv_even_zero ha heven,
      deriv_even_odd ha heven r]
    simp only [sub_zero]
    ring

theorem squaredRadiusCoefficient_hasDerivAt_even {a : ℝ → ℝ}
    (ha : ContDiff ℝ ∞ a) (heven : ∀ r, a (-r) = a r) {s : ℝ} (hs : 0 < s) :
    HasDerivAt (squaredRadiusCoefficient a)
      (squareRadiusDerivative a (Real.sqrt s)) s := by
  refine ((ha.differentiable (by simp) (Real.sqrt s)).hasDerivAt.comp s
    (Real.hasDerivAt_sqrt hs.ne')).congr_deriv ?_
  unfold squareRadiusDerivative
  rw [dslope_of_ne _ (Real.sqrt_pos.mpr hs).ne', slope_def_field, deriv_even_zero ha heven]
  simp only [sub_zero]
  ring

noncomputable def squareRadiusExtension : ℕ → (ℝ → ℝ) → ℝ → ℝ
  | 0, a, s => a (Real.sqrt s)
  | n + 1, a, s => a 0 + ∫ t in (0 : ℝ)..s, squareRadiusExtension n (squareRadiusDerivative a) t

theorem squareRadiusExtension_zero (n : ℕ) (a : ℝ → ℝ) :
    squareRadiusExtension n a 0 = a 0 := by
  cases n <;> simp [squareRadiusExtension]

theorem squareRadiusExtension_contDiff (n : ℕ) {a : ℝ → ℝ} (ha : ContDiff ℝ ∞ a) :
    ContDiff ℝ (n : ℕ) (squareRadiusExtension n a) := by
  induction n generalizing a with
  | zero =>
    rw [Nat.cast_zero, contDiff_zero]
    exact ha.continuous.comp Real.continuous_sqrt
  | succ n ih =>
    have hT := ih (squareRadiusDerivative_contDiff ha)
    have hd : ∀ s, HasDerivAt (squareRadiusExtension (n + 1) a)
        (squareRadiusExtension n (squareRadiusDerivative a) s) s := by
      intro s
      exact (intervalIntegral.integral_hasDerivAt_right
        (hT.continuous.intervalIntegrable 0 s)
        hT.continuous.aestronglyMeasurable.stronglyMeasurableAtFilter
        hT.continuous.continuousAt).const_add (a 0)
    have heq : deriv (squareRadiusExtension (n + 1) a) =
        squareRadiusExtension n (squareRadiusDerivative a) := funext fun s => (hd s).deriv
    simp only [Nat.cast_add, Nat.cast_one]
    rw [contDiff_succ_iff_deriv]
    exact ⟨fun s => (hd s).differentiableAt, by simp, heq ▸ hT⟩

theorem squareRadiusExtension_hasDerivAt (n : ℕ) {a : ℝ → ℝ}
    (ha : ContDiff ℝ ∞ a) (s : ℝ) :
    HasDerivAt (squareRadiusExtension (n + 1) a)
      (squareRadiusExtension n (squareRadiusDerivative a) s) s := by
  have hc := (squareRadiusExtension_contDiff n (squareRadiusDerivative_contDiff ha)).continuous
  exact (intervalIntegral.integral_hasDerivAt_right (hc.intervalIntegrable 0 s)
    hc.aestronglyMeasurable.stronglyMeasurableAtFilter hc.continuousAt).const_add (a 0)

theorem squareRadiusExtension_eq (n : ℕ) {a : ℝ → ℝ} (ha : ContDiff ℝ ∞ a)
    (heven : ∀ r, a (-r) = a r) {s : ℝ} (hs : 0 ≤ s) :
    squareRadiusExtension n a s = a (Real.sqrt s) := by
  induction n generalizing a s with
  | zero => rfl
  | succ n ih =>
    have hT := squareRadiusDerivative_contDiff ha
    have hc := (squareRadiusExtension_contDiff n hT).continuous
    have hd : ∀ t ∈ Ioo 0 s, HasDerivAt (squaredRadiusCoefficient a)
        (squareRadiusExtension n (squareRadiusDerivative a) t) t := by
      intro t ht
      rw [ih hT (squareRadiusDerivative_even ha heven) ht.1.le]
      exact squaredRadiusCoefficient_hasDerivAt_even ha heven ht.1
    have hi := intervalIntegral.integral_eq_sub_of_hasDerivAt_of_le hs
      (ha.continuous.comp Real.continuous_sqrt).continuousOn hd (hc.intervalIntegrable 0 s)
    simp only [Function.comp_apply, Real.sqrt_zero] at hi
    change a 0 + _ = _
    linarith

theorem squareRadiusExtension_deriv_zero (n : ℕ) {a : ℝ → ℝ} (ha : ContDiff ℝ ∞ a) :
    deriv (squareRadiusExtension (n + 1) a) 0 = deriv (deriv a) 0 / 2 := by
  rw [(squareRadiusExtension_hasDerivAt n ha 0).deriv, squareRadiusExtension_zero]
  simp only [squareRadiusDerivative, dslope_same]

theorem squaredRadiusCoefficient_contDiffOn_even {a : ℝ → ℝ} (ha : ContDiff ℝ ∞ a)
    (heven : ∀ r, a (-r) = a r) :
    ContDiffOn ℝ ∞ (squaredRadiusCoefficient a) (Ici 0) := by
  rw [contDiffOn_infty]
  intro n
  exact (squareRadiusExtension_contDiff n ha).contDiffOn.congr
    (fun s hs => (squareRadiusExtension_eq n ha heven hs).symm)

end BryantVerification
