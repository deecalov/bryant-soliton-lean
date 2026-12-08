import BryantVerification.MPFIEvaluatorSemantics
import Mathlib.Analysis.Calculus.Deriv.MeanValue

/-!
# Honest centered Taylor replay interface for MPFI rows

The original `RowProgramCertificate` replays ordinary natural interval
evaluation of the complete expression tree.  The C++ certificate instead
uses a centered second-order enclosure: midpoint value and first derivatives,
plus a Hessian box on the complete input rectangle.  This module formalizes
that algebraic enclosure and makes the remaining concrete Taylor identity,
interval replay, and spline-boundary obligations explicit.
-/

namespace BryantVerification.MPFIKernel.MPFIEvaluator

open ExactSplineProgram.ObservableExprs

/-- The derivative, delta, and dependency-aware quadratic intervals of one
two-variable centered Taylor enclosure. -/
structure CenteredTaylorData where
  value : RatInterval
  nDerivative : RatInterval
  coordinateDerivative : RatInterval
  nnDerivative : RatInterval
  nCoordinateDerivative : RatInterval
  coordinateCoordinateDerivative : RatInterval
  nDelta : RatInterval
  coordinateDelta : RatInterval
  /-- Dependency-aware enclosures of the three quadratic monomials.  These
  are separate from `nDelta`/`coordinateDelta`: the MPFI evaluator uses
  `sqr`, whose lower endpoint is zero when a delta interval straddles zero,
  rather than the wider natural product of an interval with itself. -/
  nDeltaSquared : RatInterval
  coordinateDeltaSquared : RatInterval
  nCoordinateDelta : RatInterval

/-- Exact interval counterpart of the C++ expression
`v + v_n dn + v_x dx + 1/2 v_nn dn^2 + v_nx dn dx + 1/2 v_xx dx^2`. -/
def centeredTaylorRange (data : CenteredTaylorData) : RatInterval :=
  let half : RatInterval := ⟨1 / 2, 1 / 2⟩
  ExactInterval.add data.value <|
    ExactInterval.add
      (ExactInterval.mul data.nDerivative data.nDelta) <|
    ExactInterval.add
      (ExactInterval.mul data.coordinateDerivative data.coordinateDelta) <|
    ExactInterval.add
      (ExactInterval.mul half
        (ExactInterval.mul data.nnDerivative data.nDeltaSquared)) <|
    ExactInterval.add
      (ExactInterval.mul data.nCoordinateDerivative data.nCoordinateDelta)
      (ExactInterval.mul half
        (ExactInterval.mul data.coordinateCoordinateDerivative
          data.coordinateDeltaSquared))

/-- Soundness of the centered quadratic interval expression. -/
theorem centeredTaylorRange_contains (data : CenteredTaylorData)
    {value nDerivative coordinateDerivative nnDerivative
      nCoordinateDerivative coordinateCoordinateDerivative nDelta
      coordinateDelta : ℝ}
    (hvalue : data.value.Contains value)
    (hn : data.nDerivative.Contains nDerivative)
    (hx : data.coordinateDerivative.Contains coordinateDerivative)
    (hnn : data.nnDerivative.Contains nnDerivative)
    (hnx : data.nCoordinateDerivative.Contains nCoordinateDerivative)
    (hxx : data.coordinateCoordinateDerivative.Contains
      coordinateCoordinateDerivative)
    (hdn : data.nDelta.Contains nDelta)
    (hdx : data.coordinateDelta.Contains coordinateDelta)
    (hdn2 : data.nDeltaSquared.Contains (nDelta * nDelta))
    (hdx2 : data.coordinateDeltaSquared.Contains
      (coordinateDelta * coordinateDelta))
    (hdnx : data.nCoordinateDelta.Contains (nDelta * coordinateDelta)) :
    (centeredTaylorRange data).Contains
      (value + nDerivative * nDelta + coordinateDerivative * coordinateDelta +
        (1 / 2 : ℝ) * nnDerivative * (nDelta * nDelta) +
        nCoordinateDerivative * (nDelta * coordinateDelta) +
        (1 / 2 : ℝ) * coordinateCoordinateDerivative *
          (coordinateDelta * coordinateDelta)) := by
  have hhalf : (RatInterval.mk (1 / 2) (1 / 2)).Contains (1 / 2 : ℝ) := by
    norm_num [RatInterval.Contains]
  have hcontains := ExactInterval.add_contains hvalue <|
    ExactInterval.add_contains (ExactInterval.mul_contains hn hdn) <|
    ExactInterval.add_contains (ExactInterval.mul_contains hx hdx) <|
    ExactInterval.add_contains
      (ExactInterval.mul_contains hhalf
        (ExactInterval.mul_contains hnn hdn2)) <|
    ExactInterval.add_contains
      (ExactInterval.mul_contains hnx hdnx)
      (ExactInterval.mul_contains hhalf
        (ExactInterval.mul_contains hxx hdx2))
  unfold centeredTaylorRange
  convert hcontains using 1
  ring

