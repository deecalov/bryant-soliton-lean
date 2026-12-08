import BryantVerification.RadialNormalPullbackMetric
import BryantVerification.RadialRiemannianChartEnergy
import BryantVerification.CoordinateGeodesicJacobian

/-! # The actual normal Gram tensor in an arbitrary target chart -/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Fin N → ℝ) M]
  [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]

noncomputable def normalMapChart (Φ : (Fin N → ℝ) → M) (p : M) (x : Fin N → ℝ) : Fin N → ℝ :=
  extChartAt 𝓘(ℝ, Fin N → ℝ) p (Φ x)

omit [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)] in
theorem normalMapChart_contDiffAt {Φ : (Fin N → ℝ) → M}
    (hΦ : ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ Φ) (p : M) {x : Fin N → ℝ}
    (hx : Φ x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).source) :
    ContDiffAt ℝ ∞ (normalMapChart Φ p) x := by
  have hc := contMDiffAt_extChartAt' (I := 𝓘(ℝ, Fin N → ℝ)) (n := ∞)
    (by simpa only [extChartAt_source] using hx)
  exact (hc.comp x (hΦ x)).contDiffAt

omit [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)] in
theorem normalMapChart_fderiv {Φ : (Fin N → ℝ) → M}
    (hΦ : ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ Φ) (p : M) {x : Fin N → ℝ}
    (hx : Φ x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).source) :
    fderiv ℝ (normalMapChart Φ p) x =
      ((trivializationAt (Fin N → ℝ) (TangentSpace 𝓘(ℝ, Fin N → ℝ)) p).continuousLinearMapAt
        ℝ (Φ x)).comp (show (Fin N → ℝ) →L[ℝ] TangentSpace 𝓘(ℝ, Fin N → ℝ) (Φ x) from
          normalDifferential (E := Fin N → ℝ) Φ x) := by
  have hc := mfderiv_comp x
    (mdifferentiableAt_extChartAt (I := 𝓘(ℝ, Fin N → ℝ))
      (by simpa only [extChartAt_source] using hx))
    (hΦ.mdifferentiable (by simp) x)
  rw [← TangentBundle.continuousLinearMapAt_trivializationAt
    (by simpa only [extChartAt_source] using hx)] at hc
  simpa only [normalMapChart, normalDifferential, mfderiv_eq_fderiv, Function.comp_def] using! hc

theorem coordinateTangentLift_normalMapChart {Φ : (Fin N → ℝ) → M}
    (hΦ : ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ Φ) (p : M) {x : Fin N → ℝ}
    (hx : Φ x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).source) (v : Fin N → ℝ) :
    coordinateTangentLift p (Φ x) (fderiv ℝ (normalMapChart Φ p) x v) =
      normalDifferential Φ x v := by
  rw [normalMapChart_fderiv hΦ p hx]
  apply Bundle.Trivialization.symmL_continuousLinearMapAt
  simpa only [TangentBundle.trivializationAt_baseSet, extChartAt_source] using hx

theorem normalMapChart_jacobian_isUnit {Φ : (Fin N → ℝ) → M}
    (hΦ : ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ Φ) (p : M) {x : Fin N → ℝ}
    (hx : Φ x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).source)
    (hd : Function.Injective (normalDifferential Φ x)) :
    IsUnit (coordinateJacobian (normalMapChart Φ p) x) := by
  change IsUnit (LinearMap.toMatrix' (fderiv ℝ (normalMapChart Φ p) x).toLinearMap)
  apply Matrix.mulVec_injective_iff_isUnit.mp
  intro v w hvw
  have h : fderiv ℝ (normalMapChart Φ p) x v = fderiv ℝ (normalMapChart Φ p) x w := by
    simpa only [LinearMap.toMatrix'_mulVec] using! hvw
  have h' := congrArg (coordinateTangentLift p (Φ x)) h
  rw [coordinateTangentLift_normalMapChart hΦ p hx,
    coordinateTangentLift_normalMapChart hΦ p hx] at h'
  exact hd h'

theorem normalMapChart_metric_form {Φ : (Fin N → ℝ) → M}
    (hΦ : ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ Φ) (p : M) {x : Fin N → ℝ}
    (hx : Φ x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).source) (v w : Fin N → ℝ) :
    tensorEvaluation (normalPullbackMetric Φ x) v w =
      tensorEvaluation (riemannianChartMetric p (normalMapChart Φ p x))
        (fderiv ℝ (normalMapChart Φ p) x v) (fderiv ℝ (normalMapChart Φ p) x w) := by
  have h := riemannianChartMetric_inner_lifts p ((extChartAt _ p).map_source hx)
    (fderiv ℝ (normalMapChart Φ p) x v) (fderiv ℝ (normalMapChart Φ p) x w)
  rw [(extChartAt _ p).left_inv hx, coordinateTangentLift_normalMapChart hΦ p hx,
    coordinateTangentLift_normalMapChart hΦ p hx] at h
  exact (normalPullbackMetric_form Φ x v w).trans h.symm

omit [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)] in
theorem eventually_normalMapChart_source {Φ : (Fin N → ℝ) → M}
    (hΦ : ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ Φ) (p : M) {x : Fin N → ℝ}
    (hx : Φ x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).source) :
    ∀ᶠ y in 𝓝 x, Φ y ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).source :=
  hΦ.continuous.continuousAt.eventually ((isOpen_extChartAt_source p).mem_nhds hx)

theorem normalMapChart_metric_germ {Φ : (Fin N → ℝ) → M}
    (hΦ : ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ Φ) (p : M) {x : Fin N → ℝ}
    (hx : Φ x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).source) :
    normalPullbackMetric Φ =ᶠ[𝓝 x] pullbackMetric (riemannianChartMetric p)
      (normalMapChart Φ p) (coordinateJacobian (normalMapChart Φ p)) := by
  filter_upwards [eventually_normalMapChart_source hΦ p hx] with y hy
  ext i j
  have h := normalMapChart_metric_form hΦ p hy (Pi.single i 1) (Pi.single j 1)
  simpa [tensorEvaluation, pullbackMetric, coordinateJacobian, Pi.single_apply, mul_ite, ite_mul]
    using h

end BryantVerification.GlobalRadialChart
