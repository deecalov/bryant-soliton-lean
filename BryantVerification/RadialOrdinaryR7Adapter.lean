import BryantVerification.RadialOrdinaryRegularCoefficients
import BryantVerification.GeometricSolitonHomothety

/-! # The ordinary complete rotational soliton supplies the R7 input class -/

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

theorem regularNormal_coefficients :
    CoefficientData (regularNormalA p z a) (deriv (regularNormalA p z a))
      (deriv (deriv (regularNormalA p z a))) (regularNormalB p z a)
      (deriv (regularNormalB p z a)) (deriv (deriv (regularNormalB p z a))) :=
  coefficientData_of_regular_positive_gauge (R.regularNormalA_contDiff hsol hinv hN z a haz)
    (regularNormalA_pos p z a) (regularNormalA_zero p z a)

theorem regularNormal_tensor_equation (x : Fin N → ℝ) (i j : Fin N) :
    ricci (gCart (regularNormalA p z a) (regularNormalB p z a))
      (ginvCart (regularNormalA p z a) (regularNormalB p z a)) x i j +
    hess (gCart (regularNormalA p z a) (regularNormalB p z a))
      (ginvCart (regularNormalA p z a) (regularNormalB p z a))
      (fun y => regularNormalPotential f p z (CartesianChart.sq y)) x i j = 0 := by
  have h := hsol.normal_pullback (framedNormalMap_contMDiff p)
    (R.normal_differential_bijective hsol hinv hN z a haz x).1 i j
  have hmetric : normalPullbackMetric (framedNormalMap (N := N) p) =
      gCart (regularNormalA p z a) (regularNormalB p z a) :=
    funext (R.regularNormalMetric_representation hsol hinv hN z a haz)
  have hpotential : (fun y => f (framedNormalMap p y)) =
      fun y => regularNormalPotential f p z (CartesianChart.sq y) :=
    funext (R.regularNormalPotential_representation hsol hinv z)
  have hinverse : (fun y => (gCart (N := N) (regularNormalA p z a) (regularNormalB p z a) y)⁻¹) =
      ginvCart (regularNormalA p z a) (regularNormalB p z a) := by
    funext y
    exact gCart_inverse_eq y (regularNormalA_pos p z a _).ne' (regularNormal_gauge p z a _)
  rwa [hmetric, hpotential, hinverse] at h

noncomputable def toUnscaledGeometricSoliton
    (hbranch : deriv (deriv (normalAngularRadiusProfile (N := N) p z a)) 0 < 0) :
    UnscaledGeometricSoliton N where
  A := regularNormalA p z a
  A1 := deriv (regularNormalA p z a)
  A2 := deriv (deriv (regularNormalA p z a))
  B := regularNormalB p z a
  B1 := deriv (regularNormalB p z a)
  B2 := deriv (deriv (regularNormalB p z a))
  Fp := regularNormalPotential f p z
  F1 := deriv (regularNormalPotential f p z)
  F2 := deriv (deriv (regularNormalPotential f p z))
  dimension := hN
  coefficients := R.regularNormal_coefficients hsol hinv hN z a haz
  A_zero := regularNormalA_zero p z a
  A_pos := regularNormalA_pos p z a
  potential := fun s => ((regularNormalPotential_contDiff hsol.smooth p z).differentiable
    (by norm_num) s).hasDerivAt
  potential_derivative := fun s =>
    (show ContDiff ℝ 1 (deriv (regularNormalPotential f p z)) from
      (regularNormalPotential_contDiff hsol.smooth p z).deriv').differentiable
        (by norm_num) s |>.hasDerivAt
  soliton := R.regularNormal_tensor_equation hsol hinv hN z a haz
  tip_negative := by
    have h := R.regularNormalA_tip_jet hsol hinv hN z a haz
    linarith

noncomputable def toUnscaledGeometricSoliton_of_positive_tip
    (htip : 0 < tensorEvaluation (riemannianRicciTensor (N := N) p)
      (normalFrameEquiv p (Pi.single z 1)) (normalFrameEquiv p (Pi.single z 1))) :
    UnscaledGeometricSoliton N :=
  R.toUnscaledGeometricSoliton hsol hinv hN z a haz
    ((R.tip_ricci_branch_iff hsol hinv hN z a haz).mp htip)

theorem homothetic_model_coordinates
    (hbranch : deriv (deriv (normalAngularRadiusProfile (N := N) p z a)) 0 < 0)
    (d : BryantSolitonData N) :
    CartesianSolitonHomothetic N (regularNormalA p z a) (regularNormalB p z a)
      (regularNormalPotential f p z) d.A d.B d.Fp :=
  (R.toUnscaledGeometricSoliton hsol hinv hN z a haz hbranch).homothetic_model d

end RotationalIsometryFamily
end BryantVerification.GlobalRadialChart
