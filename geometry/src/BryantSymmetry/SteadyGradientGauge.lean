import BryantSymmetry.GradientNormalizationGauge

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1200000

namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Connection
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

/-- A single regular point can be chosen with squared gradient length at least
half the Hamilton constant. It is derived from the original soliton input. -/
theorem steady_gradient_gauge_anchor (h : SteadyNoncollapsed3 g f kappa) :
    ∃ q : M, ∃ C : ℝ, 0 < C ∧
      C / 2 ≤ g.inner q (potentialGradientSection g f q) (potentialGradientSection g f q) ∧
      ∀ x : M, metricFieldNorm g (potentialGradientSection g f) x ≤ Real.sqrt C := by
  obtain ⟨C, hC, hid, _⟩ := steady_potential_gradient_energy h
  obtain ⟨A, hA⟩ := steady_scalar_small_on_high_potential h (half_pos hC)
  obtain ⟨p, _hp, _hmin, _hunique, hlevels⟩ := steady_spherical_potential_levels h
  let c := max A (paperPotential f p + 1)
  have hpc : paperPotential f p < c := by
    have hh := le_max_right A (paperPotential f p + 1)
    change paperPotential f p < max A (paperPotential f p + 1)
    linarith
  obtain ⟨e⟩ := (hlevels c hpc).2.2
  let v : EuclideanSpace ℝ (Fin 3) := EuclideanSpace.single 0 1
  have hv : ‖v‖ = 1 := by simp [v, EuclideanSpace.single, PiLp.norm_single]
  let z : Metric.sphere (0 : EuclideanSpace ℝ (Fin 3)) 1 :=
    ⟨v, mem_sphere_zero_iff_norm.mpr hv⟩
  let q := (e z).1
  have hqlevel : paperPotential f q = c := (e z).2
  have hsmall : metricScalarAt g q ≤ C / 2 := hA q (by
    rw [hqlevel]
    exact le_max_left _ _)
  refine ⟨q, C, hC, ?_, fun x => ?_⟩
  · change C / 2 ≤ g.inner q (gradFun g (paperPotential f) q) (gradFun g (paperPotential f) q)
    linarith [hid q]
  · apply Real.sqrt_le_sqrt
    change g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) ≤ C
    linarith [hid x, steady_scalar_positive h x]

/-- The same anchor works for every field and every exhaustion radius. The
constant two is independent of the field, the radius and the competing gauge. -/
theorem steady_gradient_gauge_comparison (h : SteadyNoncollapsed3 g f kappa) :
    ∃ q : M,
      0 < g.inner q (potentialGradientSection g f q) (potentialGradientSection g f q) ∧
      ∀ (V : SmoothVectorField M) (a : ℝ) (x : M),
        metricFieldNorm g (gradientGaugeNormalize g f q V) x ≤
          metricFieldNorm g (V - a • potentialGradientSection g f) x +
            2 * metricFieldNorm g (V - a • potentialGradientSection g f) q := by
  obtain ⟨q, C, hC, hq, hnorm⟩ := steady_gradient_gauge_anchor h
  have hqpos : 0 < g.inner q (potentialGradientSection g f q) (potentialGradientSection g f q) :=
    lt_of_lt_of_le (half_pos hC) hq
  have hspos : 0 < metricFieldNorm g (potentialGradientSection g f) q := Real.sqrt_pos.mpr hqpos
  have hs : Real.sqrt C ≤ 2 * metricFieldNorm g (potentialGradientSection g f) q := by
    have hc2 := Real.sq_sqrt hC.le
    have hq2 := Real.sq_sqrt hqpos.le
    change Real.sqrt C ≤ 2 * Real.sqrt (g.inner q (potentialGradientSection g f q)
      (potentialGradientSection g f q))
    nlinarith [Real.sqrt_nonneg C, Real.sqrt_nonneg
      (g.inner q (potentialGradientSection g f q) (potentialGradientSection g f q))]
  refine ⟨q, hqpos, fun V a x => ?_⟩
  have hratio : metricFieldNorm g (potentialGradientSection g f) x /
      metricFieldNorm g (potentialGradientSection g f) q ≤ 2 :=
    (div_le_iff₀ hspos).mpr ((hnorm x).trans hs)
  have hm := mul_le_mul_of_nonneg_right hratio
    (Real.sqrt_nonneg (g.inner q ((V - a • potentialGradientSection g f) q)
      ((V - a • potentialGradientSection g f) q)))
  exact (gradientGaugeNormalize_comparison g f q hqpos V a x).trans
    (add_le_add le_rfl hm)

end BryantVerification.Killing
