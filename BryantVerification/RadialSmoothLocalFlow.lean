import BryantVerification.RadialSmoothPicardEquation
import BryantVerification.RadialFlowUniqueness

/-! # A jointly smooth local flow constructed from a smooth vector field -/

namespace BryantVerification

open Set Filter Metric
open scoped Topology ContDiff

set_option backward.isDefEq.respectTransparency false

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [CompleteSpace E] [FiniteDimensional ℝ E]

theorem smoothPicard_paths_rescale {V : E → E} (hV : ContDiff ℝ ∞ V)
    {x : E} {τ σ s : ℝ} {f g : C(FlowPathDomain, E)}
    (hf : f = ContinuousMap.const FlowPathDomain x +
      τ • flowPathIntegral (pathComposition V hV.continuous f))
    (hg : g = ContinuousMap.const FlowPathDomain x +
      σ • flowPathIntegral (pathComposition V hV.continuous g))
    (hs : s ∈ Icc (-1 : ℝ) 1) (hτ : τ = s * σ) :
    f ⟨1, by norm_num⟩ = flowPathExtend g s := by
  have hst : ∀ t ∈ Ioo (-1 : ℝ) 1, s * t ∈ Ioo (-1 : ℝ) 1 := by
    intro t ht
    simp only [mem_Ioo] at ht ⊢
    rw [← abs_lt] at ht ⊢
    have hsn : |s| ≤ 1 := abs_le.mpr hs
    rw [abs_mul]
    exact (mul_le_mul_of_nonneg_right hsn (abs_nonneg t)).trans_lt (by simpa using ht)
  have hderiv : ∀ t ∈ Ioo (-1 : ℝ) 1,
      HasDerivAt (fun r => flowPathExtend g (s * r))
        (τ • V (flowPathExtend g (s * t))) t := by
    intro t ht
    have hd := (smoothPicard_path_hasDerivAt hV.continuous hg (hst t ht)).scomp t
      ((hasDerivAt_id t).const_mul s)
    simpa only [hτ, smul_smul, mul_one, Function.comp_def, Pi.mul_apply, id_eq] using hd
  have heq := ode_solution_unique_of_contDiff_on_compact_interval
    ((hV.of_le (by simp) : ContDiff ℝ 1 V).const_smul τ)
    (flowPathExtend_continuous f)
    ((flowPathExtend_continuous g).comp (continuous_const.mul continuous_id))
    (fun t ht => smoothPicard_path_hasDerivAt hV.continuous hf ht) hderiv
    (show (0 : ℝ) ∈ Ioo (-1) 1 by norm_num)
    (by change flowPathExtend f 0 = flowPathExtend g (s * 0)
        rw [mul_zero, smoothPicard_path_initial hV.continuous hf,
      smoothPicard_path_initial hV.continuous hg])
  have hone := heq (show (1 : ℝ) ∈ Icc (-1) 1 by norm_num)
  simpa only [flowPathExtend, projIcc_of_mem (by norm_num)
    (show (1 : ℝ) ∈ Icc (-1) 1 by norm_num), Function.comp_apply, Pi.mul_apply,
    id_eq, mul_one] using hone

theorem exists_smooth_local_flow {V : E → E} (hV : ContDiff ℝ ∞ V) (x₀ : E) :
    ∃ r > (0 : ℝ), ∃ ε > (0 : ℝ), ∃ Φ : E × ℝ → E,
      ContDiffOn ℝ ∞ Φ (ball x₀ r ×ˢ Ioo (-ε) ε) ∧
      ∀ x ∈ ball x₀ r, Φ (x, 0) = x ∧
        ∀ t ∈ Ioo (-ε) ε, HasDerivAt (fun s => Φ (x, s)) (V (Φ (x, t))) t := by
  obtain ⟨U, hU, hu, Ψ, hΨ, _, hEq⟩ := exists_smoothPicard_solution_neighborhood hV x₀
  obtain ⟨ρ, hρ, hball⟩ := Metric.mem_nhds_iff.mp (hU.mem_nhds hu)
  let r := ρ / 2
  let ε := ρ / 2
  have hr : 0 < r := half_pos hρ
  have hε : 0 < ε := half_pos hρ
  have hrect : ball x₀ r ×ˢ Icc (-ε) ε ⊆ U := by
    intro q hq
    apply hball
    rw [mem_ball, Prod.dist_eq, Real.dist_eq, sub_zero, max_lt_iff]
    refine ⟨hq.1.trans (by dsimp [r]; linarith), ?_⟩
    exact (abs_le.mpr hq.2).trans_lt (by dsimp [ε]; linarith)
  let Φ := fun q : E × ℝ => Ψ q ⟨1, by norm_num⟩
  have hsubset : ball x₀ r ×ˢ Ioo (-ε) ε ⊆ U :=
    fun q hq => hrect ⟨hq.1, ⟨hq.2.1.le, hq.2.2.le⟩⟩
  refine ⟨r, hr, ε, hε, Φ, ?_, ?_⟩
  · exact (ContinuousMap.evalCLM ℝ (⟨1, by norm_num⟩ : FlowPathDomain)).contDiff.comp_contDiffOn
      (hΨ.mono hsubset)
  · intro x hx
    have hpath : ∀ t ∈ Icc (-ε) ε,
        Ψ (x, t) = ContinuousMap.const FlowPathDomain x +
          t • flowPathIntegral (pathComposition V hV.continuous (Ψ (x, t))) :=
      fun t ht => hEq (x, t) (hrect ⟨hx, ht⟩)
    have hzero := hpath 0 ⟨by linarith, hε.le⟩
    simp only [zero_smul, add_zero] at hzero
    refine ⟨congrArg (fun f : C(FlowPathDomain, E) => f ⟨1, by norm_num⟩) hzero, ?_⟩
    have hrel : ∀ t ∈ Ioo (-ε) ε, Φ (x, t) = flowPathExtend (Ψ (x, ε)) (t / ε) := by
      intro t ht
      have hs : t / ε ∈ Icc (-1 : ℝ) 1 := by
        constructor
        · apply (le_div_iff₀ hε).mpr; linarith [ht.1]
        · apply (div_le_iff₀ hε).mpr; linarith [ht.2]
      exact smoothPicard_paths_rescale hV (hpath t ⟨ht.1.le, ht.2.le⟩)
        (hpath ε ⟨by linarith, le_rfl⟩) hs (div_mul_cancel₀ t hε.ne').symm
    intro t ht
    have hs : t / ε ∈ Ioo (-1 : ℝ) 1 := by
      constructor
      · apply (lt_div_iff₀ hε).mpr; linarith [ht.1]
      · apply (div_lt_iff₀ hε).mpr; linarith [ht.2]
    have hd := (smoothPicard_path_hasDerivAt hV.continuous
      (hpath ε ⟨by linarith, le_rfl⟩) hs).scomp t ((hasDerivAt_id t).div_const ε)
    have hdf : HasDerivAt (fun s => flowPathExtend (Ψ (x, ε)) (s / ε))
        (V (flowPathExtend (Ψ (x, ε)) (t / ε))) t := by
      simpa only [one_div, smul_smul, inv_mul_cancel₀ hε.ne', one_smul,
        Function.comp_def, Pi.div_apply, id_eq] using hd
    rw [hrel t ht]
    apply hdf.congr_of_eventuallyEq
    filter_upwards [isOpen_Ioo.mem_nhds ht] with s hs'
    exact hrel s hs'

end BryantVerification
