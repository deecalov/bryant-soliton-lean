import BryantKappa.Warping
import Mathlib.Analysis.Calculus.MeanValue

/-! Uniform radial estimates obtained from the derived first and second derivatives. -/
noncomputable section
open Set
open scoped ContDiff Topology

namespace BryantVerification.Kappa

set_option backward.isDefEq.respectTransparency false

attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {n : ℝ} (c : RadialSteadyRadiusData n)
  (ha : ∀ r, 0 < c.a r) (hn : 2 < n) (hbranch : deriv (deriv c.a) 0 < 0)

include ha hn hbranch

theorem warping_deriv_norm_le_one {r : ℝ} (hr : 0 ≤ r) :
    ‖deriv (warping c) r‖ ≤ 1 := by
  rcases hr.eq_or_lt with h | h
  · rw [← h, warping_deriv_zero c ha]
    norm_num
  · have hc := warping_concave_slope c ha hn hbranch h
    rw [Real.norm_eq_abs, abs_of_pos hc.2.1]
    exact hc.2.2.le

theorem warping_difference_bound {r s : ℝ} (hr : 0 ≤ r) (hs : 0 ≤ s) :
    |warping c s - warping c r| ≤ |s - r| := by
  have h := (convex_Ici (0 : ℝ)).norm_image_sub_le_of_norm_deriv_le
    (fun t _ => ((warping_smooth c ha).differentiable (by simp) t))
    (fun t ht => warping_deriv_norm_le_one c ha hn hbranch ht) hr hs
  simpa only [Real.norm_eq_abs, one_mul] using h

theorem warping_le_radius {r : ℝ} (hr : 0 ≤ r) : warping c r ≤ r := by
  have h := warping_difference_bound c ha hn hbranch le_rfl hr
  rw [warping_zero, sub_zero, sub_zero, abs_of_nonneg hr] at h
  exact (le_abs_self _).trans h

theorem warping_deriv_antitone : AntitoneOn (deriv (warping c)) (Ici 0) := by
  have hsm := (contDiff_infty_iff_deriv.mp (warping_smooth c ha)).2
  apply antitoneOn_of_deriv_nonpos (convex_Ici 0) hsm.continuous.continuousOn
    ((hsm.differentiable (by simp)).differentiableOn)
  intro r hr
  have hrpos : 0 < r := by simpa only [interior_Ici, mem_Ioi] using hr
  exact (warping_concave_slope c ha hn hbranch hrpos).1.le

theorem warping_coefficient_le_one {r : ℝ} (hr : 0 < r) : c.a r ≤ 1 := by
  have h := warping_le_radius c ha hn hbranch hr.le
  have hsqrt : Real.sqrt (c.a r) ≤ 1 := by
    change r * Real.sqrt (c.a r) ≤ r at h
    nlinarith
  have hsq := Real.sq_sqrt (ha r).le
  nlinarith [Real.sqrt_nonneg (c.a r)]

end BryantVerification.Kappa
