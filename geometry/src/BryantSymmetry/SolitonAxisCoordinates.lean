import BryantSymmetry.SolitonAncientAxis
import BryantSymmetry.NormalizedEuclideanPDE
import BryantSymmetry.LocalWsixCompactness

noncomputable section
set_option autoImplicit false
open Bundle Manifold MeasureTheory Set Filter
open scoped Manifold ContDiff Topology
namespace BryantVerification.ParabolicLp
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
open BryantVerification.EternalFlow BryantVerification.VectorTransport
set_option maxHeartbeats 1400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST" => WithLp 2 (ℝ × E3)
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯}
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))

def normalizedEuclideanAxisDefect (flow : EternalRicciFlow g f) (r d : ℝ)
    (V : SmoothVectorField M) (α : M) (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3) :
    Fin 3 → ST → ℂ :=
  complexCoordinateLift b τ y₀ (fun p => localVectorCoordinates α
    (VectorField.mlieBracket (model 3) (normalizedSolitonAxis flow r p.1)
      (normalizedSolitonVector flow r d V p.1)) p.2)

theorem normalizedEuclideanAxisDefect_eq (flow : EternalRicciFlow g f)
    (hs : gradientRicciSoliton g f 0) (V : SmoothVectorField M) {r : ℝ} (hr : 0 < r) (d : ℝ)
    (α : M) (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3) (k : Fin 3) (z : ST)
    (hy : (shiftedRealCoordinates b τ y₀ z).2 ∈ (extChartAt (model 3) α).target) :
    normalizedEuclideanAxisDefect flow r d V α b τ y₀ k z =
      -(Real.sqrt r)⁻¹ • rawHeatTime (normalizedEuclideanVector flow r d V α b τ y₀ k) z := by
  let p := shiftedRealCoordinates b τ y₀ z
  let x := (extChartAt (model 3) α).symm p.2
  let W := normalizedRealCoordinates flow r d V α
  have hu := normalizedVector_coordinates_contDiffAt flow V r d α p hy
  have ht := joint_time_hasDerivAt W p (hu.differentiableAt (by simp))
  have hv := (normalizedSolitonVector_hasDerivAt_all_time flow hs V hr d x p.1).differentiableAt.hasDerivAt
  have hp := (hasDerivAt_const p.1 (trivToE (model 3) α x)).clm_apply hv
  simp only [zero_apply,zero_add] at hp
  change HasDerivAt (fun t => W (t,p.2)) _ p.1 at hp
  have he := ht.unique hp
  change complexModelComponent k (trivToE (model 3) α x
    (VectorField.mlieBracket (model 3) (normalizedSolitonAxis flow r p.1)
      (normalizedSolitonVector flow r d V p.1) x)) = _
  rw [normalizedSolitonVector_axis_bracket_all_time flow V hr d x p.1, map_smul, map_smul]
  congr 1
  change complexModelComponent k (trivToE (model 3) α x
    (deriv (fun s => normalizedSolitonVector flow r d V s x) p.1)) =
      rawHeatTime (complexCoordinateLift b τ y₀ W k) z
  rw [complexCoordinateLift_time b τ y₀ W k z (hu.differentiableAt (by simp))]
  exact congrArg (complexModelComponent k) he.symm

theorem normalizedEuclideanAxisDefect_lpNorm (flow : EternalRicciFlow g f)
    (hs : gradientRicciSoliton g f 0) (V : SmoothVectorField M) {r : ℝ} (hr : 0 < r) (d : ℝ)
    (α : M) (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3) (k : Fin 3)
    (Ω : Set ST) (hy : ∀ z ∈ Ω, (shiftedRealCoordinates b τ y₀ z).2 ∈ (extChartAt (model 3) α).target) :
    lpNorm (Ω.indicator (normalizedEuclideanAxisDefect flow r d V α b τ y₀ k)) 6 volume =
      (Real.sqrt r)⁻¹ * lpNorm (Ω.indicator
        (rawHeatTime (normalizedEuclideanVector flow r d V α b τ y₀ k))) 6 volume := by
  have he : Ω.indicator (normalizedEuclideanAxisDefect flow r d V α b τ y₀ k) =
      -(Real.sqrt r)⁻¹ • Ω.indicator
        (rawHeatTime (normalizedEuclideanVector flow r d V α b τ y₀ k)) := by
    ext z
    by_cases hz : z ∈ Ω
    · simp only [Pi.smul_apply,indicator_of_mem hz]
      exact normalizedEuclideanAxisDefect_eq flow hs V hr d α b τ y₀ k z (hy z hz)
    · simp only [Pi.smul_apply,indicator_of_notMem hz,smul_zero]
  rw [he,lpNorm_const_smul]
  change ‖-(Real.sqrt r)⁻¹‖ * _ = _
  rw [norm_neg,Real.norm_eq_abs,abs_of_nonneg (inv_nonneg.mpr (Real.sqrt_nonneg r))]

theorem normalizedEuclideanAxisDefect_memLp (flow : EternalRicciFlow g f)
    (hs : gradientRicciSoliton g f 0) (V : SmoothVectorField M) {r : ℝ} (hr : 0 < r) (d : ℝ)
    (α : M) (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3) (k : Fin 3)
    (Ω : Set ST) (hy : ∀ z ∈ Ω, (shiftedRealCoordinates b τ y₀ z).2 ∈ (extChartAt (model 3) α).target) :
    MemLp (Ω.indicator (rawHeatTime (normalizedEuclideanVector flow r d V α b τ y₀ k))) 6 volume →
      MemLp (Ω.indicator (normalizedEuclideanAxisDefect flow r d V α b τ y₀ k)) 6 volume := by
  intro hm
  have he : Ω.indicator (normalizedEuclideanAxisDefect flow r d V α b τ y₀ k) =
      -(Real.sqrt r)⁻¹ • Ω.indicator
        (rawHeatTime (normalizedEuclideanVector flow r d V α b τ y₀ k)) := by
    ext z
    by_cases hz : z ∈ Ω
    · simp only [Pi.smul_apply,indicator_of_mem hz]
      exact normalizedEuclideanAxisDefect_eq flow hs V hr d α b τ y₀ k z (hy z hz)
    · simp only [Pi.smul_apply,indicator_of_notMem hz,smul_zero]
  rw [he]
  exact hm.const_smul _

end BryantVerification.ParabolicLp
