import BryantSymmetry.SteadyGradientGauge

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

/-- The compact-sublevel estimate used before the global, axis-normalized corrector limit.
This refinement also exports u≥1 for the very same exhaustion; it does not assert existence. -/
theorem steady_vector_sublevel_estimate_with_exhaustion (h : SteadyNoncollapsed3 g f kappa) :
    ∃ p : M, ∃ C : ℝ, 0 < C ∧ (∀ x : M, 1 ≤ shiftedPotential f p x) ∧ ∀ (r a A B : ℝ), 1 ≤ r → 0 < a → a ≤ 1 → 0 ≤ B →
      ∀ U : SmoothVectorField M,
        (∀ x, shiftedPotential f p x ≤ r →
          Real.sqrt (g.inner x (vectorDrift g f U x) (vectorDrift g f U x)) ≤
            B * (shiftedPotential f p x) ^ (a - 1)) →
        (∀ x, shiftedPotential f p x = r → Real.sqrt (g.inner x (U x) (U x)) ≤ A) →
        ∀ x, shiftedPotential f p x ≤ r →
          Real.sqrt (g.inner x (U x) (U x)) ≤
            A + B / (a ^ 2 * C) * (r ^ a - (shiftedPotential f p x) ^ a) := by
  obtain ⟨p, C, hC, hu, hLu, hbar⟩ := steady_power_barrier h
  refine ⟨p, C, hC, hu, ?_⟩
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

/-- A fixed gauge, independent of the outer radius, transfers the actual
compact barrier estimate from any competing axial representative. -/
theorem steady_normalized_sublevel_estimate (h : SteadyNoncollapsed3 g f kappa) :
    ∃ p q : M, ∃ C : ℝ, 0 < C ∧
      (∀ x : M, 1 ≤ shiftedPotential f p x) ∧
      0 < g.inner q (potentialGradientSection g f q) (potentialGradientSection g f q) ∧
      ∀ (r a A B : ℝ), 1 ≤ r → 0 < a → a ≤ 1 → 0 ≤ B →
        shiftedPotential f p q ≤ r → ∀ (V : SmoothVectorField M) (ell : ℝ),
        (∀ x, shiftedPotential f p x ≤ r →
          Real.sqrt (g.inner x (vectorDrift g f V x) (vectorDrift g f V x)) ≤
            B * (shiftedPotential f p x) ^ (a - 1)) →
        (∀ x, shiftedPotential f p x = r →
          metricFieldNorm g (V - ell • potentialGradientSection g f) x ≤ A) →
        ∀ x, shiftedPotential f p x ≤ r →
          metricFieldNorm g (gradientGaugeNormalize g f q V) x ≤
            3 * A + 3 * (B / (a ^ 2 * C)) * r ^ a := by
  obtain ⟨p, C, hC, hu, hest⟩ := steady_vector_sublevel_estimate_with_exhaustion h
  obtain ⟨q, hq, hcomp⟩ := steady_gradient_gauge_comparison h
  refine ⟨p, q, C, hC, hu, hq, fun r a A B hr ha ha1 hB hqr V ell hQ hb x hx => ?_⟩
  have hsource (y : M) (hy : shiftedPotential f p y ≤ r) :
      Real.sqrt (g.inner y (vectorDrift g f (V - ell • potentialGradientSection g f) y)
        (vectorDrift g f (V - ell • potentialGradientSection g f) y)) ≤
          B * (shiftedPotential f p y) ^ (a - 1) := by
    rw [vectorDrift_sub_potentialGradient g f h.steady]
    exact hQ y hy
  have hex := hest r a A B hr ha ha1 hB (V - ell • potentialGradientSection g f) hsource hb x hx
  have heq := hest r a A B hr ha ha1 hB (V - ell • potentialGradientSection g f) hsource hb q hqr
  have hh := hcomp V ell x
  have hxpow : 0 ≤ (shiftedPotential f p x) ^ a := Real.rpow_nonneg (by linarith [hu x]) _
  have hqpow : 0 ≤ (shiftedPotential f p q) ^ a := Real.rpow_nonneg (by linarith [hu q]) _
  have hbeta : 0 ≤ B / (a ^ 2 * C) := by positivity
  change metricFieldNorm g (V - ell • potentialGradientSection g f) x ≤ _ at hex
  change metricFieldNorm g (V - ell • potentialGradientSection g f) q ≤ _ at heq
  nlinarith [mul_nonneg hbeta hxpow, mul_nonneg hbeta hqpow]

