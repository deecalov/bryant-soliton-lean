import BryantSymmetry.LocalHessianExpansion

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open BryantVerification.UpstreamAdapter
set_option maxHeartbeats 2400000
set_option synthInstance.maxHeartbeats 200000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))

def localMetricFrameCoordinates (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (y : Model 3) (i : Fin (Module.finrank ℝ (Model 3))) : Model 3 :=
  let x := (extChartAt (model 3) α).symm y
  trivToE (model 3) α x (smoothOrthoFrame (I := model 3) g x i x)

def localConnectionLaplacian
    (Γ : Model 3 → Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3)
    (A : Model 3 → Fin (Module.finrank ℝ (Model 3)) → Model 3)
    (u : Model 3 → Model 3) (y : Model 3) : Model 3 :=
  ∑ i, localCovariantHessian Γ u (A y i) (A y i) y

theorem local_roughLaplacian_coordinates (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (σ : ∀ x : M, TangentSpace (model 3) x)
    (hσ : ContMDiff (model 3) (model 3).tangent ∞ (T% σ)) {x : M}
    (hx : x ∈ chartLeviCivitaGoodSet (I := model 3) α) :
    trivToE (model 3) α x (rawBundleConnLap g (LeviCivita g) σ x) =
      localConnectionLaplacian (localConnectionForm g α) (localMetricFrameCoordinates g α)
        (localVectorCoordinates α σ) (extChartAt (model 3) α x) := by
  have hb := chartLeviCivitaGoodSet_mem_baseSet hx
  have hs := chartLeviCivitaGoodSet_mem_extChartAt_source hx
  have hc : CovariantDerivative.ContMDiffCovariantDerivative (LeviCivita g) ∞ := by
    simpa [LeviCivita] using leviCivitaConnectionOfMetric_contMDiffCovariantDerivative g
  rw [rawBundleConnLap_eq_sum_hessian_of_contMDiffAt g (LeviCivita g) hc
    ((hσ x).of_le (by decide)), map_sum]
  unfold localConnectionLaplacian
  apply Finset.sum_congr rfl
  intro i hi
  have hh := local_leviCivita_hessian_coordinates g α σ hσ hx
    (trivToE (model 3) α x (smoothOrthoFrame (I := model 3) g x i x))
    (trivToE (model 3) α x (smoothOrthoFrame (I := model 3) g x i x))
  rw [trivFromE_trivToE (model 3) α hb] at hh
  dsimp only [localMetricFrameCoordinates]
  rw [(extChartAt (model 3) α).left_inv hs]
  exact hh

theorem localConnectionLaplacian_expand
    (Γ : Model 3 → Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3)
    (A : Model 3 → Fin (Module.finrank ℝ (Model 3)) → Model 3)
    (u : Model 3 → Model 3) (y : Model 3)
    (hu : ContDiffAt ℝ ∞ u y) (hΓ : DifferentiableAt ℝ Γ y) :
    localConnectionLaplacian Γ A u y =
      ∑ i, (localHessianPrincipal u (A y i) (A y i) y +
        Γ y (A y i) (fderiv ℝ u y (A y i)) +
        Γ y (A y i) (fderiv ℝ u y (A y i)) -
        fderiv ℝ u y (Γ y (A y i) (A y i)) +
        localHessianZeroth Γ (A y i) (A y i) y (u y)) := by
  apply Finset.sum_congr rfl
  intro i hi
  apply localCovariantHessian_expand Γ u _ _ y (hu.differentiableAt (by simp)) _ hΓ
  exact ((hu.fderiv_right (m := 1) (by decide)).clm_apply contDiffAt_const).differentiableAt (by norm_num)

end BryantVerification.VectorTransport
