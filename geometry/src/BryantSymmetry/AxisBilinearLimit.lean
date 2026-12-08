import BryantSymmetry.AxisLimitAlgebra
import Mathlib.Analysis.Normed.Operator.BoundedLinearMaps

noncomputable section
set_option autoImplicit false
open Filter
open scoped Topology
namespace BryantVerification.CylinderGradient

theorem linear_eval_tendsto {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    [NormedAddCommGroup F] [NormedSpace ℝ F]
    {B : ℕ → E →L[ℝ] F} {Z : ℕ → E} {b : E →L[ℝ] F} {z : E}
    (hB : Tendsto B atTop (𝓝 b)) (hZ : Tendsto Z atTop (𝓝 z)) :
    Tendsto (fun n => B n (Z n)) atTop (𝓝 (b z)) := by
  have hc : Continuous (fun p : (E →L[ℝ] F) × E => p.1 p.2) :=
    continuous_fst.clm_apply continuous_snd
  exact (hc.tendsto (b,z)).comp (hB.prodMk_nhds hZ)

theorem bilinear_eval_tendsto {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {B : ℕ → E →L[ℝ] E →L[ℝ] ℝ} {Z : ℕ → E} {b : E →L[ℝ] E →L[ℝ] ℝ} {z : E}
    (hB : Tendsto B atTop (𝓝 b)) (hZ : Tendsto Z atTop (𝓝 z)) :
    Tendsto (fun n => B n (Z n) (Z n)) atTop (𝓝 (b z z)) :=
  linear_eval_tendsto (linear_eval_tendsto hB hZ) hZ

/-- Norm-convergence of the genuine forms and vectors supplies the contractions;
positive length and the Ricci-null condition are conclusions. -/
theorem axis_bilinear_limits {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {G H : ℕ → E →L[ℝ] E →L[ℝ] ℝ} {Z : ℕ → E}
    {g h : E →L[ℝ] E →L[ℝ] ℝ} {z : E} {r s : ℕ → ℝ} {sLim C η : ℝ}
    (hG : Tendsto G atTop (𝓝 g)) (hH : Tendsto H atTop (𝓝 h))
    (hZ : Tendsto Z atTop (𝓝 z)) (hr : Tendsto r atTop atTop)
    (hs : Tendsto s atTop (𝓝 sLim))
    (he : ∀ n, G n (Z n) (Z n)+(r n)⁻¹*s n=C)
    (hR : ∀ n, 2*H n (Z n) (Z n) ≤ η/r n*(s n)^2) :
    g z z=C ∧ h z z ≤ 0 :=
  axis_scalar_limits hr hs (bilinear_eval_tendsto hG hZ) (bilinear_eval_tendsto hH hZ) he hR

end BryantVerification.CylinderGradient
