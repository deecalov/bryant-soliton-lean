import BryantSymmetry.ParabolicLpDecomposition
import BryantSymmetry.ParabolicStoppingException

noncomputable section
open MeasureTheory Set Filter Real BoxIntegral
open scoped ContDiff
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean

set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
local notation "ST" => WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))
local notation "Coord" => (Fin 4 → ℝ)

/-- The actual L2 image of the constructed finite bad sum has the
uniform L1 tail required in the weak (1,1) argument. -/
theorem stopping_bad_image_tail {I : Box (Fin 4)} (pi : Prepartition I) (hpi : pi.IsPartition)
    (f : Coord → ℝ) (hf : ContDiff ℝ ∞ f) {lam : ℝ}
    (hcell : ∀ J ∈ pi, ParabolicStoppingCell f lam J)
    {B : ℝ} (hB : 0≤B) (hb : ∀ x, ‖f x‖≤B) (v w : EuclideanSpace ℝ (Fin 3)) :
    IntegrableOn (heatHessL2 v w (∑ J ∈ stoppingBadBoxes pi f lam,
      coordinateLiftBad J f hf.continuous hB hb)) (stoppingException pi f lam)ᶜ volume ∧
    (∫ z : ST in (stoppingException pi f lam)ᶜ,
      ‖heatHessL2 v w (∑ J ∈ stoppingBadBoxes pi f lam, coordinateLiftBad J f hf.continuous hB hb) z‖)≤
      2*(heatHessianHormanderConst (EuclideanSpace ℝ (Fin 3))*‖v‖*‖w‖)*boxAbsMass f I := by
  classical
  let s := stoppingBadBoxes pi f lam
  let S := (stoppingException pi f lam)ᶜ
  let bad (J : Box (Fin 4)) := coordinateLiftBad J f hf.continuous hB hb
  let Tbad (J : Box (Fin 4)) := heatHessL2 v w (bad J)
  let H := heatHessianHormanderConst (EuclideanSpace ℝ (Fin 3))*‖v‖*‖w‖
  have hlocal (J : Box (Fin 4)) (hJ : J ∈ s) :
      IntegrableOn (Tbad J) S volume ∧ (∫ z : ST in S, ‖Tbad J z‖)≤2*H*boxAbsMass f J := by
    have hcJ := hcell J (stoppingBadBoxes_subset pi f lam hJ)
    have hh := heatHessianL2_parabolic_box_tail J (parabolicCellRadius_pos J)
      (stoppingCell_radius_shape hcJ) v w (coordinateLiftReal f)
      (hf.comp parabolicSpaceTimeCoordinates.contDiff) hB (fun z => hb (parabolicSpaceTimeCoordinates z))
    change IntegrableOn (Tbad J) (hessianExterior (parabolicCellRadius J) (parabolicBoxCenter J)) volume ∧
      (∫ z : ST in hessianExterior (parabolicCellRadius J) (parabolicBoxCenter J), ‖Tbad J z‖)≤
      2*H*(∫ p in parabolicHalfOpenBox J, ‖coordinateLiftReal f p‖) at hh
    rw [coordinateLift_cell_mass] at hh
    have hsub := stoppingException_compl_subset pi f lam hJ
    refine ⟨hh.1.mono_set hsub,?_⟩
    exact (setIntegral_mono_set hh.1.norm (Eventually.of_forall (fun _ => norm_nonneg _))
      (Eventually.of_forall hsub)).trans hh.2
  have hsumI : IntegrableOn (fun z : ST => ∑ J ∈ s, Tbad J z) S volume :=
    integrable_finsetSum s (fun J hJ => (hlocal J hJ).1)
  have hnormI : IntegrableOn (fun z : ST => ∑ J ∈ s, ‖Tbad J z‖) S volume :=
    integrable_finsetSum s (fun J hJ => (hlocal J hJ).1.norm)
  have hmap := map_sum (heatHessianL2Operator v w) bad s
  change heatHessL2 v w (∑ J ∈ s, bad J)=∑ J ∈ s, Tbad J at hmap
  have heq : (heatHessL2 v w (∑ J ∈ s, bad J) : ST → ℂ)=ᵐ[volume.restrict S]
      (fun z => ∑ J ∈ s, Tbad J z) := by
    rw [hmap]
    have hh := ae_restrict_of_ae (s := S) (Lp.coeFn_finsetSum s Tbad)
    filter_upwards [hh] with z hz
    simpa only [Finset.sum_apply] using hz
  refine ⟨hsumI.congr heq.symm,?_⟩
  calc
    _ = ∫ z : ST in S, ‖∑ J ∈ s, Tbad J z‖ := by
      apply integral_congr_ae
      filter_upwards [heq] with z hz
      rw [hz]
    _ ≤ ∫ z : ST in S, ∑ J ∈ s, ‖Tbad J z‖ :=
      integral_mono hsumI.norm hnormI (fun z => norm_sum_le _ _)
    _ = ∑ J ∈ s, ∫ z : ST in S, ‖Tbad J z‖ :=
      integral_finsetSum s (fun J hJ => (hlocal J hJ).1.norm)
    _ ≤ ∑ J ∈ s, 2*H*boxAbsMass f J := Finset.sum_le_sum (fun J hJ => (hlocal J hJ).2)
    _ = (2*H)*(∑ J ∈ s, boxAbsMass f J) := by rw [Finset.mul_sum]
    _ ≤ _ := mul_le_mul_of_nonneg_left (stopping_bad_mass_sum pi hpi f hf.continuous lam)
      (mul_nonneg (by norm_num : (0 : ℝ)≤2) (hessianHormanderFactor_nonneg v w))

end BryantVerification.ParabolicLp
