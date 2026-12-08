import DifferentialGeometry.Analysis.Parabolic.Euclidean.HeatKernel.Hessian.Hormander

noncomputable section
open MeasureTheory Real Set Filter
open scoped Topology RealInnerProductSpace
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean

set_option maxHeartbeats 2000000
variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
  [FiniteDimensional ℝ V] [MeasurableSpace V] [BorelSpace V] [Nontrivial V]

private theorem inverse_sqrt_eq_rpow {t : ℝ} (ht : 0<t) :
    t⁻¹*(Real.sqrt t)⁻¹=t^(-(3/2:ℝ)) := by
  rw [Real.sqrt_eq_rpow,← Real.rpow_neg ht.le,← Real.rpow_neg_one,
    ← Real.rpow_add ht]
  norm_num

private theorem halved_rpow_bound {t q : ℝ} (ht : 0<t) (hq : q≤2) :
    (t/2)^(-q)≤4*t^(-q) := by
  have hh : (2:ℝ)^q≤4 := by
    calc
      (2:ℝ)^q≤2^(2:ℝ) := Real.rpow_le_rpow_of_exponent_le (by norm_num) hq
      _=4 := by norm_num
  rw [Real.div_rpow ht.le (by norm_num),Real.rpow_neg (by norm_num : (0:ℝ)≤2),
    div_inv_eq_mul]
  nlinarith [Real.rpow_nonneg ht.le (-q)]

/-- The full spatial integral of a simultaneous space-time difference,
away from the time singularity. No derivatives of a PDE source enter. -/
theorem heat_hessian_difference_far_bound {t a : ℝ} (ht : 0<t)
    (ha : |a|≤t/2) (b v w : V) :
    (∫ x : V, ‖heatD2 (t-a) v w (x-b)-heatD2 t v w x‖)≤
      (4*‖b‖*‖v‖*‖w‖*heatC3 V)*t^(-(3/2:ℝ))+
      (4*|a| * ‖v‖*‖w‖*heatC2Dt V)*t^(-(2:ℝ)) := by
  have hta : |a|<t := by linarith
  have htapos : 0<t-a := by linarith [le_abs_self a]
  have hlow : t/2≤t-a := by linarith [le_abs_self a]
  have hlowabs : t/2≤t-|a| := by linarith
  have hspace : (t-a)⁻¹*(heatScale (t-a))⁻¹≤4*t^(-(3/2:ℝ)) := by
    rw [heatScale,inverse_sqrt_eq_rpow htapos]
    exact (Real.rpow_le_rpow_of_nonpos (by positivity) hlow (by norm_num)).trans
      (halved_rpow_bound ht (by norm_num))
  have htime : ((t-|a|)^2)⁻¹≤4*t^(-(2:ℝ)) := by
    rw [show ((t-|a|)^2)⁻¹=(t-|a|)^(-(2:ℝ)) by
      rw [Real.rpow_neg (by linarith : 0≤t-|a|)]
      norm_num]
    exact (Real.rpow_le_rpow_of_nonpos (by positivity) hlowabs (by norm_num)).trans
      (halved_rpow_bound ht (by norm_num))
  have h0 := heatD2_int ht v w
  have h1 := heatD2_int htapos v w
  have hshift : Integrable (fun x : V => heatD2 (t-a) v w (x-b)) := by
    simpa only [sub_eq_add_neg] using h1.comp_add_right (-b)
  calc
    (∫ x : V, ‖heatD2 (t-a) v w (x-b)-heatD2 t v w x‖)≤
        (∫ x : V, ‖heatD2 (t-a) v w (x-b)-heatD2 (t-a) v w x‖)+
        (∫ x : V, ‖heatD2 (t-a) v w x-heatD2 t v w x‖) := by
      calc
        _≤∫ x : V, ‖heatD2 (t-a) v w (x-b)-heatD2 (t-a) v w x‖+
            ‖heatD2 (t-a) v w x-heatD2 t v w x‖ :=
          integral_mono (hshift.sub h0).norm
            ((hshift.sub h1).norm.add (h1.sub h0).norm)
            (fun x => norm_sub_le_norm_sub_add_norm_sub _ _ _)
        _=_ := by
          simpa only [Pi.sub_apply] using integral_add (hshift.sub h1).norm (h1.sub h0).norm
    _≤‖b‖*‖v‖*‖w‖*(t-a)⁻¹*(heatScale (t-a))⁻¹*heatC3 V+
        |a| * ‖v‖*‖w‖*((t-|a|)^2)⁻¹*heatC2Dt V :=
      add_le_add (heatD2_space_diff htapos b v w) (heatD2_time_diff hta v w)
    _≤_ := by
      have hC3 : 0≤heatC3 V := heatC3_nonneg
      have hCt : 0≤heatC2Dt V := heatC2Dt_nonneg
      have hs := mul_le_mul_of_nonneg_left hspace
        (show 0≤‖b‖*‖v‖*‖w‖*heatC3 V by positivity)
      have hh := mul_le_mul_of_nonneg_left htime
        (show 0≤|a| * ‖v‖*‖w‖*heatC2Dt V by positivity)
      nlinarith

