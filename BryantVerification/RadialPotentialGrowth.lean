import Mathlib.Analysis.Convex.Deriv

/-! # Properness estimates from strict radial convexity -/

namespace BryantVerification
namespace GlobalRadialChart

open Set

/-- Derivative data of a radial exhaustion.  In the steady soliton convention
this is the negative potential, whose radial Hessian is positive Ricci. -/
structure ConvexRadialPotential where
  value : ℝ → ℝ
  slope : ℝ → ℝ
  second : ℝ → ℝ
  derivative : ∀ r, 0 ≤ r → HasDerivAt value (slope r) r
  slope_derivative : ∀ r, 0 ≤ r → HasDerivAt slope (second r) r
  critical : slope 0 = 0
  strict_convexity : ∀ r, 0 < r → 0 < second r

namespace ConvexRadialPotential

variable (P : ConvexRadialPotential)

theorem continuousOn_value : ContinuousOn P.value (Ici 0) :=
  fun r hr => (P.derivative r hr).continuousAt.continuousWithinAt

theorem continuousOn_slope : ContinuousOn P.slope (Ici 0) :=
  fun r hr => (P.slope_derivative r hr).continuousAt.continuousWithinAt

theorem slope_strictMono : StrictMonoOn P.slope (Ici 0) := by
  apply strictMonoOn_of_deriv_pos (convex_Ici (0 : ℝ)) P.continuousOn_slope
  intro r hr
  have hrpos : 0 < r := by simpa only [interior_Ici, mem_Ioi] using hr
  rw [(P.slope_derivative r hrpos.le).deriv]
  exact P.strict_convexity r hrpos

theorem slope_pos {r : ℝ} (hr : 0 < r) : 0 < P.slope r := by
  have h := P.slope_strictMono (by simp) hr.le hr
  rwa [P.critical] at h

theorem value_strictMono : StrictMonoOn P.value (Ici 0) := by
  apply strictMonoOn_of_deriv_pos (convex_Ici (0 : ℝ)) P.continuousOn_value
  intro r hr
  have hrpos : 0 < r := by simpa only [interior_Ici, mem_Ioi] using hr
  rw [(P.derivative r hrpos.le).deriv]
  exact P.slope_pos hrpos

theorem value_gt_tip {r : ℝ} (hr : 0 < r) : P.value 0 < P.value r :=
  P.value_strictMono (by simp) hr.le hr

theorem value_eq_tip_iff {r : ℝ} (hr : 0 ≤ r) : P.value r = P.value 0 ↔ r = 0 := by
  constructor
  · exact fun h => P.value_strictMono.injOn hr (by simp) h
  · rintro rfl; rfl

theorem convexOn_value : ConvexOn ℝ (Ici 0) P.value := by
  apply MonotoneOn.convexOn_of_deriv (convex_Ici (0 : ℝ)) P.continuousOn_value
  · intro r hr
    exact (P.derivative r (interior_subset hr)).differentiableAt.differentiableWithinAt
  · intro r hr s hs hrs
    rw [(P.derivative r (interior_subset hr)).deriv,
      (P.derivative s (interior_subset hs)).deriv]
    exact P.slope_strictMono.monotoneOn (interior_subset hr) (interior_subset hs) hrs

/-- The tangent at radius one is a global supporting line.  Linear growth is
a conclusion of the positive radial Hessian, not an extra properness input. -/
theorem linear_lower_bound {r : ℝ} (hr : 0 ≤ r) :
    P.slope 1 * r - (P.slope 1 - P.value 1) ≤ P.value r := by
  rcases lt_trichotomy r 1 with h | rfl | h
  · have hs := P.convexOn_value.slope_le_of_hasDerivAt hr (by norm_num) h
      (P.derivative 1 (by norm_num))
    rw [slope_def_field, div_le_iff₀ (sub_pos.mpr h)] at hs
    nlinarith
  · ring_nf
    exact le_rfl
  · have hs := P.convexOn_value.le_slope_of_hasDerivAt (by norm_num) hr h
      (P.derivative 1 (by norm_num))
    rw [slope_def_field, le_div_iff₀ (sub_pos.mpr h)] at hs
    nlinarith

theorem exists_positive_linear_lower_bound :
    ∃ c C : ℝ, 0 < c ∧ ∀ r, 0 ≤ r → c * r - C ≤ P.value r :=
  ⟨P.slope 1, P.slope 1 - P.value 1, P.slope_pos (by norm_num),
    fun _ hr => P.linear_lower_bound hr⟩

end ConvexRadialPotential
end GlobalRadialChart
end BryantVerification
