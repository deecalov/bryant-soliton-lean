import BryantSymmetry.WeakLimitRegularity
import DifferentialGeometry.Analysis.Sobolev.Euclidean.WeakDerivative.ClassicalDivergence
import Mathlib.MeasureTheory.Integral.DominatedConvergence

/-! Uniform limits preserve the weak divergence identity on a relatively compact domain.
All bounds and integrability needed for passing the integrals are derived from compactness
and continuity. -/
noncomputable section
set_option autoImplicit false
open MeasureTheory Set Filter
open scoped Topology ContDiff

namespace BryantVerification.EllipticSystem

variable {d : ℕ}
local notation "E" => EuclideanSpace ℝ (Fin d)

/-- A uniformly convergent sequence of continuous functions on a compact set is eventually
bounded there by one constant. -/
theorem uniform_limit_eventually_bounded {K : Set E} (hK : IsCompact K)
    (v : ℕ → E → ℝ) (w : E → ℝ) (hv : ∀ n, ContinuousOn (v n) K)
    (hlim : TendstoUniformlyOn v w atTop K) :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ᶠ n in atTop, ∀ x ∈ K, ‖v n x‖ ≤ C := by
  have hw : ContinuousOn w K :=
    hlim.continuousOn (Eventually.frequently (Eventually.of_forall hv))
  obtain ⟨B, hB⟩ := hK.exists_bound_of_continuousOn hw
  refine ⟨max B 0 + 1, by positivity, ?_⟩
  filter_upwards [(Metric.tendstoUniformlyOn_iff.mp hlim) 1 zero_lt_one] with n hn x hx
  have hdist := (hn x hx).le
  rw [dist_comm, dist_eq_norm] at hdist
  calc ‖v n x‖ ≤ ‖v n x - w x‖ + ‖w x‖ := norm_le_norm_sub_add _ _
    _ ≤ 1 + B := add_le_add hdist (hB x hx)
    _ ≤ max B 0 + 1 := by linarith [le_max_left B 0]

/-- Passage to the limit in a scalar pairing on a subset of a compact set. -/
theorem tendsto_setIntegral_mul_of_uniform {K Ω : Set E} (hK : IsCompact K)
    (hΩ : MeasurableSet Ω) (hΩK : Ω ⊆ K)
    (v : ℕ → E → ℝ) (w q : E → ℝ) (hv : ∀ n, ContinuousOn (v n) K)
    (hq : ContinuousOn q K) (hlim : TendstoUniformlyOn v w atTop K) :
    Tendsto (fun n => ∫ x in Ω, v n x * q x) atTop (𝓝 (∫ x in Ω, w x * q x)) := by
  have : IsFiniteMeasure (volume.restrict Ω) :=
    isFiniteMeasure_restrict.mpr ((measure_mono hΩK).trans_lt hK.measure_lt_top).ne
  obtain ⟨C, hC, hbound⟩ := uniform_limit_eventually_bounded hK v w hv hlim
  obtain ⟨B, hB⟩ := hK.exists_bound_of_continuousOn hq
  refine tendsto_integral_filter_of_norm_le_const
    (Eventually.of_forall fun n => ((hv n).mul hq |>.mono hΩK).aestronglyMeasurable hΩ)
    ⟨C * max B 0, ?_⟩ ?_
  · filter_upwards [hbound] with n hn
    filter_upwards [ae_restrict_mem hΩ] with x hx
    rw [norm_mul]
    exact mul_le_mul (hn x (hΩK hx)) ((hB x (hΩK hx)).trans (le_max_left _ _))
      (norm_nonneg _) hC
  · filter_upwards [ae_restrict_mem hΩ] with x hx
    exact (hlim.tendsto_at (hΩK hx)).mul_const (q x)

