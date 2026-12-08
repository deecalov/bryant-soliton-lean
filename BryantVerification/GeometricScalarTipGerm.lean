import BryantVerification.GeometricScalarProfile
import BryantVerification.ScalarSmoothTip
import BryantVerification.SmoothLocalExtension
import Mathlib.Analysis.Calculus.InverseFunctionTheorem.ContDiff

/-! # Regularity of the actual area profile at the tip -/

namespace BryantVerification

open Set Filter CartesianChart
open scoped Topology ContDiff

set_option backward.isDefEq.respectTransparency false

/-- A fourth-order representative on the physical half-line. Its existence
will be derived from ordinary smooth geometry, rather than requested there. -/
def HasSmoothRadialRepresentative (A : ℝ → ℝ) : Prop :=
  ∃ K : ℝ → ℝ, ContDiff ℝ 4 K ∧ (∀ s, 0 < K s) ∧ EqOn K A (Ici 0)

namespace GeometricSolitonCompetitor

variable {N : ℕ} (c : GeometricSolitonCompetitor N)

theorem scalarHeight_smooth_tip_representative {A : ℝ → ℝ}
    (hA : ContDiff ℝ 4 A) (hpos : ∀ s, 0 < A s)
    (hEq : EqOn A c.A (Ici 0)) :
    ∃ H : ℝ → ℝ, ContDiff ℝ 3 H ∧ H =ᶠ[𝓝[≥] (0 : ℝ)] c.scalarHeight := by
  have hA0 : A 0 = 1 := (hEq (by simp)).trans c.A_zero
  let X : ℝ → ℝ := fun s => s * A s
  have hX0 : X 0 = 0 := by simp [X]
  have hX : ContDiffAt ℝ 4 X 0 := (contDiff_id.mul hA).contDiffAt
  have hdX : HasDerivAt X 1 0 := by
    have hd := (hasDerivAt_id (0 : ℝ)).mul (hA.differentiable (by norm_num) 0).hasDerivAt
    simpa only [Pi.mul_apply, id_eq, hA0, one_mul, zero_mul, add_zero] using! hd
  have hfd : HasFDerivAt X (ContinuousLinearEquiv.refl ℝ ℝ : ℝ →L[ℝ] ℝ) 0 := by
    convert! hdX.hasFDerivAt using 1
    ext
    simp
  let I := hX.localInverse hfd (by norm_num)
  have hI : ContDiffAt ℝ 4 I 0 := by
    simpa only [hX0] using hX.to_localInverse hfd (by norm_num)
  have hI0 : I 0 = 0 := by
    simpa only [hX0] using hX.localInverse_apply_image hfd (by norm_num)
  have hleft : ∀ᶠ s in 𝓝 (0 : ℝ), I (X s) = s :=
    (hX.hasStrictFDerivAt' hfd (by norm_num)).eventually_left_inverse
  have hinv : Tendsto (areaInverse (radialArea c.A)) (𝓝[≥] (0 : ℝ)) (𝓝 0) := by
    have hc := c.areaCoordinate.inverse_continuousOn 0 (by simp)
    simpa only [ContinuousWithinAt, c.areaCoordinate.inverse_zero] using hc
  have hIeq : I =ᶠ[𝓝[≥] (0 : ℝ)] areaInverse (radialArea c.A) := by
    filter_upwards [hinv.eventually hleft, self_mem_nhdsWithin] with ξ hξ hξ0
    have hs := c.areaCoordinate.inverse_nonneg hξ0
    have hXeq : X (areaInverse (radialArea c.A) ξ) = ξ := by
      dsimp [X]
      rw [hEq hs]
      exact c.areaCoordinate.right_inv hξ0
    rwa [hXeq] at hξ
  let P := radialProfile A (deriv A)
  have hP : ContDiff ℝ 3 P := by
    have hA3 : ContDiff ℝ 3 A := hA.of_le (by norm_num)
    have hA1 : ContDiff ℝ 3 (deriv A) := hA.deriv'
    unfold P radialProfile radialAreaSlope
    exact ((hA3.add (contDiff_id.mul hA1)).pow 2).div hA3 (fun s => (hpos s).ne')
  have hPactual (s : ℝ) (hs : 0 ≤ s) : P s = radialProfile c.A c.A1 s := by
    rcases eq_or_lt_of_le hs with rfl | hs
    · simp [P, radialProfile, radialAreaSlope, hA0, c.A_zero]
    · have hd : deriv A s = c.A1 s :=
        ((c.coefficients.hAd s).congr_of_eventuallyEq
          (hEq.eventuallyEq_of_mem (Ici_mem_nhds hs))).deriv
      simp only [P, radialProfile, radialAreaSlope, hEq hs.le, hd]
  have hPI : ContDiffAt ℝ 3 (fun ξ => P (I ξ)) 0 :=
    hP.contDiffAt.comp 0 (hI.of_le (by norm_num))
  obtain ⟨H, hH, hHeq⟩ := exists_contDiff_germ 3 hPI
  refine ⟨H, hH, ?_⟩
  filter_upwards [hHeq.filter_mono nhdsWithin_le_nhds, hIeq, self_mem_nhdsWithin]
    with ξ hHξ hIξ hξ
  rw [hHξ, hIξ]
  exact hPactual _ (c.areaCoordinate.inverse_nonneg hξ)

theorem scalarTipGerm_of_smooth_representative {A : ℝ → ℝ}
    (hA : ContDiff ℝ 4 A) (hpos : ∀ s, 0 < A s)
    (hEq : EqOn A c.A (Ici 0)) :
    ClassicalScalarTipGerm (N : ℝ) c.scalarHeight (normalizedTipSlope (N : ℝ)) := by
  obtain ⟨H, hH, hHeq⟩ := c.scalarHeight_smooth_tip_representative hA hpos hEq
  apply classicalScalarTipGerm_of_smooth_representative hH c.scalarHeight_zero hHeq
    (fun x hx => c.scalarHeight_hasDerivAt hx)
    (fun x hx => c.scalarSlope_hasDerivAt hx) (fun x hx => c.scalar_residual hx)
  have hi := c.areaCoordinate.inverse_tendsto_tip.mono_right nhdsWithin_le_nhds
  have hlim := c.profileSlope_continuous.continuousAt.tendsto.comp hi
  simpa only [Function.comp_def, scalarSlope, c.profileSlope_zero, c.scale] using hlim

end GeometricSolitonCompetitor
end BryantVerification
