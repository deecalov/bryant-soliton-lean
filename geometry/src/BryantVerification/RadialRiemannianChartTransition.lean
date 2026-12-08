import BryantVerification.RadialRiemannianChartEnergy
import BryantVerification.Covariance

/-! # Actual chart transitions and tangent-frame compatibility -/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Fin N → ℝ) M]
  [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]

noncomputable def riemannianChartTransition (p q : M) (x : Fin N → ℝ) : Fin N → ℝ :=
  extChartAt 𝓘(ℝ, Fin N → ℝ) q ((extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x)

noncomputable def riemannianChartJacobian (p q : M) (x : Fin N → ℝ) :
    Matrix (Fin N) (Fin N) ℝ :=
  fun i j => fderiv ℝ (riemannianChartTransition (N := N) p q) x (Pi.single j 1) i

theorem riemannianChartTransition_contDiffAt (p q : M) {x : Fin N → ℝ}
    (hx : x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target)
    (hq : (extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x ∈
      (extChartAt 𝓘(ℝ, Fin N → ℝ) q).source) :
    ContDiffAt ℝ ∞ (riemannianChartTransition (N := N) p q) x := by
  have houter := contMDiffAt_extChartAt'
    (I := 𝓘(ℝ, Fin N → ℝ)) (n := ∞)
    (by simpa only [extChartAt_source] using hq)
  have hinner := (contMDiffWithinAt_extChartAt_symm_target (n := ∞) p hx).contMDiffAt
    ((isOpen_extChartAt_target p).mem_nhds hx)
  exact (houter.comp x hinner).contDiffAt

theorem riemannianChartTransition_fderiv (p q : M) {x : Fin N → ℝ}
    (hx : x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target)
    (hq : (extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x ∈
      (extChartAt 𝓘(ℝ, Fin N → ℝ) q).source) :
    fderiv ℝ (riemannianChartTransition (N := N) p q) x =
      ((trivializationAt (Fin N → ℝ) (TangentSpace 𝓘(ℝ, Fin N → ℝ)) q).continuousLinearMapAt ℝ
        ((extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x)).comp
      (coordinateTangentLift p ((extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x)) := by
  have houter := mdifferentiableAt_extChartAt
    (I := 𝓘(ℝ, Fin N → ℝ)) (by simpa only [extChartAt_source] using hq)
  have hinner := (contMDiffWithinAt_extChartAt_symm_target (n := ∞) p hx).contMDiffAt
    ((isOpen_extChartAt_target p).mem_nhds hx) |>.mdifferentiableAt (by simp)
  have hcomp := mfderiv_comp x houter hinner
  have hlift := coordinateTangentLift_eq_chart_inverse_derivative p
    ((extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x) ((extChartAt _ p).map_target hx)
  rw [(extChartAt _ p).right_inv hx] at hlift
  rw [← hlift] at hcomp
  rw [← TangentBundle.continuousLinearMapAt_trivializationAt
    (by simpa only [extChartAt_source] using hq)] at hcomp
  simpa only [riemannianChartTransition, mfderiv_eq_fderiv, Function.comp_def] using! hcomp

theorem coordinateTangentLift_chart_transition (p q : M) {x : Fin N → ℝ}
    (hx : x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target)
    (hq : (extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x ∈
      (extChartAt 𝓘(ℝ, Fin N → ℝ) q).source) (v : Fin N → ℝ) :
    coordinateTangentLift q ((extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x)
      (fderiv ℝ (riemannianChartTransition (N := N) p q) x v) =
      coordinateTangentLift p ((extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x) v := by
  rw [riemannianChartTransition_fderiv p q hx hq]
  change (trivializationAt (Fin N → ℝ) (TangentSpace 𝓘(ℝ, Fin N → ℝ)) q).symmL ℝ _
    ((trivializationAt (Fin N → ℝ) (TangentSpace 𝓘(ℝ, Fin N → ℝ)) q).continuousLinearMapAt ℝ _
      (coordinateTangentLift p ((extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x) v)) = _
  apply Bundle.Trivialization.symmL_continuousLinearMapAt
  simpa only [TangentBundle.trivializationAt_baseSet, extChartAt_source] using hq

theorem riemannianChartTransition_fderiv_isInvertible (p q : M) {x : Fin N → ℝ}
    (hx : x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target)
    (hq : (extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x ∈
      (extChartAt 𝓘(ℝ, Fin N → ℝ) q).source) :
    (fderiv ℝ (riemannianChartTransition (N := N) p q) x).IsInvertible := by
  let m := (extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x
  let ep := trivializationAt (Fin N → ℝ) (TangentSpace 𝓘(ℝ, Fin N → ℝ)) p
  let eq := trivializationAt (Fin N → ℝ) (TangentSpace 𝓘(ℝ, Fin N → ℝ)) q
  have hpm : m ∈ ep.baseSet := by
    simpa only [ep, TangentBundle.trivializationAt_baseSet, extChartAt_source] using
      (extChartAt 𝓘(ℝ, Fin N → ℝ) p).map_target hx
  have hqm : m ∈ eq.baseSet := by
    simpa only [eq, TangentBundle.trivializationAt_baseSet, extChartAt_source] using hq
  let Lp := ep.continuousLinearEquivAt ℝ m hpm
  let Lq := eq.continuousLinearEquivAt ℝ m hqm
  refine ⟨Lp.symm.trans Lq, ?_⟩
  rw [riemannianChartTransition_fderiv p q hx hq]
  apply ContinuousLinearMap.ext
  intro v
  change Lq (Lp.symm v) = eq.continuousLinearMapAt ℝ m (coordinateTangentLift p m v)
  rw [show Lp.symm v = coordinateTangentLift p m v from
    congrFun (ep.symm_continuousLinearEquivAt_eq hpm) v]
  exact congrFun (eq.coe_continuousLinearEquivAt_eq hqm) _

theorem riemannianChartJacobian_isUnit (p q : M) {x : Fin N → ℝ}
    (hx : x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target)
    (hq : (extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x ∈
      (extChartAt 𝓘(ℝ, Fin N → ℝ) q).source) :
    IsUnit (riemannianChartJacobian (N := N) p q x) := by
  change IsUnit (LinearMap.toMatrix' (fderiv ℝ (riemannianChartTransition (N := N) p q) x).toLinearMap)
  apply Matrix.mulVec_injective_iff_isUnit.mp
  intro v w hvw
  apply (riemannianChartTransition_fderiv_isInvertible p q hx hq).injective
  simpa only [LinearMap.toMatrix'_mulVec] using! hvw

theorem eventually_riemannianChart_overlap (p q : M) {x : Fin N → ℝ}
    (hx : x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target)
    (hq : (extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x ∈
      (extChartAt 𝓘(ℝ, Fin N → ℝ) q).source) :
    ∀ᶠ y in 𝓝 x, y ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target ∧
      (extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm y ∈
        (extChartAt 𝓘(ℝ, Fin N → ℝ) q).source := by
  have hinner := (contMDiffWithinAt_extChartAt_symm_target (n := ∞) p hx).contMDiffAt
    ((isOpen_extChartAt_target p).mem_nhds hx) |>.continuousAt
  filter_upwards [(isOpen_extChartAt_target p).mem_nhds hx,
    hinner.eventually ((isOpen_extChartAt_source q).mem_nhds hq)] with y hy hyq
  exact ⟨hy, hyq⟩

theorem riemannianChartJacobian_contDiffAt (p q : M) {x : Fin N → ℝ}
    (hx : x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target)
    (hq : (extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x ∈
      (extChartAt 𝓘(ℝ, Fin N → ℝ) q).source) (i j : Fin N) :
    ContDiffAt ℝ ∞ (fun y => riemannianChartJacobian (N := N) p q y i j) x := by
  have hD := (riemannianChartTransition_contDiffAt p q hx hq).fderiv_right
    (m := ∞) (by simp)
  exact (contDiff_apply ℝ ℝ i).contDiffAt.comp x (hD.clm_apply contDiffAt_const)

variable [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]

theorem riemannianChartMetric_transition_form (p q : M) {x : Fin N → ℝ}
    (hx : x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target)
    (hq : (extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x ∈
      (extChartAt 𝓘(ℝ, Fin N → ℝ) q).source) (v w : Fin N → ℝ) :
    tensorEvaluation (riemannianChartMetric p x) v w =
      tensorEvaluation (riemannianChartMetric q (riemannianChartTransition (N := N) p q x))
        (fderiv ℝ (riemannianChartTransition (N := N) p q) x v)
        (fderiv ℝ (riemannianChartTransition (N := N) p q) x w) := by
  have hpull := riemannianChartMetric_inner_lifts q
    ((extChartAt 𝓘(ℝ, Fin N → ℝ) q).map_source hq)
    (fderiv ℝ (riemannianChartTransition (N := N) p q) x v)
    (fderiv ℝ (riemannianChartTransition (N := N) p q) x w)
  rw [(extChartAt _ q).left_inv hq,
    coordinateTangentLift_chart_transition p q hx hq,
    coordinateTangentLift_chart_transition p q hx hq] at hpull
  exact (riemannianChartMetric_inner_lifts p hx v w).trans hpull.symm

theorem riemannianChartMetric_transition (p q : M) {x : Fin N → ℝ}
    (hx : x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target)
    (hq : (extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x ∈
      (extChartAt 𝓘(ℝ, Fin N → ℝ) q).source) (i j : Fin N) :
    riemannianChartMetric p x i j =
      pullbackMetric (riemannianChartMetric q) (riemannianChartTransition (N := N) p q)
        (riemannianChartJacobian (N := N) p q) x i j := by
  have h := riemannianChartMetric_transition_form p q hx hq (Pi.single i 1) (Pi.single j 1)
  simpa [tensorEvaluation, pullbackMetric, riemannianChartJacobian, Pi.single_apply,
    mul_ite, ite_mul] using h

theorem riemannianChartMetric_eventually_transition (p q : M) {x : Fin N → ℝ}
    (hx : x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target)
    (hq : (extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x ∈
      (extChartAt 𝓘(ℝ, Fin N → ℝ) q).source) :
    riemannianChartMetric p =ᶠ[𝓝 x]
      pullbackMetric (riemannianChartMetric q) (riemannianChartTransition (N := N) p q)
        (riemannianChartJacobian (N := N) p q) := by
  filter_upwards [eventually_riemannianChart_overlap p q hx hq] with y hy
  ext i j
  exact riemannianChartMetric_transition p q hy.1 hy.2 i j

end BryantVerification.GlobalRadialChart
