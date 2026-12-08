import BryantVerification.RadialOrdinaryNormalRank
import BryantVerification.RadialSteadyRadiusData
import BryantVerification.RadialRadialTensorEquation

/-! # Both scalar equations and their tip regularity come from the ordinary soliton -/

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

theorem normalAngularRadiusProfile_deriv_zero (p : M)
    (hrot : IsOrthogonallyInvariantTensor (normalPullbackMetric (framedNormalMap (N := N) p)))
    (z a : Fin N) (haz : a ≠ z) : deriv (normalAngularRadiusProfile (N := N) p z a) 0 = 0 := by
  let v := normalAngularRadiusProfile (N := N) p z a
  have hd := ((normalAngularRadiusProfile_contDiff (N := N) p z a).differentiable (by simp) 0).hasDerivAt
  have hd0 : HasDerivAt v (deriv v 0) (-(0 : ℝ)) := by simpa only [neg_zero] using hd
  have hneg := hd0.comp 0 (hasDerivAt_neg (0 : ℝ))
  have heq : (fun r => v (-r)) = v := funext fun r => hrot.axis_angular_even z a haz r
  change HasDerivAt (fun r => v (-r)) (deriv v 0 * (-1)) 0 at hneg
  rw [heq] at hneg
  have h := hd.unique hneg
  change deriv v 0 = 0
  linarith

theorem normalAngularCoefficient_radial_equation {f : M → ℝ}
    (hsol : IsSteadyGradientRicciSoliton (N := N) f) (p : M)
    (hrot : IsOrthogonallyInvariantTensor (normalPullbackMetric (framedNormalMap (N := N) p)))
    (hfrot : IsOrthogonallyInvariantScalar (fun x => f (framedNormalMap (N := N) p x)))
    (z a : Fin N) (haz : a ≠ z)
    (hpos : ∀ s, 0 < normalAngularCoefficient (N := N) p z a s) {s : ℝ} (hs : 0 < s) :
    2 * deriv (normalPotentialCoefficient f p z) s + 4 * s * deriv (deriv (normalPotentialCoefficient f p z)) s -
      ((N : ℝ) - 1) * radialProfileSlope (normalAngularCoefficient p z a)
        (deriv (normalAngularCoefficient p z a)) (deriv (deriv (normalAngularCoefficient p z a))) s = 0 := by
  let A := normalAngularCoefficient (N := N) p z a
  let B := radialLongitudinalCoefficient (normalPullbackMetric (framedNormalMap (N := N) p)) z a
  let Fp := normalPotentialCoefficient (N := N) f p z
  have hB : ContDiffOn ℝ ∞ B (Ioi 0) := by
    intro t ht
    have hAt := normalAngularCoefficient_contDiffAt (N := N) p z a ht
    have hBt : ContDiffAt ℝ ∞ B t := (contDiffAt_const.sub hAt).div contDiffAt_id ht.ne'
    exact hBt.contDiffWithinAt
  have hFp : ContDiffOn ℝ ∞ Fp (Ioi 0) := fun _ ht =>
    (normalPotentialCoefficient_contDiffAt hsol.smooth p z ht).contDiffWithinAt
  let x := axisPt z (Real.sqrt s)
  have hd := framedNormalMap_differential_injective_of_angular_pos p hrot z a haz x (hpos _)
  have heq := hsol.normal_pullback (framedNormalMap_contMDiff p) hd z z
  have hmetric : normalPullbackMetric (framedNormalMap (N := N) p) = gCart A B :=
    funext fun y => framedNormalPullback_cartesian p hrot z a haz y
  have hpotential : (fun y => f (framedNormalMap p y)) = fun y => Fp (CartesianChart.sq y) :=
    funext fun y => normalPotentialCoefficient_representation f p z hfrot y
  rw [hmetric, hpotential] at heq
  exact radialEquation_of_local_axis_soliton isOpen_Ioi hB hFp (fun t _ => hpos t)
    (normalAngularCoefficient_gauge p z a) hs hs z heq

namespace RotationalIsometryFamily

variable {p : M} (R : RotationalIsometryFamily (N := N) p) {f : M → ℝ}
  (hsol : IsSteadyGradientRicciSoliton (N := N) f)
  (hinv : ∀ Q, (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) →
    ∀ q, f (R.rotation Q q) = f q) (hN : 3 ≤ N) (z a : Fin N) (haz : a ≠ z)

noncomputable def radiusData : RadialSteadyRadiusData (N : ℝ) where
  a := normalAngularRadiusProfile p z a
  smooth := normalAngularRadiusProfile_contDiff p z a
  tip := normalAngularRadiusProfile_zero p z a
  tip_deriv := normalAngularRadiusProfile_deriv_zero p R.normal_metric_invariant z a haz
  positive := R.angular_coefficient_positive hsol hinv hN z a haz
  F := normalPotentialCoefficient f p z
  potential_smooth := fun _ hs => normalPotentialCoefficient_contDiffAt hsol.smooth p z hs
  radial := fun _ hs => normalAngularCoefficient_radial_equation hsol p R.normal_metric_invariant
    (R.normal_potential_invariant hinv) z a haz (R.angular_coefficient_positive hsol hinv hN z a haz) hs
  spherical := fun s hs => normalAngularCoefficient_spherical_equation hsol p R.normal_metric_invariant
    (R.normal_potential_invariant hinv) z a haz hs (R.angular_coefficient_positive hsol hinv hN z a haz s)

theorem radiusData_curvature_signs
    (hbranch : deriv (deriv (normalAngularRadiusProfile (N := N) p z a)) 0 < 0) :
    (∀ s, 0 ≤ s → (R.radiusData hsol hinv hN z a haz).K s < 0) ∧
      (∀ s, 0 < s → (R.radiusData hsol hinv hN z a haz).H s < 1) := by
  apply (R.radiusData hsol hinv hN z a haz).curvature_signs ?_ hbranch
  exact_mod_cast (show 2 < N by omega)

end RotationalIsometryFamily
end BryantVerification.GlobalRadialChart
