import BryantVerification.MPFIExactExprReplay
import BryantVerification.Generated.MPFIAtlasPayload
import BryantVerification.ConcreteMPFICenteredBoundaryCompatibility

/-! Reduction of the whole frozen atlas enclosure to finite checks of the exact spline programs. -/
namespace BryantVerification.MPFIKernel.ConcreteCenteredBoundaryCompatibility
open MPFIEvaluator MPFIRowFormat MPFIFixedCentered MPFISelector MPFISelectorGeometry
open MPFICenteredBoundaryCompatibility MPFICompactCertificate
open BryantVerification.Generated.MPFIAtlasPayload

/-- One computation on the full primary box and one on each attached boundary rectangle. -/
def ExactRowChecks (row : RawRow) (geom : CanonicalGeometryRowBits)
    (attachment : FixedBoundaryDomainRowBits) : Prop :=
  ExactProgramCertificate (ExactSplineProgram.outputs frozenSplinePayload
    (LocalAddress.toCellAddress row.chart geom.primary)) row row.toBox.domain ∧
  ∀ b ∈ attachment.cases, ExactProgramCertificate (ExactSplineProgram.outputs frozenSplinePayload
    (LocalAddress.toCellAddress row.chart b.address)) row (b.domain.toChart row.chart)

private theorem row_encloses {row : RawRow} (hv : row.Valid) {geom : CanonicalGeometryRowBits}
    {attachment : FixedBoundaryDomainRowBits}
    (hg : geom.validForB Generated.MPFIEvaluatorData.knots row = true)
    (ha : attachment.validForB Generated.MPFIEvaluatorData.knots row geom = true)
    (replays : ExactRowChecks row geom attachment) (point : FrozenAtlasPoint) (hp : Covers row.toBox point) :
    row.toBox.Encloses (exactFrozenAtlas frozenSplinePayload ConcreteSelector.cuts.select) point := by
  by_cases howner : ConcreteSelector.cuts.select point = LocalAddress.toCellAddress row.chart geom.primary
  · have h := replays.1.encloses hp.2.1 hp.2.2
    simpa [MPFIBox.Encloses, exactFrozenAtlas, ExactSplineProgram.ObservableExprs.observables, howner] using h
  · exact centeredBoundaryCompatible_of_enclosures ConcreteSelectorGeometry.selector_bits_match
      ConcreteSelectorGeometry.n_cuts_sorted ConcreteSelectorGeometry.tip_cuts_sorted
      ConcreteSelectorGeometry.tail_cuts_sorted ConcreteSelectorGeometry.tail_bit_cuts_positive
      hv hg ha (fun b hb _ hq => (replays.2 b hb).encloses hq.2.1 hq.2.2) point hp howner

private theorem aligned_enclosures {rows geoms attachments}
    (hs : AlignedBoundaryRows (fun (row : RawRow) (g : CanonicalGeometryRowBits)
      (a : FixedBoundaryDomainRowBits) => g.validForB Generated.MPFIEvaluatorData.knots row = true ∧
        a.validForB Generated.MPFIEvaluatorData.knots row g = true) rows geoms attachments)
    (replays : AlignedBoundaryRows ExactRowChecks rows geoms attachments) (hv : rows.Forall RawRow.Valid) :
    ∀ row ∈ rows, ∀ point, Covers row.toBox point →
      row.toBox.Encloses (exactFrozenAtlas frozenSplinePayload ConcreteSelector.cuts.select) point := by
  revert replays hv
  induction hs with
  | nil => intro _ _ row hr; simp at hr
  | cons hstruct _ ih =>
    intro hr hv
    cases hr with
    | cons hcheck htail =>
      have valid := List.forall_iff_forall_mem.mp hv
      intro row hm
      rcases List.mem_cons.mp hm with he | ht
      · subst row
        exact row_encloses (valid _ List.mem_cons_self) hstruct.1 hstruct.2 hcheck
      · exact ih htail (List.forall_iff_forall_mem.mpr fun r hr => valid r (List.mem_cons_of_mem _ hr)) row ht

set_option maxRecDepth 100000 in
/-- Finite arithmetic certificates imply the real enclosures for the frozen atlas and its selector. -/
theorem rowsSound_of_exact_checks
    (replays : AlignedBoundaryRows ExactRowChecks certificate.geometry.rows
      certificate.geometry.geometries certificate.attachments) :
    RowsSound {box | box ∈ ConcreteRows.boxes}
      (exactFrozenAtlas frozenSplinePayload ConcreteSelector.cuts.select) := by
  intro box hb point hp
  change box ∈ ConcreteRows.rows.map RawRow.toBox at hb
  rw [← rows_eq_concrete] at hb
  obtain ⟨row, hr, rfl⟩ := List.mem_map.mp hb
  have valid : certificate.geometry.rows.Forall RawRow.Valid := by
    rw [rows_eq_concrete]
    exact ConcreteRows.rows_valid
  exact aligned_enclosures all_rows_fixed_domain_valid replays valid row hr point hp

/-- Round the midpoint in fixed units to the nearest binary64 significand, using ties to even.
Containment of the chosen point is checked again by the mathematical replay. -/
def replayMidpoint (box : Interval) : Interval :=
  let twice := box.lower + box.upper
  let quantum : Int := (2 : Int) ^ (twice.natAbs.log2 - 53)
  let quotient := twice / (2 * quantum)
  let rem := twice % (2 * quantum)
  Interval.pointRaw ((if rem < quantum ∨ rem = quantum ∧ quotient % 2 = 0
    then quotient else quotient + 1) * quantum)

