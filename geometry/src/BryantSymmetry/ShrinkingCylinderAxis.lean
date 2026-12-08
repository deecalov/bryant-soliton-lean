import BryantSymmetry.AxisLimitAlgebra
import BryantSymmetry.VectorPullbackGeometry
import DifferentialGeometry.Geometry.Flow.RicciFlow.Perelman.KappaSolutions.ShrinkingCylinderMetric
import DifferentialGeometry.Geometry.Metric.Convergence.Naturality.PullbackCross

/-! The axis of the classified shrinking cylinder.

`cylinder_null_vector` identifies Ricci-null vectors of fixed positive length on
`unitCylinderMetric`. The cylinder classified in R21 is
`scalarOneShrinkingCylinderMetric s`: its angular factor is `2 (1 - s)` times the
round metric and its axial factor is unscaled. These two metrics are not substituted
for each other. The Ricci tensor of the actual R21 metric is computed here, and the
same conclusion is proved for it at every time `s < 1`: the axial coefficient is
`± √C`, independently of the angular normalization. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold Topology ContDiff
namespace BryantVerification.CylinderGradient
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open BryantVerification.VectorTransport
set_option maxHeartbeats 800000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2 + 1) := ⟨by simp⟩
private local instance : ∀ p : SpatialNeckCylinder,
    NormedAddCommGroup (TangentSpace SpatialNeckCylinderModel p) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (EuclideanSpace ℝ (Fin 2) × ℝ))
private local instance : ∀ p : SpatialNeckCylinder,
    NormedSpace ℝ (TangentSpace SpatialNeckCylinderModel p) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (EuclideanSpace ℝ (Fin 2) × ℝ))

/-- The R21 cylinder is the product of the round sphere of squared radius `2 (1 - s)`
with the unscaled line. -/
theorem scalarOneShrinkingCylinderMetric_eq_cylinderMetric (s : ℝ) (hs : s < 1) :
    scalarOneShrinkingCylinderMetric s hs =
      cylinderMetric (scaleMetric (2 * (1 - s)) (mul_pos (by norm_num) (sub_pos.mpr hs))
        (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2))) := by
  apply SmoothRiemannianMetric.ext_inner
  rintro ⟨y, z⟩ ⟨v, a⟩ ⟨w, b⟩
  rw [scalarOneShrinkingCylinderMetric_inner, cylinderMetric_inner, scaleMetric_inner]

/-- Its Ricci tensor is the unit round angular form at every time: the angular scale
cancels and the axial direction is Ricci-null. -/
theorem scalarOneShrinkingCylinder_ricci (s : ℝ) (hs : s < 1) (p : SpatialNeckCylinder)
    (v w : TangentSpace SpatialNeckCylinderModel p) :
    ricciTensor (scalarOneShrinkingCylinderMetric s hs) p v w =
      (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)).inner p.1 v.1 w.1 := by
  rw [scalarOneShrinkingCylinderMetric_eq_cylinderMetric, ricciTensor_cylinderMetric,
    ricciTensor_scaleMetric, ricciTensor_roundSphere]
  norm_num

theorem scalarOneShrinkingCylinder_ricci_nonneg (s : ℝ) (hs : s < 1) (p : SpatialNeckCylinder)
    (v : TangentSpace SpatialNeckCylinderModel p) :
    0 ≤ ricciTensor (scalarOneShrinkingCylinderMetric s hs) p v v := by
  rw [scalarOneShrinkingCylinder_ricci]
  by_cases hv : v.1 = 0
  · simp only [hv, map_zero]
    exact le_rfl
  · exact ((roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)).pos p.1 v.1 hv).le

