import BryantVerification.MPFIFixedCenteredCore

/-!
# Shared-SSA composition for fixed centered replay

This module isolates the cheap composition theorem needed by generated
centered-replay traces.  A trace checks the expensive spline/state/output
stages in separate declarations and then supplies their opaque equalities to
`replayOn_eq_of_stages`.  The final theorem never unfolds those stages again.

This is only the executable fixed-arithmetic layer.  It does not identify the
binary64 words with an external CSV/atlas file and does not construct the
analytic `CenteredRowProgramCertificate` required by `RowsSound`.
-/

namespace BryantVerification.MPFIKernel.MPFISharedSSAReplay

open MPFIFixedCentered

/-- The part of the tip output evaluator that follows an already checked
`tipState?` stage. -/
def tipOutputContinuation? (n coordinate : AD2) (state : State) : Option Outputs := do
  let sigma ← sigma? n
  let u := AD2.sub (AD2.neg sigma) (AD2.mul coordinate state.auxiliary)
  commonTipLikeOutputs? n coordinate state.h state.hp state.hpp u

theorem outputs_tip_of_state {atlas : LocalAtlasBits} {n coordinate : AD2}
    {state : State} (hstate : tipState? atlas n coordinate = some state) :
    outputs? 0 atlas n coordinate = tipOutputContinuation? n coordinate state := by
  simp [outputs?, tipOutputContinuation?, hstate]

/-- Six centered Taylor combinations after both AD2 output tuples and all
five displacement intervals have already been checked. -/
def combineOutputs (full midpoint : Outputs)
    (dn dc dn2 dc2 dnc : Interval) : CenteredOutputs :=
  ⟨centeredRange full.residual midpoint.residual dn dc dn2 dc2 dnc,
    centeredRange full.invariantError midpoint.invariantError dn dc dn2 dc2 dnc,
    centeredRange full.h midpoint.h dn dc dn2 dc2 dnc,
    centeredRange full.hp midpoint.hp dn dc dn2 dc2 dnc,
    centeredRange full.kRad midpoint.kRad dn dc dn2 dc2 dnc,
    centeredRange full.kOrb midpoint.kOrb dn dc dn2 dc2 dnc⟩

/-- Compose independently checked SSA stages into the exact result of
`replayOn?`.  Generated proofs can keep every hypothesis opaque, preserving
sharing across the final composition. -/
theorem replayOn_eq_of_stages
    (input : ReplayInput) (domain : EvaluationDomainBits)
    (fullN fullCoordinate midpointN midpointCoordinate : AD2)
    (full midpoint : Outputs)
    (nDomain coordinateDomain nMidpoint coordinateMidpoint : Interval)
    (dn dc dn2 dc2 dnc : Interval)
    (result : CenteredOutputs)
    (hfullN : AD2.variableBits? domain.nLowerBits domain.nUpperBits 0 =
      some fullN)
    (hfullCoordinate : AD2.variableBits? domain.coordinateLowerBits
      domain.coordinateUpperBits 1 = some fullCoordinate)
    (hmidpointN : AD2.variableBits? domain.nMidpointBits
      domain.nMidpointBits 0 = some midpointN)
    (hmidpointCoordinate : AD2.variableBits? domain.coordinateMidpointBits
      domain.coordinateMidpointBits 1 = some midpointCoordinate)
    (hfull : outputs? input.row.chart input.atlas fullN fullCoordinate =
      some full)
    (hmidpoint : outputs? input.row.chart input.atlas midpointN
      midpointCoordinate = some midpoint)
    (hnDomain : intervalOfBits? domain.nLowerBits domain.nUpperBits =
      some nDomain)
    (hcoordinateDomain : intervalOfBits? domain.coordinateLowerBits
      domain.coordinateUpperBits = some coordinateDomain)
    (hnMidpoint : pointOfBits? domain.nMidpointBits = some nMidpoint)
    (hcoordinateMidpoint : pointOfBits? domain.coordinateMidpointBits =
      some coordinateMidpoint)
    (hdn : Interval.sub nDomain nMidpoint = dn)
    (hdc : Interval.sub coordinateDomain coordinateMidpoint = dc)
    (hdn2 : Interval.sqr dn = dn2)
    (hdc2 : Interval.sqr dc = dc2)
    (hdnc : Interval.mul dn dc = dnc)
    (hresult : combineOutputs full midpoint dn dc dn2 dc2 dnc = result) :
    replayOn? input domain = some result := by
  unfold replayOn?
  simp only [hfullN, hfullCoordinate, hmidpointN, hmidpointCoordinate,
    hnDomain, hcoordinateDomain, hnMidpoint, hcoordinateMidpoint,
    Option.bind_eq_bind]
  simp only [Option.bind_some, hdn, hdc, hdn2, hdc2, hdnc]
  rw [hfull, hmidpoint]
  simp only [Option.bind_some]
  simpa [combineOutputs] using congrArg some hresult

