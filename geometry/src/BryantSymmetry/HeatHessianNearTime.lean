import BryantSymmetry.HeatHessianFarTime

noncomputable section
open MeasureTheory Real Set Filter
open scoped Topology RealInnerProductSpace
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean

set_option maxHeartbeats 2000000
variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
  [FiniteDimensional ℝ V] [MeasurableSpace V] [BorelSpace V] [Nontrivial V]

omit [FiniteDimensional ℝ V] [MeasurableSpace V] [BorelSpace V] [Nontrivial V] in
theorem heat_hessian_nonpos {t : ℝ} (ht : t≤0) (v w x : V) : heatD2 t v w x=0 := by
  simp [heatD2,heatScale,Real.sqrt_eq_zero_of_nonpos ht]

def heatHessianTail (R : ℝ) (v w : V) (t : ℝ) : ℝ :=
  ∫ x : V in d2TailSet R, ‖heatD2 t v w x‖

omit [Nontrivial V] in
theorem heatHessianTail_nonneg (R : ℝ) (v w : V) (t : ℝ) :
    0≤heatHessianTail R v w t := integral_nonneg (fun _ => norm_nonneg _)

omit [Nontrivial V] in
theorem heatHessianTail_nonpos (R : ℝ) (v w : V) {t : ℝ} (ht : t≤0) :
    heatHessianTail R v w t=0 := by
  simp [heatHessianTail,heat_hessian_nonpos ht]

