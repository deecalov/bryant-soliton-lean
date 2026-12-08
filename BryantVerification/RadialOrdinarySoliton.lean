import BryantVerification.RadialNormalChartCurvature

/-! # The ordinary geometric steady gradient soliton equation

This predicate is the smooth potential and Ric + Hess f = 0, expressed in
the actual tangent frames of the ambient atlas. No normal family, rank,
radial coefficient, sign, or growth certificate is included.
-/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Fin N → ℝ) M]
  [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]

structure IsSteadyGradientRicciSoliton (f : M → ℝ) : Prop where
  smooth : ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, ℝ) ∞ f
  equation : ∀ (p : M) (x : Fin N → ℝ), x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target →
    ∀ i j, ricci (riemannianChartMetric p) (riemannianChartInverse p) x i j +
      hess (riemannianChartMetric p) (riemannianChartInverse p) (riemannianChartPotential f p) x i j = 0

theorem IsSteadyGradientRicciSoliton.normal_pullback {f : M → ℝ}
    (hsol : IsSteadyGradientRicciSoliton (N := N) f) {Φ : (Fin N → ℝ) → M}
    (hΦ : ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ Φ) {x : Fin N → ℝ}
    (hd : Function.Injective (normalDifferential Φ x)) (σ ν : Fin N) :
    ricci (normalPullbackMetric Φ) (fun y => (normalPullbackMetric Φ y)⁻¹) x σ ν +
      hess (normalPullbackMetric Φ) (fun y => (normalPullbackMetric Φ y)⁻¹)
        (fun y => f (Φ y)) x σ ν = 0 := by
  let p := Φ x
  have hx : Φ x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).source := mem_extChartAt_source p
  rw [normalMapChart_ricci hΦ p hx hd σ ν,
    normalMapChart_hessian hsol.smooth hΦ p hx hd σ ν]
  have hswap : (∑ a, ∑ b, hess (riemannianChartMetric p) (riemannianChartInverse p)
      (riemannianChartPotential f p) (normalMapChart Φ p x) a b *
        coordinateJacobian (normalMapChart Φ p) x a σ * coordinateJacobian (normalMapChart Φ p) x b ν) =
      ∑ a, ∑ b, hess (riemannianChartMetric p) (riemannianChartInverse p)
        (riemannianChartPotential f p) (normalMapChart Φ p x) b a *
          coordinateJacobian (normalMapChart Φ p) x a ν * coordinateJacobian (normalMapChart Φ p) x b σ := by
    rw [Finset.sum_comm]
    exact Finset.sum_congr rfl fun a _ => Finset.sum_congr rfl fun b _ => by ring
  rw [hswap, ← Finset.sum_add_distrib]
  apply Finset.sum_eq_zero
  intro a _
  rw [← Finset.sum_add_distrib]
  apply Finset.sum_eq_zero
  intro b _
  have heq := hsol.equation p (normalMapChart Φ p x) ((extChartAt _ p).map_source hx) b a
  rw [← add_mul, ← add_mul, heq, zero_mul, zero_mul]

end BryantVerification.GlobalRadialChart