/-- One-dimensional second-order Taylor theorem along the segment joining
the stored center to a point of the row box.  This is the analytic core used
by the two-variable centered replay: a caller supplies the first and second
directional derivatives of its observable, and the theorem produces the
single intermediate segment point needed by the Lagrange remainder. -/
theorem exists_secondOrderTaylor_on_segment
    (function first second : ℝ → ℝ)
    (functionContinuous : ContinuousOn function (Set.Icc 0 1))
    (firstContinuous : ContinuousOn first (Set.Icc 0 1))
    (hasFirst : ∀ t ∈ Set.Ioo 0 1,
      HasDerivAt function (first t) t)
    (hasSecond : ∀ t ∈ Set.Ioo 0 1,
      HasDerivAt first (second t) t) :
    ∃ t ∈ Set.Ioo (0 : ℝ) 1,
      function 1 = function 0 + first 0 + (1 / 2 : ℝ) * second t := by
  let remainder : ℝ → ℝ := fun t =>
    function t - function 0 - t * first 0
  let remainderFirst : ℝ → ℝ := fun t => first t - first 0
  have remainderContinuous : ContinuousOn remainder (Set.Icc 0 1) :=
    (functionContinuous.sub continuousOn_const).sub
      (continuousOn_id.mul continuousOn_const)
  have remainderHasDeriv : ∀ t ∈ Set.Ioo (0 : ℝ) 1,
      HasDerivAt remainder (remainderFirst t) t := by
    intro t ht
    have hlinear : HasDerivAt (fun s : ℝ => s * first 0) (first 0) t := by
      simpa only [id_eq, one_mul] using
        (hasDerivAt_id t).mul_const (first 0)
    exact ((hasFirst t ht).sub_const _).sub hlinear
  have squareContinuous : ContinuousOn (fun t : ℝ => t ^ 2) (Set.Icc 0 1) :=
    continuousOn_id.pow 2
  have squareHasDeriv : ∀ t ∈ Set.Ioo (0 : ℝ) 1,
      HasDerivAt (fun s : ℝ => s ^ 2) (2 * t) t := by
    intro t _ht
    simpa using
      (hasDerivAt_pow 2 t : HasDerivAt (fun s : ℝ => s ^ 2) _ t)
  rcases exists_ratio_hasDerivAt_eq_ratio_slope
      remainder remainderFirst (by norm_num : (0 : ℝ) < 1)
      remainderContinuous remainderHasDeriv
      (fun t : ℝ => t ^ 2) (fun t : ℝ => 2 * t)
      squareContinuous squareHasDeriv with
    ⟨u, hu, hfirstMVT⟩
  have intervalSubset : Set.Icc (0 : ℝ) u ⊆ Set.Icc 0 1 := by
    intro x hx
    exact ⟨hx.1, hx.2.trans hu.2.le⟩
  have remainderFirstContinuous :
      ContinuousOn remainderFirst (Set.Icc (0 : ℝ) u) :=
    (firstContinuous.mono intervalSubset).sub continuousOn_const
  have remainderFirstHasDeriv : ∀ x ∈ Set.Ioo (0 : ℝ) u,
      HasDerivAt remainderFirst (second x) x := by
    intro x hx
    exact (hasSecond x ⟨hx.1, hx.2.trans hu.2⟩).sub_const _
  rcases exists_hasDerivAt_eq_slope remainderFirst second hu.1
      remainderFirstContinuous remainderFirstHasDeriv with
    ⟨c, hc, hsecondMVT⟩
  have hu0 : u ≠ 0 := ne_of_gt hu.1
  have hfirstMVT' :
      remainderFirst u = (remainder 1 - remainder 0) * (2 * u) := by
    simpa using hfirstMVT
  have hsecondMul : second c * u = remainderFirst u := by
    rw [hsecondMVT]
    simp [remainderFirst, hu0]
  have hcanceled : second c = 2 * (remainder 1 - remainder 0) := by
    apply mul_left_cancel₀ hu0
    calc
      u * second c = second c * u := by ring
      _ = remainderFirst u := hsecondMul
      _ = (remainder 1 - remainder 0) * (2 * u) := hfirstMVT'
      _ = u * (2 * (remainder 1 - remainder 0)) := by ring
  refine ⟨c, ⟨hc.1, hc.2.trans hu.2⟩, ?_⟩
  dsimp [remainder] at hcanceled
  linarith

