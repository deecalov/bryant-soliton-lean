import BryantVerification.RadialNormalAngularProfile
import BryantVerification.CartesianRiemannian
import BryantVerification.RadialRotationAlgebra

/-! # No rank loss from the local spherical soliton equation

This is the final scalar-to-geometric step: the actual normal map and its
coefficient jets have already been constructed. The remaining hypothesis is
the spherical equation on the region where the actual angular coefficient
is positive; its extraction from the original geometric PDE is separate.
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

theorem framedNormalMap_differential_bijective_of_spherical_equation (p : M)
    (hrot : IsOrthogonallyInvariantTensor (normalPullbackMetric (framedNormalMap (N := N) p)))
    (z a : Fin N) (haz : a ≠ z) {n : ℝ} (hn : 2 < n) (F1 : ℝ → ℝ)
    (hsol : ∀ s, 0 < s → 0 < normalAngularCoefficient (N := N) p z a s →
      sphericalSteadyResidual n (normalAngularCoefficient p z a) F1 s = 0)
    (x : Fin N → ℝ) : Function.Bijective (normalDifferential (framedNormalMap (N := N) p) x) := by
  have hA := normalAngularCoefficient_positive_of_spherical_equation p z a hn F1 hsol
  have hnorm := normalAngularCoefficient_gauge (N := N) p z a
  have hform := framedNormalPullback_cartesian p hrot z a haz x
  have hpositive (v : Fin N → ℝ) (hv : v ≠ 0) :
      0 < tensorEvaluation (normalPullbackMetric (framedNormalMap (N := N) p) x) v v := by
    rw [hform]
    simpa only [gCLM_apply, tensorEvaluation, normalAngularCoefficient] using!
      gCLM_pos hA hnorm x v hv
  have hinj : Function.Injective (normalDifferential (framedNormalMap (N := N) p) x) := by
    apply LinearMap.ker_eq_bot.mp
    apply LinearMap.ker_eq_bot'.mpr
    intro v hv
    by_contra hvne
    have h := hpositive v hvne
    rw [normalPullbackMetric_form,
      show normalDifferential (framedNormalMap (N := N) p) x v = 0 from hv, map_zero] at h
    exact (lt_irrefl 0) h
  exact ⟨hinj, (LinearMap.injective_iff_surjective_of_finrank_eq_finrank
    (f := (normalDifferential (framedNormalMap (N := N) p) x).toLinearMap) rfl).mp hinj⟩

theorem framedNormalMap_angular_image_rank_of_spherical_equation (p : M)
    (hrot : IsOrthogonallyInvariantTensor (normalPullbackMetric (framedNormalMap (N := N) p)))
    (z a : Fin N) (haz : a ≠ z) {n : ℝ} (hn : 2 < n) (F1 : ℝ → ℝ)
    (hsol : ∀ s, 0 < s → 0 < normalAngularCoefficient (N := N) p z a s →
      sphericalSteadyResidual n (normalAngularCoefficient p z a) F1 s = 0)
    {x : Fin N → ℝ} (hx : x ≠ 0) :
    finrank ℝ (((normalDifferential (framedNormalMap (N := N) p) x).toLinearMap).comp
      (rotationTangent x)).range = N - 1 := by
  let L := (normalDifferential (framedNormalMap (N := N) p) x).toLinearMap
  let e := LinearEquiv.ofBijective L
    (framedNormalMap_differential_bijective_of_spherical_equation p hrot z a haz hn F1 hsol x)
  rw [LinearMap.range_comp]
  exact (LinearEquiv.finrank_map_eq e (rotationTangent x).range).trans (rotationTangent_rank hx)

end BryantVerification.GlobalRadialChart
