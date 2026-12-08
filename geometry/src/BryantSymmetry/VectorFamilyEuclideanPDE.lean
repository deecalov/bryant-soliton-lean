import BryantSymmetry.NormalizedEuclideanPDE
import BryantSymmetry.LocalDiffeoFamilySmooth

noncomputable section
set_option autoImplicit false
open Bundle Manifold Set
open scoped Manifold ContDiff
namespace BryantVerification.ParabolicLp
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open BryantVerification.UpstreamAdapter BryantVerification.Killing BryantVerification.VectorTransport
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))

def vectorFamilyEuclidean (U : ℝ → SmoothVectorField M) (α : M)
    (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3) : Fin 3 → ST3 → ℂ :=
  complexCoordinateLift b τ y₀ (fun p : ℝ × Model 3 => localVectorCoordinates α (U p.1) p.2)

theorem vectorFamily_canonical_coordinate_PDE (g : ℝ → SmoothRiemannianMetric (model 3) M)
    (U Q : ℝ → SmoothVectorField M) (α : M) (t : ℝ) {y : Model 3}
    (hy : y ∈ (extChartAt (model 3) α).target)
    (hpde : HasDerivAt (fun s => U s ((extChartAt (model 3) α).symm y))
      (heatVector (g t) (U t) ((extChartAt (model 3) α).symm y)-Q t ((extChartAt (model 3) α).symm y)) t) :
    HasDerivAt (fun s => localVectorCoordinates α (U s) y)
      (canonicalVectorOperator (localMetricMatrix (g t) α y)⁻¹ (localConnectionForm (g t) α)
        (localRicciEndomorphism (g t) α y) (localVectorCoordinates α (U t)) y-
          localVectorCoordinates α (Q t) y) t := by
  let x := (extChartAt (model 3) α).symm y
  have hd := (hasDerivAt_const t (trivToE (model 3) α x)).clm_apply hpde
  simp only [zero_apply,zero_add] at hd
  change HasDerivAt (fun s => localVectorCoordinates α (U s) y)
    (trivToE (model 3) α x (heatVector (g t) (U t) x-Q t x)) t at hd
  rw [map_sub] at hd
  change HasDerivAt (fun s => localVectorCoordinates α (U s) y)
    (localVectorCoordinates α (heatVector (g t) (U t)) y-localVectorCoordinates α (Q t) y) t at hd
  rw [local_heatVector_coordinates (g t) α (U t) hy,
    localHeatOperator_eq_canonical (g t) α (U t) hy] at hd
  exact hd

/-- A true geometric vector heat equation becomes the complex Euclidean
system, with the transported source and its negative sign. -/
theorem vectorFamily_Euclidean_complex_PDE (g : ℝ → SmoothRiemannianMetric (model 3) M)
    (U Q : ℝ → SmoothVectorField M)
    (hU : ContMDiff (𝓘(ℝ).prod (model 3)) (model 3).tangent ∞
      (fun p : ℝ × M => (⟨p.2,U p.1 p.2⟩ : TangentBundle (model 3) M)))
    (hpde : ∀ t x, HasDerivAt (fun s => U s x) (heatVector (g t) (U t) x-Q t x) t)
    (α : M) (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3) (k : Fin 3) (z : ST3)
    (hy : (shiftedRealCoordinates b τ y₀ z).2 ∈ (extChartAt (model 3) α).target) :
    let m := fun z : ST3 => g (shiftedRealCoordinates b τ y₀ z).1
    let y := fun z : ST3 => (shiftedRealCoordinates b τ y₀ z).2
    rawHeatSystemOperator b (geometricPrincipal m α y) (geometricFirst m α y) (geometricZero m α y)
      (vectorFamilyEuclidean U α b τ y₀) k z = -vectorFamilyEuclidean Q α b τ y₀ k z := by
  dsimp only
  let p := shiftedRealCoordinates b τ y₀ z
  let m := fun z : ST3 => g (shiftedRealCoordinates b τ y₀ z).1
  let y := fun z : ST3 => (shiftedRealCoordinates b τ y₀ z).2
  let W := fun p : ℝ × Model 3 => localVectorCoordinates α (U p.1) p.2
  let B := fun z j => canonicalConnectionFirst (geometricPrincipal m α y z) (localConnectionForm (m z) α (y z)) j
  let C := fun z => canonicalConnectionZero (geometricPrincipal m α y z) (localConnectionForm (m z) α)
    (localRicciEndomorphism (m z) α (y z)) (y z)
  have hu : ContDiffAt ℝ ∞ W p := vectorFamily_coordinates_contDiffAt U hU α p hy
  have hh := complexHeatSystem_coordinate_adapter b τ y₀ (geometricPrincipal m α y) B C W k z hu
  rw [realJointHeatSystem_eq_canonical _ _ _ W p hu] at hh
  have ht := joint_time_hasDerivAt W p (hu.differentiableAt (by simp))
  have hp := vectorFamily_canonical_coordinate_PDE g U Q α p.1 hy (hpde _ _)
  rw [ht.unique hp] at hh
  have hc (v q : Model 3) : (v-q)-v = -q := by abel
  dsimp only [p,m,y,W,geometricPrincipal] at hh
  rw [hc,map_neg] at hh
  exact hh

end BryantVerification.ParabolicLp
