import BryantSymmetry.JointCanonicalHeat
import BryantSymmetry.JointVectorCoordinates
import BryantSymmetry.GeometricHeatSystem

noncomputable section
set_option autoImplicit false
open Bundle Manifold Set
open scoped Manifold ContDiff
namespace BryantVerification.ParabolicLp
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
open BryantVerification.Killing BryantVerification.EternalFlow BryantVerification.VectorTransport
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯}
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))

def normalizedRealCoordinates (flow : EternalRicciFlow g f) (r d : ℝ)
    (V : SmoothVectorField M) (α : M) (p : ℝ × Model 3) : Model 3 :=
  localVectorCoordinates α (normalizedSolitonVector flow r d V p.1) p.2

def normalizedRealSourceCoordinates (flow : EternalRicciFlow g f) (r d : ℝ)
    (V : SmoothVectorField M) (α : M) (p : ℝ × Model 3) : Model 3 :=
  localVectorCoordinates α (normalizedSolitonSource flow r d V p.1) p.2

def normalizedEuclideanVector (flow : EternalRicciFlow g f) (r d : ℝ) (V : SmoothVectorField M)
    (α : M) (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3) : Fin 3 → ST3 → ℂ :=
  complexCoordinateLift b τ y₀ (normalizedRealCoordinates flow r d V α)

def normalizedEuclideanSource (flow : EternalRicciFlow g f) (r d : ℝ) (V : SmoothVectorField M)
    (α : M) (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3) : Fin 3 → ST3 → ℂ :=
  complexCoordinateLift b τ y₀ (normalizedRealSourceCoordinates flow r d V α)

/-- The actual normalized geometric field solves the complex Euclidean
system. No coordinate PDE or field regularity is assumed. -/
theorem normalizedSoliton_Euclidean_complex_PDE (flow : EternalRicciFlow g f)
    (hs : gradientRicciSoliton g f 0) (V : SmoothVectorField M) (r : ℝ) (hr : 0 < r) (d : ℝ)
    (α : M) (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3) (k : Fin 3) (z : ST3)
    (hy : (shiftedRealCoordinates b τ y₀ z).2 ∈ (extChartAt (model 3) α).target) :
    let m := fun z : ST3 => normalizedSolitonMetric flow r hr (shiftedRealCoordinates b τ y₀ z).1
    let y := fun z : ST3 => (shiftedRealCoordinates b τ y₀ z).2
    rawHeatSystemOperator b (geometricPrincipal m α y) (geometricFirst m α y) (geometricZero m α y)
      (normalizedEuclideanVector flow r d V α b τ y₀) k z =
        -normalizedEuclideanSource flow r d V α b τ y₀ k z := by
  dsimp only
  let p := shiftedRealCoordinates b τ y₀ z
  let m := fun z : ST3 => normalizedSolitonMetric flow r hr (shiftedRealCoordinates b τ y₀ z).1
  let y := fun z : ST3 => (shiftedRealCoordinates b τ y₀ z).2
  let U := normalizedRealCoordinates flow r d V α
  let B := fun z j => canonicalConnectionFirst (geometricPrincipal m α y z)
    (localConnectionForm (m z) α (y z)) j
  let C := fun z => canonicalConnectionZero (geometricPrincipal m α y z)
    (localConnectionForm (m z) α) (localRicciEndomorphism (m z) α (y z)) (y z)
  have hu : ContDiffAt ℝ ∞ U p := normalizedVector_coordinates_contDiffAt flow V r d α p hy
  have hh := complexHeatSystem_coordinate_adapter b τ y₀ (geometricPrincipal m α y) B C U k z hu
  rw [realJointHeatSystem_eq_canonical _ _ _ U p hu] at hh
  have ht := joint_time_hasDerivAt U p (hu.differentiableAt (by simp))
  have hp := normalizedSoliton_canonical_coordinate_PDE flow hs V r hr d α p.1 hy
  have he := ht.unique hp
  rw [he] at hh
  dsimp only [p, m, y, U, normalizedRealCoordinates, geometricPrincipal] at hh
  have hc (v q : Model 3) : (v-q)-v = -q := by abel
  rw [hc, map_neg] at hh
  exact hh

end BryantVerification.ParabolicLp
