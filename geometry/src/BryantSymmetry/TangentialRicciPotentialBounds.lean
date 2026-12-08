import BryantSymmetry.PotentialDifferentialBounds

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1200000

namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Operator
open BryantVerification.UpstreamAdapter BryantVerification.LevelGeometry BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

/-- The tangential Ricci defect is controlled by the radial Ricci curvature.
All tensors are those of the actual three-dimensional metric. -/
theorem steady_tangential_ricci_defect (h : SteadyNoncollapsed3 g f kappa)
    (x : M) (X v w : TangentSpace (model 3) x)
    (hX : 0 < g.inner x X X)
    (hv : g.inner x v v = 1) (hw : g.inner x w w = 1)
    (hvw : g.inner x v w = 0)
    (hXv : g.inner x X v = 0) (hXw : g.inner x X w = 0) :
    0 ≤ metricScalarAt g x / 2 - ricciTensor g x v v ∧
      metricScalarAt g x / 2 - ricciTensor g x v v ≤
        ricciTensor g x X X / g.inner x X X := by
  let s := Real.sqrt (g.inner x X X)
  have hs : 0 < s := Real.sqrt_pos.mpr hX
  have hsq : s ^ 2 = g.inner x X X := Real.sq_sqrt hX.le
  let n := s⁻¹ • X
  have hn : g.inner x n n = 1 := by
    dsimp [n]
    simp only [map_smul, smul_apply, smul_eq_mul]
    field_simp
    exact hsq.symm
  have hnv : g.inner x n v = 0 := by simp [n, hXv]
  have hnw : g.inner x n w = 0 := by simp [n, hXw]
  have hvn : g.inner x v n = 0 := (g.symm x v n).trans hnv
  have hwn : g.inner x w n = 0 := (g.symm x w n).trans hnw
  have hwv : g.inner x w v = 0 := (g.symm x w v).trans hvw
  have hON : ∀ i j : Fin 3, g.inner x (![n, v, w] i) (![n, v, w] j) =
      if i = j then (1 : ℝ) else 0 := by
    intro i j
    fin_cases i <;> fin_cases j <;> simp [hn, hv, hw, hnv, hnw, hvn, hwn, hvw, hwv]
  have htrace := scalar_trace_three g x ![n, v, w] hON
  change metricScalarAt g x = ricciTensor g x n n + ricciTensor g x v v +
    ricciTensor g x w w at htrace
  have hRic : ricciTensor g x n n = ricciTensor g x X X / g.inner x X X := by
    dsimp [n]
    simp only [map_smul, smul_apply, smul_eq_mul]
    field_simp
    rw [← hsq]
    ring
  rw [hRic] at htrace
  have hrv := (steady_ricci_quad_bounds h x v).2
  have hrw := (steady_ricci_quad_bounds h x w).2
  rw [hv, mul_one] at hrv
  rw [hw, mul_one] at hrw
  constructor <;> linarith

/-- O(u⁻²) tangential Ricci pinching in the gradient-orthogonal planes.
This is stronger than the general O(u⁻¹) Hessian bound and is the trace-free
second-fundamental-form input for varying the level metrics. -/
theorem steady_tangential_ricci_potential_bound (h : SteadyNoncollapsed3 g f kappa) :
    ∃ p : M, (∀ x : M, 1 ≤ shiftedPotential f p x) ∧
      ∃ K : ℝ, 0 < K ∧ ∃ A : ℝ, ∀ x : M, A ≤ paperPotential f x →
      ∀ v w : TangentSpace (model 3) x,
        g.inner x v v = 1 → g.inner x w w = 1 → g.inner x v w = 0 →
        g.inner x (gradFun g (paperPotential f) x) v = 0 →
        g.inner x (gradFun g (paperPotential f) x) w = 0 →
        0 ≤ metricScalarAt g x / 2 - ricciTensor g x v v ∧
          metricScalarAt g x / 2 - ricciTensor g x v v ≤
            K / shiftedPotential f p x ^ 2 := by
  obtain ⟨p, a, B, _ha, hB, hu, hb⟩ := steady_scalar_potential_comparison h
  obtain ⟨C, hC, hid, _⟩ := steady_potential_gradient_energy h
  obtain ⟨η, hη, htime⟩ := steady_scalar_time_control h
  obtain ⟨A, hA⟩ := steady_scalar_small_on_high_potential h (half_pos hC)
  refine ⟨p, hu, η * B ^ 2 / C, by positivity, A, fun x hx v w hv hw hvw hXv hXw => ?_⟩
  let X := gradFun g (paperPotential f) x
  have hslow : C / 2 ≤ g.inner x X X := by
    change C / 2 ≤ g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x)
    linarith [hid x, hA x hx]
  have hs : 0 < g.inner x X X := lt_of_lt_of_le (half_pos hC) hslow
  obtain ⟨hn, hd⟩ := steady_tangential_ricci_defect h x X v w hs hv hw hvw hXv hXw
  refine ⟨hn, hd.trans ?_⟩
  have hnr : 0 ≤ η * metricScalarAt g x ^ 2 / C := by positivity
  have hm := mul_le_mul_of_nonneg_left hslow hnr
  have heq : (η * metricScalarAt g x ^ 2 / C) * (C / 2) =
      η * metricScalarAt g x ^ 2 / 2 := by field_simp
  rw [heq] at hm
  have hrad : ricciTensor g x X X / g.inner x X X ≤ η * metricScalarAt g x ^ 2 / C := by
    apply (div_le_iff₀ hs).mpr
    have ht := (htime x).2
    change 2 * ricciTensor g x X X ≤ η * metricScalarAt g x ^ 2 at ht
    linarith
  have hsqR := pow_le_pow_left₀ (steady_scalar_positive h x).le (hb x).2 2
  have hcomp := div_le_div_of_nonneg_right
    (mul_le_mul_of_nonneg_left hsqR (by linarith : 0 ≤ η)) hC.le
  exact hrad.trans (hcomp.trans_eq (by rw [div_pow]; ring))

end BryantVerification.Symmetry