/-- Derivative-level witness for one point of a centered row.  Unlike the
raw `expansion` equality below, these fields are exactly what an AD2
soundness proof naturally provides: the observable and its first
directional derivative on the center-to-point segment, the three Hessian
entries there, and their interval enclosures. -/
structure CenteredDirectionalTaylorWitness
    (function : FrozenAtlasPoint → ℝ)
    (centerN centerCoordinate : ℝ) (data : CenteredTaylorData)
    (point : FrozenAtlasPoint) where
  path : ℝ → ℝ
  pathFirst : ℝ → ℝ
  pathSecond : ℝ → ℝ
  centerValue : ℝ
  centerNDerivative : ℝ
  centerCoordinateDerivative : ℝ
  nnDerivative : ℝ → ℝ
  nCoordinateDerivative : ℝ → ℝ
  coordinateCoordinateDerivative : ℝ → ℝ
  pathContinuous : ContinuousOn path (Set.Icc 0 1)
  pathFirstContinuous : ContinuousOn pathFirst (Set.Icc 0 1)
  hasPathFirst : ∀ t ∈ Set.Ioo 0 1,
    HasDerivAt path (pathFirst t) t
  hasPathSecond : ∀ t ∈ Set.Ioo 0 1,
    HasDerivAt pathFirst (pathSecond t) t
  path_zero : path 0 = centerValue
  path_one : path 1 = function point
  pathFirst_zero : pathFirst 0 =
    centerNDerivative * (point.n - centerN) +
      centerCoordinateDerivative * (point.coordinate - centerCoordinate)
  pathSecond_eq : ∀ t ∈ Set.Ioo 0 1,
    pathSecond t =
      nnDerivative t * ((point.n - centerN) * (point.n - centerN)) +
      2 * nCoordinateDerivative t *
        ((point.n - centerN) * (point.coordinate - centerCoordinate)) +
      coordinateCoordinateDerivative t *
        ((point.coordinate - centerCoordinate) *
          (point.coordinate - centerCoordinate))
  value_mem : data.value.Contains centerValue
  nDerivative_mem : data.nDerivative.Contains centerNDerivative
  coordinateDerivative_mem :
    data.coordinateDerivative.Contains centerCoordinateDerivative
  nnDerivative_mem : ∀ t ∈ Set.Ioo 0 1,
    data.nnDerivative.Contains (nnDerivative t)
  nCoordinateDerivative_mem : ∀ t ∈ Set.Ioo 0 1,
    data.nCoordinateDerivative.Contains (nCoordinateDerivative t)
  coordinateCoordinateDerivative_mem : ∀ t ∈ Set.Ioo 0 1,
    data.coordinateCoordinateDerivative.Contains
      (coordinateCoordinateDerivative t)
  nDelta_mem : data.nDelta.Contains (point.n - centerN)
  coordinateDelta_mem :
    data.coordinateDelta.Contains (point.coordinate - centerCoordinate)
  nDeltaSquared_mem : data.nDeltaSquared.Contains
    ((point.n - centerN) * (point.n - centerN))
  coordinateDeltaSquared_mem : data.coordinateDeltaSquared.Contains
    ((point.coordinate - centerCoordinate) *
      (point.coordinate - centerCoordinate))
  nCoordinateDelta_mem : data.nCoordinateDelta.Contains
    ((point.n - centerN) * (point.coordinate - centerCoordinate))

