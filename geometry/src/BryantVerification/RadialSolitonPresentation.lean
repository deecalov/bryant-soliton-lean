import BryantVerification.RadialOrdinaryR7Adapter
import BryantVerification.RadialModelDifferential

/-! # A proved normal presentation of the original soliton -/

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

noncomputable def intrinsicMetric (q : M) (v w : Fin N → ℝ) : ℝ :=
  (RiemannianBundle.g (E := fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)).inner q v w

structure NormalSolitonPresentation (p : M) (f : M → ℝ) where
  coefficients : UnscaledGeometricSoliton N
  chart : (Fin N → ℝ) ≃ₘ⟮𝓘(ℝ, Fin N → ℝ), 𝓘(ℝ, Fin N → ℝ)⟯ M
  tip : chart 0 = p
  metric : ∀ x v w : Fin N → ℝ,
    intrinsicMetric (chart x)
      (modelDifferential chart x v)
      (modelDifferential chart x w) =
        gCLM coefficients.A coefficients.B x v w
  potential : ∀ x, f (chart x) = coefficients.Fp (CartesianChart.sq x)

namespace RotationalIsometryFamily

variable [PreconnectedSpace M] {p : M} (R : RotationalIsometryFamily (N := N) p) {f : M → ℝ}
  (hsol : IsSteadyGradientRicciSoliton (N := N) f)
  (hinv : ∀ Q, (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) →
    ∀ q, f (R.rotation Q q) = f q) (hN : 3 ≤ N) (z a : Fin N) (haz : a ≠ z)

noncomputable def presentation
    (hbranch : deriv (deriv (normalAngularRadiusProfile (N := N) p z a)) 0 < 0) :
    NormalSolitonPresentation (N := N) p f where
  coefficients := R.toUnscaledGeometricSoliton hsol hinv hN z a haz hbranch
  chart := R.globalNormalChart hsol hinv hN z a haz hbranch
  tip := framedNormalMap_zero p
  metric := by
    intro x v w
    change (RiemannianBundle.g (E := fun q : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) q)).inner
      (framedNormalMap p x)
      (normalDifferential (framedNormalMap p) x v) (normalDifferential (framedNormalMap p) x w) = _
    rw [← normalPullbackMetric_form, R.regularNormalMetric_representation hsol hinv hN z a haz x]
    exact (gCLM_apply _ _ x v w).symm
  potential := R.regularNormalPotential_representation hsol hinv z

noncomputable def presentation_of_positive_tip
    (htip : 0 < tensorEvaluation (riemannianRicciTensor (N := N) p)
      (normalFrameEquiv p (Pi.single z 1)) (normalFrameEquiv p (Pi.single z 1))) :
    NormalSolitonPresentation (N := N) p f :=
  R.presentation hsol hinv hN z a haz ((R.tip_ricci_branch_iff hsol hinv hN z a haz).mp htip)

end RotationalIsometryFamily
end BryantVerification.GlobalRadialChart
