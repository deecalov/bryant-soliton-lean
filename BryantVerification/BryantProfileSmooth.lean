import BryantVerification.BryantProfileStrict
import BryantVerification.BryantODE

/-!
# Smoothness of the profile on the positive ray

The regular equation raises the differentiability order of both components
simultaneously. No regularity of an arbitrary extension to negative arguments
is asserted. In the pinned Mathlib, `∞` denotes smoothness and `ω` analyticity.
-/

namespace BryantVerification

open Set
open scoped ContDiff

theorem NormalizedBryantProfile.slope_hasDerivAt {n : ℝ} {h p : ℝ → ℝ}
    (hp : NormalizedBryantProfile n h p) {t : ℝ} (ht : 0 < t) :
    HasDerivAt p (bryantAcceleration n t (h t) (p t)) t := by
  obtain ⟨q, hq, heq⟩ := hp.2.2.2.2.2.2.1 t ht
  have hden : 2 * t ^ 2 * h t ≠ 0 := by
    exact mul_ne_zero (mul_ne_zero (by norm_num) (pow_ne_zero 2 ht.ne'))
      (hp.height_pos ht.le).ne'
  have hval : q = bryantAcceleration n t (h t) (p t) := by
    apply (eq_div_iff hden).mpr
    unfold familyResidual at heq
    linarith
  exact hq.congr_deriv hval

/-- Every finite differentiability order, obtained by induction in the ODE. -/
theorem NormalizedBryantProfile.contDiffOn_nat {n : ℝ} {h p : ℝ → ℝ}
    (hp : NormalizedBryantProfile n h p) (k : ℕ) :
    ContDiffOn ℝ k h (Ioi 0) ∧ ContDiffOn ℝ k p (Ioi 0) := by
  have hd : ∀ t ∈ Ioi (0 : ℝ), HasDerivAt h (p t) t := hp.2.2.2.2.2.1
  have pd : ∀ t ∈ Ioi (0 : ℝ),
      HasDerivAt p (bryantAcceleration n t (h t) (p t)) t :=
    fun _ ht => hp.slope_hasDerivAt ht
  induction k with
  | zero =>
      simp only [Nat.cast_zero, contDiffOn_zero]
      exact ⟨fun t ht => (hd t ht).continuousAt.continuousWithinAt,
        fun t ht => (pd t ht).continuousAt.continuousWithinAt⟩
  | succ k ih =>
      have hacc : ContDiffOn ℝ k
          (fun t => bryantAcceleration n t (h t) (p t)) (Ioi 0) := by
        unfold bryantAcceleration
        exact (((contDiffOn_const.mul ih.1).mul (ih.1.sub contDiffOn_const)).add
          ((contDiffOn_id.mul ih.2).mul
            ((contDiffOn_id.mul ih.2).sub contDiffOn_const))).div
          ((contDiffOn_const.mul (contDiffOn_id.pow 2)).mul ih.1)
          (fun t ht => mul_ne_zero (mul_ne_zero (by norm_num) (pow_ne_zero 2 ht.ne'))
            (hp.height_pos ht.le).ne')
      constructor
      · rw [Nat.cast_add, Nat.cast_one, contDiffOn_succ_iff_deriv_of_isOpen isOpen_Ioi]
        exact ⟨fun t ht => (hd t ht).differentiableAt.differentiableWithinAt,
          by simp, ih.2.congr (fun t ht => (hd t ht).deriv)⟩
      · rw [Nat.cast_add, Nat.cast_one, contDiffOn_succ_iff_deriv_of_isOpen isOpen_Ioi]
        exact ⟨fun t ht => (pd t ht).differentiableAt.differentiableWithinAt,
          by simp, hacc.congr (fun t ht => (pd t ht).deriv)⟩

/-- Both profile components are smooth wherever the radial ODE is regular. -/
theorem NormalizedBryantProfile.contDiffOn {n : ℝ} {h p : ℝ → ℝ}
    (hp : NormalizedBryantProfile n h p) :
    ContDiffOn ℝ ∞ h (Ioi 0) ∧ ContDiffOn ℝ ∞ p (Ioi 0) := by
  exact ⟨contDiffOn_infty.mpr (fun k => (hp.contDiffOn_nat k).1),
    contDiffOn_infty.mpr (fun k => (hp.contDiffOn_nat k).2)⟩

end BryantVerification