/-- A directional derivative witness produces exactly the existential tuple
required by `CenteredTaylorScalarCertificate.expansion`. -/
theorem CenteredDirectionalTaylorWitness.expansion
    {function : FrozenAtlasPoint → ℝ}
    {centerN centerCoordinate : ℝ} {data : CenteredTaylorData}
    {point : FrozenAtlasPoint}
    (witness : CenteredDirectionalTaylorWitness function centerN
      centerCoordinate data point) :
    ∃ value nDerivative coordinateDerivative nnDerivative
      nCoordinateDerivative coordinateCoordinateDerivative : ℝ,
      data.value.Contains value ∧
      data.nDerivative.Contains nDerivative ∧
      data.coordinateDerivative.Contains coordinateDerivative ∧
      data.nnDerivative.Contains nnDerivative ∧
      data.nCoordinateDerivative.Contains nCoordinateDerivative ∧
      data.coordinateCoordinateDerivative.Contains
        coordinateCoordinateDerivative ∧
      data.nDelta.Contains (point.n - centerN) ∧
      data.coordinateDelta.Contains (point.coordinate - centerCoordinate) ∧
      data.nDeltaSquared.Contains
        ((point.n - centerN) * (point.n - centerN)) ∧
      data.coordinateDeltaSquared.Contains
        ((point.coordinate - centerCoordinate) *
          (point.coordinate - centerCoordinate)) ∧
      data.nCoordinateDelta.Contains
        ((point.n - centerN) * (point.coordinate - centerCoordinate)) ∧
      function point =
        value + nDerivative * (point.n - centerN) +
          coordinateDerivative * (point.coordinate - centerCoordinate) +
          (1 / 2 : ℝ) * nnDerivative *
            ((point.n - centerN) * (point.n - centerN)) +
          nCoordinateDerivative *
            ((point.n - centerN) * (point.coordinate - centerCoordinate)) +
          (1 / 2 : ℝ) * coordinateCoordinateDerivative *
            ((point.coordinate - centerCoordinate) *
              (point.coordinate - centerCoordinate)) := by
  rcases exists_secondOrderTaylor_on_segment witness.path witness.pathFirst
      witness.pathSecond witness.pathContinuous witness.pathFirstContinuous
      witness.hasPathFirst witness.hasPathSecond with ⟨t, ht, htaylor⟩
  refine ⟨witness.centerValue, witness.centerNDerivative,
    witness.centerCoordinateDerivative, witness.nnDerivative t,
    witness.nCoordinateDerivative t,
    witness.coordinateCoordinateDerivative t,
    witness.value_mem, witness.nDerivative_mem,
    witness.coordinateDerivative_mem, witness.nnDerivative_mem t ht,
    witness.nCoordinateDerivative_mem t ht,
    witness.coordinateCoordinateDerivative_mem t ht,
    witness.nDelta_mem, witness.coordinateDelta_mem,
    witness.nDeltaSquared_mem, witness.coordinateDeltaSquared_mem,
    witness.nCoordinateDelta_mem, ?_⟩
  rw [← witness.path_one, htaylor, witness.path_zero,
    witness.pathFirst_zero, witness.pathSecond_eq t ht]
  ring

/-- A proof-producing centered Taylor replay for one scalar observable.

