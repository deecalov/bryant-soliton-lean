import BryantSymmetry.GeometricCoefficientBounds
import BryantSymmetry.HeatSystemCoefficients

noncomputable section
open Bundle Manifold MeasureTheory Set
open scoped Manifold ContDiff
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open BryantVerification.UpstreamAdapter BryantVerification.ParabolicLp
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

def geometricPrincipal (g : ST3 → SmoothRiemannianMetric (model 3) M) (α : M)
    (y : ST3 → Model 3) (z : ST3) : Matrix (Fin 3) (Fin 3) ℝ :=
  (localMetricMatrix (g z) α (y z))⁻¹

def geometricFirst (g : ST3 → SmoothRiemannianMetric (model 3) M) (α : M)
    (y : ST3 → Model 3) (z : ST3) (j k l : Fin 3) : ℝ :=
  canonicalConnectionFirst (geometricPrincipal g α y z) (localConnectionForm (g z) α (y z)) j
    (localModelBasis l) k

def geometricZero (g : ST3 → SmoothRiemannianMetric (model 3) M) (α : M)
    (y : ST3 → Model 3) (z : ST3) (k l : Fin 3) : ℝ :=
  canonicalConnectionZero (geometricPrincipal g α y z) (localConnectionForm (g z) α)
    (localRicciEndomorphism (g z) α (y z)) (y z) (localModelBasis l) k

/-- Common geometric data construct the coefficient package used by the
proved analytic estimate. There is no solution or regularity estimate in
the inputs. Measurability and small principal oscillation remain explicit. -/
def geometricHeatSystemCoefficients
    (b : OrthonormalBasis (Fin 3) ℝ E3) (g : ST3 → SmoothRiemannianMetric (model 3) M)
    (α : M) (y : ST3 → Model 3) (z₀ : ST3)
    {ell upper G D S ε R : ℝ} (hell : 0 < ell) (hupper : 0 < upper)
    (hG : 0 ≤ G) (hD0 : 0 ≤ D) (hS : 0 ≤ S) (hε : 0 ≤ ε)
    (hR : 0 < R) (hR1 : R ≤ 1) (hz₀ : z₀ ∈ parabolicCylinder R)
    (hy : ∀ z ∈ parabolicCylinder R, y z ∈ (extChartAt (model 3) α).target)
    (hlo : ∀ z ∈ parabolicCylinder R, HeatEllipticLower b (localMetricMatrix (g z) α (y z)) ell)
    (hhi : ∀ z ∈ parabolicCylinder R, HeatEllipticUpper b (localMetricMatrix (g z) α (y z)) upper)
    (hΓ : ∀ z ∈ parabolicCylinder R, ‖localConnectionForm (g z) α (y z)‖ ≤ G)
    (hD : ∀ z ∈ parabolicCylinder R, ∀ v w : Model 3,
      ‖(fderiv ℝ (localConnectionForm (g z) α) (y z) v) w‖ ≤ D*‖v‖*‖w‖)
    (hRic : ∀ z ∈ parabolicCylinder R, ‖localRicciEndomorphism (g z) α (y z)‖ ≤ S)
    (hmeasA : ∀ i j, AEStronglyMeasurable (fun z => (geometricPrincipal g α y z i j : ℂ)) volume)
    (hmeasB : ∀ i k l, AEStronglyMeasurable (fun z => (geometricFirst g α y z i k l : ℂ)) volume)
    (hmeasC : ∀ k l, AEStronglyMeasurable (fun z => (geometricZero g α y z k l : ℂ)) volume)
    (hosc : ∀ z ∈ parabolicCylinder R, ∀ i j,
      |geometricPrincipal g α y z i j-geometricPrincipal g α y z₀ i j| ≤ ε)
    (hsmall : heatEllipticConstant (1/upper)*ε ≤ 1/2) : HeatSystemCoefficients := by
  have hb (z : ST3) (hz : z ∈ parabolicCylinder R) :=
    geometric_coordinate_coefficients_bound b (g z) α (hy z hz) hell hupper hG hD0
      (hlo z hz) (hhi z hz) (hΓ z hz) (hD z hz) (hRic z hz)
  exact {
    frame := b, principal := geometricPrincipal g α y,
    first := geometricFirst g α y, zeroth := geometricZero g α y,
    frozen := geometricPrincipal g α y z₀,
    ell := 1/upper, upper := 1/ell, oscillation := ε,
    firstBound := 15*(1/ell)*G, zeroBound := 9*(1/ell)*(D+2*G^2)+S, radius := R,
    frozen_pos := (localMetricMatrix_posDef (g z₀) α (hy z₀ hz₀)).inv,
    ell_pos := by positivity, upper_nonneg := by positivity,
    oscillation_nonneg := hε, firstBound_nonneg := by positivity,
    zeroBound_nonneg := by positivity, radius_pos := hR, radius_le_one := hR1,
    frozen_lower := (hb z₀ hz₀).1,
    principal_meas := hmeasA, first_meas := hmeasB, zeroth_meas := hmeasC,
    principal_symmetric := fun z hz => (localMetricMatrix_posDef (g z) α (hy z hz)).inv.isHermitian,
    principal_lower := fun z hz => (hb z hz).1,
    principal_upper := fun z hz => (hb z hz).2.1,
    principal_oscillation := hosc, small_oscillation := hsmall,
    first_bound := fun z hz j k l => local_clm_matrix_bound _ ((hb z hz).2.2.2.1 j) k l,
    zeroth_bound := fun z hz k l => local_clm_matrix_bound _ (hb z hz).2.2.2.2 k l }

end BryantVerification.VectorTransport
