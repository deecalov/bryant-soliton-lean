import BryantSymmetry.ComplexCoordinateDifferentiation

noncomputable section
set_option autoImplicit false
open Filter
open scoped Topology ContDiff
namespace BryantVerification.ParabolicLp
open BryantVerification.UpstreamAdapter BryantVerification.VectorTransport
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
local notation "D3" => ℝ × Model 3

theorem joint_space_derivative (u : D3 → Model 3) (p : D3) (v : Model 3)
    (hu : DifferentiableAt ℝ u p) :
    fderiv ℝ (fun y => u (p.1,y)) p.2 v = fderiv ℝ u p (0,v) := by
  have hp : HasFDerivAt (fun y : Model 3 => (p.1,y))
      ((0 : Model 3 →L[ℝ] ℝ).prod (ContinuousLinearMap.id ℝ (Model 3))) p.2 :=
    (hasFDerivAt_const p.1 p.2).prodMk (hasFDerivAt_id p.2)
  have hh := hu.hasFDerivAt.comp p.2 hp
  rw [show fderiv ℝ (fun y => u (p.1,y)) p.2 =
      (fderiv ℝ u p).comp ((0 : Model 3 →L[ℝ] ℝ).prod (ContinuousLinearMap.id ℝ (Model 3))) from hh.fderiv]
  rfl

theorem joint_time_hasDerivAt (u : D3 → Model 3) (p : D3)
    (hu : DifferentiableAt ℝ u p) :
    HasDerivAt (fun t => u (t,p.2)) (fderiv ℝ u p (1,0)) p.1 := by
  exact hu.hasFDerivAt.comp_hasDerivAt p.1
    ((hasDerivAt_id p.1).prodMk (hasDerivAt_const p.1 p.2))

theorem joint_space_second_derivative (u : D3 → Model 3) (p : D3) (i j : Fin 3)
    (hu : ContDiffAt ℝ ∞ u p) :
    fderiv ℝ (realJointSpaceDerivative u j) p (0,localModelBasis i) =
      localHessianPrincipal (fun y => u (p.1,y)) (localModelBasis i) (localModelBasis j) p.2 := by
  have he : ∀ᶠ q in 𝓝 p, DifferentiableAt ℝ u q := by
    filter_upwards [(hu.of_le (by decide : (1 : WithTop ℕ∞) ≤ ∞)).eventually (by decide)] with q hq
    exact hq.differentiableAt (by decide)
  have hc : ContinuousAt (fun y : Model 3 => (p.1,y)) p.2 := continuousAt_const.prodMk continuousAt_id
  have hg : (fun y => realJointSpaceDerivative u j (p.1,y)) =ᶠ[𝓝 p.2]
      (fun y => fderiv ℝ (fun w => u (p.1,w)) y (localModelBasis j)) := by
    filter_upwards [hc.tendsto.eventually he] with y hy
    exact (joint_space_derivative u (p.1,y) (localModelBasis j) hy).symm
  have hd : DifferentiableAt ℝ (realJointSpaceDerivative u j) p :=
    ((hu.fderiv_right (m := 1) (by decide)).clm_apply contDiffAt_const).differentiableAt (by decide)
  rw [← joint_space_derivative (realJointSpaceDerivative u j) p _ hd, hg.fderiv_eq]
  rfl

end BryantVerification.ParabolicLp
