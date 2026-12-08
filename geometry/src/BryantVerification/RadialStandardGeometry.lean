import BryantVerification.RadialGeometricChart
import BryantVerification.RadialRotationAlgebra

/-! # Standard rotational geometry implies a global radial chart

The initial angular rank and spanning conditions are now theorems about
the usual skew-matrix action, not fields of the geometric input.
-/

namespace BryantVerification
namespace GlobalRadialChart

open CartesianChart Module
open scoped ContDiff Manifold

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Fin N → ℝ) M]

/-- A complete smooth normal family with geometric rotation-orbit data.
There is no local inverse, no global chart and no normal-map injectivity,
surjectivity or absence-of-focal-points field. -/
structure StandardRotationalGeometry (N : ℕ) (M : Type*) [TopologicalSpace M]
    [ChartedSpace (Fin N → ℝ) M] extends RotationalNormalData N M where
  metric : Bundle.RiemannianMetric (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)
  rotation_metric : ∀ Q,
    (∀ i j, ∑ k, Q k i * Q k j = if i = j then 1 else 0) → ∀ x v w,
    metric.inner (normal (orthoMap Q x))
      (normalDifferential normal (orthoMap Q x) (orthoMap Q v))
      (normalDifferential normal (orthoMap Q x) (orthoMap Q w)) =
      metric.inner (normal x) (normalDifferential normal x v) (normalDifferential normal x w)
  orbit : M → (Matrix (Fin N) (Fin N) ℝ →ₗ[ℝ] (Fin N → ℝ))
  principal_rank : ∀ p, p ≠ tip → finrank ℝ (orbit p).range = N - 1
  differential_equivariance : ∀ x,
    (normalDifferential normal x).toLinearMap.comp (rotationTangent x) = orbit (normal x)
  gauss : ∀ x w,
    metric.inner (normal x) (normalDifferential normal x x) (normalDifferential normal x w) =
      ∑ i, x i * w i
  tip_regular : Function.Bijective (normalDifferential normal 0)

namespace StandardRotationalGeometry

variable (c : StandardRotationalGeometry N M)

noncomputable def toOrbitGeometry : RotationalOrbitGeometry N M (Matrix (Fin N) (Fin N) ℝ) where
  toRotationalNormalData := c.toRotationalNormalData
  metric := c.metric
  rotation_metric := c.rotation_metric
  initialOrbit := rotationTangent
  orbit := c.orbit
  initial_rank _ hx := rotationTangent_rank hx
  principal_rank := c.principal_rank
  angular_spanning _ hx w hw := angular_mem_rotation_range hx w hw
  differential_equivariance := c.differential_equivariance
  gauss := c.gauss
  tip_regular := c.tip_regular

theorem normal_differential_bijective (x : Fin N → ℝ) :
    Function.Bijective (normalDifferential c.normal x) :=
  c.toOrbitGeometry.normal_differential_bijective x

variable [T2Space M] [CompactlyCoherentSpace M] [PreconnectedSpace M]
  [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]

theorem normal_bijective : Function.Bijective c.normal := c.toOrbitGeometry.normal_bijective

noncomputable def globalChart :
    (Fin N → ℝ) ≃ₘ⟮𝓘(ℝ, Fin N → ℝ), 𝓘(ℝ, Fin N → ℝ)⟯ M := c.toOrbitGeometry.globalChart

theorem globalChart_apply (x : Fin N → ℝ) : c.globalChart x = c.normal x := rfl

theorem globalChart_tip : c.globalChart 0 = c.tip := c.normal_zero

theorem globalChart_equivariant (Q : Matrix (Fin N) (Fin N) ℝ)
    (hQ : ∀ i j, ∑ k, Q k i * Q k j = if i = j then 1 else 0) (x : Fin N → ℝ) :
    c.globalChart (orthoMap Q x) = c.rotations Q (c.globalChart x) := c.normal_equivariant Q hQ x

theorem globalChart_potential (x : Fin N → ℝ) :
    c.potential (c.globalChart x) = c.radial.value (Real.sqrt (sq x)) :=
  c.toRotationalNormalData.potential_normal x

/-- The Euclidean unit radial vector has metric length one in the derived
chart.  The arclength gauge is a consequence of Gauss' identity. -/
theorem globalChart_unitRadial (x : Fin N → ℝ) (hx : x ≠ 0) :
    c.metric.inner (c.globalChart x)
      (normalDifferential c.globalChart x ((Real.sqrt (sq x))⁻¹ • x))
      (normalDifferential c.globalChart x ((Real.sqrt (sq x))⁻¹ • x)) = 1 := by
  have hs : CartesianChart.sq x ≠ 0 := by
    intro h
    apply hx
    funext i
    exact sq_eq_zero' h i
  let a := (Real.sqrt (sq x))⁻¹
  let L : (Fin N → ℝ) →L[ℝ] (Fin N → ℝ) := normalDifferential c.normal x
  let G : (Fin N → ℝ) →L[ℝ] (Fin N → ℝ) →L[ℝ] ℝ := c.metric.inner (c.normal x)
  have hG : G (L x) (L x) = CartesianChart.sq x := c.gauss x x
  change G (L (a • x)) (L (a • x)) = 1
  have hm : G (L (a • x)) (L (a • x)) = a ^ 2 * G (L x) (L x) := by
    simp only [map_smul, smul_apply, smul_eq_mul]
    ring
  rw [hm, hG]
  dsimp only [a]
  rw [inv_pow, Real.sq_sqrt (sq_nonneg' x), inv_mul_cancel₀ hs]

/-- The conclusion includes both smooth maps and their two inverse laws. -/
theorem exists_global_radial_chart :
    ∃ e : (Fin N → ℝ) ≃ₘ⟮𝓘(ℝ, Fin N → ℝ), 𝓘(ℝ, Fin N → ℝ)⟯ M,
      (∀ x, e x = c.normal x) ∧ e 0 = c.tip ∧
      (∀ x, c.potential (e x) = c.radial.value (Real.sqrt (sq x))) :=
  ⟨c.globalChart, c.globalChart_apply, c.globalChart_tip, c.globalChart_potential⟩

end StandardRotationalGeometry
end GlobalRadialChart
end BryantVerification
