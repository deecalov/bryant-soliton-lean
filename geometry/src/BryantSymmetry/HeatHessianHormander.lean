import BryantSymmetry.HeatHessianNearTime

noncomputable section
open MeasureTheory Real Set Filter
open scoped Topology RealInnerProductSpace
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean

set_option maxHeartbeats 2000000
variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
  [FiniteDimensional ℝ V] [MeasurableSpace V] [BorelSpace V] [Nontrivial V]

def heatHessianHormanderConst (V : Type*) [NormedAddCommGroup V]
    [InnerProductSpace ℝ V] [FiniteDimensional ℝ V] [MeasurableSpace V]
    [BorelSpace V] : ℝ := 4*heatC3 V+heatC2Dt V+4*heatC2One V

def heatHessianDifference (a : ℝ) (b v w : V) (z : ℝ × V) : ℝ :=
  ‖heatD2 (z.1-a) v w (z.2-b)-heatD2 z.1 v w z.2‖

def heatHessianOffBox (rho : ℝ) : Set (ℝ × V) :=
  {z | 4*rho^2<z.1 ∨ 4*rho≤‖z.2‖}

/-- A full, radius-independent integral bound for the actual causal kernel,
combining its early spatial tail with its late-time cancellation. -/
theorem heat_hessian_off_box_control {rho a : ℝ} (hrho : 0<rho)
    (ha : |a|≤rho^2) (b v w : V) (hb : ‖b‖≤rho) :
    IntegrableOn (heatHessianDifference a b v w) (heatHessianOffBox (V := V) rho)
      (volume.prod volume) ∧
    (∫ z : ℝ × V in heatHessianOffBox rho, heatHessianDifference a b v w z
      ∂(volume.prod volume))≤heatHessianHormanderConst V*‖v‖*‖w‖ := by
  let T : ℝ := 4*rho^2
  let G := heatHessianDifference a b v w
  let A : Set (ℝ × V) := Ioi T ×ˢ univ
  let B : Set (ℝ × V) := Iic T ×ˢ d2TailSet (4*rho)
  have hT : 0<T := by dsimp only [T]; positivity
  have hTa : 0<T-a := by dsimp only [T]; nlinarith [le_abs_self a]
  have hfar := heat_hessian_difference_far_control (a := a) hT (by dsimp [T]; nlinarith) b v w
  have hnear := heat_hessian_difference_near_control (a := a) hT hTa
    (show 0<4*rho by positivity) (show 0<2*rho by positivity) b v w (by linarith)
  have hiA : IntegrableOn G A (volume.prod volume) := by
    change Integrable G ((volume.prod volume).restrict (Ioi T ×ˢ univ))
    rw [← Measure.prod_restrict,Measure.restrict_univ]
    exact hfar.1
  have hiB : IntegrableOn G B (volume.prod volume) := by
    change Integrable G ((volume.prod volume).restrict (Iic T ×ˢ d2TailSet (4*rho)))
    rw [← Measure.prod_restrict]
    exact hnear.1
  have he : heatHessianOffBox (V := V) rho=A ∪ B := by
    ext z
    change (T<z.1 ∨ 4*rho≤‖z.2‖)↔((T<z.1 ∧ z.2∈(univ : Set V)) ∨
      (z.1≤T ∧ 4*rho≤‖z.2‖))
    constructor
    · rintro (ht | hx)
      · exact Or.inl ⟨ht,mem_univ _⟩
      · by_cases ht : T<z.1
        · exact Or.inl ⟨ht,mem_univ _⟩
        · exact Or.inr ⟨le_of_not_gt ht,hx⟩
    · rintro (⟨ht,_⟩ | ⟨_,hx⟩)
      · exact Or.inl ht
      · exact Or.inr hx
  have hd : Disjoint A B := by
    apply Set.disjoint_left.mpr
    intro z hzA hzB
    have h1 : T<z.1 := hzA.1
    have h2 : z.1≤T := hzB.1
    exact not_lt_of_ge h2 h1
  have hmB : MeasurableSet B := measurableSet_Iic.prod (d2TailSet_meas _)
  rw [he]
  refine ⟨integrableOn_union.mpr ⟨hiA,hiB⟩,?_⟩
  rw [setIntegral_union hd hmB hiA hiB,setIntegral_prod _ hiA,setIntegral_prod _ hiB]
  simp only [setIntegral_univ]
  have hfarBound := heat_hessian_difference_far_parabolic hrho ha b v w hb
  have hnearBound := heat_hessian_difference_near_parabolic hrho ha b v w hb
  change (∫ t : ℝ in Ioi (4*rho^2), ∫ x : V,
      ‖heatD2 (t-a) v w (x-b)-heatD2 t v w x‖)+
    (∫ t : ℝ in Iic (4*rho^2), ∫ x : V in d2TailSet (4*rho),
      ‖heatD2 (t-a) v w (x-b)-heatD2 t v w x‖)≤_
  dsimp only [heatHessianHormanderConst]
  nlinarith

