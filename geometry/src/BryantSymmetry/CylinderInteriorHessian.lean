import BryantSymmetry.InteriorRadii

noncomputable section
open MeasureTheory Set
open scoped ENNReal
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ

/-- Interior Hessian estimate for the actual variable-coefficient PDE.
There is no norm of a derivative on the outer cylinder in the conclusion. -/
theorem cylinder_interior_hessian (b : OrthonormalBasis (Fin 3) ℝ E3)
    (a : ST3 → M3) (A : M3) (hA : A.PosDef) (f : SchwartzMap ST3 ℂ) (q : ST3 → ℂ)
    {r R ε M : ℝ} (hr : 0 ≤ r) (hrR : r < R) (hε : 0 ≤ ε) (hM : 0 ≤ M)
    (hq : MemLp ((parabolicCylinder R).indicator q) 6 volume)
    (hPDE : ∀ z ∈ parabolicCylinder R, heatVariableOperator b a f z = q z)
    (ha : ∀ i j, AEStronglyMeasurable (fun z => (a z i j : ℂ)) volume)
    (hosc : ∀ z ∈ parabolicCylinder R, ∀ i j, |a z i j - A i j| ≤ ε)
    (hsmall : heatMatrixConstant b A hA * ε ≤ 1/2)
    (hb : ∀ z ∈ parabolicCylinder R, ∀ i j, |a z i j| ≤ M) :
    heatSecondSixNormOn b f (parabolicCylinder r) ≤
      (8/7:ℝ) * heatInteriorConstant b A hA M * lpNorm ((parabolicCylinder R).indicator q) 6 volume +
      (8 * heatInteriorAbsorptionConstant b A hA M / (R-r)^2) * lpNorm ((parabolicCylinder R).indicator f) 6 volume := by
  let L := heatInteriorConstant b A hA M
  let B := heatInteriorAbsorptionConstant b A hA M
  let Q := lpNorm ((parabolicCylinder R).indicator q) 6 volume
  let F := lpNorm ((parabolicCylinder R).indicator f) 6 volume
  let H : ℕ → ℝ := fun n => heatSecondSixNormOn b f (parabolicCylinder (interiorRadius r R n))
  have hL : 0 ≤ L := (heatInteriorConstant_pos b A hA hM).le
  have hB : 0 ≤ B := (heatInteriorAbsorptionConstant_pos b A hA hM).le
  have hQ : 0 ≤ Q := lpNorm_nonneg
  have hF : 0 ≤ F := lpNorm_nonneg
  have hbound : ∀ n, H n ≤ heatSecondSixNormOn b f (parabolicCylinder R) := by
    intro n
    have hn := interiorRadius_properties hr hrR n
    exact heatSecondSixNormOn_mono b f (parabolicCylinder_open (interiorRadius r R n)).measurableSet
      (parabolicCylinder_open R).measurableSet (parabolicCylinder_mono hn.1 (hn.2.1.le.trans hn.2.2.le))
  have hstep : ∀ n, H n ≤ (1/8:ℝ)*H (n+1) + L*Q + (4*B/(R-r)^2*F)*4^n := by
    intro n
    have hn := interiorRadius_properties hr hrR n
    have hh := cylinder_hessian_feedback b a A hA f q hn.1 hn.2.1 hn.2.2.le hε hM hq hPDE ha hosc hsmall hb
    change H n ≤ (1/8:ℝ)*H (n+1) + L*Q + (B/(interiorRadius r R (n+1)-interiorRadius r R n)^2)*F at hh
    have hid : B/(interiorRadius r R (n+1)-interiorRadius r R n)^2*F = (4*B/(R-r)^2*F)*4^n := by
      rw [div_eq_mul_inv B, ← one_div, interiorRadius_inverse_gap hrR]
      ring
    rwa [hid] at hh
  have hh := geometric_iteration H (heatSecondSixNormOn b f (parabolicCylinder R))
    (L*Q) (4*B/(R-r)^2*F) (mul_nonneg hL hQ) (by positivity) hbound hstep
  simp only [H, interiorRadius_zero] at hh
  convert hh using 1
  dsimp only [L, B, Q, F]
  ring

end BryantVerification.ParabolicLp