/-- Integrating the far-time difference gives a finite, explicit bound. -/
theorem heat_hessian_difference_far_control {T a : ℝ} (hT : 0<T)
    (ha : |a|≤T/2) (b v w : V) :
    Integrable (fun z : ℝ × V =>
      ‖heatD2 (z.1-a) v w (z.2-b)-heatD2 z.1 v w z.2‖)
      ((volume.restrict (Ioi T)).prod volume) ∧
    (∫ t : ℝ in Ioi T, ∫ x : V,
      ‖heatD2 (t-a) v w (x-b)-heatD2 t v w x‖)≤
      (8*‖b‖*‖v‖*‖w‖*heatC3 V)*T^(-(1/2:ℝ))+
      (4*|a| * ‖v‖*‖w‖*heatC2Dt V)*T⁻¹ := by
  let μ : Measure ℝ := volume.restrict (Ioi T)
  let G : ℝ × V → ℝ := fun z =>
    ‖heatD2 (z.1-a) v w (z.2-b)-heatD2 z.1 v w z.2‖
  let A : ℝ := 4*‖b‖*‖v‖*‖w‖*heatC3 V
  let B : ℝ := 4*|a| * ‖v‖*‖w‖*heatC2Dt V
  have hGmeas : AEStronglyMeasurable G (μ.prod (volume : Measure V)) := by
    apply Measurable.aestronglyMeasurable
    unfold G heatD2 baseD2 baseHeat baseHeatMass heatScale
    fun_prop
  have hmeas := hGmeas.integral_prod_right'
  have h32 : Integrable (fun t : ℝ => t^(-(3/2:ℝ))) μ :=
    integrableOn_Ioi_rpow_of_lt (by norm_num) hT
  have h2 : Integrable (fun t : ℝ => t^(-(2:ℝ))) μ :=
    integrableOn_Ioi_rpow_of_lt (by norm_num) hT
  have hmajor : Integrable (fun t : ℝ => A*t^(-(3/2:ℝ))+B*t^(-(2:ℝ))) μ :=
    (h32.const_mul A).add (h2.const_mul B)
  have hpoint : ∀ᵐ t ∂μ, (∫ x : V, G (t,x))≤
      A*t^(-(3/2:ℝ))+B*t^(-(2:ℝ)) := by
    filter_upwards [ae_restrict_mem measurableSet_Ioi] with t ht
    change T<t at ht
    exact heat_hessian_difference_far_bound (hT.trans ht) (by linarith) b v w
  have hleft : Integrable (fun t : ℝ => ∫ x : V, G (t,x)) μ := by
    apply hmajor.mono' hmeas
    filter_upwards [hpoint] with t ht
    rw [Real.norm_eq_abs,abs_of_nonneg (integral_nonneg (fun x => norm_nonneg _))]
    exact ht
  constructor
  · apply (integrable_prod_iff hGmeas).mpr
    constructor
    · filter_upwards [ae_restrict_mem measurableSet_Ioi] with t ht
      have ht0 : 0<t := hT.trans ht
      have hta : 0<t-a := by linarith [le_abs_self a,show T<t from ht]
      have hs : Integrable (fun x : V => heatD2 (t-a) v w (x-b)) := by
        simpa only [sub_eq_add_neg] using (heatD2_int hta v w).comp_add_right (-b)
      exact (hs.sub (heatD2_int ht0 v w)).norm
    · simpa only [G,norm_norm] using hleft
  calc
    _≤∫ t : ℝ, (A*t^(-(3/2:ℝ))+B*t^(-(2:ℝ))) ∂μ :=
      integral_mono_ae hleft hmajor hpoint
    _=_ := by
      rw [integral_add (h32.const_mul A) (h2.const_mul B),
        integral_const_mul,integral_const_mul]
      change A*(∫ t : ℝ in Ioi T, t^(-(3/2:ℝ)))+
        B*(∫ t : ℝ in Ioi T, t^(-(2:ℝ)))=_
      rw [integral_Ioi_rpow_of_lt (by norm_num : -(3/2:ℝ)< -1) hT,
        integral_Ioi_rpow_of_lt (by norm_num : -(2:ℝ)< -1) hT]
      norm_num
      simp only [Real.rpow_neg_one]
      dsimp only [A,B]
      ring

