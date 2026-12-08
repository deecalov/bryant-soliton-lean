import BryantSymmetry.GeometricCoefficientBounds
import BryantSymmetry.LocalCoefficientExtension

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

/-- Locally continuous actual coefficients give measurable extensions and
the analytic package. The extensions agree with the PDE on the cylinder. -/
def localizedGeometricHeatSystemCoefficients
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
    (hcontA : ∀ i j, ContinuousOn (fun z => geometricPrincipal g α y z i j) (parabolicCylinder R))
    (hcontB : ∀ i k l, ContinuousOn (fun z => geometricFirst g α y z i k l) (parabolicCylinder R))
    (hcontC : ∀ k l, ContinuousOn (fun z => geometricZero g α y z k l) (parabolicCylinder R))
    (hosc : ∀ z ∈ parabolicCylinder R, ∀ i j,
      |geometricPrincipal g α y z i j-geometricPrincipal g α y z₀ i j| ≤ ε)
    (hsmall : heatEllipticConstant (1/upper)*ε ≤ 1/2) : HeatSystemCoefficients := by
  have hb (z : ST3) (hz : z ∈ parabolicCylinder R) :=
    geometric_coordinate_coefficients_bound b (g z) α (hy z hz) hell hupper hG hD0
      (hlo z hz) (hhi z hz) (hΓ z hz) (hD z hz) (hRic z hz)
  classical
  let A := fun z => if z ∈ parabolicCylinder R then geometricPrincipal g α y z else 0
  let B := fun z => if z ∈ parabolicCylinder R then geometricFirst g α y z else 0
  let C := fun z => if z ∈ parabolicCylinder R then geometricZero g α y z else 0
  have ha (z : ST3) (hz : z ∈ parabolicCylinder R) : A z = geometricPrincipal g α y z := if_pos hz
  have hb' (z : ST3) (hz : z ∈ parabolicCylinder R) : B z = geometricFirst g α y z := if_pos hz
  have hc (z : ST3) (hz : z ∈ parabolicCylinder R) : C z = geometricZero g α y z := if_pos hz
  have hmeas (f : ST3 → ℝ) (hf : ContinuousOn f (parabolicCylinder R)) :=
    local_real_coefficient_meas (parabolicCylinder_open R).measurableSet f hf
  exact {
    frame := b, principal := A,
    first := B, zeroth := C,
    frozen := geometricPrincipal g α y z₀,
    ell := 1/upper, upper := 1/ell, oscillation := ε,
    firstBound := 15*(1/ell)*G, zeroBound := 9*(1/ell)*(D+2*G^2)+S, radius := R,
    frozen_pos := (localMetricMatrix_posDef (g z₀) α (hy z₀ hz₀)).inv,
    ell_pos := by positivity, upper_nonneg := by positivity,
    oscillation_nonneg := hε, firstBound_nonneg := by positivity,
    zeroBound_nonneg := by positivity, radius_pos := hR, radius_le_one := hR1,
    frozen_lower := (hb z₀ hz₀).1,
    principal_meas := by
      intro i j; convert hmeas _ (hcontA i j) using 1; ext z; by_cases hz : z ∈ parabolicCylinder R <;> simp [A,hz],
    first_meas := by
      intro i k l; convert hmeas _ (hcontB i k l) using 1; ext z; by_cases hz : z ∈ parabolicCylinder R <;> simp [B,hz],
    zeroth_meas := by
      intro k l; convert hmeas _ (hcontC k l) using 1; ext z; by_cases hz : z ∈ parabolicCylinder R <;> simp [C,hz],
    principal_symmetric := fun z hz => by rw [ha z hz]; exact (localMetricMatrix_posDef (g z) α (hy z hz)).inv.isHermitian,
    principal_lower := fun z hz => by rw [ha z hz]; exact (hb z hz).1,
    principal_upper := fun z hz => by rw [ha z hz]; exact (hb z hz).2.1,
    principal_oscillation := fun z hz => by rw [ha z hz]; exact hosc z hz, small_oscillation := hsmall,
    first_bound := fun z hz j k l => by rw [hb' z hz]; exact local_clm_matrix_bound _ ((hb z hz).2.2.2.1 j) k l,
    zeroth_bound := fun z hz k l => by rw [hc z hz]; exact local_clm_matrix_bound _ (hb z hz).2.2.2.2 k l }


end BryantVerification.VectorTransport
