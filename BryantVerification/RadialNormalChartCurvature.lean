import BryantVerification.RadialNormalChartPullback
import BryantVerification.RadialRiemannianChartInverse
import BryantVerification.CoordinateGeodesicHessianPullback

/-! # Actual Ricci and Hessian pullbacks from the ambient Riemannian manifold -/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Fin N → ℝ) M]
  [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]

noncomputable def riemannianChartPotential (f : M → ℝ) (p : M) (x : Fin N → ℝ) : ℝ :=
  f ((extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x)

omit [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)] in
theorem riemannianChartPotential_contDiffAt {f : M → ℝ}
    (hf : ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, ℝ) ∞ f) (p : M) {x : Fin N → ℝ}
    (hx : x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target) :
    ContDiffAt ℝ ∞ (riemannianChartPotential f p) x := by
  have hc := (contMDiffWithinAt_extChartAt_symm_target (n := ∞) p hx).contMDiffAt
    ((isOpen_extChartAt_target p).mem_nhds hx)
  exact ((hf _).comp x hc).contDiffAt

theorem normalMapChart_ricci {Φ : (Fin N → ℝ) → M}
    (hΦ : ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ Φ) (p : M) {x : Fin N → ℝ}
    (hx : Φ x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).source)
    (hd : Function.Injective (normalDifferential Φ x)) (σ ν : Fin N) :
    ricci (normalPullbackMetric Φ) (fun y => (normalPullbackMetric Φ y)⁻¹) x σ ν =
      ∑ a, ∑ b, ricci (riemannianChartMetric p) (riemannianChartInverse p)
        (normalMapChart Φ p x) b a * coordinateJacobian (normalMapChart Φ p) x a ν *
          coordinateJacobian (normalMapChart Φ p) x b σ := by
  have hsource := eventually_normalMapChart_source hΦ p hx
  have htarget := (extChartAt 𝓘(ℝ, Fin N → ℝ) p).map_source hx
  exact ricci_of_smooth_metric_pullback
    (hsource.mono fun _ hy => normalMapChart_contDiffAt hΦ p hy)
    (normalMapChart_jacobian_isUnit hΦ p hx hd)
    (hsource.mono fun _ hy => riemannianChartMetric_contDiffAt p ((extChartAt _ p).map_source hy))
    (riemannianChartInverse_contDiffAt p htarget) (riemannianChartMetric_symm p)
    (hsource.mono fun _ hy => riemannianChartInverse_symm p ((extChartAt _ p).map_source hy))
    (hsource.mono fun _ hy => riemannianChartInverse_identity p ((extChartAt _ p).map_source hy))
    (normalMapChart_metric_germ hΦ p hx) σ ν

omit [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)] in
theorem normalMapChart_potential_germ (f : M → ℝ) {Φ : (Fin N → ℝ) → M}
    (hΦ : ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ Φ) (p : M) {x : Fin N → ℝ}
    (hx : Φ x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).source) :
    (fun y => f (Φ y)) =ᶠ[𝓝 x] fun y => riemannianChartPotential f p (normalMapChart Φ p y) := by
  filter_upwards [eventually_normalMapChart_source hΦ p hx] with y hy
  simp only [riemannianChartPotential, normalMapChart, (extChartAt _ p).left_inv hy]

theorem normalMapChart_hessian {f : M → ℝ} {Φ : (Fin N → ℝ) → M}
    (hf : ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, ℝ) ∞ f)
    (hΦ : ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ Φ) (p : M) {x : Fin N → ℝ}
    (hx : Φ x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).source)
    (hd : Function.Injective (normalDifferential Φ x)) (i j : Fin N) :
    hess (normalPullbackMetric Φ) (fun y => (normalPullbackMetric Φ y)⁻¹) (fun y => f (Φ y)) x i j =
      ∑ a, ∑ b, hess (riemannianChartMetric p) (riemannianChartInverse p)
        (riemannianChartPotential f p) (normalMapChart Φ p x) a b *
          coordinateJacobian (normalMapChart Φ p) x a i * coordinateJacobian (normalMapChart Φ p) x b j := by
  have htarget := (extChartAt 𝓘(ℝ, Fin N → ℝ) p).map_source hx
  rw [hess_eq_of_metric_potential_germ (Filter.EventuallyEq.rfl) rfl
    (normalMapChart_potential_germ f hΦ p hx)]
  exact hess_of_smooth_metric_pullback (normalMapChart_contDiffAt hΦ p hx)
    (riemannianChartPotential_contDiffAt hf p htarget) (normalMapChart_jacobian_isUnit hΦ p hx hd)
    (riemannianChartMetric_contDiffAt p htarget) (riemannianChartMetric_symm p)
    (riemannianChartInverse_symm p htarget) (riemannianChartInverse_identity p htarget)
    (normalMapChart_metric_germ hΦ p hx) i j

end BryantVerification.GlobalRadialChart
