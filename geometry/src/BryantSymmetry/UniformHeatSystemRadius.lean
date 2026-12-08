import BryantSymmetry.LocalVectorCzero

noncomputable section
open MeasureTheory Set
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ

def uniformHeatSystemRadius (ell Lx Lt : ℝ) : ℝ := coefficientFreezingRadius (heatEllipticConstant ell) Lx Lt

/-- Actual bounds on both coefficient derivatives construct the standard
coefficient data on an explicit radius shared by the entire family. -/
def heatSystemCoefficientsOfDerivativeBounds (b : OrthonormalBasis (Fin 3) ℝ E3)
    (a : ℝ → E3 → M3) (B : ST3 → Fin 3 → M3) (C : ST3 → M3)
    (dx : ℝ → E3 → Fin 3 → Fin 3 → E3 →L[ℝ] ℝ) (dt : ℝ → E3 → M3)
    (ell upper KB KC Lx Lt : ℝ) (hell : 0 < ell) (hupper : 0 ≤ upper)
    (hKB : 0 ≤ KB) (hKC : 0 ≤ KC) (hLx : 0 ≤ Lx) (hLt : 0 ≤ Lt)
    (hA : (a 0 0).PosDef)
    (ha : ∀ i j, AEStronglyMeasurable (fun z : ST3 => (a z.fst z.snd i j : ℂ)) volume)
    (hB : ∀ i k l, AEStronglyMeasurable (fun z => (B z i k l : ℂ)) volume)
    (hC : ∀ k l, AEStronglyMeasurable (fun z => (C z k l : ℂ)) volume)
    (hsym : ∀ t ∈ Icc (-1:ℝ) 1, ∀ x ∈ Metric.closedBall (0:E3) 1, (a t x).IsHermitian)
    (hlo : ∀ t ∈ Icc (-1:ℝ) 1, ∀ x ∈ Metric.closedBall (0:E3) 1, HeatEllipticLower b (a t x) ell)
    (hup : ∀ t ∈ Icc (-1:ℝ) 1, ∀ x ∈ Metric.closedBall (0:E3) 1, HeatEllipticUpper b (a t x) upper)
    (hxd : ∀ i j, ∀ t ∈ Icc (-1:ℝ) 1, ∀ x ∈ Metric.closedBall (0:E3) 1,
      HasFDerivAt (fun y => a t y i j) (dx t x i j) x)
    (htd : ∀ i j, ∀ x ∈ Metric.closedBall (0:E3) 1, ∀ t ∈ Icc (-1:ℝ) 1,
      HasDerivAt (fun t => a t x i j) (dt t x i j) t)
    (hxb : ∀ i j, ∀ t ∈ Icc (-1:ℝ) 1, ∀ x ∈ Metric.closedBall (0:E3) 1, ‖dx t x i j‖ ≤ Lx)
    (htb : ∀ i j, ∀ t ∈ Icc (-1:ℝ) 1, ∀ x ∈ Metric.closedBall (0:E3) 1, ‖dt t x i j‖ ≤ Lt)
    (hBb : ∀ z ∈ parabolicCylinder 1, ∀ i k l, |B z i k l| ≤ KB)
    (hCb : ∀ z ∈ parabolicCylinder 1, ∀ k l, |C z k l| ≤ KC) : HeatSystemCoefficients := by
  let rho := uniformHeatSystemRadius ell Lx Lt
  have hK := (heatEllipticConstant_pos b hell).le
  obtain ⟨hrho,hrho1,hsmall⟩ := coefficientFreezingRadius_control hK hLx hLt
  have hr : 0 < rho := hrho
  have hr1 : rho ≤ 1 := hrho1
  have hsub := parabolicCylinder_mono (V := E3) hr.le hr1
  have hwin (z : ST3) (hz : z ∈ parabolicCylinder rho) :
      z.fst ∈ Icc (-1:ℝ) 1 ∧ z.snd ∈ Metric.closedBall (0:E3) 1 := by
    have h := hsub hz
    exact ⟨by change -1 ≤ z.fst ∧ z.fst ≤ 1; simpa only [one_pow, abs_le] using h.1.le,
      by simpa only [Metric.mem_closedBall, dist_zero_right] using h.2.le⟩
  have hosc (z : ST3) (hz : z ∈ parabolicCylinder rho) (i j : Fin 3) :
      |a z.fst z.snd i j-a 0 0 i j| ≤ Lx*rho+Lt*rho^2 := by
    obtain ⟨ht,hx⟩ := hwin z hz
    have hh := coefficient_parabolic_oscillation (fun t x => a t x i j) (fun t x => dx t x i j)
      (fun t x => dt t x i j) (convex_closedBall (0:E3) 1) (convex_Icc (-1:ℝ) 1) hLx hLt
      (hxd i j) (htd i j) (hxb i j) (htb i j) (by simp : (0:ℝ) ∈ Icc (-1:ℝ) 1) ht
      (by simp : (0:E3) ∈ Metric.closedBall (0:E3) 1) hx
      (by simpa only [sub_zero] using hz.2.le) (by simpa only [sub_zero] using hz.1.le)
    simpa only [Real.norm_eq_abs] using hh
  exact {
    frame := b, principal := fun z => a z.fst z.snd, first := B, zeroth := C, frozen := a 0 0
    ell := ell, upper := upper, oscillation := Lx*rho+Lt*rho^2, firstBound := KB, zeroBound := KC, radius := rho
    frozen_pos := hA, ell_pos := hell, upper_nonneg := hupper
    oscillation_nonneg := by positivity
    firstBound_nonneg := hKB, zeroBound_nonneg := hKC, radius_pos := hr, radius_le_one := hr1
    frozen_lower := hlo 0 (by simp) 0 (by simp)
    principal_meas := ha, first_meas := hB, zeroth_meas := hC
    principal_symmetric := fun z hz => hsym z.fst (hwin z hz).1 z.snd (hwin z hz).2
    principal_lower := fun z hz => hlo z.fst (hwin z hz).1 z.snd (hwin z hz).2
    principal_upper := fun z hz => hup z.fst (hwin z hz).1 z.snd (hwin z hz).2
    principal_oscillation := hosc, small_oscillation := hsmall.le
    first_bound := fun z hz => hBb z (hsub hz), zeroth_bound := fun z hz => hCb z (hsub hz)
  }

end BryantVerification.ParabolicLp
