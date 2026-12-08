import BryantVerification.TipPhysicalSeed
import BryantVerification.PhysicalInvariant

/-!
# Exact physical finite-horizon continuation of the normalized tip germ

This module joins the analytic construction through `ξ = 0` to the
first-exit theorem for the bounded clipped field.  The resulting curve solves
the original Bryant phase equation on every prescribed positive finite
horizon and retains the physical unit-first-integral conditions.
-/

namespace BryantVerification

open Set

/-- For every positive finite horizon and every `3 ≤ n ≤ 6`, a point of the
normalized analytic tip germ can be continued by an exact Bryant trajectory
up to that horizon.  The same trajectory stays in the canonical compact box
and preserves `0 < h ≤ 1`, `p ≤ 0`, and `I = 1` pointwise. -/
theorem exists_normalizedTip_exact_physical_on_Icc
    {n T : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6) (hT : 0 < T) :
    ∃ δ > 0, δ < T ∧ ∃ α : ℝ → BryantPhaseSpace,
      α δ = normalizedTipPhaseState n δ ∧
      (∀ t ∈ Icc δ T,
        0 < (α t).2.1 ∧ (α t).2.1 ≤ 1 ∧ (α t).2.2 ≤ 0 ∧
          bryantFirstIntegral n t (α t).2.1 (α t).2.2 = 1) ∧
      (∀ t ∈ Icc δ T,
        α t ∈ positiveBryantBox δ T (1 / (T + 2)) 1
          ((n - 2) ^ 2 / (2 * (n - 1)))) ∧
      ∀ t ∈ Icc δ T,
        HasDerivWithinAt α (bryantVectorField n (α t)) (Icc δ T) t := by
  obtain ⟨δ, hδ, hδT, hh, hh1, hp, hI, _hbox, _hhDeriv, _hpDeriv, _hres⟩ :=
    exists_normalizedTip_physical_seed hn3 hn6 hT
  obtain ⟨α, hαδ, hphysical, hbox, hexact⟩ :=
    bryantPhase_exists_on_unitFirstIntegralBox_with_physical_phase
      hn3 hδ hδT (normalizedTipPhaseState n δ)
        (normalizedTipPhaseState_time n δ) hh hh1 hp hI
  exact ⟨δ, hδ, hδT, α, hαδ, hphysical, hbox, hexact⟩

end BryantVerification
