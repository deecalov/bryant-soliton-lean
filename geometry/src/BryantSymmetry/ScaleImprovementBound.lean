import Mathlib.Topology.Order.Compact
import Mathlib.Analysis.SpecialFunctions.Pow.Real

noncomputable section
open Set

namespace BryantVerification.Killing

/-- A bounded scale recurrence is controlled by its last scale and its fixed
point. No continuity or attainment of the supremum is needed. -/
theorem bound_of_scale_feedback (v : ℝ → ℝ) {tau r₀ R K B : ℝ}
    (htau : 0 < tau) (htau1 : tau ≤ 1) (hr₀ : 0 < r₀) (hrR : r₀ ≤ R)
    (hbdd : ∀ r ∈ Icc r₀ R, v r ≤ B)
    (hstep : ∀ r ∈ Icc r₀ R, r / tau ≤ R → 2 * v r ≤ v (r / tau) + 1)
    (hlast : ∀ r ∈ Icc r₀ R, R < r / tau → v r ≤ K) :
    ∀ r ∈ Icc r₀ R, v r ≤ max 1 K := by
  let S := v '' Icc r₀ R
  have hne : S.Nonempty := ⟨v r₀, r₀, ⟨le_rfl, hrR⟩, rfl⟩
  have hbounded : BddAbove S := ⟨B, by rintro _ ⟨r, hr, rfl⟩; exact hbdd r hr⟩
  have hsup (r : ℝ) (hr : r ∈ Icc r₀ R) : v r ≤ sSup S :=
    le_csSup hbounded ⟨r, hr, rfl⟩
  have hself : sSup S ≤ max K ((sSup S + 1) / 2) := by
    apply csSup_le hne
    rintro _ ⟨r, hr, rfl⟩
    by_cases hin : r / tau ≤ R
    · have hlo : r₀ ≤ r / tau := by
        apply (le_div_iff₀ htau).mpr
        have hh : r₀ * tau ≤ r₀ := mul_le_of_le_one_right hr₀.le htau1
        exact hh.trans hr.1
      have hs := hstep r hr hin
      have hh := hsup (r / tau) ⟨hlo, hin⟩
      exact (show v r ≤ (sSup S + 1) / 2 by linarith).trans (le_max_right _ _)
    · exact (hlast r hr (lt_of_not_ge hin)).trans (le_max_left _ _)
  have hbound : sSup S ≤ max 1 K := by
    by_contra hn
    have hs : max 1 K < sSup S := lt_of_not_ge hn
    have hs1 : 1 < sSup S := (le_max_left _ _).trans_lt hs
    have hsK : K < sSup S := (le_max_right _ _).trans_lt hs
    have hh : max K ((sSup S + 1) / 2) < sSup S :=
      max_lt hsK (by linarith)
    exact (not_le_of_gt hh) hself
  exact fun r hr => (hsup r hr).trans hbound

/-- The scalar part of the exhaustion estimate: a scale improvement and the
coarse O(R^a) compact bound imply an O(r^b) bound independent of R when a≤b.
The geometric proof of the scale improvement is not assumed to be available. -/
theorem power_bound_of_scale_improvement (A : ℝ → ℝ)
    {tau r₀ R a b D : ℝ} (htau : 0 < tau) (htau1 : tau ≤ 1)
    (hr₀ : 0 < r₀) (hrR : r₀ ≤ R) (hR : 1 ≤ R)
    (hb : 0 ≤ b) (hab : a ≤ b) (hD : 0 ≤ D)
    (hcrude : ∀ r ∈ Icc r₀ R, A r ≤ D * R ^ a)
    (hstep : ∀ r ∈ Icc r₀ R, r / tau ≤ R →
      2 * (A r / r ^ b) ≤ A (r / tau) / (r / tau) ^ b + 1) :
    ∀ r ∈ Icc r₀ R, A r ≤ max 1 (D / tau ^ b) * r ^ b := by
  have hRpos : 0 < R := lt_of_lt_of_le zero_lt_one hR
  have htp : 0 < tau ^ b := Real.rpow_pos_of_pos htau _
  have hrp : 0 < r₀ ^ b := Real.rpow_pos_of_pos hr₀ _
  have hconst : 0 ≤ D * R ^ a := mul_nonneg hD (Real.rpow_nonneg hRpos.le _)
  have hbounded (r : ℝ) (hr : r ∈ Icc r₀ R) :
      A r / r ^ b ≤ (D * R ^ a) / r₀ ^ b := by
    have hrpow := Real.rpow_le_rpow hr₀.le hr.1 hb
    exact (div_le_div_of_nonneg_right (hcrude r hr)
      (Real.rpow_nonneg (hr₀.le.trans hr.1) _)).trans
      (div_le_div_of_nonneg_left hconst hrp hrpow)
  have hlast (r : ℝ) (hr : r ∈ Icc r₀ R) (hout : R < r / tau) :
      A r / r ^ b ≤ D / tau ^ b := by
    have htr : tau * R ≤ r := by
      have hh := (lt_div_iff₀ htau).mp hout
      nlinarith
    have hpow : tau ^ b * R ^ b ≤ r ^ b := by
      rw [← Real.mul_rpow htau.le hRpos.le]
      exact Real.rpow_le_rpow (mul_nonneg htau.le hRpos.le) htr hb
    have hmul := mul_le_mul_of_nonneg_left hpow (div_nonneg hD htp.le)
    have heq : D / tau ^ b * (tau ^ b * R ^ b) = D * R ^ b := by field_simp
    rw [heq] at hmul
    have hRa := Real.rpow_le_rpow_of_exponent_le hR hab
    apply (div_le_iff₀ (Real.rpow_pos_of_pos (hr₀.trans_le hr.1) _)).mpr
    exact (hcrude r hr).trans ((mul_le_mul_of_nonneg_left hRa hD).trans hmul)
  have hbound := bound_of_scale_feedback (fun r => A r / r ^ b)
    htau htau1 hr₀ hrR hbounded hstep hlast
  intro r hr
  exact (div_le_iff₀ (Real.rpow_pos_of_pos (hr₀.trans_le hr.1) _)).mp (hbound r hr)

end BryantVerification.Killing
