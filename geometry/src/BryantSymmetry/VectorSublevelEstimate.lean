import BryantSymmetry.VectorBoundaryEstimate

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold Topology ContDiff BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 600000
namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Connection
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

theorem shiftedPotential_sublevel_compact (h : SteadyNoncollapsed3 g f kappa) (p : M) (r : ℝ) :
    IsCompact {x : M | shiftedPotential f p x ≤ r} := by
  convert steady_potential_sublevel_compact h (r - 1 + paperPotential f p) using 1
  ext x
  change (paperPotential f x + (1 - paperPotential f p) ≤ r) ↔
    paperPotential f x ≤ r - 1 + paperPotential f p
  constructor <;> intro hx <;> linarith

/-- The compact-sublevel estimate used before the global, axis-normalized corrector limit.
It is derived from the original soliton input; it does not assert existence of a corrector. -/
theorem steady_vector_sublevel_estimate (h : SteadyNoncollapsed3 g f kappa) :
    ∃ p : M, ∃ C : ℝ, 0 < C ∧ ∀ (r a A B : ℝ), 1 ≤ r → 0 < a → a ≤ 1 → 0 ≤ B →
      ∀ U : SmoothVectorField M,
        (∀ x, shiftedPotential f p x ≤ r →
          Real.sqrt (g.inner x (vectorDrift g f U x) (vectorDrift g f U x)) ≤
            B * (shiftedPotential f p x) ^ (a - 1)) →
        (∀ x, shiftedPotential f p x = r → Real.sqrt (g.inner x (U x) (U x)) ≤ A) →
        ∀ x, shiftedPotential f p x ≤ r →
          Real.sqrt (g.inner x (U x) (U x)) ≤
            A + B / (a ^ 2 * C) * (r ^ a - (shiftedPotential f p x) ^ a) := by
  obtain ⟨p, C, hC, hu, hLu, hbar⟩ := steady_power_barrier h
  refine ⟨p, C, hC, ?_⟩
  intro r a A B hr ha ha1 hB U hQ hb x hx
  let u := shiftedPotential f p
  let K := {y : M | u y ≤ r}
  let β := B / (a ^ 2 * C)
  have hden : 0 < a ^ 2 * C := mul_pos (sq_pos_of_pos ha) hC
  have hβ : 0 ≤ β := div_nonneg hB hden.le
  have hcancel : β * (a ^ 2 * C) = B := div_mul_cancel₀ B hden.ne'
  let v := positivePower u a (fun y => lt_of_lt_of_le zero_lt_one (hu y))
  let w := β • v
  have hK : IsCompact K := shiftedPotential_sublevel_compact h p r
  have hη : ∀ y ∈ K, 0 ≤ u y ∧ u y ≤ r :=
    fun y hy => ⟨(hu y).trans' zero_le_one, hy⟩
  have hLη : ∀ y ∈ interior K, 0 < weightedLaplacian g f u y := by
    intro y _
    rw [hLu]
    exact hC
  have hsource : ∀ y ∈ interior K,
      Real.sqrt (g.inner y (vectorDrift g f U y) (vectorDrift g f U y)) ≤
        weightedLaplacian g f w y := by
    intro y hy
    have hbb := mul_le_mul_of_nonneg_left (hbar a ha.le ha1 y) hβ
    have hww : weightedLaplacian g f w y = β * weightedLaplacian g f v y :=
      weightedLaplacian_const_smul g f v β y
    rw [hww]
    have hyK : y ∈ K := interior_subset hy
    apply (hQ y hyK).trans
    have hc : β * (a ^ 2 * C * u y ^ (a - 1)) = B * u y ^ (a - 1) := by
      rw [← mul_assoc, hcancel]
    rw [← hc]
    exact hbb
  have hbound : ∀ y ∈ frontier K, Real.sqrt (g.inner y (U y) (U y)) + w y ≤ A + β * r ^ a := by
    intro y hy
    have hyr : u y = r :=
      frontier_le_subset_eq u.contMDiff.continuous continuous_const hy
    have hwy : w y = β * r ^ a := by change β * u y ^ a = _; rw [hyr]
    rw [hwy]
    exact add_le_add (hb y hyr) le_rfl
  have hh := vector_boundary_estimate g f U w u hK (zero_le_one.trans hr) hη hLη
    hsource hbound x hx
  change Real.sqrt (g.inner x (U x) (U x)) + β * u x ^ a ≤ A + β * r ^ a at hh
  change Real.sqrt (g.inner x (U x) (U x)) ≤ A + β * (r ^ a - u x ^ a)
  linarith

end BryantVerification.Killing