theorem heat_hessian_difference_far_integral {T a : ℝ} (hT : 0<T)
    (ha : |a|≤T/2) (b v w : V) :
    (∫ t : ℝ in Ioi T, ∫ x : V,
      ‖heatD2 (t-a) v w (x-b)-heatD2 t v w x‖)≤
      (8*‖b‖*‖v‖*‖w‖*heatC3 V)*T^(-(1/2:ℝ))+
      (4*|a| * ‖v‖*‖w‖*heatC2Dt V)*T⁻¹ :=
  (heat_hessian_difference_far_control hT ha b v w).2

/-- The far-time contribution is uniform under parabolic dilation. -/
theorem heat_hessian_difference_far_parabolic {rho a : ℝ} (hrho : 0<rho)
    (ha : |a|≤rho^2) (b v w : V) (hb : ‖b‖≤rho) :
    (∫ t : ℝ in Ioi (4*rho^2), ∫ x : V,
      ‖heatD2 (t-a) v w (x-b)-heatD2 t v w x‖)≤
      (4*heatC3 V+heatC2Dt V)*‖v‖*‖w‖ := by
  have hT : 0<4*rho^2 := by positivity
  have hh := heat_hessian_difference_far_integral (a := a) hT (by nlinarith) b v w
  have hp : (4*rho^2)^(-(1/2:ℝ))=(2*rho)⁻¹ := by
    rw [Real.rpow_neg hT.le,← Real.sqrt_eq_rpow,
      Real.sqrt_mul (by norm_num : (0:ℝ)≤4),Real.sqrt_sq hrho.le]
    have hs4 : Real.sqrt (4:ℝ)=2 := by
      nlinarith [Real.sq_sqrt (by norm_num : (0:ℝ)≤4),Real.sqrt_nonneg (4:ℝ)]
    rw [hs4]
  rw [hp] at hh
  have hs : ‖b‖*(2*rho)⁻¹≤(1/2:ℝ) := by
    rw [← div_eq_mul_inv,div_le_iff₀ (by positivity)]
    nlinarith
  have ht : |a| * (4*rho^2)⁻¹≤(1/4:ℝ) := by
    rw [← div_eq_mul_inv,div_le_iff₀ hT]
    nlinarith
  have hC3 : 0≤heatC3 V := heatC3_nonneg
  have hCt : 0≤heatC2Dt V := heatC2Dt_nonneg
  have hs' := mul_le_mul_of_nonneg_left hs
    (show 0≤8*‖v‖*‖w‖*heatC3 V by positivity)
  have ht' := mul_le_mul_of_nonneg_left ht
    (show 0≤4*‖v‖*‖w‖*heatC2Dt V by positivity)
  nlinarith

end BryantVerification.ParabolicLp
