import BryantVerification.RadialOrdinaryConvexPotential
import BryantVerification.RadialOrdinaryOrbitRank
import BryantVerification.RadialNormalCoordinates

/-! # The ordinary complete rotational soliton supplies the global radial chart

Normal data, convex exhaustion, regularity, properness and the smooth global
inverse are derived. The negative initial branch is scale free.
-/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold CartesianChart Module
open scoped Topology Manifold ContDiff Bundle Matrix.Norms.Operator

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
  (hbranch : deriv (deriv (normalAngularRadiusProfile (N := N) p z a)) 0 < 0)

noncomputable def normalData : RotationalNormalData N M where
  tip := p
  axis := z
  normal := framedNormalMap p
  normal_zero := framedNormalMap_zero p
  smooth_normal := framedNormalMap_contMDiff p
  potential := fun q => -f q
  potential_continuous := hsol.smooth.continuous.neg
  rotations := R.rotation
  normal_equivariant := fun Q hQ x => (R.normal_equivariant Q hQ x).symm
  potential_invariant := fun Q hQ q => congrArg Neg.neg (hinv Q hQ q)
  radial := R.convexPotential hsol hinv hN z a haz hbranch
  potential_on_axis := fun _ => rfl

variable [PreconnectedSpace M]

include R hsol hinv hN haz hbranch

theorem normal_bijective : Function.Bijective (framedNormalMap (N := N) p) :=
  (R.normalData hsol hinv hN z a haz hbranch).normal_bijective
    (R.normal_differential_bijective hsol hinv hN z a haz)

noncomputable def globalNormalChart :
    (Fin N → ℝ) ≃ₘ⟮𝓘(ℝ, Fin N → ℝ), 𝓘(ℝ, Fin N → ℝ)⟯ M :=
  (R.normalData hsol hinv hN z a haz hbranch).globalChart
    (R.normal_differential_bijective hsol hinv hN z a haz)

theorem globalNormalChart_apply (x : Fin N → ℝ) :
    R.globalNormalChart hsol hinv hN z a haz hbranch x = framedNormalMap p x := rfl

theorem intrinsic_ricci_positive (q : M) (v : Fin N → ℝ) (hv : v ≠ 0) :
    0 < tensorEvaluation (riemannianRicciTensor q) v v := by
  obtain ⟨x, hx⟩ := (R.normal_bijective hsol hinv hN z a haz hbranch).2 q
  have h := R.intrinsic_ricci_positive_on_normal_image hsol hinv hN z a haz hbranch x v hv
  rwa [hx] at h

noncomputable def orbitParameterAt (q : M) (K : Matrix (Fin N) (Fin N) ℝ) : M :=
  R.rotation (rotationExponential K) q

theorem orbit_rank_everywhere {q : M} (hq : q ≠ p) :
    finrank ℝ (mfderiv 𝓘(ℝ, Matrix (Fin N) (Fin N) ℝ) 𝓘(ℝ, Fin N → ℝ)
      (R.orbitParameterAt q) 0).toLinearMap.range = N - 1 := by
  obtain ⟨x, hx⟩ := (R.normal_bijective hsol hinv hN z a haz hbranch).2 q
  have hx0 : x ≠ 0 := by
    intro hz
    apply hq
    rw [← hx, hz, framedNormalMap_zero]
  have h := R.orbit_rank hsol hinv hN z a haz hx0
  have heq : R.orbitParameter x = R.orbitParameterAt q := by
    funext K
    change R.rotation (rotationExponential K) (framedNormalMap p x) = R.rotation (rotationExponential K) q
    rw [hx]
  rwa [heq] at h

end RotationalIsometryFamily
end BryantVerification.GlobalRadialChart
