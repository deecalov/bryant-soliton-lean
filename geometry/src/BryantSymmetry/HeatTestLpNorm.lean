import BryantSymmetry.HeatMatrixOperator
import Mathlib.MeasureTheory.Function.LpSeminorm.LpNorm

noncomputable section
open MeasureTheory
open scoped ENNReal MatrixOrder
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean
set_option maxHeartbeats 1600000

variable {X : Type*} [MeasurableSpace X] {μ : Measure X}

/-- A bounded coefficient times an actual Lp function. The bound may be
restricted to the support of that function. -/
theorem lpNorm_bounded_mul {a f : X → ℂ} {p : ℝ≥0∞} {K : ℝ}
    (hf : MemLp f p μ) (ha : AEStronglyMeasurable a μ) (hK : 0 ≤ K)
    (hb : ∀ x, f x ≠ 0 → ‖a x‖ ≤ K) :
    MemLp (fun x => a x * f x) p μ ∧
      lpNorm (fun x => a x * f x) p μ ≤ K * lpNorm f p μ := by
  have hpoint (x : X) : ‖a x * f x‖ ≤ ‖K • f x‖ := by
    rw [norm_mul, norm_smul, Real.norm_eq_abs, abs_of_nonneg hK]
    by_cases hx : f x = 0
    · simp [hx]
    · exact mul_le_mul_of_nonneg_right (hb x hx) (norm_nonneg _)
  have hm := (hf.const_smul K).mono (ha.mul hf.aestronglyMeasurable) (Filter.Eventually.of_forall hpoint)
  refine ⟨hm, ?_⟩
  have hh := eLpNorm_mono (p := p) (μ := μ) hpoint
  have hr := ENNReal.toReal_mono (hf.const_smul K).eLpNorm_ne_top hh
  change (eLpNorm (a * f) p μ).toReal ≤ (eLpNorm (K • f) p μ).toReal at hr
  rw [toReal_eLpNorm hm.aestronglyMeasurable,
    toReal_eLpNorm (hf.const_smul K).aestronglyMeasurable, lpNorm_const_smul] at hr
  simpa only [coe_nnnorm, Real.norm_eq_abs, abs_of_nonneg hK, Pi.mul_def] using hr

local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)

def heatMatrixConstant (b : OrthonormalBasis (Fin 3) ℝ E3)
    (A : Matrix (Fin 3) (Fin 3) ℝ) (hA : A.PosDef) : ℝ :=
  ∑ i, ∑ j, heatHessianInterpolationConstant
    ((heatMatrixFrame b (CFC.sqrt A) (heatMatrix_sqrt_det_unit hA)).symm (b i))
    ((heatMatrixFrame b (CFC.sqrt A) (heatMatrix_sqrt_det_unit hA)).symm (b j))

def heatSecondSixNorm (b : OrthonormalBasis (Fin 3) ℝ E3) (f : SchwartzMap ST3 ℂ) : ℝ :=
  ∑ i, ∑ j, lpNorm (spaceSecondSchwartz (b i) (b j) f) 6 volume

theorem heatMatrixConstant_pos (b : OrthonormalBasis (Fin 3) ℝ E3)
    (A : Matrix (Fin 3) (Fin 3) ℝ) (hA : A.PosDef) : 0 < heatMatrixConstant b A hA := by
  unfold heatMatrixConstant
  apply Finset.sum_pos
  · intro i hi
    exact Finset.sum_pos (fun j hj => heatHessianInterpolationConstant_pos _ _) (by simp)
  · simp

theorem heatSecondSixNorm_nonneg (b : OrthonormalBasis (Fin 3) ℝ E3)
    (f : SchwartzMap ST3 ℂ) : 0 ≤ heatSecondSixNorm b f :=
  Finset.sum_nonneg (fun _ _ => Finset.sum_nonneg (fun _ _ => lpNorm_nonneg))

theorem heatMatrix_second_lpNorm (b : OrthonormalBasis (Fin 3) ℝ E3)
    (A : Matrix (Fin 3) (Fin 3) ℝ) (hA : A.PosDef) (v w : E3) (f : SchwartzMap ST3 ℂ) :
    lpNorm (spaceSecondSchwartz v w f) 6 volume ≤
      heatHessianInterpolationConstant
        ((heatMatrixFrame b (CFC.sqrt A) (heatMatrix_sqrt_det_unit hA)).symm v)
        ((heatMatrixFrame b (CFC.sqrt A) (heatMatrix_sqrt_det_unit hA)).symm w) *
      lpNorm (heatMatrixOperator b A f) 6 volume := by
  have h := heatMatrix_second_Lsix_bound b A hA v w f
  have hf := (heatMatrixOperator b A f).memLp 6 volume
  have hh := ENNReal.toReal_mono (ENNReal.mul_ne_top ENNReal.ofReal_ne_top hf.eLpNorm_ne_top) h
  simpa only [toReal_eLpNorm ((spaceSecondSchwartz v w f).memLp 6 volume).aestronglyMeasurable,
    ENNReal.toReal_mul, ENNReal.toReal_ofReal (heatHessianInterpolationConstant_pos _ _).le,
    toReal_eLpNorm hf.aestronglyMeasurable] using hh

theorem heatMatrix_second_sum_lpNorm (b : OrthonormalBasis (Fin 3) ℝ E3)
    (A : Matrix (Fin 3) (Fin 3) ℝ) (hA : A.PosDef) (f : SchwartzMap ST3 ℂ) :
    heatSecondSixNorm b f ≤ heatMatrixConstant b A hA * lpNorm (heatMatrixOperator b A f) 6 volume := by
  unfold heatSecondSixNorm heatMatrixConstant
  simp_rw [Finset.sum_mul]
  exact Finset.sum_le_sum (fun i hi => Finset.sum_le_sum (fun j hj =>
    heatMatrix_second_lpNorm b A hA (b i) (b j) f))

end BryantVerification.ParabolicLp
