import BryantSymmetry.HeatTestOperator
import BryantSymmetry.HeatHessianLpOperators

noncomputable section
open MeasureTheory FourierTransform
open scoped ENNReal LineDeriv
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean

set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
  [FiniteDimensional ℝ V] [MeasurableSpace V] [BorelSpace V]
variable {ι : Type*} [Fintype ι]

/-- Exact identification of the actual Fourier multiplier with second
derivatives of a Schwartz test, including the zero Fourier frequency. -/
theorem heatHessianL2_heatTestOperator (b : OrthonormalBasis ι ℝ V)
    (v w : V) (f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ) :
    heatHessL2 v w ((heatTestOperator b f).toLp 2 volume) =
      (spaceSecondSchwartz v w f).toLp 2 volume := by
  apply (Lp.fourierTransformₗᵢ (WithLp 2 (ℝ × V)) ℂ).injective
  have hT : 𝓕 (heatHessL2 v w ((heatTestOperator b f).toLp 2 volume)) =
      heatHessFreq v w (𝓕 ((heatTestOperator b f).toLp 2 volume)) := heatHessL2_fourier v w _
  change 𝓕 (heatHessL2 v w ((heatTestOperator b f).toLp 2 volume)) =
    𝓕 ((spaceSecondSchwartz v w f).toLp 2 volume)
  rw [hT, SchwartzMap.toLp_fourier_eq, SchwartzMap.toLp_fourier_eq]
  apply Lp.ext
  filter_upwards [heatHessFreq_ae v w ((𝓕 (heatTestOperator b f)).toLp 2 volume),
    (𝓕 (heatTestOperator b f)).coeFn_toLp 2 volume,
    (𝓕 (spaceSecondSchwartz v w f)).coeFn_toLp 2 volume] with q hm hf hg
  rw [hm, hf, hg, heatTestOperator_fourier, spaceSecondSchwartz_fourier,
    ← mul_assoc, heatHessSym_mul_heatTestSymbol]

omit [FiniteDimensional ℝ V] [MeasurableSpace V] [BorelSpace V] in
theorem spaceSecondSchwartz_apply (v w : V)
    (f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ) (q : WithLp 2 (ℝ × V)) :
    spaceSecondSchwartz v w f q =
      fderiv ℝ (fun z => fderiv ℝ f z (heatSpaceDirection w)) q (heatSpaceDirection v) := by
  rw [spaceSecondSchwartz, SchwartzMap.lineDerivOp_apply_eq_fderiv]
  congr 2

omit [FiniteDimensional ℝ V] [MeasurableSpace V] [BorelSpace V] in
theorem heatTestOperator_apply (b : OrthonormalBasis ι ℝ V)
    (f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ) (q : WithLp 2 (ℝ × V)) :
    heatTestOperator b f q = fderiv ℝ f q heatTimeDirection -
      ∑ i, fderiv ℝ (fun z => fderiv ℝ f z (heatSpaceDirection (b i))) q
        (heatSpaceDirection (b i)) := by
  rw [heatTestOperator, sub_apply, heatTimeSchwartz,
    SchwartzMap.lineDerivOp_apply_eq_fderiv, heatLaplacianSchwartz, sum_apply]
  simp_rw [spaceSecondSchwartz_apply]

local notation "ST" => WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))

theorem heatTest_second_Lsix_bound (b : OrthonormalBasis ι ℝ (EuclideanSpace ℝ (Fin 3)))
    (v w : EuclideanSpace ℝ (Fin 3)) (f : SchwartzMap ST ℂ) :
    eLpNorm (spaceSecondSchwartz v w f) 6 volume ≤
      ENNReal.ofReal (heatHessianInterpolationConstant v w) *
        eLpNorm (heatTestOperator b f) 6 volume := by
  have h := heatHessianL2_Lsix v w ((heatTestOperator b f).toLp 2 volume)
  rw [heatHessianL2_heatTestOperator b] at h
  have hleft := eLpNorm_congr_ae ((spaceSecondSchwartz v w f).coeFn_toLp 2 volume) (p := 6)
  have hright := eLpNorm_congr_ae ((heatTestOperator b f).coeFn_toLp 2 volume) (p := 6)
  simpa only [hleft, hright] using h

end BryantVerification.ParabolicLp
