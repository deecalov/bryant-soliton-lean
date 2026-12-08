import BryantSymmetry.LocalCovariantPartial

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open BryantVerification.UpstreamAdapter
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))

def localCovariantHessian (Γ : Model 3 → Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3)
    (u : Model 3 → Model 3) (v w y : Model 3) : Model 3 :=
  fderiv ℝ (localCovariantPartial Γ u w) y v + Γ y v (localCovariantPartial Γ u w y) -
    localCovariantPartial Γ u (Γ y v w) y

theorem local_leviCivita_hessian_coordinates (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (σ : ∀ x : M, TangentSpace (model 3) x)
    (hσ : ContMDiff (model 3) (model 3).tangent ∞ (T% σ)) {x : M}
    (hx : x ∈ chartLeviCivitaGoodSet (I := model 3) α) (v w : Model 3) :
    trivToE (model 3) α x
      ((LeviCivita g).hessian (LeviCivita g) σ x
        (trivFromE (model 3) α x v) (trivFromE (model 3) α x w)) =
      localCovariantHessian (localConnectionForm g α) (localVectorCoordinates α σ)
        v w (extChartAt (model 3) α x) := by
  have hb := chartLeviCivitaGoodSet_mem_baseSet hx
  have hs := chartLeviCivitaGoodSet_mem_extChartAt_source hx
  have hc : CovariantDerivative.ContMDiffCovariantDerivative (LeviCivita g) ∞ := by
    simpa [LeviCivita] using leviCivitaConnectionOfMetric_contMDiffCovariantDerivative g
  have hσ2 : ContMDiffAt (model 3) (model 3).tangent 2 (T% σ) x :=
    (hσ x).of_le (by decide)
  have hY := (localCoordinateFrame_smoothAt α w hb).mdifferentiableAt (by simp)
  have hh := (LeviCivita g).hessian_apply_of_contMDiffAt hc (LeviCivita g) hσ2 hY
    (trivFromE (model 3) α x v)
  change (LeviCivita g).hessian (LeviCivita g) σ x
      (trivFromE (model 3) α x v) (trivFromE (model 3) α x w) =
    LeviCivita g (localCovariantField g α w σ) x (trivFromE (model 3) α x v) -
      LeviCivita g σ x
        (LeviCivita g (localCoordinateFrame α w) x (trivFromE (model 3) α x v)) at hh
  have he := localCovariantField_coordinates_eventually g α σ hσ w hs
  have hfirst := local_leviCivita_coordinates g α (localCovariantField g α w σ) hx
    ((localCovariantField_smoothAt g α σ hσ w hb).mdifferentiableAt (by simp))
    (trivFromE (model 3) α x v)
  rw [trivToE_trivFromE (model 3) α hb, he.fderiv_eq, he.eq_of_nhds] at hfirst
  have hsecond := local_leviCivita_coordinates g α σ hx
    ((hσ x).mdifferentiableAt (by simp))
    (LeviCivita g (localCoordinateFrame α w) x (trivFromE (model 3) α x v))
  rw [localCoordinateFrame_covariant g α hx v w] at hsecond
  rw [hh, map_sub]
  exact congrArg₂ (fun a b : Model 3 => a-b) hfirst hsecond

end BryantVerification.VectorTransport
