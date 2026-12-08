import Mathlib.Analysis.SpecialFunctions.SmoothTransition
import Mathlib.Analysis.Calculus.ContDiff.Operations
import Mathlib.Topology.Algebra.Support
import Mathlib.Topology.Instances.Real.Lemmas

noncomputable section
open Set Filter Real
open scoped Topology ContDiff
namespace BryantVerification.ParabolicLp

def smoothIntervalCutoff (a b : ℝ) (n : ℕ) (x : ℝ) : ℝ :=
  smoothTransition (((n : ℝ)+1)*(x-a))*smoothTransition (((n : ℝ)+1)*(b-x))

theorem smoothIntervalCutoff_contDiff (a b : ℝ) (n : ℕ) :
    ContDiff ℝ ∞ (smoothIntervalCutoff a b n) := by
  unfold smoothIntervalCutoff
  fun_prop

theorem smoothIntervalCutoff_bounds (a b : ℝ) (n : ℕ) (x : ℝ) :
    0≤smoothIntervalCutoff a b n x ∧ smoothIntervalCutoff a b n x≤1 := by
  unfold smoothIntervalCutoff
  constructor
  · exact mul_nonneg (smoothTransition.nonneg _) (smoothTransition.nonneg _)
  · nlinarith [smoothTransition.nonneg (((n : ℝ)+1)*(x-a)),
      smoothTransition.nonneg (((n : ℝ)+1)*(b-x)),
      smoothTransition.le_one (((n : ℝ)+1)*(x-a)),
      smoothTransition.le_one (((n : ℝ)+1)*(b-x))]

