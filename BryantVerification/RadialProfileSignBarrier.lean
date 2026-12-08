import BryantVerification.GeometricFirstZero
import BryantVerification.RadialProfileJetCalculus

/-! # Negative initial curvature propagates using only a continuous tip limit -/

namespace BryantVerification

open Set Filter
open scoped Topology

theorem profile_slope_negative_of_scalar_equation
    {n : ℝ} {A M H K : ℝ → ℝ} (hn : 2 < n)
    (hA : ∀ s, 0 < A s) (hM : ∀ s, 0 ≤ s → 0 < M s)
    (hHc : Continuous H) (hH0 : H 0 = 1) (hHpos : ∀ s, 0 < s → 0 < H s)
    (hHd : ∀ s, 0 < s → HasDerivAt H (M s * K s) s)
    (hKc : Continuous K) (hK0 : K 0 < 0)
    (hKd : ∀ s, 0 < s → DifferentiableAt ℝ K s)
    (hsol : ∀ s, 0 < s → familyResidual n (s * A s) (H s) (K s) (deriv K s / M s) = 0) :
    (∀ s, 0 ≤ s → K s < 0) ∧ (∀ s, 0 < s → H s < 1) := by
  have hHlt (s : ℝ) (hs : 0 < s) (hbefore : ∀ t, 0 < t → t < s → K t < 0) : H s < 1 := by
    obtain ⟨t, ht, heq⟩ := exists_hasDerivAt_eq_slope H (fun t => M t * K t) hs
      hHc.continuousOn (fun t ht => hHd t ht.1)
    have hneg := mul_neg_of_pos_of_neg (hM t ht.1.le) (hbefore t ht.1 ht.2)
    rw [hH0, sub_zero] at heq
    have hquot : (H s - 1) / s < 0 := by linarith
    have := (div_lt_iff₀ hs).mp hquot
    linarith
  have hKneg (s : ℝ) (hs : 0 ≤ s) : K s < 0 := by
    have hpos : 0 < -K s := by
      apply positive_on_ray_of_deriv_pos_at_zero hKc.neg (neg_pos.mpr hK0) ?_ s hs
      intro t ht hzero hbefore
      have hz : K t = 0 := neg_eq_zero.mp hzero
      have hHlt := hHlt t ht (fun u hu hut => neg_pos.mp (hbefore u hu.le hut))
      have hHt := hHpos t ht
      have hMt := hM t ht.le
      have hX : 0 < t * A t := mul_pos ht (hA t)
      have hR := hsol t ht
      unfold familyResidual at hR
      rw [hz] at hR
      simp only [mul_zero, zero_mul, add_zero] at hR
      field_simp [hMt.ne'] at hR
      have hright : M t * ((n - 2) * H t * (H t - 1)) < 0 :=
        mul_neg_of_pos_of_neg hMt
          (mul_neg_of_pos_of_neg (mul_pos (by linarith) hHt) (by linarith))
      have hcoef : 0 < 2 * (t * A t) ^ 2 * H t := by positivity
      have hderiv : deriv K t < 0 := by
        by_contra hbad
        have hnonneg := mul_nonneg hcoef.le (le_of_not_gt hbad)
        nlinarith [hright]
      exact ⟨-deriv K t, (hKd t ht).hasDerivAt.neg, neg_pos.mpr hderiv⟩
    exact neg_pos.mp hpos
  exact ⟨hKneg, fun s hs => hHlt s hs (fun t ht _ => hKneg t ht.le)⟩

end BryantVerification
