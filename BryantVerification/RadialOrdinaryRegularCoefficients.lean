import BryantVerification.RadialOrdinaryTipBranch
import BryantVerification.RadialRegularSquareCoefficients

/-! # Regular squared-radius coefficients extracted from ordinary geometry -/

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

noncomputable def regularNormalA (p : M) (z a : Fin N) : ℝ → ℝ :=
  positiveSquareCoefficient (normalAngularRadiusProfile (N := N) p z a)

noncomputable def regularNormalB (p : M) (z a : Fin N) : ℝ → ℝ :=
  regularLongitudinalCoefficient (regularNormalA (N := N) p z a)

noncomputable def regularNormalPotential (f : M → ℝ) (p : M) (z : Fin N) : ℝ → ℝ :=
  squareRadiusExtension 2 (normalPotentialRadiusProfile (N := N) f p z)

theorem regularNormalA_zero (p : M) (z a : Fin N) : regularNormalA (N := N) p z a 0 = 1 :=
  positiveSquareCoefficient_zero (normalAngularRadiusProfile_zero p z a)

theorem regularNormalA_pos (p : M) (z a : Fin N) (s : ℝ) :
    0 < regularNormalA (N := N) p z a s := positiveSquareCoefficient_pos _ s

theorem regularNormal_gauge (p : M) (z a : Fin N) (s : ℝ) :
    regularNormalA (N := N) p z a s + s * regularNormalB p z a s = 1 :=
  regularLongitudinalCoefficient_gauge (regularNormalA_zero p z a) s

theorem regularNormalPotential_contDiff {f : M → ℝ}
    (hf : ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, ℝ) ∞ f) (p : M) (z : Fin N) :
    ContDiff ℝ 2 (regularNormalPotential (N := N) f p z) :=
  squareRadiusExtension_contDiff 2 (normalPotentialRadiusProfile_contDiff hf p z)

namespace RotationalIsometryFamily

variable {p : M} (R : RotationalIsometryFamily (N := N) p) {f : M → ℝ}
  (hsol : IsSteadyGradientRicciSoliton (N := N) f)
  (hinv : ∀ Q, (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) →
    ∀ q, f (R.rotation Q q) = f q) (hN : 3 ≤ N) (z a : Fin N) (haz : a ≠ z)

include R haz in
theorem angularRadius_even (r : ℝ) :
    normalAngularRadiusProfile (N := N) p z a (-r) = normalAngularRadiusProfile p z a r :=
  R.normal_metric_invariant.axis_angular_even z a haz r

include R hsol hinv hN haz in
theorem angularRadius_positive (r : ℝ) : 0 < normalAngularRadiusProfile (N := N) p z a r := by
  have h := R.angular_coefficient_positive hsol hinv hN z a haz (r * r)
  change 0 < normalAngularRadiusProfile p z a (Real.sqrt (r * r)) at h
  rwa [even_sqrt_square (R.angularRadius_even z a haz)] at h

include R hsol hinv hN haz in
theorem regularNormalA_contDiff : ContDiff ℝ 3 (regularNormalA (N := N) p z a) :=
  positiveSquareCoefficient_contDiff (normalAngularRadiusProfile_contDiff p z a)
    (R.angularRadius_positive hsol hinv hN z a haz)

include R hsol hinv hN haz in
theorem regularNormalB_contDiff : ContDiff ℝ 2 (regularNormalB (N := N) p z a) :=
  regularLongitudinalCoefficient_contDiff (R.regularNormalA_contDiff hsol hinv hN z a haz)

include R hsol hinv hN haz in
theorem regularNormalA_eq {s : ℝ} (hs : 0 ≤ s) :
    regularNormalA (N := N) p z a s = normalAngularCoefficient p z a s :=
  positiveSquareCoefficient_eq (normalAngularRadiusProfile_contDiff p z a)
    (R.angularRadius_even z a haz) (R.angularRadius_positive hsol hinv hN z a haz) hs

include R hsol hinv hN haz in
theorem regularNormalB_eq {s : ℝ} (hs : 0 < s) :
    regularNormalB (N := N) p z a s =
      radialLongitudinalCoefficient (normalPullbackMetric (framedNormalMap p)) z a s := by
  change regularLongitudinalCoefficient (regularNormalA p z a) s = _
  rw [regularLongitudinalCoefficient_eq (regularNormalA_zero p z a) hs.ne',
    R.regularNormalA_eq hsol hinv hN z a haz hs.le]
  rfl

include R hinv in
theorem potentialRadius_even (r : ℝ) :
    normalPotentialRadiusProfile (N := N) f p z (-r) = normalPotentialRadiusProfile f p z r := by
  have h := R.normal_potential_invariant hinv (coordinateReflection z)
    (coordinateReflection_orthogonal z) (axisPt z r)
  have heq : orthoMap (coordinateReflection z) (axisPt z r) = axisPt z (-r) := by
    ext i
    rw [orthoMap_coordinateReflection]
    by_cases hi : i = z <;> simp [axisPt, hi]
  rw [heq] at h
  exact h

include R hsol hinv in
theorem regularNormalPotential_eq {s : ℝ} (hs : 0 ≤ s) :
    regularNormalPotential (N := N) f p z s = normalPotentialCoefficient f p z s :=
  squareRadiusExtension_eq 2 (normalPotentialRadiusProfile_contDiff hsol.smooth p z)
    (R.potentialRadius_even hinv z) hs

include R hsol hinv in
theorem regularNormalPotential_representation (x : Fin N → ℝ) :
    f (framedNormalMap p x) = regularNormalPotential f p z (CartesianChart.sq x) := by
  rw [R.regularNormalPotential_eq hsol hinv z (sq_nonneg' x)]
  exact normalPotentialCoefficient_representation f p z (R.normal_potential_invariant hinv) x

include R hsol hinv hN haz in
theorem regularNormalMetric_representation (x : Fin N → ℝ) :
    normalPullbackMetric (framedNormalMap (N := N) p) x =
      gCart (regularNormalA p z a) (regularNormalB p z a) x := by
  rw [framedNormalPullback_cartesian p R.normal_metric_invariant z a haz]
  by_cases hx : x = 0
  · subst x
    ext i j
    simp [gCart, CartesianChart.sq, regularNormalA_zero,
      framedNormal_angular_coefficient_zero]
  · have hs := sq_pos_of_ne_zero hx
    rw [gCart, gCart]
    ext i j
    simp only [Matrix.of_apply, R.regularNormalA_eq hsol hinv hN z a haz hs.le,
      R.regularNormalB_eq hsol hinv hN z a haz hs, normalAngularCoefficient]

include R hsol hinv hN haz in
theorem regularNormalA_tip_jet :
    2 * deriv (regularNormalA (N := N) p z a) 0 =
      deriv (deriv (normalAngularRadiusProfile p z a)) 0 :=
  positiveSquareCoefficient_tip_jet (normalAngularRadiusProfile_contDiff p z a)
    (R.angularRadius_even z a haz) (R.angularRadius_positive hsol hinv hN z a haz)

end RotationalIsometryFamily
end BryantVerification.GlobalRadialChart
