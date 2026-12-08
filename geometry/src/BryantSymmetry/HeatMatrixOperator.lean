import BryantSymmetry.HeatLinearChange
import Mathlib.Analysis.Matrix.Order

noncomputable section
open MeasureTheory LineDeriv
open scoped ENNReal LineDeriv MatrixOrder
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean
set_option maxHeartbeats 2400000

variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
variable {ι : Type*} [Fintype ι] [DecidableEq ι]

def heatMatrixOperator (b : OrthonormalBasis ι ℝ V) (A : Matrix ι ι ℝ)
    (f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ) : SchwartzMap (WithLp 2 (ℝ × V)) ℂ :=
  heatTimeSchwartz f - ∑ i, ∑ j, A i j • spaceSecondSchwartz (b i) (b j) f

omit [DecidableEq ι] in
theorem heatSpaceDirection_sum (c : ι → ℝ) (b : ι → V) :
    heatSpaceDirection (∑ i, c i • b i) = ∑ i, c i • heatSpaceDirection (b i) := by
  apply WithLp.ofLp_injective 2
  simp only [heatSpaceDirection, WithLp.ofLp_toLp, WithLp.ofLp_sum, WithLp.ofLp_smul]
  simpa only [LinearMap.inr_apply, Prod.smul_mk, smul_zero] using
    (map_sum (LinearMap.inr ℝ ℝ V) (fun i => c i • b i) Finset.univ)

omit [DecidableEq ι] in
theorem spaceSecond_sum_smul (b : ι → V) (c d : ι → ℝ)
    (f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ) :
    spaceSecondSchwartz (∑ i, c i • b i) (∑ j, d j • b j) f =
      ∑ i, ∑ j, (c i * d j) • spaceSecondSchwartz (b i) (b j) f := by
  simp only [spaceSecondSchwartz, heatSpaceDirection_sum, lineDerivOp_left_sum,
    lineDerivOp_left_smul, lineDerivOp_sum, lineDerivOp_smul, Finset.smul_sum, smul_smul]
  rw [Finset.sum_comm]
  simp only [mul_comm]

variable [FiniteDimensional ℝ V]

def heatMatrixFrame (b : OrthonormalBasis ι ℝ V) (B : Matrix ι ι ℝ)
    (hB : IsUnit B.det) : V ≃L[ℝ] V :=
  (Matrix.toLinearEquiv b.toBasis B hB).toContinuousLinearEquiv

theorem heatMatrixFrame_basis (b : OrthonormalBasis ι ℝ V) (B : Matrix ι ι ℝ)
    (hB : IsUnit B.det) (k : ι) :
    heatMatrixFrame b B hB (b k) = ∑ i, B i k • b i := by
  exact Matrix.toLin_self b.toBasis b.toBasis B k

theorem heatFrame_eq_matrix (b : OrthonormalBasis ι ℝ V) (B : Matrix ι ι ℝ)
    (hB : IsUnit B.det) (f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ) :
    heatFrameOperator b (heatMatrixFrame b B hB) f = heatMatrixOperator b (B * B.transpose) f := by
  simp only [heatFrameOperator, heatMatrixOperator, heatMatrixFrame_basis,
    spaceSecond_sum_smul, Matrix.mul_apply, Matrix.transpose_apply, Finset.sum_smul]
  congr 1
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro i hi
  rw [Finset.sum_comm]

theorem heatMatrix_sqrt_det_unit {A : Matrix ι ι ℝ} (hA : A.PosDef) :
    IsUnit (CFC.sqrt A).det := by
  rw [isUnit_iff_ne_zero, hA.posSemidef.det_sqrt]
  simpa only [RCLike.sqrt_real] using (Real.sqrt_pos.2 hA.det_pos).ne'

theorem heatMatrix_sqrt_mul_transpose {A : Matrix ι ι ℝ} (hA : A.PosDef) :
    CFC.sqrt A * (CFC.sqrt A).transpose = A := by
  have hs : (CFC.sqrt A).transpose = CFC.sqrt A :=
    Matrix.isHermitian_iff_isSymm.mp
      (Matrix.nonneg_iff_posSemidef.mp (CFC.sqrt_nonneg A)).isHermitian
  rw [hs, ← pow_two, CFC.sq_sqrt A hA.posSemidef.nonneg]

local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)

/-- Actual L6 second derivative estimate for every constant real positive
definite principal matrix, with its square root constructed in the proof. -/
theorem heatMatrix_second_Lsix_bound (b : OrthonormalBasis (Fin 3) ℝ E3)
    (A : Matrix (Fin 3) (Fin 3) ℝ) (hA : A.PosDef) (v w : E3)
    (f : SchwartzMap ST3 ℂ) :
    eLpNorm (spaceSecondSchwartz v w f) 6 volume ≤
      ENNReal.ofReal (heatHessianInterpolationConstant
        ((heatMatrixFrame b (CFC.sqrt A) (heatMatrix_sqrt_det_unit hA)).symm v)
        ((heatMatrixFrame b (CFC.sqrt A) (heatMatrix_sqrt_det_unit hA)).symm w)) *
      eLpNorm (heatMatrixOperator b A f) 6 volume := by
  have h := heatFrame_second_Lsix_bound b
    (heatMatrixFrame b (CFC.sqrt A) (heatMatrix_sqrt_det_unit hA)) v w f
  rw [heatFrame_eq_matrix, heatMatrix_sqrt_mul_transpose hA] at h
  exact h

end BryantVerification.ParabolicLp
