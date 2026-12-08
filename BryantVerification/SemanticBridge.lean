import BryantVerification.BryantODE
import BryantVerification.Certificate

/-!
# Semantic bridge from MPFI rows to an exact Bryant trajectory

This module deliberately separates two statements which are easy to conflate:

* an MPFI row encloses the observables of the **frozen numerical atlas** on a
  rational parameter box;
* an exact solution of the Bryant ODE lies in a specified tube around that
  atlas.

The first statement follows row by row from the external interval
certificate.  The second is additional analytic input (for example from a
Newton--Kantorovich or validated-flow argument); it is not manufactured from
a small residual.  No existence assertion for an exact trajectory is made in
this file.
-/

namespace BryantVerification

/-! ## Rational MPFI rows and their frozen-atlas semantics -/

/-- A closed interval with exact rational endpoints.  Well-formedness is kept
as an explicit predicate because the imported CSV is external data. -/
structure RatInterval where
  lower : ℚ
  upper : ℚ
  deriving DecidableEq, Repr

namespace RatInterval

/-- The interval has its endpoints in increasing order. -/
def WellFormed (I : RatInterval) : Prop := I.lower ≤ I.upper

/-- Exact real membership in a rational interval. -/
def Contains (I : RatInterval) (x : ℝ) : Prop :=
  (I.lower : ℝ) ≤ x ∧ x ≤ (I.upper : ℝ)

end RatInterval

/-- The input part of one MPFI row: chart identifier, dimension parameter,
and the chart coordinate used by the frozen atlas. -/
structure MPFIChart where
  chartId : Nat
  nRange : RatInterval
  coordinateRange : RatInterval
  deriving DecidableEq, Repr

/-- One row of the external box certificate.  The metadata fields identify
the subdivision tree; the six output intervals are the mathematical payload.
-/
structure MPFIBox where
  rootId : Nat
  domain : MPFIChart
  depth : Nat
  residualRange : RatInterval
  invariantErrorRange : RatInterval
  hRange : RatInterval
  hXiRange : RatInterval
  kRadRange : RatInterval
  kOrbRange : RatInterval
  deriving DecidableEq, Repr

/-- A point in the disjoint union of the three numerical atlas charts. -/
structure FrozenAtlasPoint where
  chartId : Nat
  n : ℝ
  coordinate : ℝ

/-- The frozen atlas whose binary64 coefficients are evaluated by the MPFI
program.  This is an approximation object, not an exact ODE trajectory. -/
structure FrozenAtlas where
  observables : AtlasObservables FrozenAtlasPoint

/-- The input box of a row covers a frozen-atlas parameter point. -/
def Covers (box : MPFIBox) (p : FrozenAtlasPoint) : Prop :=
  p.chartId = box.domain.chartId ∧
    box.domain.nRange.Contains p.n ∧
    box.domain.coordinateRange.Contains p.coordinate

/-- All six exact real evaluations of the frozen atlas lie in the output
intervals printed in this row. -/
def MPFIBox.Encloses (box : MPFIBox) (atlas : FrozenAtlas)
    (p : FrozenAtlasPoint) : Prop :=
  box.residualRange.Contains (atlas.observables.residual p) ∧
    box.invariantErrorRange.Contains (atlas.observables.invariantError p) ∧
    box.hRange.Contains (atlas.observables.h p) ∧
    box.hXiRange.Contains (atlas.observables.hXi p) ∧
    box.kRadRange.Contains (atlas.observables.kRad p) ∧
    box.kOrbRange.Contains (atlas.observables.kOrb p)

/-- Every point in the intended frozen-atlas domain is covered by at least one
certificate row. -/
def RowsCover (rows : Set MPFIBox) (D : Set FrozenAtlasPoint) : Prop :=
  ∀ p ∈ D, ∃ box ∈ rows, Covers box p

/-- Each row is a sound interval enclosure everywhere on its input box. -/
def RowsSound (rows : Set MPFIBox) (atlas : FrozenAtlas) : Prop :=
  ∀ box ∈ rows, ∀ p, Covers box p → box.Encloses atlas p

