import BryantVerification.GeometricSolitonCompetitor
import BryantVerification.ReconstructionSmooth
import BryantVerification.CartesianCurvatureCoefficients

/-! # The declared geometric competitor class is inhabited -/

namespace BryantVerification

open Set Filter CartesianChart
open scoped Topology ContDiff

theorem radialProfileSlope_of_reconstruction
    {A A1 A2 h p : ℝ → ℝ} {s : ℝ} (hs : 0 < s)
    (hA : 0 < A s) (hh : 0 < h (s * A s))
    (hR1 : A s + s * A1 s = Real.sqrt (A s) * Real.sqrt (h (s * A s)))
    (hR3 : 2 * s ^ 2 * A2 s = s * A s * p (s * A s) + h (s * A s)
      - 5 * Real.sqrt (A s) * Real.sqrt (h (s * A s)) + 4 * A s) :
    radialProfileSlope A A1 A2 s = p (s * A s) := by
  have hsq := congrArg (fun t : ℝ => t ^ 2) hR1
  rw [mul_pow, Real.sq_sqrt hA.le, Real.sq_sqrt hh.le] at hsq
  have hR3' : 2 * s ^ 2 * A2 s = s * A s * p (s * A s) + h (s * A s)
      - 5 * (A s + s * A1 s) + 4 * A s := by
    linear_combination hR3 + 5 * hR1
  unfold radialProfileSlope radialAreaSlope
  apply (div_eq_iff (pow_ne_zero 2 hA.ne')).mpr
  apply mul_left_cancel₀ hs.ne'
  linear_combination A s * hR3' - hsq

/-- The higher regularity assumed by the converse holds for the constructed
coefficients; the class does not demand an unavailable third derivative. -/
theorem reconstructed_A2_differentiableAt
    {n : ℝ} {h p A A1 A2 B B1 B2 : ℝ → ℝ}
    (hp : NormalizedBryantProfile n h p) (hD : CoefficientData A A1 A2 B B1 B2)
    (hAan : AnalyticAt ℝ A 0) (hA0 : A 0 = 1)
    (hrad : ∀ r, 0 < r → reconInv h r = r ^ 2 * A (r ^ 2))
    {s : ℝ} (hs : 0 < s) : DifferentiableAt ℝ A2 s := by
  have hA1 : A1 = deriv A := funext fun t => (hD.hAd t).deriv.symm
  have hA2 : A2 = deriv A1 := funext fun t => (hD.hA1d t).deriv.symm
  have hA : ContDiffAt ℝ 3 A s :=
    (coefficient_contDiffAt_nonneg hp hD hAan hA0 hrad hs.le).1.of_le
      (ENat.natCast_le_of_coe_top_le_withTop le_rfl 3)
  have h1 : ContDiffAt ℝ 2 (deriv A) s := hA.derivWithin (by norm_num)
  have h2 : ContDiffAt ℝ 1 (deriv (deriv A)) s := h1.derivWithin (by norm_num)
  rw [hA2, hA1]
  exact h2.differentiableAt_one

theorem reconstructed_area_unbounded
    {n : ℝ} {h p A : ℝ → ℝ} (hp : NormalizedBryantProfile n h p)
    (hrad : ∀ r, 0 < r → reconInv h r = r ^ 2 * A (r ^ 2)) :
    Tendsto (radialArea A) atTop atTop := by
  have hc := hp.2.2.2.2.1
  have hpos : ∀ ξ, 0 ≤ ξ → 0 < h ξ := fun ξ hξ => hp.height_pos hξ
  have htail := hp.2.2.2.2.2.2.2.2.2.2.1
  apply tendsto_atTop.mpr
  intro K
  let η : ℝ := max K 0
  have hη : 0 ≤ η := le_max_right _ _
  filter_upwards [(Real.tendsto_sqrt_atTop.eventually_ge_atTop (reconRadius h η)),
    eventually_gt_atTop (0 : ℝ)] with s hsR hs
  have hi := (reconInv_strictMonoOn hc hpos htail).monotoneOn
    (reconRadius_nonneg hc hpos hη) (Real.sqrt_nonneg s) hsR
  rw [reconInv_reconRadius hc hpos hη, hrad _ (Real.sqrt_pos.mpr hs), Real.sq_sqrt hs.le] at hi
  exact (le_max_left K 0).trans hi

/-- Admissible geometric inputs exist in every certified dimension. -/
theorem exists_geometricSolitonCompetitor {N : ℕ} (hN : SupportedBryantDimension (N : ℝ)) :
    Nonempty (GeometricSolitonCompetitor N) := by
  have hn : 3 ≤ (N : ℝ) ∧ (N : ℝ) ≤ 6 := by
    rcases hN with h | h | h | h <;> constructor <;> linarith
  have hN3 : 3 ≤ N := by exact_mod_cast hn.1
  let z : Fin N := ⟨0, by omega⟩
  obtain ⟨h, p, hp⟩ := verifiedNormalizedBryantProfile_of_supportedDimension hN
  obtain ⟨δ, hδ, hgerm⟩ := hp.2.2.2.1
  have hc := hp.2.2.2.2.1
  have hpos : ∀ ξ, 0 ≤ ξ → 0 < h ξ := fun ξ hξ => hp.height_pos hξ
  have htail := hp.2.2.2.2.2.2.2.2.2.2.1
  have hpd := hp.2.2.2.2.2.1
  have hq := hp.2.2.2.2.2.2.1
  have hpc : ∀ ξ, 0 < ξ → ContinuousAt p ξ := fun ξ hξ => (hq ξ hξ).choose_spec.1.continuousAt
  obtain ⟨A, A1, A2, B, B1, B2, hD, hApos, hAan, hA0, hrad, hR1, hR3⟩ :=
    exists_coefficientData_of_profile hn.1 hn.2 hc hpos htail hpd hpc hδ hgerm
  obtain ⟨Fp, F1, F2, hFp, hF1d, hF2c, hslope⟩ :=
    exists_potential_of_profile hn.1 hn.2 hc hpos htail hpd hpc hq hδ hgerm hAan hApos hrad
  have hhpos : ∀ s, 0 < s → 0 < h (s * A s) := fun s hs => hpos _ (mul_pos hs (hApos s)).le
  have hsol : ∀ (x : Fin N → ℝ) (i j : Fin N),
      ricci (gCart A B) (ginvCart A B) x i j +
        hess (gCart A B) (ginvCart A B) (fun y => Fp (sq y)) x i j = 0 := by
    intro x i j
    refine soliton_everywhere_of_profileData (φf := cartPhi A) (φ1f := cartPhi1 h A)
      (φ2f := cartPhi2 p A) (f1f := cartf1 F1) (f2f := cartf2 F1 F2)
      z hD hFp hF1d hF2c ?_ ?_ ?_ x i j
    · intro t ht
      exact mul_ne_zero ht (Real.sqrt_pos.mpr (hApos _)).ne'
    · exact fun t ht => cart_obligations hD hApos hhpos hR1 hR3 t ht
    · exact fun t ht => cart_residuals hApos hhpos
        (fun s hs => core_f1 hc hpos htail hrad hslope hs)
        (fun s hs => core_f2 hc hpos htail hpd hq hrad hF1d hslope hs) t ht
  exact ⟨{
    A := A, A1 := A1, A2 := A2, B := B, B1 := B1, B2 := B2
    Fp := Fp, F1 := F1, F2 := F2
    dimension := hN3
    coefficients := hD
    A_zero := hA0
    A_pos := hApos
    potential := hFp
    potential_derivative := hF1d
    soliton := hsol
    regularity := fun s hs => reconstructed_A2_differentiableAt hp hD hAan hA0 hrad hs
    area_increasing := fun s hs => by
      change 0 < A s + s * A1 s
      rw [hR1 s hs]
      exact mul_pos (Real.sqrt_pos.mpr (hApos s)) (Real.sqrt_pos.mpr (hhpos s hs))
    radial_concavity := fun s hs => by
      rw [radialProfileSlope_of_reconstruction hs (hApos s) (hhpos s hs) (hR1 s hs) (hR3 s hs)]
      exact (hp.2.2.2.2.2.2.2.1 _ (mul_pos hs (hApos s))).2.1
    area_unbounded := reconstructed_area_unbounded hp hrad
    scale := (profile_tip_slope_eq_three hD hA0 hApos hp.1 hp.2.2.1 hhpos hR1).symm
  }⟩

end BryantVerification
