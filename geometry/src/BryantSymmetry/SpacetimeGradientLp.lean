import BryantSymmetry.SpacetimeGradient

noncomputable section
set_option autoImplicit false
open MeasureTheory Set LineDeriv
open scoped BigOperators ENNReal ContDiff LineDeriv
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 700000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST" => WithLp 2 (ℝ × E3)

theorem spacetime_gradient_memLp {F : Type*} [NormedAddCommGroup F] [NormedSpace ℝ F]
    [CompleteSpace F] (f : SchwartzMap ST F) (p : ℝ≥0∞) (Ω : Set ST) :
    MemLp (fun z => ‖fderiv ℝ f z‖) p (volume.restrict Ω) := by
  simpa only [SchwartzMap.fderivCLM_apply] using
    ((SchwartzMap.fderivCLM ℝ ST F f).memLp p volume).norm.restrict Ω

theorem spacetime_gradient_lp_bound {F : Type*} [NormedAddCommGroup F] [NormedSpace ℝ F]
    [CompleteSpace F] (b : OrthonormalBasis (Fin 3) ℝ E3) (f : SchwartzMap ST F)
    (Ω : Set ST) :
    lpNorm (fun z => ‖fderiv ℝ f z‖) 6 (volume.restrict Ω) ≤
      lpNorm (fun z => fderiv ℝ f z heatTimeDirection) 6 (volume.restrict Ω) +
        ∑ i, lpNorm (fun z => fderiv ℝ f z (heatSpaceDirection (b i))) 6 (volume.restrict Ω) := by
  let μ := volume.restrict Ω
  have hd := spacetime_gradient_memLp f (6 : ℝ≥0∞) Ω
  have hv (v : ST) : MemLp (fun z => fderiv ℝ f z v) 6 μ := by
    simpa only [SchwartzMap.lineDerivOp_apply_eq_fderiv] using
      ((∂_{v} f).memLp 6 volume).restrict Ω
  have hsum : MemLp (fun z => ∑ i : Fin 3, ‖fderiv ℝ f z (heatSpaceDirection (b i))‖) 6 μ :=
    memLp_finsetSum _ (fun i _ => (hv _).norm)
  have hh := lpNorm_mono_norm_real hd.aestronglyMeasurable ((hv heatTimeDirection).norm.add hsum)
    (fun z => by
      change ‖‖fderiv ℝ f z‖‖ ≤ ‖‖fderiv ℝ f z heatTimeDirection‖ + ∑ i, ‖fderiv ℝ f z (heatSpaceDirection (b i))‖‖
      rw [Real.norm_of_nonneg (add_nonneg (norm_nonneg _) (Finset.sum_nonneg fun _ _ => norm_nonneg _))]
      rw [norm_norm]
      exact spacetime_opNorm_bound b (fderiv ℝ f z))
  have hs := lpNorm_sum_le (s := Finset.univ)
    (f := fun i z => ‖fderiv ℝ f z (heatSpaceDirection (b i))‖)
    (fun i _ => (hv _).norm) (by norm_num : (1 : ℝ≥0∞) ≤ 6)
  simp only [lpNorm_norm_real (hv _)] at hs
  have hsumEq : (fun z => ∑ i : Fin 3, ‖fderiv ℝ f z (heatSpaceDirection (b i))‖) =
      ∑ i : Fin 3, (fun z => ‖fderiv ℝ f z (heatSpaceDirection (b i))‖) := by ext z; simp
  rw [hsumEq] at hh
  exact (hh.trans (lpNorm_add_le (hv heatTimeDirection).norm (g := ∑ i : Fin 3, (fun z => ‖fderiv ℝ f z (heatSpaceDirection (b i))‖)) (by norm_num))).trans
    (by rw [lpNorm_norm_real (hv _)]; exact add_le_add le_rfl hs)

end BryantVerification.ParabolicLp
