import BryantVerification.RadialSmoothSlope
import Mathlib.Analysis.Calculus.BumpFunction.FiniteDimension

/-! # A finite-order smooth germ has a global smooth representative -/

namespace BryantVerification

open Set Filter Metric
open scoped Topology ContDiff

theorem exists_contDiff_germ (n : ℕ) {f : ℝ → ℝ}
    (hf : ContDiffAt ℝ n f 0) :
    ∃ g : ℝ → ℝ, ContDiff ℝ n g ∧ g =ᶠ[𝓝 0] f := by
  obtain ⟨s, hs, hfs⟩ := hf.contDiffOn le_rfl (by simp)
  obtain ⟨ε, hε, hball⟩ := Metric.mem_nhds_iff.mp hs
  let b : ContDiffBump (0 : ℝ) :=
    { rIn := ε / 4
      rOut := ε / 2
      rIn_pos := by positivity
      rIn_lt_rOut := by linarith }
  refine ⟨fun x => b x * f x, contDiff_iff_contDiffAt.mpr (fun x => ?_), ?_⟩
  · by_cases hx : x ∈ closedBall (0 : ℝ) (ε / 2)
    · have hxε : x ∈ ball (0 : ℝ) ε := by
        rw [mem_ball, dist_comm]
        have hx' := mem_closedBall.mp hx
        rw [dist_comm] at hx'
        linarith
      exact b.contDiffAt.mul (hfs.contDiffAt
        (mem_of_superset (isOpen_ball.mem_nhds hxε) hball))
    · have hzero : b =ᶠ[𝓝 x] 0 := by
        have hmem : (closedBall (0 : ℝ) (ε / 2))ᶜ ∈ 𝓝 x :=
          isClosed_closedBall.isOpen_compl.mem_nhds hx
        filter_upwards [hmem] with y hy
        apply b.zero_of_le_dist
        exact le_of_not_gt (fun h => hy (ball_subset_closedBall h))
      apply (contDiffAt_const (c := (0 : ℝ))).congr_of_eventuallyEq
      filter_upwards [hzero] with y hy
      simp [hy]
  · filter_upwards [b.eventuallyEq_one] with x hx
    simp only [hx, Pi.one_apply, one_mul]

end BryantVerification
