import BryantSymmetry.ParabolicGoodSourceL2

noncomputable section
open MeasureTheory Set Filter Real BoxIntegral
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false

def stoppingBadBoxes {I : Box (Fin 4)} (pi : Prepartition I)
    (f : (Fin 4 → ℝ) → ℝ) (lam : ℝ) : Finset (Box (Fin 4)) := by
  classical
  exact pi.boxes.filter (fun J => lam<boxAbsAverage f J)

theorem mem_stoppingBadBoxes {I J : Box (Fin 4)} (pi : Prepartition I)
    (f : (Fin 4 → ℝ) → ℝ) (lam : ℝ) :
    J ∈ stoppingBadBoxes pi f lam ↔ J ∈ pi ∧ lam<boxAbsAverage f J := by
  classical
  exact Finset.mem_filter

theorem stoppingBadBoxes_subset {I : Box (Fin 4)} (pi : Prepartition I)
    (f : (Fin 4 → ℝ) → ℝ) (lam : ℝ) : stoppingBadBoxes pi f lam ⊆ pi.boxes := by
  intro J hJ
  exact ((mem_stoppingBadBoxes pi f lam).mp hJ).1

def stoppingBadSum {I : Box (Fin 4)} (pi : Prepartition I)
    (f : (Fin 4 → ℝ) → ℝ) (lam : ℝ) (x : Fin 4 → ℝ) : ℝ :=
  ∑ J ∈ stoppingBadBoxes pi f lam, (J : Set (Fin 4 → ℝ)).indicator (fun y => f y-(⨍ z in J, f z)) x

/-- The actual finite good/bad source identity on the root; the support
condition needed to replace the root restriction by f is separate. -/
theorem stopping_source_decomposition {I : Box (Fin 4)} (pi : Prepartition I) (hpi : pi.IsPartition)
    (f : (Fin 4 → ℝ) → ℝ) (lam : ℝ) (x : Fin 4 → ℝ) :
    (I : Set (Fin 4 → ℝ)).indicator f x=stoppingGoodSource pi f lam x+stoppingBadSum pi f lam x := by
  classical
  by_cases hx : x ∈ I
  · obtain ⟨J,hJ,hxJ⟩ := hpi x hx
    rw [indicator_of_mem hx,stoppingGoodSource,
      prepartition_sum_indicator_at pi hJ (stoppingGoodCell f lam) hxJ,stoppingBadSum,
      prepartition_filtered_indicator_at pi _ (stoppingBadBoxes_subset pi f lam) hJ _ hxJ]
    by_cases hb : lam<boxAbsAverage f J
    · have hB : J ∈ stoppingBadBoxes pi f lam := (mem_stoppingBadBoxes pi f lam).mpr ⟨hJ,hb⟩
      rw [if_pos hB,stoppingGoodCell,if_pos hb]
      ring
    · have hB : J ∉ stoppingBadBoxes pi f lam := fun h => hb ((mem_stoppingBadBoxes pi f lam).mp h).2
      rw [if_neg hB,stoppingGoodCell,if_neg hb,add_zero]
  · rw [indicator_of_notMem hx,stoppingGoodSource_outside pi f lam hx]
    have hz : stoppingBadSum pi f lam x=0 := by
      apply Finset.sum_eq_zero
      intro J hJ
      exact indicator_of_notMem (fun hxJ => hx (pi.le_of_mem (stoppingBadBoxes_subset pi f lam hJ) hxJ)) _
    rw [hz,add_zero]

theorem stopping_bad_mass_sum {I : Box (Fin 4)} (pi : Prepartition I) (hpi : pi.IsPartition)
    (f : (Fin 4 → ℝ) → ℝ) (hf : Continuous f) (lam : ℝ) :
    (∑ J ∈ stoppingBadBoxes pi f lam, boxAbsMass f J)≤boxAbsMass f I := by
  calc
    _ ≤ ∑ J ∈ pi.boxes, boxAbsMass f J := Finset.sum_le_sum_of_subset_of_nonneg
      (stoppingBadBoxes_subset pi f lam) (fun J _ _ => integral_nonneg (fun _ => norm_nonneg _))
    _ = _ := prepartition_mass_sum pi hpi f hf

theorem stopping_bad_volume_sum {I : Box (Fin 4)} (pi : Prepartition I) (hpi : pi.IsPartition)
    (f : (Fin 4 → ℝ) → ℝ) (hf : Continuous f) (lam : ℝ) :
    lam*(∑ J ∈ stoppingBadBoxes pi f lam, (volume (J : Set (Fin 4 → ℝ))).toReal)≤boxAbsMass f I := by
  calc
    _ = ∑ J ∈ stoppingBadBoxes pi f lam, lam*(volume (J : Set (Fin 4 → ℝ))).toReal := Finset.mul_sum _ _ _
    _ ≤ ∑ J ∈ stoppingBadBoxes pi f lam, boxAbsMass f J := by
      apply Finset.sum_le_sum
      intro J hJ
      have ha := ((mem_stoppingBadBoxes pi f lam).mp hJ).2
      exact ((lt_div_iff₀ (box_volume_real_pos J)).mp ha).le
    _ ≤ _ := stopping_bad_mass_sum pi hpi f hf lam

end BryantVerification.ParabolicLp
