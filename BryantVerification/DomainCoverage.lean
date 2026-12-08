import Mathlib

/-!
# Domain stitching at the finite-certificate boundary

The numerical certificates stop at `ξ = 400`.  This module makes the missing
tail premise explicit and proves that a compact certificate plus that premise
covers the whole nonnegative half-line.
-/

namespace BryantVerification

/-- Exact logical bridge between the certified compact interval and an
independent asymptotic-tail theorem. -/
theorem nonnegativeDomain_of_compact_and_tail
    (P : ℝ → Prop)
    (hcompact : ∀ ξ ∈ Set.Icc (0 : ℝ) 400, P ξ)
    (htail : ∀ ξ, 400 < ξ → P ξ) :
    ∀ ξ, 0 ≤ ξ → P ξ := by
  intro ξ hξ
  by_cases h400 : ξ ≤ 400
  · exact hcompact ξ ⟨hξ, h400⟩
  · exact htail ξ (lt_of_not_ge h400)

/-- Parameterized version used for the continuous family `n ∈ [3,6]`. -/
theorem parameterizedNonnegativeDomain_of_compact_and_tail
    (P : ℝ → ℝ → Prop)
    (hcompact : ∀ n ∈ Set.Icc (3 : ℝ) 6,
      ∀ ξ ∈ Set.Icc (0 : ℝ) 400, P n ξ)
    (htail : ∀ n ∈ Set.Icc (3 : ℝ) 6, ∀ ξ, 400 < ξ → P n ξ) :
    ∀ n ∈ Set.Icc (3 : ℝ) 6, ∀ ξ, 0 ≤ ξ → P n ξ := by
  intro n hn
  exact nonnegativeDomain_of_compact_and_tail (P n)
    (hcompact n hn) (htail n hn)

end BryantVerification
