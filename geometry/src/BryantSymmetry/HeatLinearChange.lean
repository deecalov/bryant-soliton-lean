import BryantSymmetry.LinearChangeLp

noncomputable section
open MeasureTheory
open scoped ENNReal LineDeriv
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean

set_option maxHeartbeats 1600000
variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
variable {ι : Type*} [Fintype ι]

def heatLinearChange (L : V ≃L[ℝ] V) : WithLp 2 (ℝ × V) ≃L[ℝ] WithLp 2 (ℝ × V) :=
  (WithLp.prodContinuousLinearEquiv 2 ℝ ℝ V).trans
    (((ContinuousLinearEquiv.refl ℝ ℝ).prodCongr L).trans
      (WithLp.prodContinuousLinearEquiv 2 ℝ ℝ V).symm)

@[simp] theorem heatLinearChange_time (L : V ≃L[ℝ] V) :
    heatLinearChange L (heatTimeDirection (V := V)) = heatTimeDirection := by
  simp [heatLinearChange, heatTimeDirection]

@[simp] theorem heatLinearChange_space (L : V ≃L[ℝ] V) (v : V) :
    heatLinearChange L (heatSpaceDirection v) = heatSpaceDirection (L v) := rfl

def heatPullback (L : V ≃L[ℝ] V) :
    SchwartzMap (WithLp 2 (ℝ × V)) ℂ →L[ℂ] SchwartzMap (WithLp 2 (ℝ × V)) ℂ :=
  SchwartzMap.compCLMOfContinuousLinearEquiv ℂ (heatLinearChange L)

def heatFrameOperator (b : OrthonormalBasis ι ℝ V) (L : V ≃L[ℝ] V)
    (f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ) : SchwartzMap (WithLp 2 (ℝ × V)) ℂ :=
  heatTimeSchwartz f - ∑ i, spaceSecondSchwartz (L (b i)) (L (b i)) f

theorem spaceSecond_heatPullback (L : V ≃L[ℝ] V) (v w : V)
    (f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ) :
    spaceSecondSchwartz v w (heatPullback L f) =
      heatPullback L (spaceSecondSchwartz (L v) (L w) f) := by
  simp only [spaceSecondSchwartz, heatPullback,
    SchwartzMap.lineDerivOp_compCLMOfContinuousLinearEquiv, heatLinearChange_space]

theorem heatTest_heatPullback (b : OrthonormalBasis ι ℝ V) (L : V ≃L[ℝ] V)
    (f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ) :
    heatTestOperator b (heatPullback L f) = heatPullback L (heatFrameOperator b L f) := by
  simp only [heatTestOperator, heatLaplacianSchwartz, heatFrameOperator, map_sub, map_sum,
    spaceSecond_heatPullback]
  congr 1
  simpa only [heatLinearChange_time, heatTimeSchwartz, heatPullback] using
    (SchwartzMap.lineDerivOp_compCLMOfContinuousLinearEquiv
      (heatTimeDirection (V := V)) (heatLinearChange L) f (𝕜 := ℂ))

variable [FiniteDimensional ℝ V] [MeasurableSpace V] [BorelSpace V]

local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)

/-- The constant positive definite principal operator, represented by an
invertible spatial frame. No change-of-measure assumption is supplied. -/
theorem heatFrame_second_Lsix_bound (b : OrthonormalBasis ι ℝ E3)
    (L : E3 ≃L[ℝ] E3) (v w : E3) (f : SchwartzMap ST3 ℂ) :
    eLpNorm (spaceSecondSchwartz v w f) 6 volume ≤
      ENNReal.ofReal (heatHessianInterpolationConstant (L.symm v) (L.symm w)) *
        eLpNorm (heatFrameOperator b L f) 6 volume := by
  have h := heatTest_second_Lsix_bound b (L.symm v) (L.symm w) (heatPullback L f)
  rw [spaceSecond_heatPullback, L.apply_symm_apply, L.apply_symm_apply,
    heatTest_heatPullback] at h
  exact Lp_bound_of_linear_change (heatLinearChange L) _ _ 6 (by norm_num) _ h

end BryantVerification.ParabolicLp
