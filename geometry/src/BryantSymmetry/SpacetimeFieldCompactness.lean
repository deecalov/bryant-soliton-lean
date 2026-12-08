import BryantSymmetry.ComplexSpacetimeMorrey
import Mathlib.Topology.ContinuousMap.Bounded.ArzelaAscoli

noncomputable section
set_option autoImplicit false
open MeasureTheory Set Filter
open scoped ENNReal ContDiff Topology BoundedContinuousFunction
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 1000000
set_option backward.isDefEq.respectTransparency false
local notation "ST" => WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))

theorem lpNorm_restrict_le {F : Type*} [NormedAddCommGroup F]
    {u : ST → F} {S Ω : Set ST} (hu : MemLp u 6 (volume.restrict Ω)) (hS : S ⊆ Ω) :
    lpNorm u 6 (volume.restrict S) ≤ lpNorm u 6 (volume.restrict Ω) := by
  have hm := Measure.restrict_mono hS (le_refl (volume : Measure ST))
  have hh := ENNReal.toReal_mono hu.eLpNorm_ne_top (eLpNorm_mono_measure u hm)
  simpa only [toReal_eLpNorm hu.aestronglyMeasurable,
    toReal_eLpNorm (hu.mono_measure hm).aestronglyMeasurable] using hh

theorem schwartz_Wsix_equicontinuous {Ω K : Set ST} (hΩ : IsOpen Ω) (hK : K ⊆ Ω)
    (f : ℕ → Fin 3 → SchwartzMap ST ℂ) {B : ℝ} (hB : 0 ≤ B)
    (hb : ∀ n k, lpNorm (fun z => ‖fderiv ℝ (f n k) z‖) 6 (volume.restrict Ω) ≤ B) :
    Equicontinuous (fun n (z : K) k => f n k z) := by
  intro x
  obtain ⟨R,hR,hball⟩ := Metric.mem_nhds_iff.mp (hΩ.mem_nhds (hK x.property))
  obtain ⟨C,hC,h⟩ := complex_spacetime_morrey_uniform (z₀ := (x : ST)) hR
  have hmod : Tendsto (fun y : K => C*(dist (x : ST) y)^(1/3 : ℝ)*B) (𝓝 x) (𝓝 0) := by
    have hc : Continuous (fun y : K => C*(dist (x : ST) y)^(1/3 : ℝ)*B) :=
      (continuous_const.mul ((Real.continuous_rpow_const (by norm_num : (0:ℝ) ≤ 1/3)).comp
        (continuous_const.dist continuous_subtype_val))).mul continuous_const
    simpa only [dist_self,Real.zero_rpow (by norm_num : (1/3:ℝ) ≠ 0),mul_zero,zero_mul] using hc.tendsto x
  rw [Metric.equicontinuousAt_iff_right]
  intro ε hε
  have hn : ∀ᶠ y : K in 𝓝 x, (y : ST) ∈ Metric.ball (x : ST) (R/2) :=
    continuous_subtype_val.continuousAt.eventually ((Metric.isOpen_ball).mem_nhds
      (by simpa using half_pos hR : (x : ST) ∈ Metric.ball (x : ST) (R/2)))
  filter_upwards [hn, hmod.eventually (gt_mem_nhds hε)] with y hy he n
  rw [dist_eq_norm]
  apply lt_of_le_of_lt _ he
  apply (pi_norm_le_iff_of_nonneg (by positivity : 0 ≤ C*(dist (x : ST) y)^(1/3 : ℝ)*B)).mpr
  intro k
  have hh := h (f n k) (x := (x : ST)) (y := (y : ST))
    (by simpa using half_pos hR) hy
  have hd := (lpNorm_restrict_le (spacetime_gradient_memLp (f n k) 6 Ω) hball).trans (hb n k)
  exact hh.trans (mul_le_mul_of_nonneg_left hd (by positivity))

theorem schwartz_Wsix_compactness {Ω K : Set ST} (hΩ : IsOpen Ω)
    (hK : IsCompact K) (hKΩ : K ⊆ Ω)
    (f : ℕ → Fin 3 → SchwartzMap ST ℂ) {A B : ℝ} (hA : 0 ≤ A) (hB : 0 ≤ B)
    (hval : ∀ n k z, z ∈ K → ‖f n k z‖ ≤ A)
    (hgrad : ∀ n k, lpNorm (fun z => ‖fderiv ℝ (f n k) z‖) 6 (volume.restrict Ω) ≤ B) :
    ∃ σ : ℕ → ℕ, StrictMono σ ∧ ∃ v : K → (Fin 3 → ℂ),
      Continuous v ∧ TendstoUniformly (fun n (z : K) k => f (σ n) k z) v atTop := by
  classical
  let : CompactSpace K := isCompact_iff_compactSpace.mp hK
  let fc : ℕ → (K →ᵇ (Fin 3 → ℂ)) := fun n =>
    BoundedContinuousFunction.mkOfCompact ⟨fun z k => f n k z,
      continuous_pi fun k => (f n k).continuous.comp continuous_subtype_val⟩
  have hEq := schwartz_Wsix_equicontinuous hΩ hKΩ f hB hgrad
  have hE : Equicontinuous ((↑) : Set.range fc → K → (Fin 3 → ℂ)) := by
    have he := hEq.comp (fun a : Set.range fc => a.property.choose)
    have hh : (fun a : Set.range fc => fun (z : K) k => f a.property.choose k z) =
        ((↑) : Set.range fc → K → (Fin 3 → ℂ)) := by
      funext a z k
      exact congrArg (fun g : K →ᵇ (Fin 3 → ℂ) => g z k) a.property.choose_spec
    rwa [← hh]
  have hE' : Equicontinuous ((↑) : Set.range fc → K → (Fin 3 → ℂ)) := hE
  have hcomp := BoundedContinuousFunction.arzela_ascoli
    (Metric.closedBall (0 : Fin 3 → ℂ) A) (isCompact_closedBall _ _) (Set.range fc)
    (fun g z hg => by
      obtain ⟨n,rfl⟩ := hg
      rw [Metric.mem_closedBall,dist_zero_right]
      change ‖(fun k => f n k z)‖ ≤ A
      exact (pi_norm_le_iff_of_nonneg hA).mpr (fun k => hval n k z z.property)) hE'
  obtain ⟨v,_hv,σ,hσ,ht⟩ := hcomp.tendsto_subseq (fun n => subset_closure (mem_range_self n))
  exact ⟨σ,hσ,v,v.continuous,BoundedContinuousFunction.tendsto_iff_tendstoUniformly.mp ht⟩

end BryantVerification.ParabolicLp
