import BryantSymmetry.LocalConnectionRegularity

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open BryantVerification.UpstreamAdapter
set_option maxHeartbeats 2400000
set_option synthInstance.maxHeartbeats 200000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

def localHessianPrincipal (u : Model 3 → Model 3) (v w y : Model 3) : Model 3 :=
  fderiv ℝ (fun z => fderiv ℝ u z w) y v

def localHessianZeroth (Γ : Model 3 → Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3)
    (v w y : Model 3) : Model 3 →L[ℝ] Model 3 :=
  (fderiv ℝ Γ y v) w + (Γ y v).comp (Γ y w) - Γ y (Γ y v w)

theorem localConnectionForm_derivative_apply
    (Γ : Model 3 → Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3)
    (v w y : Model 3) (hΓ : DifferentiableAt ℝ Γ y) :
    fderiv ℝ (fun z => Γ z w) y v = (fderiv ℝ Γ y v) w := by
  rw [fderiv_clm_apply hΓ (differentiableAt_const w)]
  simp only [fderiv_fun_const, Pi.zero_apply, ContinuousLinearMap.comp_zero,
    zero_add, ContinuousLinearMap.flip_apply]

theorem localCovariantHessian_expand
    (Γ : Model 3 → Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3)
    (u : Model 3 → Model 3) (v w y : Model 3)
    (hu : DifferentiableAt ℝ u y)
    (hd : DifferentiableAt ℝ (fun z => fderiv ℝ u z w) y)
    (hΓ : DifferentiableAt ℝ Γ y) :
    localCovariantHessian Γ u v w y =
      localHessianPrincipal u v w y + Γ y w (fderiv ℝ u y v) +
        Γ y v (fderiv ℝ u y w) - fderiv ℝ u y (Γ y v w) + localHessianZeroth Γ v w y (u y) := by
  have hΓw := hΓ.clm_apply (differentiableAt_const (c := w))
  unfold localCovariantHessian localCovariantPartial
  rw [fderiv_fun_add hd (hΓw.clm_apply hu), fderiv_clm_apply hΓw hu]
  simp only [add_apply, ContinuousLinearMap.comp_apply,
    ContinuousLinearMap.flip_apply, map_add, localHessianPrincipal, localHessianZeroth,
    sub_apply, localConnectionForm_derivative_apply Γ v w y hΓ]
  abel

end BryantVerification.VectorTransport
