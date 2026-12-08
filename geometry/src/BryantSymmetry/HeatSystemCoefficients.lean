import BryantSymmetry.HeatSystemSource

noncomputable section
open MeasureTheory Set
namespace BryantVerification.ParabolicLp
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ

/-- Standard coefficient hypotheses on a fixed cylinder. This structure
contains no regularity estimate, compactness assertion or solution field. -/
structure HeatSystemCoefficients where
  frame : OrthonormalBasis (Fin 3) ℝ E3
  principal : ST3 → M3
  first : ST3 → Fin 3 → M3
  zeroth : ST3 → M3
  frozen : M3
  ell : ℝ
  upper : ℝ
  oscillation : ℝ
  firstBound : ℝ
  zeroBound : ℝ
  radius : ℝ
  frozen_pos : frozen.PosDef
  ell_pos : 0 < ell
  upper_nonneg : 0 ≤ upper
  oscillation_nonneg : 0 ≤ oscillation
  firstBound_nonneg : 0 ≤ firstBound
  zeroBound_nonneg : 0 ≤ zeroBound
  radius_pos : 0 < radius
  radius_le_one : radius ≤ 1
  frozen_lower : HeatEllipticLower frame frozen ell
  principal_meas : ∀ i j, AEStronglyMeasurable (fun z => (principal z i j : ℂ)) volume
  first_meas : ∀ i k l, AEStronglyMeasurable (fun z => (first z i k l : ℂ)) volume
  zeroth_meas : ∀ k l, AEStronglyMeasurable (fun z => (zeroth z k l : ℂ)) volume
  principal_symmetric : ∀ z ∈ parabolicCylinder radius, (principal z).IsHermitian
  principal_lower : ∀ z ∈ parabolicCylinder radius, HeatEllipticLower frame (principal z) ell
  principal_upper : ∀ z ∈ parabolicCylinder radius, HeatEllipticUpper frame (principal z) upper
  principal_oscillation : ∀ z ∈ parabolicCylinder radius, ∀ i j, |principal z i j-frozen i j| ≤ oscillation
  small_oscillation : heatEllipticConstant ell*oscillation ≤ 1/2
  first_bound : ∀ z ∈ parabolicCylinder radius, ∀ i k l, |first z i k l| ≤ firstBound
  zeroth_bound : ∀ z ∈ parabolicCylinder radius, ∀ k l, |zeroth z k l| ≤ zeroBound

namespace HeatSystemCoefficients
variable (S : HeatSystemCoefficients)

def baseConstant : ℝ := heatUniformInteriorConstant S.ell S.upper
def interiorConstant : ℝ := S.baseConstant*(1+3*S.firstBound+3*S.zeroBound)
def absorptionConstant : ℝ := 4*S.interiorConstant+480*S.interiorConstant^2+576*S.interiorConstant*smoothStepBound

theorem baseConstant_pos : 0 < S.baseConstant := heatUniformInteriorConstant_pos S.frame S.ell_pos S.upper_nonneg
theorem interiorConstant_pos : 0 < S.interiorConstant := by
  have hL := S.baseConstant_pos
  have hB := S.firstBound_nonneg
  have hC := S.zeroBound_nonneg
  unfold interiorConstant
  positivity

theorem absorptionConstant_pos : 0 < S.absorptionConstant := by
  have hL := S.interiorConstant_pos
  have hD := smoothStepBound_pos
  unfold absorptionConstant
  positivity

theorem constants_control {d : ℝ} (hd : 0 < d) (hd1 : d ≤ 1) :
    S.baseConstant ≤ S.interiorConstant ∧
    S.baseConstant/d^2+3*S.baseConstant*S.zeroBound ≤ S.interiorConstant/d^2 ∧
    S.baseConstant/d+3*S.baseConstant*S.firstBound ≤ S.interiorConstant/d := by
  have hL := S.baseConstant_pos.le
  have hB := S.firstBound_nonneg
  have hC := S.zeroBound_nonneg
  have hd2 : d^2 ≤ 1 := by nlinarith
  have hdp : 0 < d^2 := sq_pos_of_pos hd
  unfold interiorConstant
  refine ⟨by nlinarith, ?_, ?_⟩
  · apply (le_div_iff₀ hdp).mpr
    rw [add_mul, div_mul_cancel₀ _ hdp.ne']
    have hh := mul_le_mul_of_nonneg_left hd2 (by positivity : 0 ≤ 3*S.baseConstant*S.zeroBound)
    nlinarith only [hh, mul_nonneg hL hB]
  · apply (le_div_iff₀ hd).mpr
    rw [add_mul, div_mul_cancel₀ _ hd.ne']
    have hh := mul_le_mul_of_nonneg_left hd1 (by positivity : 0 ≤ 3*S.baseConstant*S.firstBound)
    nlinarith only [hh, mul_nonneg hL hC]

end HeatSystemCoefficients
end BryantVerification.ParabolicLp
