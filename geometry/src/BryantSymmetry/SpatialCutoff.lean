import BryantSymmetry.SmoothStepBounds

noncomputable section
open MeasureTheory Set Filter Real
open scoped Topology ContDiff RealInnerProductSpace
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

def spatialCutoffArgument (r s : ℝ) (x : E) : ℝ := (s ^ 2 - ‖x‖ ^ 2) / (s ^ 2 - r ^ 2)

def spatialCutoff (r s : ℝ) (x : E) : ℝ := smoothTransition (spatialCutoffArgument r s x)

theorem spatialCutoff_smooth (r s : ℝ) : ContDiff ℝ ∞ (spatialCutoff (E := E) r s) := by
  unfold spatialCutoff spatialCutoffArgument
  exact (show ContDiff ℝ ∞ smoothTransition from smoothTransition.contDiff).comp
    ((contDiff_const.sub (contDiff_norm_sq ℝ)).div_const _)

omit [InnerProductSpace ℝ E] in
theorem spatialCutoff_bounds (r s : ℝ) (x : E) :
    0 ≤ spatialCutoff r s x ∧ spatialCutoff r s x ≤ 1 :=
  ⟨smoothTransition.nonneg _, smoothTransition.le_one _⟩

theorem spatialCutoff_den_pos {r s : ℝ} (hr : 0 ≤ r) (hrs : r < s) : 0 < s ^ 2 - r ^ 2 := by
  nlinarith

omit [InnerProductSpace ℝ E] in
theorem spatialCutoff_one {r s : ℝ} (hr : 0 ≤ r) (hrs : r < s) {x : E} (hx : ‖x‖ ≤ r) :
    spatialCutoff r s x = 1 := by
  apply smoothTransition.one_of_one_le
  unfold spatialCutoffArgument
  apply (le_div_iff₀ (spatialCutoff_den_pos hr hrs)).mpr
  nlinarith [norm_nonneg x]

omit [InnerProductSpace ℝ E] in
theorem spatialCutoff_zero {r s : ℝ} (hr : 0 ≤ r) (hrs : r < s) {x : E} (hx : s ≤ ‖x‖) :
    spatialCutoff r s x = 0 := by
  apply smoothTransition.zero_of_nonpos
  unfold spatialCutoffArgument
  apply div_nonpos_of_nonpos_of_nonneg _ (spatialCutoff_den_pos hr hrs).le
  have hs : 0 < s := lt_of_le_of_lt hr hrs
  nlinarith

omit [InnerProductSpace ℝ E] in
theorem spatialCutoff_tsupport {r s : ℝ} (hr : 0 ≤ r) (hrs : r < s) :
    tsupport (spatialCutoff (E := E) r s) ⊆ Metric.closedBall 0 s := by
  apply closure_minimal _ Metric.isClosed_closedBall
  intro x hx
  rw [Metric.mem_closedBall, dist_zero_right]
  by_contra h
  exact (Function.mem_support.mp hx) (spatialCutoff_zero hr hrs (le_of_not_ge h))

theorem spatialCutoffArgument_hasFDeriv (r s : ℝ) (x : E) :
    HasFDerivAt (spatialCutoffArgument (E := E) r s)
      (((s ^ 2 - r ^ 2)⁻¹ : ℝ) • (- ((2 : ℝ) • innerSL ℝ x)) : E →L[ℝ] ℝ) x := by
  have hn : HasFDerivAt (fun y : E => ‖y‖ ^ 2) ((2 : ℝ) • innerSL ℝ x) x := by
    simpa only [id_eq, ContinuousLinearMap.comp_id, two_smul] using (hasFDerivAt_id x).norm_sq
  have h := ((hasFDerivAt_const (s ^ 2) x).sub hn).const_mul (s ^ 2 - r ^ 2)⁻¹
  change HasFDerivAt (fun y : E => (s ^ 2 - r ^ 2)⁻¹ * (s ^ 2 - ‖y‖ ^ 2)) _ x at h
  have he : (fun y : E => (s ^ 2 - r ^ 2)⁻¹ * (s ^ 2 - ‖y‖ ^ 2)) =
      spatialCutoffArgument r s := by funext y; simp only [spatialCutoffArgument]; ring
  rw [he] at h
  simpa only [zero_sub] using h

