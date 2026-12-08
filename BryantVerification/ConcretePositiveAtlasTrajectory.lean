import BryantVerification.AtlasShadowing
import BryantVerification.InvariantTubeRecurrence
import BryantVerification.MPFIPhysicalTubePayload

/-!
# Positive atlas-to-trajectory shadowing bridge

This module composes two already formal layers:

* a valid exact-rational invariant-tube recurrence cell, carrying strict
  `h` and `p` margins;
* `BryantShadowingCertificate`, which constructs the unique exact Bryant
  trajectory shadowing an approximate phase curve.

The result is a positive, non-vacuous existence/uniqueness theorem: once the
analytic certificate bounds its phase-space tube by the concrete recurrence
radii, the exact trajectory has `h > 0` and `p < 0` throughout that cell.
Constructing the analytic certificate from MPFI evaluator semantics remains
an explicit premise; it is not inferred from a digest or from row counters.
-/

namespace BryantVerification

open Set
open MPFIKernel MPFIKernel.MPFIRowFormat

/-- Exact scalar phase margins obtained from one valid positive-coordinate
recurrence cell.  This lemma is the arithmetic endpoint of the generated
`hMargin` and `pMargin` certificates. -/
theorem exact_phase_margins_of_valid_recurrence_cell
    {n : ℚ} {cell : InvariantTubeRecurrenceCellQ}
    (hvalid : cell.Valid n) (hxi : 0 < cell.xiLower)
    {exactH exactP atlasH atlasP : ℝ}
    (hatlasH : (cell.atlasHLower : ℝ) ≤ atlasH)
    (hatlasP : atlasP ≤ (cell.atlasPUpper : ℝ))
    (hcloseH : |exactH - atlasH| ≤ (cell.cellRadius : ℝ))
    (hcloseP : |exactP - atlasP| ≤ (cell.pError : ℝ)) :
    0 < exactH ∧ exactP < 0 := by
  have hmargin := hvalid.margins
  have hhMarginQ : 0 < cell.hMargin := hmargin.1
  have hpMarginQ : 0 < cell.pMargin :=
    hmargin.2.resolve_left (ne_of_gt hxi)
  have hfields := hvalid
  unfold InvariantTubeRecurrenceCellQ.Valid at hfields
  have hhMarginEqQ :
      cell.hMargin = cell.atlasHLower - cell.cellRadius := by
    aesop
  have hpMarginEqQ :
      cell.pMargin = -cell.atlasPUpper - cell.pError := by
    aesop
  have hhMargin : (0 : ℝ) < cell.hMargin := by exact_mod_cast hhMarginQ
  have hpMargin : (0 : ℝ) < cell.pMargin := by exact_mod_cast hpMarginQ
  have hhMarginEq :
      (cell.hMargin : ℝ) = cell.atlasHLower - cell.cellRadius := by
    exact_mod_cast hhMarginEqQ
  have hpMarginEq :
      (cell.pMargin : ℝ) = -cell.atlasPUpper - cell.pError := by
    exact_mod_cast hpMarginEqQ
  rcases abs_le.mp hcloseH with ⟨hcloseHLower, _hcloseHUpper⟩
  rcases abs_le.mp hcloseP with ⟨_closePLower, hclosePUpper⟩
  constructor <;> linarith

/-- A concrete positive-coordinate recurrence cell plus a standard validated
shadowing certificate produces the unique exact Bryant trajectory in the
phase box, and the generated cell margins force `h > 0` and `p < 0` on the
whole interval.

