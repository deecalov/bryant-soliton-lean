import BryantSymmetry.HeatTestIdentification

noncomputable section
open MeasureTheory LineDeriv
open scoped ENNReal LineDeriv MatrixOrder
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ

theorem heatTime_variable_identity (b : OrthonormalBasis (Fin 3) ℝ E3)
    (a : ST3 → M3) (f : SchwartzMap ST3 ℂ) :
    (heatTimeSchwartz f : ST3 → ℂ) = heatVariableOperator b a f + heatFreezingError b a 0 f := by
  have hh := heat_freezing_identity b a 0 f
  simpa only [heatMatrixOperator, Matrix.zero_apply, zero_smul, Finset.sum_const_zero, sub_zero] using hh

theorem heatVariable_time_lpNorm (b : OrthonormalBasis (Fin 3) ℝ E3)
    (a : ST3 → M3) (f : SchwartzMap ST3 ℂ) {M : ℝ} (hM : 0 ≤ M)
    (ha : ∀ i j, AEStronglyMeasurable (fun z => (a z i j : ℂ)) volume)
    (hb : ∀ z ∈ tsupport f, ∀ i j, |a z i j| ≤ M) :
    MemLp (heatVariableOperator b a f) 6 volume ∧
      lpNorm (heatTimeSchwartz f) 6 volume ≤
        lpNorm (heatVariableOperator b a f) 6 volume + M * heatSecondSixNorm b f := by
  have he := heatFreezingError_bound b a 0 f hM ha (by simpa only [Matrix.zero_apply, sub_zero] using hb)
  have hid : heatVariableOperator b a f = (heatTimeSchwartz f : ST3 → ℂ) - heatFreezingError b a 0 f := by
    rw [heatTime_variable_identity]; abel
  have hq : MemLp (heatVariableOperator b a f) 6 volume := by
    rw [hid]; exact ((heatTimeSchwartz f).memLp 6 volume).sub he.1
  refine ⟨hq, ?_⟩
  rw [heatTime_variable_identity]
  exact (lpNorm_add_le hq (g := heatFreezingError b a 0 f) (by norm_num)).trans (add_le_add le_rfl he.2)

theorem heatVariable_time_second_Lsix_absorb (b : OrthonormalBasis (Fin 3) ℝ E3)
    (a : ST3 → M3) (A : M3) (hA : A.PosDef) (f : SchwartzMap ST3 ℂ)
    {ε M : ℝ} (hε : 0 ≤ ε) (hM : 0 ≤ M)
    (ha : ∀ i j, AEStronglyMeasurable (fun z => (a z i j : ℂ)) volume)
    (hosc : ∀ z ∈ tsupport f, ∀ i j, |a z i j - A i j| ≤ ε)
    (hsmall : heatMatrixConstant b A hA * ε ≤ 1 / 2)
    (hb : ∀ z ∈ tsupport f, ∀ i j, |a z i j| ≤ M) :
    lpNorm (heatTimeSchwartz f) 6 volume + heatSecondSixNorm b f ≤
      (1 + 2 * (M + 1) * heatMatrixConstant b A hA) * lpNorm (heatVariableOperator b a f) 6 volume := by
  have hs := (heatVariable_second_Lsix_absorb b a A hA f hε ha hosc hsmall).2
  have ht := (heatVariable_time_lpNorm b a f hM ha hb).2
  have hm := mul_le_mul_of_nonneg_left hs hM
  nlinarith only [hs, ht, hm]

end BryantVerification.ParabolicLp
