import BryantSymmetry.HeatHessianTestSource
import BryantSymmetry.HeatHessianHormander

noncomputable section
open MeasureTheory Set Real
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
  [FiniteDimensional ℝ V] [MeasurableSpace V] [BorelSpace V] [Nontrivial V]

def hessianExterior (rho : ℝ) (q : WithLp 2 (ℝ × V)) : Set (WithLp 2 (ℝ × V)) :=
  {z | 4*rho^2 < |(z-q).fst| ∨ 4*rho≤‖(z-q).snd‖}

def hessianSourceBox (rho : ℝ) (q : WithLp 2 (ℝ × V)) : Set (WithLp 2 (ℝ × V)) :=
  {p | |(p-q).fst|≤rho^2 ∧ ‖(p-q).snd‖≤rho}

omit [Nontrivial V] in
theorem hessianExterior_measurable (rho : ℝ) (q : WithLp 2 (ℝ × V)) :
    MeasurableSet (hessianExterior rho q) := by
  unfold hessianExterior
  have ht : Measurable (fun z : WithLp 2 (ℝ × V) => |(z-q).fst|) := by fun_prop
  have hx : Measurable (fun z : WithLp 2 (ℝ × V) => ‖(z-q).snd‖) := by fun_prop
  exact (measurableSet_lt measurable_const ht).union (measurableSet_le measurable_const hx)

theorem hessian_hormander_at_zero {rho : ℝ} (hrho : 0<rho)
    (p : WithLp 2 (ℝ × V)) (hp : |p.fst|≤rho^2 ∧ ‖p.snd‖≤rho) (v w : V) :
    IntegrableOn (fun z => ‖spaceTimeHessian v w (z-p)-spaceTimeHessian v w z‖)
      (hessianExterior rho 0) volume ∧
    (∫ z : WithLp 2 (ℝ × V) in hessianExterior rho 0,
      ‖spaceTimeHessian v w (z-p)-spaceTimeHessian v w z‖)≤
      heatHessianHormanderConst V*‖v‖*‖w‖ := by
  have h := parabolic_heat_hessian_hormander hrho hp.1 p.snd v w hp.2
  have hm := WithLp.volume_preserving_ofLp (U := ℝ) (V := V)
  have he := (MeasurableEquiv.toLp 2 (ℝ × V)).symm.measurableEmbedding
  have hI : IntegrableOn (heatHessianDifference p.fst p.snd v w)
      (parabolicKernelExterior rho) (volume : Measure (ℝ × V)) := by
    simpa only [Measure.volume_eq_prod] using h.1
  have hi := (hm.restrict_preimage_emb he (parabolicKernelExterior rho)).integrable_comp_of_integrable hI
  have hs : WithLp.ofLp ⁻¹' parabolicKernelExterior (V := V) rho=hessianExterior rho 0 := by
    ext z
    simp only [hessianExterior,parabolicKernelExterior,mem_preimage,mem_ofPred_eq,sub_zero]
    rfl
  constructor
  · rw [hs] at hi
    change IntegrableOn (fun z => ‖spaceTimeHessian v w (z-p)-spaceTimeHessian v w z‖)
      (hessianExterior rho 0) volume at hi
    exact hi
  · have heq := hm.setIntegral_preimage_emb he (heatHessianDifference p.fst p.snd v w)
      (parabolicKernelExterior rho)
    rw [hs,Measure.volume_eq_prod] at heq
    calc
      _ = ∫ z : ℝ × V in parabolicKernelExterior rho, heatHessianDifference p.fst p.snd v w z
          ∂(volume.prod volume) := heq
      _ ≤ _ := h.2

/-- The actual Hormander bound is uniform after translating both the
source box and its exterior to any space-time center. -/
theorem hessian_hormander_translated {rho : ℝ} (hrho : 0<rho)
    (p q : WithLp 2 (ℝ × V)) (hp : p ∈ hessianSourceBox rho q) (v w : V) :
    IntegrableOn (fun z => ‖spaceTimeHessian v w (z-p)-spaceTimeHessian v w (z-q)‖)
      (hessianExterior rho q) volume ∧
    (∫ z : WithLp 2 (ℝ × V) in hessianExterior rho q,
      ‖spaceTimeHessian v w (z-p)-spaceTimeHessian v w (z-q)‖)≤
      heatHessianHormanderConst V*‖v‖*‖w‖ := by
  have h := hessian_hormander_at_zero hrho (p-q) hp v w
  have hm := measurePreserving_sub_right (volume : Measure (WithLp 2 (ℝ × V))) q
  have he := (MeasurableEquiv.subRight q).measurableEmbedding
  have hi := (hm.restrict_preimage_emb he (hessianExterior rho 0)).integrable_comp_of_integrable h.1
  have hs : (fun z : WithLp 2 (ℝ × V) => z-q) ⁻¹' hessianExterior rho 0=hessianExterior rho q := by
    ext z
    simp only [hessianExterior,mem_preimage,mem_ofPred_eq,sub_zero]
  have hd (z : WithLp 2 (ℝ × V)) : (z-q)-(p-q)=z-p := by abel
  constructor
  · change Integrable _ (volume.restrict (hessianExterior rho q))
    simpa only [hs,Function.comp_def,hd] using hi
  · have heq := hm.setIntegral_preimage_emb he
      (fun z => ‖spaceTimeHessian v w (z-(p-q))-spaceTimeHessian v w z‖) (hessianExterior rho 0)
    rw [hs] at heq
    simp only [hd] at heq
    exact heq.trans_le h.2

theorem hessianHormanderFactor_nonneg (v w : V) :
    0≤heatHessianHormanderConst V*‖v‖*‖w‖ := by
  have h := (hessian_hormander_at_zero (by norm_num : (0 : ℝ)<1)
    (0 : WithLp 2 (ℝ × V)) (by simp) v w).2
  simpa only [sub_zero,sub_self,norm_zero,integral_zero] using h

omit [InnerProductSpace ℝ V] [FiniteDimensional ℝ V] [MeasurableSpace V] [BorelSpace V] [Nontrivial V] in
theorem hessianSourceBox_disjoint_exterior {rho : ℝ} (hrho : 0<rho) (q : WithLp 2 (ℝ × V)) :
    Disjoint (hessianSourceBox rho q) (hessianExterior rho q) := by
  apply Set.disjoint_left.mpr
  intro z hz he
  rcases he with ht | hx
  · have h := hz.1
    nlinarith [sq_pos_of_pos hrho]
  · have h := hz.2
    linarith

end BryantVerification.ParabolicLp
