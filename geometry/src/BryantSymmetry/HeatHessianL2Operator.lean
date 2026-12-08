import DifferentialGeometry.Analysis.Parabolic.Euclidean.HeatKernel.Hessian.L2

noncomputable section
open MeasureTheory
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean

variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
  [FiniteDimensional ℝ V] [MeasurableSpace V] [BorelSpace V]

private abbrev SpaceTimeL2 (V : Type*) [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    [FiniteDimensional ℝ V] [MeasurableSpace V] [BorelSpace V] :=
  Lp ℂ 2 (volume : Measure (WithLp 2 (ℝ × V)))

theorem heat_hessian_frequency_add (v w : V) (f g : SpaceTimeL2 V) :
    heatHessFreq v w (f+g)=heatHessFreq v w f+heatHessFreq v w g := by
  apply Lp.ext
  filter_upwards [heatHessFreq_ae v w (f+g),heatHessFreq_ae v w f,heatHessFreq_ae v w g,
    Lp.coeFn_add f g,Lp.coeFn_add (heatHessFreq v w f) (heatHessFreq v w g)] with x hfg hf hg hin hout
  rw [hfg,hout]
  change heatHessSym v w x*(f+g) x=heatHessFreq v w f x+heatHessFreq v w g x
  rw [hf,hg,hin]
  exact mul_add _ _ _

theorem heat_hessian_frequency_smul (v w : V) (c : ℂ) (f : SpaceTimeL2 V) :
    heatHessFreq v w (c • f)=c • heatHessFreq v w f := by
  apply Lp.ext
  filter_upwards [heatHessFreq_ae v w (c • f),heatHessFreq_ae v w f,
    Lp.coeFn_smul c f,Lp.coeFn_smul c (heatHessFreq v w f)] with x hcf hf hin hout
  rw [hcf,hout]
  change heatHessSym v w x*(c • f) x=c • heatHessFreq v w f x
  rw [hf,hin]
  change heatHessSym v w x*(c*f x)=c*(heatHessSym v w x*f x)
  ring

theorem heat_hessian_L2_add (v w : V) (f g : SpaceTimeL2 V) :
    heatHessL2 v w (f+g)=heatHessL2 v w f+heatHessL2 v w g := by
  unfold heatHessL2
  rw [map_add,heat_hessian_frequency_add,map_add]

theorem heat_hessian_L2_smul (v w : V) (c : ℂ) (f : SpaceTimeL2 V) :
    heatHessL2 v w (c • f)=c • heatHessL2 v w f := by
  unfold heatHessL2
  rw [map_smul,heat_hessian_frequency_smul,map_smul]

/-- The genuine Fourier multiplier as a bounded linear operator. Its
identification with the off-diagonal Gaussian kernel is a separate theorem. -/
def heatHessianL2Operator (v w : V) : SpaceTimeL2 V →L[ℂ] SpaceTimeL2 V :=
  ({toFun := heatHessL2 v w
    map_add' := heat_hessian_L2_add v w
    map_smul' := heat_hessian_L2_smul v w} : SpaceTimeL2 V →ₗ[ℂ] SpaceTimeL2 V).mkContinuous
      (‖v‖*‖w‖) (heatHessL2_norm v w)

theorem heatHessianL2Operator_apply (v w : V) (f : SpaceTimeL2 V) :
    heatHessianL2Operator v w f=heatHessL2 v w f := rfl

theorem heatHessianL2Operator_norm (v w : V) :
    ‖heatHessianL2Operator v w‖≤‖v‖*‖w‖ := by
  apply ContinuousLinearMap.opNorm_le_bound (heatHessianL2Operator v w)
    (mul_nonneg (norm_nonneg _) (norm_nonneg _))
  exact heatHessL2_norm v w

end BryantVerification.ParabolicLp
