import BryantVerification.MPFISelectorGeometryCore
import BryantVerification.ConcreteMPFISelector

/-!
# Concrete exact-knot facts for selector geometry

These facts connect the proof-oriented scaled-dyadic checker to the concrete
selector cut lists.  Every reduction below uses the exact 493 generated
binary64 knot words.  No replay-domain rectangle or centered-AD2 value occurs
in this module.
-/

namespace BryantVerification.MPFIKernel.ConcreteSelectorGeometry

open BryantVerification.MPFIKernel.MPFISelectorGeometry
open BryantVerification.MPFIKernel.MPFIRowFormat

private abbrev concreteKnots :=
  BryantVerification.Generated.MPFIEvaluatorData.knots

private abbrev concreteCuts :=
  BryantVerification.MPFIKernel.ConcreteSelector.cuts

theorem selector_bits_match :
    SelectorBitsMatch concreteCuts concreteKnots where
  nCuts := rfl
  tipCuts := rfl
  tailCuts := rfl

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem n_cuts_sorted : concreteCuts.nCuts.Pairwise (· < ·) := by
  rw [selector_bits_match.nCuts]
  apply scaledBitsStrictChainB_pairwise
  rfl

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem tip_cuts_sorted : concreteCuts.tipCuts.Pairwise (· < ·) := by
  rw [selector_bits_match.tipCuts]
  apply scaledBitsStrictChainB_pairwise
  rfl

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem tail_cuts_sorted : concreteCuts.tailCuts.Pairwise (· < ·) := by
  rw [selector_bits_match.tailCuts]
  apply scaledBitsStrictChainB_pairwise
  rfl

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem tail_bit_cuts_positive :
    ∀ cut ∈ interiorBitCuts concreteKnots.tailKnots,
      (0 : ℚ) < binary64Rat cut := by
  apply scaledBitsPositiveB_sound
  rfl

end BryantVerification.MPFIKernel.ConcreteSelectorGeometry
