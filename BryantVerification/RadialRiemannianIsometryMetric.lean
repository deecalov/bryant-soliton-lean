import BryantVerification.RadialRiemannianIsometry
import BryantVerification.CoordinateGeodesicJacobian

/-! # Actual local metric pullback and nonsingular Jacobian of a smooth isometry -/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Fin N → ℝ) M]
  [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]

theorem coordinateTangentLift_isometry {ρ : M → M}
    (hρ : ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ ρ) (p q : M) {x : Fin N → ℝ}
    (hx : x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target)
    (hq : ρ ((extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x) ∈
      (extChartAt 𝓘(ℝ, Fin N → ℝ) q).source) (v : Fin N → ℝ) :
    coordinateTangentLift q (ρ ((extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x))
      (fderiv ℝ (isometryChartMap (N := N) ρ p q) x v) =
      mfderiv 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ρ
        ((extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x)
        (coordinateTangentLift p ((extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x) v) := by
  rw [isometryChartMap_fderiv hρ p q hx hq]
  change (trivializationAt (Fin N → ℝ) (TangentSpace 𝓘(ℝ, Fin N → ℝ)) q).symmL ℝ _
    ((trivializationAt (Fin N → ℝ) (TangentSpace 𝓘(ℝ, Fin N → ℝ)) q).continuousLinearMapAt ℝ _
      (mfderiv 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ρ _
        (coordinateTangentLift p _ v))) = _
  apply Bundle.Trivialization.symmL_continuousLinearMapAt
  simpa only [TangentBundle.trivializationAt_baseSet, extChartAt_source] using hq

theorem isometryChartMap_metric_form {ρ : M → M}
    (hρ : ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ ρ)
    (hmetric : IsRiemannianMetricIsometry (N := N) ρ) (p q : M) {x : Fin N → ℝ}
    (hx : x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target)
    (hq : ρ ((extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x) ∈
      (extChartAt 𝓘(ℝ, Fin N → ℝ) q).source) (v w : Fin N → ℝ) :
    tensorEvaluation (riemannianChartMetric p x) v w =
      tensorEvaluation (riemannianChartMetric q (isometryChartMap (N := N) ρ p q x))
        (fderiv ℝ (isometryChartMap (N := N) ρ p q) x v)
        (fderiv ℝ (isometryChartMap (N := N) ρ p q) x w) := by
  have hpull := riemannianChartMetric_inner_lifts q ((extChartAt _ q).map_source hq)
    (fderiv ℝ (isometryChartMap (N := N) ρ p q) x v)
    (fderiv ℝ (isometryChartMap (N := N) ρ p q) x w)
  rw [(extChartAt _ q).left_inv hq, coordinateTangentLift_isometry hρ p q hx hq,
    coordinateTangentLift_isometry hρ p q hx hq, hmetric] at hpull
  exact (riemannianChartMetric_inner_lifts p hx v w).trans hpull.symm

theorem isometryChartMap_jacobian_isUnit {ρ : M → M}
    (hρ : ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ ρ)
    (hmetric : IsRiemannianMetricIsometry (N := N) ρ) (p q : M) {x : Fin N → ℝ}
    (hx : x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target)
    (hq : ρ ((extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x) ∈
      (extChartAt 𝓘(ℝ, Fin N → ℝ) q).source) :
    IsUnit (coordinateJacobian (isometryChartMap (N := N) ρ p q) x) := by
  change IsUnit (LinearMap.toMatrix' (fderiv ℝ (isometryChartMap (N := N) ρ p q) x).toLinearMap)
  apply Matrix.mulVec_injective_iff_isUnit.mp
  intro v w hvw
  have hd : fderiv ℝ (isometryChartMap (N := N) ρ p q) x v =
      fderiv ℝ (isometryChartMap (N := N) ρ p q) x w := by
    simpa only [LinearMap.toMatrix'_mulVec] using! hvw
  have hphysical := congrArg (coordinateTangentLift q
    (ρ ((extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x))) hd
  rw [coordinateTangentLift_isometry hρ p q hx hq,
    coordinateTangentLift_isometry hρ p q hx hq] at hphysical
  have hlift := hmetric.differential_injective _ hphysical
  let m := (extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x
  let ep := trivializationAt (Fin N → ℝ) (TangentSpace 𝓘(ℝ, Fin N → ℝ)) p
  have hm : m ∈ ep.baseSet := by
    simpa only [ep, TangentBundle.trivializationAt_baseSet, extChartAt_source] using
      (extChartAt 𝓘(ℝ, Fin N → ℝ) p).map_target hx
  have hinv (z : Fin N → ℝ) : ep.continuousLinearMapAt ℝ m (coordinateTangentLift p m z) = z :=
    ep.continuousLinearMapAt_symmL hm z
  have h := congrArg (ep.continuousLinearMapAt ℝ m) hlift
  rw [hinv, hinv] at h
  exact h

omit [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)] in
theorem eventually_isometryChart_overlap {ρ : M → M}
    (hρ : ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ ρ) (p q : M) {x : Fin N → ℝ}
    (hx : x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target)
    (hq : ρ ((extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x) ∈
      (extChartAt 𝓘(ℝ, Fin N → ℝ) q).source) :
    ∀ᶠ y in 𝓝 x, y ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target ∧
      ρ ((extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm y) ∈
        (extChartAt 𝓘(ℝ, Fin N → ℝ) q).source := by
  have hinner := (contMDiffWithinAt_extChartAt_symm_target (n := ∞) p hx).contMDiffAt
    ((isOpen_extChartAt_target p).mem_nhds hx)
  have hc := ((hρ _).comp x hinner).continuousAt
  filter_upwards [(isOpen_extChartAt_target p).mem_nhds hx,
    hc.eventually ((isOpen_extChartAt_source q).mem_nhds hq)] with y hy hyq
  exact ⟨hy, hyq⟩

theorem isometryChartMap_metric_germ {ρ : M → M}
    (hρ : ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ ρ)
    (hmetric : IsRiemannianMetricIsometry (N := N) ρ) (p q : M) {x : Fin N → ℝ}
    (hx : x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target)
    (hq : ρ ((extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x) ∈
      (extChartAt 𝓘(ℝ, Fin N → ℝ) q).source) :
    riemannianChartMetric p =ᶠ[𝓝 x] pullbackMetric (riemannianChartMetric q)
      (isometryChartMap (N := N) ρ p q) (coordinateJacobian (isometryChartMap (N := N) ρ p q)) := by
  filter_upwards [eventually_isometryChart_overlap hρ p q hx hq] with y hy
  ext i j
  have h := isometryChartMap_metric_form hρ hmetric p q hy.1 hy.2 (Pi.single i 1) (Pi.single j 1)
  simpa [tensorEvaluation, pullbackMetric, coordinateJacobian, Pi.single_apply, mul_ite, ite_mul] using h

end BryantVerification.GlobalRadialChart
