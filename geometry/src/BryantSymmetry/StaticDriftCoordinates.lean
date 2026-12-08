import BryantSymmetry.CanonicalGeometricPDE
import BryantSymmetry.VectorDriftSmooth

/-! The actual vector drift in a fixed chart is a scalar-principal elliptic system.
The gradient drift is included in the first and zeroth order coefficients. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators

namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open BryantVerification.UpstreamAdapter BryantVerification.Killing BryantVerification.Symmetry
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E" => Model 3
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ

def driftFirstCoefficient (a : M3) (Γ : E →L[ℝ] E →L[ℝ] E) (Z : E)
    (j : Fin 3) : E →L[ℝ] E :=
  canonicalConnectionFirst a Γ j + Z j • ContinuousLinearMap.id ℝ E

def driftZeroCoefficient (a : M3) (Γ : E → E →L[ℝ] E →L[ℝ] E)
    (Z y : E) : E →L[ℝ] E := canonicalConnectionZero a Γ 0 y + Γ y Z

def canonicalDriftOperator (a : M3) (Γ : E → E →L[ℝ] E →L[ℝ] E)
    (Z : E) (u : E → E) (y : E) : E :=
  (∑ i, ∑ j, a i j • localHessianPrincipal u (localModelBasis i) (localModelBasis j) y) +
    (∑ j, driftFirstCoefficient a (Γ y) Z j (fderiv ℝ u y (localModelBasis j))) +
    driftZeroCoefficient a Γ Z y (u y)

theorem canonicalDriftOperator_eq (a : M3) (Γ : E → E →L[ℝ] E →L[ℝ] E)
    (Z : E) (u : E → E) (y : E) :
    canonicalDriftOperator a Γ Z u y = canonicalVectorOperator a Γ 0 u y +
      fderiv ℝ u y Z + Γ y Z (u y) := by
  unfold canonicalDriftOperator canonicalVectorOperator driftFirstCoefficient driftZeroCoefficient
  simp only [add_apply, smul_apply, ContinuousLinearMap.id_apply, Finset.sum_add_distrib]
  rw [← local_clm_basis_expand (fderiv ℝ u y) Z]
  abel

variable {M : Type*} [TopologicalSpace M] [ChartedSpace E M]
  [IsManifold (model 3) ∞ M] [T2Space M]
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup E)
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ E)

/-- The rough Laplacian in the chart is the canonical operator with zero endomorphism. -/
theorem local_roughLaplacian_canonical (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (W : SmoothVectorField M) {y : E} (hy : y ∈ (extChartAt (model 3) α).target) :
    localVectorCoordinates α (fun x => rawBundleConnLap g (LeviCivita g) W x) y =
      canonicalVectorOperator (localMetricMatrix g α y)⁻¹ (localConnectionForm g α) 0
        (localVectorCoordinates α W) y := by
  let x := (extChartAt (model 3) α).symm y
  have hx := (mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source (I := model 3) α x).mpr
    ((extChartAt (model 3) α).map_target hy)
  have he : extChartAt (model 3) α x = y := (extChartAt (model 3) α).right_inv hy
  have hL := local_roughLaplacian_coordinates g α W W.contMDiff hx
  rw [he] at hL
  have ht := connectionVectorOperator_eq_trace (localConnectionForm g α)
    (localMetricFrameCoordinates g α y) 0 (localVectorCoordinates α W) y
    (localVectorCoordinates_smoothAt α W W.contMDiff hy)
    ((localConnectionForm_smoothAt g α hy).differentiableAt (by simp))
  rw [connectionVectorOperator_eq_canonical, local_principal_eq_inverse_metric g α hy] at ht
  simp only [zero_apply, add_zero] at ht
  exact hL.trans ht.symm

/-- **The true geometric drift equals the scalar-principal chart system.** -/
theorem local_vectorDrift_coordinates (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3,M;ℝ⟯) (α : M) (W : SmoothVectorField M) {y : E}
    (hy : y ∈ (extChartAt (model 3) α).target) :
    localVectorCoordinates α (vectorDrift g f W) y =
      canonicalDriftOperator (localMetricMatrix g α y)⁻¹ (localConnectionForm g α)
        (localVectorCoordinates α (potentialGradientSection g f) y)
        (localVectorCoordinates α W) y := by
  let x := (extChartAt (model 3) α).symm y
  have hx := (mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source (I := model 3) α x).mpr
    ((extChartAt (model 3) α).map_target hy)
  have he : extChartAt (model 3) α x = y := (extChartAt (model 3) α).right_inv hy
  have hD := local_leviCivita_coordinates g α W hx W.mdifferentiableAt
    (gradFun g (paperPotential f) x)
  rw [he] at hD
  have hL := local_roughLaplacian_canonical g α W hy
  rw [canonicalDriftOperator_eq]
  change trivToE (model 3) α x (rawBundleConnLap g (LeviCivita g) W x +
      LeviCivita g W x (gradFun g (paperPotential f) x)) = _
  rw [map_add, add_assoc]
  exact congrArg₂ (fun a b : E => a+b) hL hD

/-- The zero drift equation implies the chart system on every open set where it holds. -/
theorem canonicalDriftOperator_eq_zero_of_vectorDrift (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3,M;ℝ⟯) (α : M) (W : SmoothVectorField M) {y : E}
    (hy : y ∈ (extChartAt (model 3) α).target)
    (hW : vectorDrift g f W ((extChartAt (model 3) α).symm y) = 0) :
    canonicalDriftOperator (localMetricMatrix g α y)⁻¹ (localConnectionForm g α)
      (localVectorCoordinates α (potentialGradientSection g f) y)
      (localVectorCoordinates α W) y = 0 := by
  rw [← local_vectorDrift_coordinates g f α W hy]
  change trivToE (model 3) α _ (vectorDrift g f W _) = 0
  rw [hW, map_zero]

end BryantVerification.VectorTransport
