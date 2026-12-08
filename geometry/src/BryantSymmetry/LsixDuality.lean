import BryantSymmetry.SixDualTest
import Mathlib.Analysis.InnerProductSpace.Adjoint

noncomputable section
open MeasureTheory Set Filter Real
open scoped ENNReal
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
variable {X : Type*} [MeasurableSpace X] {mu : Measure X}

theorem ennreal_sixth_root_cancel {E C : ℝ≥0∞} (hfin : E ≠ ⊤)
    (h : E ≤ C * E ^ (5 / 6 : ℝ)) : E ^ (1 / 6 : ℝ) ≤ C := by
  by_cases h0 : E = 0
  · simp [h0]
  have hdecomp : E ^ (1 / 6 : ℝ) * E ^ (5 / 6 : ℝ) = E := by
    rw [← ENNReal.rpow_add _ _ h0 hfin]
    norm_num
  apply (ENNReal.mul_le_mul_iff_left
    (ne_of_gt (ENNReal.rpow_pos (pos_iff_ne_zero.mpr h0) hfin))
    (ENNReal.rpow_ne_top_of_nonneg (y := (5 / 6 : ℝ)) (by norm_num) hfin)).mp
  rw [hdecomp]
  exact h

theorem sixMomentTrunc_iSup (g : Lp ℂ 2 mu) :
    (∫⁻ x, ENNReal.ofReal (‖g x‖ ^ 6) ∂mu) = ⨆ n : ℕ, sixMomentTrunc g n := by
  classical
  let q (n : ℕ) : X → ℝ≥0∞ := {x | ‖g x‖ ≤ n}.indicator
    (fun x => ENNReal.ofReal (‖g x‖ ^ 6))
  have hq (n : ℕ) : Measurable (q n) :=
    ((Lp.stronglyMeasurable g).measurable.norm.pow_const 6).ennreal_ofReal.indicator
      (measurableSet_le (Lp.stronglyMeasurable g).measurable.norm measurable_const)
  have hmono : Monotone q := by
    intro n m hnm x
    by_cases hx : ‖g x‖ ≤ n
    · have hm : ‖g x‖ ≤ m := hx.trans (by exact_mod_cast hnm)
      simp [q, hx, hm]
    · simp [q, hx]
  have he (x : X) : ENNReal.ofReal (‖g x‖ ^ 6) = ⨆ n, q n x := by
    apply le_antisymm
    · obtain ⟨n, hn⟩ := exists_nat_gt ‖g x‖
      exact le_iSup_of_le n (by simp [q, hn.le])
    · apply iSup_le
      intro n
      by_cases hx : ‖g x‖ ≤ n <;> simp [q, hx]
  simp_rw [he]
  rw [lintegral_iSup hq hmono]
  congr 1
  funext n
  exact lintegral_indicator (measurableSet_le (Lp.stronglyMeasurable g).measurable.norm measurable_const) _

/-- Actual L6 duality from an L(6/5) estimate for the Hilbert adjoint.
The testing sequence is constructed from amplitude truncations of T f. -/
theorem L2_operator_Lsix_duality (T : Lp ℂ 2 mu →L[ℂ] Lp ℂ 2 mu) (K : ℝ)
    (hAdj : ∀ g : Lp ℂ 2 mu,
      eLpNorm (fun x => T.adjoint g x) ((6 : ℝ≥0∞) / 5) mu ≤
        ENNReal.ofReal K * eLpNorm (fun x => g x) ((6 : ℝ≥0∞) / 5) mu)
    (f : Lp ℂ 2 mu) :
    eLpNorm (fun x => T f x) 6 mu ≤ ENNReal.ofReal K * eLpNorm (fun x => f x) 6 mu := by
  let C : ℝ≥0∞ := ENNReal.ofReal K * eLpNorm (fun x => f x) 6 mu
  have hn (n : ℕ) : sixMomentTrunc (T f) n ≤ C ^ (6 : ℝ) := by
    obtain ⟨hfin, H, hpair, hnorm⟩ := exists_six_dual_test (T f) (R := n) (by positivity)
    have h : sixMomentTrunc (T f) n ≤ C * sixMomentTrunc (T f) n ^ (5 / 6 : ℝ) := by
      nth_rw 1 [← hpair]
      rw [← ContinuousLinearMap.adjoint_inner_right]
      calc
        _ ≤ eLpNorm (fun x => f x) 6 mu *
            eLpNorm (fun x => T.adjoint H x) ((6 : ℝ≥0∞) / 5) mu := L2_pairing_holder_six f _
        _ ≤ eLpNorm (fun x => f x) 6 mu *
            (ENNReal.ofReal K * eLpNorm (fun x => H x) ((6 : ℝ≥0∞) / 5) mu) := by
          gcongr
          exact hAdj H
        _ = _ := by rw [hnorm]; dsimp only [C]; ring
    have hr := ENNReal.rpow_le_rpow (ennreal_sixth_root_cancel hfin h) (by norm_num : (0 : ℝ) ≤ 6)
    simpa only [← ENNReal.rpow_mul, show (1 / 6 : ℝ) * 6 = 1 by norm_num,
      ENNReal.rpow_one] using hr
  have hmoment : (∫⁻ x, ENNReal.ofReal (‖T f x‖ ^ 6) ∂mu) ≤ C ^ (6 : ℝ) := by
    rw [sixMomentTrunc_iSup]
    exact iSup_le hn
  have hr := ENNReal.rpow_le_rpow hmoment (by norm_num : (0 : ℝ) ≤ 1 / 6)
  have he : ENNReal.ofReal (6 : ℝ) = 6 := by norm_num
  rw [← he, eLpNorm_real_moment _ (by norm_num : (0 : ℝ) < 6)]
  simpa only [Real.rpow_ofNat, he, ← ENNReal.rpow_mul,
    show (6 : ℝ) * (1 / 6) = 1 by norm_num, ENNReal.rpow_one] using hr

end BryantVerification.ParabolicLp
