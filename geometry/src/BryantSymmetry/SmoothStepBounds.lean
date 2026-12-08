import BryantSymmetry.ComplexLocalGradient
import Mathlib.Analysis.SpecialFunctions.SmoothTransition
import Mathlib.Analysis.Calculus.Deriv.Support
import Mathlib.Analysis.InnerProductSpace.Calculus

noncomputable section
open MeasureTheory Set Filter Real
open scoped Topology ContDiff
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 1200000
set_option backward.isDefEq.respectTransparency false

theorem smoothStep_deriv_zero_outside {x : ℝ} (hx : x ∉ Icc (0:ℝ) 1) :
    deriv smoothTransition x = 0 := by
  rcases lt_or_ge x 0 with hn | hp
  · have he : smoothTransition =ᶠ[𝓝 x] (fun _ => 0) := by
      filter_upwards [gt_mem_nhds hn] with y hy
      exact smoothTransition.zero_of_nonpos hy.le
    rw [he.deriv_eq, deriv_const]
  · have h1 : 1 < x := lt_of_not_ge (fun h => hx ⟨hp,h⟩)
    have he : smoothTransition =ᶠ[𝓝 x] (fun _ => 1) := by
      filter_upwards [lt_mem_nhds h1] with y hy
      exact smoothTransition.one_of_one_le hy.le
    rw [he.deriv_eq, deriv_const]

theorem smoothStep_deriv_tsupport : tsupport (deriv smoothTransition) ⊆ Icc (0:ℝ) 1 := by
  apply closure_minimal _ isClosed_Icc
  intro x hx
  by_contra hh
  exact (Function.mem_support.mp hx) (smoothStep_deriv_zero_outside hh)

theorem smoothStep_second_zero_outside {x : ℝ} (hx : x ∉ Icc (0:ℝ) 1) :
    deriv (deriv smoothTransition) x = 0 :=
  deriv_of_notMem_tsupport (fun h => hx (smoothStep_deriv_tsupport h))

theorem smoothStep_deriv_compact : HasCompactSupport (deriv smoothTransition) :=
  isCompact_Icc.of_isClosed_subset (isClosed_tsupport _) smoothStep_deriv_tsupport

theorem smoothStep_deriv_smooth : ContDiff ℝ ∞ (deriv smoothTransition) :=
  (contDiff_infty_iff_deriv.mp smoothTransition.contDiff).2

def smoothStepFirst : SchwartzMap ℝ ℝ := smoothStep_deriv_compact.toSchwartzMap smoothStep_deriv_smooth

def smoothStepSecond : SchwartzMap ℝ ℝ :=
  smoothStep_deriv_compact.deriv.toSchwartzMap ((contDiff_infty_iff_deriv.mp smoothStep_deriv_smooth).2)

def smoothStepBound : ℝ := 1 + SchwartzMap.seminorm ℝ 0 0 smoothStepFirst +
  SchwartzMap.seminorm ℝ 0 0 smoothStepSecond

theorem smoothStepBound_pos : 0 < smoothStepBound := by
  unfold smoothStepBound
  have h1 := (norm_nonneg (smoothStepFirst 0)).trans (SchwartzMap.norm_le_seminorm ℝ smoothStepFirst 0)
  have h2 := (norm_nonneg (smoothStepSecond 0)).trans (SchwartzMap.norm_le_seminorm ℝ smoothStepSecond 0)
  linarith

theorem smoothStep_first_bound (x : ℝ) : ‖deriv smoothTransition x‖ ≤ smoothStepBound := by
  have h := SchwartzMap.norm_le_seminorm ℝ smoothStepFirst x
  have h1 := (norm_nonneg (smoothStepFirst 0)).trans (SchwartzMap.norm_le_seminorm ℝ smoothStepFirst 0)
  have h2 := (norm_nonneg (smoothStepSecond 0)).trans (SchwartzMap.norm_le_seminorm ℝ smoothStepSecond 0)
  change ‖deriv smoothTransition x‖ ≤ _ at h
  unfold smoothStepBound
  linarith

theorem smoothStep_second_bound (x : ℝ) : ‖deriv (deriv smoothTransition) x‖ ≤ smoothStepBound := by
  have h := SchwartzMap.norm_le_seminorm ℝ smoothStepSecond x
  have h1 := (norm_nonneg (smoothStepFirst 0)).trans (SchwartzMap.norm_le_seminorm ℝ smoothStepFirst 0)
  have h2 := (norm_nonneg (smoothStepSecond 0)).trans (SchwartzMap.norm_le_seminorm ℝ smoothStepSecond 0)
  change ‖deriv (deriv smoothTransition) x‖ ≤ _ at h
  unfold smoothStepBound
  linarith

end BryantVerification.ParabolicLp
