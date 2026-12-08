import BryantSymmetry.ParabolicStoppingPartition

noncomputable section
open MeasureTheory Set Filter Real BoxIntegral
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false

theorem prepartition_sum_indicator_at {I J : Box (Fin 4)} (pi : Prepartition I)
    (hJ : J ∈ pi) (a : Box (Fin 4) → (Fin 4 → ℝ) → ℝ) {x : Fin 4 → ℝ} (hx : x ∈ J) :
    (∑ K ∈ pi.boxes, (K : Set (Fin 4 → ℝ)).indicator (a K) x)=a J x := by
  classical
  calc
    _ = (J : Set (Fin 4 → ℝ)).indicator (a J) x :=
      Finset.sum_eq_single_of_mem J hJ (fun K hK hne => indicator_of_notMem
        (fun hxK => hne (pi.eq_of_mem_of_mem hK hJ hxK hx)) _)
    _ = _ := indicator_of_mem hx _

theorem prepartition_sum_indicator_outside {I : Box (Fin 4)} (pi : Prepartition I)
    (a : Box (Fin 4) → (Fin 4 → ℝ) → ℝ) {x : Fin 4 → ℝ} (hx : x ∉ I) :
    (∑ K ∈ pi.boxes, (K : Set (Fin 4 → ℝ)).indicator (a K) x)=0 := by
  apply Finset.sum_eq_zero
  intro K hK
  exact indicator_of_notMem (fun hxK => hx (pi.le_of_mem hK hxK)) _

theorem prepartition_sum_indicator {I : Box (Fin 4)} (pi : Prepartition I) (hpi : pi.IsPartition)
    (f : (Fin 4 → ℝ) → ℝ) (x : Fin 4 → ℝ) :
    (∑ K ∈ pi.boxes, (K : Set (Fin 4 → ℝ)).indicator f x)=
      (I : Set (Fin 4 → ℝ)).indicator f x := by
  classical
  by_cases hx : x ∈ I
  · obtain ⟨J,hJ,hxJ⟩ := hpi x hx
    rw [prepartition_sum_indicator_at pi hJ (fun _ => f) hxJ,indicator_of_mem hx]
  · rw [prepartition_sum_indicator_outside pi (fun _ => f) hx,indicator_of_notMem hx]

theorem prepartition_filtered_indicator_at [DecidableEq (Box (Fin 4))] {I J : Box (Fin 4)} (pi : Prepartition I)
    (s : Finset (Box (Fin 4))) (hs : s⊆pi.boxes) (hJ : J ∈ pi)
    (a : Box (Fin 4) → (Fin 4 → ℝ) → ℝ) {x : Fin 4 → ℝ} (hx : x ∈ J) :
    (∑ K ∈ s, (K : Set (Fin 4 → ℝ)).indicator (a K) x)=if J∈s then a J x else 0 := by
  classical
  by_cases hJs : J ∈ s
  · rw [if_pos hJs]
    calc
      _ = (J : Set (Fin 4 → ℝ)).indicator (a J) x :=
        Finset.sum_eq_single_of_mem J hJs (fun K hK hne => indicator_of_notMem
          (fun hxK => hne (pi.eq_of_mem_of_mem (hs hK) hJ hxK hx)) _)
      _ = _ := indicator_of_mem hx _
  · rw [if_neg hJs]
    apply Finset.sum_eq_zero
    intro K hK
    apply indicator_of_notMem
    intro hxK
    have he : K=J := pi.eq_of_mem_of_mem (hs hK) hJ hxK hx
    exact hJs (he ▸ hK)

theorem prepartition_mass_sum {I : Box (Fin 4)} (pi : Prepartition I) (hpi : pi.IsPartition)
    (f : (Fin 4 → ℝ) → ℝ) (hf : Continuous f) :
    (∑ J ∈ pi.boxes, boxAbsMass f J)=boxAbsMass f I := by
  have hi (J : Box (Fin 4)) (_ : J ∈ pi.boxes) :
      Integrable ((J : Set (Fin 4 → ℝ)).indicator (fun x => ‖f x‖)) volume :=
    (integrable_indicator_iff J.measurableSet_coe).mpr (boxContinuous_integrable f hf J).norm
  calc
    _ = ∑ J ∈ pi.boxes, ∫ x : Fin 4 → ℝ, (J : Set (Fin 4 → ℝ)).indicator (fun y => ‖f y‖) x := by
      apply Finset.sum_congr rfl
      intro J hJ
      rw [integral_indicator J.measurableSet_coe]
      rfl
    _ = ∫ x : Fin 4 → ℝ, ∑ J ∈ pi.boxes, (J : Set (Fin 4 → ℝ)).indicator (fun y => ‖f y‖) x :=
      (integral_finsetSum pi.boxes hi).symm
    _ = _ := by
      simp_rw [prepartition_sum_indicator pi hpi (fun y => ‖f y‖)]
      rw [integral_indicator I.measurableSet_coe]
      rfl

end BryantVerification.ParabolicLp
