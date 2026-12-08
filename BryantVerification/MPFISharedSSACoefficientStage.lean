import BryantVerification.MPFISharedSSAReplayCore

/-!
# Reusable coefficient boundary for mass fixed replay

`loadCoefficients?` depends on the spline cell and the `n` AD2 box, but not on
the coordinate box.  Many MPFI rows share that pair.  These definitions and
lemmas expose an opaque boundary immediately after coefficient evaluation, so
a generated coefficient witness can be imported by every coordinate row with
the same `(cell, n-box)` key.

No arithmetic fact is assumed here: generated coefficient, jet, and state
equalities must still be proved by kernel reduction.
-/

namespace BryantVerification.MPFIKernel.MPFISharedSSACoefficientStage

open MPFIFixedCentered

/-- Coordinate-Horner continuation after the n-dependent cubic coefficient
stage has already been checked. -/
def splineJetFromCoefficients? (cell : SplineCellBits)
    (coefficients : QuinticCoefficients) (coordinate : AD2) :
    Option QuinticJet := do
  let knot ← AD2.constBits? cell.coordinateKnotBits
  quintic? coefficients (AD2.sub coordinate knot)

theorem splineJet_eq_from_coefficients
    {atlas : LocalAtlasBits} {cell : SplineCellBits} {n coordinate : AD2}
    {coefficients : QuinticCoefficients}
    (hcoefficients : loadCoefficients? atlas cell n = some coefficients) :
    splineJet? atlas cell n coordinate =
      splineJetFromCoefficients? cell coefficients coordinate := by
  unfold splineJet? splineJetFromCoefficients?
  simp [hcoefficients]

/-- Tip state continuation after the complete quintic jet is opaque. -/
def tipStateFromJet? (n coordinate : AD2) (jet : QuinticJet) :
    Option State := do
  let sigma ← sigma? n
  let coordinate2 := AD2.sqr coordinate
  let h := AD2.add
    (AD2.add (← AD2.constDyadic? 1) (AD2.mul sigma coordinate))
    (AD2.mul coordinate2 jet.value)
  let hp := AD2.add sigma (AD2.add
    (← AD2.mulDyadic? (AD2.mul coordinate jet.value) 2)
    (AD2.mul coordinate2 jet.first))
  let hpp := AD2.add (← AD2.mulDyadic? jet.value 2) (AD2.add
    (← AD2.mulDyadic? (AD2.mul coordinate jet.first) 4)
    (AD2.mul coordinate2 jet.second))
  pure ⟨h, hp, hpp, jet.value, sigma, AD2.zero⟩

theorem tipState_eq_from_jet
    {atlas : LocalAtlasBits} {cell : SplineCellBits} {n coordinate : AD2}
    {jet : QuinticJet}
    (hcell : atlas.tip = some cell)
    (hjet : splineJet? atlas cell n coordinate = some jet) :
    tipState? atlas n coordinate = tipStateFromJet? n coordinate jet := by
  unfold tipState? tipStateFromJet?
  simp [hcell, hjet]

/-- Coordinate-specific tip continuation that consumes one shared coefficient
witness without materializing the intermediate jet in the generated module. -/
def tipStateFromCoefficients? (cell : SplineCellBits)
    (coefficients : QuinticCoefficients) (n coordinate : AD2) :
    Option State := do
  let jet ← splineJetFromCoefficients? cell coefficients coordinate
  tipStateFromJet? n coordinate jet

theorem tipState_eq_from_coefficients
    {atlas : LocalAtlasBits} {cell : SplineCellBits} {n coordinate : AD2}
    {coefficients : QuinticCoefficients}
    (hcell : atlas.tip = some cell)
    (hcoefficients : loadCoefficients? atlas cell n = some coefficients) :
    tipState? atlas n coordinate =
      tipStateFromCoefficients? cell coefficients n coordinate := by
  unfold tipState? tipStateFromCoefficients? tipStateFromJet?
  simp [hcell, splineJet?, splineJetFromCoefficients?, hcoefficients]

/-- Tail state continuation after the complete quintic jet is opaque. -/
def tailStateFromJet? (n coordinate : AD2) (jet : QuinticJet) :
    Option State := do
  let b1 ← b1? n
  let coordinate2 := AD2.sqr coordinate
  let capH := AD2.add
    (AD2.add (← AD2.constDyadic? 1) (AD2.mul b1 coordinate))
    (AD2.mul coordinate2 jet.value)
  let hz := AD2.add b1 (AD2.add
    (← AD2.mulDyadic? (AD2.mul coordinate jet.value) 2)
    (AD2.mul coordinate2 jet.first))
  let hzz := AD2.add (← AD2.mulDyadic? jet.value 2) (AD2.add
    (← AD2.mulDyadic? (AD2.mul coordinate jet.first) 4)
    (AD2.mul coordinate2 jet.second))
  let h := AD2.mul coordinate capH
  let hp := AD2.neg
    (AD2.mul coordinate2 (AD2.add capH (AD2.mul coordinate hz)))
  let coordinate3 := AD2.mul coordinate2 coordinate
  let coordinate4 := AD2.sqr coordinate2
  let coordinate5 := AD2.mul coordinate4 coordinate
  let hpp := AD2.add
    (← AD2.mulDyadic? (AD2.mul coordinate3 capH) 2)
    (AD2.add (← AD2.mulDyadic? (AD2.mul coordinate4 hz) 4)
      (AD2.mul coordinate5 hzz))
  pure ⟨h, hp, hpp, capH, hz, hzz⟩

theorem tailState_eq_from_jet
    {atlas : LocalAtlasBits} {cell : SplineCellBits} {n coordinate : AD2}
    {jet : QuinticJet}
    (hcell : atlas.tail = some cell)
    (hjet : splineJet? atlas cell n coordinate = some jet) :
    tailState? atlas n coordinate = tailStateFromJet? n coordinate jet := by
  unfold tailState? tailStateFromJet?
  simp [hcell, hjet]

/-- Coordinate-specific tail continuation using a shared n-dependent
coefficient tuple. -/
def tailStateFromCoefficients? (cell : SplineCellBits)
    (coefficients : QuinticCoefficients) (n coordinate : AD2) :
    Option State := do
  let jet ← splineJetFromCoefficients? cell coefficients coordinate
  tailStateFromJet? n coordinate jet

theorem tailState_eq_from_coefficients
    {atlas : LocalAtlasBits} {cell : SplineCellBits} {n coordinate : AD2}
    {coefficients : QuinticCoefficients}
    (hcell : atlas.tail = some cell)
    (hcoefficients : loadCoefficients? atlas cell n = some coefficients) :
    tailState? atlas n coordinate =
      tailStateFromCoefficients? cell coefficients n coordinate := by
  unfold tailState? tailStateFromCoefficients? tailStateFromJet?
  simp [hcell, splineJet?, splineJetFromCoefficients?, hcoefficients]

end BryantVerification.MPFIKernel.MPFISharedSSACoefficientStage
