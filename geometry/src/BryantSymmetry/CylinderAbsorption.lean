import BryantSymmetry.CylinderLocalEstimates

noncomputable section
open MeasureTheory Set
open scoped ENNReal
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ

def heatInteriorAbsorptionConstant (b : OrthonormalBasis (Fin 3) ℝ E3) (A : M3) (hA : A.PosDef) (M : ℝ) : ℝ :=
  4 * heatInteriorConstant b A hA M + 480 * (heatInteriorConstant b A hA M)^2 +
    576 * heatInteriorConstant b A hA M * smoothStepBound

theorem heatInteriorAbsorptionConstant_pos (b : OrthonormalBasis (Fin 3) ℝ E3) (A : M3) (hA : A.PosDef)
    {M : ℝ} (hM : 0 ≤ M) : 0 < heatInteriorAbsorptionConstant b A hA M := by
  have hL := heatInteriorConstant_pos b A hA hM
  have hD := smoothStepBound_pos
  unfold heatInteriorAbsorptionConstant
  positivity

/-- Gradient interpolation and two actual nested cutoffs give a strict
Hessian contraction. The coefficient 1/8 is a conclusion of the proof. -/
theorem cylinder_hessian_feedback (b : OrthonormalBasis (Fin 3) ℝ E3)
    (a : ST3 → M3) (A : M3) (hA : A.PosDef) (f : SchwartzMap ST3 ℂ) (q : ST3 → ℂ)
    {r t R ε M : ℝ} (hr : 0 ≤ r) (hrt : r < t) (htR : t ≤ R) (hε : 0 ≤ ε) (hM : 0 ≤ M)
    (hq : MemLp ((parabolicCylinder R).indicator q) 6 volume)
    (hPDE : ∀ z ∈ parabolicCylinder R, heatVariableOperator b a f z = q z)
    (ha : ∀ i j, AEStronglyMeasurable (fun z => (a z i j : ℂ)) volume)
    (hosc : ∀ z ∈ parabolicCylinder R, ∀ i j, |a z i j - A i j| ≤ ε)
    (hsmall : heatMatrixConstant b A hA * ε ≤ 1/2)
    (hb : ∀ z ∈ parabolicCylinder R, ∀ i j, |a z i j| ≤ M) :
    heatSecondSixNormOn b f (parabolicCylinder r) ≤
      (1/8:ℝ) * heatSecondSixNormOn b f (parabolicCylinder t) +
      heatInteriorConstant b A hA M * lpNorm ((parabolicCylinder R).indicator q) 6 volume +
      (heatInteriorAbsorptionConstant b A hA M / (t-r)^2) * lpNorm ((parabolicCylinder R).indicator f) 6 volume := by
  let s := (r+t)/2
  let L := heatInteriorConstant b A hA M
  let δ := t-r
  let e := δ / (16*L)
  have hL : 0 < L := heatInteriorConstant_pos b A hA hM
  have hδ : 0 < δ := sub_pos.mpr hrt
  have he : 0 < e := by dsimp [e]; positivity
  have hrs : r < s := by dsimp [s]; linarith
  have hst : s < t := by dsimp [s]; linarith
  have hs : 0 ≤ s := hr.trans hrs.le
  have ht : 0 ≤ t := hs.trans hst.le
  have hD := smoothStepBound_pos.le
  have hbase := cylinder_principal_localization b a A hA f q hr hrs (hst.le.trans htR) hε hM hq hPDE ha hosc hsmall hb
  have hgrad := cylinder_gradient_interpolation b f hs hst he
  have hF := (restricted_lpNorm_mono ((f.memLp 6 volume).indicator (parabolicCylinder_open R).measurableSet)
    (parabolicCylinder_open t).measurableSet (parabolicCylinder_mono ht htR)).2
  have hcoef : 0 ≤ 3 * (5/e + 48 * smoothStepBound / (t-s)) := by positivity
  have hgrad' := hgrad.trans (add_le_add le_rfl (mul_le_mul_of_nonneg_left hF hcoef))
  have hmul := mul_le_mul_of_nonneg_left hgrad' (div_nonneg hL.le (sub_pos.mpr hrs).le)
  have hh := hbase.trans (add_le_add le_rfl hmul)
  change heatSecondSixNormOn b f (parabolicCylinder r) ≤
    L * lpNorm ((parabolicCylinder R).indicator q) 6 volume +
      L/(s-r)^2 * lpNorm ((parabolicCylinder R).indicator f) 6 volume +
      L/(s-r) * (e * heatSecondSixNormOn b f (parabolicCylinder t) +
        3*(5/e+48*smoothStepBound/(t-s))*lpNorm ((parabolicCylinder R).indicator f) 6 volume) at hh
  refine hh.trans_eq ?_
  unfold heatInteriorAbsorptionConstant
  change _ = (1/8:ℝ) * heatSecondSixNormOn b f (parabolicCylinder t) +
    L * lpNorm ((parabolicCylinder R).indicator q) 6 volume +
    ((4*L+480*L^2+576*L*smoothStepBound)/(t-r)^2)*lpNorm ((parabolicCylinder R).indicator f) 6 volume
  dsimp only [s, e, δ]
  rw [show (r+t)/2-r=(t-r)/2 by ring, show t-(r+t)/2=(t-r)/2 by ring]
  field_simp [hL.ne', (sub_pos.mpr hrt).ne']
  ring

end BryantVerification.ParabolicLp