theorem heatHessianTail_integrable_positive {T R : ℝ} (hT : 0<T) (hR : 0<R)
    (v w : V) : IntegrableOn (heatHessianTail R v w) (Ioc 0 T) := by
  let μ : Measure ℝ := volume.restrict (Ioc 0 T)
  let ν : Measure V := volume.restrict (d2TailSet R)
  let F : ℝ × V → ℝ := fun z => ‖heatD2 z.1 v w z.2‖
  let A : ℝ := R⁻¹*‖v‖*‖w‖*heatC2One V
  have hF : AEStronglyMeasurable F (μ.prod ν) := by
    apply Measurable.aestronglyMeasurable
    unfold F heatD2 baseD2 baseHeat baseHeatMass heatScale
    fun_prop
  have hp : Integrable (fun t : ℝ => t^(-(1/2:ℝ))) μ := by
    exact (intervalIntegrable_iff_integrableOn_Ioc_of_le hT.le).mp
      (intervalIntegral.intervalIntegrable_rpow' (by norm_num))
  apply (hp.const_mul A).mono' hF.integral_prod_right'
  filter_upwards [ae_restrict_mem measurableSet_Ioc] with t ht
  change ‖heatHessianTail R v w t‖≤A*t^(-(1/2:ℝ))
  rw [Real.norm_eq_abs,abs_of_nonneg (heatHessianTail_nonneg R v w t)]
  have hh := heatD2_tail ht.1 hR v w
  change heatHessianTail R v w t≤_ at hh
  refine hh.trans_eq ?_
  rw [heatScale,Real.sqrt_eq_rpow,← Real.rpow_neg ht.1.le]
  dsimp only [A]
  ring

/-- Causality permits integration up to T, including the entire negative
half-line, without introducing a spurious singularity. -/
theorem heatHessianTail_integrable_past {T R : ℝ} (hT : 0<T) (hR : 0<R)
    (v w : V) : IntegrableOn (heatHessianTail R v w) (Iic T) := by
  have hi := heatHessianTail_integrable_positive hT hR v w
  have he : (fun t => (Ioi (0:ℝ)).indicator (heatHessianTail R v w) t)=
      heatHessianTail R v w := by
    funext t
    by_cases ht : 0<t
    · simp [ht]
    · simp [ht,heatHessianTail_nonpos R v w (le_of_not_gt ht)]
  rw [← he]
  change Integrable ((Ioi (0:ℝ)).indicator (heatHessianTail R v w)) (volume.restrict (Iic T))
  rw [integrable_indicator_iff measurableSet_Ioi]
  simpa only [IntegrableOn,Measure.restrict_restrict measurableSet_Ioi,
    show Ioi (0:ℝ) ∩ Iic T=Ioc 0 T from rfl] using hi

theorem heatHessianTail_past_bound {T R : ℝ} (hT : 0<T) (hR : 0<R) (v w : V) :
    (∫ t : ℝ in Iic T, heatHessianTail R v w t)≤
      2*R⁻¹*‖v‖*‖w‖*T^(1/2:ℝ)*heatC2One V := by
  have he : (fun t => (Ioi (0:ℝ)).indicator (heatHessianTail R v w) t)=
      heatHessianTail R v w := by
    funext t
    by_cases ht : 0<t
    · simp [ht]
    · simp [ht,heatHessianTail_nonpos R v w (le_of_not_gt ht)]
  calc
    _=∫ t : ℝ in Ioc 0 T, heatHessianTail R v w t := by
      conv_lhs => rw [← he]
      rw [integral_indicator measurableSet_Ioi,Measure.restrict_restrict measurableSet_Ioi]
      rfl
    _≤_ := heatD2_tail_time hT hR v w

private theorem heat_hessian_integrable (t : ℝ) (v w : V) :
    Integrable (heatD2 t v w) := by
  by_cases ht : 0<t
  · exact heatD2_int ht v w
  · have he : heatD2 t v w=(fun _ : V => 0) :=
      funext (fun x => heat_hessian_nonpos (le_of_not_gt ht) v w x)
    rw [he]
    exact integrable_zero _ _ _

/-- Translating the pole only reduces the available spatial tail radius by
the length of the translation. -/
theorem heat_hessian_translated_tail {R S : ℝ} (t : ℝ) (b v w : V)
    (hsep : S+‖b‖≤R) :
    (∫ x : V in d2TailSet R, ‖heatD2 t v w (x-b)‖)≤heatHessianTail S v w t := by
  let F : V → ℝ := fun x => ‖heatD2 t v w x‖
  have hi : Integrable F := (heat_hessian_integrable t v w).norm
  have hs : Integrable (fun x : V => F (x-b)) := by
    simpa only [sub_eq_add_neg] using hi.comp_add_right (-b)
  have htarget : Integrable ((d2TailSet S).indicator F) :=
    (integrable_indicator_iff (d2TailSet_meas S)).mpr hi.integrableOn
  have htargetShift : Integrable (fun x : V => (d2TailSet S).indicator F (x-b)) := by
    simpa only [sub_eq_add_neg] using htarget.comp_add_right (-b)
  calc
    _=∫ x : V, (d2TailSet R).indicator (fun y => F (y-b)) x :=
      (integral_indicator (d2TailSet_meas R)).symm
    _≤∫ x : V, (d2TailSet S).indicator F (x-b) := by
      apply integral_mono ((integrable_indicator_iff (d2TailSet_meas R)).mpr hs.integrableOn)
        htargetShift
      intro x
      change (d2TailSet R).indicator (fun y => F (y-b)) x≤
        (d2TailSet S).indicator F (x-b)
      by_cases hx : x ∈ d2TailSet R
      · have hy : x-b ∈ d2TailSet S := by
          change S≤‖x-b‖
          change R≤‖x‖ at hx
          have hh := norm_sub_norm_le x b
          linarith
        simp only [indicator_of_mem hx,indicator_of_mem hy,le_refl]
      · rw [indicator_of_notMem hx]
        by_cases hy : x-b ∈ d2TailSet S
        · rw [indicator_of_mem hy]
          exact norm_nonneg _
        · rw [indicator_of_notMem hy]
    _=∫ x : V, (d2TailSet S).indicator F x := integral_sub_right_eq_self _ b
    _=_ := integral_indicator (d2TailSet_meas S)

private theorem indicator_Iic_sub (F : ℝ → ℝ) (T a : ℝ) :
    (Iic T).indicator (fun t => F (t-a))=
      (fun t => (Iic (T-a)).indicator F (t-a)) := by
  funext t
  change (if t≤T then F (t-a) else 0)=(if t-a≤T-a then F (t-a) else 0)
  by_cases ht : t≤T
  · have ht' : t-a≤T-a := sub_le_sub_right ht a
    rw [if_pos ht,if_pos ht']
  · have ht' : ¬ t-a≤T-a := by linarith
    rw [if_neg ht,if_neg ht']

theorem past_integral_sub_right (F : ℝ → ℝ) (T a : ℝ) :
    (∫ t : ℝ in Iic T, F (t-a))=∫ t : ℝ in Iic (T-a), F t := by
  rw [← integral_indicator measurableSet_Iic,← integral_indicator measurableSet_Iic,
    indicator_Iic_sub]
  exact integral_sub_right_eq_self _ a

theorem past_integrable_sub_right (F : ℝ → ℝ) (T a : ℝ)
    (hi : IntegrableOn F (Iic (T-a))) :
    IntegrableOn (fun t => F (t-a)) (Iic T) := by
  have h := ((integrable_indicator_iff measurableSet_Iic).mpr hi).comp_add_right (-a)
  apply (integrable_indicator_iff measurableSet_Iic).mp
  rw [indicator_Iic_sub]
  simpa only [sub_eq_add_neg] using h

theorem heat_hessian_difference_tail_bound {R S a : ℝ} (t : ℝ) (b v w : V)
    (hsep : S+‖b‖≤R) :
    (∫ x : V in d2TailSet R, ‖heatD2 (t-a) v w (x-b)-heatD2 t v w x‖)≤
      heatHessianTail S v w (t-a)+heatHessianTail R v w t := by
  have hs : Integrable (fun x : V => heatD2 (t-a) v w (x-b)) := by
    simpa only [sub_eq_add_neg] using (heat_hessian_integrable (t-a) v w).comp_add_right (-b)
  have hi := heat_hessian_integrable t v w
  calc
    _≤∫ x : V in d2TailSet R,
        ‖heatD2 (t-a) v w (x-b)‖+‖heatD2 t v w x‖ :=
      integral_mono (hs.sub hi).norm.integrableOn (hs.norm.add hi.norm).integrableOn
        (fun x => norm_sub_le _ _)
    _=(∫ x : V in d2TailSet R, ‖heatD2 (t-a) v w (x-b)‖)+heatHessianTail R v w t := by
      rw [integral_add hs.norm.integrableOn hi.norm.integrableOn]
      rfl
    _≤_ := add_le_add (heat_hessian_translated_tail (t-a) b v w hsep) le_rfl

/-- The near-time part is integrable outside a spatial buffer, including the
time interval where the translated kernel has just become nonzero. -/
theorem heat_hessian_difference_near_control {T R S a : ℝ} (hT : 0<T)
    (hTa : 0<T-a) (hR : 0<R) (hS : 0<S) (b v w : V) (hsep : S+‖b‖≤R) :
    Integrable (fun z : ℝ × V =>
      ‖heatD2 (z.1-a) v w (z.2-b)-heatD2 z.1 v w z.2‖)
      ((volume.restrict (Iic T)).prod (volume.restrict (d2TailSet R))) ∧
    (∫ t : ℝ in Iic T, ∫ x : V in d2TailSet R,
      ‖heatD2 (t-a) v w (x-b)-heatD2 t v w x‖)≤
      2*S⁻¹*‖v‖*‖w‖*(T-a)^(1/2:ℝ)*heatC2One V+
      2*R⁻¹*‖v‖*‖w‖*T^(1/2:ℝ)*heatC2One V := by
  let μ : Measure ℝ := volume.restrict (Iic T)
  let ν : Measure V := volume.restrict (d2TailSet R)
  let G : ℝ × V → ℝ := fun z =>
    ‖heatD2 (z.1-a) v w (z.2-b)-heatD2 z.1 v w z.2‖
  let H : ℝ → ℝ := fun t => heatHessianTail S v w (t-a)+heatHessianTail R v w t
  have hG : AEStronglyMeasurable G (μ.prod ν) := by
    apply Measurable.aestronglyMeasurable
    unfold G heatD2 baseD2 baseHeat baseHeatMass heatScale
    fun_prop
  have h1 := past_integrable_sub_right (heatHessianTail S v w) T a
    (heatHessianTail_integrable_past hTa hS v w)
  have h0 := heatHessianTail_integrable_past hT hR v w
  have hH : Integrable H μ := h1.add h0
  have hpoint (t : ℝ) : (∫ x : V, G (t,x) ∂ν)≤H t :=
    heat_hessian_difference_tail_bound t b v w hsep
  have hi : Integrable (fun t : ℝ => ∫ x : V, G (t,x) ∂ν) μ := by
    apply hH.mono' hG.integral_prod_right'
    filter_upwards with t
    rw [Real.norm_eq_abs,abs_of_nonneg (integral_nonneg (fun _ => norm_nonneg _))]
    exact hpoint t
  constructor
  · apply (integrable_prod_iff hG).mpr
    constructor
    · filter_upwards with t
      have hs : Integrable (fun x : V => heatD2 (t-a) v w (x-b)) := by
        simpa only [sub_eq_add_neg] using (heat_hessian_integrable (t-a) v w).comp_add_right (-b)
      exact (hs.sub (heat_hessian_integrable t v w)).norm.integrableOn
    · simpa only [G,norm_norm] using hi
  calc
    _≤∫ t : ℝ, H t ∂μ := integral_mono_ae hi hH (Eventually.of_forall hpoint)
    _=(∫ t : ℝ in Iic (T-a), heatHessianTail S v w t)+
        (∫ t : ℝ in Iic T, heatHessianTail R v w t) := by
      rw [integral_add h1 h0,past_integral_sub_right]
    _≤_ := add_le_add (heatHessianTail_past_bound hTa hS v w)
      (heatHessianTail_past_bound hT hR v w)

theorem heat_hessian_difference_near_parabolic {rho a : ℝ} (hrho : 0<rho)
    (ha : |a|≤rho^2) (b v w : V) (hb : ‖b‖≤rho) :
    (∫ t : ℝ in Iic (4*rho^2), ∫ x : V in d2TailSet (4*rho),
      ‖heatD2 (t-a) v w (x-b)-heatD2 t v w x‖)≤
      4*heatC2One V*‖v‖*‖w‖ := by
  have hT : 0<4*rho^2 := by positivity
  have hTa : 0<4*rho^2-a := by nlinarith [le_abs_self a]
  have hh := (heat_hessian_difference_near_control (a := a) hT hTa
    (show 0<4*rho by positivity) (show 0<2*rho by positivity)
    b v w (by linarith)).2
  have hp : (4*rho^2-a)^(1/2:ℝ)≤3*rho := by
    rw [← Real.sqrt_eq_rpow]
    have hs := Real.sq_sqrt hTa.le
    have hn := Real.sqrt_nonneg (4*rho^2-a)
    nlinarith [neg_le_abs a]
  have hq : (4*rho^2)^(1/2:ℝ)=2*rho := by
    rw [← Real.sqrt_eq_rpow,Real.sqrt_mul (by norm_num : (0:ℝ)≤4),Real.sqrt_sq hrho.le]
    have hs4 : Real.sqrt (4:ℝ)=2 := by
      nlinarith [Real.sq_sqrt (by norm_num : (0:ℝ)≤4),Real.sqrt_nonneg (4:ℝ)]
    rw [hs4]
  have hC : 0≤heatC2One V := heatC2One_nonneg
  calc
    _≤_ := hh
    _≤2*(2*rho)⁻¹*‖v‖*‖w‖*(3*rho)*heatC2One V+
        2*(4*rho)⁻¹*‖v‖*‖w‖*(2*rho)*heatC2One V := by
      rw [hq]
      gcongr
    _=_ := by field_simp; ring

end BryantVerification.ParabolicLp