/-- A weak divergence identity is closed under uniform convergence of the right hand side
and all components of the vector field on a compact neighborhood. -/
theorem hasWeakDiv_of_uniform_limits {K Ω : Set E} (hK : IsCompact K)
    (hΩ : MeasurableSet Ω) (hΩK : Ω ⊆ K)
    (F : ℕ → E → E) (f : ℕ → E → ℝ) (G : E → E) (g : E → ℝ)
    (hF : ∀ n i, ContinuousOn (fun x => F n x i) K)
    (hf : ∀ n, ContinuousOn (f n) K)
    (hFlim : ∀ i, TendstoUniformlyOn (fun n x => F n x i) (fun x => G x i) atTop K)
    (hflim : TendstoUniformlyOn f g atTop K)
    (hdiv : ∀ n, DeGiorgi.HasWeakDiv (f n) (F n) Ω) : DeGiorgi.HasWeakDiv g G Ω := by
  intro φ hφ hφc hφs
  have hq : ∀ i, ContinuousOn (fun x => fderiv ℝ φ x (EuclideanSpace.single i 1)) K :=
    fun i => ((hφ.continuous_fderiv (by simp)).clm_apply continuous_const).continuousOn
  have hG : ∀ i, ContinuousOn (fun x => G x i) K := fun i =>
    (hFlim i).continuousOn (Eventually.frequently (Eventually.of_forall fun n => hF n i))
  have hleft : Tendsto (fun n => ∫ x in Ω, ∑ i, F n x i *
      fderiv ℝ φ x (EuclideanSpace.single i 1)) atTop
      (𝓝 (∫ x in Ω, ∑ i, G x i * fderiv ℝ φ x (EuclideanSpace.single i 1))) := by
    have hi := tendsto_finsetSum Finset.univ fun i _ =>
      tendsto_setIntegral_mul_of_uniform hK hΩ hΩK (fun n x => F n x i)
        (fun x => G x i) _ (fun n => hF n i) (hq i) (hFlim i)
    have eF : (fun n => ∫ x in Ω, ∑ i, F n x i *
        fderiv ℝ φ x (EuclideanSpace.single i 1)) =
        (fun n => ∑ i, ∫ x in Ω, F n x i * fderiv ℝ φ x (EuclideanSpace.single i 1)) :=
      funext fun n => integral_finsetSum _ (fun i _ =>
        (((hF n i).mul (hq i)).integrableOn_compact hK).mono_set hΩK)
    have eG : (∫ x in Ω, ∑ i, G x i * fderiv ℝ φ x (EuclideanSpace.single i 1)) =
        ∑ i, ∫ x in Ω, G x i * fderiv ℝ φ x (EuclideanSpace.single i 1) :=
      integral_finsetSum _ (fun i _ =>
        (((hG i).mul (hq i)).integrableOn_compact hK).mono_set hΩK)
    rw [eF, eG]
    exact hi
  have hright := (tendsto_setIntegral_mul_of_uniform hK hΩ hΩK f g φ hf
    hφ.continuous.continuousOn hflim).neg
  exact tendsto_nhds_unique hleft (hright.congr (fun n =>
    (hdiv n φ hφ hφc hφs).symm))

/-- Uniform limits commute with multiplication by a fixed bounded coefficient. -/
theorem uniform_limit_mul_coefficient {K : Set E} (hK : IsCompact K)
    {v : ℕ → E → ℝ} {w q : E → ℝ} (hlim : TendstoUniformlyOn v w atTop K)
    (hq : ContinuousOn q K) :
    TendstoUniformlyOn (fun n x => q x * v n x) (fun x => q x * w x) atTop K := by
  obtain ⟨B, hB⟩ := hK.exists_bound_of_continuousOn hq
  rw [Metric.tendstoUniformlyOn_iff]
  intro ε hε
  have hpos : 0 < max B 0 + 1 := by positivity
  filter_upwards [(Metric.tendstoUniformlyOn_iff.mp hlim) (ε / (max B 0 + 1))
    (div_pos hε hpos)] with n hn x hx
  rw [Real.dist_eq, ← mul_sub, abs_mul]
  have hqB : |q x| ≤ max B 0 := (hB x hx).trans (le_max_left _ _)
  have hdist : |w x - v n x| < ε / (max B 0 + 1) := hn x hx
  calc |q x| * |w x - v n x| ≤ max B 0 * |w x - v n x| :=
      mul_le_mul_of_nonneg_right hqB (abs_nonneg _)
    _ ≤ max B 0 * (ε / (max B 0 + 1)) :=
      mul_le_mul_of_nonneg_left hdist.le (le_max_right _ _)
    _ < ε := by nlinarith [div_mul_cancel₀ ε hpos.ne', div_pos hε hpos]

/-- Finite sums preserve uniform convergence. -/
theorem uniform_limit_sum {ι : Type*} (s : Finset ι) {K : Set E}
    (v : ℕ → ι → E → ℝ) (w : ι → E → ℝ)
    (hv : ∀ i ∈ s, TendstoUniformlyOn (fun n x => v n i x) (w i) atTop K) :
    TendstoUniformlyOn (fun n x => ∑ i ∈ s, v n i x) (fun x => ∑ i ∈ s, w i x) atTop K := by
  classical
  induction s using Finset.induction_on with
  | empty => simpa using (tendsto_const_nhds.tendstoUniformlyOn_const K :
      TendstoUniformlyOn (fun (_ : ℕ) (_ : E) => (0 : ℝ)) (fun _ => 0) atTop K)
  | @insert i s his ih =>
    simp only [Finset.sum_insert his]
    exact (hv i (Finset.mem_insert_self _ _)).add
      (ih (fun j hj => hv j (Finset.mem_insert_of_mem hj)))

end BryantVerification.EllipticSystem
