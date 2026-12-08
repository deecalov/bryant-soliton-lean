import BryantSymmetry.RectangularMeanZero
import BryantSymmetry.HeatHessianRectangularSource
import BryantSymmetry.HessianCancellationTail

noncomputable section
open MeasureTheory Set Filter Real
open scoped Topology ContDiff
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean

set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
variable {V ι : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
  [FiniteDimensional ℝ V] [MeasurableSpace V] [BorelSpace V] [Nontrivial V] [Fintype ι]

omit [Nontrivial V] in
theorem rectangularBadSource_memLp
    (c : WithLp 2 (ℝ × V) ≃L[ℝ] (ι → ℝ)) (a b : ι → ℝ)
    (f : WithLp 2 (ℝ × V) → ℝ) (hf : Continuous f)
    {B : ℝ} (hB : 0≤B) (hb : ∀ p, ‖f p‖≤B) :
    MemLp (rectangularBadSource volume c a b f) 2 volume := by
  let A := rectangularMean volume c a b f
  exact rectangularSource_memLp c a b _ (hf.sub continuous_const)
    (add_nonneg hB (norm_nonneg A)) (fun p =>
      (norm_sub_le (f p) A).trans (add_le_add (hb p) (le_refl ‖A‖)))

/-- The actual L2 operator, rather than only a canceled formal integral,
has a uniform L1 tail bound on every genuine rectangular mean-zero piece. -/
theorem heatHessianL2_rectangular_bad_tail {rho : ℝ} (hrho : 0<rho) (v w : V)
    (q : WithLp 2 (ℝ × V)) (c : WithLp 2 (ℝ × V) ≃L[ℝ] (ι → ℝ)) (a b : ι → ℝ)
    (hgeom : rectangularClosure c a b ⊆ hessianSourceBox rho q)
    (f : WithLp 2 (ℝ × V) → ℝ) (hf : ContDiff ℝ ∞ f)
    {B : ℝ} (hB : 0≤B) (hb : ∀ p, ‖f p‖≤B) :
    IntegrableOn (heatHessL2 v w ((rectangularBadSource_memLp c a b f hf.continuous hB hb).toLp
      (rectangularBadSource volume c a b f))) (hessianExterior rho q) volume ∧
    (∫ z : WithLp 2 (ℝ × V) in hessianExterior rho q,
      ‖heatHessL2 v w ((rectangularBadSource_memLp c a b f hf.continuous hB hb).toLp
        (rectangularBadSource volume c a b f)) z‖)≤
      2*(heatHessianHormanderConst V*‖v‖*‖w‖)*
        (∫ p in rectangularRegion c a b, ‖f p‖) := by
  let A := rectangularMean volume c a b f
  let g : WithLp 2 (ℝ × V) → ℝ := fun p => f p-A
  let bad := rectangularBadSource volume c a b f
  let input := (rectangularBadSource_memLp c a b f hf.continuous hB hb).toLp bad
  let F := heatHessL2 v w input
  let H := heatHessianHormanderConst V*‖v‖*‖w‖
  have hg : ContDiff ℝ ∞ g := hf.sub contDiff_const
  have hb' (p : WithLp 2 (ℝ × V)) : ‖g p‖≤B+‖A‖ :=
    (norm_sub_le (f p) A).trans (add_le_add (hb p) (le_refl ‖A‖))
  have hB' : 0≤B+‖A‖ := add_nonneg hB (norm_nonneg _)
  have hbi : Integrable bad volume := rectangularBadSource_integrable c a b f hf.continuous
  have hbzero : (∫ p, bad p)=0 := rectangularBadSource_mean_zero c a b f
  have hbs (p : WithLp 2 (ℝ × V)) (hp : bad p≠0) : p ∈ hessianSourceBox rho q := by
    have hpQ : p ∈ rectangularRegion c a b := by
      by_contra hh
      apply hp
      simp only [bad,rectangularBadSource,rectangularSource,indicator_of_notMem hh]
    exact hgeom (rectangularRegion_subset_closure c a b hpQ)
  obtain ⟨hcI,hcBound⟩ := canceled_hessian_tail_bound hrho v w q bad hbi hbs
  have heq : (F : WithLp 2 (ℝ × V) → ℂ)=ᵐ[volume.restrict (hessianExterior rho q)]
      canceledHessianPotential v w q bad := by
    filter_upwards [ae_restrict_of_ae (heatHessianL2_rectangular_source v w c a b g hg hB' hb'),
      ae_restrict_mem (hessianExterior_measurable rho q)] with z hz he
    have hzK : z ∉ rectangularClosure c a b := by
      intro h
      exact Set.disjoint_left.mp (hessianSourceBox_disjoint_exterior hrho q) (hgeom h) he
    obtain ⟨hk,ht⟩ := hz hzK
    have hinput : (rectangularSource_memLp c a b g hg.continuous hB' hb').toLp
        (rectangularSource c a b g)=input := rfl
    rw [hinput] at ht
    exact ht.trans (canceled_hessian_eq_kernel v w q bad hbi hbzero z hk).symm
  refine ⟨hcI.congr heq.symm,?_⟩
  calc
    (∫ z : WithLp 2 (ℝ × V) in hessianExterior rho q, ‖F z‖)=
        ∫ z : WithLp 2 (ℝ × V) in hessianExterior rho q, ‖canceledHessianPotential v w q bad z‖ := by
      apply integral_congr_ae
      filter_upwards [heq] with z hz
      rw [hz]
    _ ≤ H*(∫ p, ‖bad p‖) := hcBound
    _ ≤ 2*H*(∫ p in rectangularRegion c a b, ‖f p‖) := by
      have hh := mul_le_mul_of_nonneg_left (rectangularBadSource_L1_bound (mu := volume) c a b f hf.continuous)
        (hessianHormanderFactor_nonneg v w)
      change H*(∫ p, ‖bad p‖)≤H*(2*(∫ p in rectangularRegion c a b, ‖f p‖)) at hh
      exact hh.trans_eq (by ring)

end BryantVerification.ParabolicLp
