import BryantVerification.Generated.MPFIEvaluatorSamples

/-!
# Concrete kernel replay at the Bryant tip endpoint

This is deliberately a point replay, not a full `RowsSound` claim.  At
`(n,x)=(3,0)` the tip formulas are independent of all spline coefficients.
The resulting six exact values are checked against the first printed MPFI
row.  Full-box replay still requires the centered Taylor interface in
`MPFICenteredTaylorReplay`.
-/

namespace BryantVerification.MPFIKernel.MPFIEvaluatorEndpointReplay

open MPFIRowFormat MPFIEvaluator MPFIEvaluatorSamples
open BryantVerification.Generated

def tipEndpointPoint : FrozenAtlasPoint where
  chartId := 0
  n := 3
  coordinate := 0

/-- The tip output formula factored through an arbitrary already-evaluated
quintic jet.  Keeping the jet opaque prevents coefficient normalization from
obscuring the exact cancellation at `x=0`. -/
def tipOutputsFromJet (g gp gpp : ExactExpr) :
    ExactSplineProgram.ObservableExprs :=
  let x := ExactExpr.coordinate
  let x2 := ExactSplineProgram.sqr x
  let h := 1 + ExactSplineProgram.sigma * x + x2 * g
  let hp := ExactSplineProgram.sigma +
    ExactSplineProgram.scale 2 (x * g) + x2 * gp
  let hpp := ExactSplineProgram.scale 2 g +
    ExactSplineProgram.scale 4 (x * gp) + x2 * gpp
  let state : ExactSplineProgram.StateJet :=
    ⟨h, hp, hpp, g, ExactSplineProgram.sigma, 0⟩
  let m := ExactExpr.n - 2
  let m2 := ExactSplineProgram.sqr m
  let raw := ExactSplineProgram.scale 2
      (ExactSplineProgram.sqr x * state.h * state.hXiXi) -
    m * state.h * (state.h - 1) -
    x * state.hXi * (x * state.hXi - m)
  let residual := ExactSplineProgram.sqr (x + 1) * raw / m
  let u := -state.auxiliaryFirst - x * state.auxiliary
  let kRad := -state.hXi / m2
  let kOrb := u / m2
  let scalar := ExactSplineProgram.scale 2 ((ExactExpr.n - 1) * kRad) +
    (ExactExpr.n - 1) * m * kOrb
  let phi := x * ExactSplineProgram.sqr (m * u - state.hXi) /
    (m2 * state.h)
  ⟨residual, scalar + phi - 1, state.h, state.hXi, kRad, kOrb⟩

theorem tipOutputs_eq_fromJet (payload : ExactSplinePayload)
    (nCell xCell : Nat) :
    let jet := ExactSplineProgram.splineJet payload false nCell xCell
      ExactExpr.coordinate
    ExactSplineProgram.tipOutputs payload nCell xCell =
      tipOutputsFromJet jet.value jet.first jet.second := by
  rfl

@[simp] theorem exactExpr_eval_add (n coordinate : ℝ)
    (left right : ExactExpr) :
    ExactExpr.eval n coordinate (left + right) =
      ExactExpr.eval n coordinate left + ExactExpr.eval n coordinate right := rfl

@[simp] theorem exactExpr_eval_neg (n coordinate : ℝ) (term : ExactExpr) :
    ExactExpr.eval n coordinate (-term) =
      -ExactExpr.eval n coordinate term := rfl

@[simp] theorem exactExpr_eval_sub (n coordinate : ℝ)
    (left right : ExactExpr) :
    ExactExpr.eval n coordinate (left - right) =
      ExactExpr.eval n coordinate left - ExactExpr.eval n coordinate right := rfl

@[simp] theorem exactExpr_eval_mul (n coordinate : ℝ)
    (left right : ExactExpr) :
    ExactExpr.eval n coordinate (left * right) =
      ExactExpr.eval n coordinate left * ExactExpr.eval n coordinate right := rfl

@[simp] theorem exactExpr_eval_inv (n coordinate : ℝ) (term : ExactExpr) :
    ExactExpr.eval n coordinate term⁻¹ =
      (ExactExpr.eval n coordinate term)⁻¹ := rfl

