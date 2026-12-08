import BryantVerification.MPFISelectorCompleteness
import BryantVerification.Generated.MPFIEvaluatorData

/-!
# Concrete canonical selector for the frozen binary64 atlas

The three interior cut lists below are decoded directly from the exact knot
words already audited in `Generated.MPFIEvaluatorData`.  Thus the selector
used by `exactFrozenAtlas` can now be fixed in the kernel rather than left as
an arbitrary function.  Physical binary-file-to-generated-source provenance
is still a separate trust-boundary item.
-/

namespace BryantVerification.MPFIKernel.ConcreteSelector

open MPFIEvaluator
open MPFISelector
open BryantVerification.Generated

set_option maxRecDepth 100000 in
abbrev cuts : SelectorCuts where
  nCuts := interiorCuts MPFIEvaluatorData.knots.nKnots
  tipCuts := interiorCuts MPFIEvaluatorData.knots.tipKnots
  tailCuts := interiorCuts MPFIEvaluatorData.knots.tailKnots
  nShape := by
    apply interiorCuts_length (cells := nCellCount) (by rfl)
    decide
  tipShape := by
    apply interiorCuts_length (cells := tipCellCount) (by rfl)
    decide
  tailShape := by
    apply interiorCuts_length (cells := tailCellCount) (by rfl)
    decide

/-- Canonical right-owned selector tied definitionally to all 493 frozen
binary64 knot words (409 dimension, 35 tip, and 51 tail knots). -/
noncomputable abbrev select : FrozenAtlasPoint → CellAddress := cuts.select

theorem exact_knot_payload :
    cuts.nCuts = interiorCuts MPFIEvaluatorData.knots.nKnots ∧
    cuts.tipCuts = interiorCuts MPFIEvaluatorData.knots.tipKnots ∧
    cuts.tailCuts = interiorCuts MPFIEvaluatorData.knots.tailKnots := by
  exact ⟨rfl, rfl, rfl⟩

theorem cell_counts :
    cuts.nCuts.length + 1 = 408 ∧
    cuts.tipCuts.length + 1 = 34 ∧
    cuts.tailCuts.length + 1 = 50 := by
  exact ⟨cuts.nShape, cuts.tipShape, cuts.tailShape⟩

end BryantVerification.MPFIKernel.ConcreteSelector
