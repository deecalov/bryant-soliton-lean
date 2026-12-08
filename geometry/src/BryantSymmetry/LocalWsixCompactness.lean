import BryantSymmetry.SpacetimeFieldCompactness

noncomputable section
set_option autoImplicit false
open MeasureTheory Set Filter LineDeriv
open scoped ENNReal ContDiff Topology BigOperators LineDeriv
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 1200000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST" => WithLp 2 (ℝ × E3)

theorem lpNorm_indicator_restrict {F : Type*} [NormedAddCommGroup F]
    (u : ST → F) {Ω : Set ST} (hΩ : MeasurableSet Ω) (hu : MemLp u 6 (volume.restrict Ω)) :
    lpNorm (Ω.indicator u) 6 volume = lpNorm u 6 (volume.restrict Ω) := by
  rw [← toReal_eLpNorm ((memLp_indicator_iff_restrict hΩ).mpr hu).aestronglyMeasurable,
    eLpNorm_indicator_eq_eLpNorm_restrict hΩ, toReal_eLpNorm hu.aestronglyMeasurable]

theorem schwartz_gradient_le_rawNorms (b : OrthonormalBasis (Fin 3) ℝ E3)
    (f : Fin 3 → SchwartzMap ST ℂ) {Ω : Set ST} (hΩ : MeasurableSet Ω) (k : Fin 3) :
    lpNorm (fun z => ‖fderiv ℝ (f k) z‖) 6 (volume.restrict Ω) ≤
      rawSystemT (fun l => f l) Ω + rawSystemG b (fun l => f l) Ω := by
  have hd (l : Fin 3) (v : ST) : MemLp (fun z => fderiv ℝ (f l) z v) 6 (volume.restrict Ω) := by
    have he : (fun z => fderiv ℝ (f l) z v) = (∂_{v} (f l) : SchwartzMap ST ℂ) := by
      funext z
      exact (SchwartzMap.lineDerivOp_apply_eq_fderiv v (f l) z).symm
    rw [he]
    exact ((∂_{v} (f l) : SchwartzMap ST ℂ).memLp 6 volume).restrict Ω
  have hi (l : Fin 3) (v : ST) := lpNorm_indicator_restrict _ hΩ (hd l v)
  have ht : lpNorm (fun z => fderiv ℝ (f k) z heatTimeDirection) 6 (volume.restrict Ω) ≤
      rawSystemT (fun l => f l) Ω := by
    rw [← hi k heatTimeDirection]
    unfold rawSystemT rawHeatTime
    exact Finset.single_le_sum (f := fun l : Fin 3 => lpNorm (Ω.indicator (fun z => fderiv ℝ (f l) z heatTimeDirection)) 6 volume) (fun l _ => lpNorm_nonneg) (Finset.mem_univ k)
  have hg : (∑ i, lpNorm (fun z => fderiv ℝ (f k) z (heatSpaceDirection (b i))) 6 (volume.restrict Ω)) ≤
      rawSystemG b (fun l => f l) Ω := by
    simp_rw [← hi k]
    unfold rawSystemG rawHeatFirst
    exact Finset.single_le_sum (f := fun l : Fin 3 => ∑ i : Fin 3, lpNorm (Ω.indicator (fun z => fderiv ℝ (f l) z (heatSpaceDirection (b i)))) 6 volume) (fun l _ => Finset.sum_nonneg fun _ _ => lpNorm_nonneg) (Finset.mem_univ k)
  exact (spacetime_gradient_lp_bound b (f k) Ω).trans (add_le_add ht hg)

theorem local_Wsix_compactness (b : OrthonormalBasis (Fin 3) ℝ E3)
    {R s : ℝ} (hR : 0 ≤ R) (hRs : R < s) {K : Set ST}
    (hK : IsCompact K) (hKR : K ⊆ parabolicCylinder R)
    (u : ℕ → Fin 3 → ST → ℂ)
    (hu : ∀ n k, ContDiffOn ℝ ∞ (u n k) (parabolicCylinder s))
    {A B : ℝ} (hA : 0 ≤ A) (hB : 0 ≤ B)
    (hval : ∀ n k z, z ∈ K → ‖u n k z‖ ≤ A)
    (hder : ∀ n, rawSystemT (u n) (parabolicCylinder R) +
      rawSystemG b (u n) (parabolicCylinder R) ≤ B) :
    ∃ σ : ℕ → ℕ, StrictMono σ ∧ ∃ v : K → (Fin 3 → ℂ),
      Continuous v ∧ TendstoUniformly (fun n (z : K) k => u (σ n) k z) v atTop := by
  let f := fun n k => localSchwartzExtension hR hRs (u n k) (hu n k)
  have he (n k : _) (z : ST) (hz : z ∈ parabolicCylinder R) : f n k z = u n k z :=
    localSchwartzExtension_eq hR hRs (u n k) (hu n k) hz
  have hn (n : ℕ) := rawSystemNorms_congr b (fun k => f n k) (u n)
    (parabolicCylinder R) (parabolicCylinder_open R) (he n)
  obtain ⟨σ,hσ,v,hv,ht⟩ := schwartz_Wsix_compactness (parabolicCylinder_open R) hK hKR f hA hB
    (fun n k z hz => by rw [he n k z (hKR hz)]; exact hval n k z hz)
    (fun n k => (schwartz_gradient_le_rawNorms b (f n) (parabolicCylinder_open R).measurableSet k).trans
      (by rw [(hn n).2.2.1, (hn n).2.1]; exact hder n))
  refine ⟨σ,hσ,v,hv,?_⟩
  have hfun : (fun n (z : K) k => f (σ n) k z) = (fun n (z : K) k => u (σ n) k z) := by
    funext n z k
    exact he (σ n) k z (hKR z.property)
  rwa [hfun] at ht

end BryantVerification.ParabolicLp