theorem replay_eq_of_stages
    (input : ReplayInput)
    (fullN fullCoordinate midpointN midpointCoordinate : AD2)
    (full midpoint : Outputs)
    (nDomain coordinateDomain nMidpoint coordinateMidpoint : Interval)
    (dn dc dn2 dc2 dnc : Interval)
    (result : CenteredOutputs)
    (hfullN : AD2.variableBits? input.row.nLowerBits input.row.nUpperBits 0 =
      some fullN)
    (hfullCoordinate : AD2.variableBits? input.row.coordinateLowerBits
      input.row.coordinateUpperBits 1 = some fullCoordinate)
    (hmidpointN : AD2.variableBits? input.nMidpointBits
      input.nMidpointBits 0 = some midpointN)
    (hmidpointCoordinate : AD2.variableBits? input.coordinateMidpointBits
      input.coordinateMidpointBits 1 = some midpointCoordinate)
    (hfull : outputs? input.row.chart input.atlas fullN fullCoordinate =
      some full)
    (hmidpoint : outputs? input.row.chart input.atlas midpointN
      midpointCoordinate = some midpoint)
    (hnDomain : intervalOfBits? input.row.nLowerBits input.row.nUpperBits =
      some nDomain)
    (hcoordinateDomain : intervalOfBits? input.row.coordinateLowerBits
      input.row.coordinateUpperBits = some coordinateDomain)
    (hnMidpoint : pointOfBits? input.nMidpointBits = some nMidpoint)
    (hcoordinateMidpoint : pointOfBits? input.coordinateMidpointBits =
      some coordinateMidpoint)
    (hdn : Interval.sub nDomain nMidpoint = dn)
    (hdc : Interval.sub coordinateDomain coordinateMidpoint = dc)
    (hdn2 : Interval.sqr dn = dn2)
    (hdc2 : Interval.sqr dc = dc2)
    (hdnc : Interval.mul dn dc = dnc)
    (hresult : combineOutputs full midpoint dn dc dn2 dc2 dnc = result) :
    replay? input = some result := by
  exact replayOn_eq_of_stages input input.defaultDomain
    fullN fullCoordinate midpointN midpointCoordinate full midpoint
    nDomain coordinateDomain nMidpoint coordinateMidpoint dn dc dn2 dc2 dnc
    result hfullN hfullCoordinate hmidpointN hmidpointCoordinate hfull hmidpoint
    hnDomain hcoordinateDomain hnMidpoint hcoordinateMidpoint hdn hdc hdn2
    hdc2 hdnc hresult

theorem replayFitsB_eq_true_of_stages
    (input : ReplayInput) (result : CenteredOutputs)
    (hreplay : replay? input = some result)
    (hfits : result.fitsRowB input.row = true) :
    replayFitsB input = true := by
  simp [replayFitsB, hreplay, hfits]

theorem boundaryReplayFitsB_eq_true_of_stages
    (input : ReplayInput) (domain : EvaluationDomainBits)
    (result : CenteredOutputs)
    (hreplay : replayOn? input domain = some result)
    (hfits : result.fitsRowB input.row = true) :
    boundaryReplayFitsB ⟨input, domain⟩ = true := by
  simp [boundaryReplayFitsB, hreplay, hfits]

end BryantVerification.MPFIKernel.MPFISharedSSAReplay
