import BryantSymmetry.StaticDriftCoordinates
import BryantSymmetry.StaticClassicalSystem
import BryantSymmetry.RealComplexSystemAlgebra

/-! The fixed, centered Euclidean chart version of the genuine vector drift equation. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Set Filter Bundle Manifold
open scoped Topology ContDiff Manifold

namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open BryantVerification.UpstreamAdapter BryantVerification.Killing BryantVerification.ParabolicLp
open BryantVerification.EllipticSystem
local notation "E" => Model 3
local notation "E3" => EuclideanSpace ℝ (Fin 3)
set_option maxHeartbeats 1600000
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

def centeredModelCoordinates (c : E) (x : E3) : E :=
  c + euclideanModelCoordinates (EuclideanSpace.basisFun (Fin 3) ℝ) x

def centeredComponent (c : E) (u : E → E) (k : Fin 3) (x : E3) : ℝ :=
  u (centeredModelCoordinates c x) k

theorem centeredModelCoordinates_contDiff (c : E) : ContDiff ℝ ∞ (centeredModelCoordinates c) :=
  contDiff_const.add (euclideanModelCoordinates (EuclideanSpace.basisFun (Fin 3) ℝ)).contDiff

theorem centeredComponent_first (c : E) (u : E → E) (k i : Fin 3) (x : E3)
    (hu : DifferentiableAt ℝ u (centeredModelCoordinates c x)) :
    fderiv ℝ (centeredComponent c u k) x (EuclideanSpace.single i 1) =
      fderiv ℝ u (centeredModelCoordinates c x) (localModelBasis i) k := by
  let L := euclideanModelCoordinates (EuclideanSpace.basisFun (Fin 3) ℝ)
  have h := ((ContinuousLinearMap.proj k : E →L[ℝ] ℝ).hasFDerivAt.comp _ hu.hasFDerivAt).comp x
    (L.hasFDerivAt.const_add c)
  rw [show fderiv ℝ (centeredComponent c u k) x =
    ((ContinuousLinearMap.proj k : E →L[ℝ] ℝ).comp (fderiv ℝ u (centeredModelCoordinates c x))).comp
      L.toContinuousLinearMap from h.fderiv]
  change fderiv ℝ u (centeredModelCoordinates c x) (L (EuclideanSpace.single i 1)) k = _
  have hb : L (EuclideanSpace.single i 1) = localModelBasis i := by
    simpa only [EuclideanSpace.basisFun_apply] using
      euclideanModelCoordinates_basis (EuclideanSpace.basisFun (Fin 3) ℝ) i
  rw [hb]

theorem centeredComponent_second (c : E) (u : E → E) (k i j : Fin 3) (x : E3)
    (hu : ContDiffAt ℝ ∞ u (centeredModelCoordinates c x)) :
    fderiv ℝ (fun y => fderiv ℝ (centeredComponent c u k) y (EuclideanSpace.single j 1)) x
      (EuclideanSpace.single i 1) =
        localHessianPrincipal u (localModelBasis i) (localModelBasis j) (centeredModelCoordinates c x) k := by
  have he : ∀ᶠ y in 𝓝 (centeredModelCoordinates c x), DifferentiableAt ℝ u y := by
    filter_upwards [(hu.of_le (by decide : (1 : WithTop ℕ∞) ≤ ∞)).eventually (by decide)] with y hy
    exact hy.differentiableAt (by decide)
  have hfirst : (fun y => fderiv ℝ (centeredComponent c u k) y (EuclideanSpace.single j 1))
      =ᶠ[𝓝 x] centeredComponent c (fun y => fderiv ℝ u y (localModelBasis j)) k := by
    filter_upwards [((centeredModelCoordinates_contDiff c).continuous.continuousAt.tendsto).eventually he]
      with y hy
    exact centeredComponent_first c u k j y hy
  rw [hfirst.fderiv_eq]
  exact centeredComponent_first c (fun y => fderiv ℝ u y (localModelBasis j)) k i x
    (((hu.fderiv_right (m := 1) (by decide)).clm_apply contDiffAt_const).differentiableAt (by decide))

theorem model_matrix_action_real (L : E →L[ℝ] E) (v : E) (k : Fin 3) :
    (L v) k = ∑ l, L (localModelBasis l) k * v l := by
  rw [local_clm_basis_expand L v]
  simp only [Finset.sum_apply, Pi.smul_apply, smul_eq_mul, mul_comm]