/-- Rowwise enclosure of the frozen atlas on an intended domain. -/
def EnclosedByRows (rows : Set MPFIBox) (D : Set FrozenAtlasPoint)
    (atlas : FrozenAtlas) : Prop :=
  ∀ p ∈ D, ∃ box ∈ rows, Covers box p ∧ box.Encloses atlas p

/-- Coverage plus row soundness gives a global, but still explicitly
row-indexed, enclosure of the frozen atlas. -/
theorem enclosedByRows_of_rowsCover_rowsSound
    {rows : Set MPFIBox} {D : Set FrozenAtlasPoint} {atlas : FrozenAtlas}
    (hcover : RowsCover rows D) (hsound : RowsSound rows atlas) :
    EnclosedByRows rows D atlas := by
  intro p hp
  rcases hcover p hp with ⟨box, hbox, hboxp⟩
  exact ⟨box, hbox, hboxp, hsound box hbox p hboxp⟩

/-! ## Exact algebraic defect identity -/

/-- Away from the two singular hypersurfaces, the residual divided by its
leading coefficient is exactly the acceleration defect.  Thus a residual
bound is a defect bound for a given function, not by itself an existence
theorem for a nearby exact solution. -/
theorem bryantAcceleration_defect_eq_residual_div
    {n ξ h hξ hξξ : ℝ} (hξ0 : ξ ≠ 0) (hh0 : h ≠ 0) :
    hξξ - bryantAcceleration n ξ h hξ =
      familyResidual n ξ h hξ hξξ / (2 * ξ ^ 2 * h) := by
  have hden : 2 * ξ ^ 2 * h ≠ 0 :=
    mul_ne_zero (mul_ne_zero (by norm_num) (pow_ne_zero 2 hξ0)) hh0
  rw [bryantAcceleration, familyResidual]
  field_simp [hden]

/-! ## The additional exact-trajectory/tube hypothesis -/

/-- A scalar exact Bryant trajectory on a specified set.  Derivatives are
stated in the ambient real line so that the data can subsequently be used by
the standard ODE uniqueness theorems.  The definition also makes sense for a
domain containing the regular singular point `ξ = 0`, because the equation is
kept in residual form. -/
structure ExactBryantTrajectoryOn (n : ℝ) (D : Set ℝ) where
  h : ℝ → ℝ
  hXi : ℝ → ℝ
  hXiXi : ℝ → ℝ
  hasDeriv_h : ∀ ξ ∈ D, HasDerivAt h (hXi ξ) ξ
  hasDeriv_hXi : ∀ ξ ∈ D, HasDerivAt hXi (hXiXi ξ) ξ
  residual_zero : ∀ ξ ∈ D, familyResidual n ξ (h ξ) (hXi ξ) (hXiXi ξ) = 0

namespace ExactBryantTrajectoryOn

/-- The corresponding autonomous phase point `( ξ, h, hξ )`. -/
def phase {n : ℝ} {D : Set ℝ} (trajectory : ExactBryantTrajectoryOn n D)
    (ξ : ℝ) : BryantPhaseSpace :=
  (ξ, trajectory.h ξ, trajectory.hXi ξ)

end ExactBryantTrajectoryOn

/-- Quantitative analytic input connecting an exact trajectory with the
frozen atlas.  A caller must additionally prove that `point ξ` is the correct
atlas parameterization and lies in the row-covered domain. -/
structure TrajectoryInAtlasTube {n : ℝ} {D : Set ℝ}
    (trajectory : ExactBryantTrajectoryOn n D) (atlas : FrozenAtlas)
    (point : ℝ → FrozenAtlasPoint) where
  hRadius : ℝ
  hXiRadius : ℝ
  hRadius_nonneg : 0 ≤ hRadius
  hXiRadius_nonneg : 0 ≤ hXiRadius
  h_close : ∀ ξ ∈ D,
    |trajectory.h ξ - atlas.observables.h (point ξ)| ≤ hRadius
  hXi_close : ∀ ξ ∈ D,
    |trajectory.hXi ξ - atlas.observables.hXi (point ξ)| ≤ hXiRadius

