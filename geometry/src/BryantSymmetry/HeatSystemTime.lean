import BryantSymmetry.HeatSystemInterior

noncomputable section
open MeasureTheory Set
namespace BryantVerification.ParabolicLp.HeatSystemCoefficients
set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
variable (S : HeatSystemCoefficients)

def T (_S : HeatSystemCoefficients) (f : Fin 3 → SchwartzMap ST3 ℂ) (r : ℝ) : ℝ :=
  heatSystemTimeNorm f (parabolicCylinder r)

theorem time_from_pde (f : Fin 3 → SchwartzMap ST3 ℂ) (q : Fin 3 → ST3 → ℂ)
    (hq : ∀ k, MemLp ((parabolicCylinder S.radius).indicator (q k)) 6 volume)
    (hpde : ∀ k z, z ∈ parabolicCylinder S.radius →
      heatSystemOperator S.frame S.principal S.first S.zeroth f k z = q k z)
    {r : ℝ} (hr : 0 ≤ r) (hrR : r ≤ S.radius) :
    S.T f r ≤ S.Q q r+S.upper*S.H f r+3*S.firstBound*S.G f r+3*S.zeroBound*S.F f r := by
  have hsub := parabolicCylinder_mono (V := E3) hr hrR
  have hqr (k : Fin 3) := (restricted_lpNorm_mono (hq k) (parabolicCylinder_open r).measurableSet hsub).1
  let qe := heatSystemSource S.frame S.first S.zeroth f q
  have he (k : Fin 3) := heatSystemSource_component_bound S.frame S.first S.zeroth f q
    (parabolicCylinder r) (parabolicCylinder_open r).measurableSet S.firstBound_nonneg S.zeroBound_nonneg hqr
    S.first_meas S.zeroth_meas (fun z hz => S.first_bound z (hsub hz)) (fun z hz => S.zeroth_bound z (hsub hz)) k
  have hprincipal := heatSystemSource_pde S.frame S.principal S.first S.zeroth f q (parabolicCylinder S.radius) hpde
  have hb : ∀ z ∈ parabolicCylinder r, ∀ i j, |S.principal z i j| ≤ S.upper := fun z hz =>
    heatMatrix_entry_bound S.frame _ (S.principal_symmetric z (hsub hz)) S.ell_pos.le S.upper_nonneg
      (S.principal_lower z (hsub hz)) (S.principal_upper z (hsub hz))
  have hh (k : Fin 3) := restricted_heat_time S.frame S.principal (f k) (qe k)
    (parabolicCylinder r) (parabolicCylinder_open r).measurableSet S.upper_nonneg (he k).1
    (fun z hz => hprincipal k z (hsub hz)) S.principal_meas hb
  have hsum := Finset.sum_le_sum (s := Finset.univ) (fun k hk => hh k)
  simp only [Finset.sum_add_distrib, ← Finset.mul_sum] at hsum
  change S.T f r ≤ heatSystemValueNorm qe (parabolicCylinder r)+S.upper*S.H f r at hsum
  have hqe := heatSystemSource_bound S.frame S.first S.zeroth f q
    (parabolicCylinder r) (parabolicCylinder_open r).measurableSet S.firstBound_nonneg S.zeroBound_nonneg hqr
    S.first_meas S.zeroth_meas (fun z hz => S.first_bound z (hsub hz)) (fun z hz => S.zeroth_bound z (hsub hz))
  exact (hsum.trans (add_le_add hqe le_rfl)).trans_eq (by dsimp [Q,G,F,H]; ring)

end BryantVerification.ParabolicLp.HeatSystemCoefficients
