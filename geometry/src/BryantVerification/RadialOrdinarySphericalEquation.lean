import BryantVerification.RadialOrdinarySoliton
import BryantVerification.RadialNormalLocalRank
import BryantVerification.RadialNormalPotentialProfile
import BryantVerification.RadialSphericalLocalEquation

/-! # The spherical equation is derived from the original geometric soliton

The normal map may still have focal points outside the positive region.
Only regularity at the point under consideration is used, and is itself
derived from the actual positive angular Gram coefficient.
-/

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

theorem normalAngularCoefficient_spherical_equation {f : M → ℝ}
    (hsol : IsSteadyGradientRicciSoliton (N := N) f) (p : M)
    (hrot : IsOrthogonallyInvariantTensor (normalPullbackMetric (framedNormalMap (N := N) p)))
    (hfrot : IsOrthogonallyInvariantScalar (fun x => f (framedNormalMap (N := N) p x)))
    (z a : Fin N) (haz : a ≠ z) {s : ℝ} (hs : 0 < s)
    (hA : 0 < normalAngularCoefficient (N := N) p z a s) :
    sphericalSteadyResidual (N : ℝ) (normalAngularCoefficient p z a)
      (deriv (normalPotentialCoefficient f p z)) s = 0 := by
  let A := normalAngularCoefficient (N := N) p z a
  let B := radialLongitudinalCoefficient (normalPullbackMetric (framedNormalMap (N := N) p)) z a
  let Fp := normalPotentialCoefficient (N := N) f p z
  let U : Set ℝ := {t | 0 < t ∧ 0 < A t}
  have hAc : Continuous A := framedNormal_angular_coefficient_continuous p z a
  have hU : IsOpen U := isOpen_Ioi.inter (isOpen_Ioi.preimage hAc)
  have hB : ContDiffOn ℝ ∞ B U := by
    intro t ht
    have hAt := normalAngularCoefficient_contDiffAt (N := N) p z a ht.1
    have hBt : ContDiffAt ℝ ∞ B t := by
      exact (contDiffAt_const.sub hAt).div contDiffAt_id ht.1.ne'
    exact hBt.contDiffWithinAt
  have hFp : ContDiffOn ℝ ∞ Fp U := fun _ ht =>
    (normalPotentialCoefficient_contDiffAt hsol.smooth p z ht.1).contDiffWithinAt
  let x := axisPt z (Real.sqrt s)
  have hsq : CartesianChart.sq x = s := by
    simp only [x, sq_axisPt, Real.mul_self_sqrt hs.le]
  have hd := framedNormalMap_differential_injective_of_angular_pos p hrot z a haz x
    (by simpa only [hsq] using hA)
  have heq := hsol.normal_pullback (framedNormalMap_contMDiff p) hd a a
  have hmetric : normalPullbackMetric (framedNormalMap (N := N) p) = gCart A B :=
    funext fun y => framedNormalPullback_cartesian p hrot z a haz y
  have hpotential : (fun y => f (framedNormalMap p y)) = fun y => Fp (CartesianChart.sq y) :=
    funext fun y => normalPotentialCoefficient_representation f p z hfrot y
  rw [hmetric, hpotential] at heq
  exact sphericalSteadyResidual_of_local_axis_soliton hU hB hFp (fun _ ht => ht.2)
    (normalAngularCoefficient_gauge p z a) hs ⟨hs, hA⟩ z a haz heq

end BryantVerification.GlobalRadialChart
