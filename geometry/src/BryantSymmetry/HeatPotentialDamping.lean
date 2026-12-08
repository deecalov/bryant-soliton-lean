import BryantSymmetry.CompactHeatEnvelope
import Mathlib.MeasureTheory.Integral.DominatedConvergence

noncomputable section
open Complex MeasureTheory Real Filter Set
open scoped Topology
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
  [FiniteDimensional ℝ V] [MeasurableSpace V] [BorelSpace V] [Nontrivial V]

def schwartzHeatSlice (f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ)
    (z : WithLp 2 (ℝ × V)) (s : ℝ) : ℂ :=
  ∫ y : V, (heatKernel (z.fst-s) (z.snd-y) : ℂ)*f (WithLp.toLp 2 (s,y))

theorem schwartzHeatSlice_control (f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ)
    (b : ℝ → ℝ) (hb : ∀ s y, ‖f (WithLp.toLp 2 (s,y))‖≤b s)
    (z : WithLp 2 (ℝ × V)) {s : ℝ} (hs : s<z.fst) :
    Integrable (fun y : V =>
      (heatKernel (z.fst-s) (z.snd-y) : ℂ)*f (WithLp.toLp 2 (s,y))) ∧
      ‖schwartzHeatSlice f z s‖≤b s := by
  have ht : 0<z.fst-s := sub_pos.mpr hs
  have hk : Integrable (fun y : V => heatKernel (z.fst-s) (z.snd-y)) :=
    (heatKernel_int ht).comp_sub_left z.snd
  have hsource : Continuous (fun y : V => f (WithLp.toLp 2 (s,y))) := by fun_prop
  have hm := hk.ofReal.aestronglyMeasurable.mul hsource.aestronglyMeasurable
  have hbound (y : V) :
      ‖(heatKernel (z.fst-s) (z.snd-y) : ℂ)*f (WithLp.toLp 2 (s,y))‖≤
        heatKernel (z.fst-s) (z.snd-y)*b s := by
    rw [norm_mul,Complex.norm_real,Real.norm_eq_abs,abs_of_nonneg (heatKernel_nonneg ht _)]
    exact mul_le_mul_of_nonneg_left (hb s y) (heatKernel_nonneg ht _)
  refine ⟨(hk.mul_const (b s)).mono' hm (Eventually.of_forall hbound),?_⟩
  calc
    ‖schwartzHeatSlice f z s‖≤∫ y : V, heatKernel (z.fst-s) (z.snd-y)*b s :=
      norm_integral_le_of_norm_le (hk.mul_const (b s)) (Eventually.of_forall hbound)
    _ = b s := by
      rw [integral_mul_const,integral_sub_left_eq_self,integral_heatKernel ht,one_mul]

omit [Nontrivial V] in
theorem schwartzHeatSlice_stronglyMeasurable
    (f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ) (z : WithLp 2 (ℝ × V)) :
    StronglyMeasurable (schwartzHeatSlice f z) := by
  have hsource : Measurable (fun p : ℝ × V => f (WithLp.toLp 2 p)) := by fun_prop
  have hkernel : Measurable (fun p : ℝ × V =>
      (heatKernel (z.fst-p.1) (z.snd-p.2) : ℂ)) := by
    unfold heatKernel heatScale baseHeat
    measurability
  exact (hkernel.mul hsource).stronglyMeasurable.integral_prod_right'

def dampedSchwartzHeatPast (delta : ℝ) (f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ)
    (z : WithLp 2 (ℝ × V)) : ℂ :=
  ∫ s : ℝ, if s<z.fst then Complex.exp (((-delta*(z.fst-s) : ℝ) : ℂ))*
    schwartzHeatSlice f z s else 0

theorem dampedSchwartzHeatPast_tendsto
    (f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ)
    (hc : HasCompactSupport (f : WithLp 2 (ℝ × V) → ℂ))
    (delta : ℕ → ℝ) (hpos : ∀ n, 0≤delta n) (hzero : Tendsto delta atTop (𝓝 0))
    (z : WithLp 2 (ℝ × V)) :
    Tendsto (fun n => dampedSchwartzHeatPast (delta n) f z) atTop
      (𝓝 (dampedSchwartzHeatPast 0 f z)) := by
  obtain ⟨b,hbi,hb0,hb⟩ := compact_schwartz_temporal_envelope f hc
  let G : ℝ → ℝ → ℂ := fun d s => if s<z.fst then
    Complex.exp (((-d*(z.fst-s) : ℝ) : ℂ))*schwartzHeatSlice f z s else 0
  have hm (n : ℕ) : AEStronglyMeasurable (G (delta n)) := by
    have hh : Measurable (G (delta n)) := by
      apply Measurable.ite measurableSet_Iio
      · exact (by fun_prop : Measurable (fun s : ℝ =>
          Complex.exp (((-delta n*(z.fst-s) : ℝ) : ℂ)))).mul
            (schwartzHeatSlice_stronglyMeasurable f z).measurable
      · exact measurable_const
    exact hh.aestronglyMeasurable
  have hbound (n : ℕ) : ∀ᵐ s : ℝ ∂volume, ‖G (delta n) s‖≤b s := by
    exact Eventually.of_forall fun s => by
      by_cases hs : s<z.fst
      · have hExp : ‖Complex.exp (((-delta n*(z.fst-s) : ℝ) : ℂ))‖≤1 := by
          rw [Complex.norm_exp,Complex.ofReal_re]
          apply Real.exp_le_one_iff.mpr
          nlinarith [hpos n]
        dsimp only [G]
        rw [if_pos hs,norm_mul]
        exact (mul_le_mul_of_nonneg_right hExp (norm_nonneg _)).trans
          (by simpa only [one_mul] using (schwartzHeatSlice_control f b hb z hs).2)
      · simpa only [G,if_neg hs,norm_zero] using hb0 s
  have hlim : ∀ᵐ s : ℝ ∂volume, Tendsto (fun n => G (delta n) s) atTop (𝓝 (G 0 s)) := by
    exact Eventually.of_forall fun s => by
      by_cases hs : s<z.fst
      · have hr : Tendsto (fun n => -delta n*(z.fst-s)) atTop (𝓝 0) := by
          simpa using hzero.neg.mul_const (z.fst-s)
        have hcomplex := Complex.ofRealCLM.continuous.continuousAt.tendsto.comp hr
        have hexp := Complex.continuous_exp.continuousAt.tendsto.comp hcomplex
        have hh := hexp.mul_const (schwartzHeatSlice f z s)
        simpa only [G,if_pos hs,neg_zero,zero_mul,ofReal_zero,Complex.exp_zero,
          Function.comp_def,Complex.ofRealCLM_apply] using hh
      · simp only [G,if_neg hs]
        exact tendsto_const_nhds
  exact tendsto_integral_of_dominated_convergence b hm hbi hbound hlim

end BryantVerification.ParabolicLp