/-- A lower frozen-atlas margin larger than the tube radius keeps the exact
trajectory away from `h = 0`. -/
theorem exact_h_pos_of_atlas_lower_bound
    {n η : ℝ} {D : Set ℝ} {trajectory : ExactBryantTrajectoryOn n D}
    {atlas : FrozenAtlas} {point : ℝ → FrozenAtlasPoint}
    (tube : TrajectoryInAtlasTube trajectory atlas point)
    (hatlas : ∀ ξ ∈ D, η ≤ atlas.observables.h (point ξ))
    (hmargin : tube.hRadius < η) :
    ∀ ξ ∈ D, 0 < trajectory.h ξ := by
  intro ξ hξ
  have hclose := (abs_le.mp (tube.h_close ξ hξ)).1
  have hlower := hatlas ξ hξ
  linarith

/-- Tube radii enlarge frozen-atlas phase bounds by exactly those radii. -/
theorem exact_phase_bounds_of_atlas_tube
    {n hLower hUpper hXiLower hXiUpper : ℝ} {D : Set ℝ}
    {trajectory : ExactBryantTrajectoryOn n D}
    {atlas : FrozenAtlas} {point : ℝ → FrozenAtlasPoint}
    (tube : TrajectoryInAtlasTube trajectory atlas point)
    (hatlasH : ∀ ξ ∈ D,
      hLower ≤ atlas.observables.h (point ξ) ∧
        atlas.observables.h (point ξ) ≤ hUpper)
    (hatlasHXi : ∀ ξ ∈ D,
      hXiLower ≤ atlas.observables.hXi (point ξ) ∧
        atlas.observables.hXi (point ξ) ≤ hXiUpper) :
    ∀ ξ ∈ D,
      hLower - tube.hRadius ≤ trajectory.h ξ ∧
      trajectory.h ξ ≤ hUpper + tube.hRadius ∧
      hXiLower - tube.hXiRadius ≤ trajectory.hXi ξ ∧
      trajectory.hXi ξ ≤ hXiUpper + tube.hXiRadius := by
  intro ξ hξ
  rcases abs_le.mp (tube.h_close ξ hξ) with ⟨hhLower, hhUpper⟩
  rcases abs_le.mp (tube.hXi_close ξ hξ) with ⟨hpLower, hpUpper⟩
  rcases hatlasH ξ hξ with ⟨haLower, haUpper⟩
  rcases hatlasHXi ξ hξ with ⟨hapLower, hapUpper⟩
  constructor
  · linarith
  constructor
  · linarith
  constructor <;> linarith

/-- In particular, a strict positive atlas margin plus two-sided atlas bounds
gives a nonsingular exact phase box. -/
theorem exact_positive_phase_bounds_of_atlas_tube
    {n η hUpper hXiLower hXiUpper : ℝ} {D : Set ℝ}
    {trajectory : ExactBryantTrajectoryOn n D}
    {atlas : FrozenAtlas} {point : ℝ → FrozenAtlasPoint}
    (tube : TrajectoryInAtlasTube trajectory atlas point)
    (hatlasH : ∀ ξ ∈ D,
      η ≤ atlas.observables.h (point ξ) ∧
        atlas.observables.h (point ξ) ≤ hUpper)
    (hatlasHXi : ∀ ξ ∈ D,
      hXiLower ≤ atlas.observables.hXi (point ξ) ∧
        atlas.observables.hXi (point ξ) ≤ hXiUpper)
    (hmargin : tube.hRadius < η) :
    ∀ ξ ∈ D,
      0 < trajectory.h ξ ∧
      trajectory.h ξ ≤ hUpper + tube.hRadius ∧
      hXiLower - tube.hXiRadius ≤ trajectory.hXi ξ ∧
      trajectory.hXi ξ ≤ hXiUpper + tube.hXiRadius := by
  intro ξ hξ
  have hbounds := exact_phase_bounds_of_atlas_tube tube hatlasH hatlasHXi ξ hξ
  exact ⟨exact_h_pos_of_atlas_lower_bound tube
      (fun x hx => (hatlasH x hx).1) hmargin ξ hξ,
    hbounds.2.1, hbounds.2.2.1, hbounds.2.2.2⟩

end BryantVerification
