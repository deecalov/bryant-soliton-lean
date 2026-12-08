import BryantSymmetry.HeatCutoffLp

noncomputable section
open MeasureTheory LineDeriv Filter
open scoped ENNReal LineDeriv MatrixOrder Topology
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ

def heatSecondSixNormOn (b : OrthonormalBasis (Fin 3) ℝ E3) (f : SchwartzMap ST3 ℂ)
    (U : Set ST3) : ℝ :=
  ∑ i, ∑ j, lpNorm (U.indicator (spaceSecondSchwartz (b i) (b j) f)) 6 volume

theorem schwartz_lineDeriv_eq_of_eventuallyEq (m : ST3) (f g : SchwartzMap ST3 ℂ)
    {z : ST3} (h : (f : ST3 → ℂ) =ᶠ[𝓝 z] g) : (∂_{m} f) z = (∂_{m} g) z := by
  simp only [SchwartzMap.lineDerivOp_apply_eq_fderiv]
  rw [h.fderiv_eq]

theorem schwartz_second_eq_of_eventuallyEq (v w : E3) (f g : SchwartzMap ST3 ℂ)
    {z : ST3} (h : (f : ST3 → ℂ) =ᶠ[𝓝 z] g) :
    spaceSecondSchwartz v w f z = spaceSecondSchwartz v w g z := by
  apply schwartz_lineDeriv_eq_of_eventuallyEq
  filter_upwards [h.fderiv (𝕜 := ℝ)] with x hx
  simp only [SchwartzMap.lineDerivOp_apply_eq_fderiv, hx]

theorem heatSecondSixNormOn_cutoff (b : OrthonormalBasis (Fin 3) ℝ E3)
    (η f : SchwartzMap ST3 ℂ) (U : Set ST3) (hU : IsOpen U)
    (hη : ∀ z ∈ U, η z = 1) :
    heatSecondSixNormOn b f U ≤ heatSecondSixNorm b (heatProduct η f) := by
  classical
  apply Finset.sum_le_sum
  intro i hi
  apply Finset.sum_le_sum
  intro j hj
  have he : U.indicator (spaceSecondSchwartz (b i) (b j) f) =
      U.indicator (spaceSecondSchwartz (b i) (b j) (heatProduct η f)) := by
    apply Set.indicator_congr
    intro z hz
    apply schwartz_second_eq_of_eventuallyEq
    filter_upwards [hU.mem_nhds hz] with x hx
    simp only [heatProduct_apply, hη x hx, one_mul]
  rw [he]
  have hf := (spaceSecondSchwartz (b i) (b j) (heatProduct η f)).memLp 6 volume
  have hh := ENNReal.toReal_mono hf.eLpNorm_ne_top (eLpNorm_indicator_le (s := U) _)
  simpa only [toReal_eLpNorm (hf.indicator hU.measurableSet).aestronglyMeasurable,
    toReal_eLpNorm hf.aestronglyMeasurable] using hh

/-- Local nondivergence principal estimate on an open inner region, using
only norms on the outer region. The first spatial derivative term is
retained explicitly; this is not yet the C0-to-W(2,1) interior theorem. -/
theorem heat_localization_Lsix (b : OrthonormalBasis (Fin 3) ℝ E3)
    (a : ST3 → M3) (A : M3) (hA : A.PosDef) (η f : SchwartzMap ST3 ℂ)
    (q : ST3 → ℂ) (U Ω : Set ST3) (hU : IsOpen U) (hΩ : MeasurableSet Ω)
    (hηΩ : tsupport η ⊆ Ω) (hηU : ∀ z ∈ U, η z = 1)
    (hq : MemLp (Ω.indicator q) 6 volume)
    (hPDE : ∀ z ∈ Ω, heatVariableOperator b a f z = q z)
    {ε M K0 Kt K1 K2 : ℝ} (hε : 0 ≤ ε) (hM : 0 ≤ M)
    (h0 : 0 ≤ K0) (ht : 0 ≤ Kt) (h1 : 0 ≤ K1) (h2 : 0 ≤ K2)
    (ha : ∀ i j, AEStronglyMeasurable (fun z => (a z i j : ℂ)) volume)
    (hosc : ∀ z ∈ tsupport η, ∀ i j, |a z i j - A i j| ≤ ε)
    (hsmall : heatMatrixConstant b A hA * ε ≤ 1 / 2)
    (hb : ∀ z ∈ tsupport η, ∀ i j, |a z i j| ≤ M)
    (hη0 : ∀ z, ‖η z‖ ≤ K0) (hηt : ∀ z, ‖heatTimeSchwartz η z‖ ≤ Kt)
    (hη1 : ∀ i z, ‖(∂_{heatSpaceDirection (b i)} η) z‖ ≤ K1)
    (hη2 : ∀ i j z, ‖spaceSecondSchwartz (b i) (b j) η z‖ ≤ K2) :
    heatSecondSixNormOn b f U ≤ 2 * heatMatrixConstant b A hA *
      (K0 * lpNorm (Ω.indicator q) 6 volume +
        (Kt + 9 * M * K2) * lpNorm (Ω.indicator f) 6 volume +
        6 * M * K1 * heatFirstSixNormOn b f Ω) := by
  classical
  have he : (fun z => η z * heatVariableOperator b a f z) =
      (fun z => η z * Ω.indicator q z) := by
    funext z
    by_cases hz : η z = 0
    · simp only [hz, zero_mul]
    · have hzΩ := hηΩ (subset_tsupport _ (Function.mem_support.2 hz))
      rw [hPDE z hzΩ, Set.indicator_of_mem hzΩ]
  have hsource := lpNorm_bounded_mul hq (η.memLp 6 volume).aestronglyMeasurable h0
    (fun z hz => hη0 z)
  have herr := heatCutoffError_Lsix b a η f Ω hΩ hηΩ hM ht h1 h2 ha hb hηt hη1 hη2
  have hbase := heat_cutoff_second_Lsix b a A hA η f hε ha hosc hsmall
  rw [he] at hbase
  have htri := lpNorm_add_le hsource.1 (g := heatCutoffError b a η f)
    (by norm_num : (1:ℝ≥0∞) ≤ 6)
  have hnorm := htri.trans (add_le_add hsource.2 herr.2)
  have hC : 0 ≤ 2 * heatMatrixConstant b A hA := by
    have h := heatMatrixConstant_pos b A hA; positivity
  exact (heatSecondSixNormOn_cutoff b η f U hU hηU).trans
    (hbase.trans ((mul_le_mul_of_nonneg_left hnorm hC).trans_eq (by ring)))

end BryantVerification.ParabolicLp
