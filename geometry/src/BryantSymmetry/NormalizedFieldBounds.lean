import BryantSymmetry.NormalizedSublevelBounds
import BryantSymmetry.ScaleImprovementBound
import Mathlib.Analysis.SpecialFunctions.Pow.Asymptotics

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Connection
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
set_option maxHeartbeats 1400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

/-- Actual vector fields have a radius-independent normalized C0 bound on
the entire compact sublevel. This is the amplitude input to compactness. -/
theorem steady_normalized_field_amplitude (h : SteadyNoncollapsed3 g f kappa) :
    ∃ p : M, ∃ C : ℝ, 0 < C ∧ (∀ x, 1 ≤ shiftedPotential f p x) ∧
      ∀ (r A B ell : ℝ), 1 ≤ r → 0 ≤ A → 0 ≤ B →
      ∀ V : SmoothVectorField M,
      (∀ x, shiftedPotential f p x ≤ r →
        Real.sqrt (g.inner x (vectorDrift g f V x) (vectorDrift g f V x)) ≤
          B*(shiftedPotential f p x)^(-(9/16:ℝ))) →
      (∀ x, shiftedPotential f p x=r →
        metricFieldNorm g (V-ell • potentialGradientSection g f) x ≤ A) →
      ∀ x, shiftedPotential f p x ≤ r →
        metricFieldNorm g (V-ell • potentialGradientSection g f) x /
          (A+r^(15/32:ℝ)) ≤ 1+B/((7/16:ℝ)^2*C) := by
  obtain ⟨p,C,hC,hu,hest⟩ := steady_vector_sublevel_estimate_with_exhaustion h
  refine ⟨p,C,hC,hu,?_⟩
  intro r A B ell hr hA hB V hQ hlevel x hx
  have hsource (y : M) (hy : shiftedPotential f p y ≤ r) :
      Real.sqrt (g.inner y (vectorDrift g f (V-ell • potentialGradientSection g f) y)
        (vectorDrift g f (V-ell • potentialGradientSection g f) y)) ≤
        B*(shiftedPotential f p y)^((7/16:ℝ)-1) := by
    rw [vectorDrift_sub_potentialGradient g f h.steady]
    have hh := hQ y hy
    change Real.sqrt (g.inner y (vectorDrift g f V y) (vectorDrift g f V y)) ≤ _ at hh
    norm_num only [show (7/16:ℝ)-1= -(9/16:ℝ) by norm_num]
    exact hh
  have hh := hest r (7/16) A B hr (by norm_num) (by norm_num) hB
    (V-ell • potentialGradientSection g f) hsource hlevel x hx
  have huPow : 0 ≤ (shiftedPotential f p x)^(7/16:ℝ) :=
    Real.rpow_nonneg ((hu x).trans' zero_le_one) _
  have hpow : r^(7/16:ℝ) ≤ r^(15/32:ℝ) :=
    Real.rpow_le_rpow_of_exponent_le hr (by norm_num)
  have hβ : 0 ≤ B/((7/16:ℝ)^2*C) := by positivity
  have hden : 0 < A+r^(15/32:ℝ) := by positivity
  have hpr : 0 ≤ r^(15/32:ℝ) := Real.rpow_nonneg (zero_le_one.trans hr) _
  apply (div_le_iff₀ hden).mpr
  change metricFieldNorm g (V-ell • potentialGradientSection g f) x ≤ _ at hh
  nlinarith [mul_le_mul_of_nonneg_left hpow hβ,mul_nonneg hβ huPow,mul_nonneg hβ hA]

theorem normalized_source_power_identity {r κ : ℝ} (hr : 0 < r) (hκ : 0 ≤ κ) :
    r*(κ*r)^(-(9/16:ℝ))/r^(15/32:ℝ) =
      κ^(-(9/16:ℝ))*r^(-(1/32:ℝ)) := by
  rw [Real.mul_rpow hκ hr.le]
  have hh : r*r^(-(9/16:ℝ))/r^(15/32:ℝ)=r^(-(1/32:ℝ)) := by
    have hm : r*r^(-(9/16:ℝ))=r^((1:ℝ)-(9/16:ℝ)) := by
      rw [Real.rpow_sub hr,Real.rpow_one,Real.rpow_neg hr.le]
      ring
    rw [hm,← Real.rpow_sub hr]
    norm_num
  calc
    _ = κ^(-(9/16:ℝ))*(r*r^(-(9/16:ℝ))/r^(15/32:ℝ)) := by ring
    _ = _ := by rw [hh]

/-- A C0-decaying true source becomes small after bad-scale normalization,
on any window where the actual potential is bounded below by κ r. -/
theorem normalized_source_bound {r u d κ B Q : ℝ}
    (hr : 1 ≤ r) (hκ : 0 < κ) (hu : κ*r ≤ u)
    (hd : r^(15/32:ℝ) ≤ d) (hB : 0 ≤ B) (hQ0 : 0 ≤ Q)
    (hQ : Q ≤ B*u^(-(9/16:ℝ))) :
    r/d*Q ≤ B*κ^(-(9/16:ℝ))*r^(-(1/32:ℝ)) := by
  have hr0 : 0 < r := lt_of_lt_of_le zero_lt_one hr
  have hd0 : 0 < r^(15/32:ℝ) := Real.rpow_pos_of_pos hr0 _
  have hu0 : 0 < κ*r := mul_pos hκ hr0
  have hpow : u^(-(9/16:ℝ)) ≤ (κ*r)^(-(9/16:ℝ)) :=
    Real.rpow_le_rpow_of_nonpos hu0 hu (by norm_num)
  calc
    r/d*Q ≤ r/r^(15/32:ℝ)*Q := mul_le_mul_of_nonneg_right
      (div_le_div_of_nonneg_left hr0.le hd0 hd) hQ0
    _ ≤ r/r^(15/32:ℝ)*(B*(κ*r)^(-(9/16:ℝ))) :=
      mul_le_mul_of_nonneg_left (hQ.trans (mul_le_mul_of_nonneg_left hpow hB)) (by positivity)
    _ = B*(r*(κ*r)^(-(9/16:ℝ))/r^(15/32:ℝ)) := by ring
    _ = _ := by rw [normalized_source_power_identity hr0 hκ.le]; ring

theorem normalized_source_decay_tendsto_zero (r Q : ℕ → ℝ) {K : ℝ}
    (hr : Tendsto r atTop atTop) (hQ0 : ∀ m, 0 ≤ Q m)
    (hQ : ∀ m, Q m ≤ K*(r m)^(-(1/32:ℝ))) :
    Tendsto Q atTop (𝓝 0) := by
  have hh := ((tendsto_rpow_neg_atTop (by norm_num : 0 < (1/32:ℝ))).comp hr).const_mul K
  have hh' : Tendsto (fun m => K*(r m)^(-(1/32:ℝ))) atTop (𝓝 0) := by simpa using hh
  exact squeeze_zero hQ0 hQ hh'

end BryantVerification.Killing
