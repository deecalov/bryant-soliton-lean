import BryantSymmetry.PrepartitionIndicators

noncomputable section
open MeasureTheory Set Filter Real BoxIntegral
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false

def stoppingGoodCell (f : (Fin 4 → ℝ) → ℝ) (lam : ℝ) (J : Box (Fin 4)) : (Fin 4 → ℝ) → ℝ := by
  classical
  exact if lam<boxAbsAverage f J then (fun _ => ⨍ y in J, f y) else f

def stoppingGoodSource {I : Box (Fin 4)} (pi : Prepartition I)
    (f : (Fin 4 → ℝ) → ℝ) (lam : ℝ) (x : Fin 4 → ℝ) : ℝ :=
  ∑ J ∈ pi.boxes, (J : Set (Fin 4 → ℝ)).indicator (stoppingGoodCell f lam J) x

theorem stoppingGoodCell_continuous (f : (Fin 4 → ℝ) → ℝ) (hf : Continuous f)
    (lam : ℝ) (J : Box (Fin 4)) : Continuous (stoppingGoodCell f lam J) := by
  classical
  unfold stoppingGoodCell
  split_ifs <;> first | exact continuous_const | exact hf

theorem stoppingGoodSource_integrable {I : Box (Fin 4)} (pi : Prepartition I)
    (f : (Fin 4 → ℝ) → ℝ) (hf : Continuous f) (lam : ℝ) :
    Integrable (stoppingGoodSource pi f lam) volume := by
  apply integrable_finsetSum pi.boxes
  intro J hJ
  exact (integrable_indicator_iff J.measurableSet_coe).mpr
    (boxContinuous_integrable _ (stoppingGoodCell_continuous f hf lam J) J)

theorem stoppingGoodSource_outside {I : Box (Fin 4)} (pi : Prepartition I)
    (f : (Fin 4 → ℝ) → ℝ) (lam : ℝ) {x : Fin 4 → ℝ} (hx : x ∉ I) :
    stoppingGoodSource pi f lam x=0 :=
  prepartition_sum_indicator_outside pi (stoppingGoodCell f lam) hx

theorem stoppingGoodSource_hasCompactSupport {I : Box (Fin 4)} (pi : Prepartition I)
    (f : (Fin 4 → ℝ) → ℝ) (lam : ℝ) : HasCompactSupport (stoppingGoodSource pi f lam) := by
  apply I.isCompact_Icc.of_isClosed_subset (isClosed_tsupport _)
  apply closure_minimal _ (isClosed_Icc : IsClosed (Box.Icc I))
  intro x hx
  by_contra hh
  exact hx (stoppingGoodSource_outside pi f lam (fun h => hh (Box.coe_subset_Icc h)))

theorem stoppingGoodSource_bound {I : Box (Fin 4)} (pi : Prepartition I) (hpi : pi.IsPartition)
    (f : (Fin 4 → ℝ) → ℝ) {lam : ℝ} (hlam : 0<lam)
    (hcell : ∀ J ∈ pi, ParabolicStoppingCell f lam J) (x : Fin 4 → ℝ) :
    ‖stoppingGoodSource pi f lam x‖≤32*lam := by
  classical
  by_cases hx : x ∈ I
  · obtain ⟨J,hJ,hxJ⟩ := hpi x hx
    rw [stoppingGoodSource,prepartition_sum_indicator_at pi hJ (stoppingGoodCell f lam) hxJ]
    obtain ⟨r,hr,hshape,havg,hor⟩ := hcell J hJ
    unfold stoppingGoodCell
    split_ifs with hbad
    · exact (box_signed_average_norm f J).trans havg
    · have hb := (hor.resolve_left hbad) x (Box.coe_subset_Icc hxJ)
      nlinarith
  · rw [stoppingGoodSource_outside pi f lam hx,norm_zero]
    positivity

theorem stoppingGoodCell_mass_le (f : (Fin 4 → ℝ) → ℝ) (lam : ℝ) (J : Box (Fin 4)) :
    (∫ x in J, ‖stoppingGoodCell f lam J x‖)≤boxAbsMass f J := by
  classical
  have : Fact (volume (J : Set (Fin 4 → ℝ))<⊤) := ⟨J.measure_coe_lt_top volume⟩
  unfold stoppingGoodCell
  split_ifs
  · exact finiteMeasure_norm_average_integral_le (volume.restrict (J : Set (Fin 4 → ℝ))) f
  · exact le_rfl

theorem stoppingGoodSource_L1_bound {I : Box (Fin 4)} (pi : Prepartition I) (hpi : pi.IsPartition)
    (f : (Fin 4 → ℝ) → ℝ) (hf : Continuous f) (lam : ℝ) :
    (∫ x, ‖stoppingGoodSource pi f lam x‖)≤boxAbsMass f I := by
  have hi (J : Box (Fin 4)) (_ : J ∈ pi.boxes) :
      Integrable ((J : Set (Fin 4 → ℝ)).indicator (stoppingGoodCell f lam J)) volume :=
    (integrable_indicator_iff J.measurableSet_coe).mpr
      (boxContinuous_integrable _ (stoppingGoodCell_continuous f hf lam J) J)
  have hsum := integrable_finsetSum pi.boxes (fun J hJ => (hi J hJ).norm)
  calc
    _ ≤ ∫ x : Fin 4 → ℝ, ∑ J ∈ pi.boxes,
        ‖(J : Set (Fin 4 → ℝ)).indicator (stoppingGoodCell f lam J) x‖ :=
      integral_mono (stoppingGoodSource_integrable pi f hf lam).norm hsum
        (fun x => norm_sum_le _ _)
    _ = ∑ J ∈ pi.boxes, ∫ x : Fin 4 → ℝ,
        ‖(J : Set (Fin 4 → ℝ)).indicator (stoppingGoodCell f lam J) x‖ :=
      integral_finsetSum pi.boxes (fun J hJ => (hi J hJ).norm)
    _ ≤ ∑ J ∈ pi.boxes, boxAbsMass f J := by
      apply Finset.sum_le_sum
      intro J hJ
      have he : (fun x => ‖(J : Set (Fin 4 → ℝ)).indicator (stoppingGoodCell f lam J) x‖)=
          (J : Set (Fin 4 → ℝ)).indicator (fun x => ‖stoppingGoodCell f lam J x‖) := by
        funext x
        by_cases hx : x ∈ J <;> simp [hx]
      rw [he,integral_indicator J.measurableSet_coe]
      exact stoppingGoodCell_mass_le f lam J
    _ = _ := prepartition_mass_sum pi hpi f hf

end BryantVerification.ParabolicLp
