import BryantSymmetry.CurvaturePotentialBounds
import BryantSymmetry.RicciDeterminant

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1200000

namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

/-- The actual squared gradient length tends to its positive Hamilton constant,
with an O(u⁻¹) bound in u=F-Fmin+1. -/
theorem steady_gradient_length_potential_bound (h : SteadyNoncollapsed3 g f kappa) :
    ∃ p : M, ∃ C B : ℝ, 0 < C ∧ 0 < B ∧
      (∀ x : M, 1 ≤ shiftedPotential f p x) ∧ ∀ x : M,
        |g.inner x (gradFun g (paperPotential f) x)
          (gradFun g (paperPotential f) x) - C| ≤ B / shiftedPotential f p x := by
  obtain ⟨p, a, B, _ha, hB, hu, hb⟩ := steady_scalar_potential_comparison h
  obtain ⟨C, hC, hid, _⟩ := steady_potential_gradient_energy h
  refine ⟨p, C, B, hC, hB, hu, fun x => ?_⟩
  have heq : g.inner x (gradFun g (paperPotential f) x)
      (gradFun g (paperPotential f) x) - C = -metricScalarAt g x := by
    linarith [hid x]
  rw [heq, abs_neg, abs_of_pos (steady_scalar_positive h x)]
  exact (hb x).2

/-- A genuine differential estimate, stated in the standard isometric model.
The vector norm is the actual metric norm, not the background chart norm. -/
theorem steady_scalar_differential_potential_bound (h : SteadyNoncollapsed3 g f kappa) :
    ∃ p : M, (∀ x : M, 1 ≤ shiftedPotential f p x) ∧
      ∃ K : ℝ, 0 < K ∧ ∀ (x : M) (v : TangentSpace (𝓡 3) x),
        |(show ℝ from mfderiv (𝓡 3) 𝓘(ℝ, ℝ) (fun y : M => metricScalarAt g y) x v)| ≤
          K * (shiftedPotential f p x) ^ (-(3 / 2 : ℝ)) *
            Real.sqrt ((r17ThreeMetric g).inner x v v) := by
  obtain ⟨p, a, B, _ha, hB, hu, hb⟩ := steady_scalar_potential_comparison h
  obtain ⟨K, hK, hjet⟩ := exists_universal_mixed_jet_bound_unconditional 1 0
  refine ⟨p, hu, 9 * K * B ^ (3 / 2 : ℝ), by positivity, fun x v => ?_⟩
  have hd := abs_scalarDifferential_le_of_universal hjet kappa
    (steadyPointed h x) (steady_three_kappa h x) (show (0 : ℝ) ≤ 0 from le_rfl) x v
  rw [scalarDifferential_eq_mfderiv_metricScalarAt, steadyPointed_metric_zero,
    steadyPointed_scalar] at hd
  have hscalar : (fun y : M => metricScalarAt (r17ThreeMetric g) y) =
      (fun y : M => metricScalarAt g y) := funext (fun y => r17ThreeMetric_scalar y)
  rw [hscalar] at hd
  have hux : 0 < shiftedPotential f p x := lt_of_lt_of_le zero_lt_one (hu x)
  have hp := Real.rpow_le_rpow (steady_scalar_positive h x).le (hb x).2
    (by norm_num : (0 : ℝ) ≤ 3 / 2)
  have heq : (B / shiftedPotential f p x) ^ (3 / 2 : ℝ) =
      B ^ (3 / 2 : ℝ) * (shiftedPotential f p x) ^ (-(3 / 2 : ℝ)) := by
    rw [Real.div_rpow hB.le hux.le, div_eq_mul_inv, Real.rpow_neg hux.le]
  have hpow : (metricScalarAt g x) ^ (3 / 2 : ℝ) =
      metricScalarAt g x * Real.sqrt (metricScalarAt g x) := by
    rw [show (3 / 2 : ℝ) = 1 + 1 / 2 by norm_num,
      Real.rpow_add (steady_scalar_positive h x), Real.rpow_one, ← Real.sqrt_eq_rpow]
  rw [heq, hpow] at hp
  have hm := mul_le_mul_of_nonneg_right
    (mul_le_mul_of_nonneg_left hp (by positivity : 0 ≤ 9 * K))
    (Real.sqrt_nonneg ((r17ThreeMetric g).inner x v v))
  exact hd.trans (by simpa only [mul_assoc] using hm)

/-- Tangential quadratic Hessian control, valid for every vector. This is an
actual bound for ∇X=Hess F, without assuming cylindrical C∞ convergence. -/
theorem steady_potential_hessian_bound (h : SteadyNoncollapsed3 g f kappa) :
    ∃ p : M, (∀ x : M, 1 ≤ shiftedPotential f p x) ∧ ∃ B : ℝ, 0 < B ∧
      ∀ (x : M) (v : TangentSpace (model 3) x),
        0 ≤ hessFun g (paperPotential f) x v v ∧
          hessFun g (paperPotential f) x v v ≤
            B / (2 * shiftedPotential f p x) * g.inner x v v := by
  obtain ⟨p, a, B, _ha, hB, hu, hb⟩ := steady_scalar_potential_comparison h
  refine ⟨p, hu, B, hB, fun x v => ?_⟩
  rw [paperPotential_hessian g f h.steady]
  obtain ⟨hn, hr⟩ := steady_ricci_quad_bounds h x v
  refine ⟨hn, hr.trans ?_⟩
  have hv : 0 ≤ g.inner x v v := by
    by_cases hz : v = 0
    · rw [hz]; simp
    · exact (g.pos x v hz).le
  have hm := mul_le_mul_of_nonneg_right (div_le_div_of_nonneg_right (hb x).2
    (by norm_num : (0 : ℝ) ≤ 2)) hv
  exact hm.trans_eq (by congr 1; ring)

end BryantVerification.Symmetry
