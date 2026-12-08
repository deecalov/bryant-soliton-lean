import BryantSymmetry.HessianHormanderTranslation

noncomputable section
open MeasureTheory Set Filter Real
open scoped Topology
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
  [FiniteDimensional ℝ V] [MeasurableSpace V] [BorelSpace V] [Nontrivial V]

def canceledHessianPotential (v w : V) (q : WithLp 2 (ℝ × V))
    (h : WithLp 2 (ℝ × V) → ℂ) (z : WithLp 2 (ℝ × V)) : ℂ :=
  ∫ p : WithLp 2 (ℝ × V),
    ((spaceTimeHessian v w (z-p)-spaceTimeHessian v w (z-q) : ℝ) : ℂ)*h p

omit [Nontrivial V] in
theorem canceled_hessian_eq_kernel (v w : V) (q : WithLp 2 (ℝ × V))
    (h : WithLp 2 (ℝ × V) → ℂ) (hh : Integrable h volume) (hzero : (∫ p, h p)=0)
    (z : WithLp 2 (ℝ × V))
    (hk : Integrable (fun p => (spaceTimeHessian v w (z-p) : ℂ)*h p) volume) :
    canceledHessianPotential v w q h z=
      ∫ p : WithLp 2 (ℝ × V), (spaceTimeHessian v w (z-p) : ℂ)*h p := by
  have he : (fun p : WithLp 2 (ℝ × V) =>
      ((spaceTimeHessian v w (z-p)-spaceTimeHessian v w (z-q) : ℝ) : ℂ)*h p)=
      (fun p => (spaceTimeHessian v w (z-p) : ℂ)*h p-
        (spaceTimeHessian v w (z-q) : ℂ)*h p) := by
    funext p
    push_cast
    ring
  rw [canceledHessianPotential,he,integral_sub hk (hh.const_mul _),integral_const_mul,hzero,mul_zero,sub_zero]

