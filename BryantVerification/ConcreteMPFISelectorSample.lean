import BryantVerification.ConcreteMPFISelector
import BryantVerification.Generated.MPFIEvaluatorSamples

/-!
# Concrete selector-completeness replay for generated row zero

This lightweight sample contains no centered AD2 coefficients.  It checks
the actual first generated closed row against the concrete 493-word knot
selector, enumerates its three non-primary right-face addresses, and proves
that their exact canonical slices cover every point for which the dynamic
selector differs from the primary address.
-/

namespace BryantVerification.MPFIKernel.ConcreteSelectorSample

open BryantVerification
open BryantVerification.MPFIKernel.MPFIRowFormat
open BryantVerification.MPFIKernel.MPFISelector
open BryantVerification.MPFIKernel.MPFISelector.SelectorCuts
open BryantVerification.MPFIKernel.ConcreteSelector
open BryantVerification.MPFIKernel.MPFIEvaluator
open BryantVerification.MPFIKernel.MPFIEvaluatorSamples

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem nLowerOwner : rightOwnerNat cuts.nCuts
    (tipBox.domain.nRange.lower : ℝ) = 0 := by
  norm_num [cuts, interiorCuts, rightOwnerNat, tipBox,
    binary64Rat, binary64Scaled, ScaledDyadic.toRat, binary64RatFull]

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem nUpperOwner : rightOwnerNat cuts.nCuts
    (tipBox.domain.nRange.upper : ℝ) = 1 := by
  norm_num [cuts, interiorCuts, rightOwnerNat, tipBox,
    binary64Rat, binary64Scaled, ScaledDyadic.toRat, binary64RatFull]

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem xLowerOwner : rightOwnerNat cuts.tipCuts
    (tipBox.domain.coordinateRange.lower : ℝ) = 0 := by
  norm_num [cuts, interiorCuts, rightOwnerNat, tipBox,
    binary64Rat, binary64Scaled, ScaledDyadic.toRat, binary64RatFull]

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem xUpperOwner : rightOwnerNat cuts.tipCuts
    (tipBox.domain.coordinateRange.upper : ℝ) = 1 := by
  norm_num [cuts, interiorCuts, rightOwnerNat, tipBox,
    binary64Rat, binary64Scaled, ScaledDyadic.toRat, binary64RatFull]

def n0 : Fin nCellCount := ⟨0, by decide⟩
def n1 : Fin nCellCount := ⟨1, by decide⟩
def x0 : Fin tipCellCount := ⟨0, by decide⟩
def x1 : Fin tipCellCount := ⟨1, by decide⟩

def primary : CellAddress := .tip n0 x0
def nx1 : CellAddress := .tip n0 x1
def n1x0 : CellAddress := .tip n1 x0
def n1x1 : CellAddress := .tip n1 x1

def geometryCases : List BoundaryGeometryCase :=
  [⟨nx1, addressSlice cuts tipBox nx1⟩,
   ⟨n1x0, addressSlice cuts tipBox n1x0⟩,
   ⟨n1x1, addressSlice cuts tipBox n1x1⟩]

set_option maxRecDepth 100000 in
def rowZeroGeometry : SelectorGeometryCoverage cuts tipBox primary where
  cases := geometryCases
  chart := Or.inl rfl
  blendPositive := by intro h; contradiction
  addresses := by
    intro address hcandidate
    cases address with
    | tip nCell xCell =>
        rcases hcandidate with ⟨_hchart, hn, hx⟩
        unfold SelectorCuts.DirectCandidate DirectIndexCandidate at hn hx
        rw [nLowerOwner, nUpperOwner] at hn
        rw [xLowerOwner, xUpperOwner] at hx
        have hnCases : nCell.val = 0 ∨ nCell.val = 1 := by omega
        have hxCases : xCell.val = 0 ∨ xCell.val = 1 := by omega
        rcases hnCases with hn0 | hn1 <;>
          rcases hxCases with hx0 | hx1
        · left
          apply congrArg₂ CellAddress.tip
          · exact Fin.ext hn0
          · exact Fin.ext hx0
        · right
          refine ⟨⟨nx1, addressSlice cuts tipBox nx1⟩, ?_, ?_⟩
          · simp [geometryCases]
          · apply congrArg₂ CellAddress.tip
            · exact Fin.ext hn0
            · exact Fin.ext hx1
        · right
          refine ⟨⟨n1x0, addressSlice cuts tipBox n1x0⟩, ?_, ?_⟩
          · simp [geometryCases]
          · apply congrArg₂ CellAddress.tip
            · exact Fin.ext hn1
            · exact Fin.ext hx0
        · right
          refine ⟨⟨n1x1, addressSlice cuts tipBox n1x1⟩, ?_, ?_⟩
          · simp [geometryCases]
          · apply congrArg₂ CellAddress.tip
            · exact Fin.ext hn1
            · exact Fin.ext hx1
    | blend nCell xCell zCell =>
        simp only [CandidateAddress] at hcandidate
        norm_num [tipBox] at hcandidate
    | tail nCell zCell =>
        simp only [CandidateAddress] at hcandidate
        norm_num [tipBox] at hcandidate
  sliceContained := by
    intro boundary hmem
    simp [geometryCases] at hmem
    rcases hmem with rfl | rfl | rfl <;> exact DomainContains.refl _

theorem rowZeroGeometry_complete :
    ∀ point, Covers tipBox point → cuts.select point ≠ primary →
      ∃ boundary ∈ rowZeroGeometry.cases,
        cuts.select point = boundary.address ∧
        Covers (BryantVerification.MPFIKernel.MPFIFixedCentered.withDomainBox
          tipBox boundary.domain) point :=
  rowZeroGeometry.complete

end BryantVerification.MPFIKernel.ConcreteSelectorSample
