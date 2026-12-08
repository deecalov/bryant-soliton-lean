import BryantSymmetry.ParabolicBoxRefinement

noncomputable section
open MeasureTheory Set Filter Real BoxIntegral
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false

def boxAbsMass (f : (Fin 4 → ℝ) → ℝ) (I : Box (Fin 4)) : ℝ := ∫ x in I, ‖f x‖

def boxAbsAverage (f : (Fin 4 → ℝ) → ℝ) (I : Box (Fin 4)) : ℝ :=
  boxAbsMass f I/(volume (I : Set (Fin 4 → ℝ))).toReal

theorem boxAbsMass_eq_integral_of_support (f : (Fin 4 → ℝ) → ℝ) (I : Box (Fin 4))
    (hs : tsupport f ⊆ (I : Set (Fin 4 → ℝ))) : boxAbsMass f I=∫ x : Fin 4 → ℝ, ‖f x‖ := by
  have he : (I : Set (Fin 4 → ℝ)).indicator (fun x => ‖f x‖)=(fun x => ‖f x‖) := by
    funext x
    by_cases hx : x ∈ (I : Set (Fin 4 → ℝ))
    · exact indicator_of_mem hx _
    · have hz : f x=0 := image_eq_zero_of_notMem_tsupport (fun h => hx (hs h))
      rw [indicator_of_notMem hx,hz,norm_zero]
  rw [boxAbsMass,← integral_indicator I.measurableSet_coe,he]

theorem boxContinuous_integrable (f : (Fin 4 → ℝ) → ℝ) (hf : Continuous f) (I : Box (Fin 4)) :
    IntegrableOn f (I : Set (Fin 4 → ℝ)) volume :=
  (hf.continuousOn.integrableOn_compact I.isCompact_Icc).mono_set Box.coe_subset_Icc

theorem box_volume_real_pos (I : Box (Fin 4)) : 0<(volume (I : Set (Fin 4 → ℝ))).toReal := by
  rw [Box.volume_apply']
  apply Finset.prod_pos
  intro i hi
  exact sub_pos.mpr (I.lower_lt_upper i)

theorem box_signed_average_norm (f : (Fin 4 → ℝ) → ℝ) (I : Box (Fin 4)) :
    ‖⨍ x in I, f x‖≤boxAbsAverage f I := by
  rw [setAverage_eq,smul_eq_mul]
  change ‖((volume (I : Set (Fin 4 → ℝ))).toReal)⁻¹*(∫ x in I, f x)‖≤boxAbsAverage f I
  rw [norm_mul,Real.norm_eq_abs,abs_inv,abs_of_pos (box_volume_real_pos I)]
  have hh := mul_le_mul_of_nonneg_left
    (norm_integral_le_integral_norm (μ := volume.restrict (I : Set (Fin 4 → ℝ))) f)
    (inv_nonneg.mpr (box_volume_real_pos I).le)
  simpa only [boxAbsAverage,boxAbsMass,div_eq_mul_inv,mul_comm] using hh

theorem boxAbsMass_mono (f : (Fin 4 → ℝ) → ℝ) (hf : Continuous f)
    {I J : Box (Fin 4)} (hJI : J≤I) : boxAbsMass f J≤boxAbsMass f I :=
  setIntegral_mono_set (boxContinuous_integrable f hf I).norm
    (Eventually.of_forall fun _ => norm_nonneg _) (Eventually.of_forall hJI)

theorem parabolic_child_average_bound (f : (Fin 4 → ℝ) → ℝ) (hf : Continuous f)
    {I J : Box (Fin 4)} {r lam : ℝ} (hshape : ParabolicBoxScale I r)
    (hJ : J ∈ parabolicBoxRefinement I) (havg : boxAbsAverage f I≤lam) :
    boxAbsAverage f J≤32*lam := by
  apply (div_le_iff₀ (box_volume_real_pos J)).mpr
  have hi : boxAbsMass f I≤lam*(volume (I : Set (Fin 4 → ℝ))).toReal :=
    (div_le_iff₀ (box_volume_real_pos I)).mp havg
  have hm := boxAbsMass_mono f hf ((parabolicBoxRefinement I).le_of_mem hJ)
  have hr := parabolicBoxRefinement_volume_ratio hshape hJ
  rw [← hr] at hi
  nlinarith

/-- Oscillation on a small cell and its actual average control every
point in the closed cell; there is no differentiation-theorem input. -/
theorem box_point_bound_of_oscillation (f : (Fin 4 → ℝ) → ℝ) (hf : Continuous f)
    (I : Box (Fin 4)) {lam : ℝ} (havg : boxAbsAverage f I≤lam)
    (hosc : ∀ x ∈ Box.Icc I, ∀ y ∈ Box.Icc I, ‖f x-f y‖≤lam) :
    ∀ x ∈ Box.Icc I, ‖f x‖≤2*lam := by
  intro x hx
  have hfi := boxContinuous_integrable f hf I
  have hci : IntegrableOn (fun _ : Fin 4 → ℝ => lam) (I : Set (Fin 4 → ℝ)) volume :=
    integrableOn_const (I.measure_coe_lt_top volume).ne
  have hxi : IntegrableOn (fun _ : Fin 4 → ℝ => ‖f x‖) (I : Set (Fin 4 → ℝ)) volume :=
    integrableOn_const (I.measure_coe_lt_top volume).ne
  have hp : ‖f x‖*(volume (I : Set (Fin 4 → ℝ))).toReal≤
      boxAbsMass f I+lam*(volume (I : Set (Fin 4 → ℝ))).toReal := by
    calc
      _ = ∫ _ : Fin 4 → ℝ in I, ‖f x‖ := by
        simp only [setIntegral_const,smul_eq_mul,measureReal_def]
        ring
      _ ≤ ∫ y in I, (‖f y‖+lam) := by
        apply integral_mono_ae hxi (hfi.norm.add hci)
        filter_upwards [ae_restrict_mem I.measurableSet_coe] with y hy
        have hh := hosc x hx y (Box.coe_subset_Icc hy)
        have ht := norm_add_le (f x-f y) (f y)
        rw [sub_add_cancel] at ht
        change ‖f x‖≤‖f y‖+lam
        linarith
      _ = _ := by
        rw [integral_add hfi.norm hci,setIntegral_const]
        simp only [boxAbsMass,smul_eq_mul,measureReal_def]
        ring
  have ha : boxAbsMass f I≤lam*(volume (I : Set (Fin 4 → ℝ))).toReal :=
    (div_le_iff₀ (box_volume_real_pos I)).mp havg
  nlinarith [box_volume_real_pos I]

end BryantVerification.ParabolicLp
