import BryantVerification.RadialNormalCoordinates
import BryantVerification.RadialOrbitRank

/-! # Global radial coordinates from rotational orbit geometry

The hypotheses are a smooth complete normal family, a regular tip,
Gauss' identity, standard initial angular orbits, and principal orbits of
dimension N-1 away from the tip.  The potential has a critical tip and a
strictly positive radial Hessian.  No local or global inverse of the normal
map is assumed, and no absence-of-conjugate-points condition is assumed.
-/

namespace BryantVerification
namespace GlobalRadialChart

open Set Module CartesianChart
open scoped ContDiff Manifold

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} {M V : Type*} [TopologicalSpace M] [ChartedSpace (Fin N → ℝ) M]
  [AddCommGroup V] [Module ℝ V] [FiniteDimensional ℝ V]

/-- Infinitesimal rotational geometry of the complete normal family.
`V` represents the infinitesimal rotations.  Orbit dimensions, Gauss' lemma
and the differential of equivariance replace a normal-map regularity input.
The bridge from the usual Riemannian axioms to these geometric data remains
a separate construction; these hypotheses are recorded explicitly. -/
structure RotationalOrbitGeometry (N : ℕ) (M V : Type*) [TopologicalSpace M]
    [ChartedSpace (Fin N → ℝ) M] [AddCommGroup V] [Module ℝ V] [FiniteDimensional ℝ V]
    extends RotationalNormalData N M where
  metric : Bundle.RiemannianMetric (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)
  rotation_metric : ∀ Q,
    (∀ i j, ∑ k, Q k i * Q k j = if i = j then 1 else 0) → ∀ x v w,
    metric.inner (normal (orthoMap Q x))
      (normalDifferential normal (orthoMap Q x) (orthoMap Q v))
      (normalDifferential normal (orthoMap Q x) (orthoMap Q w)) =
      metric.inner (normal x) (normalDifferential normal x v) (normalDifferential normal x w)
  initialOrbit : (Fin N → ℝ) → (V →ₗ[ℝ] (Fin N → ℝ))
  orbit : M → (V →ₗ[ℝ] (Fin N → ℝ))
  initial_rank : ∀ x, x ≠ 0 → finrank ℝ (initialOrbit x).range = N - 1
  principal_rank : ∀ p, p ≠ tip → finrank ℝ (orbit p).range = N - 1
  angular_spanning : ∀ x, x ≠ 0 → ∀ w, (∑ i, x i * w i) = 0 → w ∈ (initialOrbit x).range
  differential_equivariance : ∀ x,
    (normalDifferential normal x).toLinearMap.comp (initialOrbit x) = orbit (normal x)
  gauss : ∀ x w,
    metric.inner (normal x) (normalDifferential normal x x) (normalDifferential normal x w) =
      ∑ i, x i * w i
  tip_regular : Function.Bijective (normalDifferential normal 0)

namespace RotationalOrbitGeometry

variable (c : RotationalOrbitGeometry N M V)

theorem normal_differential_injective (x : Fin N → ℝ) :
    Function.Injective (normalDifferential c.normal x) := by
  by_cases hx : x = 0
  · subst x; exact c.tip_regular.1
  have hp : c.normal x ≠ c.tip := fun h => hx ((c.toRotationalNormalData.normal_eq_tip_iff x).mp h)
  have hrank : finrank ℝ (c.initialOrbit x).range = finrank ℝ (c.orbit (c.normal x)).range :=
    (c.initial_rank x hx).trans (c.principal_rank _ hp).symm
  apply GlobalRadialChart.normal_differential_injective (c.initialOrbit x)
    (c.orbit (c.normal x)) (normalDifferential c.normal x).toLinearMap
    (c.differential_equivariance x) hrank
  intro w hw
  apply c.angular_spanning x hx w
  have h := c.gauss x w
  have hzero : normalDifferential c.normal x w = 0 := hw
  have hg : (show (Fin N → ℝ) →L[ℝ] ℝ from
      c.metric.inner (c.normal x) (normalDifferential c.normal x x))
      (normalDifferential c.normal x w) = 0 := by rw [hzero, map_zero]
  exact h.symm.trans hg

theorem normal_differential_bijective (x : Fin N → ℝ) :
    Function.Bijective (normalDifferential c.normal x) := by
  have hi := c.normal_differential_injective x
  exact ⟨hi, (LinearMap.injective_iff_surjective_of_finrank_eq_finrank (f :=
    (normalDifferential c.normal x).toLinearMap) rfl).mp hi⟩

variable [T2Space M] [CompactlyCoherentSpace M] [PreconnectedSpace M]
  [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]

theorem normal_bijective : Function.Bijective c.normal :=
  c.toRotationalNormalData.normal_bijective c.normal_differential_bijective

/-- The global smooth chart, with no bijectivity or focal-regularity input. -/
noncomputable def globalChart :
    (Fin N → ℝ) ≃ₘ⟮𝓘(ℝ, Fin N → ℝ), 𝓘(ℝ, Fin N → ℝ)⟯ M :=
  c.toRotationalNormalData.globalChart c.normal_differential_bijective

theorem globalChart_apply (x : Fin N → ℝ) : c.globalChart x = c.normal x := rfl

theorem globalChart_tip : c.globalChart 0 = c.tip := c.normal_zero

/-- Gauss' identity now holds in the global chart constructed above. -/
theorem globalChart_gauss (x w : Fin N → ℝ) :
    c.metric.inner (c.globalChart x) (normalDifferential c.globalChart x x)
      (normalDifferential c.globalChart x w) = ∑ i, x i * w i := c.gauss x w

end RotationalOrbitGeometry
end GlobalRadialChart
end BryantVerification
