import BryantSymmetry.LocalVectorInterior
import BryantSymmetry.LocalVectorLp
import BryantSymmetry.HeatWindowCzero

/-! The interior `W^{2,6}` estimate for the static solutions of a linear system.

A function of the space variable is lifted to space-time as a function which does not depend
on the time (`staticLift`). If the lifts of three smooth functions `v_k` on a ball satisfy the
heat system of the coefficient structure `S` with zero source — for a static family this is
the elliptic system

    Σ a_ij ∂_i ∂_j v_k + Σ B_i,kl ∂_i v_l + Σ C_kl v_l = 0,

the first order coefficients being arbitrary bounded functions, so that a drift term is
allowed — and `|v_k| ≤ A` on the ball of radius `S.radius`, then on every smaller cylinder

    (R - r)² ‖∂² v‖_{L⁶} + (R - r) ‖∂ v‖_{L⁶} ≤ C_S · 3 |Q₁|^{1/6} · A

(`static_interior_Wsix`). This is the accepted interior estimate `local_vector_interior_Wsix`
for the parabolic system applied to a static family. The derivative of a static lift in the
time vanishes and its derivative in a space direction is the static lift of the derivative
(`rawHeatTime_staticLift`, `rawHeatFirst_staticLift`). The estimate is the quantitative input
for the compactness of the fields with zero drift. -/
noncomputable section
set_option autoImplicit false
open MeasureTheory Set Filter
open scoped Topology ContDiff
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)

/-- The lift of a function of the space variable to space-time, independent of the time. -/
def staticLift (v : E3 → ℝ) (z : ST3) : ℂ := ((v (heatSndMap z) : ℝ) : ℂ)

/-- The static lift of a function smooth on a ball is smooth on the cylinder. -/
theorem staticLift_contDiffOn {v : E3 → ℝ} {s : ℝ}
    (hv : ContDiffOn ℝ ∞ v (Metric.ball 0 s)) :
    ContDiffOn ℝ ∞ (staticLift v) (parabolicCylinder s) := by
  have h1 : ContDiffOn ℝ ∞ (fun z : ST3 => v (heatSndMap z)) (parabolicCylinder s) :=
    hv.comp (heatSndMap (V := E3)).contDiff.contDiffOn (fun z hz => by
      rw [Metric.mem_ball, dist_zero_right]
      exact hz.2)
  exact Complex.ofRealCLM.contDiff.comp_contDiffOn h1

/-- The value of a static lift. -/
theorem norm_staticLift (v : E3 → ℝ) (z : ST3) : ‖staticLift v z‖ = |v (heatSndMap z)| := by
  unfold staticLift
  rw [Complex.norm_real, Real.norm_eq_abs]

/-- The derivative of a static lift. -/
theorem staticLift_hasFDerivAt {v : E3 → ℝ} {z : ST3}
    (hv : DifferentiableAt ℝ v (heatSndMap z)) :
    HasFDerivAt (staticLift v)
      ((Complex.ofRealCLM.comp (fderiv ℝ v (heatSndMap z))).comp (heatSndMap (V := E3))) z := by
  have h1 : HasFDerivAt (fun y : ST3 => v (heatSndMap y))
      ((fderiv ℝ v (heatSndMap z)).comp (heatSndMap (V := E3))) z :=
    hv.hasFDerivAt.comp z (heatSndMap (V := E3)).hasFDerivAt
  exact Complex.ofRealCLM.hasFDerivAt.comp z h1

/-- A static lift has zero derivative in the time. -/
theorem rawHeatTime_staticLift {v : E3 → ℝ} {z : ST3}
    (hv : DifferentiableAt ℝ v (heatSndMap z)) : rawHeatTime (staticLift v) z = 0 := by
  unfold rawHeatTime
  rw [(staticLift_hasFDerivAt hv).fderiv]
  have h0 : heatSndMap (V := E3) heatTimeDirection = 0 := rfl
  change ((fderiv ℝ v (heatSndMap z) (heatSndMap (V := E3) heatTimeDirection) : ℝ) : ℂ) = 0
  rw [h0, map_zero, Complex.ofReal_zero]

