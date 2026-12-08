import BryantVerification.BryantFirstIntegral
import BryantVerification.EndpointContinuation

/-!
# A finite-horizon continuation criterion from the unit first integral

This module composes the algebraic phase bounds furnished by the normalized
first integral with the compact positive-box endpoint theorem.  The result is
conditional on an already existing exact trajectory satisfying the physical
barriers `0 < h ≤ 1` and `p ≤ 0`; it does not assert those barrier hypotheses
or construct the trajectory.
-/

namespace BryantVerification

open Set Filter
open scoped Topology

/-- An exact physical trajectory on a finite positive interval has a finite,
nonsingular left endpoint at the right-hand time.  The explicit compact box
is supplied by the unit first integral: `h ≥ 1 / (T + 2)` and
`|p| ≤ (n - 2)² / (2 (n - 1))`.

This theorem is a continuation *criterion*: existence of `f` and preservation
of the physical barriers remain hypotheses. -/
theorem bryantPhase_has_finite_left_endpoint_of_unitFirstIntegral
    {n δ T : ℝ} (hn : 3 ≤ n) (hδ : 0 < δ) (hδT : δ < T)
    {f : ℝ → BryantPhaseSpace}
    (hftime : ∀ t ∈ Ioo δ T, (f t).1 = t)
    (hf : ∀ t ∈ Ioo δ T,
      HasDerivAt f (bryantVectorField n (f t)) t)
    (hI : ∀ t ∈ Ioo δ T,
      bryantFirstIntegral n t (f t).2.1 (f t).2.2 = 1)
    (hhpos : ∀ t ∈ Ioo δ T, 0 < (f t).2.1)
    (hhle : ∀ t ∈ Ioo δ T, (f t).2.1 ≤ 1)
    (hple : ∀ t ∈ Ioo δ T, (f t).2.2 ≤ 0) :
    ∃ g : ℝ → BryantPhaseSpace,
      EqOn f g (Ioo δ T) ∧
      g T ∈ positiveBryantBox δ T (1 / (T + 2)) 1
        ((n - 2) ^ 2 / (2 * (n - 1))) ∧
      Tendsto f (𝓝[<] T) (𝓝 (g T)) ∧
      Continuous g ∧
      (∀ t ∈ Ioo δ T,
        HasDerivAt g (bryantVectorField n (g t)) t) ∧
      HasDerivWithinAt g (bryantVectorField n (g T)) (Iic T) T := by
  have hT : 0 < T := hδ.trans hδT
  have hη : 0 < 1 / (T + 2) := by positivity
  have hbox : ∀ t ∈ Ioo δ T,
      f t ∈ positiveBryantBox δ T (1 / (T + 2)) 1
        ((n - 2) ^ 2 / (2 * (n - 1))) := by
    intro t ht
    have htpos : 0 < t := hδ.trans ht.1
    have hfinite := bryantFirstIntegral_one_finiteHorizonBox
      hn htpos ht.2.le (hhpos t ht) (hhle t ht) (hple t ht) (hI t ht)
    rw [positiveBryantBox]
    refine ⟨?_, ?_⟩
    · rw [hftime t ht]
      exact ⟨ht.1.le, ht.2.le⟩
    · exact ⟨⟨hfinite.1, hfinite.2.1⟩, abs_le.mp hfinite.2.2⟩
  exact bryantPhase_has_finite_left_endpoint_of_positiveBox
    hδ hη hδT hf hbox

end BryantVerification
