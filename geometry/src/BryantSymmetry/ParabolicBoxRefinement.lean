import BryantSymmetry.ParabolicBoxGeometry
import Mathlib.Analysis.BoxIntegral.Partition.SubboxInduction
import Mathlib.Analysis.BoxIntegral.Partition.Split

noncomputable section
open Set Real BoxIntegral MeasureTheory
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false

def timeHalfLower (I : Box (Fin 4)) : Box (Fin 4) where
  lower := I.lower
  upper := Function.update I.upper 0 ((I.lower 0+I.upper 0)/2)
  lower_lt_upper i := by
    by_cases hi : i=0
    · subst i
      simp only [Function.update_self]
      linarith [I.lower_lt_upper 0]
    · simpa only [Function.update_of_ne hi] using I.lower_lt_upper i

def timeHalfUpper (I : Box (Fin 4)) : Box (Fin 4) where
  lower := Function.update I.lower 0 ((I.lower 0+I.upper 0)/2)
  upper := I.upper
  lower_lt_upper i := by
    by_cases hi : i=0
    · subst i
      simp only [Function.update_self]
      linarith [I.lower_lt_upper 0]
    · simpa only [Function.update_of_ne hi] using I.lower_lt_upper i

def timeHalfPartition (I : Box (Fin 4)) : Prepartition I :=
  Prepartition.split I 0 ((I.lower 0+I.upper 0)/2)

theorem timeHalfPartition_cases {I J : Box (Fin 4)} (hJ : J ∈ timeHalfPartition I) :
    J=timeHalfLower I ∨ J=timeHalfUpper I := by
  have hmid : (I.lower 0+I.upper 0)/2 ∈ Ioo (I.lower 0) (I.upper 0) := by
    constructor <;> linarith [I.lower_lt_upper 0]
  have hl : I.splitLower 0 ((I.lower 0+I.upper 0)/2)=(timeHalfLower I : WithBot (Box (Fin 4))) :=
    Box.splitLower_def hmid
  have hu : I.splitUpper 0 ((I.lower 0+I.upper 0)/2)=(timeHalfUpper I : WithBot (Box (Fin 4))) :=
    Box.splitUpper_def hmid
  rcases Prepartition.mem_split_iff.mp hJ with h | h
  · exact Or.inl (WithBot.coe_injective (h.trans hl))
  · exact Or.inr (WithBot.coe_injective (h.trans hu))

theorem timeHalfPartition_width {I J : Box (Fin 4)} (hJ : J ∈ timeHalfPartition I) (i : Fin 4) :
    J.upper i-J.lower i=if i=0 then (I.upper i-I.lower i)/2 else I.upper i-I.lower i := by
  rcases timeHalfPartition_cases hJ with rfl | rfl <;> by_cases hi : i=0
  · subst i
    simp only [timeHalfLower,Function.update_self,ite_true]
    ring
  · simp only [timeHalfLower,Function.update_of_ne hi,if_neg hi]
  · subst i
    simp only [timeHalfUpper,Function.update_self,ite_true]
    ring
  · simp only [timeHalfUpper,Function.update_of_ne hi,if_neg hi]

def parabolicBoxRefinement (I : Box (Fin 4)) : Prepartition I :=
  (Prepartition.splitCenter I).biUnion timeHalfPartition

theorem parabolicBoxRefinement_isPartition (I : Box (Fin 4)) :
    (parabolicBoxRefinement I).IsPartition :=
  (Prepartition.isPartition_splitCenter I).biUnion
    (fun J _ => Prepartition.isPartitionSplit J 0 ((J.lower 0+J.upper 0)/2))

theorem parabolicBoxRefinement_width {I J : Box (Fin 4)} (hJ : J ∈ parabolicBoxRefinement I)
    (i : Fin 4) :
    J.upper i-J.lower i=if i=0 then (I.upper i-I.lower i)/4 else (I.upper i-I.lower i)/2 := by
  obtain ⟨K,hKI,hJK⟩ := (Prepartition.mem_biUnion (Prepartition.splitCenter I)).mp hJ
  rw [timeHalfPartition_width hJK i,Prepartition.upper_sub_lower_of_mem_splitCenter hKI i]
  split_ifs <;> ring

theorem parabolicBoxRefinement_shape {I J : Box (Fin 4)} {r : ℝ}
    (hshape : ParabolicBoxScale I r) (hJ : J ∈ parabolicBoxRefinement I) :
    ParabolicBoxScale J (r/2) := by
  constructor
  · rw [parabolicBoxRefinement_width hJ 0,if_pos rfl,hshape.1]
    ring
  · intro i
    rw [parabolicBoxRefinement_width hJ i.succ,if_neg (Fin.succ_ne_zero i),hshape.2 i]

theorem parabolicBoxRefinement_volume_ratio {I J : Box (Fin 4)} {r : ℝ}
    (hshape : ParabolicBoxScale I r) (hJ : J ∈ parabolicBoxRefinement I) :
    32*(volume (J : Set (Fin 4 → ℝ))).toReal=(volume (I : Set (Fin 4 → ℝ))).toReal := by
  rw [parabolicBox_volume_real J (parabolicBoxRefinement_shape hshape hJ),parabolicBox_volume_real I hshape]
  ring

theorem parabolicBoxRefinement_width_le_half {I J : Box (Fin 4)}
    (hJ : J ∈ parabolicBoxRefinement I) (i : Fin 4) :
    J.upper i-J.lower i≤(I.upper i-I.lower i)/2 := by
  rw [parabolicBoxRefinement_width hJ i]
  by_cases hi : i=0
  · rw [if_pos hi]
    linarith [I.lower_lt_upper i]
  · rw [if_neg hi]

end BryantVerification.ParabolicLp
