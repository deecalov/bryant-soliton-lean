import BryantSymmetry.HeatEntryBounds

noncomputable section
open MeasureTheory Set
open scoped ENNReal
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ

theorem cylinder_uniform_localization (b : OrthonormalBasis (Fin 3) ℝ E3)
    (a : ST3 → M3) (A : M3) (hA : A.PosDef) (f : SchwartzMap ST3 ℂ) (q : ST3 → ℂ)
    {r s R ε ell upper : ℝ} (hr : 0 ≤ r) (hrs : r < s) (hsR : s ≤ R)
    (hε : 0 ≤ ε) (hell0 : 0 < ell) (hupper0 : 0 ≤ upper) (hellA : HeatEllipticLower b A ell)
    (hq : MemLp ((parabolicCylinder R).indicator q) 6 volume)
    (hPDE : ∀ z ∈ parabolicCylinder R, heatVariableOperator b a f z = q z)
    (ha : ∀ i j, AEStronglyMeasurable (fun z => (a z i j : ℂ)) volume)
    (hosc : ∀ z ∈ parabolicCylinder R, ∀ i j, |a z i j - A i j| ≤ ε)
    (hsmall : heatEllipticConstant ell * ε ≤ 1/2)
    (hsym : ∀ z ∈ parabolicCylinder R, (a z).IsHermitian)
    (hell : ∀ z ∈ parabolicCylinder R, HeatEllipticLower b (a z) ell)
    (hupper : ∀ z ∈ parabolicCylinder R, HeatEllipticUpper b (a z) upper) :
    heatSecondSixNormOn b f (parabolicCylinder r) ≤
      heatUniformInteriorConstant ell upper * lpNorm ((parabolicCylinder R).indicator q) 6 volume +
      heatUniformInteriorConstant ell upper/(s-r)^2 * lpNorm ((parabolicCylinder R).indicator f) 6 volume +
      heatUniformInteriorConstant ell upper/(s-r) * heatFirstSixNormOn b f (parabolicCylinder s) := by
  have hCA := heatMatrixConstant_uniform b A hA hell0 hellA
  have hsmall' : heatMatrixConstant b A hA * ε ≤ 1/2 :=
    (mul_le_mul_of_nonneg_right hCA hε).trans hsmall
  have hb : ∀ z ∈ parabolicCylinder R, ∀ i j, |a z i j| ≤ upper := fun z hz =>
    heatMatrix_entry_bound b (a z) (hsym z hz) hell0.le hupper0 (hell z hz) (hupper z hz)
  have h := cylinder_principal_localization b a A hA f q hr hrs hsR hε hupper0 hq hPDE ha hosc hsmall' hb
  have hL := heatInteriorConstant_uniform b A hA hell0 hellA hupper0
  have hG := heatFirstSixNormOn_nonneg b f (parabolicCylinder s)
  have hF : 0 ≤ lpNorm ((parabolicCylinder R).indicator f) 6 volume := lpNorm_nonneg
  have hQ : 0 ≤ lpNorm ((parabolicCylinder R).indicator q) 6 volume := lpNorm_nonneg
  have hg := (sub_pos.mpr hrs).le
  refine h.trans ?_
  gcongr

end BryantVerification.ParabolicLp
