import BryantSymmetry.CylinderLevelTransfer
import BryantSymmetry.CylinderTensorBlockNorm
import BryantSymmetry.KernelRigidityNeckBound

/-! The slice error of the family on the model cylinder and the norm of the limit tensor field
minus a multiple of the Ricci tensor.

For a family `A t` of two-tensor fields on a manifold `N` with metrics `G t`, and the family
`cylinderLevelFamily Ψ c Tend A` on the model cylinder (Part 38), where
`Ψ^* (c⁻¹ G (c (s - Tend)))` is the shrinking cylinder metric of the level time `s`:

* `cylinderLevelFamily_sub_ricci`: subtracting `a` times the Ricci tensor of the shrinking
  cylinder from the slice is the slice of the family `A t - (c a) Ric(G t)` (the Ricci tensor
  is natural and invariant under scaling);
* `cylinderLevelFamily_ricci_norm`: the norm of the slice minus `a Ric` at `x` is the norm of
  `A t - (c a) Ric(G t)` at `Ψ x` in the metric `G t`, `t = c (s - Tend)`;
* `cylinder_ricci_normSq_height`: for a height invariant symmetric tensor field the norm of
  the tensor minus a multiple of the Ricci tensor does not depend on the height
  (`cylinderTensor_ricci_normSq`, Part 21);
* **`limit_ricci_norm_le_of_sliceError`**: if the slice is height invariant and symmetric and
  its slice error with the coefficient `a` is at most `M₀` on the central sphere, then the
  norm of `A t - (c a) Ric(G t)` is at most `M₀` at every point of `N`. -/
noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff BigOperators Topology
namespace BryantVerification.CylinderTensor
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open DifferentialGeometry.Tensor.RSTensor DifferentialGeometry.Tensor.Coordinates
open DifferentialGeometry.CheegerGromovCompactness
open BryantVerification.Angular BryantVerification.CylinderVector BryantVerification.Killing
open BryantVerification.UpstreamAdapter BryantVerification.TensorChart
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 2400000
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩
local notation "S" => SpatialNeckSphere
local notation "Cyl" => SpatialNeckCylinder
local notation "Ic" => SpatialNeckCylinderModel

/-- **For a height invariant symmetric tensor field the norm of the tensor minus a multiple of
the Ricci tensor of the shrinking cylinder does not depend on the height.** -/
theorem cylinder_ricci_normSq_height (t : ℝ) (ht : t < 1) (A : CylinderTwoTensor)
    (hi : HeightInvariant A) (hs : SymmetricSlice A) (a : ℝ) (x : Cyl) :
    normSq0S (shrinkingCylinderMetric t ht) x 2
        (A x - a • metricRicci (shrinkingCylinderMetric t ht) x) =
      normSq0S (shrinkingCylinderMetric t ht) (x.1, 0) 2
        (A (x.1, 0) - a • metricRicci (shrinkingCylinderMetric t ht) (x.1, 0)) := by
  have h1 := cylinderTensor_ricci_normSq t ht A hi hs a x
  have h2 := cylinderTensor_ricci_normSq t ht A hi hs a (x.1, 0)
  dsimp only at h1 h2
  rw [h1, h2]

variable {N : Type*} [TopologicalSpace N] [ChartedSpace (Model 3) N]
  [IsManifold (model 3) ∞ N] [T2Space N]

