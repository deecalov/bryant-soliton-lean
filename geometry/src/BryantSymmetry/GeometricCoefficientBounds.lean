import BryantSymmetry.CanonicalGeometricPDE
import BryantSymmetry.HeatInverseEllipticity
import BryantSymmetry.LocalMatrixBounds

noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open BryantVerification.UpstreamAdapter BryantVerification.ParabolicLp
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))

/-- Bounds for the actual coordinate coefficients. The inputs concern only
the metric, connection, its first derivative and Ricci endomorphism. -/
theorem geometric_coordinate_coefficients_bound
    (b : OrthonormalBasis (Fin 3) ℝ E3) (g : SmoothRiemannianMetric (model 3) M) (α : M)
    {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target)
    {ell upper G D S : ℝ} (hell : 0 < ell) (hupper : 0 < upper)
    (hG : 0 ≤ G) (hD0 : 0 ≤ D)
    (hlo : HeatEllipticLower b (localMetricMatrix g α y) ell)
    (hhi : HeatEllipticUpper b (localMetricMatrix g α y) upper)
    (hΓ : ‖localConnectionForm g α y‖ ≤ G)
    (hD : ∀ v w : Model 3, ‖(fderiv ℝ (localConnectionForm g α) y v) w‖ ≤ D*‖v‖*‖w‖)
    (hR : ‖localRicciEndomorphism g α y‖ ≤ S) :
    let a := (localMetricMatrix g α y)⁻¹
    HeatEllipticLower b a (1/upper) ∧ HeatEllipticUpper b a (1/ell) ∧
      (∀ i j, |a i j| ≤ 1/ell) ∧
      (∀ j, ‖canonicalConnectionFirst a (localConnectionForm g α y) j‖ ≤ 15*(1/ell)*G) ∧
      ‖canonicalConnectionZero a (localConnectionForm g α) (localRicciEndomorphism g α y) y‖ ≤
        9*(1/ell)*(D+2*G^2)+S := by
  dsimp only
  have hp := localMetricMatrix_posDef g α hy
  obtain ⟨hl, hu⟩ := heat_inverse_ellipticity b _ hp hell hupper hlo hhi
  have ha := heatMatrix_entry_bound b _ hp.inv.isHermitian
    (by positivity : 0 ≤ 1/upper) (by positivity : 0 ≤ 1/ell) hl hu
  exact ⟨hl, hu, ha,
    fun j => canonicalConnectionFirst_bound _ _ (by positivity) ha hΓ j,
    canonicalConnectionZero_bound _ _ _ _ (by positivity) hG hD0 ha hΓ hD hR⟩

end BryantVerification.VectorTransport
