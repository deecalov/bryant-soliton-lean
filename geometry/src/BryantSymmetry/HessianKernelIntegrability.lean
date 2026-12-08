import BryantSymmetry.HeatHessianNearTime

noncomputable section
open MeasureTheory Real Filter Set
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean

set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
  [FiniteDimensional ℝ V] [MeasurableSpace V] [BorelSpace V] [Nontrivial V]

theorem heatHessian_integrable_all_times (t : ℝ) (v w : V) :
    Integrable (heatD2 t v w) := by
  by_cases ht : 0<t
  · exact heatD2_int ht v w
  · have he : heatD2 t v w=(fun _ : V => (0 : ℝ)) := by
      funext x
      exact heat_hessian_nonpos (le_of_not_gt ht) v w x
    rw [he]
    exact integrable_zero _ _ _

/-- Absolute integrability against a bounded source with an integrable
temporal envelope and a genuine gap at the kernel singularity. -/
theorem hessian_kernel_mul_integrable (v w : V) (f : ℝ × V → ℝ) (hf : Continuous f)
    {rho B : ℝ} (hrho : 0<rho) (hbound : ∀ p, ‖f p‖≤B)
    (b : ℝ → ℝ) (hbi : Integrable b) (hb0 : ∀ t, 0≤b t)
    (hb : ∀ t x, ‖f (t,x)‖≤b t)
    (hgap : ∀ t, 0<t → t≤rho^2 → ∀ x, ‖x‖<rho → f (t,x)=0) :
    Integrable (fun p : ℝ × V => heatD2 p.1 v w p.2*f p) (volume.prod volume) := by
  let T := rho^2
  let G : ℝ × V → ℝ := fun p => heatD2 p.1 v w p.2*f p
  let H : ℝ → ℝ := fun t => ∫ x : V, ‖G (t,x)‖
  have hT : 0<T := sq_pos_of_pos hrho
  have hK : Measurable (fun p : ℝ × V => heatD2 p.1 v w p.2) := by
    unfold heatD2 baseD2 baseHeat baseHeatMass heatScale
    fun_prop
  have hG : Measurable G := hK.mul hf.measurable
  have hslice (t : ℝ) : Integrable (fun x : V => G (t,x)) := by
    have hk := heatHessian_integrable_all_times t v w
    apply (hk.norm.mul_const B).mono'
      (hk.aestronglyMeasurable.mul (hf.comp (continuous_const.prodMk continuous_id)).aestronglyMeasurable)
    exact Eventually.of_forall fun x => by
      change ‖heatD2 t v w x*f (t,x)‖≤‖heatD2 t v w x‖*B
      rw [norm_mul]
      exact mul_le_mul_of_nonneg_left (hbound (t,x)) (norm_nonneg _)
  have hH0 (t : ℝ) : 0≤H t := integral_nonneg (fun _ => norm_nonneg _)
  have hnearPoint (t : ℝ) (ht : t≤T) : H t≤B*heatHessianTail rho v w t := by
    have hki := (heatHessian_integrable_all_times t v w).norm.indicator (d2TailSet_meas rho)
    have hdom (x : V) : ‖G (t,x)‖≤
        B*(d2TailSet rho).indicator (fun y => ‖heatD2 t v w y‖) x := by
      by_cases hx : x ∈ d2TailSet rho
      · rw [indicator_of_mem hx]
        dsimp only [G]
        rw [norm_mul]
        exact (mul_le_mul_of_nonneg_left (hbound (t,x)) (norm_nonneg _)).trans_eq (mul_comm _ _)
      · have hx' : ‖x‖<rho := lt_of_not_ge hx
        have hz : G (t,x)=0 := by
          dsimp only [G]
          by_cases ht' : 0<t
          · rw [hgap t ht' ht x hx',mul_zero]
          · rw [heat_hessian_nonpos (le_of_not_gt ht'),zero_mul]
        rw [hz,norm_zero,indicator_of_notMem hx,mul_zero]
    calc
      H t≤∫ x : V, B*(d2TailSet rho).indicator (fun y => ‖heatD2 t v w y‖) x :=
        integral_mono (hslice t).norm (hki.const_mul B) hdom
      _ = B*heatHessianTail rho v w t := by
        rw [integral_const_mul,integral_indicator (d2TailSet_meas rho)]
        rfl
  have hnearH : Integrable H (volume.restrict (Iic T)) := by
    apply ((heatHessianTail_integrable_past hT hrho v w).const_mul B).mono'
      hG.norm.aestronglyMeasurable.integral_prod_right'
    filter_upwards [ae_restrict_mem measurableSet_Iic] with t ht
    rw [Real.norm_eq_abs,abs_of_nonneg (hH0 t)]
    exact hnearPoint t ht
  have hnear : Integrable G ((volume.restrict (Iic T)).prod volume) := by
    apply (integrable_prod_iff hG.aestronglyMeasurable).mpr
    exact ⟨Eventually.of_forall hslice,by simpa only [H] using hnearH⟩
  let C : ℝ := ‖v‖*‖w‖*T⁻¹*heatC2 V
  have hC2 : 0≤heatC2 V := integral_nonneg (fun x => baseD2Maj_nonneg x)
  have hfarPoint (t : ℝ) (ht : T<t) : H t≤C*b t := by
    have ht0 : 0<t := hT.trans ht
    have hi := heatHessian_integrable_all_times t v w
    have hinv : t⁻¹≤T⁻¹ := by
      simpa only [one_div] using one_div_le_one_div_of_le hT ht.le
    calc
      H t≤∫ x : V, ‖heatD2 t v w x‖*b t := by
        apply integral_mono (hslice t).norm (hi.norm.mul_const (b t))
        intro x
        dsimp only [G]
        rw [norm_mul]
        exact mul_le_mul_of_nonneg_left (hb t x) (norm_nonneg _)
      _ = (∫ x : V, ‖heatD2 t v w x‖)*b t := integral_mul_const _ _
      _ ≤ (‖v‖*‖w‖*t⁻¹*heatC2 V)*b t :=
        mul_le_mul_of_nonneg_right (integral_norm_D2 ht0 v w) (hb0 t)
      _ ≤ C*b t := by
        dsimp only [C]
        gcongr
        exact hb0 t
  have hfarH : Integrable H (volume.restrict (Ioi T)) := by
    apply (hbi.integrableOn.const_mul C).mono'
      hG.norm.aestronglyMeasurable.integral_prod_right'
    filter_upwards [ae_restrict_mem measurableSet_Ioi] with t ht
    rw [Real.norm_eq_abs,abs_of_nonneg (hH0 t)]
    exact hfarPoint t ht
  have hfar : Integrable G ((volume.restrict (Ioi T)).prod volume) := by
    apply (integrable_prod_iff hG.aestronglyMeasurable).mpr
    exact ⟨Eventually.of_forall hslice,by simpa only [H] using hfarH⟩
  have hn : IntegrableOn G (Iic T ×ˢ (univ : Set V)) (volume.prod volume) := by
    change Integrable G ((volume.prod volume).restrict (Iic T ×ˢ univ))
    rw [← Measure.prod_restrict,Measure.restrict_univ]
    exact hnear
  have hf' : IntegrableOn G (Ioi T ×ˢ (univ : Set V)) (volume.prod volume) := by
    change Integrable G ((volume.prod volume).restrict (Ioi T ×ˢ univ))
    rw [← Measure.prod_restrict,Measure.restrict_univ]
    exact hfar
  have he : (Iic T ×ˢ (univ : Set V)) ∪ (Ioi T ×ˢ univ)=univ := by
    ext p
    simp only [mem_union,mem_prod,mem_Iic,mem_Ioi,mem_univ,and_true,iff_true]
    exact le_or_gt p.1 T
  have hh := integrableOn_union.mpr ⟨hn,hf'⟩
  simpa only [he,integrableOn_univ] using hh

end BryantVerification.ParabolicLp