/-- The scalar system under the actual change from the Euclidean norm to the manifold model. -/
theorem centered_nondivergenceSystem (c : E)
    (a : E → Matrix (Fin 3) (Fin 3) ℝ) (B : E → Fin 3 → E →L[ℝ] E) (C : E → E →L[ℝ] E)
    (u : E → E) (k : Fin 3) (x : E3) (hu : ContDiffAt ℝ ∞ u (centeredModelCoordinates c x)) :
    nondivergenceSystem (fun x => a (centeredModelCoordinates c x))
      (fun k l i x => B (centeredModelCoordinates c x) i (localModelBasis l) k)
      (fun k l x => C (centeredModelCoordinates c x) (localModelBasis l) k)
      (centeredComponent c u) k x =
      ((∑ i, ∑ j, a (centeredModelCoordinates c x) i j •
          localHessianPrincipal u (localModelBasis i) (localModelBasis j) (centeredModelCoordinates c x)) +
        (∑ i, B (centeredModelCoordinates c x) i
          (fderiv ℝ u (centeredModelCoordinates c x) (localModelBasis i))) +
        C (centeredModelCoordinates c x) (u (centeredModelCoordinates c x))) k := by
  have hB (i : Fin 3) := model_matrix_action_real (B (centeredModelCoordinates c x) i)
    (fderiv ℝ u (centeredModelCoordinates c x) (localModelBasis i)) k
  have hC := model_matrix_action_real (C (centeredModelCoordinates c x))
    (u (centeredModelCoordinates c x)) k
  unfold nondivergenceSystem classicalSource
  simp only [centeredComponent_second c u k _ _ x hu,
    fun i l => centeredComponent_first c u l i x (hu.differentiableAt (by simp)),
    Pi.add_apply, Finset.sum_apply, Pi.smul_apply, smul_eq_mul,
    hB, hC, centeredComponent]
  rw [Finset.sum_comm (f := fun l i =>
    B (centeredModelCoordinates c x) i (localModelBasis l) k *
      fderiv ℝ u (centeredModelCoordinates c x) (localModelBasis i) l)]
  ring

variable {M : Type*} [TopologicalSpace M] [ChartedSpace E M]
  [IsManifold (model 3) ∞ M] [T2Space M]

def driftEuclideanPrincipal (g : SmoothRiemannianMetric (model 3) M) (α : M) (c : E) (x : E3) :=
  (localMetricMatrix g α (centeredModelCoordinates c x))⁻¹

def driftEuclideanFirst (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3,M;ℝ⟯) (α : M) (c : E) (k l i : Fin 3) (x : E3) : ℝ :=
  driftFirstCoefficient (driftEuclideanPrincipal g α c x) (localConnectionForm g α (centeredModelCoordinates c x))
    (localVectorCoordinates α (potentialGradientSection g f) (centeredModelCoordinates c x)) i (localModelBasis l) k

def driftEuclideanZero (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3,M;ℝ⟯) (α : M) (c : E) (k l : Fin 3) (x : E3) : ℝ :=
  driftZeroCoefficient (driftEuclideanPrincipal g α c x) (localConnectionForm g α)
    (localVectorCoordinates α (potentialGradientSection g f) (centeredModelCoordinates c x))
    (centeredModelCoordinates c x) (localModelBasis l) k

/-- **The genuine vector drift is the Euclidean scalar-principal elliptic system.** -/
theorem driftEuclideanSystem_eq (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3,M;ℝ⟯) (α : M) (c : E) (W : SmoothVectorField M) (k : Fin 3) (x : E3)
    (hy : centeredModelCoordinates c x ∈ (extChartAt (model 3) α).target) :
    nondivergenceSystem (driftEuclideanPrincipal g α c) (driftEuclideanFirst g f α c)
      (driftEuclideanZero g f α c) (centeredComponent c (localVectorCoordinates α W)) k x =
        localVectorCoordinates α (vectorDrift g f W) (centeredModelCoordinates c x) k := by
  rw [local_vectorDrift_coordinates g f α W hy]
  exact centered_nondivergenceSystem c (fun y => (localMetricMatrix g α y)⁻¹)
    (fun y => driftFirstCoefficient (localMetricMatrix g α y)⁻¹ (localConnectionForm g α y)
      (localVectorCoordinates α (potentialGradientSection g f) y))
    (fun y => driftZeroCoefficient (localMetricMatrix g α y)⁻¹ (localConnectionForm g α)
      (localVectorCoordinates α (potentialGradientSection g f) y) y)
    (localVectorCoordinates α W) k x (localVectorCoordinates_smoothAt α W W.contMDiff hy)

end BryantVerification.VectorTransport
