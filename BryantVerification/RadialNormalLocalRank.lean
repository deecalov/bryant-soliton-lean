import BryantVerification.RadialNormalNoFocal

/-! # Local normal regularity on the positive angular region

This implication is pointwise. In particular it does not use the later
no-collapse theorem or presuppose a global radial chart.
-/

namespace BryantVerification

open CartesianChart

theorem gCart_posdef_at {N : ℕ} {A B : ℝ → ℝ} (x v : Fin N → ℝ) (hv : v ≠ 0)
    (hA : 0 < A (CartesianChart.sq x))
    (hnorm : A (CartesianChart.sq x) + CartesianChart.sq x * B (CartesianChart.sq x) = 1) :
    0 < tensorEvaluation (gCart A B x) v v := by
  have hsqv := sq_pos_of_ne_zero hv
  change 0 < ∑ i, ∑ j, gCart A B x i j * v i * v j
  rw [gCart_quadratic]
  rcases le_or_gt 0 (B (CartesianChart.sq x)) with hB | hB
  · have hnonneg := mul_nonneg hB (sq_nonneg (∑ i, x i * v i))
    nlinarith [mul_pos hA hsqv]
  · have hkey := mul_le_mul_of_nonpos_left (inner_sq_le x v) hB.le
    nlinarith [hkey, hnorm]

namespace GlobalRadialChart

open Set Filter Bundle Manifold
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} [Nonempty (Fin N)] {M : Type*} [MetricSpace M] [CompleteSpace M]
  [ChartedSpace (Fin N → ℝ) M] [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsRiemannianManifold 𝓘(ℝ, Fin N → ℝ) M]

theorem framedNormalMap_differential_injective_of_angular_pos (p : M)
    (hrot : IsOrthogonallyInvariantTensor (normalPullbackMetric (framedNormalMap (N := N) p)))
    (z a : Fin N) (haz : a ≠ z) (x : Fin N → ℝ)
    (hA : 0 < normalAngularCoefficient (N := N) p z a (CartesianChart.sq x)) :
    Function.Injective (normalDifferential (framedNormalMap (N := N) p) x) := by
  have hform := framedNormalPullback_cartesian p hrot z a haz x
  have hpositive (v : Fin N → ℝ) (hv : v ≠ 0) :
      0 < tensorEvaluation (normalPullbackMetric (framedNormalMap (N := N) p) x) v v := by
    rw [hform]
    exact gCart_posdef_at x v hv hA (normalAngularCoefficient_gauge p z a _)
  apply LinearMap.ker_eq_bot.mp
  apply LinearMap.ker_eq_bot'.mpr
  intro v hv
  by_contra hvne
  have h := hpositive v hvne
  rw [normalPullbackMetric_form,
    show normalDifferential (framedNormalMap (N := N) p) x v = 0 from hv, map_zero] at h
  exact (lt_irrefl 0) h

end GlobalRadialChart
end BryantVerification
