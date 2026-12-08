import BryantSymmetry.RestrictedHeatTime

noncomputable section
open MeasureTheory Set
open scoped ENNReal
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ

theorem cylinder_interior_time_hessian (b : OrthonormalBasis (Fin 3) ℝ E3)
    (a : ST3 → M3) (A : M3) (hA : A.PosDef) (f : SchwartzMap ST3 ℂ) (q : ST3 → ℂ)
    {r R ε M : ℝ} (hr : 0 ≤ r) (hrR : r < R) (hε : 0 ≤ ε) (hM : 0 ≤ M)
    (hq : MemLp ((parabolicCylinder R).indicator q) 6 volume)
    (hPDE : ∀ z ∈ parabolicCylinder R, heatVariableOperator b a f z = q z)
    (ha : ∀ i j, AEStronglyMeasurable (fun z => (a z i j : ℂ)) volume)
    (hosc : ∀ z ∈ parabolicCylinder R, ∀ i j, |a z i j - A i j| ≤ ε)
    (hsmall : heatMatrixConstant b A hA * ε ≤ 1/2)
    (hb : ∀ z ∈ parabolicCylinder R, ∀ i j, |a z i j| ≤ M) :
    lpNorm ((parabolicCylinder r).indicator (heatTimeSchwartz f)) 6 volume +
      heatSecondSixNormOn b f (parabolicCylinder r) ≤
      (1 + (M+1)*(8/7:ℝ)*heatInteriorConstant b A hA M) * lpNorm ((parabolicCylinder R).indicator q) 6 volume +
      ((M+1)*8*heatInteriorAbsorptionConstant b A hA M/(R-r)^2) * lpNorm ((parabolicCylinder R).indicator f) 6 volume := by
  have hsub := parabolicCylinder_mono (V := E3) hr hrR.le
  have hqr := restricted_lpNorm_mono hq (parabolicCylinder_open r).measurableSet hsub
  have ht := restricted_heat_time b a f q (parabolicCylinder r) (parabolicCylinder_open r).measurableSet hM
    hqr.1 (fun z hz => hPDE z (hsub hz)) ha (fun z hz => hb z (hsub hz))
  have hh := cylinder_interior_hessian b a A hA f q hr hrR hε hM hq hPDE ha hosc hsmall hb
  have hm := mul_le_mul_of_nonneg_left hh (by linarith : 0 ≤ M+1)
  calc
    _ ≤ lpNorm ((parabolicCylinder R).indicator q) 6 volume + (M+1)*heatSecondSixNormOn b f (parabolicCylinder r) := by
      linarith [hqr.2]
    _ ≤ lpNorm ((parabolicCylinder R).indicator q) 6 volume + (M+1)*
        ((8/7:ℝ)*heatInteriorConstant b A hA M*lpNorm ((parabolicCylinder R).indicator q) 6 volume +
        (8*heatInteriorAbsorptionConstant b A hA M/(R-r)^2)*lpNorm ((parabolicCylinder R).indicator f) 6 volume) :=
      add_le_add le_rfl hm
    _ = _ := by ring

theorem cylinder_interior_gradient (b : OrthonormalBasis (Fin 3) ℝ E3)
    (a : ST3 → M3) (A : M3) (hA : A.PosDef) (f : SchwartzMap ST3 ℂ) (q : ST3 → ℂ)
    {r R ε M : ℝ} (hr : 0 ≤ r) (hrR : r < R) (hε : 0 ≤ ε) (hM : 0 ≤ M)
    (hq : MemLp ((parabolicCylinder R).indicator q) 6 volume)
    (hPDE : ∀ z ∈ parabolicCylinder R, heatVariableOperator b a f z = q z)
    (ha : ∀ i j, AEStronglyMeasurable (fun z => (a z i j : ℂ)) volume)
    (hosc : ∀ z ∈ parabolicCylinder R, ∀ i j, |a z i j - A i j| ≤ ε)
    (hsmall : heatMatrixConstant b A hA * ε ≤ 1/2)
    (hb : ∀ z ∈ parabolicCylinder R, ∀ i j, |a z i j| ≤ M) :
    heatFirstSixNormOn b f (parabolicCylinder r) ≤
      ((8/7:ℝ)*heatInteriorConstant b A hA M*(R-r)) * lpNorm ((parabolicCylinder R).indicator q) 6 volume +
      ((32*heatInteriorAbsorptionConstant b A hA M+15+288*smoothStepBound)/(R-r)) * lpNorm ((parabolicCylinder R).indicator f) 6 volume := by
  let s := (r+R)/2
  have hrs : r < s := by dsimp [s]; linarith
  have hsR : s < R := by dsimp [s]; linarith
  have hs : 0 ≤ s := hr.trans hrs.le
  have hg : 0 < R-r := sub_pos.mpr hrR
  have hD := smoothStepBound_pos.le
  have hgrad := cylinder_gradient_interpolation b f hr hrs hg
  have hh := cylinder_interior_hessian b a A hA f q hs hsR hε hM hq hPDE ha hosc hsmall hb
  have hF := (restricted_lpNorm_mono ((f.memLp 6 volume).indicator (parabolicCylinder_open R).measurableSet)
    (parabolicCylinder_open s).measurableSet (parabolicCylinder_mono hs hsR.le)).2
  have hcoef : 0 ≤ 3*(5/(R-r)+48*smoothStepBound/(s-r)) := by positivity
  have he := add_le_add (mul_le_mul_of_nonneg_left hh hg.le) (mul_le_mul_of_nonneg_left hF hcoef)
  refine (hgrad.trans he).trans_eq ?_
  dsimp only [s]
  rw [show R-(r+R)/2=(R-r)/2 by ring, show (r+R)/2-r=(R-r)/2 by ring]
  field_simp [hg.ne']
  ring

end BryantVerification.ParabolicLp
