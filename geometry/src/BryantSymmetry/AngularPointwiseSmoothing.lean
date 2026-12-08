import BryantSymmetry.AngularHeatSmoothing
import DifferentialGeometry.Analysis.Spectral.Tensor.Estimates.Embedding.H2Pointwise
import DifferentialGeometry.Analysis.Spectral.Intrinsic.HeatSemigroup.Spectral.Smoothing

noncomputable section
open Bundle Manifold Set MeasureTheory
open scoped Manifold ContDiff BigOperators RealInnerProductSpace InnerProductSpace
namespace BryantVerification.Angular
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Analysis.Elliptic
open DifferentialGeometry.Integral.L2 DifferentialGeometry.Analysis.Spectral
open DifferentialGeometry.Analysis.Parabolic.TensorSpectral
open DifferentialGeometry.Analysis.Parabolic.TensorHeatEquation

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {E H M : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [FiniteDimensional ℝ E] [NeZero (Module.finrank ℝ E)]
  [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
  [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]
  [T2Space M] [I.Boundaryless] [CompactSpace M] [SigmaCompactSpace M]

def angularBaseH0 (g : SmoothRiemannianMetric I M) (U : TensorL2 0 1 g) :
    TensorHs (I := I) (M := M) g 0 1 0 :=
  (tensorHsZeroEquivL2 (tensorResolventL2_isCompactOperator g 0 1)).symm U

theorem angularBaseH0_norm (g : SmoothRiemannianMetric I M) (U : TensorL2 0 1 g) :
    ‖angularBaseH0 g U‖ = ‖U‖ := by
  exact (tensorHsZeroEquivL2 (tensorResolventL2_isCompactOperator g 0 1)).symm.norm_map U

theorem angularHeatHs_smooth_output (g : SmoothRiemannianMetric I M)
    {t : ℝ} (ht : 0 < t) (b : ℝ) (U : TensorL2 0 1 g) (S : SmoothCcTensor g 0 1)
    (hS : (S : TensorL2 0 1 g) = Real.exp t •
      DifferentialGeometry.Analysis.Spectral.tensorHeatSemigroup g 0 1 t U) :
    ccTensorToHs g 1 b S = angularHeatHs g ht 0 b (angularBaseH0 g U) := by
  apply TensorHs.ext
  funext i
  rw [ccTensorToHs_coeff,angularHeatHs_coeff]
  change tensorL2Coeff (tensorResolventL2_isCompactOperator g 0 1) (S : TensorL2 0 1 g) i = _
  rw [hS]
  simp only [tensorL2Coeff_eq_inner,real_inner_smul_right]
  rw [tensorHeatSemigroup_inner_eigenbasis g 0 1 ht.le]
  have hb := tensorHsZeroEquivL2_symm_coeff (tensorResolventL2_isCompactOperator g 0 1) U i
  change (angularBaseH0 g U).coeff i = _ at hb
  rw [hb,tensorL2Coeff_eq_inner,← mul_assoc,← Real.exp_add]
  congr 2
  ring

/-- Uniform pointwise estimate for every actual smooth representative of the heat output.
The hypothesis specifies the heat output in L2; no pointwise bound is assumed. -/
theorem angularHeat_uniform_pointwise
    (hdim : Module.finrank ℝ E = 2) (g : SmoothRiemannianMetric I M)
    (hRic : ∀ x v, DifferentialGeometry.Geometry.Curvature.ricciTensor g x v v = g.inner x v v) :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ (t : ℝ) (_ht : 1 ≤ t) (U : TensorL2 0 1 g)
      (S : SmoothCcTensor g 0 1),
      (S : TensorL2 0 1 g) = Real.exp t •
        DifferentialGeometry.Analysis.Spectral.tensorHeatSemigroup g 0 1 t U →
      ∀ x, riemannianFiberNormSq g 0 1 x (S.toSection x) ≤ C ^ 2 * ‖U‖ ^ 2 := by
  obtain ⟨Cp,hCp,hp⟩ := hsC0_fiber_sq g 1
  obtain ⟨Cs,hCs,hs⟩ := angularHeatHs_uniform_after_one hdim g hRic (a := 0) (b := 2) (by norm_num)
  refine ⟨Cp*Cs,mul_nonneg hCp hCs,?_⟩
  intro t ht U S hS x
  have hp' := hp S x
  have hindex : ((Module.finrank ℝ E / 2 + 1 : ℕ) : ℝ) = 2 := by rw [hdim]; norm_num
  rw [hindex] at hp'
  have h0 : 0 < t := by linarith
  rw [angularHeatHs_smooth_output g h0 2 U S hS] at hp'
  have hs' := hs t ht (angularBaseH0 g U)
  rw [angularBaseH0_norm] at hs'
  calc
    _ ≤ Cp^2 * ‖angularHeatHs g h0 0 2 (angularBaseH0 g U)‖^2 := hp'
    _ ≤ Cp^2 * (Cs*‖U‖)^2 := mul_le_mul_of_nonneg_left
      (pow_le_pow_left₀ (norm_nonneg _) hs' 2) (sq_nonneg Cp)
    _ = _ := by ring

end BryantVerification.Angular