private theorem intervalOfBits_toRat {lo hi : Nat} {result : Interval}
    (hl : SupportedBinary64 lo) (hu : SupportedBinary64 hi) (h : intervalOfBits? lo hi = some result) :
    toRat result = ⟨binary64Rat lo, binary64Rat hi⟩ := by
  cases hL : binary64Fixed? lo with
  | none => simp [intervalOfBits?, hL] at h
  | some l =>
    cases hH : binary64Fixed? hi with
    | none => simp [intervalOfBits?, hL, hH] at h
    | some u =>
      obtain rfl : _ = result := by simpa [intervalOfBits?, hL, hH] using h
      rw [binary64Fixed_toRat hl hL, binary64Fixed_toRat hu hH]
      have hd : (denominator : ℚ) = (2 : ℚ) ^ precision := by norm_num [denominator, scale, scaleNat, precision]
      simp only [toRat, hd]

def exactDomainFitsB (p : ExactSplineProgram.ObservableExprs) (row : RawRow)
    (d : GeometryDomainBits) : Bool :=
  supportedBinary64B d.nLowerBits && supportedBinary64B d.nUpperBits &&
    supportedBinary64B d.coordinateLowerBits && supportedBinary64B d.coordinateUpperBits &&
    match intervalOfBits? d.nLowerBits d.nUpperBits, intervalOfBits? d.coordinateLowerBits d.coordinateUpperBits with
    | some n, some c => exactProgramFitsB p row n c (replayMidpoint n) (replayMidpoint c)
    | _, _ => false

theorem exactDomainFitsB_certificate {p : ExactSplineProgram.ObservableExprs} {row : RawRow}
    {d : GeometryDomainBits} (h : exactDomainFitsB p row d = true) :
    ExactProgramCertificate p row (d.toChart row.chart) := by
  cases hn : intervalOfBits? d.nLowerBits d.nUpperBits with
  | none => simp [exactDomainFitsB, hn] at h
  | some n =>
    cases hc : intervalOfBits? d.coordinateLowerBits d.coordinateUpperBits with
    | none => simp [exactDomainFitsB, hn, hc] at h
    | some c =>
      simp only [exactDomainFitsB, hn, hc, Bool.and_eq_true, supportedBinary64B, decide_eq_true_eq] at h
      exact ⟨n, c, replayMidpoint n, replayMidpoint c,
        intervalOfBits_toRat h.1.1.1.1 h.1.1.1.2 hn, intervalOfBits_toRat h.1.1.2 h.1.2 hc, h.2⟩

private def primaryDomain (row : RawRow) : GeometryDomainBits :=
  ⟨row.nLowerBits, row.nUpperBits, row.coordinateLowerBits, row.coordinateUpperBits⟩

def exactRowFitsB (row : RawRow) (geom : CanonicalGeometryRowBits) (att : FixedBoundaryDomainRowBits) : Bool :=
  let check := fun address => exactDomainFitsB (ExactSplineProgram.outputs frozenSplinePayload
    (LocalAddress.toCellAddress row.chart address)) row
  check geom.primary (primaryDomain row) && att.cases.all (fun b => check b.address b.domain)

theorem exactRowFitsB_sound {row : RawRow} {geom : CanonicalGeometryRowBits} {att : FixedBoundaryDomainRowBits}
    (h : exactRowFitsB row geom att = true) : ExactRowChecks row geom att := by
  simp only [exactRowFitsB, Bool.and_eq_true, List.all_eq_true] at h
  exact ⟨exactDomainFitsB_certificate (d := primaryDomain row) h.1,
    fun b hb => exactDomainFitsB_certificate (h.2 b hb)⟩

/-- All three lists must have equal lengths. Each arithmetic check uses the coefficient table itself. -/
def exactRowsFitB : List RawRow → List CanonicalGeometryRowBits → List FixedBoundaryDomainRowBits → Bool
  | [], [], [] => true
  | r :: rs, g :: gs, a :: as => exactRowFitsB r g a && exactRowsFitB rs gs as
  | _, _, _ => false

theorem exactRowsFitB_sound {rs gs bs} (h : exactRowsFitB rs gs bs = true) :
    AlignedBoundaryRows ExactRowChecks rs gs bs := by
  induction rs generalizing gs bs with
  | nil => cases gs <;> cases bs <;> simp_all [exactRowsFitB, AlignedBoundaryRows.nil]
  | cons r rs ih =>
    cases gs with
    | nil => simp [exactRowsFitB] at h
    | cons g gs =>
      cases bs with
      | nil => simp [exactRowsFitB] at h
      | cons a bs =>
        simp only [exactRowsFitB, Bool.and_eq_true] at h
        exact .cons (exactRowFitsB_sound h.1) (ih h.2)

theorem AlignedBoundaryRows.append {α β γ : Type} {p : α → β → γ → Prop}
    {rs₁ rs₂ gs₁ gs₂ bs₁ bs₂} (left : AlignedBoundaryRows p rs₁ gs₁ bs₁)
    (right : AlignedBoundaryRows p rs₂ gs₂ bs₂) :
    AlignedBoundaryRows p (rs₁ ++ rs₂) (gs₁ ++ gs₂) (bs₁ ++ bs₂) := by
  induction left with
  | nil => exact right
  | cons h _ ih => exact .cons h ih

set_option maxRecDepth 100000 in
theorem rowsSound_of_complete_replay
    (h : exactRowsFitB certificate.geometry.rows certificate.geometry.geometries certificate.attachments = true) :
    RowsSound {box | box ∈ ConcreteRows.boxes} (exactFrozenAtlas frozenSplinePayload ConcreteSelector.cuts.select) :=
  rowsSound_of_exact_checks (exactRowsFitB_sound h)

end BryantVerification.MPFIKernel.ConcreteCenteredBoundaryCompatibility
