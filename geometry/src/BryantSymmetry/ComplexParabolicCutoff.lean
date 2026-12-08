import BryantSymmetry.RestrictedLpNorms

noncomputable section
open MeasureTheory LineDeriv Set
open scoped ENNReal LineDeriv
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 1200000
set_option backward.isDefEq.respectTransparency false
variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V] [FiniteDimensional ℝ V]

def parabolicComplexCutoff (r s : ℝ) (hr : 0 ≤ r) (hrs : r < s) : SchwartzMap (WithLp 2 (ℝ × V)) ℂ :=
  SchwartzMap.postcompCLM (𝕜 := ℝ) Complex.ofRealCLM (parabolicCutoff (V := V) r s hr hrs)

@[simp] theorem parabolicComplexCutoff_apply (r s : ℝ) (hr : 0 ≤ r) (hrs : r < s) (z : WithLp 2 (ℝ × V)) :
    parabolicComplexCutoff r s hr hrs z = (parabolicCutoff (V := V) r s hr hrs z : ℂ) := rfl

theorem parabolicComplexCutoff_support {r s : ℝ} (hr : 0 ≤ r) (hrs : r < s) :
    tsupport (parabolicComplexCutoff (V := V) r s hr hrs) ⊆ parabolicCylinder s := by
  apply Set.Subset.trans _ (parabolicCutoff_support hr hrs)
  apply closure_mono
  intro z hz
  change parabolicCutoff (V := V) r s hr hrs z ≠ 0
  intro h
  exact (Function.mem_support.mp hz) (by rw [parabolicComplexCutoff_apply, h, Complex.ofReal_zero])

theorem parabolicComplexCutoff_one {r s : ℝ} (hr : 0 ≤ r) (hrs : r < s)
    {z : WithLp 2 (ℝ × V)} (hz : z ∈ parabolicCylinder r) :
    parabolicComplexCutoff r s hr hrs z = 1 := by
  rw [parabolicComplexCutoff_apply, parabolicCutoff_apply, parabolicCutoffFun_one hr hrs hz, Complex.ofReal_one]

theorem parabolicComplexCutoff_norm_le {r s : ℝ} (hr : 0 ≤ r) (hrs : r < s) (z : WithLp 2 (ℝ × V)) :
    ‖parabolicComplexCutoff r s hr hrs z‖ ≤ 1 := by
  rw [parabolicComplexCutoff_apply, Complex.norm_real]
  exact parabolicCutoff_norm_le hr hrs z

theorem parabolicComplexCutoff_time_bound {r s : ℝ} (hr : 0 ≤ r) (hrs : r < s) (z : WithLp 2 (ℝ × V)) :
    ‖heatTimeSchwartz (parabolicComplexCutoff (V := V) r s hr hrs) z‖ ≤ 8 * smoothStepBound / (s-r)^2 := by
  rw [heatTimeSchwartz, parabolicComplexCutoff, schwartz_postcomp_deriv, SchwartzMap.postcompCLM_apply]
  change ‖((∂_{heatTimeDirection (V := V)} (parabolicCutoff (V := V) r s hr hrs)) z : ℂ)‖ ≤ _
  rw [Complex.norm_real]
  exact parabolicCutoff_time_bound hr hrs z

theorem parabolicComplexCutoff_space_bound {r s : ℝ} (hr : 0 ≤ r) (hrs : r < s)
    (z : WithLp 2 (ℝ × V)) (v : V) :
    ‖(∂_{heatSpaceDirection v} (parabolicComplexCutoff (V := V) r s hr hrs)) z‖ ≤
      (4 * smoothStepBound / (s-r)) * ‖v‖ := by
  rw [parabolicComplexCutoff, schwartz_postcomp_deriv, SchwartzMap.postcompCLM_apply]
  change ‖((∂_{heatSpaceDirection v} (parabolicCutoff (V := V) r s hr hrs)) z : ℂ)‖ ≤ _
  rw [Complex.norm_real]
  exact parabolicCutoff_space_bound hr hrs z v

theorem parabolicComplexCutoff_second_bound {r s : ℝ} (hr : 0 ≤ r) (hrs : r < s)
    (z : WithLp 2 (ℝ × V)) (v w : V) :
    ‖spaceSecondSchwartz v w (parabolicComplexCutoff (V := V) r s hr hrs) z‖ ≤
      (24 * smoothStepBound / (s-r)^2) * ‖v‖ * ‖w‖ := by
  rw [spaceSecondSchwartz, parabolicComplexCutoff, schwartz_postcomp_deriv, schwartz_postcomp_deriv,
    SchwartzMap.postcompCLM_apply]
  change ‖((∂_{heatSpaceDirection v} (∂_{heatSpaceDirection w} (parabolicCutoff (V := V) r s hr hrs))) z : ℂ)‖ ≤ _
  rw [Complex.norm_real]
  exact parabolicCutoff_space_second_bound hr hrs z v w

end BryantVerification.ParabolicLp
