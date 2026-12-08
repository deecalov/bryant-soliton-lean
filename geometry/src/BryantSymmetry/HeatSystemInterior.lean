import BryantSymmetry.HeatSystemAbsorption

noncomputable section
open MeasureTheory Set
namespace BryantVerification.ParabolicLp.HeatSystemCoefficients
set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
variable (S : HeatSystemCoefficients)

theorem interior_hessian (f : Fin 3 → SchwartzMap ST3 ℂ) (q : Fin 3 → ST3 → ℂ)
    (hq : ∀ k, MemLp ((parabolicCylinder S.radius).indicator (q k)) 6 volume)
    (hpde : ∀ k z, z ∈ parabolicCylinder S.radius →
      heatSystemOperator S.frame S.principal S.first S.zeroth f k z = q k z)
    {r : ℝ} (hr : 0 ≤ r) (hrR : r < S.radius) :
    S.H f r ≤ (8/7:ℝ)*S.interiorConstant*S.Q q S.radius+
      (8*S.absorptionConstant/(S.radius-r)^2)*S.F f S.radius := by
  let hn : ℕ → ℝ := fun n => S.H f (interiorRadius r S.radius n)
  have hL := S.interiorConstant_pos.le
  have hB := S.absorptionConstant_pos.le
  have hQ := heatSystemValueNorm_nonneg q (parabolicCylinder S.radius)
  have hF := heatSystemValueNorm_nonneg (fun k => f k) (parabolicCylinder S.radius)
  have hbound : ∀ n, hn n ≤ S.H f S.radius := by
    intro n
    have h := interiorRadius_properties hr hrR n
    exact heatSystemSecondNorm_mono S.frame f (parabolicCylinder_open _).measurableSet
      (parabolicCylinder_open _).measurableSet (parabolicCylinder_mono h.1 (h.2.1.le.trans h.2.2.le))
  have hstep : ∀ n, hn n ≤ (1/8:ℝ)*hn (n+1)+S.interiorConstant*S.Q q S.radius+
      (4*S.absorptionConstant/(S.radius-r)^2*S.F f S.radius)*4^n := by
    intro n
    have h := interiorRadius_properties hr hrR n
    have hh := S.hessian_feedback f q hq hpde h.1 h.2.1 h.2.2.le
    have hid : S.absorptionConstant/(interiorRadius r S.radius (n+1)-interiorRadius r S.radius n)^2*S.F f S.radius =
        (4*S.absorptionConstant/(S.radius-r)^2*S.F f S.radius)*4^n := by
      rw [div_eq_mul_inv S.absorptionConstant, ← one_div, interiorRadius_inverse_gap hrR]
      ring
    rwa [hid] at hh
  have hh := geometric_iteration hn (S.H f S.radius) (S.interiorConstant*S.Q q S.radius)
    (4*S.absorptionConstant/(S.radius-r)^2*S.F f S.radius) (by positivity) (by positivity) hbound hstep
  simp only [hn, interiorRadius_zero] at hh
  exact hh.trans_eq (by ring)

theorem interior_gradient (f : Fin 3 → SchwartzMap ST3 ℂ) (q : Fin 3 → ST3 → ℂ)
    (hq : ∀ k, MemLp ((parabolicCylinder S.radius).indicator (q k)) 6 volume)
    (hpde : ∀ k z, z ∈ parabolicCylinder S.radius →
      heatSystemOperator S.frame S.principal S.first S.zeroth f k z = q k z)
    {r : ℝ} (hr : 0 ≤ r) (hrR : r < S.radius) :
    S.G f r ≤ ((8/7:ℝ)*S.interiorConstant*(S.radius-r))*S.Q q S.radius+
      ((32*S.absorptionConstant+15+288*smoothStepBound)/(S.radius-r))*S.F f S.radius := by
  let s := (r+S.radius)/2
  have hrs : r < s := by dsimp [s]; linarith
  have hsR : s < S.radius := by dsimp [s]; linarith
  have hs : 0 ≤ s := hr.trans hrs.le
  have hg : 0 < S.radius-r := sub_pos.mpr hrR
  have hD := smoothStepBound_pos.le
  have hgrad := heatSystem_gradient_interpolation S.frame f hr hrs hg
  change S.G f r ≤ (S.radius-r)*S.H f s+3*(5/(S.radius-r)+48*smoothStepBound/(s-r))*S.F f s at hgrad
  have hh := S.interior_hessian f q hq hpde hs hsR
  have hF : S.F f s ≤ S.F f S.radius := heatSystemValueNorm_mono (fun k => f k)
    (fun k => ((f k).memLp 6 volume).indicator (parabolicCylinder_open S.radius).measurableSet)
    (parabolicCylinder_open s).measurableSet (parabolicCylinder_mono hs hsR.le)
  have hc : 0 ≤ 3*(5/(S.radius-r)+48*smoothStepBound/(s-r)) := by positivity
  have he := add_le_add (mul_le_mul_of_nonneg_left hh hg.le) (mul_le_mul_of_nonneg_left hF hc)
  refine (hgrad.trans he).trans_eq ?_
  dsimp only [s]
  rw [show S.radius-(r+S.radius)/2=(S.radius-r)/2 by ring, show (r+S.radius)/2-r=(S.radius-r)/2 by ring]
  field_simp [hg.ne']
  ring

end BryantVerification.ParabolicLp.HeatSystemCoefficients
