import BryantSymmetry.WeightedGradientIdentity

noncomputable section
open MeasureTheory LineDeriv
open scoped ENNReal LineDeriv
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [FiniteDimensional ℝ E] [MeasurableSpace E] [BorelSpace E]

theorem schwartzPositivePower_six_norm (f : SchwartzMap E ℝ) (n : ℕ) :
    lpNorm (schwartzPositivePower f n) ((6 : ℝ≥0∞) / (n + 1 : ℕ)) volume =
      lpNorm f 6 volume ^ (n + 1) := by
  let p : ℝ≥0∞ := 6 / (n + 1 : ℕ)
  have hh := lpNorm_norm_natPow (n + 1) (by omega) p (f.memLp 6 volume).aestronglyMeasurable
  change lpNorm (fun x => ‖f x‖ ^ (n + 1)) p volume =
    lpNorm f (6 / (n + 1 : ℕ) * (n + 1 : ℕ)) volume ^ (n + 1) at hh
  rw [ENNReal.div_mul_cancel (by positivity) (by finiteness)] at hh
  have he : (fun x => ‖schwartzPositivePower f n x‖) = fun x => ‖f x‖ ^ (n + 1) := by
    funext x; rw [schwartzPositivePower_apply, norm_pow]
  calc
    lpNorm (schwartzPositivePower f n) p volume =
        lpNorm (fun x => ‖schwartzPositivePower f n x‖) p volume :=
      (lpNorm_norm_real ((schwartzPositivePower f n).memLp p volume)).symm
    _ = _ := by rw [he]; exact hh