`expansion` is the exact semantic bridge still to be instantiated from the
AD2 evaluator (or from a mathematical Taylor theorem).  `fits` is the finite
interval comparison against the printed CSV row. -/
structure CenteredTaylorScalarCertificate (box : MPFIBox)
    (function : FrozenAtlasPoint → ℝ) (output : RatInterval) where
  centerN : ℝ
  centerCoordinate : ℝ
  data : CenteredTaylorData
  expansion : ∀ point, Covers box point →
    ∃ value nDerivative coordinateDerivative nnDerivative
      nCoordinateDerivative coordinateCoordinateDerivative : ℝ,
      data.value.Contains value ∧
      data.nDerivative.Contains nDerivative ∧
      data.coordinateDerivative.Contains coordinateDerivative ∧
      data.nnDerivative.Contains nnDerivative ∧
      data.nCoordinateDerivative.Contains nCoordinateDerivative ∧
      data.coordinateCoordinateDerivative.Contains
        coordinateCoordinateDerivative ∧
      data.nDelta.Contains (point.n - centerN) ∧
      data.coordinateDelta.Contains (point.coordinate - centerCoordinate) ∧
      data.nDeltaSquared.Contains
        ((point.n - centerN) * (point.n - centerN)) ∧
      data.coordinateDeltaSquared.Contains
        ((point.coordinate - centerCoordinate) *
          (point.coordinate - centerCoordinate)) ∧
      data.nCoordinateDelta.Contains
        ((point.n - centerN) * (point.coordinate - centerCoordinate)) ∧
      function point =
        value + nDerivative * (point.n - centerN) +
          coordinateDerivative * (point.coordinate - centerCoordinate) +
          (1 / 2 : ℝ) * nnDerivative *
            ((point.n - centerN) * (point.n - centerN)) +
          nCoordinateDerivative *
            ((point.n - centerN) * (point.coordinate - centerCoordinate)) +
          (1 / 2 : ℝ) * coordinateCoordinateDerivative *
            ((point.coordinate - centerCoordinate) *
              (point.coordinate - centerCoordinate))
  fits : IntervalSubset (centeredTaylorRange data) output

/-- Constructor connecting the derivative-level MVT API directly to the
scalar certificate consumed by `CenteredRowProgramCertificate`. -/
def CenteredTaylorScalarCertificate.ofDirectional
    {box : MPFIBox} {function : FrozenAtlasPoint → ℝ}
    {output : RatInterval} (centerN centerCoordinate : ℝ)
    (data : CenteredTaylorData)
    (witness : ∀ point, Covers box point →
      CenteredDirectionalTaylorWitness function centerN centerCoordinate
        data point)
    (fits : IntervalSubset (centeredTaylorRange data) output) :
    CenteredTaylorScalarCertificate box function output where
  centerN := centerN
  centerCoordinate := centerCoordinate
  data := data
  expansion := fun point hcover => (witness point hcover).expansion
  fits := fits

theorem CenteredTaylorScalarCertificate.encloses
    {box : MPFIBox} {function : FrozenAtlasPoint → ℝ}
    {output : RatInterval}
    (certificate : CenteredTaylorScalarCertificate box function output)
    (point : FrozenAtlasPoint) (hcover : Covers box point) :
    output.Contains (function point) := by
  rcases certificate.expansion point hcover with
    ⟨value, nDerivative, coordinateDerivative, nnDerivative,
      nCoordinateDerivative, coordinateCoordinateDerivative,
      hvalue, hn, hx, hnn, hnx, hxx, hdn, hdx, hdn2, hdx2, hdnx,
      hexpansion⟩
  apply contains_mono certificate.fits
  rw [hexpansion]
  exact centeredTaylorRange_contains certificate.data hvalue hn hx hnn hnx hxx
    hdn hdx hdn2 hdx2 hdnx

