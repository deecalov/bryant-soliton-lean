import BryantSymmetry.RectangularSmoothCutoff
import BryantSymmetry.L2Dominated
import Mathlib.MeasureTheory.Function.LpSpace.Indicator

noncomputable section
open MeasureTheory Set Filter Real
open scoped Topology ContDiff ENNReal
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false

variable {E ι : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [Fintype ι]

def rectangularRegion (c : E ≃L[ℝ] (ι → ℝ)) (a b : ι → ℝ) : Set E :=
  c ⁻¹' coordinateBox a b

def rectangularClosure (c : E ≃L[ℝ] (ι → ℝ)) (a b : ι → ℝ) : Set E :=
  c ⁻¹' Icc a b

def rectangularCutoff (c : E ≃L[ℝ] (ι → ℝ)) (a b : ι → ℝ) (n : ℕ) (x : E) : ℝ :=
  smoothBoxCutoff a b n (c x)

theorem rectangularRegion_isOpen (c : E ≃L[ℝ] (ι → ℝ)) (a b : ι → ℝ) :
    IsOpen (rectangularRegion c a b) :=
  (isOpen_set_pi (finite_univ) fun _ _ => isOpen_Ioo).preimage c.continuous

omit [Fintype ι] in
theorem rectangularClosure_isCompact (c : E ≃L[ℝ] (ι → ℝ)) (a b : ι → ℝ) :
    IsCompact (rectangularClosure c a b) :=
  c.toHomeomorph.isCompact_preimage.mpr isCompact_Icc

omit [Fintype ι] in
theorem rectangularClosure_isClosed (c : E ≃L[ℝ] (ι → ℝ)) (a b : ι → ℝ) :
    IsClosed (rectangularClosure c a b) := isClosed_Icc.preimage c.continuous

omit [Fintype ι] in
theorem rectangularRegion_subset_closure (c : E ≃L[ℝ] (ι → ℝ)) (a b : ι → ℝ) :
    rectangularRegion c a b ⊆ rectangularClosure c a b := by
  intro x hx
  exact ⟨fun i => (hx i (mem_univ i)).1.le,fun i => (hx i (mem_univ i)).2.le⟩

omit [Fintype ι] in
theorem supported_rectangular_hasCompactSupport {F : Type*} [Zero F]
    (c : E ≃L[ℝ] (ι → ℝ)) (a b : ι → ℝ) (g : E → F)
    (hz : ∀ x, x ∉ rectangularRegion c a b → g x=0) : HasCompactSupport g := by
  apply (rectangularClosure_isCompact c a b).of_isClosed_subset (isClosed_tsupport g)
  apply closure_minimal _ (rectangularClosure_isClosed c a b)
  intro x hx
  have hm : x ∈ rectangularRegion c a b := by
    by_contra h
    exact hx (hz x h)
  exact rectangularRegion_subset_closure c a b hm

theorem rectangularCutoff_contDiff (c : E ≃L[ℝ] (ι → ℝ)) (a b : ι → ℝ) (n : ℕ) :
    ContDiff ℝ ∞ (rectangularCutoff c a b n) :=
  (smoothBoxCutoff_contDiff a b n).comp c.contDiff

theorem rectangularCutoff_bounds (c : E ≃L[ℝ] (ι → ℝ)) (a b : ι → ℝ) (n : ℕ) (x : E) :
    0≤rectangularCutoff c a b n x ∧ rectangularCutoff c a b n x≤1 :=
  smoothBoxCutoff_bounds a b n (c x)

theorem rectangularCutoff_zero (c : E ≃L[ℝ] (ι → ℝ)) (a b : ι → ℝ) (n : ℕ) {x : E}
    (hx : x ∉ rectangularRegion c a b) : rectangularCutoff c a b n x=0 :=
  smoothBoxCutoff_zero a b n hx

theorem rectangularCutoff_hasCompactSupport (c : E ≃L[ℝ] (ι → ℝ)) (a b : ι → ℝ) (n : ℕ) :
    HasCompactSupport (rectangularCutoff c a b n) :=
  supported_rectangular_hasCompactSupport c a b _ (fun _ hx => rectangularCutoff_zero c a b n hx)

theorem rectangularCutoff_tsupport (c : E ≃L[ℝ] (ι → ℝ)) (a b : ι → ℝ) (n : ℕ) :
    tsupport (rectangularCutoff c a b n) ⊆ rectangularClosure c a b := by
  apply closure_minimal _ (rectangularClosure_isClosed c a b)
  intro x hx
  apply rectangularRegion_subset_closure c a b
  by_contra h
  exact hx (rectangularCutoff_zero c a b n h)

theorem rectangularCutoff_tendsto (c : E ≃L[ℝ] (ι → ℝ)) (a b : ι → ℝ) (x : E) :
    Tendsto (fun n => rectangularCutoff c a b n x) atTop
      (𝓝 ((rectangularRegion c a b).indicator (fun _ => (1 : ℝ)) x)) :=
  smoothBoxCutoff_tendsto a b (c x)

def rectangularSource (c : E ≃L[ℝ] (ι → ℝ)) (a b : ι → ℝ) (f : E → ℝ) : E → ℂ :=
  (rectangularRegion c a b).indicator (fun x => (f x : ℂ))

def smoothRectangularSource (c : E ≃L[ℝ] (ι → ℝ)) (a b : ι → ℝ)
    (f : E → ℝ) (n : ℕ) (x : E) : ℂ :=
  (f x*rectangularCutoff c a b n x : ℝ)

variable [MeasurableSpace E] [BorelSpace E] {mu : Measure E} [IsFiniteMeasureOnCompacts mu]

omit [Fintype ι] [MeasurableSpace E] [BorelSpace E] in
theorem rectangularSource_hasCompactSupport (c : E ≃L[ℝ] (ι → ℝ))
    (a b : ι → ℝ) (f : E → ℝ) : HasCompactSupport (rectangularSource c a b f) :=
  supported_rectangular_hasCompactSupport c a b _ (fun _ hx => indicator_of_notMem hx _)

omit [MeasurableSpace E] [BorelSpace E] in
theorem smoothRectangularSource_hasCompactSupport (c : E ≃L[ℝ] (ι → ℝ))
    (a b : ι → ℝ) (f : E → ℝ) (n : ℕ) :
    HasCompactSupport (smoothRectangularSource c a b f n) := by
  apply supported_rectangular_hasCompactSupport c a b
  intro x hx
  simp only [smoothRectangularSource,rectangularCutoff_zero c a b n hx,mul_zero,Complex.ofReal_zero]

theorem rectangularSource_memLp (c : E ≃L[ℝ] (ι → ℝ))
    (a b : ι → ℝ) (f : E → ℝ) (hf : Continuous f) {B : ℝ} (hB : 0≤B)
    (hb : ∀ x, ‖f x‖≤B) : MemLp (rectangularSource c a b f) 2 mu := by
  have hm : MeasurableSet (rectangularRegion c a b) := (rectangularRegion_isOpen c a b).measurableSet
  apply (rectangularSource_hasCompactSupport c a b f).memLp_of_bound
    ((Complex.continuous_ofReal.comp hf).aestronglyMeasurable.indicator hm) B
  apply Eventually.of_forall
  intro x
  by_cases hx : x ∈ rectangularRegion c a b
  · simpa only [rectangularSource,indicator_of_mem hx,Complex.norm_real] using hb x
  · simp only [rectangularSource,indicator_of_notMem hx,norm_zero]
    exact hB

theorem smoothRectangularSource_memLp (c : E ≃L[ℝ] (ι → ℝ))
    (a b : ι → ℝ) (f : E → ℝ) (hf : Continuous f) (n : ℕ) :
    MemLp (smoothRectangularSource c a b f n) 2 mu :=
  (Complex.continuous_ofReal.comp
    (hf.mul (rectangularCutoff_contDiff c a b n).continuous)).memLp_of_hasCompactSupport
    (smoothRectangularSource_hasCompactSupport c a b f n)

omit [MeasurableSpace E] [BorelSpace E] in
theorem smoothRectangularSource_tendsto (c : E ≃L[ℝ] (ι → ℝ))
    (a b : ι → ℝ) (f : E → ℝ) (x : E) :
    Tendsto (fun n => smoothRectangularSource c a b f n x) atTop
      (𝓝 (rectangularSource c a b f x)) := by
  classical
  have hh := Complex.continuous_ofReal.continuousAt.tendsto.comp
    ((rectangularCutoff_tendsto c a b x).const_mul (f x))
  change Tendsto (fun n => smoothRectangularSource c a b f n x) atTop
    (𝓝 ((f x*(rectangularRegion c a b).indicator (fun _ => (1 : ℝ)) x : ℝ) : ℂ)) at hh
  have he : ((f x*(rectangularRegion c a b).indicator (fun _ => (1 : ℝ)) x : ℝ) : ℂ)=
      rectangularSource c a b f x := by
    by_cases hx : x ∈ rectangularRegion c a b
    · simp only [rectangularSource,indicator_of_mem hx,mul_one]
    · simp only [rectangularSource,indicator_of_notMem hx,mul_zero,Complex.ofReal_zero]
  rw [he] at hh
  exact hh

/-- Actual smooth compact approximants converge strongly in L2 to a
rectangular restriction of a bounded continuous real function. -/
theorem smoothRectangularSource_tendsto_L2 (c : E ≃L[ℝ] (ι → ℝ))
    (a b : ι → ℝ) (f : E → ℝ) (hf : Continuous f) {B : ℝ} (hB : 0≤B)
    (hb : ∀ x, ‖f x‖≤B) :
    Tendsto (fun n => (smoothRectangularSource_memLp (mu := mu) c a b f hf n).toLp
      (smoothRectangularSource c a b f n)) atTop
      (𝓝 ((rectangularSource_memLp (mu := mu) c a b f hf hB hb).toLp
        (rectangularSource c a b f))) := by
  classical
  let K := rectangularClosure c a b
  let g : E → ℝ := K.indicator (fun _ => B)
  have hK : MeasurableSet K := (rectangularClosure_isClosed c a b).measurableSet
  have hKi : mu K<⊤ := (rectangularClosure_isCompact c a b).measure_lt_top
  have hg : MemLp g 2 mu := memLp_indicator_const 2 hK B (Or.inr hKi.ne)
  have hgsq : Integrable (fun x => (g x)^2) mu := by
    have hh := hg.integrable_norm_rpow (by norm_num : (2 : ℝ≥0∞) ≠ 0)
      (by norm_num : (2 : ℝ≥0∞) ≠ ⊤)
    simpa only [ENNReal.toReal_ofNat,Real.rpow_two,Real.norm_eq_abs,sq_abs] using hh
  have hg0 (x : E) : 0≤g x := by
    by_cases hx : x ∈ K <;> simp [g,hx,hB]
  have hbound (n : ℕ) (x : E) : ‖smoothRectangularSource c a b f n x‖≤g x := by
    by_cases hx : x ∈ rectangularRegion c a b
    · have hxK : x ∈ K := rectangularRegion_subset_closure c a b hx
      rw [show g x=B from indicator_of_mem hxK _]
      rw [smoothRectangularSource,Complex.norm_real]
      simp only [norm_mul,Real.norm_eq_abs,abs_of_nonneg (rectangularCutoff_bounds c a b n x).1]
      exact (mul_le_mul_of_nonneg_left (rectangularCutoff_bounds c a b n x).2 (norm_nonneg _)).trans
        (by simpa only [mul_one] using hb x)
    · have hz : smoothRectangularSource c a b f n x=0 := by
        simp only [smoothRectangularSource,rectangularCutoff_zero c a b n hx,mul_zero,Complex.ofReal_zero]
      rw [hz,norm_zero]
      exact hg0 x
  have hbound0 (x : E) : ‖rectangularSource c a b f x‖≤g x := by
    by_cases hx : x ∈ rectangularRegion c a b
    · have hxK : x ∈ K := rectangularRegion_subset_closure c a b hx
      simpa only [rectangularSource,indicator_of_mem hx,g,indicator_of_mem hxK,Complex.norm_real] using hb x
    · rw [rectangularSource,indicator_of_notMem hx,norm_zero]
      exact hg0 x
  exact toLp_two_dominated _ _
    (smoothRectangularSource_memLp c a b f hf)
    (rectangularSource_memLp c a b f hf hB hb) g
    (Eventually.of_forall hg0) hgsq (fun n => Eventually.of_forall (hbound n))
    (Eventually.of_forall hbound0)
    (Eventually.of_forall (smoothRectangularSource_tendsto c a b f))

end BryantVerification.ParabolicLp
