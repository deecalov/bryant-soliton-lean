import BryantSymmetry.DiagonalSubsequence
import BryantSymmetry.AxisBilinearLimit
import DifferentialGeometry.Analysis.Calculus.Compactness.EventuallyBounded

noncomputable section
set_option autoImplicit false
open Set Filter
open scoped Topology ContDiff
namespace BryantVerification.CylinderTensor
open DifferentialGeometry.CheegerGromovCompactness
open BryantVerification.VectorTransport BryantVerification.CylinderGradient
variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
local notation "Form" => E →L[ℝ] E →L[ℝ] ℝ

variable {X F : Type*} [NormedAddCommGroup X] [NormedSpace ℝ X] [FiniteDimensional ℝ X]
  [NormedAddCommGroup F] [NormedSpace ℝ F] [FiniteDimensional ℝ F]

/-- One sequence works on all spacetime chart windows and for all derivative orders.
The estimates may start at an index depending on the compact set and the order. -/
theorem tensorChart_smooth_subsequence (U : ℕ → Set X) (ho : ∀ j, IsOpen (U j))
    (A : ℕ → ℕ → X → F)
    (hs : ∀ j n, ContDiffOn ℝ ∞ (A j n) (U j))
    (hb : ∀ j k, ∀ K : Set X, IsCompact K → K ⊆ U j →
      ∃ B : ℝ, ∀ᶠ n in atTop, ∀ x ∈ K, ‖iteratedFDeriv ℝ k (A j n) x‖ ≤ B) :
    ∃ (σ : ℕ → ℕ) (a : ℕ → X → F), StrictMono σ ∧
      ∀ j, ContDiffOn ℝ ∞ (a j) (U j) ∧
        MapCInfConvergenceOnCompacts (U j) (fun n => A j (σ n)) (a j) := by
  let P := fun j (μ : ℕ → ℕ) => ∃ w : X → F,
    ContDiffOn ℝ ∞ w (U j) ∧ MapCInfConvergenceOnCompacts (U j) (fun n => A j (μ n)) w
  have hsub : ∀ j μ σ, StrictMono σ → P j μ → P j (μ ∘ σ) := by
    rintro j μ σ hσ ⟨w, hw, hc⟩
    exact ⟨w, hw, hc.comp_subseq hσ⟩
  have hex : ∀ j, ∀ μ : ℕ → ℕ, StrictMono μ → ∃ σ : ℕ → ℕ, StrictMono σ ∧ P j (μ ∘ σ) := by
    intro j μ hμ
    obtain ⟨σ,w,hσ,hw,hc⟩ := exists_cInf_subseq_on_of_eventually_bdd (ho j)
      (fun n => A j (μ n)) (fun n => hs j (μ n)) (fun k K hK hKU => by
        obtain ⟨B,hB⟩ := hb j k K hK hKU
        exact ⟨B,hμ.tendsto_atTop hB⟩)
    exact ⟨σ,hσ,w,hw,hc⟩
  obtain ⟨σ,hσ,hall⟩ := exists_diagonal_subseq P hsub hex
  choose m w hw hc using hall
  refine ⟨σ,w,hσ,fun j => ⟨hw j,?_⟩⟩
  intro K hK hKU k ε hε
  obtain ⟨N,hN⟩ := hc j K hK hKU k ε hε
  refine ⟨N+m j,fun n hn => ?_⟩
  obtain ⟨d,rfl⟩ := Nat.exists_eq_add_of_le (show m j ≤ n by omega)
  simpa only [Nat.add_comm (m j) d] using hN d (by omega)

/-- Local smooth convergence can be evaluated at moving spacetime points. -/
theorem tensorChart_moving_value {U : Set (ℝ × E)} (ho : IsOpen U)
    {F : ℕ → ℝ × E → Form} {A : ℝ × E → Form}
    (hc : MapCInfConvergenceOnCompacts U F A) (ha : ContinuousOn A U)
    {x : ℝ × E} (hx : x ∈ U) {xn : ℕ → ℝ × E} (hn : Tendsto xn atTop (𝓝 x)) :
    Tendsto (fun n => F n (xn n)) atTop (𝓝 (A x)) := by
  obtain ⟨r,hr,hball⟩ := Metric.mem_nhds_iff.mp (ho.mem_nhds hx)
  let K := Metric.closedBall x (r/2)
  have hK : K ⊆ U := (Metric.closedBall_subset_ball (by linarith)).trans hball
  have hloc := tendstoUniformlyOn_of_cPConvergence (hc K (isCompact_closedBall _ _) hK 0)
  exact hloc.tendsto_comp ((ha.mono hK) x (Metric.mem_closedBall_self (by positivity))) <|
    tendsto_nhdsWithin_iff.mpr ⟨hn, hn.eventually_mem (Metric.closedBall_mem_nhds _ (by positivity))⟩

/-- Limit of the finite tensor shift in a spatial chart: both transported tangent
slots converge, while the time increment vanishes. Applies to any fixed translation. -/
theorem tensorChart_translation_limit {U : Set (ℝ × E)} (ho : IsOpen U)
    {F : ℕ → ℝ × E → Form} {A : ℝ × E → Form}
    (hc : MapCInfConvergenceOnCompacts U F A) (ha : ContinuousOn A U)
    {t : ℝ} {x y : E} (hx : (t,x) ∈ U) (hy : (t,y) ∈ U)
    {L : ℕ → ℝ} (hL : Tendsto L atTop atTop) (s : ℝ)
    {yn : ℕ → E} (hyn : Tendsto yn atTop (𝓝 y))
    {D : ℕ → E →L[ℝ] E} (hD : ∀ v, Tendsto (fun n => D n v) atTop (𝓝 v))
    (hshift : ∀ᶠ n in atTop, ∀ v w, F n (t,yn n) (D n v) (D n w) =
      F n (t+s/Real.sqrt (L n),x) v w) : A (t,y) = A (t,x) := by
  have hsmall : Tendsto (fun n => s/Real.sqrt (L n)) atTop (𝓝 0) := by
    simpa [div_eq_mul_inv] using
      ((tendsto_inv_atTop_zero.comp (Real.tendsto_sqrt_atTop.comp hL)).const_mul s)
  have ht : Tendsto (fun n => t+s/Real.sqrt (L n)) atTop (𝓝 t) := by
    simpa using tendsto_const_nhds.add hsmall
  have hleft := tensorChart_moving_value ho hc ha hy (tendsto_const_nhds.prodMk_nhds hyn)
  have hright := tensorChart_moving_value ho hc ha hx (ht.prodMk_nhds tendsto_const_nhds)
  ext v w
  have hl := linear_eval_tendsto (linear_eval_tendsto hleft (hD v)) (hD w)
  have hr := linear_eval_tendsto (linear_eval_tendsto hright (tendsto_const_nhds (x := v)))
    (tendsto_const_nhds (x := w))
  apply tendsto_nhds_unique (hl.congr' _) hr
  filter_upwards [hshift] with n hn using hn v w

end BryantVerification.CylinderTensor
