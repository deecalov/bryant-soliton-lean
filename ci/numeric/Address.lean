import BryantVerification.MPFIFixedCenteredCore

open BryantVerification.MPFIKernel.MPFIFixedCentered

example : LocalAddress.matches 1 ⟨0, 0, some 1⟩ (.blend 0 0 1) := by
  unfold LocalAddress.matches
  decide
example : ¬LocalAddress.matches 1 ⟨0, 0, some 1⟩ (.blend 0 0 0) := by
  unfold LocalAddress.matches
  decide
example : ¬LocalAddress.matches 0 ⟨0, 0, none⟩ (.tail 0 0) := by
  unfold LocalAddress.matches
  decide
example : ¬LocalAddress.matches 2 ⟨0, 0, some 0⟩ (.tail 0 0) := by
  unfold LocalAddress.matches
  decide
