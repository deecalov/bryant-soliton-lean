import BryantSymmetry.ScalarPotentialComparison
import DifferentialGeometry.Geometry.Flow.RicciFlow.Perelman.KappaSolutions.UniversalDerivativeConsequences

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1200000

namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

/-- Norm of the actual mixed curvature jet of the unscaled soliton flow at time
zero, in the standard isometric three-dimensional model. Spatial order a and
time order b have parabolic weight 1+a/2+b. -/
abbrev steadyMixedCurvatureNorm (h : SteadyNoncollapsed3 g f kappa)
    (a b : ℕ) (x : M) : ℝ :=
  mixedCurvatureNorm (steadyPointed h x).S a b 0 x

/-- Shi bounds expressed in the actual positive potential exhaustion. This is a
bound on genuine derivatives, with no derivative certificate in the input. -/
theorem steady_mixed_curvature_potential_bounds (h : SteadyNoncollapsed3 g f kappa) :
    ∃ p : M, (∀ x : M, 1 ≤ shiftedPotential f p x) ∧
      ∀ a b : ℕ, ∃ K : ℝ, 0 < K ∧ ∀ x : M,
        steadyMixedCurvatureNorm h a b x ≤
          K * (shiftedPotential f p x) ^ (-(1 + (a : ℝ) / 2 + (b : ℝ))) := by
  obtain ⟨p, _c, B, _hc, hB, hu, hcomp⟩ := steady_scalar_potential_comparison h
  refine ⟨p, hu, fun a b => ?_⟩
  obtain ⟨K, hK, hbound⟩ := exists_universal_mixed_jet_bound_unconditional a b
  let w := mixedCurvatureWeight a b
  have hw : 0 ≤ w := by dsimp [w, mixedCurvatureWeight]; positivity
  refine ⟨K * B ^ w, mul_pos hK (Real.rpow_pos_of_pos hB _), fun x => ?_⟩
  have hr := hbound kappa (steadyPointed h x) (steady_three_kappa h x) 0 le_rfl x
  rw [steadyPointed_scalar] at hr
  have hux : 0 < shiftedPotential f p x := lt_of_lt_of_le zero_lt_one (hu x)
  have hp := Real.rpow_le_rpow (steady_scalar_positive h x).le (hcomp x).2 hw
  have heq : (B / shiftedPotential f p x) ^ w =
      B ^ w * (shiftedPotential f p x) ^ (-w) := by
    rw [Real.div_rpow hB.le hux.le, div_eq_mul_inv, Real.rpow_neg hux.le]
  have hm := mul_le_mul_of_nonneg_left hp hK.le
  rw [heq] at hm
  change steadyMixedCurvatureNorm h a b x ≤
    (K * B ^ w) * (shiftedPotential f p x) ^ (-w)
  exact hr.trans (by simpa only [mul_assoc] using hm)

/-- One potential and one positive constant suffice for any prescribed finite
collection of spatial/time derivative orders. -/
theorem steady_finite_curvature_potential_bounds (h : SteadyNoncollapsed3 g f kappa)
    (n : ℕ) :
    ∃ p : M, (∀ x : M, 1 ≤ shiftedPotential f p x) ∧ ∃ K : ℝ, 0 < K ∧
      ∀ a b : ℕ, a + b ≤ n → ∀ x : M,
        steadyMixedCurvatureNorm h a b x ≤
          K * (shiftedPotential f p x) ^ (-(1 + (a : ℝ) / 2 + (b : ℝ))) := by
  obtain ⟨p, hu, hb⟩ := steady_mixed_curvature_potential_bounds h
  choose K hK hbound using hb
  let B := 1 + ∑ a ∈ Finset.range (n + 1), ∑ b ∈ Finset.range (n + 1), K a b
  have hB : 0 < B := by
    have hsum : 0 ≤ ∑ a ∈ Finset.range (n + 1), ∑ b ∈ Finset.range (n + 1), K a b :=
      Finset.sum_nonneg (fun a _ => Finset.sum_nonneg (fun b _ => (hK a b).le))
    dsimp only [B]
    linarith
  refine ⟨p, hu, B, hB, fun a b hab x => ?_⟩
  have ha : a ∈ Finset.range (n + 1) := Finset.mem_range.mpr (by omega)
  have hb' : b ∈ Finset.range (n + 1) := Finset.mem_range.mpr (by omega)
  have hsingle : K a b ≤ ∑ i ∈ Finset.range (n + 1), ∑ j ∈ Finset.range (n + 1), K i j :=
    (Finset.single_le_sum (fun j _ => (hK a j).le) hb').trans
      (Finset.single_le_sum (fun i _ => Finset.sum_nonneg (fun j _ => (hK i j).le)) ha)
  exact (hbound a b x).trans (mul_le_mul_of_nonneg_right (by dsimp [B]; linarith)
    (Real.rpow_nonneg (by linarith [hu x]) _))

end BryantVerification.Symmetry