def parabolicKernelExterior (rho : ℝ) : Set (ℝ × V) :=
  {z | 4*rho^2 < |z.1| ∨ 4*rho≤‖z.2‖}

/-- The actual Gaussian Hessian satisfies the parabolic Hormander condition
on the symmetric exterior, with its absolute integral well-defined. -/
theorem parabolic_heat_hessian_hormander {rho a : ℝ} (hrho : 0<rho)
    (ha : |a|≤rho^2) (b v w : V) (hb : ‖b‖≤rho) :
    IntegrableOn (heatHessianDifference a b v w) (parabolicKernelExterior (V := V) rho)
      (volume.prod volume) ∧
    (∫ z : ℝ × V in parabolicKernelExterior rho, heatHessianDifference a b v w z
      ∂(volume.prod volume))≤heatHessianHormanderConst V*‖v‖*‖w‖ := by
  let E := heatHessianOffBox (V := V) rho
  let S := parabolicKernelExterior (V := V) rho
  let G := heatHessianDifference a b v w
  have h := heat_hessian_off_box_control hrho ha b v w hb
  have hE : MeasurableSet E :=
    (measurableSet_lt measurable_const measurable_fst).union
      (measurableSet_le measurable_const measurable_snd.norm)
  have hmabs : Measurable (fun z : ℝ × V => |z.1|) := by
    simpa only [Real.norm_eq_abs] using (measurable_fst : Measurable (Prod.fst : ℝ × V → ℝ)).norm
  have hS : MeasurableSet S :=
    (measurableSet_lt measurable_const hmabs).union
      (measurableSet_le measurable_const measurable_snd.norm)
  have hES : E ⊆ S := by
    intro z hz
    rcases hz with ht | hx
    · exact Or.inl (ht.trans_le (le_abs_self _))
    · exact Or.inr hx
  have hzero (z : ℝ × V) (hzS : z ∈ S) (hzE : z ∉ E) : G z=0 := by
    have hnot : ¬ (4*rho^2<z.1 ∨ 4*rho≤‖z.2‖) := hzE
    have hnt := not_or.mp hnot
    have htAbs : 4*rho^2 < |z.1| := hzS.resolve_right hnt.2
    have htNeg : z.1≤ -(4*rho^2) := by
      by_cases ht : 0≤z.1
      · rw [abs_of_nonneg ht] at htAbs
        exact False.elim (hnt.1 htAbs)
      · rw [abs_of_neg (lt_of_not_ge ht)] at htAbs
        linarith
    have ht0 : z.1≤0 := by nlinarith
    have htA : z.1-a≤0 := by nlinarith [neg_le_abs a]
    dsimp only [G,heatHessianDifference]
    rw [heat_hessian_nonpos htA,heat_hessian_nonpos ht0,sub_self,norm_zero]
  have he : S.indicator G=E.indicator G := by
    funext z
    by_cases hzE : z ∈ E
    · rw [indicator_of_mem hzE,indicator_of_mem (hES hzE)]
    · by_cases hzS : z ∈ S
      · rw [indicator_of_mem hzS,indicator_of_notMem hzE,hzero z hzS hzE]
      · rw [indicator_of_notMem hzS,indicator_of_notMem hzE]
  constructor
  · apply (integrable_indicator_iff hS).mp
    rw [he]
    exact (integrable_indicator_iff hE).mpr h.1
  · change (∫ z : ℝ × V in S, G z ∂(volume.prod volume))≤_
    rw [← integral_indicator hS,he,integral_indicator hE]
    exact h.2

end BryantVerification.ParabolicLp