/-- Six scalar centered replays for one exact frozen-atlas row. -/
structure CenteredRowProgramCertificate (atlas : FrozenAtlas)
    (box : MPFIBox) where
  residual : CenteredTaylorScalarCertificate box atlas.observables.residual
    box.residualRange
  invariantError : CenteredTaylorScalarCertificate box
    atlas.observables.invariantError box.invariantErrorRange
  h : CenteredTaylorScalarCertificate box atlas.observables.h box.hRange
  hXi : CenteredTaylorScalarCertificate box atlas.observables.hXi box.hXiRange
  kRad : CenteredTaylorScalarCertificate box atlas.observables.kRad box.kRadRange
  kOrb : CenteredTaylorScalarCertificate box atlas.observables.kOrb box.kOrbRange

theorem CenteredRowProgramCertificate.encloses
    {atlas : FrozenAtlas} {box : MPFIBox}
    (certificate : CenteredRowProgramCertificate atlas box)
    (point : FrozenAtlasPoint) (hcover : Covers box point) :
    box.Encloses atlas point :=
  ⟨certificate.residual.encloses point hcover,
   certificate.invariantError.encloses point hcover,
   certificate.h.encloses point hcover,
   certificate.hXi.encloses point hcover,
   certificate.kRad.encloses point hcover,
   certificate.kOrb.encloses point hcover⟩

/-- Centered row certificates directly imply `RowsSound`.  A concrete
certificate must describe the actually selected atlas on the entire closed
box, so knot-side semantics cannot be hidden here. -/
theorem rowsSound_of_centered_program_certificates
    {rows : Set MPFIBox} (atlas : FrozenAtlas)
    (certificate : ∀ box ∈ rows, CenteredRowProgramCertificate atlas box) :
    RowsSound rows atlas := by
  intro box hbox point hcover
  exact (certificate box hbox).encloses point hcover

/-- Explicit knot-side obligation for a centered replay attached to a single
cell program. -/
def CenteredBoundaryCompatible (payload : ExactSplinePayload)
    (select : FrozenAtlasPoint → CellAddress) (box : MPFIBox)
    (address : CellAddress) : Prop :=
  ∀ point, Covers box point → select point ≠ address →
    box.Encloses (exactFrozenAtlas payload select) point

/-- No boundary arithmetic is needed when the closed row box is wholly owned
by its selected half-open cell.  ULP halos that cross a knot do not satisfy
this premise and therefore remain visible. -/
theorem centeredBoundaryCompatible_of_owned
    {payload : ExactSplinePayload}
    {select : FrozenAtlasPoint → CellAddress} {box : MPFIBox}
    {address : CellAddress}
    (owned : ∀ point, Covers box point → select point = address) :
    CenteredBoundaryCompatible payload select box address := by
  intro point hcover hnotOwned
  exact (hnotOwned (owned point hcover)).elim

/-- Centered replay of the owned cell, together with the separately visible
right-cell/ULP-halo obligation. -/
structure CenteredCellRowProgramCertificate (payload : ExactSplinePayload)
    (select : FrozenAtlasPoint → CellAddress) (box : MPFIBox) where
  address : CellAddress
  replay : CenteredRowProgramCertificate
    ⟨(ExactSplineProgram.outputs payload address).observables⟩ box
  boundary : CenteredBoundaryCompatible payload select box address

theorem CenteredCellRowProgramCertificate.encloses
    {payload : ExactSplinePayload} {select : FrozenAtlasPoint → CellAddress}
    {box : MPFIBox}
    (certificate : CenteredCellRowProgramCertificate payload select box)
    (point : FrozenAtlasPoint) (hcover : Covers box point) :
    box.Encloses (exactFrozenAtlas payload select) point := by
  by_cases howned : select point = certificate.address
  · have hencloses := certificate.replay.encloses point hcover
    simpa [MPFIBox.Encloses, exactFrozenAtlas,
      ExactSplineProgram.ObservableExprs.observables, howned] using hencloses
  · exact certificate.boundary point hcover howned

theorem rowsSound_of_centered_cell_program_certificates
    {rows : Set MPFIBox} (payload : ExactSplinePayload)
    (select : FrozenAtlasPoint → CellAddress)
    (certificate : ∀ box ∈ rows,
      CenteredCellRowProgramCertificate payload select box) :
    RowsSound rows (exactFrozenAtlas payload select) := by
  intro box hbox point hcover
  exact (certificate box hbox).encloses point hcover

