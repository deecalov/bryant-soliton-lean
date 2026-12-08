import BryantVerification.RadialOrdinarySphericalEquation

/-! # Global normal regularity from the ordinary complete rotational soliton

The only geometric inputs are the smooth ambient metric, completeness, the
steady soliton tensor equation, and the standard rotational isometries and
invariant potential. No normal-family or rank certificate is supplied.
-/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold CartesianChart Module
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} [Nonempty (Fin N)] {M : Type*} [MetricSpace M] [CompleteSpace M]
  [ChartedSpace (Fin N → ℝ) M] [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsRiemannianManifold 𝓘(ℝ, Fin N → ℝ) M]

structure RotationalIsometryFamily (p : M) where
  rotation : Matrix (Fin N) (Fin N) ℝ → M → M
  smooth : ∀ Q, (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) →
    ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ (rotation Q)
  metric : ∀ Q, (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) →
    IsRiemannianMetricIsometry (N := N) (rotation Q)
  fixed : ∀ Q, (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) → rotation Q p = p
  tangent : ∀ Q, (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) → ∀ x,
    mfderiv 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) (rotation Q) p (normalFrameEquiv p x) =
      normalFrameEquiv p (orthoMap Q x)

namespace RotationalIsometryFamily

variable {p : M} (R : RotationalIsometryFamily (N := N) p)

theorem normal_equivariant (Q : Matrix (Fin N) (Fin N) ℝ)
    (hQ : ∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) (x : Fin N → ℝ) :
    R.rotation Q (framedNormalMap (N := N) p x) = framedNormalMap p (orthoMap Q x) :=
  framedNormalMap_equivariant (R.smooth Q hQ) (R.metric Q hQ) p (R.fixed Q hQ)
    (matrixAction Q) (R.tangent Q hQ) x

include R in
theorem normal_metric_invariant :
    IsOrthogonallyInvariantTensor (normalPullbackMetric (framedNormalMap (N := N) p)) :=
  framedNormalPullback_rotational p R.rotation R.smooth R.metric R.fixed R.tangent

theorem normal_potential_invariant {f : M → ℝ}
    (hinv : ∀ Q, (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) →
      ∀ q, f (R.rotation Q q) = f q) :
    IsOrthogonallyInvariantScalar (fun x => f (framedNormalMap (N := N) p x)) := by
  intro Q hQ x
  change f (framedNormalMap p (orthoMap Q x)) = f (framedNormalMap p x)
  rw [← R.normal_equivariant Q hQ x, hinv Q hQ]

theorem angular_coefficient_positive {f : M → ℝ}
    (hsol : IsSteadyGradientRicciSoliton (N := N) f)
    (hinv : ∀ Q, (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) →
      ∀ q, f (R.rotation Q q) = f q) (hN : 3 ≤ N) (z a : Fin N) (haz : a ≠ z) :
    ∀ s, 0 < normalAngularCoefficient (N := N) p z a s := by
  have hn : (2 : ℝ) < N := by exact_mod_cast (show 2 < N by omega)
  exact normalAngularCoefficient_positive_of_spherical_equation p z a hn
    (deriv (normalPotentialCoefficient f p z))
    (fun _ hs hA => normalAngularCoefficient_spherical_equation hsol p
      R.normal_metric_invariant (R.normal_potential_invariant hinv) z a haz hs hA)

theorem normal_differential_bijective {f : M → ℝ}
    (hsol : IsSteadyGradientRicciSoliton (N := N) f)
    (hinv : ∀ Q, (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) →
      ∀ q, f (R.rotation Q q) = f q) (hN : 3 ≤ N) (z a : Fin N) (haz : a ≠ z)
    (x : Fin N → ℝ) : Function.Bijective (normalDifferential (framedNormalMap (N := N) p) x) := by
  have hn : (2 : ℝ) < N := by exact_mod_cast (show 2 < N by omega)
  exact framedNormalMap_differential_bijective_of_spherical_equation p R.normal_metric_invariant z a haz hn
    (deriv (normalPotentialCoefficient f p z))
    (fun _ hs hA => normalAngularCoefficient_spherical_equation hsol p
      R.normal_metric_invariant (R.normal_potential_invariant hinv) z a haz hs hA) x

theorem normal_angular_image_rank {f : M → ℝ}
    (hsol : IsSteadyGradientRicciSoliton (N := N) f)
    (hinv : ∀ Q, (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) →
      ∀ q, f (R.rotation Q q) = f q) (hN : 3 ≤ N) (z a : Fin N) (haz : a ≠ z)
    {x : Fin N → ℝ} (hx : x ≠ 0) :
    finrank ℝ (((normalDifferential (framedNormalMap (N := N) p) x).toLinearMap).comp
      (rotationTangent x)).range = N - 1 := by
  have hn : (2 : ℝ) < N := by exact_mod_cast (show 2 < N by omega)
  exact framedNormalMap_angular_image_rank_of_spherical_equation p R.normal_metric_invariant z a haz hn
    (deriv (normalPotentialCoefficient f p z))
    (fun _ hs hA => normalAngularCoefficient_spherical_equation hsol p
      R.normal_metric_invariant (R.normal_potential_invariant hinv) z a haz hs hA) hx

end RotationalIsometryFamily
end BryantVerification.GlobalRadialChart
