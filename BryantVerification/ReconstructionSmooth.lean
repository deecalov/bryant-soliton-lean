import BryantVerification.BryantProfileSmooth
import BryantVerification.ReconstructionPotential
import BryantVerification.ReconstructionCapstone

/-!
# Smooth reconstruction away from the tip

The inverse radius satisfies a regular first-order equation. Its smoothness
and that of the profile make the far coefficient and potential formulas smooth.
-/

namespace BryantVerification

open Set Filter
open scoped ContDiff Topology

variable {n : ℝ} {h p : ℝ → ℝ}

theorem NormalizedBryantProfile.reconInv_contDiffOn (hp : NormalizedBryantProfile n h p) :
    ContDiffOn ℝ ∞ (reconInv h) (Ioi 0) := by
  have hc := hp.2.2.2.2.1
  have hpos : ∀ t, 0 ≤ t → 0 < h t := fun _ ht => hp.height_pos ht
  have htail := hp.2.2.2.2.2.2.2.2.2.2.1
  have hmem : MapsTo (reconInv h) (Ioi 0) (Ioi 0) :=
    fun _ ht => reconInv_pos hc hpos htail ht
  have hd : ∀ t ∈ Ioi (0 : ℝ),
      HasDerivAt (reconInv h) (2 * Real.sqrt (reconInv h t * h (reconInv h t))) t :=
    fun _ ht => reconInv_hasDerivAt hc hpos htail ht
  rw [contDiffOn_infty]
  intro k
  induction k with
  | zero =>
      rw [Nat.cast_zero, contDiffOn_zero]
      exact fun t ht => (hd t ht).continuousAt.continuousWithinAt
  | succ k ih =>
      rw [Nat.cast_add, Nat.cast_one, contDiffOn_succ_iff_deriv_of_isOpen isOpen_Ioi]
      refine ⟨fun t ht => (hd t ht).differentiableAt.differentiableWithinAt, by simp, ?_⟩
      have hcomp := (hp.contDiffOn_nat k).1.comp ih hmem
      have hsqrt := (ih.mul hcomp).sqrt (fun t ht =>
        (mul_pos (hmem ht) (hpos _ (hmem ht).le)).ne')
      exact (contDiffOn_const.mul hsqrt).congr (fun t ht => (hd t ht).deriv)

theorem NormalizedBryantProfile.sfarA_contDiffOn (hp : NormalizedBryantProfile n h p) :
    ContDiffOn ℝ ∞ (sfarA h) (Ioi 0) := by
  have hsqrt : ContDiffOn ℝ ∞ Real.sqrt (Ioi (0 : ℝ)) :=
    contDiffOn_id.sqrt (fun _ ht => ht.ne')
  have hcomp := hp.reconInv_contDiffOn.comp hsqrt (fun _ ht => Real.sqrt_pos.mpr ht)
  exact hcomp.div (hsqrt.pow 2) (fun _ ht => pow_ne_zero 2 (Real.sqrt_pos.mpr ht).ne')

theorem NormalizedBryantProfile.reconSlope_contDiffOn (hp : NormalizedBryantProfile n h p) :
    ContDiffOn ℝ ∞ (reconSlope n h p) (Ioi 0) := by
  have hc := hp.2.2.2.2.1
  have hpos : ∀ t, 0 ≤ t → 0 < h t := fun _ ht => hp.height_pos ht
  have htail := hp.2.2.2.2.2.2.2.2.2.2.1
  have hmem : MapsTo (reconInv h) (Ioi 0) (Ioi 0) :=
    fun _ ht => reconInv_pos hc hpos htail ht
  have hd : ∀ t ∈ Ioi (0 : ℝ),
      HasDerivAt (reconSlope n h p) ((n - 1) * p (reconInv h t)) t :=
    fun _ ht => reconSlope_hasDerivAt hc hpos htail
      hp.2.2.2.2.2.1 hp.2.2.2.2.2.2.1 ht
  rw [contDiffOn_infty_iff_deriv_of_isOpen isOpen_Ioi]
  exact ⟨fun t ht => (hd t ht).differentiableAt.differentiableWithinAt,
    (contDiffOn_const.mul (hp.contDiffOn.2.comp hp.reconInv_contDiffOn hmem)).congr
      (fun t ht => (hd t ht).deriv)⟩

theorem NormalizedBryantProfile.potFar_contDiffOn (hp : NormalizedBryantProfile n h p) :
    ContDiffOn ℝ ∞ (potFar n h p) (Ioi 0) := by
  have hsqrt : ContDiffOn ℝ ∞ Real.sqrt (Ioi (0 : ℝ)) :=
    contDiffOn_id.sqrt (fun _ ht => ht.ne')
  exact (hp.reconSlope_contDiffOn.comp hsqrt (fun _ ht => Real.sqrt_pos.mpr ht)).div
    (contDiffOn_const.mul hsqrt)
    (fun _ ht => mul_ne_zero two_ne_zero (Real.sqrt_pos.mpr ht).ne')

/-- Only nonnegative squared radii occur in Cartesian coordinates. -/
theorem contDiff_comp_sq_of_nonneg {N : ℕ} {F : ℝ → ℝ}
    (hF : ∀ s, 0 ≤ s → ContDiffAt ℝ ∞ F s) :
    ContDiff ℝ ∞ (fun x : Fin N → ℝ => F (CartesianChart.sq x)) := by
  rw [contDiff_iff_contDiffAt]
  intro x
  have hsq : ContDiff ℝ ∞ (CartesianChart.sq (N := N)) := by
    unfold CartesianChart.sq
    fun_prop
  exact (hF _ (CartesianChart.sq_nonneg' x)).comp x hsq.contDiffAt

theorem coefficient_contDiffAt_nonneg (hp : NormalizedBryantProfile n h p)
    {A A1 A2 B B1 B2 : ℝ → ℝ}
    (hD : CartesianChart.CoefficientData A A1 A2 B B1 B2)
    (hAan : AnalyticAt ℝ A 0) (hA0 : A 0 = 1)
    (hrad : ∀ t, 0 < t → reconInv h t = t ^ 2 * A (t ^ 2))
    {s : ℝ} (hs : 0 ≤ s) : ContDiffAt ℝ ∞ A s ∧ ContDiffAt ℝ ∞ B s := by
  have hB : B = fun t => -(dslope A 0 t) := by
    funext t
    by_cases ht : t = 0
    · subst t
      rw [dslope_same, (hD.hAd 0).deriv]
      have heq := coefficientData_norm_deriv hD 0
      simp only [zero_mul, add_zero] at heq
      linarith
    · rw [dslope_of_ne A ht, slope_def_field, hA0, sub_zero]
      apply (eq_neg_iff_add_eq_zero).mpr
      have heq := hD.hnorm t
      field_simp [ht]
      linarith
  rcases eq_or_lt_of_le hs with rfl | hs
  · have hDan : AnalyticAt ℝ (dslope A 0) 0 :=
      hAan.choose_spec.has_fpower_series_dslope_fslope.analyticAt
    rw [hB]
    exact ⟨hAan.contDiffAt, hDan.neg.contDiffAt⟩
  · have hAfar : EqOn A (sfarA h) (Ioi 0) := by
      intro t ht
      unfold sfarA farA
      rw [hrad _ (Real.sqrt_pos.mpr ht), Real.sq_sqrt ht.le]
      exact (mul_div_cancel_left₀ (A t) ht.ne').symm
    have hAs := (hp.sfarA_contDiffOn.congr (fun t ht => hAfar ht)).contDiffAt
      (Ioi_mem_nhds hs)
    refine ⟨hAs, ?_⟩
    have hBfar : B =ᶠ[nhds s] (fun t => (1 - A t) / t) := by
      filter_upwards [Ioi_mem_nhds hs] with t ht
      apply (eq_div_iff ht.ne').mpr
      have heq := hD.hnorm t
      linarith
    exact ((contDiffAt_const.sub hAs).div contDiffAt_id hs.ne').congr_of_eventuallyEq
      hBfar

theorem potential_contDiffAt_nonneg (hp : NormalizedBryantProfile n h p)
    {F F1 : ℝ → ℝ} (hFd : ∀ s, HasDerivAt F (F1 s) s)
    (hFan : AnalyticAt ℝ F 0)
    (hsl : ∀ t, 0 < t → 2 * t * F1 (t * t) = reconSlope n h p t)
    {s : ℝ} (hs : 0 ≤ s) : ContDiffAt ℝ ∞ F s := by
  rcases eq_or_lt_of_le hs with rfl | hs
  · exact hFan.contDiffAt
  · have heq : EqOn F1 (potFar n h p) (Ioi 0) := by
      intro t ht
      unfold potFar
      apply (eq_div_iff (mul_ne_zero two_ne_zero (Real.sqrt_pos.mpr ht).ne')).mpr
      have hh := hsl _ (Real.sqrt_pos.mpr ht)
      rw [Real.mul_self_sqrt ht.le] at hh
      linarith
    have hFs : ContDiffOn ℝ ∞ F (Ioi 0) := by
      rw [contDiffOn_infty_iff_deriv_of_isOpen isOpen_Ioi]
      refine ⟨fun t _ => (hFd t).differentiableAt.differentiableWithinAt, ?_⟩
      exact hp.potFar_contDiffOn.congr (fun t ht => (hFd t).deriv.trans (heq ht))
    exact hFs.contDiffAt (Ioi_mem_nhds hs)

end BryantVerification