/-- A Ricci-null vector of fixed positive length on the actual R21 cylinder is a
nonzero axial vector; the angular normalization `2 (1 - s)` does not enter. -/
theorem scalarOneShrinkingCylinder_null_vector {C : ℝ} (hC : 0 < C) (s : ℝ) (hs : s < 1)
    (p : SpatialNeckCylinder) (v : TangentSpace SpatialNeckCylinderModel p)
    (he : (scalarOneShrinkingCylinderMetric s hs).inner p v v = C)
    (hR : ricciTensor (scalarOneShrinkingCylinderMetric s hs) p v v ≤ 0) :
    ∃ σ : ℝ, (σ = 1 ∨ σ = -1) ∧ v = (0, σ * Real.sqrt C) ∧ v ≠ 0 := by
  rw [scalarOneShrinkingCylinder_ricci] at hR
  have hh : (scalarOneShrinkingCylinderMetric s hs).inner p v v =
      2 * (1 - s) * (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)).inner p.1 v.1 v.1 +
        v.2 * v.2 := by
    rcases p with ⟨y, z⟩
    rcases v with ⟨w, a⟩
    rw [scalarOneShrinkingCylinderMetric_inner]
  have hv : v.1 = 0 := by
    by_contra hn
    have hp := (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)).pos p.1 v.1 hn
    linarith
  have hsq : v.2 ^ 2 = (Real.sqrt C) ^ 2 := by
    simp only [hv, map_zero] at hh
    nlinarith [Real.sq_sqrt hC.le]
  have hnz : v ≠ 0 := by
    intro hz
    simp only [hz, map_zero] at he
    linarith
  rcases sq_eq_sq_iff_eq_or_eq_neg.mp hsq with h | h
  · refine ⟨1, Or.inl rfl, ?_, hnz⟩
    apply Prod.ext
    · simpa using hv
    · simpa using h
  · refine ⟨-1, Or.inr rfl, ?_, hnz⟩
    apply Prod.ext
    · simpa using hv
    · simpa using h

/-- One sign on a connected space-time domain, with the time allowed to vary. -/
theorem scalarOneShrinkingCylinder_limit_axis {X : Type*} [TopologicalSpace X]
    [PreconnectedSpace X] (x₀ : X) (s : X → ℝ) (hs : ∀ x, s x < 1)
    (p : X → SpatialNeckCylinder) (Z : ∀ x, TangentSpace SpatialNeckCylinderModel (p x))
    (hc : Continuous (fun x => (Z x).2)) {C : ℝ} (hC : 0 < C)
    (he : ∀ x, (scalarOneShrinkingCylinderMetric (s x) (hs x)).inner (p x) (Z x) (Z x) = C)
    (hR : ∀ x, ricciTensor (scalarOneShrinkingCylinderMetric (s x) (hs x)) (p x) (Z x) (Z x) ≤ 0) :
    ∃ σ : ℝ, (σ = 1 ∨ σ = -1) ∧ ∀ x, Z x = (0, σ * Real.sqrt C) ∧ Z x ≠ 0 := by
  have hsx (x : X) := scalarOneShrinkingCylinder_null_vector hC (s x) (hs x) (p x) (Z x)
    (he x) (hR x)
  have hsq (x : X) : (Z x).2 ^ 2 = C := by
    obtain ⟨σ, hσ, hv, _⟩ := hsx x
    rw [hv]
    rcases hσ with rfl | rfl <;> simp [Real.sq_sqrt hC.le]
  have hconst := continuous_fixed_square x₀ hc hC hsq
  obtain ⟨σ, hσ, hv, _hn⟩ := hsx x₀
  refine ⟨σ, hσ, fun x => ⟨?_, (hsx x).choose_spec.2.2⟩⟩
  obtain ⟨τ, hτ, hvx, _⟩ := hsx x
  have hv₂ := congrArg Prod.snd hv
  have hvx₂ := congrArg Prod.snd hvx
  have heq : τ = σ := by
    have hpos := Real.sqrt_pos.mpr hC
    change (Z x₀).2 = σ * Real.sqrt C at hv₂
    change (Z x).2 = τ * Real.sqrt C at hvx₂
    rcases hσ with rfl | rfl <;> rcases hτ with rfl | rfl <;> first | rfl | nlinarith [hconst x]
  simpa only [heq] using hvx

section Transport
variable {N : Type*} [TopologicalSpace N] [ChartedSpace ThreeSpace N] [IsManifold I3 ∞ N]
  [T2Space N]
private local instance : ∀ y : N, NormedAddCommGroup (TangentSpace I3 y) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (EuclideanSpace ℝ (Fin 3)))
private local instance : ∀ y : N, NormedSpace ℝ (TangentSpace I3 y) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (EuclideanSpace ℝ (Fin 3)))