/-- The uniform translated Hormander estimate controls the genuine
joint canceled-kernel integral for an arbitrary L1 source in its core. -/
theorem canceled_hessian_joint_bound {rho : ℝ} (hrho : 0<rho)
    (v w : V) (q : WithLp 2 (ℝ × V)) (h : WithLp 2 (ℝ × V) → ℂ)
    (hh : Integrable h volume) (hs : ∀ p, h p≠0 → p ∈ hessianSourceBox rho q) :
    Integrable (fun pz : WithLp 2 (ℝ × V) × WithLp 2 (ℝ × V) =>
      ((spaceTimeHessian v w (pz.2-pz.1)-spaceTimeHessian v w (pz.2-q) : ℝ) : ℂ)*h pz.1)
      (volume.prod (volume.restrict (hessianExterior rho q))) ∧
    (∫ p : WithLp 2 (ℝ × V), ∫ z : WithLp 2 (ℝ × V) in hessianExterior rho q,
      ‖((spaceTimeHessian v w (z-p)-spaceTimeHessian v w (z-q) : ℝ) : ℂ)*h p‖)≤
      (heatHessianHormanderConst V*‖v‖*‖w‖)*(∫ p, ‖h p‖) := by
  let mu : Measure (WithLp 2 (ℝ × V)) := volume.restrict (hessianExterior rho q)
  let H := heatHessianHormanderConst V*‖v‖*‖w‖
  let F : WithLp 2 (ℝ × V) × WithLp 2 (ℝ × V) → ℂ := fun pz =>
    ((spaceTimeHessian v w (pz.2-pz.1)-spaceTimeHessian v w (pz.2-q) : ℝ) : ℂ)*h pz.1
  have hFm : AEStronglyMeasurable F (volume.prod mu) := by
    have hk : Measurable (fun pz : WithLp 2 (ℝ × V) × WithLp 2 (ℝ × V) =>
      ((spaceTimeHessian v w (pz.2-pz.1)-spaceTimeHessian v w (pz.2-q) : ℝ) : ℂ)) := by fun_prop
    exact hk.aestronglyMeasurable.mul hh.aestronglyMeasurable.comp_fst
  have hslice (p : WithLp 2 (ℝ × V)) : Integrable (fun z => F (p,z)) mu := by
    by_cases hp : h p=0
    · simp only [F,hp,mul_zero]
      exact integrable_zero _ _ _
    · have hi : Integrable (fun z => spaceTimeHessian v w (z-p)-spaceTimeHessian v w (z-q)) mu :=
        (integrable_norm_iff (by fun_prop : AEStronglyMeasurable
          (fun z => spaceTimeHessian v w (z-p)-spaceTimeHessian v w (z-q)) mu)).mp
          (hessian_hormander_translated hrho p q (hs p hp) v w).1
      have hiC : Integrable (fun z => ((spaceTimeHessian v w (z-p)-spaceTimeHessian v w (z-q) : ℝ) : ℂ)) mu :=
        hi.ofReal
      exact hiC.mul_const (h p)
  have hpoint (p : WithLp 2 (ℝ × V)) : (∫ z, ‖F (p,z)‖ ∂mu)≤H*‖h p‖ := by
    by_cases hp : h p=0
    · simp only [F,hp,mul_zero,norm_zero,integral_zero]
      rfl
    · calc
        (∫ z, ‖F (p,z)‖ ∂mu)=
            (∫ z, ‖spaceTimeHessian v w (z-p)-spaceTimeHessian v w (z-q)‖ ∂mu)*‖h p‖ := by
          simp only [F,norm_mul,Complex.norm_real,integral_mul_const]
        _ ≤ H*‖h p‖ := mul_le_mul_of_nonneg_right
          (hessian_hormander_translated hrho p q (hs p hp) v w).2 (norm_nonneg _)
  have hJ : Integrable (fun p => ∫ z, ‖F (p,z)‖ ∂mu) volume := by
    apply (hh.norm.const_mul H).mono' hFm.norm.integral_prod_right'
    apply Eventually.of_forall
    intro p
    rw [Real.norm_eq_abs,abs_of_nonneg (integral_nonneg (fun _ => norm_nonneg _))]
    exact hpoint p
  refine ⟨(integrable_prod_iff hFm).mpr ⟨Eventually.of_forall hslice,hJ⟩,?_⟩
  calc
    _ ≤ ∫ p, H*‖h p‖ := integral_mono hJ (hh.norm.const_mul H) hpoint
    _ = H*(∫ p, ‖h p‖) := integral_const_mul _ _

theorem canceled_hessian_tail_bound {rho : ℝ} (hrho : 0<rho)
    (v w : V) (q : WithLp 2 (ℝ × V)) (h : WithLp 2 (ℝ × V) → ℂ)
    (hh : Integrable h volume) (hs : ∀ p, h p≠0 → p ∈ hessianSourceBox rho q) :
    IntegrableOn (canceledHessianPotential v w q h) (hessianExterior rho q) volume ∧
    (∫ z : WithLp 2 (ℝ × V) in hessianExterior rho q, ‖canceledHessianPotential v w q h z‖)≤
      (heatHessianHormanderConst V*‖v‖*‖w‖)*(∫ p, ‖h p‖) := by
  obtain ⟨hF,hbound⟩ := canceled_hessian_joint_bound hrho v w q h hh hs
  have hi : IntegrableOn (canceledHessianPotential v w q h) (hessianExterior rho q) volume :=
    hF.integral_prod_right
  refine ⟨hi,?_⟩
  calc
    _ ≤ ∫ z : WithLp 2 (ℝ × V) in hessianExterior rho q, ∫ p : WithLp 2 (ℝ × V),
        ‖((spaceTimeHessian v w (z-p)-spaceTimeHessian v w (z-q) : ℝ) : ℂ)*h p‖ :=
      integral_mono hi.norm hF.integral_norm_prod_right
        (fun z => norm_integral_le_integral_norm _)
    _ = ∫ p : WithLp 2 (ℝ × V), ∫ z : WithLp 2 (ℝ × V) in hessianExterior rho q,
        ‖((spaceTimeHessian v w (z-p)-spaceTimeHessian v w (z-q) : ℝ) : ℂ)*h p‖ :=
      (integral_integral_swap hF.norm).symm
    _ ≤ _ := hbound

end BryantVerification.ParabolicLp
