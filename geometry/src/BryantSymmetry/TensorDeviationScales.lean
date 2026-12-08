import Mathlib.Analysis.SpecialFunctions.Pow.Asymptotics
import Mathlib.Tactic

/-! Selection of large radii for Brendle's rescaling argument. -/
namespace BryantVerification.Killing

/-- A bounded sequence with positive first term cannot more than double at every step. -/
private theorem exists_le_twice_previous (v : ℕ → ℝ) {C : ℝ} (hv : 0 < v 0)
    (hC : ∀ n, v n ≤ C) : ∃ n, v (n+1) ≤ 2 * v n := by
  by_contra! h
  have hg (n : ℕ) : (2:ℝ)^n * v 0 ≤ v n := by
    induction n with
    | zero => simp
    | succ n ih =>
      rw [pow_succ]
      linarith only [ih, h n]
  obtain ⟨n, hn⟩ := pow_unbounded_of_one_lt (C / v 0) (by norm_num : (1:ℝ) < 2)
  exact (not_lt_of_ge (hg n |>.trans (hC n))) ((div_lt_iff₀ hv).mp hn)

/-- For any positive decay exponent, a deviation which is positive on the tail and
bounded there by a negative power has arbitrarily large pairs of comparable scales. -/
theorem exists_ricci_deviation_scales {D : ℝ → ℝ} {ε τ r₀ C : ℝ} (hτ : 0 < τ)
    (hτ1 : τ < 1) (hpos : ∀ r ≥ r₀, 0 < D r)
    (hbound : ∀ r ≥ r₀, D r ≤ C * r^(-ε)) (s : ℝ) :
    ∃ r ≥ s, r₀ ≤ τ*r ∧ 0 < D r ∧ D r ≤ 2 * τ^ε * D (τ*r) := by
  let b := max 1 (max r₀ s)
  have hb1 : 1 ≤ b := le_max_left _ _
  have hb : 0 < b := zero_lt_one.trans_le hb1
  have hb₀ : r₀ ≤ b := (le_max_left _ _).trans (le_max_right _ _)
  have hbs : s ≤ b := (le_max_right _ _).trans (le_max_right _ _)
  let r := fun n : ℕ => b * τ⁻¹^n
  have hstep (n : ℕ) : τ * r (n+1) = r n := by
    dsimp only [r]; rw [pow_succ]; field_simp
  have hbr (n : ℕ) : b ≤ r n := by
    have hi : 1 ≤ τ⁻¹ := (one_le_inv₀ hτ).mpr hτ1.le
    exact le_mul_of_one_le_right hb.le (one_le_pow₀ hi)
  have hr (n : ℕ) : 0 < r n := hb.trans_le (hbr n)
  let v := fun n : ℕ => (r n)^ε * D (r n)
  have hv0 : 0 < v 0 := mul_pos (Real.rpow_pos_of_pos (hr 0) _) (hpos _ (hb₀.trans (hbr 0)))
  have hvC (n : ℕ) : v n ≤ C := by
    calc v n ≤ (r n)^ε * (C * (r n)^(-ε)) :=
           mul_le_mul_of_nonneg_left (hbound _ (hb₀.trans (hbr n))) (Real.rpow_nonneg (hr n).le _)
         _ = C := by rw [Real.rpow_neg (hr n).le]; field_simp [(Real.rpow_pos_of_pos (hr n) ε).ne']
  obtain ⟨n, hn⟩ := exists_le_twice_previous v hv0 hvC
  refine ⟨r (n+1), hbs.trans (hbr _), hstep n ▸ hb₀.trans (hbr _),
    hpos _ (hb₀.trans (hbr _)), ?_⟩
  change (r (n+1))^ε * D (r (n+1)) ≤ 2 * ((r n)^ε * D (r n)) at hn
  rw [← hstep n, Real.mul_rpow hτ.le (hr _).le] at hn
  apply le_of_mul_le_mul_left (a := r (n+1)^ε) _ (Real.rpow_pos_of_pos (hr _) _)
  linarith only [hn]

end BryantVerification.Killing
