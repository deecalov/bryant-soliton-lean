import BryantVerification.GeometricSolitonUnbounded
import BryantVerification.GeometricSolitonUniqueness
import BryantVerification.GeometricSolitonWitness

/-!
# Automatic geometric hypotheses and uniqueness from regular tensor data

The four additional assumptions of the first R5 theorem are now conclusions.
The old explicit class is retained as an interface to its checked reduction.
-/

namespace BryantVerification

open Set Filter CartesianChart
open scoped Topology

namespace RegularGeometricSoliton

variable {N : ℕ} (c : RegularGeometricSoliton N)

/-- No monotonicity, concavity, unboundedness or third coefficient derivative
is supplied by the caller.  All four are proved from the regular tensor data. -/
noncomputable def toCompetitor : GeometricSolitonCompetitor N where
  A := c.A
  A1 := c.A1
  A2 := c.A2
  B := c.B
  B1 := c.B1
  B2 := c.B2
  Fp := c.Fp
  F1 := c.F1
  F2 := c.F2
  dimension := c.dimension
  coefficients := c.coefficients
  A_zero := c.A_zero
  A_pos := c.A_pos
  potential := c.potential
  potential_derivative := c.potential_derivative
  soliton := c.soliton
  regularity := fun _ hs => c.regularity hs
  area_increasing := c.area_increasing
  radial_concavity := c.radial_concavity
  area_unbounded := c.area_unbounded
  scale := c.scale

theorem extra_conditions :
    (∀ s, 0 < s → DifferentiableAt ℝ c.A2 s) ∧
    (∀ s, 0 < s → 0 < radialAreaSlope c.A c.A1 s) ∧
    (∀ s, 0 < s → radialProfileSlope c.A c.A1 c.A2 s < 0) ∧
    Tendsto (radialArea c.A) atTop atTop :=
  ⟨fun _ hs => c.regularity hs, c.area_increasing, c.radial_concavity_strict, c.area_unbounded⟩

/-- Geometric uniqueness at the fixed scale, without the four extra inputs
of the first R5 result.  The potential retains its additive constant. -/
theorem unique (d : BryantSolitonData N) :
    gCart (N := N) c.A c.B = gCart d.A d.B ∧
    cartPathInf (N := N) c.A c.B = cartPathInf d.A d.B ∧
    ∃ k : ℝ, ∀ x : Fin N → ℝ, c.Fp (sq x) = d.Fp (sq x) + k :=
  c.toCompetitor.unique d

end RegularGeometricSoliton

/-- Forget the four supplied bounds of the old class; the underlying regular
tensor data are an inhabitant of the weaker class. -/
def GeometricSolitonCompetitor.toRegular {N : ℕ} (c : GeometricSolitonCompetitor N) :
    RegularGeometricSoliton N where
  A := c.A
  A1 := c.A1
  A2 := c.A2
  B := c.B
  B1 := c.B1
  B2 := c.B2
  Fp := c.Fp
  F1 := c.F1
  F2 := c.F2
  dimension := c.dimension
  coefficients := c.coefficients
  A_zero := c.A_zero
  A_pos := c.A_pos
  potential := c.potential
  potential_derivative := c.potential_derivative
  soliton := c.soliton
  scale := c.scale

theorem exists_regularGeometricSoliton {N : ℕ} (hN : SupportedBryantDimension (N : ℝ)) :
    Nonempty (RegularGeometricSoliton N) := by
  obtain ⟨c⟩ := exists_geometricSolitonCompetitor hN
  exact ⟨c.toRegular⟩

end BryantVerification
