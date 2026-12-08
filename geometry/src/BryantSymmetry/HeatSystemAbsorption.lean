import BryantSymmetry.HeatSystemLocalization

noncomputable section
open MeasureTheory Set
namespace BryantVerification.ParabolicLp.HeatSystemCoefficients
set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
variable (S : HeatSystemCoefficients)

theorem hessian_feedback (f : Fin 3 → SchwartzMap ST3 ℂ) (q : Fin 3 → ST3 → ℂ)
    (hq : ∀ k, MemLp ((parabolicCylinder S.radius).indicator (q k)) 6 volume)
    (hpde : ∀ k z, z ∈ parabolicCylinder S.radius →
      heatSystemOperator S.frame S.principal S.first S.zeroth f k z = q k z)
    {r t : ℝ} (hr : 0 ≤ r) (hrt : r < t) (htR : t ≤ S.radius) :
    S.H f r ≤ (1/8:ℝ)*S.H f t+S.interiorConstant*S.Q q S.radius+
      S.absorptionConstant/(t-r)^2*S.F f S.radius := by
  let s := (r+t)/2
  let L := S.interiorConstant
  let e := (t-r)/(16*L)
  have hL : 0 < L := S.interiorConstant_pos
  have hg : 0 < t-r := sub_pos.mpr hrt
  have he : 0 < e := by dsimp [e]; positivity
  have hrs : r < s := by dsimp [s]; linarith
  have hst : s < t := by dsimp [s]; linarith
  have hs : 0 ≤ s := hr.trans hrs.le
  have ht : 0 ≤ t := hs.trans hst.le
  have hD := smoothStepBound_pos.le
  have hb := S.localization f q hq hpde hr hrs (hst.le.trans htR)
  have hgrad := heatSystem_gradient_interpolation S.frame f hs hst he
  change S.G f s ≤ e*S.H f t+3*(5/e+48*smoothStepBound/(t-s))*S.F f t at hgrad
  have hF : S.F f t ≤ S.F f S.radius := heatSystemValueNorm_mono (fun k => f k)
    (fun k => ((f k).memLp 6 volume).indicator (parabolicCylinder_open S.radius).measurableSet)
    (parabolicCylinder_open t).measurableSet (parabolicCylinder_mono ht htR)
  have hc : 0 ≤ 3*(5/e+48*smoothStepBound/(t-s)) := by positivity
  have hgrad' := hgrad.trans (add_le_add le_rfl (mul_le_mul_of_nonneg_left hF hc))
  have hmul := mul_le_mul_of_nonneg_left hgrad' (div_nonneg hL.le (sub_pos.mpr hrs).le)
  have hh := hb.trans (add_le_add le_rfl hmul)
  refine hh.trans_eq ?_
  unfold absorptionConstant
  change L*S.Q q S.radius+L/(s-r)^2*S.F f S.radius+
    L/(s-r)*(e*S.H f t+3*(5/e+48*smoothStepBound/(t-s))*S.F f S.radius) =
      (1/8:ℝ)*S.H f t+L*S.Q q S.radius+(4*L+480*L^2+576*L*smoothStepBound)/(t-r)^2*S.F f S.radius
  dsimp only [s,e]
  rw [show (r+t)/2-r=(t-r)/2 by ring, show t-(r+t)/2=(t-r)/2 by ring]
  field_simp [hL.ne', hg.ne']
  ring

end BryantVerification.ParabolicLp.HeatSystemCoefficients
