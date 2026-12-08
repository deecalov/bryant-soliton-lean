import BryantSymmetry.HeatSystemCoefficients

noncomputable section
open MeasureTheory Set
open scoped ENNReal
namespace BryantVerification.ParabolicLp
namespace HeatSystemCoefficients
set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
variable (S : HeatSystemCoefficients)

def H (f : Fin 3 → SchwartzMap ST3 ℂ) (r : ℝ) : ℝ := heatSystemSecondNorm S.frame f (parabolicCylinder r)
def G (f : Fin 3 → SchwartzMap ST3 ℂ) (r : ℝ) : ℝ := heatSystemFirstNorm S.frame f (parabolicCylinder r)
def F (_S : HeatSystemCoefficients) (f : Fin 3 → SchwartzMap ST3 ℂ) (r : ℝ) : ℝ := heatSystemValueNorm (fun k => f k) (parabolicCylinder r)
def Q (_S : HeatSystemCoefficients) (q : Fin 3 → ST3 → ℂ) (r : ℝ) : ℝ := heatSystemValueNorm q (parabolicCylinder r)

theorem localization (f : Fin 3 → SchwartzMap ST3 ℂ) (q : Fin 3 → ST3 → ℂ)
    (hq : ∀ k, MemLp ((parabolicCylinder S.radius).indicator (q k)) 6 volume)
    (hpde : ∀ k z, z ∈ parabolicCylinder S.radius →
      heatSystemOperator S.frame S.principal S.first S.zeroth f k z = q k z)
    {r s : ℝ} (hr : 0 ≤ r) (hrs : r < s) (hsR : s ≤ S.radius) :
    S.H f r ≤ S.interiorConstant*S.Q q S.radius + S.interiorConstant/(s-r)^2*S.F f S.radius +
      S.interiorConstant/(s-r)*S.G f s := by
  have hs : 0 ≤ s := hr.trans hrs.le
  have hsub := parabolicCylinder_mono (V := E3) hs hsR
  have hqs (k : Fin 3) := (restricted_lpNorm_mono (hq k) (parabolicCylinder_open s).measurableSet hsub).1
  let qe := heatSystemSource S.frame S.first S.zeroth f q
  have he (k : Fin 3) := heatSystemSource_component_bound S.frame S.first S.zeroth f q
    (parabolicCylinder s) (parabolicCylinder_open s).measurableSet S.firstBound_nonneg S.zeroBound_nonneg hqs
    S.first_meas S.zeroth_meas (fun z hz => S.first_bound z (hsub hz)) (fun z hz => S.zeroth_bound z (hsub hz)) k
  have hqe := heatSystemSource_bound S.frame S.first S.zeroth f q
    (parabolicCylinder s) (parabolicCylinder_open s).measurableSet S.firstBound_nonneg S.zeroBound_nonneg hqs
    S.first_meas S.zeroth_meas (fun z hz => S.first_bound z (hsub hz)) (fun z hz => S.zeroth_bound z (hsub hz))
  have hprincipal := heatSystemSource_pde S.frame S.principal S.first S.zeroth f q
    (parabolicCylinder S.radius) hpde
  have hh (k : Fin 3) := cylinder_uniform_localization S.frame S.principal S.frozen S.frozen_pos (f k) (qe k)
    hr hrs le_rfl S.oscillation_nonneg S.ell_pos S.upper_nonneg S.frozen_lower (he k).1
    (fun z hz => hprincipal k z (hsub hz)) S.principal_meas
    (fun z hz => S.principal_oscillation z (hsub hz)) S.small_oscillation
    (fun z hz => S.principal_symmetric z (hsub hz)) (fun z hz => S.principal_lower z (hsub hz))
    (fun z hz => S.principal_upper z (hsub hz))
  have hsum := Finset.sum_le_sum (s := Finset.univ) (fun k hk => hh k)
  simp only [Finset.sum_add_distrib, ← Finset.mul_sum] at hsum
  change S.H f r ≤ S.baseConstant*heatSystemValueNorm qe (parabolicCylinder s) +
    S.baseConstant/(s-r)^2*S.F f s+S.baseConstant/(s-r)*S.G f s at hsum
  have hF : S.F f s ≤ S.F f S.radius := heatSystemValueNorm_mono (fun k => f k)
    (fun k => ((f k).memLp 6 volume).indicator (parabolicCylinder_open S.radius).measurableSet)
    (parabolicCylinder_open s).measurableSet hsub
  have hQ : S.Q q s ≤ S.Q q S.radius := heatSystemValueNorm_mono q hq (parabolicCylinder_open s).measurableSet hsub
  change heatSystemValueNorm qe (parabolicCylinder s) ≤ S.Q q s+3*S.firstBound*S.G f s+3*S.zeroBound*S.F f s at hqe
  have hL := S.baseConstant_pos.le
  have hC := S.zeroBound_nonneg
  have hG := heatSystemFirstNorm_nonneg S.frame f (parabolicCylinder s)
  have hFr := heatSystemValueNorm_nonneg (fun k => f k) (parabolicCylinder S.radius)
  have hQr := heatSystemValueNorm_nonneg q (parabolicCylinder S.radius)
  have hd := sub_pos.mpr hrs
  have hd1 : s-r ≤ 1 := by linarith [S.radius_le_one]
  obtain ⟨hctl0,hctl2,hctl1⟩ := S.constants_control hd hd1
  calc
    S.H f r ≤ S.baseConstant*heatSystemValueNorm qe (parabolicCylinder s)+
      S.baseConstant/(s-r)^2*S.F f s+S.baseConstant/(s-r)*S.G f s := hsum
    _ ≤ S.baseConstant*(S.Q q S.radius+3*S.firstBound*S.G f s+3*S.zeroBound*S.F f S.radius)+
        S.baseConstant/(s-r)^2*S.F f S.radius+S.baseConstant/(s-r)*S.G f s := by
      gcongr
      · exact hqe.trans (by gcongr)
    _ = S.baseConstant*S.Q q S.radius+(S.baseConstant/(s-r)^2+3*S.baseConstant*S.zeroBound)*S.F f S.radius+
        (S.baseConstant/(s-r)+3*S.baseConstant*S.firstBound)*S.G f s := by ring
    _ ≤ _ := by gcongr

end HeatSystemCoefficients
end BryantVerification.ParabolicLp
