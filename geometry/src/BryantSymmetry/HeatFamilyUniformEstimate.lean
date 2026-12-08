import BryantSymmetry.LocalVectorInterior
import BryantSymmetry.LocalVectorLp
import BryantSymmetry.HeatWindowCzero

noncomputable section
set_option autoImplicit false
open MeasureTheory Set
open scoped ContDiff
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)

/-- The analytic constant is independent of the coefficients themselves and
of their frozen matrices, once the four common numerical bounds are fixed. -/
theorem heatSystem_boundConstant_eq (S T : HeatSystemCoefficients)
    (he : S.ell = T.ell) (hu : S.upper = T.upper)
    (hB : S.firstBound = T.firstBound) (hC : S.zeroBound = T.zeroBound) :
    S.boundConstant = T.boundConstant := by
  simp only [HeatSystemCoefficients.boundConstant,HeatSystemCoefficients.absorptionConstant,
    HeatSystemCoefficients.interiorConstant,HeatSystemCoefficients.baseConstant,he,hu,hB,hC]

/-- A single full W^{2,1}_6 estimate for a family, with only C0 amplitudes
and C0 sources on the right. This is the analytic family theorem; geometric
identification and the construction of the coefficient packages are separate. -/
theorem local_vector_family_Wsix (S : ℕ → HeatSystemCoefficients)
    (u q : ℕ → Fin 3 → ST3 → ℂ) {R s : ℝ}
    (hR : ∀ n, (S n).radius = R) (hs : R < s)
    (hell : ∀ n, (S n).ell = (S 0).ell) (hupper : ∀ n, (S n).upper = (S 0).upper)
    (hfirst : ∀ n, (S n).firstBound = (S 0).firstBound)
    (hzero : ∀ n, (S n).zeroBound = (S 0).zeroBound)
    (hu : ∀ n k, ContDiffOn ℝ ∞ (u n k) (parabolicCylinder s))
    (hq : ∀ n k, ContDiffOn ℝ ∞ (q n k) (parabolicCylinder s))
    (hpde : ∀ n k z, z ∈ parabolicCylinder R →
      rawHeatSystemOperator (S n).frame (S n).principal (S n).first (S n).zeroth (u n) k z = q n k z) :
    ∃ C : ℝ, 0 < C ∧ ∀ (A B : ℕ → ℝ), (∀ n, 0 ≤ A n) → (∀ n, 0 ≤ B n) →
      (∀ n k z, z ∈ parabolicCylinder R → ‖u n k z‖ ≤ A n) →
      (∀ n k z, z ∈ parabolicCylinder R → ‖q n k z‖ ≤ B n) →
      ∀ n r, 0 ≤ r → r < R →
        (R-r)^2*(rawSystemT (u n) (parabolicCylinder r)+rawSystemH (S n).frame (u n) (parabolicCylinder r))+
          (R-r)*rawSystemG (S n).frame (u n) (parabolicCylinder r)+heatSystemValueNorm (u n) (parabolicCylinder r) ≤
          C*(A n+(R-r)^2*B n) := by
  have hRpos : 0 < R := by rw [← hR 0]; exact (S 0).radius_pos
  have hR1 : R ≤ 1 := by rw [← hR 0]; exact (S 0).radius_le_one
  have hV : 0 ≤ 3*heatCylinderVolumeFactor 1 := mul_nonneg (by norm_num) (heatCylinderVolumeFactor_nonneg 1)
  let C := (S 0).boundConstant*(3*heatCylinderVolumeFactor 1)
  refine ⟨C+1,by have := (S 0).boundConstant_pos; dsimp [C]; positivity,?_⟩
  intro A B hA hB hAmp hSrc n r hr hrR
  have hum (k : Fin 3) := (local_smooth_memLp hRpos.le hs (u n k) (hu n k)).1
  have hqm (k : Fin 3) := (local_smooth_memLp hRpos.le hs (q n k) (hq n k)).1
  have hUN := (heatSystemValueNorm_czero (u n) hRpos.le hR1 (hA n)
    (fun k => (hum k).aestronglyMeasurable) (hAmp n)).2
  have hQN := (heatSystemValueNorm_czero (q n) hRpos.le hR1 (hB n)
    (fun k => (hqm k).aestronglyMeasurable) (hSrc n)).2
  have hh := local_vector_interior_Wsix (S n) (u n) (q n)
    (by rw [hR]; exact hs) (hu n) (by intro k; rw [hR]; exact hqm k)
    (by intro k z hz; rw [hR] at hz; exact hpde n k z hz) hr (by rw [hR]; exact hrR)
  rw [hR,heatSystem_boundConstant_eq (S n) (S 0) (hell n) (hupper n) (hfirst n) (hzero n)] at hh
  have hh' : _ ≤ C*(A n+(R-r)^2*B n) :=
    (hh.trans (mul_le_mul_of_nonneg_left (add_le_add hUN
      (mul_le_mul_of_nonneg_left hQN (sq_nonneg (R-r)))) (S 0).boundConstant_pos.le)).trans_eq (by dsimp [C]; ring)
  exact hh'.trans (mul_le_mul_of_nonneg_right (by linarith : C ≤ C+1)
    (add_nonneg (hA n) (mul_nonneg (sq_nonneg _) (hB n))))

end BryantVerification.ParabolicLp