@[simp] theorem exactExpr_eval_div (n coordinate : ℝ)
    (left right : ExactExpr) :
    ExactExpr.eval n coordinate (left / right) =
      ExactExpr.eval n coordinate left / ExactExpr.eval n coordinate right := rfl

theorem tipOutputsFromJet_endpoint_values (g gp gpp : ExactExpr) :
    let observables := (tipOutputsFromJet g gp gpp).observables
    observables.residual tipEndpointPoint = 0 ∧
    observables.invariantError tipEndpointPoint = 0 ∧
    observables.h tipEndpointPoint = 1 ∧
    observables.hXi tipEndpointPoint = -(1 / 6 : ℝ) ∧
    observables.kRad tipEndpointPoint = (1 / 6 : ℝ) ∧
    observables.kOrb tipEndpointPoint = (1 / 6 : ℝ) := by
  norm_num [tipOutputsFromJet,
    ExactSplineProgram.ObservableExprs.observables,
    ExactSplineProgram.sigma, ExactSplineProgram.sqr,
    ExactSplineProgram.scale, ExactSplineProgram.C, ExactSplineProgram.N,
    ExactExpr.instSub, ExactExpr.instDiv, ExactExpr.instInv,
    ExactExpr.instAdd, ExactExpr.instMul, ExactExpr.instNeg,
    ExactExpr.instOfNat, ExactExpr.eval, tipEndpointPoint]

theorem tip_program_endpoint_values :
    let observables := tipProgram.observables
    observables.residual tipEndpointPoint = 0 ∧
    observables.invariantError tipEndpointPoint = 0 ∧
    observables.h tipEndpointPoint = 1 ∧
    observables.hXi tipEndpointPoint = -(1 / 6 : ℝ) ∧
    observables.kRad tipEndpointPoint = (1 / 6 : ℝ) ∧
    observables.kOrb tipEndpointPoint = (1 / 6 : ℝ) := by
  simpa [tipProgram, tipAddress, ExactSplineProgram.outputs,
    tipOutputs_eq_fromJet] using
    tipOutputsFromJet_endpoint_values
      (ExactSplineProgram.splineJet samplePayload false 0 0
        ExactExpr.coordinate).value
      (ExactSplineProgram.splineJet samplePayload false 0 0
        ExactExpr.coordinate).first
      (ExactSplineProgram.splineJet samplePayload false 0 0
        ExactExpr.coordinate).second

/-- Literal copy of generated row zero.  The following theorem ties it back
to the generated chunk, so this convenience definition is not a second data
source inside Lean. -/
def endpointRawRow : RawRow :=
  ⟨0, 0, 0, 4613937818241073152, 4613955410427117568,
   0, 4547007122018943789,
   13706037025220015983, 4482664939265286191,
   13752104129614346310, 4528810121361474115,
   4607182267305410789, 4607182419145999370,
   13818599549634216517, 13818544772285184661,
   4595133790191075013, 4595172848384292350,
   4595133830450648757, 4595172848251627318⟩

set_option maxRecDepth 100000 in
theorem endpointRawRow_eq_generated :
    endpointRawRow = MPFIRowChunks.Chunk000.rows.get ⟨0, by decide⟩ := by
  rfl

def endpointBox : MPFIBox := endpointRawRow.toBox

theorem endpoint_box_encloses :
    endpointBox.Encloses ⟨tipProgram.observables⟩ tipEndpointPoint := by
  rcases tip_program_endpoint_values with
    ⟨hresidual, hinvariant, hh, hhXi, hkRad, hkOrb⟩
  simp only [MPFIBox.Encloses]
  rw [hresidual, hinvariant, hh, hhXi, hkRad, hkOrb]
  norm_num [endpointBox, endpointRawRow, RawRow.toBox,
    RatInterval.Contains, binary64Rat, binary64Scaled, ScaledDyadic.toRat]

end BryantVerification.MPFIKernel.MPFIEvaluatorEndpointReplay
