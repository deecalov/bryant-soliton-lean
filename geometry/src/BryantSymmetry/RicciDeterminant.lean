import BryantSymmetry.ThreeLevelCurvature

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold Topology ContDiff
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 0
namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Geometry.Connection
open BryantVerification.UpstreamAdapter
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

theorem steady_ricci_quad_bounds (h : SteadyNoncollapsed3 g f kappa)
    (x : M) (v : TangentSpace (model 3) x) :
    0 ≤ ricciTensor g x v v ∧ ricciTensor g x v v ≤ metricScalarAt g x / 2 * g.inner x v v := by
  have hh := steady_cov_gradient_quad_bound h x v
  rwa [← hessFun_eq_cov_grad g (paperPotential f).contMDiff,
    paperPotential_hessian g f h.steady] at hh

theorem steady_ricci_orthonormal_det_bound (h : SteadyNoncollapsed3 g f kappa)
    (x : M) (v w : TangentSpace (model 3) x)
    (hv : g.inner x v v = 1) (hw : g.inner x w w = 1) :
    |ricciTensor g x v v * ricciTensor g x w w - ricciTensor g x v w ^ 2| ≤
      metricScalarAt g x ^ 2 / 4 := by
  have ha := steady_ricci_quad_bounds h x v
  have hc := steady_ricci_quad_bounds h x w
  rw [hv, mul_one] at ha
  rw [hw, mul_one] at hc
  have hp := (steady_ricci_quad_bounds h x (v + w)).1
  have hm := (steady_ricci_quad_bounds h x (v - w)).1
  have hsymm := ricciTensor_symm g x v w
  simp only [map_add, map_sub, add_apply, sub_apply, LinearMap.add_apply, LinearMap.sub_apply] at hp hm
  rw [hsymm] at hp hm
  have hb : -metricScalarAt g x / 2 ≤ ricciTensor g x v w ∧
      ricciTensor g x v w ≤ metricScalarAt g x / 2 := by
    rw [hsymm]
    constructor <;> linarith
  have hprod : ricciTensor g x v v * ricciTensor g x w w ≤ metricScalarAt g x ^ 2 / 4 := by
    calc
      _ ≤ (metricScalarAt g x / 2) * (metricScalarAt g x / 2) :=
        mul_le_mul ha.2 hc.2 hc.1 (by linarith [ha.1, ha.2])
      _ = _ := by ring
  have hbsq : ricciTensor g x v w ^ 2 ≤ metricScalarAt g x ^ 2 / 4 := by
    have hh := mul_nonneg
      (sub_nonneg.mpr hb.2)
      (show 0 ≤ metricScalarAt g x / 2 + ricciTensor g x v w by linarith [hb.1])
    nlinarith
  apply abs_le.mpr
  constructor
  · nlinarith [mul_nonneg ha.1 hc.1]
  · nlinarith [sq_nonneg (ricciTensor g x v w)]

end BryantVerification.Symmetry

namespace BryantVerification.LevelGeometry
theorem gauss_roundness_algebra {R N d C η s : ℝ}
    (hC : 0 < C) (hs : 0 < s) (hslow : C / 2 ≤ s) (hη : 1 ≤ η)
    (hN : 0 ≤ N) (hNup : 2 * N ≤ η * R ^ 2) (hd : |d| ≤ R ^ 2 / 4) :
    |(R / 2 - N / s + d / s) - R / 2| ≤ (η + 1) / C * R ^ 2 := by
  have hd' := abs_le.mp hd
  have hsum : |-N + d| ≤ (η / 2 + 1 / 4) * R ^ 2 := by
    apply abs_le.mpr
    constructor <;> nlinarith
  have hnum : 0 ≤ (η / 2 + 1 / 4) * R ^ 2 := by positivity
  calc
    _ = |(-N + d) / s| := by congr 1; ring
    _ = |-N + d| / s := by rw [abs_div, abs_of_pos hs]
    _ ≤ ((η / 2 + 1 / 4) * R ^ 2) / s := div_le_div_of_nonneg_right hsum hs.le
    _ ≤ ((η / 2 + 1 / 4) * R ^ 2) / (C / 2) :=
      div_le_div_of_nonneg_left hnum (by positivity) hslow
    _ = (η + 1 / 2) / C * R ^ 2 := by field_simp; ring
    _ ≤ (η + 1) / C * R ^ 2 := by
      apply mul_le_mul_of_nonneg_right _ (sq_nonneg R)
      exact (div_le_div_iff_of_pos_right hC).mpr (by linarith)

end BryantVerification.LevelGeometry