/-- If the deterministic direct evaluator produces an interval tuple that
does not fit the row, no `RowProgramCertificate` can exist for that row.
This turns a concrete direct-evaluator counterexample into a kernel theorem. -/
theorem no_rowProgramCertificate_at_address_of_evaluated_not_fits
    {payload : ExactSplinePayload} {box : MPFIBox}
    (address : CellAddress)
    (intervals : ExactSplineProgram.ObservableExprs.Intervals)
    (evaluated :
      (ExactSplineProgram.outputs payload address).intervalEval box.domain =
        some intervals)
    (notFits : ¬ intervals.Fits box) :
    ¬ ∃ certificate : RowProgramCertificate payload box,
      certificate.address = address := by
  rintro ⟨certificate, haddress⟩
  have hcertificate := certificate.evaluated
  rw [haddress] at hcertificate
  have hintervals : certificate.intervals = intervals :=
    Option.some.inj (hcertificate.symm.trans evaluated)
  apply notFits
  simpa [hintervals] using certificate.fits

/-- Project the `h` computation from a successful six-output direct replay. -/
theorem h_intervalEval_of_observables_intervalEval
    {program : ExactSplineProgram.ObservableExprs} {domain : MPFIChart}
    {intervals : ExactSplineProgram.ObservableExprs.Intervals}
    (evaluated : program.intervalEval domain = some intervals) :
    program.h.intervalEval domain.nRange domain.coordinateRange =
      some intervals.h := by
  unfold ExactSplineProgram.ObservableExprs.intervalEval at evaluated
  cases hresidual : program.residual.intervalEval
      domain.nRange domain.coordinateRange with
  | none => simp [hresidual] at evaluated
  | some residual =>
    cases hinvariant : program.invariantError.intervalEval
        domain.nRange domain.coordinateRange with
    | none => simp [hresidual, hinvariant] at evaluated
    | some invariant =>
      cases hh : program.h.intervalEval
          domain.nRange domain.coordinateRange with
      | none => simp [hresidual, hinvariant, hh] at evaluated
      | some h =>
        cases hhXi : program.hXi.intervalEval
            domain.nRange domain.coordinateRange with
        | none => simp [hresidual, hinvariant, hh, hhXi] at evaluated
        | some hXi =>
          cases hkRad : program.kRad.intervalEval
              domain.nRange domain.coordinateRange with
          | none =>
              simp [hresidual, hinvariant, hh, hhXi, hkRad] at evaluated
          | some kRad =>
            cases hkOrb : program.kOrb.intervalEval
                domain.nRange domain.coordinateRange with
            | none =>
                simp [hresidual, hinvariant, hh, hhXi, hkRad, hkOrb] at evaluated
            | some kOrb =>
              simp [hresidual, hinvariant, hh, hhXi, hkRad, hkOrb] at evaluated
              subst intervals
              rfl

/-- A single concrete `h` interval that misses the printed `h` range already
rules out a direct natural-interval certificate at that cell address.  This
is the lightweight counterexample interface used by the row-zero audit. -/
theorem no_rowProgramCertificate_at_address_of_h_counterexample
    {payload : ExactSplinePayload} {box : MPFIBox}
    (address : CellAddress) (hInterval : RatInterval)
    (evaluated :
      (ExactSplineProgram.outputs payload address).h.intervalEval
        box.domain.nRange box.domain.coordinateRange = some hInterval)
    (notSubset : ¬ IntervalSubset hInterval box.hRange) :
    ¬ ∃ certificate : RowProgramCertificate payload box,
      certificate.address = address := by
  rintro ⟨certificate, haddress⟩
  have hfull := certificate.evaluated
  rw [haddress] at hfull
  have hcertificate := h_intervalEval_of_observables_intervalEval hfull
  have hintervals : certificate.intervals.h = hInterval :=
    Option.some.inj (hcertificate.symm.trans evaluated)
  apply notSubset
  simpa [hintervals] using certificate.fits.2.2.1

end BryantVerification.MPFIKernel.MPFIEvaluator
