import Mathlib.Geometry.Manifold.MFDeriv.FDeriv

/-! # Actual manifold derivatives along a vector-space curve -/

namespace BryantVerification

open Manifold
open scoped Manifold

set_option backward.isDefEq.respectTransparency false

variable {E E' H M : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [NormedAddCommGroup E'] [NormedSpace ℝ E'] [TopologicalSpace H]
  {I : ModelWithCorners ℝ E' H} [TopologicalSpace M] [ChartedSpace H M]

theorem mfderiv_comp_curve_apply_one {F : E → M} {γ : ℝ → E} {t : ℝ} {v : E}
    (hF : MDifferentiableAt 𝓘(ℝ, E) I F (γ t)) (hγ : HasDerivAt γ v t) :
    mfderiv 𝓘(ℝ, ℝ) I (fun r => F (γ r)) t (1 : ℝ) = mfderiv 𝓘(ℝ, E) I F (γ t) v := by
  have hm : mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, E) γ t (1 : ℝ) = v := by
    simpa only [mfderiv_eq_fderiv, ContinuousLinearMap.toSpanSingleton_apply, one_smul] using!
      congrArg (fun L : ℝ →L[ℝ] E => L 1) hγ.hasFDerivAt.fderiv
  have hc := mfderiv_comp_apply t hF hγ.differentiableAt.mdifferentiableAt (1 : ℝ)
  rw [hm] at hc
  simpa only [Function.comp_def] using! hc

end BryantVerification
