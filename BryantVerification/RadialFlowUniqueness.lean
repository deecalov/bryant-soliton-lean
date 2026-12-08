import BryantVerification.CoordinateGeodesic

/-! # Uniqueness of finite-dimensional smooth ODEs on a compact interval

The uniform Lipschitz bound is derived from compactness; it is not an input.
-/

namespace BryantVerification

open Set Filter Metric
open scoped Topology ContDiff

set_option backward.isDefEq.respectTransparency false

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]

theorem ode_solution_unique_of_contDiff_continuousOn
    {V : E → E} (hV : ContDiff ℝ 1 V) {f g : ℝ → E} {a b t₀ : ℝ}
    (hf : ContinuousOn f (Icc a b)) (hg : ContinuousOn g (Icc a b))
    (hf' : ∀ t ∈ Ioo a b, HasDerivAt f (V (f t)) t)
    (hg' : ∀ t ∈ Ioo a b, HasDerivAt g (V (g t)) t)
    (ht₀ : t₀ ∈ Ioo a b) (heq : f t₀ = g t₀) : EqOn f g (Icc a b) := by
  have hcompact : IsCompact (f '' Icc a b ∪ g '' Icc a b) :=
    (isCompact_Icc.image_of_continuousOn hf).union (isCompact_Icc.image_of_continuousOn hg)
  obtain ⟨R, _, hR⟩ := hcompact.isBounded.exists_pos_norm_le
  obtain ⟨K, hLip⟩ := hV.contDiffOn.exists_lipschitzOnWith (by simp)
    (convex_closedBall (0 : E) R) (isCompact_closedBall (0 : E) R)
  have hfg : EqOn f g (Ioo a b) := by
    apply ODE_solution_unique_of_mem_Ioo (v := fun _ => V)
      (s := fun _ => closedBall (0 : E) R) (fun _ _ => hLip) ht₀
    · intro t ht
      refine ⟨hf' t ht, ?_⟩
      rw [mem_closedBall, dist_zero_right]
      exact hR _ (Or.inl (mem_image_of_mem _ ⟨ht.1.le, ht.2.le⟩))
    · intro t ht
      refine ⟨hg' t ht, ?_⟩
      rw [mem_closedBall, dist_zero_right]
      exact hR _ (Or.inr (mem_image_of_mem _ ⟨ht.1.le, ht.2.le⟩))
    · exact heq
  exact hfg.of_subset_closure hf hg Ioo_subset_Icc_self
    (by rw [closure_Ioo (ht₀.1.trans ht₀.2).ne])

theorem ode_solution_unique_of_contDiff_on_compact_interval
    {V : E → E} (hV : ContDiff ℝ 1 V) {f g : ℝ → E} {a b t₀ : ℝ}
    (hf : Continuous f) (hg : Continuous g)
    (hf' : ∀ t ∈ Ioo a b, HasDerivAt f (V (f t)) t)
    (hg' : ∀ t ∈ Ioo a b, HasDerivAt g (V (g t)) t)
    (ht₀ : t₀ ∈ Ioo a b) (heq : f t₀ = g t₀) : EqOn f g (Icc a b) :=
  ode_solution_unique_of_contDiff_continuousOn hV hf.continuousOn hg.continuousOn
    hf' hg' ht₀ heq

end BryantVerification