theorem smoothIntervalCutoff_zero (a b : ℝ) (n : ℕ) {x : ℝ}
    (hx : x ∉ Ioo a b) : smoothIntervalCutoff a b n x=0 := by
  have hn : 0≤(n : ℝ)+1 := by positivity
  by_cases ha : a<x
  · have hb : b≤x := le_of_not_gt (fun hb => hx ⟨ha,hb⟩)
    simp only [smoothIntervalCutoff,
      smoothTransition.zero_of_nonpos (mul_nonpos_of_nonneg_of_nonpos hn (sub_nonpos.mpr hb)),mul_zero]
  · have ha' : x≤a := le_of_not_gt ha
    simp only [smoothIntervalCutoff,
      smoothTransition.zero_of_nonpos (mul_nonpos_of_nonneg_of_nonpos hn (sub_nonpos.mpr ha')),zero_mul]

theorem smoothIntervalCutoff_eventually_one (a b : ℝ) {x : ℝ} (hx : x ∈ Ioo a b) :
    ∀ᶠ n : ℕ in atTop, smoothIntervalCutoff a b n x=1 := by
  obtain ⟨N,hN⟩ := exists_nat_gt (max ((x-a)⁻¹) ((b-x)⁻¹))
  filter_upwards [eventually_ge_atTop N] with n hn
  have hn' : (N : ℝ)≤(n : ℝ)+1 := by exact_mod_cast Nat.le_succ_of_le hn
  have hl : (x-a)⁻¹≤(n : ℝ)+1 := (le_max_left _ _).trans (hN.le.trans hn')
  have hr : (b-x)⁻¹≤(n : ℝ)+1 := (le_max_right _ _).trans (hN.le.trans hn')
  have hl0 : 0<x-a := sub_pos.mpr hx.1
  have hr0 : 0<b-x := sub_pos.mpr hx.2
  have hl1 : 1≤((n : ℝ)+1)*(x-a) := by
    have h := mul_le_mul_of_nonneg_right hl hl0.le
    simpa only [inv_mul_cancel₀ hl0.ne'] using h
  have hr1 : 1≤((n : ℝ)+1)*(b-x) := by
    have h := mul_le_mul_of_nonneg_right hr hr0.le
    simpa only [inv_mul_cancel₀ hr0.ne'] using h
  simp only [smoothIntervalCutoff,smoothTransition.one_of_one_le hl1,
    smoothTransition.one_of_one_le hr1,one_mul]

variable {ι : Type*} [Fintype ι]

def coordinateBox (a b : ι → ℝ) : Set (ι → ℝ) :=
  Set.pi univ (fun i => Ioo (a i) (b i))

def smoothBoxCutoff (a b : ι → ℝ) (n : ℕ) (x : ι → ℝ) : ℝ :=
  ∏ i, smoothIntervalCutoff (a i) (b i) n (x i)

theorem smoothBoxCutoff_contDiff (a b : ι → ℝ) (n : ℕ) :
    ContDiff ℝ ∞ (smoothBoxCutoff a b n) := by
  unfold smoothBoxCutoff
  apply contDiff_prod
  intro i hi
  exact (smoothIntervalCutoff_contDiff (a i) (b i) n).comp
    (ContinuousLinearMap.proj i : (ι → ℝ) →L[ℝ] ℝ).contDiff

theorem smoothBoxCutoff_bounds (a b : ι → ℝ) (n : ℕ) (x : ι → ℝ) :
    0≤smoothBoxCutoff a b n x ∧ smoothBoxCutoff a b n x≤1 := by
  constructor
  · exact Finset.prod_nonneg (fun i _ => (smoothIntervalCutoff_bounds (a i) (b i) n (x i)).1)
  · exact Finset.prod_le_one (fun i _ => (smoothIntervalCutoff_bounds (a i) (b i) n (x i)).1)
      (fun i _ => (smoothIntervalCutoff_bounds (a i) (b i) n (x i)).2)

theorem smoothBoxCutoff_zero (a b : ι → ℝ) (n : ℕ) {x : ι → ℝ}
    (hx : x ∉ coordinateBox a b) : smoothBoxCutoff a b n x=0 := by
  classical
  have he : ∃ i, x i ∉ Ioo (a i) (b i) := by
    by_contra! h
    exact hx (fun i _ => h i)
  obtain ⟨i,hi⟩ := he
  exact Finset.prod_eq_zero (Finset.mem_univ i) (smoothIntervalCutoff_zero (a i) (b i) n hi)

theorem smoothBoxCutoff_tsupport (a b : ι → ℝ) (n : ℕ) :
    tsupport (smoothBoxCutoff a b n) ⊆ Icc a b := by
  apply closure_minimal _ isClosed_Icc
  intro x hx
  have hm : x ∈ coordinateBox a b := by
    by_contra h
    exact hx (smoothBoxCutoff_zero a b n h)
  exact ⟨fun i => (hm i (mem_univ i)).1.le,fun i => (hm i (mem_univ i)).2.le⟩

theorem smoothBoxCutoff_hasCompactSupport (a b : ι → ℝ) (n : ℕ) :
    HasCompactSupport (smoothBoxCutoff a b n) :=
  isCompact_Icc.of_isClosed_subset (isClosed_tsupport _) (smoothBoxCutoff_tsupport a b n)

theorem smoothBoxCutoff_eventually_one (a b : ι → ℝ) {x : ι → ℝ}
    (hx : x ∈ coordinateBox a b) :
    ∀ᶠ n : ℕ in atTop, smoothBoxCutoff a b n x=1 := by
  have h : ∀ᶠ n : ℕ in atTop, ∀ i,
      smoothIntervalCutoff (a i) (b i) n (x i)=1 :=
    eventually_all.mpr (fun i => smoothIntervalCutoff_eventually_one (a i) (b i) (hx i (mem_univ i)))
  filter_upwards [h] with n hn
  simp only [smoothBoxCutoff,hn,Finset.prod_const_one]

theorem smoothBoxCutoff_tendsto (a b : ι → ℝ) (x : ι → ℝ) :
    Tendsto (fun n => smoothBoxCutoff a b n x) atTop
      (𝓝 ((coordinateBox a b).indicator (fun _ => (1 : ℝ)) x)) := by
  classical
  by_cases hx : x ∈ coordinateBox a b
  · rw [indicator_of_mem hx]
    apply tendsto_const_nhds.congr'
    filter_upwards [smoothBoxCutoff_eventually_one a b hx] with n hn
    exact hn.symm
  · simp only [indicator_of_notMem hx,smoothBoxCutoff_zero a b _ hx]
    exact tendsto_const_nhds

end BryantVerification.ParabolicLp
