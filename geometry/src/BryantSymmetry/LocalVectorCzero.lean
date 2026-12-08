import BryantSymmetry.HeatWindowCzero

noncomputable section
open MeasureTheory Set
open scoped ContDiff
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)

theorem HeatSystemCoefficients.boundConstant_eq_of_bounds (S T : HeatSystemCoefficients)
    (hell : S.ell = T.ell) (hu : S.upper = T.upper) (hb : S.firstBound = T.firstBound)
    (hc : S.zeroBound = T.zeroBound) : S.boundConstant = T.boundConstant := by
  simp only [HeatSystemCoefficients.boundConstant, HeatSystemCoefficients.interiorConstant,
    HeatSystemCoefficients.absorptionConstant, HeatSystemCoefficients.baseConstant, hell, hu, hb, hc]

/-- The local mixed vector estimate from C0 bounds. Its constant is common
for all coefficient fields with the same ellipticity and lower-term bounds. -/
theorem local_vector_Wsix_from_czero (S : HeatSystemCoefficients) (u q : Fin 3 → ST3 → ℂ)
    {s r U B : ℝ} (hs : S.radius < s) (hu : ∀ k, ContDiffOn ℝ ∞ (u k) (parabolicCylinder s))
    (hU : 0 ≤ U) (hB : 0 ≤ B)
    (hqm : ∀ k, AEStronglyMeasurable ((parabolicCylinder S.radius).indicator (q k)) volume)
    (hub : ∀ k z, z ∈ parabolicCylinder S.radius → ‖u k z‖ ≤ U)
    (hqb : ∀ k z, z ∈ parabolicCylinder S.radius → ‖q k z‖ ≤ B)
    (hpde : ∀ k z, z ∈ parabolicCylinder S.radius →
      rawHeatSystemOperator S.frame S.principal S.first S.zeroth u k z = q k z)
    (hr : 0 ≤ r) (hrR : r < S.radius) :
    (S.radius-r)^2*(rawSystemT u (parabolicCylinder r)+rawSystemH S.frame u (parabolicCylinder r))+
      (S.radius-r)*rawSystemG S.frame u (parabolicCylinder r)+heatSystemValueNorm u (parabolicCylinder r) ≤
      (S.boundConstant*(3*heatCylinderVolumeFactor 1))*(U+(S.radius-r)^2*B) := by
  have hq := heatSystemValueNorm_czero q S.radius_pos.le S.radius_le_one hB hqm hqb
  have hum (k : Fin 3) := (local_smooth_memLp S.radius_pos.le hs (u k) (hu k)).1
  have huN := (heatSystemValueNorm_czero u S.radius_pos.le S.radius_le_one hU
    (fun k => (hum k).aestronglyMeasurable) hub).2
  have h := local_vector_interior_Wsix S u q hs hu hq.1 hpde hr hrR
  have hK := S.boundConstant_pos.le
  have he := mul_le_mul_of_nonneg_left (add_le_add huN
    (mul_le_mul_of_nonneg_left hq.2 (sq_nonneg (S.radius-r)))) hK
  exact (h.trans he).trans_eq (by ring)

end BryantVerification.ParabolicLp
