import BryantSymmetry.CanonicalGeometricPDE
import BryantSymmetry.ParabolicCutoff

noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry BryantVerification.UpstreamAdapter BryantVerification.Symmetry
open BryantVerification.Killing BryantVerification.EternalFlow BryantVerification.ParabolicLp
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)

theorem shifted_cylinder_time_mem {R τ : ℝ} {z : ST3} (hz : z ∈ parabolicCylinder R) :
    τ+z.fst ∈ Ioo (τ-R^2) (τ+R^2) := by
  have ht := abs_lt.mp hz.1
  constructor <;> linarith [ht.1, ht.2]

/-- A centered analytic cylinder is placed strictly inside ancient time. -/
theorem ancient_cylinder_time_mem {R : ℝ} (hR : 0 ≤ R) (hR1 : R ≤ 1)
    {z : ST3} (hz : z ∈ parabolicCylinder R) :
    -1+z.fst ∈ Ioo (-2 : ℝ) 0 := by
  have ht := shifted_cylinder_time_mem (τ := -1) hz
  have hs : R^2 ≤ 1 := by nlinarith
  constructor <;> linarith [ht.1, ht.2]

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))

theorem normalizedSoliton_shifted_coordinate_PDE
    {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯}
    (flow : EternalRicciFlow g f) (hs : gradientRicciSoliton g f 0)
    (V : SmoothVectorField M) (r : ℝ) (hr : 0 < r) (d : ℝ) (α : M)
    (τ s : ℝ) {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) :
    HasDerivAt (fun v => localVectorCoordinates α (normalizedSolitonVector flow r d V (τ+v)) y)
      (canonicalVectorOperator (localMetricMatrix (normalizedSolitonMetric flow r hr (τ+s)) α y)⁻¹
          (localConnectionForm (normalizedSolitonMetric flow r hr (τ+s)) α)
          (localRicciEndomorphism (normalizedSolitonMetric flow r hr (τ+s)) α y)
          (localVectorCoordinates α (normalizedSolitonVector flow r d V (τ+s))) y -
        localVectorCoordinates α (normalizedSolitonSource flow r d V (τ+s)) y) s := by
  simpa only [Function.comp_def, smul_eq_mul, one_smul] using
    (normalizedSoliton_canonical_coordinate_PDE flow hs V r hr d α (τ+s) hy).scomp s
      ((hasDerivAt_id s).const_add τ)

end BryantVerification.VectorTransport
