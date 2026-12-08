import BryantSymmetry.SolitonAxisCoordinates

noncomputable section
set_option autoImplicit false
open Bundle Manifold MeasureTheory Set Filter
open scoped Manifold ContDiff Topology
namespace BryantVerification.ParabolicLp
open DifferentialGeometry DifferentialGeometry.Geometry
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
open BryantVerification.EternalFlow BryantVerification.VectorTransport
set_option maxHeartbeats 1000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST" => WithLp 2 (ℝ × E3)
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯}

theorem normalized_axis_defect_Lsix_vanishes (flow : EternalRicciFlow g f)
    (hs : gradientRicciSoliton g f 0) (V : ℕ → SmoothVectorField M)
    (r d : ℕ → ℝ) (hr : ∀ n, 0 < r n) (hrTop : Tendsto r atTop atTop)
    (α : ℕ → M) (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3)
    (Ω : Set ST)
    (hy : ∀ n z, z ∈ Ω → (shiftedRealCoordinates b τ y₀ z).2 ∈ (extChartAt (model 3) (α n)).target)
    (hmem : ∀ n k, MemLp (Ω.indicator
      (rawHeatTime (normalizedEuclideanVector flow (r n) (d n) (V n) (α n) b τ y₀ k))) 6 volume)
    {B : ℝ}
    (hb : ∀ n k, lpNorm (Ω.indicator
      (rawHeatTime (normalizedEuclideanVector flow (r n) (d n) (V n) (α n) b τ y₀ k))) 6 volume ≤ B)
    (k : Fin 3) :
    (∀ n, MemLp (Ω.indicator
      (normalizedEuclideanAxisDefect flow (r n) (d n) (V n) (α n) b τ y₀ k)) 6 volume) ∧
    Tendsto (fun n => lpNorm (Ω.indicator
      (normalizedEuclideanAxisDefect flow (r n) (d n) (V n) (α n) b τ y₀ k)) 6 volume) atTop (𝓝 0) := by
  refine ⟨fun n => normalizedEuclideanAxisDefect_memLp flow hs (V n) (hr n) (d n) (α n) b τ y₀ k Ω (hy n) (hmem n k),?_⟩
  have he (n : ℕ) := normalizedEuclideanAxisDefect_lpNorm flow hs (V n) (hr n) (d n) (α n) b τ y₀ k Ω (hy n)
  apply squeeze_zero (g := fun n => (Real.sqrt (r n))⁻¹*B) (fun _ => lpNorm_nonneg)
    (fun n => by rw [he n]; exact mul_le_mul_of_nonneg_left (hb n k) (by positivity))
  simpa using (tendsto_inv_atTop_zero.comp (Real.tendsto_sqrt_atTop.comp hrTop)).mul_const B

end BryantVerification.ParabolicLp
