import BryantVerification.RadialOrdinaryRicciPositive
import BryantVerification.RadialPotentialSquareJets
import BryantVerification.RadialPotentialGrowth

/-! # The radial exhaustion and its convexity are derived from the ordinary soliton -/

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

noncomputable def negativeNormalPotential (f : M → ℝ) (p : M) (z : Fin N) (r : ℝ) : ℝ :=
  -normalPotentialRadiusProfile (N := N) f p z r

theorem negativeNormalPotential_contDiff {f : M → ℝ}
    (hf : ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, ℝ) ∞ f) (p : M) (z : Fin N) :
    ContDiff ℝ ∞ (negativeNormalPotential (N := N) f p z) :=
  (normalPotentialRadiusProfile_contDiff hf p z).neg

theorem negativeNormalPotential_even (f : M → ℝ) (p : M) (z : Fin N)
    (hrot : IsOrthogonallyInvariantScalar (fun x => f (framedNormalMap (N := N) p x))) (r : ℝ) :
    negativeNormalPotential (N := N) f p z (-r) = negativeNormalPotential f p z r := by
  have hp : orthoMap (coordinateReflection z) (axisPt z r) = axisPt z (-r) := by
    ext i
    rw [orthoMap_coordinateReflection]
    by_cases hiz : i = z <;> simp [axisPt, hiz]
  have h := hrot (coordinateReflection z) (coordinateReflection_orthogonal z) (axisPt z r)
  rw [hp] at h
  exact congrArg Neg.neg h

theorem negativeNormalPotential_square_germ (f : M → ℝ) (p : M) (z : Fin N) {r : ℝ} (hr : 0 < r) :
    negativeNormalPotential (N := N) f p z =ᶠ[𝓝 r]
      fun t => -normalPotentialCoefficient f p z (t * t) := by
  filter_upwards [Ioi_mem_nhds hr] with t ht
  unfold negativeNormalPotential normalPotentialCoefficient
  rw [Real.sqrt_mul_self ht.le]

namespace RotationalIsometryFamily

variable {p : M} (R : RotationalIsometryFamily (N := N) p) {f : M → ℝ}
  (hsol : IsSteadyGradientRicciSoliton (N := N) f)
  (hinv : ∀ Q, (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) →
    ∀ q, f (R.rotation Q q) = f q) (hN : 3 ≤ N) (z a : Fin N) (haz : a ≠ z)

include R hsol hinv hN haz

theorem negative_potential_second_deriv {r : ℝ} (hr : 0 < r) :
    deriv (deriv (negativeNormalPotential (N := N) f p z)) r =
      -((N : ℝ) - 1) * (R.radiusData hsol hinv hN z a haz).K (r * r) := by
  let c := R.radiusData hsol hinv hN z a haz
  have hs : 0 < r * r := mul_pos hr hr
  rw [(negativeNormalPotential_square_germ f p z hr).deriv.deriv_eq]
  simp only [deriv.fun_neg', deriv.fun_neg]
  rw [second_deriv_comp_square (normalPotentialCoefficient_contDiffAt hsol.smooth p z hs)]
  have heq := c.radial (r * r) hs
  change 2 * deriv c.F (r * r) + 4 * (r * r) * deriv (deriv c.F) (r * r) -
    ((N : ℝ) - 1) * radialProfileSlope c.A (deriv c.A) (deriv (deriv c.A)) (r * r) = 0 at heq
  rw [← (c.K_germ hs).eq_of_nhds] at heq
  change 2 * deriv (normalPotentialCoefficient f p z) (r * r) +
    4 * (r * r) * deriv (deriv (normalPotentialCoefficient f p z)) (r * r) -
      ((N : ℝ) - 1) * c.K (r * r) = 0 at heq
  linarith

noncomputable def convexPotential
    (hbranch : deriv (deriv (normalAngularRadiusProfile (N := N) p z a)) 0 < 0) : ConvexRadialPotential where
  value := negativeNormalPotential f p z
  slope := deriv (negativeNormalPotential f p z)
  second := deriv (deriv (negativeNormalPotential f p z))
  derivative := fun r _ => ((negativeNormalPotential_contDiff hsol.smooth p z).differentiable (by simp) r).hasDerivAt
  slope_derivative := fun r _ =>
    (((contDiff_infty_iff_deriv.mp (negativeNormalPotential_contDiff hsol.smooth p z)).2).differentiable
      (by simp) r).hasDerivAt
  critical := deriv_zero_of_smooth_even (negativeNormalPotential_contDiff hsol.smooth p z)
    (negativeNormalPotential_even f p z (R.normal_potential_invariant hinv))
  strict_convexity := by
    intro r hr
    rw [R.negative_potential_second_deriv hsol hinv hN z a haz hr]
    have hK := (R.radiusData_curvature_signs hsol hinv hN z a haz hbranch).1 (r * r) (mul_self_nonneg r)
    have hn : (2 : ℝ) < N := by exact_mod_cast (show 2 < N by omega)
    exact mul_pos_of_neg_of_neg (by linarith) hK

end RotationalIsometryFamily
end BryantVerification.GlobalRadialChart