theorem spatialCutoff_first (r s : ℝ) (x v : E) :
    fderiv ℝ (spatialCutoff (E := E) r s) x v =
      deriv smoothTransition (spatialCutoffArgument r s x) * (-2 * ⟪x,v⟫ / (s ^ 2 - r ^ 2)) := by
  have hs : DifferentiableAt ℝ smoothTransition (spatialCutoffArgument r s x) :=
    (show ContDiff ℝ ∞ smoothTransition from smoothTransition.contDiff).differentiable (by simp) _
  have hh := hs.hasDerivAt.comp_hasFDerivAt x (spatialCutoffArgument_hasFDeriv r s x)
  change HasFDerivAt (spatialCutoff r s) _ x at hh
  rw [hh.fderiv]
  change deriv smoothTransition (spatialCutoffArgument r s x) *
    ((s ^ 2 - r ^ 2)⁻¹ * (-(2 * ⟪x,v⟫))) = _
  simp only [div_eq_mul_inv]
  ring

theorem spatialCutoff_second (r s : ℝ) (x v w : E) :
    fderiv ℝ (fun y => fderiv ℝ (spatialCutoff (E := E) r s) y w) x v =
      deriv (deriv smoothTransition) (spatialCutoffArgument r s x) *
        (-2 * ⟪x,v⟫ / (s ^ 2 - r ^ 2)) * (-2 * ⟪x,w⟫ / (s ^ 2 - r ^ 2)) +
      deriv smoothTransition (spatialCutoffArgument r s x) * (-2 * ⟪v,w⟫ / (s ^ 2 - r ^ 2)) := by
  have he : (fun y => fderiv ℝ (spatialCutoff r s) y w) =
      (fun y => deriv smoothTransition (spatialCutoffArgument r s y) * (-2 * ⟪y,w⟫ / (s ^ 2 - r ^ 2))) := by
    funext y; exact spatialCutoff_first r s y w
  rw [he]
  have hs := (smoothStep_deriv_smooth.differentiable (by simp) (spatialCutoffArgument r s x)).hasDerivAt
  have h1 := hs.comp_hasFDerivAt x (spatialCutoffArgument_hasFDeriv r s x)
  change HasFDerivAt (fun y => deriv smoothTransition (spatialCutoffArgument r s y)) _ x at h1
  have h2 : HasFDerivAt (fun y => -2 * ⟪y,w⟫ / (s ^ 2 - r ^ 2))
      (((s ^ 2 - r ^ 2)⁻¹ : ℝ) • ((-2 : ℝ) • innerSL ℝ w) : E →L[ℝ] ℝ) x := by
    have hh := ((((innerSL ℝ w).hasFDerivAt (x := x)).const_mul (-2)).const_mul (s ^ 2 - r ^ 2)⁻¹)
    have he' : (fun y => (s ^ 2 - r ^ 2)⁻¹ * (-2 * (innerSL ℝ w) y)) =
        (fun y => -2 * ⟪y,w⟫ / (s ^ 2 - r ^ 2)) := by
      funext y; change (s ^ 2 - r ^ 2)⁻¹ * (-2 * ⟪w,y⟫) = _
      rw [real_inner_comm w y]; ring
    rwa [he'] at hh
  have hp := h1.mul h2
  change HasFDerivAt (fun y => deriv smoothTransition (spatialCutoffArgument r s y) *
    (-2 * ⟪y,w⟫ / (s ^ 2 - r ^ 2))) _ x at hp
  rw [hp.fderiv]
  change deriv smoothTransition (spatialCutoffArgument r s x) * ((s ^ 2 - r ^ 2)⁻¹ * (-2 * ⟪w,v⟫)) +
    (-2 * ⟪x,w⟫ / (s ^ 2 - r ^ 2)) * (deriv (deriv smoothTransition) (spatialCutoffArgument r s x) *
      ((s ^ 2 - r ^ 2)⁻¹ * (-(2 * ⟪x,v⟫)))) = _
  rw [real_inner_comm w v]
  simp only [div_eq_mul_inv]
  ring

end BryantVerification.ParabolicLp
