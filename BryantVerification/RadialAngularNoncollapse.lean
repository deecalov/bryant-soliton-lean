import BryantVerification.RadialFiniteFirstZero

/-! # No first angular collapse from the local spherical steady-soliton equation

The equation is required only where the angular metric coefficient is already
positive. Positivity at a possible finite endpoint is a conclusion. No global
inverse metric, principal orbit rank, Ricci sign, or scale normalization is used.
-/

namespace BryantVerification

open Set CartesianChart

theorem spherical_soliton_no_finite_angular_collapse_of_tip_limit
    {A A1 A2 F1 : ℝ → ℝ} {n T : ℝ} (hT : 0 < T) (hn : 2 < n)
    (hcont : ContinuousOn A (Icc 0 T)) (h0 : 0 < A 0)
    (hA : ∀ s ∈ Ioo 0 T, HasDerivAt A (A1 s) s)
    (hA1 : ∀ s ∈ Ioo 0 T, HasDerivAt A1 (A2 s) s)
    (htip : ContinuousWithinAt (radialAreaSlope A A1) (Ici 0) 0)
    (hsol : ∀ s ∈ Ioo 0 T, 0 < A s →
      2 * s * A s * radialAreaSlope A A1 s * F1 s -
        s * (2 * A s * (2 * A1 s + s * A2 s) - radialAreaSlope A A1 s * A1 s) -
        (n - 2) * (radialAreaSlope A A1 s ^ 2 - A s) = 0) :
    ∀ s ∈ Icc 0 T, 0 < A s := by
  let M := radialAreaSlope A A1
  have hMd (s : ℝ) (hs : s ∈ Ioo 0 T) : HasDerivAt M (2 * A1 s + s * A2 s) s := by
    refine ((hA s hs).add ((hasDerivAt_id' (x := s)).mul (hA1 s hs))).congr_deriv ?_
    simp only [one_mul]
    ring
  apply positive_on_Icc_of_no_first_zero hT.le hcont h0
  intro s hs hz hbefore
  have hMpos : ∀ r ∈ Ico 0 s, 0 < M r := by
    intro r hr
    have hrT : r < T := hr.2.trans_le hs.2
    have hMc : ContinuousOn M (Icc 0 r) := by
      intro u hu
      by_cases hu0 : u = 0
      · subst u
        exact htip.mono (fun _ h => h.1)
      · exact (hMd u ⟨lt_of_le_of_ne hu.1 (Ne.symm hu0),
          hu.2.trans_lt hrT⟩).continuousAt.continuousWithinAt
    apply positive_on_Icc_of_deriv_pos_at_zero hr.1 hMc
      (by simpa only [M, radialAreaSlope, zero_mul, add_zero] using h0) ?_ r ⟨hr.1, le_rfl⟩
    intro u hu hMu _
    have huT : u < T := hu.2.trans_lt hrT
    have hAu : 0 < A u := hbefore u hu.1.le (hu.2.trans_lt hr.2)
    refine ⟨2 * A1 u + u * A2 u, hMd u ⟨hu.1, huT⟩, ?_⟩
    have he := hsol u ⟨hu.1, huT⟩ hAu
    change 2 * u * A u * M u * F1 u -
      u * (2 * A u * (2 * A1 u + u * A2 u) - M u * A1 u) -
      (n - 2) * (M u ^ 2 - A u) = 0 at he
    rw [hMu] at he
    have hfactor : A u * (2 * u * (2 * A1 u + u * A2 u) - (n - 2)) = 0 := by
      nlinarith [he]
    have hcross := (mul_eq_zero.mp hfactor).resolve_left hAu.ne'
    nlinarith [hu.1]
  have hHd (r : ℝ) (hr : r ∈ Ioo 0 s) :
      HasDerivAt (fun u => u * A u) (M r) r := by
    simpa only [M, radialAreaSlope, one_mul, add_comm] using!
      (hasDerivAt_id' (x := r)).mul (hA r ⟨hr.1, hr.2.trans_le hs.2⟩)
  have hHmono : MonotoneOn (fun r => r * A r) (Icc 0 s) := by
    apply monotoneOn_of_deriv_nonneg (f := fun r => r * A r) (convex_Icc 0 s)
      (continuousOn_id.mul (hcont.mono (Icc_subset_Icc_right hs.2)))
    · intro r hr
      rw [interior_Icc] at hr
      exact (hHd r hr).differentiableAt.differentiableWithinAt
    · intro r hr
      rw [interior_Icc] at hr
      rw [(hHd r hr).deriv]
      exact (hMpos r ⟨hr.1.le, hr.2⟩).le
  have hmid : 0 < s / 2 := by linarith [hs.1]
  have hmids : s / 2 < s := by linarith [hs.1]
  have hpositive : 0 < s / 2 * A (s / 2) := mul_pos hmid (hbefore _ hmid.le hmids)
  have hle := hHmono (show s / 2 ∈ Icc 0 s from ⟨hmid.le, hmids.le⟩)
    (show s ∈ Icc 0 s from ⟨hs.1.le, le_rfl⟩) hmids.le
  dsimp only at hle
  rw [hz, mul_zero] at hle
  linarith

theorem spherical_soliton_no_finite_angular_collapse
    {A A1 A2 F1 : ℝ → ℝ} {n T : ℝ} (hT : 0 < T) (hn : 2 < n)
    (hcont : ContinuousOn A (Icc 0 T)) (h0 : 0 < A 0)
    (hA : ∀ s ∈ Ico 0 T, HasDerivAt A (A1 s) s)
    (hA1 : ∀ s ∈ Ico 0 T, HasDerivAt A1 (A2 s) s)
    (hsol : ∀ s ∈ Ioo 0 T, 0 < A s →
      2 * s * A s * radialAreaSlope A A1 s * F1 s -
        s * (2 * A s * (2 * A1 s + s * A2 s) - radialAreaSlope A A1 s * A1 s) -
        (n - 2) * (radialAreaSlope A A1 s ^ 2 - A s) = 0) :
    ∀ s ∈ Icc 0 T, 0 < A s := by
  apply spherical_soliton_no_finite_angular_collapse_of_tip_limit hT hn hcont h0
    (fun s hs => hA s ⟨hs.1.le, hs.2⟩) (fun s hs => hA1 s ⟨hs.1.le, hs.2⟩) ?_ hsol
  have hAz := (hA 0 ⟨le_rfl, hT⟩).continuousAt
  have hA1z := (hA1 0 ⟨le_rfl, hT⟩).continuousAt
  exact (hAz.add (continuousAt_id.mul hA1z)).continuousWithinAt

end BryantVerification