/-- Uniformity in the radius follows from levelwise control modulo the axial
field. That control is an explicit hypothesis here: its cylindrical analytic
proof, compact Dirichlet existence and extraction of a smooth limit remain
separate obligations. This theorem is not global-corrector existence. -/
theorem steady_normalized_bound_of_level_quotient_control
    (h : SteadyNoncollapsed3 g f kappa) :
    ∃ p q : M, ∃ C : ℝ, 0 < C ∧ (∀ x : M, 1 ≤ shiftedPotential f p x) ∧
      0 < g.inner q (potentialGradientSection g f q) (potentialGradientSection g f q) ∧
      ∀ (R a b A B : ℝ), shiftedPotential f p q ≤ R →
        0 < a → a ≤ 1 → a ≤ b → 0 ≤ A → 0 ≤ B →
        ∀ V : SmoothVectorField M,
        (∀ x, shiftedPotential f p x ≤ R →
          Real.sqrt (g.inner x (vectorDrift g f V x) (vectorDrift g f V x)) ≤
            B * (shiftedPotential f p x) ^ (a - 1)) →
        (∀ r : ℝ, 1 ≤ r → r ≤ R → ∃ ell : ℝ,
          ∀ x : M, shiftedPotential f p x = r →
            metricFieldNorm g (V - ell • potentialGradientSection g f) x ≤ A * r ^ b) →
        ∀ x, shiftedPotential f p x ≤ R →
          metricFieldNorm g (gradientGaugeNormalize g f q V) x ≤
            ((3 * A + 3 * (B / (a ^ 2 * C))) * (shiftedPotential f p q) ^ b) *
              (shiftedPotential f p x) ^ b := by
  obtain ⟨p, q, C, hC, hu, hq, hest⟩ := steady_normalized_sublevel_estimate h
  refine ⟨p, q, C, hC, hu, hq, fun R a b A B hR ha ha1 hab hA hB V hQ hlevels x hx => ?_⟩
  let u := shiftedPotential f p
  let r := max (u q) (u x)
  have hr : 1 ≤ r := (hu q).trans (le_max_left _ _)
  have hrR : r ≤ R := max_le hR hx
  obtain ⟨ell, hell⟩ := hlevels r hr hrR
  have hsource (y : M) (hy : u y ≤ r) := hQ y (hy.trans hrR)
  have he := hest r a (A * r ^ b) B hr ha ha1 hB (le_max_left _ _) V ell hsource hell x (le_max_right _ _)
  have hpow := Real.rpow_le_rpow_of_exponent_le hr hab
  have hbeta : 0 ≤ B / (a ^ 2 * C) := by positivity
  have hfirst : metricFieldNorm g (gradientGaugeNormalize g f q V) x ≤
      (3 * A + 3 * (B / (a ^ 2 * C))) * r ^ b := by
    nlinarith [mul_le_mul_of_nonneg_left hpow (by positivity : 0 ≤ 3 * (B / (a ^ 2 * C)))]
  have hrprod : r ≤ u q * u x := by
    apply max_le <;> nlinarith [hu q, hu x]
  have hpowprod := Real.rpow_le_rpow (by linarith : 0 ≤ r) hrprod (ha.le.trans hab)
  rw [Real.mul_rpow (by linarith [hu q]) (by linarith [hu x])] at hpowprod
  exact hfirst.trans ((mul_le_mul_of_nonneg_left hpowprod
    (by positivity : 0 ≤ 3 * A + 3 * (B / (a ^ 2 * C)))).trans_eq (by ring))

end BryantVerification.Killing
