import BryantSymmetry.ParabolicCutoffBounds

noncomputable section
open MeasureTheory Set
open scoped ENNReal LineDeriv
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean
set_option maxHeartbeats 1200000
set_option backward.isDefEq.respectTransparency false
variable {X F : Type*} [MeasurableSpace X] [NormedAddCommGroup F] {μ : Measure X}

theorem restricted_lpNorm_mono {p : ℝ≥0∞} {f : X → F} {S T : Set X}
    (hf : MemLp (T.indicator f) p μ) (hS : MeasurableSet S) (hST : S ⊆ T) :
    MemLp (S.indicator f) p μ ∧ lpNorm (S.indicator f) p μ ≤ lpNorm (T.indicator f) p μ := by
  classical
  have he : S.indicator (T.indicator f) = S.indicator f := by
    funext x
    by_cases hx : x ∈ S
    · simp only [indicator_of_mem hx, indicator_of_mem (hST hx)]
    · simp only [indicator_of_notMem hx]
  have hm : MemLp (S.indicator f) p μ := by simpa only [he] using hf.indicator hS
  refine ⟨hm, lpNorm_mono_norm_real hm.aestronglyMeasurable hf ?_⟩
  intro x
  by_cases hx : x ∈ S
  · simp only [indicator_of_mem hx, indicator_of_mem (hST hx), le_refl]
  · simp only [indicator_of_notMem hx, norm_zero]; exact norm_nonneg _

local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)

theorem heatSecondSixNormOn_nonneg (b : OrthonormalBasis (Fin 3) ℝ E3) (f : SchwartzMap ST3 ℂ)
    (S : Set ST3) : 0 ≤ heatSecondSixNormOn b f S :=
  Finset.sum_nonneg (fun _ _ => Finset.sum_nonneg (fun _ _ => lpNorm_nonneg))

theorem heatFirstSixNormOn_nonneg (b : OrthonormalBasis (Fin 3) ℝ E3) (f : SchwartzMap ST3 ℂ)
    (S : Set ST3) : 0 ≤ heatFirstSixNormOn b f S :=
  Finset.sum_nonneg (fun _ _ => lpNorm_nonneg)

theorem heatSecondSixNormOn_mono (b : OrthonormalBasis (Fin 3) ℝ E3) (f : SchwartzMap ST3 ℂ)
    {S T : Set ST3} (hS : MeasurableSet S) (hT : MeasurableSet T) (hST : S ⊆ T) :
    heatSecondSixNormOn b f S ≤ heatSecondSixNormOn b f T := by
  apply Finset.sum_le_sum
  intro i hi
  apply Finset.sum_le_sum
  intro j hj
  exact (restricted_lpNorm_mono (((spaceSecondSchwartz (b i) (b j) f).memLp 6 volume).indicator hT) hS hST).2

theorem heatFirstSixNormOn_mono (b : OrthonormalBasis (Fin 3) ℝ E3) (f : SchwartzMap ST3 ℂ)
    {S T : Set ST3} (hS : MeasurableSet S) (hT : MeasurableSet T) (hST : S ⊆ T) :
    heatFirstSixNormOn b f S ≤ heatFirstSixNormOn b f T := by
  apply Finset.sum_le_sum
  intro i hi
  exact (restricted_lpNorm_mono (((∂_{heatSpaceDirection (b i)} f : SchwartzMap ST3 ℂ).memLp 6 volume).indicator hT) hS hST).2

end BryantVerification.ParabolicLp
