import BryantSymmetry.ScalarTimeControl
import BryantSymmetry.UniformNecks

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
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

/-- A constant rescaling of the field; Q is frozen at the marked point. -/
def curvatureNormalizedPotentialGradient (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (C Q : ℝ) (y : M) : TangentSpace (model 3) y :=
  (Real.sqrt (C * Q))⁻¹ • gradFun g (paperPotential f) y

omit [T2Space M] [SigmaCompactSpace M] in
theorem curvatureNormalizedPotentialGradient_energy
    {C Q : ℝ} (hC : 0 < C) (hQ : 0 < Q)
    (hid : ∀ y : M, metricScalarAt g y +
      g.inner y (gradFun g (paperPotential f) y) (gradFun g (paperPotential f) y) = C)
    (x : M) :
    Q * g.inner x (curvatureNormalizedPotentialGradient g f C Q x)
      (curvatureNormalizedPotentialGradient g f C Q x) = 1 - metricScalarAt g x / C := by
  have hsq := Real.sq_sqrt (show 0 ≤ C * Q by positivity)
  have hs : Real.sqrt (C * Q) ≠ 0 := (Real.sqrt_pos.mpr (mul_pos hC hQ)).ne'
  simp only [curvatureNormalizedPotentialGradient, map_smul, smul_apply, smul_eq_mul]
  field_simp
  rw [Real.sq_sqrt (show 0 ≤ Q * C by positivity)]
  rw [show g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) =
    C - metricScalarAt g x by linarith [hid x]]

theorem steady_curvatureNormalizedPotentialGradient_quad_bound
    (h : SteadyNoncollapsed3 g f kappa) {C Q : ℝ} (hC : 0 < C) (hQ : 0 < Q)
    (x : M) (v : TangentSpace (model 3) x) :
    0 ≤ g.inner x ((LeviCivita g)
      (curvatureNormalizedPotentialGradient g f C Q) x v) v ∧
    Q * g.inner x ((LeviCivita g)
      (curvatureNormalizedPotentialGradient g f C Q) x v) v ≤
      (metricScalarAt g x / (2 * Real.sqrt (C * Q))) * (Q * g.inner x v v) := by
  have hs : 0 < Real.sqrt (C * Q) := Real.sqrt_pos.mpr (mul_pos hC hQ)
  have hh := steady_cov_gradient_quad_bound h x v
  have heq : (LeviCivita g) (curvatureNormalizedPotentialGradient g f C Q) x v =
      (Real.sqrt (C * Q))⁻¹ •
        (LeviCivita g) (fun y => gradFun g (paperPotential f) y) x v := by
    have ht := (LeviCivita g).isCovariantDerivativeOn (s := univ) |>.smul_const
      (Real.sqrt (C * Q))⁻¹
      ((gradFun_contMDiff_total_section g (paperPotential f).contMDiff).mdifferentiable (by simp) x)
    exact congrArg (fun L => L v) ht
  rw [heq]
  simp only [map_smul]
  constructor
  · exact mul_nonneg (inv_nonneg.mpr hs.le) hh.1
  · have hm := mul_le_mul_of_nonneg_left hh.2 (inv_nonneg.mpr hs.le)
    apply (mul_le_mul_of_nonneg_left hm hQ.le).trans_eq
    field_simp

theorem steady_normalized_gradient_small_Ricci
    (h : SteadyNoncollapsed3 g f kappa) :
    ∃ η : ℝ, 1 ≤ η ∧ ∀ C : ℝ, 0 < C → ∀ x : M,
      0 ≤ ricciTensor g x
        (curvatureNormalizedPotentialGradient g f C (metricScalarAt g x) x)
        (curvatureNormalizedPotentialGradient g f C (metricScalarAt g x) x) ∧
      ricciTensor g x
        (curvatureNormalizedPotentialGradient g f C (metricScalarAt g x) x)
        (curvatureNormalizedPotentialGradient g f C (metricScalarAt g x) x) ≤
          η * metricScalarAt g x / (2 * C) := by
  obtain ⟨η, hη, hbound⟩ := steady_scalar_time_control h
  refine ⟨η, hη, fun C hC x => ?_⟩
  have hR := steady_scalar_positive h x
  have hs : 0 < Real.sqrt (C * metricScalarAt g x) := Real.sqrt_pos.mpr (mul_pos hC hR)
  have hsq := Real.sq_sqrt (show 0 ≤ C * metricScalarAt g x by positivity)
  have heq : ricciTensor g x
        (curvatureNormalizedPotentialGradient g f C (metricScalarAt g x) x)
        (curvatureNormalizedPotentialGradient g f C (metricScalarAt g x) x) =
      ricciTensor g x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) /
        (C * metricScalarAt g x) := by
    simp only [curvatureNormalizedPotentialGradient, map_smul, smul_apply, smul_eq_mul]
    field_simp
    rw [Real.sq_sqrt (show 0 ≤ C * metricScalarAt g x by positivity)]
  rw [heq]
  constructor
  · exact div_nonneg (hbound x).1 (mul_pos hC hR).le
  · apply (div_le_iff₀ (mul_pos hC hR)).mpr
    rw [show η * metricScalarAt g x / (2 * C) * (C * metricScalarAt g x) =
      η * metricScalarAt g x ^ 2 / 2 by field_simp [hC.ne']]
    have hb := (hbound x).2
    linarith

end BryantVerification.Symmetry

