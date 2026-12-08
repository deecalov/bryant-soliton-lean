import BryantVerification.BryantProfileStrict
import BryantVerification.BryantSolitonUniqueness
import BryantVerification.CartesianCurvatureCoefficients
import BryantVerification.CartesianSectional

/-!
# Positive curvature of the certified Bryant soliton

The regular reconstruction supplies the differentiable coefficients of the
same metric carried by `BryantSolitonData`. Strict profile signs then prove
positivity on every two-plane, including at the regular tip.
-/

namespace BryantVerification

open Set Filter CartesianChart
open scoped Topology

theorem BryantSolitonData.exists_curvature_coefficients {N : ℕ} (d : BryantSolitonData N)
    (hN : SupportedBryantDimension (N : ℝ)) :
    ∃ A A1 A2 B B1 B2 : ℝ → ℝ, CoefficientData A A1 A2 B B1 B2 ∧
      (∀ s, 0 < A s) ∧ A 0 = 1 ∧
      gCart (N := N) d.A d.B = gCart A B ∧ ginvCart (N := N) d.A d.B = ginvCart A B ∧
      (∀ s, 0 < s → A s + s * A1 s = Real.sqrt (A s) * Real.sqrt (d.h (s * A s))) ∧
      (∀ s, 0 < s → 2 * s ^ 2 * A2 s = s * A s * d.p (s * A s) + d.h (s * A s)
        - 5 * Real.sqrt (A s) * Real.sqrt (d.h (s * A s)) + 4 * A s) := by
  have hn : 3 ≤ (N : ℝ) ∧ (N : ℝ) ≤ 6 := by
    rcases hN with h | h | h | h <;> constructor <;> linarith
  obtain ⟨δ, hδ, hgerm⟩ := d.profile.2.2.2.1
  have hc := d.profile.2.2.2.2.1
  have hpos : ∀ ξ, 0 ≤ ξ → 0 < d.h ξ := fun _ hξ => d.profile.height_pos hξ
  have htail := d.profile.2.2.2.2.2.2.2.2.2.2.1
  have hpd := d.profile.2.2.2.2.2.1
  have hpc : ∀ ξ, 0 < ξ → ContinuousAt d.p ξ := fun ξ hξ =>
    (d.profile.2.2.2.2.2.2.1 ξ hξ).choose_spec.1.continuousAt
  obtain ⟨A, A1, A2, B, B1, B2, hD, hApos, -, hA0, hrad, hR1, hR3⟩ :=
    exists_coefficientData_of_profile hn.1 hn.2 hc hpos htail hpd hpc hδ hgerm
  have hAA : EqOn d.A A (Ici 0) := by
    intro s hs
    change 0 ≤ s at hs
    rcases eq_or_lt_of_le hs with rfl | hs
    · exact d.metric.1.trans hA0.symm
    · have hr := Real.sqrt_pos.mpr hs
      have heq := (d.radius _ hr).symm.trans (hrad _ hr)
      rw [Real.sq_sqrt hs.le] at heq
      exact mul_left_cancel₀ hs.ne' heq
  have hBBpos : EqOn d.B B (Ioi 0) := by
    intro s hs
    change 0 < s at hs
    have h₁ := d.metric.2.2.1 s
    have h₂ := hD.hnorm s
    have hA := hAA hs.le
    have heq : s * d.B s = s * B s := by linarith
    exact mul_left_cancel₀ hs.ne' heq
  have hBc : Continuous B := continuous_iff_continuousAt.mpr fun s => (hD.hBd s).continuousAt
  have hBB : EqOn d.B B (Ici 0) := by
    simpa only [closure_Ioi] using hBBpos.closure d.contB hBc
  refine ⟨A, A1, A2, B, B1, B2, hD, hApos, hA0, ?_, ?_, hR1, hR3⟩
  · funext x i j
    simp only [gCart, Matrix.of_apply, hAA (sq_nonneg' x), hBB (sq_nonneg' x)]
  · funext x i j
    simp only [ginvCart, Matrix.of_apply, hAA (sq_nonneg' x), hBB (sq_nonneg' x)]