private theorem weighted_holder_six (k : ℕ) (hk : k < 6) :
    ((6 : ℝ≥0∞) / (k + 1 : ℕ)).HolderTriple (6 / (5 - k : ℕ)) 1 := by
  constructor
  have hd1 : (6 : ℝ≥0∞) / (k + 1 : ℕ) ≠ 0 :=
    ENNReal.div_ne_zero.mpr ⟨by norm_num, by finiteness⟩
  have hd2 : (6 : ℝ≥0∞) / (5 - k : ℕ) ≠ 0 :=
    ENNReal.div_ne_zero.mpr ⟨by norm_num, by finiteness⟩
  have hk' : k ≤ 5 := by omega
  apply (ENNReal.toReal_eq_toReal_iff' (by finiteness) (by finiteness)).mp
  rw [ENNReal.toReal_add (by finiteness) (by finiteness)]
  simp only [ENNReal.toReal_inv, ENNReal.toReal_div, ENNReal.toReal_ofNat, ENNReal.toReal_natCast]
  norm_num
  have hh : ((5 - k : ℕ) : ℝ) = 5 - k := Nat.cast_sub hk'
  rw [hh]
  field_simp
  ring

theorem schwartz_abs_integral_le_one_norm (f : SchwartzMap E ℝ) :
    |∫ x, f x| ≤ lpNorm f 1 volume := by
  rw [lpNorm_one_eq_integral_norm (f.memLp 1 volume).aestronglyMeasurable]
  simpa only [Real.norm_eq_abs] using norm_integral_le_integral_norm (fun x => f x)

theorem weighted_gradient_square (η f : SchwartzMap E ℝ) (m : E) :
    lpNorm (schwartzProduct η (∂_{m} f)) 6 volume ^ 2 ≤
      6 * lpNorm (schwartzProduct η (∂_{m} f)) 6 volume * lpNorm (schwartzProduct (∂_{m} η) f) 6 volume +
      5 * lpNorm (schwartzProduct η f) 6 volume * lpNorm (schwartzProduct η (∂_{m} (∂_{m} f))) 6 volume := by
  let g := schwartzProduct η (∂_{m} f)
  let a := schwartzProduct (∂_{m} η) f
  let b := schwartzProduct η f
  let c := schwartzProduct η (∂_{m} (∂_{m} f))
  let : ((6 : ℝ≥0∞) / 5).HolderTriple 6 1 := by
    simpa using weighted_holder_six 4 (by norm_num)
  let : ((6 : ℝ≥0∞) / 4).HolderTriple 3 1 := by
    have he : (6 : ℝ≥0∞) / 2 = 3 := by
      apply (ENNReal.toReal_eq_toReal_iff' (by finiteness) (by finiteness)).mp
      norm_num
    simpa only [Nat.reduceSub, Nat.reduceAdd, Nat.cast_ofNat, he] using weighted_holder_six 3 (by norm_num)
  let : (6 : ℝ≥0∞).HolderTriple 6 3 := by
    constructor
    apply (ENNReal.toReal_eq_toReal_iff' (by finiteness) (by finiteness)).mp
    rw [ENNReal.toReal_add (by finiteness) (by finiteness)]; norm_num
  have he : lpNorm (weightedGradientError η f m) 1 volume ≤ lpNorm g 6 volume ^ 5 * lpNorm a 6 volume := by
    have hh := lpNorm_holder_real ((schwartzPositivePower g 4).memLp ((6 : ℝ≥0∞) / 5) volume)
      (a.memLp 6 volume) (r := 1)
    have hg5 := schwartzPositivePower_six_norm g 4
    norm_num only [Nat.reduceAdd, Nat.cast_ofNat] at hg5
    rw [hg5] at hh
    exact hh
  have hbc := lpNorm_holder_real (b.memLp 6 volume) (c.memLp 6 volume) (r := 3)
  have hm : lpNorm (weightedGradientMain η f m) 1 volume ≤
      lpNorm g 6 volume ^ 4 * (lpNorm b 6 volume * lpNorm c 6 volume) := by
    have hbcMem : MemLp ((b : E → ℝ) * (c : E → ℝ)) 3 volume := (c.memLp 6 volume).mul (b.memLp 6 volume)
    have hh := lpNorm_holder_real ((schwartzPositivePower g 3).memLp ((6 : ℝ≥0∞) / 4) volume) hbcMem (r := 1)
    have hg4 := schwartzPositivePower_six_norm g 3
    norm_num only [Nat.reduceAdd, Nat.cast_ofNat] at hg4
    rw [hg4] at hh
    exact hh.trans (mul_le_mul_of_nonneg_left hbc (pow_nonneg lpNorm_nonneg _))
  have hid := weighted_gradient_identity η f m
  have hiE := (neg_le_abs (∫ x, weightedGradientError η f m x)).trans
    (schwartz_abs_integral_le_one_norm _)
  have hiM := (neg_le_abs (∫ x, weightedGradientMain η f m x)).trans
    (schwartz_abs_integral_le_one_norm _)
  have hmoment : lpNorm g 6 volume ^ 6 ≤
      6 * (lpNorm g 6 volume ^ 5 * lpNorm a 6 volume) +
      5 * (lpNorm g 6 volume ^ 4 * (lpNorm b 6 volume * lpNorm c 6 volume)) := by
    nlinarith only [hid, hiE, hiM, he, hm]
  by_cases hg : lpNorm g 6 volume = 0
  · change lpNorm g 6 volume ^ 2 ≤ 6 * lpNorm g 6 volume * lpNorm a 6 volume + 5 * lpNorm b 6 volume * lpNorm c 6 volume
    rw [hg]
    have hp : 0 ≤ 5 * lpNorm b 6 volume * lpNorm c 6 volume :=
      mul_nonneg (mul_nonneg (by norm_num) lpNorm_nonneg) lpNorm_nonneg
    simpa using hp
  · apply (mul_le_mul_iff_right₀ (pow_pos (lt_of_le_of_ne lpNorm_nonneg (Ne.symm hg)) 4)).mp
    nlinarith only [hmoment]

theorem gradient_quadratic_epsilon {G F H d ε : ℝ} (_hG : 0 ≤ G) (hF : 0 ≤ F)
    (hH : 0 ≤ H) (hd : 0 ≤ d) (hε : 0 < ε)
    (h : G ^ 2 ≤ 6 * d * F * G + 5 * F * H) :
    G ≤ ε * H + (5 / (4 * ε) + 6 * d) * F := by
  let A := 6 * d * F
  let T := ε * H + (5 / (4 * ε)) * F
  have hA : 0 ≤ A := by dsimp [A]; positivity
  have hT : 0 ≤ T := by dsimp [T]; positivity
  have hc : (5 / (4 * ε)) * (4 * ε) = 5 := div_mul_cancel₀ _ (by positivity)
  have hcross : 4 * (ε * H) * ((5 / (4 * ε)) * F) = 5 * F * H := by
    calc
      _ = ((5 / (4 * ε)) * (4 * ε)) * (F * H) := by ring
      _ = _ := by rw [hc]; ring
  have hsq : 5 * F * H ≤ T ^ 2 := by
    dsimp [T]
    nlinarith only [sq_nonneg (ε * H - (5 / (4 * ε)) * F), hcross]
  suffices hh : G ≤ A + T by dsimp [A, T] at hh; nlinarith only [hh]
  by_contra! hbad
  have hgp : 0 < G := lt_of_le_of_lt (add_nonneg hA hT) hbad
  have hgap : T < G - A := by linarith
  have hgt : T ≤ G := by linarith
  have hp := (mul_le_mul_of_nonneg_right hgt hT).trans_lt (mul_lt_mul_of_pos_left hgap hgp)
  dsimp [A] at hp
  nlinarith only [hp, hsq, h]

end BryantVerification.ParabolicLp
