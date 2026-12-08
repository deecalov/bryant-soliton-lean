import BryantSymmetry.LocalCoordinateContractions

/-! Chart formulas for a vector field whose covariant derivative is a multiple of Ric♯.

For the normalized axis Z one has ∇Z = c·Ric♯ with c = r^{-1/2}. In a fixed chart this
gives the derivative of the coordinates of Z through the Ricci endomorphism and the
connection form, and, by vanishing torsion, the coordinates of the Lie bracket [Z,U]
through the derivative of the coordinates of U. No symmetry of the connection form and
no further regularity are used. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature
open BryantVerification.UpstreamAdapter BryantVerification.Killing
set_option maxHeartbeats 1000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))

omit [T2Space M] in
theorem chart_point_good (α : M) {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) :
    (extChartAt (model 3) α).symm y ∈ chartLeviCivitaGoodSet (I := model 3) α :=
  (mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source (I := model 3) α _).mpr
    ((extChartAt (model 3) α).map_target hy)

/-- If ∇Z = c·Ric♯, the chart derivative of the coordinates of Z. -/
theorem local_axis_derivative (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (Z : SmoothVectorField M) (c : ℝ)
    (hZ : ∀ x (v : TangentSpace (model 3) x), LeviCivita g Z x v = c • ricciSharp g x v)
    {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) (w : Model 3) :
    fderiv ℝ (localVectorCoordinates α Z) y w =
      c • localRicciEndomorphism g α y w -
        localConnectionForm g α y w (localVectorCoordinates α Z y) := by
  let x := (extChartAt (model 3) α).symm y
  have hx := chart_point_good α hy
  have hb := chartLeviCivitaGoodSet_mem_baseSet hx
  have he : extChartAt (model 3) α x = y := (extChartAt (model 3) α).right_inv hy
  have hc := local_leviCivita_coordinates g α Z hx Z.mdifferentiableAt (trivFromE (model 3) α x w)
  rw [he, trivToE_trivFromE (model 3) α hb, hZ, map_smul] at hc
  change c • localRicciEndomorphism g α y w = _ at hc
  rw [hc]
  abel

/-- The coordinates of [Z,U] when ∇Z = c·Ric♯. -/
theorem local_axis_bracket (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (Z U : SmoothVectorField M) (c : ℝ)
    (hZ : ∀ x (v : TangentSpace (model 3) x), LeviCivita g Z x v = c • ricciSharp g x v)
    {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) :
    localVectorCoordinates α (VectorField.mlieBracket (model 3) Z U) y =
      fderiv ℝ (localVectorCoordinates α U) y (localVectorCoordinates α Z y) +
        localConnectionForm g α y (localVectorCoordinates α Z y) (localVectorCoordinates α U y) -
        c • localRicciEndomorphism g α y (localVectorCoordinates α U y) := by
  let x := (extChartAt (model 3) α).symm y
  have hx := chart_point_good α hy
  have he : extChartAt (model 3) α x = y := (extChartAt (model 3) α).right_inv hy
  have ht := (CovariantDerivative.torsion_eq_zero_iff (LeviCivita g)).mp
    (LeviCivita_torsion_eq_zero g) (x := x) Z.mdifferentiableAt U.mdifferentiableAt
  have hU := local_leviCivita_coordinates g α U hx U.mdifferentiableAt (Z x)
  rw [he] at hU
  have hz : trivToE (model 3) α x (Z x) = localVectorCoordinates α Z y := rfl
  have hu : U x = trivFromE (model 3) α x (localVectorCoordinates α U y) :=
    (trivFromE_localVectorCoordinates α U hy).symm
  have hr : trivToE (model 3) α x (ricciSharp g x (U x)) =
      localRicciEndomorphism g α y (localVectorCoordinates α U y) := by
    rw [hu]
    rfl
  have hb : localVectorCoordinates α (VectorField.mlieBracket (model 3) Z U) y =
      trivToE (model 3) α x (VectorField.mlieBracket (model 3) Z U x) := rfl
  rw [hb, ← ht, map_sub, hU, hZ, map_smul, hz, hr]

end BryantVerification.VectorTransport
