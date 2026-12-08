import BryantVerification.BryantSolitonComplete

/-!
# Strict signs of the normalized Bryant profile

The weak physical signs become strict on the positive ray when `2 < n`.
The tip derivative excludes `h = 1`; the second-order equation excludes
a zero of the nonpositive slope at an interior local maximum.
-/

namespace BryantVerification

open Set Filter
open scoped Topology

theorem normalizedTipSlope_neg {n : ℝ} (hn : 2 < n) : normalizedTipSlope n < 0 := by
  unfold normalizedTipSlope
  exact div_neg_of_neg_of_pos (neg_neg_of_pos (sq_pos_of_ne_zero (by linarith)))
    (mul_pos (by linarith) (by linarith))

namespace NormalizedBryantProfile

variable {n : ℝ} {h p : ℝ → ℝ} (hp : NormalizedBryantProfile n h p)

include hp

theorem height_pos {ξ : ℝ} (hξ : 0 ≤ ξ) : 0 < h ξ := by
  rcases eq_or_lt_of_le hξ with rfl | hξ
  · rw [hp.1]; norm_num
  · exact (hp.2.2.2.2.2.2.2.1 ξ hξ).1

theorem height_antitone : AntitoneOn h (Ici 0) := by
  apply antitoneOn_of_hasDerivWithinAt_nonpos (f' := p) (convex_Ici 0) hp.2.2.2.2.1
  · intro ξ hξ
    rw [interior_Ici] at hξ
    exact (hp.2.2.2.2.2.1 ξ hξ).hasDerivWithinAt
  · intro ξ hξ
    rw [interior_Ici] at hξ
    exact (hp.2.2.2.2.2.2.2.1 ξ hξ).2.1

theorem height_lt_one (hn : 2 < n) {ξ : ℝ} (hξ : 0 < ξ) : h ξ < 1 := by
  have hslope := hp.2.2.1.tendsto_slope_zero_right
  have hneg := hslope.eventually (gt_mem_nhds (normalizedTipSlope_neg hn))
  have hsmall : ∀ᶠ t : ℝ in 𝓝[>] 0,
      0 < t ∧ t < ξ ∧ t⁻¹ * (h t - 1) < 0 := by
    filter_upwards [self_mem_nhdsWithin,
      (eventually_lt_nhds hξ).filter_mono nhdsWithin_le_nhds, hneg] with t ht htξ htneg
    exact ⟨ht, htξ, by simpa only [zero_add, hp.1, smul_eq_mul] using htneg⟩
  obtain ⟨t, ht, htξ, htneg⟩ := hsmall.exists
  have hht : h t < 1 := by
    have := (mul_neg_iff.mp htneg).resolve_right (fun hbad => not_lt_of_ge (inv_nonneg.mpr ht.le) hbad.1)
    linarith [this.2]
  exact lt_of_le_of_lt (hp.height_antitone ht.le hξ.le htξ.le) hht

theorem slope_neg (hn : 2 < n) {ξ : ℝ} (hξ : 0 < ξ) : p ξ < 0 := by
  have hsign := hp.2.2.2.2.2.2.2.1 ξ hξ
  rcases lt_or_eq_of_le hsign.2.1 with hneg | heq
  · exact hneg
  · obtain ⟨q, hq, hres⟩ := hp.2.2.2.2.2.2.1 ξ hξ
    have hmax : IsLocalMax p ξ := by
      filter_upwards [eventually_gt_nhds hξ] with t ht
      rw [heq]
      exact (hp.2.2.2.2.2.2.2.1 t ht).2.1
    have hq0 := hmax.hasDerivAt_eq_zero hq
    have hlt := hp.height_lt_one hn hξ
    have hprod : (n - 2) * h ξ * (h ξ - 1) < 0 :=
      mul_neg_of_pos_of_neg (mul_pos (sub_pos.mpr hn) hsign.1) (sub_neg.mpr hlt)
    simp only [familyResidual, heq, hq0, mul_zero, zero_mul, zero_sub,
      add_zero, neg_eq_zero] at hres
    linarith

theorem height_strictAnti (hn : 2 < n) : StrictAntiOn h (Ici 0) := by
  apply strictAntiOn_of_deriv_neg (convex_Ici 0) hp.2.2.2.2.1
  intro ξ hξ
  rw [interior_Ici] at hξ
  rw [(hp.2.2.2.2.2.1 ξ hξ).deriv]
  exact hp.slope_neg hn hξ

theorem strict_signs (hn : 2 < n) {ξ : ℝ} (hξ : 0 < ξ) :
    0 < h ξ ∧ h ξ < 1 ∧ p ξ < 0 :=
  ⟨hp.height_pos hξ.le, hp.height_lt_one hn hξ, hp.slope_neg hn hξ⟩

theorem principal_curvatures_pos (hn : 2 < n) {ξ : ℝ} (hξ : 0 < ξ) :
    0 < radialCurvature (p ξ) ∧ 0 < orbitalCurvature ξ (h ξ) :=
  ⟨radialCurvature_positive (hp.slope_neg hn hξ),
    orbitalCurvature_positive hξ (hp.height_lt_one hn hξ)⟩

end NormalizedBryantProfile

theorem BryantSolitonData.strict_signs {N : ℕ} (d : BryantSolitonData N)
    (hN : 2 < N) {ξ : ℝ} (hξ : 0 < ξ) :
    0 < d.h ξ ∧ d.h ξ < 1 ∧ d.p ξ < 0 :=
  d.profile.strict_signs (by exact_mod_cast hN) hξ

theorem BryantSolitonData.principal_curvatures_pos {N : ℕ} (d : BryantSolitonData N)
    (hN : 2 < N) {ξ : ℝ} (hξ : 0 < ξ) :
    0 < radialCurvature (d.p ξ) ∧ 0 < orbitalCurvature ξ (d.h ξ) :=
  d.profile.principal_curvatures_pos (by exact_mod_cast hN) hξ

end BryantVerification
