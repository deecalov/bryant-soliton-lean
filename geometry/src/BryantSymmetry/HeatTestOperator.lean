import BryantSymmetry.HeatSourceSchwartz

noncomputable section
open MeasureTheory Real Complex FourierTransform
open scoped LineDeriv RealInnerProductSpace
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean

set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
  [FiniteDimensional ℝ V] [MeasurableSpace V] [BorelSpace V]
variable {ι : Type*} [Fintype ι]

def heatTimeDirection : WithLp 2 (ℝ × V) := WithLp.toLp 2 (1, 0)

def heatTimeSchwartz (f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ) :
    SchwartzMap (WithLp 2 (ℝ × V)) ℂ := ∂_{heatTimeDirection (V := V)} f

def heatLaplacianSchwartz (b : OrthonormalBasis ι ℝ V)
    (f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ) : SchwartzMap (WithLp 2 (ℝ × V)) ℂ :=
  ∑ i, spaceSecondSchwartz (b i) (b i) f

/-- The actual time derivative minus the Euclidean spatial Laplacian. -/
def heatTestOperator (b : OrthonormalBasis ι ℝ V)
    (f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ) : SchwartzMap (WithLp 2 (ℝ × V)) ℂ :=
  heatTimeSchwartz f - heatLaplacianSchwartz b f

def heatTestSymbol (q : WithLp 2 (ℝ × V)) : ℂ :=
  ((4 * π ^ 2 * ‖q.snd‖ ^ 2 : ℝ) : ℂ) + ((2 * π * q.fst : ℝ) : ℂ) * I

theorem heatTimeSchwartz_fourier (f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ)
    (q : WithLp 2 (ℝ × V)) :
    𝓕 (heatTimeSchwartz f) q = ((2 * π * q.fst : ℝ) : ℂ) * I * 𝓕 f q := by
  rw [heatTimeSchwartz, SchwartzMap.fourier_lineDerivOp_eq]
  have ht : (fun x : WithLp 2 (ℝ × V) => inner ℝ x heatTimeDirection).HasTemperateGrowth :=
    ((innerSL ℝ).flip heatTimeDirection).hasTemperateGrowth
  rw [← SchwartzMap.smulLeftCLM_ofReal ℂ ht]
  rw [smul_apply, SchwartzMap.smulLeftCLM_apply_apply (by fun_prop)]
  simp only [smul_eq_mul, WithLp.prod_inner_apply, heatTimeDirection,
    WithLp.ofLp_fst, inner_zero_right, add_zero, Real.inner_apply, mul_one]
  push_cast
  simp [mul_assoc, mul_comm]

theorem heatLaplacianSchwartz_fourier (b : OrthonormalBasis ι ℝ V)
    (f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ) (q : WithLp 2 (ℝ × V)) :
    𝓕 (heatLaplacianSchwartz b f) q = -((4 * π ^ 2 * ‖q.snd‖ ^ 2 : ℝ) : ℂ) * 𝓕 f q := by
  rw [heatLaplacianSchwartz, fourier_sum, sum_apply]
  simp_rw [spaceSecondSchwartz_fourier]
  have hsum : (∑ i, -((4 * π ^ 2 * inner ℝ (b i) q.snd * inner ℝ (b i) q.snd : ℝ) : ℂ)) =
      -((4 * π ^ 2 * ‖q.snd‖ ^ 2 : ℝ) : ℂ) := by
    rw [Finset.sum_neg_distrib, ← Complex.ofReal_sum]
    congr 2
    simp_rw [mul_assoc, ← pow_two]
    simp_rw [← Finset.mul_sum]
    rw [b.sum_sq_inner_right]
  rw [← Finset.sum_mul, hsum]

theorem heatTestOperator_fourier (b : OrthonormalBasis ι ℝ V)
    (f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ) (q : WithLp 2 (ℝ × V)) :
    𝓕 (heatTestOperator b f) q = heatTestSymbol q * 𝓕 f q := by
  have hsub : 𝓕 (heatTimeSchwartz f - heatLaplacianSchwartz b f) =
      𝓕 (heatTimeSchwartz f) - 𝓕 (heatLaplacianSchwartz b f) :=
    map_sub (fourierCLM ℂ (SchwartzMap (WithLp 2 (ℝ × V)) ℂ)) _ _
  rw [heatTestOperator, hsub, sub_apply, heatTimeSchwartz_fourier,
    heatLaplacianSchwartz_fourier]
  unfold heatTestSymbol
  ring

omit [FiniteDimensional ℝ V] [MeasurableSpace V] [BorelSpace V] in
theorem heatHessSym_mul_heatTestSymbol (v w : V) (q : WithLp 2 (ℝ × V)) :
    heatHessSym v w q * heatTestSymbol q =
      -((4 * π ^ 2 * inner ℝ v q.snd * inner ℝ w q.snd : ℝ) : ℂ) := by
  by_cases hx : q.snd = 0
  · simp [heatHessSym, hx]
  have hd : heatTestSymbol q ≠ 0 := by
    have hp : 0 < 4 * π ^ 2 * ‖q.snd‖ ^ 2 := by
      have hn := norm_pos_iff.mpr hx
      positivity
    intro h
    have hh := congrArg Complex.re h
    simp only [heatTestSymbol, Complex.add_re, Complex.ofReal_re, Complex.mul_re,
      I_re, mul_zero, Complex.ofReal_im, I_im, zero_mul, sub_zero, add_zero,
      Complex.zero_re] at hh
    exact hp.ne' hh
  rw [← dampedHessianSymbol_zero, dampedHessianSymbol]
  simp only [zero_add]
  exact div_mul_cancel₀ _ hd

end BryantVerification.ParabolicLp
