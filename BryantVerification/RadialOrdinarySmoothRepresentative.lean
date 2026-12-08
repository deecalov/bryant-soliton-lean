import BryantVerification.RadialOrdinaryR7Adapter
import BryantVerification.GeometricScalarTipGerm

/-! # Higher-order physical representatives from the original smooth geometry -/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold CartesianChart
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} [Nonempty (Fin N)] {M : Type*} [MetricSpace M] [CompleteSpace M]
  [ChartedSpace (Fin N → ℝ) M] [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsRiemannianManifold 𝓘(ℝ, Fin N → ℝ) M]

namespace RotationalIsometryFamily

variable {p : M} (R : RotationalIsometryFamily (N := N) p) {f : M → ℝ}
  (hsol : IsSteadyGradientRicciSoliton (N := N) f)
  (hinv : ∀ Q, (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) →
    ∀ q, f (R.rotation Q q) = f q) (hN : 3 ≤ N) (z a : Fin N) (haz : a ≠ z)

include R hsol hinv hN haz

theorem regularNormalA_smooth_representative :
    HasSmoothRadialRepresentative (regularNormalA (N := N) p z a) := by
  let angular := normalAngularRadiusProfile (N := N) p z a
  have ha : ContDiff ℝ ∞ angular := normalAngularRadiusProfile_contDiff p z a
  have hpos : ∀ r, 0 < angular r := R.angularRadius_positive hsol hinv hN z a haz
  have heven : ∀ r, angular (-r) = angular r := R.angularRadius_even z a haz
  let A : ℝ → ℝ := fun s => Real.exp (squareRadiusExtension 4 (fun r => Real.log (angular r)) s)
  refine ⟨A, (squareRadiusExtension_contDiff 4 (ha.log (fun r => (hpos r).ne'))).exp,
    fun s => Real.exp_pos _, ?_⟩
  intro s hs
  change Real.exp (squareRadiusExtension 4 (fun r => Real.log (angular r)) s) = _
  rw [squareRadiusExtension_eq 4 (ha.log (fun r => (hpos r).ne'))
    (fun r => congrArg Real.log (heven r)) hs, Real.exp_log (hpos _)]
  exact (positiveSquareCoefficient_eq ha heven hpos hs).symm

end RotationalIsometryFamily
end BryantVerification.GlobalRadialChart