/-- **Subtracting a multiple of the Ricci tensor of the shrinking cylinder from the slice.** -/
theorem cylinderLevelFamily_sub_ricci (Ψ : Cyl ≃ₘ⟮Ic, model 3⟯ N)
    (G : ℝ → SmoothRiemannianMetric (model 3) N)
    (A : ℝ → Tensor0SField (I := model 3) (M := N) (n := ∞) 2) {c Tend s : ℝ} (hc : 0 < c)
    (hs : s < 1)
    (hmetric : Diffeomorph.pullbackMetricCross
      (scaleMetric c⁻¹ (inv_pos.mpr hc) (G (c*(s-Tend)))) Ψ = shrinkingCylinderMetric s hs)
    (a : ℝ) :
    cylinderLevelFamily Ψ c Tend A s - a • metricRicci (shrinkingCylinderMetric s hs) =
      cylinderLevelFamily Ψ c Tend (fun t => A t - (c*a) • metricRicci (G t)) s := by
  apply DFunLike.ext
  intro x
  apply ContinuousMultilinearMap.ext
  intro v
  have hv : v = vec2 (v 0) (v 1) := by
    funext j
    fin_cases j <;> rfl
  rw [hv]
  change cylinderLevelFamily Ψ c Tend A s x (vec2 (v 0) (v 1)) -
    a * metricRicci (shrinkingCylinderMetric s hs) x (vec2 (v 0) (v 1)) = _
  rw [cylinderLevelFamily_apply, cylinderLevelFamily_apply, metricRicci_apply,
    metricRicciAt_apply_eq_ricciTensor, ← hmetric, ricciTensor_pullbackMetricCross,
    ricciTensor_scaleMetric]
  change _ = c⁻¹ * (A (c*(s-Tend)) (Ψ x) (vec2 _ _) -
    (c*a) * metricRicci (G (c*(s-Tend))) (Ψ x) (vec2 _ _))
  rw [metricRicci_apply, metricRicciAt_apply_eq_ricciTensor]
  field_simp

/-- **The norm of the slice minus a multiple of the Ricci tensor.** -/
theorem cylinderLevelFamily_ricci_norm (Ψ : Cyl ≃ₘ⟮Ic, model 3⟯ N)
    (G : ℝ → SmoothRiemannianMetric (model 3) N)
    (A : ℝ → Tensor0SField (I := model 3) (M := N) (n := ∞) 2) {c Tend s : ℝ} (hc : 0 < c)
    (hs : s < 1)
    (hmetric : Diffeomorph.pullbackMetricCross
      (scaleMetric c⁻¹ (inv_pos.mpr hc) (G (c*(s-Tend)))) Ψ = shrinkingCylinderMetric s hs)
    (a : ℝ) (x : Cyl) :
    Real.sqrt (normSq0S (shrinkingCylinderMetric s hs) x 2
        (cylinderLevelFamily Ψ c Tend A s x -
          a • metricRicci (shrinkingCylinderMetric s hs) x)) =
      metricTensorNorm (G (c*(s-Tend)))
        (A (c*(s-Tend)) - (c*a) • metricRicci (G (c*(s-Tend)))) (Ψ x) := by
  have h1 := cylinderLevelFamily_norm Ψ G (fun t => A t - (c*a) • metricRicci (G t)) hc hs
    hmetric x
  rw [← cylinderLevelFamily_sub_ricci Ψ G A hc hs hmetric a] at h1
  exact h1

/-- **A bound for the slice error on the central sphere bounds the norm of the limit minus
the multiple of the Ricci tensor at every point.** -/
theorem limit_ricci_norm_le_of_sliceError (Ψ : Cyl ≃ₘ⟮Ic, model 3⟯ N)
    (G : ℝ → SmoothRiemannianMetric (model 3) N)
    (A : ℝ → Tensor0SField (I := model 3) (M := N) (n := ∞) 2) {c Tend s : ℝ} (hc : 0 < c)
    (hs : s < 1)
    (hmetric : Diffeomorph.pullbackMetricCross
      (scaleMetric c⁻¹ (inv_pos.mpr hc) (G (c*(s-Tend)))) Ψ = shrinkingCylinderMetric s hs)
    (hinv : HeightInvariant (cylinderLevelFamily Ψ c Tend A s))
    (hsym : SymmetricSlice (cylinderLevelFamily Ψ c Tend A s)) {a M₀ : ℝ}
    (hM : ∀ θ : S, cylinderSliceError (cylinderLevelFamily Ψ c Tend A) s hs a θ ≤ M₀)
    (X : N) :
    metricTensorNorm (G (c*(s-Tend)))
      (A (c*(s-Tend)) - (c*a) • metricRicci (G (c*(s-Tend)))) X ≤ M₀ := by
  have h1 := cylinderLevelFamily_ricci_norm Ψ G A hc hs hmetric a (Ψ.symm X)
  rw [Ψ.apply_symm_apply] at h1
  rw [← h1, cylinder_ricci_normSq_height s hs _ hinv hsym a (Ψ.symm X)]
  exact hM (Ψ.symm X).1

end BryantVerification.CylinderTensor
