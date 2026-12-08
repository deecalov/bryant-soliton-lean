import BryantSymmetry.WeakTypeElementary
import Mathlib.Analysis.SpecificLimits.Basic

noncomputable section
open MeasureTheory Set Filter Real
open scoped Topology ENNReal
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
variable {X : Type*} [MeasurableSpace X] {mu : Measure X}

theorem measure_norm_gt_L2_approx (a b : Lp ℂ 2 mu) (lam s : ℝ) (hgap : 0<lam-s) :
    mu {x | lam<‖b x‖}≤mu {x | s<‖a x‖}+ENNReal.ofReal (‖b-a‖^2/(lam-s)^2) := by
  have hs : ∀ᵐ x ∂mu, x ∈ {x | lam<‖b x‖} →
      x ∈ {x | s<‖a x‖} ∪ {x | lam-s<‖(b-a) x‖} := by
    filter_upwards [Lp.coeFn_sub b a] with x hx
    intro hb
    change lam<‖b x‖ at hb
    by_cases ha : s<‖a x‖
    · exact Or.inl ha
    · apply Or.inr
      change lam-s<‖(b-a) x‖
      change (b-a) x=b x-a x at hx
      rw [hx]
      have hh : ‖b x‖≤‖a x‖+‖b x-a x‖ := by
        have heq : b x=a x+(b x-a x) := by abel
        nth_rw 1 [heq]
        exact norm_add_le _ _
      linarith
  calc
    _ ≤ mu ({x | s<‖a x‖} ∪ {x | lam-s<‖(b-a) x‖}) := measure_mono_ae hs
    _ ≤ mu {x | s<‖a x‖}+mu {x | lam-s<‖(b-a) x‖} := measure_union_le _ _
    _ ≤ _ := add_le_add le_rfl (measure_norm_gt_le_L2 (b-a) hgap)

/-- Weak distribution bounds are closed under genuine strong L2 convergence
when the L1 bounds converge. No pointwise choice of L2 representatives and
no loss in the weak constant are needed. -/
theorem weak_one_one_closed_L2 (F : ℕ → Lp ℂ 2 mu) (F0 : Lp ℂ 2 mu)
    (hF : Tendsto F atTop (𝓝 F0)) {C mass : ℝ} (hC : 0≤C) (hmass : 0≤mass)
    (delta : ℕ → ℝ) (hd0 : ∀ n, 0≤delta n) (hd : Tendsto delta atTop (𝓝 0))
    (hweak : ∀ n, ∀ {t : ℝ}, 0<t → mu {x | t<‖F n x‖}≤ENNReal.ofReal (C*(mass+delta n)/t))
    {lam : ℝ} (hlam : 0<lam) :
    mu {x | lam<‖F0 x‖}≤ENNReal.ofReal (C*mass/lam) := by
  have hn : Tendsto (fun n => ‖F0-F n‖) atTop (𝓝 0) := by
    simpa only [sub_self,norm_zero] using (hF.const_sub F0).norm
  have hbelow (s : ℝ) (hs : 0<s) (hsl : s<lam) :
      mu {x | lam<‖F0 x‖}≤ENNReal.ofReal (C*mass/s) := by
    have hgap : 0<lam-s := sub_pos.mpr hsl
    have hlim : Tendsto (fun n => ENNReal.ofReal
        (C*(mass+delta n)/s+‖F0-F n‖^2/(lam-s)^2)) atTop (𝓝 (ENNReal.ofReal (C*mass/s))) := by
      apply ENNReal.tendsto_ofReal
      simpa only [add_zero,zero_pow (by norm_num : 2≠0),zero_div] using
        (((tendsto_const_nhds.add hd).const_mul C).div_const s).add ((hn.pow 2).div_const ((lam-s)^2))
    apply ge_of_tendsto hlim
    filter_upwards [] with n
    calc
      _ ≤ mu {x | s<‖F n x‖}+ENNReal.ofReal (‖F0-F n‖^2/(lam-s)^2) :=
        measure_norm_gt_L2_approx (F n) F0 lam s hgap
      _ ≤ ENNReal.ofReal (C*(mass+delta n)/s)+ENNReal.ofReal (‖F0-F n‖^2/(lam-s)^2) :=
        add_le_add (hweak n hs) le_rfl
      _ = _ := (ENNReal.ofReal_add
        (div_nonneg (mul_nonneg hC (add_nonneg hmass (hd0 n))) hs.le)
        (div_nonneg (sq_nonneg _) (sq_nonneg _))).symm
  let s : ℕ → ℝ := fun n => lam-(lam/2)*(1/((n : ℝ)+1))
  have hs (n : ℕ) : 0<s n ∧ s n<lam := by
    have hq : 0<1/((n : ℝ)+1) := by positivity
    have hq1 : 1/((n : ℝ)+1)≤1 := by
      apply (div_le_iff₀ (by positivity : 0<(n : ℝ)+1)).mpr
      norm_num
    dsimp only [s]
    constructor <;> nlinarith [mul_pos (by positivity : 0<lam/2) hq,
      mul_le_mul_of_nonneg_left hq1 (by positivity : 0≤lam/2)]
  have hslim : Tendsto s atTop (𝓝 lam) := by
    have hq : Tendsto (fun n : ℕ => 1/((n : ℝ)+1)) atTop (𝓝 0) :=
      tendsto_one_div_add_atTop_nhds_zero_nat
    simpa only [mul_zero,sub_zero] using tendsto_const_nhds.sub (hq.const_mul (lam/2))
  have hlim : Tendsto (fun n => ENNReal.ofReal (C*mass/s n)) atTop (𝓝 (ENNReal.ofReal (C*mass/lam))) :=
    ENNReal.tendsto_ofReal (tendsto_const_nhds.div hslim hlam.ne')
  exact ge_of_tendsto hlim (Eventually.of_forall fun n => hbelow (s n) (hs n).1 (hs n).2)

end BryantVerification.ParabolicLp
