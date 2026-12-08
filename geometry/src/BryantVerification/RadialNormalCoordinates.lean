import BryantVerification.RadialPotentialGrowth
import BryantVerification.RadialProperness
import BryantVerification.RadialManifoldInverse
import BryantVerification.CartesianRiemannian
import BryantVerification.CartesianGlobal
import Mathlib.Geometry.Manifold.LocalDiffeomorph

/-! # A global radial chart from nonsingular complete normal data

Only the smooth normal endpoint map is supplied.  Its global inverse,
surjectivity, properness and injectivity are conclusions.  The differential
criterion is kept explicit here and is proved from orbit geometry downstream.
-/

namespace BryantVerification
namespace GlobalRadialChart

open CartesianChart Set
open scoped Manifold ContDiff

variable {N : ℕ} {M : Type*} [TopologicalSpace M]
  [ChartedSpace (Fin N → ℝ) M]

/-- Normal geometry before choosing a global chart.  `normal` is defined on
all initial vectors (a complete normal family), but has no assumed inverse.
No local inverse is supplied either. -/
structure RotationalNormalData (N : ℕ) (M : Type*) [TopologicalSpace M]
    [ChartedSpace (Fin N → ℝ) M] where
  tip : M
  axis : Fin N
  normal : (Fin N → ℝ) → M
  normal_zero : normal 0 = tip
  smooth_normal : ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ normal
  potential : M → ℝ
  potential_continuous : Continuous potential
  rotations : Matrix (Fin N) (Fin N) ℝ → M → M
  normal_equivariant : ∀ Q,
    (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) →
    ∀ x, normal (orthoMap Q x) = rotations Q (normal x)
  potential_invariant : ∀ Q,
    (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) →
    ∀ p, potential (rotations Q p) = potential p
  radial : ConvexRadialPotential
  potential_on_axis : ∀ r, potential (normal (axisPt axis r)) = radial.value r

namespace RotationalNormalData

variable (c : RotationalNormalData N M)

/-- Rotational invariance, not a presumed global chart, identifies the
potential on every normal ray with a single one-dimensional profile. -/
theorem potential_normal (x : Fin N → ℝ) :
    c.potential (c.normal x) = c.radial.value (Real.sqrt (sq x)) := by
  have hQ := hous_mul_self' c.axis x
  calc
    c.potential (c.normal x) = c.potential (c.rotations (hous c.axis x) (c.normal x)) :=
      (c.potential_invariant _ hQ _).symm
    _ = c.potential (c.normal (orthoMap (hous c.axis x) x)) :=
      congrArg c.potential (c.normal_equivariant _ hQ x).symm
    _ = c.radial.value (Real.sqrt (sq x)) := by
      rw [orthoMap_hous, c.potential_on_axis]

theorem potential_tip : c.potential c.tip = c.radial.value 0 := by
  have h := c.potential_normal 0
  have hs0 : CartesianChart.sq (0 : Fin N → ℝ) = 0 := by simp [CartesianChart.sq]
  simpa only [c.normal_zero, hs0, Real.sqrt_zero] using h

/-- The distinguished fiber is proved to be a singleton using strict
convexity.  No condition on other fibers is inserted. -/
theorem normal_eq_tip_iff (x : Fin N → ℝ) : c.normal x = c.tip ↔ x = 0 := by
  constructor
  · intro h
    have hp : c.radial.value (Real.sqrt (sq x)) = c.radial.value 0 := by
      rw [← c.potential_normal x, h, c.potential_tip]
    have hs : Real.sqrt (sq x) = 0 :=
      (c.radial.value_eq_tip_iff (Real.sqrt_nonneg _)).mp hp
    have hsq : CartesianChart.sq x = 0 := (Real.sqrt_eq_zero (sq_nonneg' x)).mp hs
    funext i
    exact sq_eq_zero' hsq i
  · rintro rfl; exact c.normal_zero

theorem exists_normal_growth :
    ∃ a C : ℝ, 0 < a ∧ ∀ x, a * ‖x‖ - C ≤ c.potential (c.normal x) := by
  obtain ⟨a, C, ha, hg⟩ := c.radial.exists_positive_linear_lower_bound
  refine ⟨a, C, ha, fun x => ?_⟩
  rw [c.potential_normal]
  exact (sub_le_sub_right (mul_le_mul_of_nonneg_left (norm_le_sqrt_sq x) ha.le) C).trans
    (hg _ (Real.sqrt_nonneg _))

variable [T2Space M] [CompactlyCoherentSpace M]

theorem normal_proper : IsProperMap c.normal := by
  obtain ⟨a, C, ha, hg⟩ := c.exists_normal_growth
  exact proper_of_potential_growth c.smooth_normal.continuous
    c.potential_continuous ha hg

variable [PreconnectedSpace M] [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  (hd : ∀ x, Function.Bijective (normalDifferential c.normal x))

include hd in
theorem normal_bijective : Function.Bijective c.normal := by
  apply bijective_of_closed_localHomeomorph_singletonFiber
    (localHomeomorph_of_smooth_bijective_differential c.smooth_normal hd)
    c.normal_proper.isClosedMap
  exact ⟨0, c.normal_zero, fun x hx => (c.normal_eq_tip_iff x).mp hx⟩

/-- The global smooth radial chart is constructed, including a smooth
inverse.  This does not assume a globally bijective normal map. -/
noncomputable def globalChart :
    (Fin N → ℝ) ≃ₘ⟮𝓘(ℝ, Fin N → ℝ), 𝓘(ℝ, Fin N → ℝ)⟯ M :=
  diffeomorphOfRegularHomeomorph
    ((localHomeomorph_of_smooth_bijective_differential c.smooth_normal hd).toHomeomorphOfBijective
      (c.normal_bijective hd)) c.smooth_normal hd

theorem globalChart_apply (x : Fin N → ℝ) : c.globalChart hd x = c.normal x := rfl

theorem globalChart_zero : c.globalChart hd 0 = c.tip := c.normal_zero

theorem globalChart_equivariant (Q : Matrix (Fin N) (Fin N) ℝ)
    (hQ : ∀ i j, ∑ k, Q k i * Q k j = if i = j then 1 else 0) (x : Fin N → ℝ) :
    c.globalChart hd (orthoMap Q x) = c.rotations Q (c.globalChart hd x) :=
  c.normal_equivariant Q hQ x

noncomputable def radius (p : M) : ℝ := Real.sqrt (sq ((c.globalChart hd).symm p))

theorem radius_normal (x : Fin N → ℝ) : c.radius hd (c.normal x) = Real.sqrt (sq x) := by
  change Real.sqrt (sq ((c.globalChart hd).symm (c.globalChart hd x))) = _
  rw [(c.globalChart hd).symm_apply_apply]

theorem potential_in_globalChart (p : M) : c.potential p = c.radial.value (c.radius hd p) := by
  change c.potential p = c.radial.value (Real.sqrt (CartesianChart.sq ((c.globalChart hd).symm p)))
  have h := c.potential_normal ((c.globalChart hd).symm p)
  change c.potential (c.globalChart hd ((c.globalChart hd).symm p)) = _ at h
  simpa only [(c.globalChart hd).apply_symm_apply] using h

end RotationalNormalData
end GlobalRadialChart
end BryantVerification
