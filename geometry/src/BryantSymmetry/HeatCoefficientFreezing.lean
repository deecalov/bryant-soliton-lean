import BryantSymmetry.HeatTestLpNorm
import BryantSymmetry.ParabolicFreezing

noncomputable section
open MeasureTheory LineDeriv
open scoped ENNReal LineDeriv MatrixOrder
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ

def heatVariableOperator (b : OrthonormalBasis (Fin 3) ℝ E3) (a : ST3 → M3)
    (f : SchwartzMap ST3 ℂ) (z : ST3) : ℂ :=
  heatTimeSchwartz f z - ∑ i, ∑ j, (a z i j : ℂ) * spaceSecondSchwartz (b i) (b j) f z

def heatFreezingError (b : OrthonormalBasis (Fin 3) ℝ E3) (a : ST3 → M3)
    (A : M3) (f : SchwartzMap ST3 ℂ) : ST3 → ℂ :=
  ∑ i, ∑ j, fun z => ((a z i j - A i j : ℝ) : ℂ) * spaceSecondSchwartz (b i) (b j) f z

theorem heat_freezing_identity (b : OrthonormalBasis (Fin 3) ℝ E3)
    (a : ST3 → M3) (A : M3) (f : SchwartzMap ST3 ℂ) :
    (heatMatrixOperator b A f : ST3 → ℂ) = heatVariableOperator b a f + heatFreezingError b a A f := by
  funext z
  simp only [heatMatrixOperator, heatVariableOperator, heatFreezingError, sub_apply,
    sum_apply, Finset.sum_apply, smul_apply, Complex.real_smul, Complex.ofReal_sub, Pi.add_apply]
  simp_rw [sub_mul, Finset.sum_sub_distrib]
  ring

theorem spaceSecond_tsupport_subset (v w : E3) (f : SchwartzMap ST3 ℂ) :
    tsupport (spaceSecondSchwartz v w f) ⊆ tsupport f :=
  (SchwartzMap.tsupport_lineDerivOp_subset _ _).trans
    (SchwartzMap.tsupport_lineDerivOp_subset _ _)

theorem heatFreezingError_bound (b : OrthonormalBasis (Fin 3) ℝ E3)
    (a : ST3 → M3) (A : M3) (f : SchwartzMap ST3 ℂ) {ε : ℝ} (hε : 0 ≤ ε)
    (ha : ∀ i j, AEStronglyMeasurable (fun z => (a z i j : ℂ)) volume)
    (hosc : ∀ z ∈ tsupport f, ∀ i j, |a z i j - A i j| ≤ ε) :
    MemLp (heatFreezingError b a A f) 6 volume ∧
      lpNorm (heatFreezingError b a A f) 6 volume ≤ ε * heatSecondSixNorm b f := by
  have hp (i j : Fin 3) :
      MemLp (fun z => ((a z i j - A i j : ℝ) : ℂ) * spaceSecondSchwartz (b i) (b j) f z) 6 volume ∧
      lpNorm (fun z => ((a z i j - A i j : ℝ) : ℂ) * spaceSecondSchwartz (b i) (b j) f z) 6 volume ≤
        ε * lpNorm (spaceSecondSchwartz (b i) (b j) f) 6 volume := by
    simpa only [Complex.ofReal_sub, Pi.sub_apply] using (lpNorm_bounded_mul
    ((spaceSecondSchwartz (b i) (b j) f).memLp 6 volume)
    ((ha i j).sub (aestronglyMeasurable_const (b := (A i j : ℂ)))) hε (fun z hz => by
      change ‖(a z i j : ℂ) - (A i j : ℂ)‖ ≤ ε
      rw [← Complex.ofReal_sub]
      rw [Complex.norm_real, Real.norm_eq_abs]
      exact hosc z (spaceSecond_tsupport_subset _ _ f
        (subset_tsupport _ (Function.mem_support.2 hz))) i j))
  have hs {g : Fin 3 → ST3 → ℂ} (hg : ∀ i, MemLp (g i) 6 volume) :
      MemLp (∑ i, g i) 6 volume := by
    exact memLp_finsetSum Finset.univ (fun i hi => hg i)
  refine ⟨hs (fun i => hs (fun j => (hp i j).1)), ?_⟩
  calc
    lpNorm (heatFreezingError b a A f) 6 volume ≤
        ∑ i, lpNorm (∑ j, fun z => ((a z i j - A i j : ℝ) : ℂ) *
          spaceSecondSchwartz (b i) (b j) f z) 6 volume :=
      lpNorm_sum_le (fun i hi => hs (fun j => (hp i j).1)) (by norm_num)
    _ ≤ ∑ i, ∑ j, ε * lpNorm (spaceSecondSchwartz (b i) (b j) f) 6 volume := by
      apply Finset.sum_le_sum
      intro i hi
      exact (lpNorm_sum_le (fun j hj => (hp i j).1) (by norm_num)).trans
        (Finset.sum_le_sum (fun j hj => (hp i j).2))
    _ = _ := by simp only [heatSecondSixNorm, Finset.mul_sum]

/-- Small oscillation is absorbed for the actual variable coefficient PDE.
Only coefficient measurability and its oscillation on the test's support
are assumed; the analytic estimate is a conclusion. -/
theorem heatVariable_second_Lsix_absorb (b : OrthonormalBasis (Fin 3) ℝ E3)
    (a : ST3 → M3) (A : M3) (hA : A.PosDef) (f : SchwartzMap ST3 ℂ)
    {ε : ℝ} (hε : 0 ≤ ε)
    (ha : ∀ i j, AEStronglyMeasurable (fun z => (a z i j : ℂ)) volume)
    (hosc : ∀ z ∈ tsupport f, ∀ i j, |a z i j - A i j| ≤ ε)
    (hsmall : heatMatrixConstant b A hA * ε ≤ 1 / 2) :
    MemLp (heatVariableOperator b a f) 6 volume ∧
      heatSecondSixNorm b f ≤ 2 * heatMatrixConstant b A hA *
        lpNorm (heatVariableOperator b a f) 6 volume := by
  have he := heatFreezingError_bound b a A f hε ha hosc
  have hid : heatVariableOperator b a f = (heatMatrixOperator b A f : ST3 → ℂ) -
      heatFreezingError b a A f := by
    rw [heat_freezing_identity]; abel
  have hq : MemLp (heatVariableOperator b a f) 6 volume := by
    rw [hid]; exact ((heatMatrixOperator b A f).memLp 6 volume).sub he.1
  refine ⟨hq, ?_⟩
  have hbase := heatMatrix_second_sum_lpNorm b A hA f
  rw [heat_freezing_identity] at hbase
  have htriangle := lpNorm_add_le (g := heatFreezingError b a A f) hq (by norm_num : (1:ℝ≥0∞) ≤ 6)
  have hC := (heatMatrixConstant_pos b A hA).le
  have hmul := mul_le_mul_of_nonneg_left (htriangle.trans (add_le_add le_rfl he.2)) hC
  have hh := hbase.trans hmul
  have hnonneg := heatSecondSixNorm_nonneg b f
  nlinarith [mul_le_mul_of_nonneg_right hsmall hnonneg]

end BryantVerification.ParabolicLp