theorem positive_curvature_coefficients {n : ℝ} {h p A A1 A2 B B1 B2 : ℝ → ℝ}
    (hp : NormalizedBryantProfile n h p) (hn : 2 < n)
    (hD : CoefficientData A A1 A2 B B1 B2) (hApos : ∀ s, 0 < A s) (hA0 : A 0 = 1)
    (hR1 : ∀ s, 0 < s → A s + s * A1 s = Real.sqrt (A s) * Real.sqrt (h (s * A s)))
    (hR3 : ∀ s, 0 < s → 2 * s ^ 2 * A2 s = s * A s * p (s * A s) + h (s * A s)
      - 5 * Real.sqrt (A s) * Real.sqrt (h (s * A s)) + 4 * A s)
    {s : ℝ} (hs : 0 ≤ s) :
    0 < curvatureC (coeffP A A1) (coeffQ B A1) s ∧
    0 < curvatureC (coeffP A A1) (coeffQ B A1) s
      - s * curvatureE (coeffP A A1) (coeffP1 A A1 A2) (coeffR A A1 B B1) s := by
  have hhpos : ∀ s, 0 < s → 0 < h (s * A s) := fun s hs =>
    hp.height_pos (mul_pos hs (hApos s)).le
  rcases eq_or_lt_of_le hs with rfl | hs
  · have hscale := profile_tip_slope_eq_three hD hA0 hApos hp.1 hp.2.2.1 hhpos hR1
    have hneg := normalizedTipSlope_neg hn
    rw [curvatureC_at_tip hD hA0, zero_mul, sub_zero]
    constructor <;> linarith
  · obtain ⟨hC, hK, -⟩ := curvature_coefficients_of_profile hD hApos hhpos hR1 hR3 hs
    constructor
    · rw [hC]
      exact div_pos (sub_pos.mpr (hp.height_lt_one hn (mul_pos hs (hApos s)))) hs
    · rw [hK]
      exact neg_pos.mpr (hp.slope_neg hn (mul_pos hs (hApos s)))

/-- Every genuine two-plane has strictly positive sectional curvature,
including at the origin. The tensor is the project's coordinate Riemann tensor. -/
theorem BryantSolitonData.sectional_curvature_pos {N : ℕ} (d : BryantSolitonData N)
    (hN : SupportedBryantDimension (N : ℝ)) (x u v : Fin N → ℝ)
    (huv : LinearIndependent ℝ ![u, v]) :
    0 < sectionalCurvature (gCart d.A d.B) (ginvCart d.A d.B) x u v := by
  obtain ⟨A, A1, A2, B, B1, B2, hD, hApos, hA0, hg, hgi, hR1, hR3⟩ :=
    d.exists_curvature_coefficients hN
  have hn : 2 < (N : ℝ) := by rcases hN with h | h | h | h <;> linarith
  have hcurv := positive_curvature_coefficients d.profile hn hD hApos hA0 hR1 hR3 (sq_nonneg' x)
  rw [hg, hgi]
  exact sectionalCurvature_pos_of_coefficients
    (christoffel_gCart hD.hAd hD.hBd hD.hAne hD.hnorm (coeffP_rel hD) coeffQ_rel (coeffR_rel hD))
    (coeffP_hasDeriv hD) (coeffQ_hasDeriv hD) (coeffR_hasDeriv hD)
    x u v huv (hApos _) (hD.hnorm _) (curvature_metric_compatibility hD _) hcurv.1 hcurv.2

/-- The Ricci tensor is positive definite at every point. -/
theorem BryantSolitonData.ricci_pos {N : ℕ} (d : BryantSolitonData N)
    (hN : SupportedBryantDimension (N : ℝ)) (x v : Fin N → ℝ) (hv : v ≠ 0) :
    0 < ricciQuadratic (gCart d.A d.B) (ginvCart d.A d.B) x v := by
  obtain ⟨A, A1, A2, B, B1, B2, hD, hApos, hA0, hg, hgi, hR1, hR3⟩ :=
    d.exists_curvature_coefficients hN
  have hn : 2 < (N : ℝ) := by rcases hN with h | h | h | h <;> linarith
  have hN2 : 2 ≤ N := by exact_mod_cast hn.le
  have hcurv := positive_curvature_coefficients d.profile hn hD hApos hA0 hR1 hR3 (sq_nonneg' x)
  rw [hg, hgi]
  exact ricciQuadratic_pos_of_coefficients
    (christoffel_gCart hD.hAd hD.hBd hD.hAne hD.hnorm (coeffP_rel hD) coeffQ_rel (coeffR_rel hD))
    (coeffP_hasDeriv hD) (coeffQ_hasDeriv hD) (coeffR_hasDeriv hD)
    hN2 x v hv (hApos _) (hD.hnorm _) (curvature_metric_compatibility hD _) hcurv.1 hcurv.2

end BryantVerification
