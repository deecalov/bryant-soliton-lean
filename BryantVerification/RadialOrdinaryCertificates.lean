import BryantVerification.RadialOrdinaryGlobalChart
import BryantVerification.RadialStandardGeometry

/-! # The former normal-geometry certificates are all derived

The orbit field below is the derivative of the actual ambient rotation
orbit. This constructs the existing R8 interface from ordinary soliton
geometry, rather than requiring any of its certificates as hypotheses.
-/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold CartesianChart
open scoped Topology Manifold ContDiff Bundle Matrix.Norms.Operator

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} [Nonempty (Fin N)] {M : Type*} [MetricSpace M] [CompleteSpace M]
  [ChartedSpace (Fin N → ℝ) M] [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsRiemannianManifold 𝓘(ℝ, Fin N → ℝ) M] [PreconnectedSpace M]

namespace RotationalIsometryFamily

variable {p : M} (R : RotationalIsometryFamily (N := N) p) {f : M → ℝ}
  (hsol : IsSteadyGradientRicciSoliton (N := N) f)
  (hinv : ∀ Q, (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) →
    ∀ q, f (R.rotation Q q) = f q) (hN : 3 ≤ N) (z a : Fin N) (haz : a ≠ z)
  (hbranch : deriv (deriv (normalAngularRadiusProfile (N := N) p z a)) 0 < 0)

noncomputable def standardGeometry : StandardRotationalGeometry N M where
  toRotationalNormalData := R.normalData hsol hinv hN z a haz hbranch
  metric := RiemannianBundle.g
  rotation_metric := fun Q hQ x v w =>
    framedNormalMap_metric_invariant (R.smooth Q hQ) (R.metric Q hQ) p (R.fixed Q hQ)
      (matrixAction Q) (R.tangent Q hQ) x v w
  orbit := fun q => (mfderiv 𝓘(ℝ, Matrix (Fin N) (Fin N) ℝ) 𝓘(ℝ, Fin N → ℝ)
    (R.orbitParameterAt q) 0).toLinearMap
  principal_rank := fun _ hq => R.orbit_rank_everywhere hsol hinv hN z a haz hbranch hq
  differential_equivariance := by
    intro x
    exact congrArg ContinuousLinearMap.toLinearMap (R.orbitParameter_mfderiv x).symm
  gauss := framedNormalMap_gauss p
  tip_regular := framedNormalMap_tip_regular p

theorem standardGeometry_normal (x : Fin N → ℝ) :
    (R.standardGeometry hsol hinv hN z a haz hbranch).normal x = framedNormalMap p x := rfl

end RotationalIsometryFamily
end BryantVerification.GlobalRadialChart
