import BryantSymmetry.ParabolicExceptionalBoxes
import BryantSymmetry.ParabolicSourceDecomposition

noncomputable section
open MeasureTheory Set Filter Real BoxIntegral
open scoped ENNReal
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
local notation "ST" => WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))
local notation "Coord" => (Fin 4 → ℝ)

def parabolicCellRadius (J : Box (Fin 4)) : ℝ := J.upper 1-J.lower 1

theorem parabolicCellRadius_pos (J : Box (Fin 4)) : 0<parabolicCellRadius J :=
  sub_pos.mpr (J.lower_lt_upper 1)

theorem stoppingCell_radius_shape {f : Coord → ℝ} {lam : ℝ} {J : Box (Fin 4)}
    (hJ : ParabolicStoppingCell f lam J) : ParabolicBoxScale J (parabolicCellRadius J) := by
  obtain ⟨r,_,hshape,_,_⟩ := hJ
  have he : parabolicCellRadius J=r := hshape.2 0
  rw [he]
  exact hshape

def stoppingException {I : Box (Fin 4)} (pi : Prepartition I) (f : Coord → ℝ) (lam : ℝ) : Set ST :=
  ⋃ J ∈ stoppingBadBoxes pi f lam, hessianException (parabolicCellRadius J) (parabolicBoxCenter J)

theorem stoppingException_measurable {I : Box (Fin 4)} (pi : Prepartition I) (f : Coord → ℝ) (lam : ℝ) :
    MeasurableSet (stoppingException pi f lam) :=
  (stoppingBadBoxes pi f lam).measurableSet_biUnion
    (fun J _ => hessianException_measurable (parabolicCellRadius J) (parabolicBoxCenter J))

theorem stoppingException_compl_subset {I J : Box (Fin 4)} (pi : Prepartition I) (f : Coord → ℝ) (lam : ℝ)
    (hJ : J ∈ stoppingBadBoxes pi f lam) :
    (stoppingException pi f lam)ᶜ ⊆ hessianExterior (parabolicCellRadius J) (parabolicBoxCenter J) := by
  intro z hz
  apply outside_hessianException
  intro h
  exact hz (mem_iUnion.mpr ⟨J,mem_iUnion.mpr ⟨hJ,h⟩⟩)

/-- The finite exceptional set has the actual parabolic volume factor
4096. This is a Lebesgue-measure inequality for the constructed boxes. -/
theorem stoppingException_measure_bound {I : Box (Fin 4)} (pi : Prepartition I) (hpi : pi.IsPartition)
    (f : Coord → ℝ) (hf : Continuous f) {lam : ℝ} (hlam : 0<lam)
    (hcell : ∀ J ∈ pi, ParabolicStoppingCell f lam J) :
    volume (stoppingException pi f lam)≤ENNReal.ofReal (4096*boxAbsMass f I/lam) := by
  let s := stoppingBadBoxes pi f lam
  have heach (J : Box (Fin 4)) (hJ : J ∈ s) :
      volume (hessianException (parabolicCellRadius J) (parabolicBoxCenter J))=
        ENNReal.ofReal (4096*(volume (J : Set Coord)).toReal) := by
    rw [hessianException_measure (parabolicCellRadius_pos J),
      parabolicBox_volume_real J (stoppingCell_radius_shape (hcell J (stoppingBadBoxes_subset pi f lam hJ)))]
  calc
    _ ≤ ∑ J ∈ s, volume (hessianException (parabolicCellRadius J) (parabolicBoxCenter J)) :=
      measure_biUnion_finset_le s _
    _ = ∑ J ∈ s, ENNReal.ofReal (4096*(volume (J : Set Coord)).toReal) :=
      Finset.sum_congr rfl heach
    _ = ENNReal.ofReal (∑ J ∈ s, 4096*(volume (J : Set Coord)).toReal) :=
      (ENNReal.ofReal_sum_of_nonneg (fun J _ => by positivity)).symm
    _ = ENNReal.ofReal (4096*(∑ J ∈ s, (volume (J : Set Coord)).toReal)) := by rw [Finset.mul_sum]
    _ ≤ _ := by
      apply ENNReal.ofReal_le_ofReal
      have hv := stopping_bad_volume_sum pi hpi f hf lam
      have hs : (∑ J ∈ s, (volume (J : Set Coord)).toReal)≤boxAbsMass f I/lam :=
        (le_div_iff₀ hlam).mpr (by nlinarith)
      exact (mul_le_mul_of_nonneg_left hs (by norm_num : (0 : ℝ)≤4096)).trans_eq (by ring)

end BryantVerification.ParabolicLp
