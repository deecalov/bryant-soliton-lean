import BryantSymmetry.SteadyCGHAxis
import BryantSymmetry.SolitonAxisCoordinates

noncomputable section
set_option autoImplicit false
open Bundle Manifold MeasureTheory Set Filter
open scoped Manifold ContDiff Topology
namespace BryantVerification.ParabolicLp
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open BryantVerification.UpstreamAdapter BryantVerification.VectorTransport BryantVerification.Killing
set_option maxHeartbeats 1400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST" => WithLp 2 (ℝ × E3)
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))

def vectorFamilyBracketEuclidean (A U : ℝ → SmoothVectorField M) (α : M)
    (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3) : Fin 3 → ST → ℂ :=
  complexCoordinateLift b τ y₀ (fun p => localVectorCoordinates α
    (VectorField.mlieBracket (model 3) (A p.1) (U p.1)) p.2)

omit [T2Space M] in
theorem vectorFamilyBracketEuclidean_eq (A U : ℝ → SmoothVectorField M)
    (hU : ContMDiff (𝓘(ℝ).prod (model 3)) (model 3).tangent ∞
      (fun p : ℝ × M => (⟨p.2,U p.1 p.2⟩ : TangentBundle (model 3) M)))
    (hd : ∀ t x, DifferentiableAt ℝ (fun s => U s x) t)
    (ε : ℝ) (hb : ∀ t x, VectorField.mlieBracket (model 3) (A t) (U t) x =
      -ε • deriv (fun s => U s x) t)
    (α : M) (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3) (k : Fin 3) (z : ST)
    (hy : (shiftedRealCoordinates b τ y₀ z).2 ∈ (extChartAt (model 3) α).target) :
    vectorFamilyBracketEuclidean A U α b τ y₀ k z =
      -ε • rawHeatTime (vectorFamilyEuclidean U α b τ y₀ k) z := by
  let p := shiftedRealCoordinates b τ y₀ z
  let x := (extChartAt (model 3) α).symm p.2
  let W := fun p : ℝ × Model 3 => localVectorCoordinates α (U p.1) p.2
  have hu := vectorFamily_coordinates_contDiffAt U hU α p hy
  have ht := joint_time_hasDerivAt W p (hu.differentiableAt (by simp))
  have hp := (hasDerivAt_const p.1 (trivToE (model 3) α x)).clm_apply (hd p.1 x).hasDerivAt
  simp only [zero_apply,zero_add] at hp
  change HasDerivAt (fun t => W (t,p.2)) _ p.1 at hp
  have he := ht.unique hp
  change complexModelComponent k (trivToE (model 3) α x
    (VectorField.mlieBracket (model 3) (A p.1) (U p.1) x)) = _
  rw [hb,map_smul,map_smul]
  congr 1
  change complexModelComponent k (trivToE (model 3) α x (deriv (fun s => U s x) p.1)) =
    rawHeatTime (complexCoordinateLift b τ y₀ W k) z
  rw [complexCoordinateLift_time b τ y₀ W k z (hu.differentiableAt (by simp))]
  exact congrArg (complexModelComponent k) he.symm

/-- Equality in the common charts transfers genuine membership, not merely a real-valued norm. -/
theorem restricted_scaled_Lsix {D q : ST → ℂ} (Ω : Set ST) {ε : ℝ} (hε : 0 ≤ ε)
    (he : ∀ z ∈ Ω, D z = -ε • q z) (hq : MemLp (Ω.indicator q) 6 volume) :
    MemLp (Ω.indicator D) 6 volume ∧
      lpNorm (Ω.indicator D) 6 volume = ε*lpNorm (Ω.indicator q) 6 volume := by
  have hf : Ω.indicator D = -ε • Ω.indicator q := by
    ext z
    by_cases hz : z ∈ Ω
    · simp only [Pi.smul_apply,indicator_of_mem hz]
      exact he z hz
    · simp only [Pi.smul_apply,indicator_of_notMem hz,smul_zero]
  refine ⟨by rw [hf]; exact hq.const_smul _,?_⟩
  rw [hf,lpNorm_const_smul]
  change ‖-ε‖*_ = _
  rw [norm_neg,Real.norm_eq_abs,abs_of_nonneg hε]

end BryantVerification.ParabolicLp
