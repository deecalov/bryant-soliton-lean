import BryantSymmetry.HeatSystemTime

noncomputable section
open MeasureTheory Set
namespace BryantVerification.ParabolicLp.HeatSystemCoefficients
set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
variable (S : HeatSystemCoefficients)

def boundConstant : ℝ :=
  (1+(S.upper+1)*((8/7:ℝ)*S.interiorConstant)+(3*S.firstBound+1)*((8/7:ℝ)*S.interiorConstant))+
  ((S.upper+1)*(8*S.absorptionConstant)+(3*S.firstBound+1)*(32*S.absorptionConstant+15+288*smoothStepBound)+
    (3*S.zeroBound+1))

theorem boundConstant_pos : 0 < S.boundConstant := by
  have hL := S.interiorConstant_pos
  have hB := S.absorptionConstant_pos
  have hD := smoothStepBound_pos
  have hu := S.upper_nonneg
  have hb := S.firstBound_nonneg
  have hc := S.zeroBound_nonneg
  unfold boundConstant
  positivity

/-- Full mixed-component system estimate, with actual derivative norms and
no derivatives on the outer cylinder in the right-hand side. -/
theorem interior_Wsix (f : Fin 3 → SchwartzMap ST3 ℂ) (q : Fin 3 → ST3 → ℂ)
    (hq : ∀ k, MemLp ((parabolicCylinder S.radius).indicator (q k)) 6 volume)
    (hpde : ∀ k z, z ∈ parabolicCylinder S.radius →
      heatSystemOperator S.frame S.principal S.first S.zeroth f k z = q k z)
    {r : ℝ} (hr : 0 ≤ r) (hrR : r < S.radius) :
    (S.radius-r)^2*(S.T f r+S.H f r)+(S.radius-r)*S.G f r+S.F f r ≤
      S.boundConstant*(S.F f S.radius+(S.radius-r)^2*S.Q q S.radius) := by
  let d := S.radius-r
  let A := (8/7:ℝ)*S.interiorConstant
  let E := 8*S.absorptionConstant
  let J := 32*S.absorptionConstant+15+288*smoothStepBound
  have hd : 0 < d := sub_pos.mpr hrR
  have hd1 : d ≤ 1 := by dsimp [d]; linarith [S.radius_le_one]
  have hL := S.interiorConstant_pos.le
  have hB := S.absorptionConstant_pos.le
  have hD := smoothStepBound_pos.le
  have hu := S.upper_nonneg
  have hb := S.firstBound_nonneg
  have hc := S.zeroBound_nonneg
  have hG := heatSystemFirstNorm_nonneg S.frame f (parabolicCylinder r)
  have hF := heatSystemValueNorm_nonneg (fun k => f k) (parabolicCylinder S.radius)
  have hQ := heatSystemValueNorm_nonneg q (parabolicCylinder S.radius)
  have hh := mul_le_mul_of_nonneg_left (S.interior_hessian f q hq hpde hr hrR) (sq_nonneg d)
  have hg := mul_le_mul_of_nonneg_left (S.interior_gradient f q hq hpde hr hrR) hd.le
  have hhw : d^2*S.H f r ≤ A*(d^2*S.Q q S.radius)+E*S.F f S.radius := by
    refine hh.trans_eq ?_
    dsimp only [d,A,E]
    field_simp [(sub_pos.mpr hrR).ne']
  have hgw : d*S.G f r ≤ A*(d^2*S.Q q S.radius)+J*S.F f S.radius := by
    refine hg.trans_eq ?_
    dsimp only [d,A,J]
    field_simp [(sub_pos.mpr hrR).ne']
  have hsub := parabolicCylinder_mono (V := E3) hr hrR.le
  have hFr : S.F f r ≤ S.F f S.radius := heatSystemValueNorm_mono (fun k => f k)
    (fun k => ((f k).memLp 6 volume).indicator (parabolicCylinder_open S.radius).measurableSet)
    (parabolicCylinder_open r).measurableSet hsub
  have hQr : S.Q q r ≤ S.Q q S.radius := heatSystemValueNorm_mono q hq
    (parabolicCylinder_open r).measurableSet hsub
  have ht := S.time_from_pde f q hq hpde hr hrR.le
  have ht' : S.T f r ≤ S.Q q S.radius+S.upper*S.H f r+3*S.firstBound*S.G f r+3*S.zeroBound*S.F f S.radius := by
    exact ht.trans (by gcongr)
  have htw := mul_le_mul_of_nonneg_left ht' (sq_nonneg d)
  have hgd : d^2*S.G f r ≤ d*S.G f r := mul_le_mul_of_nonneg_right (by nlinarith : d^2 ≤ d) hG
  have hfd : d^2*S.F f S.radius ≤ S.F f S.radius := mul_le_mul_of_nonneg_right (by nlinarith : d^2 ≤ 1) hF |>.trans_eq (one_mul _)
  have hbd := mul_le_mul_of_nonneg_left hgd (by positivity : 0 ≤ 3*S.firstBound)
  have hcd := mul_le_mul_of_nonneg_left hfd (by positivity : 0 ≤ 3*S.zeroBound)
  have hAc : 0 ≤ 1+(S.upper+1)*A+(3*S.firstBound+1)*A := by dsimp [A]; positivity
  have hFc : 0 ≤ (S.upper+1)*E+(3*S.firstBound+1)*J+(3*S.zeroBound+1) := by dsimp [E,J]; positivity
  calc
    d^2*(S.T f r+S.H f r)+d*S.G f r+S.F f r ≤ d^2*S.Q q S.radius+
        (S.upper+1)*(d^2*S.H f r)+(3*S.firstBound+1)*(d*S.G f r)+(3*S.zeroBound+1)*S.F f S.radius := by
      nlinarith only [htw,hbd,hcd,hFr]
    _ ≤ d^2*S.Q q S.radius+(S.upper+1)*(A*(d^2*S.Q q S.radius)+E*S.F f S.radius)+
        (3*S.firstBound+1)*(A*(d^2*S.Q q S.radius)+J*S.F f S.radius)+(3*S.zeroBound+1)*S.F f S.radius := by
      gcongr
    _ ≤ S.boundConstant*(S.F f S.radius+d^2*S.Q q S.radius) := by
      unfold boundConstant
      change _ ≤ ((1+(S.upper+1)*A+(3*S.firstBound+1)*A)+
        ((S.upper+1)*E+(3*S.firstBound+1)*J+(3*S.zeroBound+1)))*(S.F f S.radius+d^2*S.Q q S.radius)
      have hn1 : 0 ≤ (1+(S.upper+1)*A+(3*S.firstBound+1)*A)*S.F f S.radius := mul_nonneg hAc hF
      have hn2 : 0 ≤ ((S.upper+1)*E+(3*S.firstBound+1)*J+(3*S.zeroBound+1))*(d^2*S.Q q S.radius) :=
        mul_nonneg hFc (mul_nonneg (sq_nonneg d) hQ)
      nlinarith only [hn1,hn2]

end BryantVerification.ParabolicLp.HeatSystemCoefficients
