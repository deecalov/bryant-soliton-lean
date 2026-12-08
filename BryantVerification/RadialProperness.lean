import BryantVerification.RadialGlobalInverse
import Mathlib.Topology.Maps.Proper.CompactlyGenerated
import Mathlib.Analysis.Normed.Module.FiniteDimension

/-! # A growing geometric potential makes the normal map proper -/

namespace BryantVerification
namespace GlobalRadialChart

open Set

variable {E M : Type*} [NormedAddCommGroup E] [ProperSpace E]
  [TopologicalSpace M] [T2Space M] [CompactlyCoherentSpace M]

/-- A lower bound along normal rays suffices; the potential itself need not
have compact sublevels as a hypothesis. -/
theorem proper_of_potential_growth {f : E → M} (hf : Continuous f)
    {U : M → ℝ} (hU : Continuous U) {c C : ℝ} (hc : 0 < c)
    (hg : ∀ x, c * ‖x‖ - C ≤ U (f x)) : IsProperMap f := by
  apply isProperMap_iff_isCompact_preimage.mpr
  refine ⟨hf, fun K hK => ?_⟩
  obtain ⟨b, hb⟩ := (hK.image hU).bddAbove
  apply (isCompact_closedBall (0 : E) ((b + C) / c)).of_isClosed_subset
    (hK.isClosed.preimage hf)
  intro x hx
  have hux : U (f x) ≤ b := hb ⟨f x, hx, rfl⟩
  have hnorm : ‖x‖ ≤ (b + C) / c := (le_div_iff₀ hc).mpr (by linarith [hg x])
  simpa only [Metric.mem_closedBall, dist_zero_right] using hnorm

noncomputable def homeomorphOfPotentialGrowth [PreconnectedSpace M]
    {f : E → M} (hl : IsLocalHomeomorph f)
    {U : M → ℝ} (hU : Continuous U) {c C : ℝ} (hc : 0 < c)
    (hg : ∀ x, c * ‖x‖ - C ≤ U (f x)) {p : M}
    (hp : ∃! x : E, f x = p) : E ≃ₜ M :=
  homeomorphOfClosedLocalHomeomorph hl
    (proper_of_potential_growth hl.continuous hU hc hg).isClosedMap hp

end GlobalRadialChart
end BryantVerification