The approximate curve may be the frozen atlas phase parameterization.  Its
two displayed coordinate bounds are exactly the obligations supplied by
row soundness/selector semantics; all ODE existence, uniqueness, and removal
of clipping are discharged here by `bryant_existsUnique_shadowing_of_certificate`.
-/
theorem bryant_existsUnique_positive_shadowing_of_recurrence_cell
    {n : ℚ} {cell : InvariantTubeRecurrenceCellQ}
    (hvalid : cell.Valid n) (hxi : 0 < cell.xiLower)
    {eta H P : ℝ}
    (hdeltaT : (cell.xiLower : ℝ) < cell.xiUpper)
    (heta : 0 < eta) (hetaH : eta ≤ H) (hP : 0 ≤ P)
    {xdelta : BryantPhaseSpace} (hxdeltaTime : xdelta.1 = cell.xiLower)
    {approx approx' : ℝ → BryantPhaseSpace}
    (cert : BryantShadowingCertificate (n : ℝ)
      (cell.xiLower : ℝ) (cell.xiUpper : ℝ) eta H P
      hdeltaT.le hetaH hP xdelta approx approx')
    (hatlasH : ∀ t ∈ Icc (cell.xiLower : ℝ) cell.xiUpper,
      (cell.atlasHLower : ℝ) ≤ (approx t).2.1)
    (hatlasP : ∀ t ∈ Icc (cell.xiLower : ℝ) cell.xiUpper,
      (approx t).2.2 ≤ (cell.atlasPUpper : ℝ))
    (htubeH : cert.tubeRadius ≤ (cell.cellRadius : ℝ))
    (htubeP : cert.tubeRadius ≤ (cell.pError : ℝ)) :
    ∃ exact : ℝ → BryantPhaseSpace,
      exact (cell.xiLower : ℝ) = xdelta ∧
      (∀ t ∈ Icc (cell.xiLower : ℝ) cell.xiUpper,
        (exact t).1 = t) ∧
      (∀ t ∈ Icc (cell.xiLower : ℝ) cell.xiUpper,
        HasDerivWithinAt exact (bryantVectorField (n : ℝ) (exact t))
          (Icc (cell.xiLower : ℝ) cell.xiUpper) t) ∧
      (∀ other : ℝ → BryantPhaseSpace,
        other (cell.xiLower : ℝ) = xdelta →
        (∀ t ∈ Icc (cell.xiLower : ℝ) cell.xiUpper,
          other t ∈ positiveBryantBox (cell.xiLower : ℝ) cell.xiUpper
            eta H P) →
        (∀ t ∈ Icc (cell.xiLower : ℝ) cell.xiUpper,
          HasDerivWithinAt other (bryantVectorField (n : ℝ) (other t))
            (Icc (cell.xiLower : ℝ) cell.xiUpper) t) →
        EqOn exact other (Icc (cell.xiLower : ℝ) cell.xiUpper)) ∧
      ∀ t ∈ Icc (cell.xiLower : ℝ) cell.xiUpper,
        0 < (exact t).2.1 ∧ (exact t).2.2 < 0 := by
  have hdelta : (0 : ℝ) < cell.xiLower := by exact_mod_cast hxi
  obtain ⟨exact, hexactInitial, hexactTime, _hexactGronwall,
      hexactTube, _hexactBox, hexactDeriv, hexactUnique⟩ :=
    bryant_existsUnique_shadowing_of_certificate hdelta hdeltaT heta
      hetaH hP hxdeltaTime cert
  refine ⟨exact, hexactInitial, hexactTime, hexactDeriv, hexactUnique, ?_⟩
  intro t ht
  have hcoordinates := bryantPhase_coordinate_dist_le (exact t) (approx t)
  have hhDist := hcoordinates.1.trans ((hexactTube t ht).trans htubeH)
  have hpDist := hcoordinates.2.trans ((hexactTube t ht).trans htubeP)
  rw [Real.dist_eq] at hhDist hpDist
  exact exact_phase_margins_of_valid_recurrence_cell hvalid hxi
    (hatlasH t ht) (hatlasP t ht) hhDist hpDist

/-- Payload-level version of the positive bridge.  Unlike the recurrence-cell
theorem above, its atlas coordinate bounds are stated directly with the
canonical generated `RawRow` fields.  `PhysicalTubePayloadLink.Valid` rewrites
those fields to the exact recurrence budgets; it does not assert filesystem or
gzip provenance. -/
theorem bryant_existsUnique_positive_shadowing_of_payload_link
    {link : MPFIKernel.PhysicalTubePayloadLink}
    (hlink : link.Valid)
    (hvalid : link.cell.Valid (link.dimension : ℚ))
    (hxi : 0 < link.cell.xiLower)
    {eta H P : ℝ}
    (hdeltaT : (link.cell.xiLower : ℝ) < link.cell.xiUpper)
    (heta : 0 < eta) (hetaH : eta ≤ H) (hP : 0 ≤ P)
    {xdelta : BryantPhaseSpace}
    (hxdeltaTime : xdelta.1 = link.cell.xiLower)
    {approx approx' : ℝ → BryantPhaseSpace}
    (cert : BryantShadowingCertificate (link.dimension : ℝ)
      (link.cell.xiLower : ℝ) (link.cell.xiUpper : ℝ) eta H P
      hdeltaT.le hetaH hP xdelta approx approx')
    (hatlasH : ∀ t ∈ Icc (link.cell.xiLower : ℝ) link.cell.xiUpper,
      (MPFIKernel.MPFIRowFormat.binary64Rat link.row.hLowerBits : ℝ) ≤
        (approx t).2.1)
    (hatlasP : ∀ t ∈ Icc (link.cell.xiLower : ℝ) link.cell.xiUpper,
      (approx t).2.2 ≤
        (MPFIKernel.MPFIRowFormat.binary64Rat link.row.hXiUpperBits : ℝ))
    (htubeH : cert.tubeRadius ≤ (link.cell.cellRadius : ℝ))
    (htubeP : cert.tubeRadius ≤ (link.cell.pError : ℝ)) :
    ∃ exact : ℝ → BryantPhaseSpace,
      exact (link.cell.xiLower : ℝ) = xdelta ∧
      (∀ t ∈ Icc (link.cell.xiLower : ℝ) link.cell.xiUpper,
        (exact t).1 = t) ∧
      (∀ t ∈ Icc (link.cell.xiLower : ℝ) link.cell.xiUpper,
        HasDerivWithinAt exact
          (bryantVectorField (link.dimension : ℝ) (exact t))
          (Icc (link.cell.xiLower : ℝ) link.cell.xiUpper) t) ∧
      (∀ other : ℝ → BryantPhaseSpace,
        other (link.cell.xiLower : ℝ) = xdelta →
        (∀ t ∈ Icc (link.cell.xiLower : ℝ) link.cell.xiUpper,
          other t ∈ positiveBryantBox (link.cell.xiLower : ℝ)
            link.cell.xiUpper eta H P) →
        (∀ t ∈ Icc (link.cell.xiLower : ℝ) link.cell.xiUpper,
          HasDerivWithinAt other
            (bryantVectorField (link.dimension : ℝ) (other t))
            (Icc (link.cell.xiLower : ℝ) link.cell.xiUpper) t) →
        EqOn exact other
          (Icc (link.cell.xiLower : ℝ) link.cell.xiUpper)) ∧
      ∀ t ∈ Icc (link.cell.xiLower : ℝ) link.cell.xiUpper,
        0 < (exact t).2.1 ∧ (exact t).2.2 < 0 := by
  rcases hlink with ⟨_hsource, hattached⟩
  rcases hattached with
    ⟨_hindex, _hroot, _hpiece, _howner, _hxiLower, _hxiUpper,
      _hradius, hrowHLower, _hrowHUpper, hrowPUpper, _hbranch⟩
  apply bryant_existsUnique_positive_shadowing_of_recurrence_cell
    hvalid hxi hdeltaT heta hetaH hP hxdeltaTime cert
  · intro t ht
    rw [hrowHLower]
    exact hatlasH t ht
  · intro t ht
    rw [hrowPUpper]
    exact hatlasP t ht
  · exact htubeH
  · exact htubeP

end BryantVerification