/-- The derivative of a static lift in a space direction is the static lift of the
derivative. -/
theorem rawHeatFirst_staticLift {v : E3 → ℝ} {z : ST3}
    (hv : DifferentiableAt ℝ v (heatSndMap z)) (e : E3) :
    rawHeatFirst e (staticLift v) z = staticLift (fun x => fderiv ℝ v x e) z := by
  unfold rawHeatFirst
  rw [(staticLift_hasFDerivAt hv).fderiv]
  have h0 : heatSndMap (V := E3) (heatSpaceDirection e) = e := rfl
  change ((fderiv ℝ v (heatSndMap z) (heatSndMap (V := E3) (heatSpaceDirection e)) : ℝ) : ℂ) = _
  rw [h0]
  rfl

/-- **The interior `W^{2,6}` estimate for the static solutions of the system.** -/
theorem static_interior_Wsix (S : HeatSystemCoefficients) (v : Fin 3 → E3 → ℝ) {s A r : ℝ}
    (hs : S.radius < s) (hv : ∀ k, ContDiffOn ℝ ∞ (v k) (Metric.ball 0 s)) (hA : 0 ≤ A)
    (hbound : ∀ k (x : E3), ‖x‖ < S.radius → |v k x| ≤ A)
    (hpde : ∀ k z, z ∈ parabolicCylinder S.radius →
      rawHeatSystemOperator S.frame S.principal S.first S.zeroth
        (fun l => staticLift (v l)) k z = 0)
    (hr : 0 ≤ r) (hrR : r < S.radius) :
    (S.radius-r)^2*(rawSystemT (fun l => staticLift (v l)) (parabolicCylinder r) +
        rawSystemH S.frame (fun l => staticLift (v l)) (parabolicCylinder r)) +
      (S.radius-r)*rawSystemG S.frame (fun l => staticLift (v l)) (parabolicCylinder r) ≤
      S.boundConstant*((3*heatCylinderVolumeFactor 1)*A) := by
  obtain ⟨u, hudef⟩ : ∃ u : Fin 3 → ST3 → ℂ, u = fun l => staticLift (v l) := ⟨_, rfl⟩
  have hu : ∀ k, ContDiffOn ℝ ∞ (u k) (parabolicCylinder s) := fun k => by
    rw [hudef]
    exact staticLift_contDiffOn (hv k)
  have hq0 : ∀ k : Fin 3, (parabolicCylinder S.radius).indicator
      ((fun _ _ => 0 : Fin 3 → ST3 → ℂ) k) = (0 : ST3 → ℂ) := fun k => by
    funext z
    simp
  have hq : ∀ k, MemLp ((parabolicCylinder S.radius).indicator
      ((fun _ _ => 0 : Fin 3 → ST3 → ℂ) k)) 6 volume := fun k => by
    rw [hq0 k]
    exact MemLp.zero
  have hpde' : ∀ k z, z ∈ parabolicCylinder S.radius →
      rawHeatSystemOperator S.frame S.principal S.first S.zeroth u k z =
        (fun _ _ => 0 : Fin 3 → ST3 → ℂ) k z := fun k z hz => by
    rw [hudef]
    exact hpde k z hz
  have hh := local_vector_interior_Wsix S u (fun _ _ => 0) hs hu hq hpde' hr hrR
  -- the source vanishes
  have hsrc : heatSystemValueNorm (fun _ _ => 0 : Fin 3 → ST3 → ℂ)
      (parabolicCylinder S.radius) = 0 := by
    unfold heatSystemValueNorm
    apply Finset.sum_eq_zero
    intro k _
    rw [hq0 k]
    simp
  -- the values are bounded
  have hub : ∀ k z, z ∈ parabolicCylinder S.radius → ‖u k z‖ ≤ A := fun k z hz => by
    rw [hudef, norm_staticLift]
    exact hbound k (heatSndMap z) hz.2
  have hum : ∀ k, AEStronglyMeasurable ((parabolicCylinder S.radius).indicator (u k)) volume :=
    fun k => (local_smooth_memLp S.radius_pos.le hs (u k) (hu k)).1.aestronglyMeasurable
  have hval := (heatSystemValueNorm_czero u S.radius_pos.le S.radius_le_one hA hum hub).2
  -- the term which is dropped
  have hV : 0 ≤ heatSystemValueNorm u (parabolicCylinder r) :=
    Finset.sum_nonneg fun _ _ => lpNorm_nonneg
  have hC := S.boundConstant_pos
  have hval' := mul_le_mul_of_nonneg_left hval hC.le
  rw [hsrc, mul_zero, add_zero] at hh
  rw [← hudef]
  linarith

end BryantVerification.ParabolicLp