/-- The axis on any manifold which carries the classified cylinder through a
diffeomorphism: the length and Ricci conditions are stated for the actual metric of
that manifold, and the conclusion is read in the cylinder coordinates. -/
theorem classified_cylinder_null_vector (γ : SmoothRiemannianMetric I3 N)
    (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ N) (s : ℝ) (hs : s < 1)
    (hmodel : Diffeomorph.pullbackMetricCross γ e = scalarOneShrinkingCylinderMetric s hs)
    {C : ℝ} (hC : 0 < C) (z : SpatialNeckCylinder)
    (V : TangentSpace SpatialNeckCylinderModel z)
    (he : γ.inner (e z) (mfderiv SpatialNeckCylinderModel I3 e z V)
      (mfderiv SpatialNeckCylinderModel I3 e z V) = C)
    (hR : ricciTensor γ (e z) (mfderiv SpatialNeckCylinderModel I3 e z V)
      (mfderiv SpatialNeckCylinderModel I3 e z V) ≤ 0) :
    ∃ σ : ℝ, (σ = 1 ∨ σ = -1) ∧ V = (0, σ * Real.sqrt C) ∧ V ≠ 0 := by
  apply scalarOneShrinkingCylinder_null_vector hC s hs z V
  · rw [← hmodel, Diffeomorph.pullbackMetricCross_inner]
    exact he
  · rw [← hmodel, ricciTensor_cross]
    exact hR

/-- The same statement for an arbitrary tangent vector of the target manifold: it is
the image of `± √C` times the axial field under the differential of the
identification. -/
theorem classified_cylinder_axis_vector (γ : SmoothRiemannianMetric I3 N)
    (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ N) (s : ℝ) (hs : s < 1)
    (hmodel : Diffeomorph.pullbackMetricCross γ e = scalarOneShrinkingCylinderMetric s hs)
    {C : ℝ} (hC : 0 < C) (z : SpatialNeckCylinder) (w : TangentSpace I3 (e z))
    (he : γ.inner (e z) w w = C) (hR : ricciTensor γ (e z) w w ≤ 0) :
    ∃ σ : ℝ, (σ = 1 ∨ σ = -1) ∧
      w = mfderiv SpatialNeckCylinderModel I3 e z
        ((0, σ * Real.sqrt C) : TangentSpace SpatialNeckCylinderModel z) ∧ w ≠ 0 := by
  have hinv := diffeomorph_derivative_isInvertible e z
  let V : TangentSpace SpatialNeckCylinderModel z :=
    (mfderiv SpatialNeckCylinderModel I3 e z).inverse w
  have hV : mfderiv SpatialNeckCylinderModel I3 e z V = w := hinv.self_apply_inverse w
  obtain ⟨σ, hσ, hVσ, _⟩ := classified_cylinder_null_vector γ e s hs hmodel hC z V
    (by rw [hV]; exact he) (by rw [hV]; exact hR)
  refine ⟨σ, hσ, ?_, ?_⟩
  · rw [← hVσ, hV]
  · intro hw
    rw [hw] at he
    simp only [map_zero] at he
    linarith

/-- The form used at a given point of the target manifold. -/
theorem classified_cylinder_axis_at (γ : SmoothRiemannianMetric I3 N)
    (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ N) (s : ℝ) (hs : s < 1)
    (hmodel : Diffeomorph.pullbackMetricCross γ e = scalarOneShrinkingCylinderMetric s hs)
    {C : ℝ} (hC : 0 < C) (y : N) (w : TangentSpace I3 y)
    (he : γ.inner y w w = C) (hR : ricciTensor γ y w w ≤ 0) :
    ∃ σ : ℝ, (σ = 1 ∨ σ = -1) ∧
      w = mfderiv SpatialNeckCylinderModel I3 e (e.symm y)
        ((0, σ * Real.sqrt C) : TangentSpace SpatialNeckCylinderModel (e.symm y)) ∧ w ≠ 0 := by
  have hy : e (e.symm y) = y := e.apply_symm_apply y
  exact classified_cylinder_axis_vector γ e s hs hmodel hC (e.symm y) w
    (by rw [hy]; exact he) (by rw [hy]; exact hR)

end Transport
end BryantVerification.CylinderGradient
