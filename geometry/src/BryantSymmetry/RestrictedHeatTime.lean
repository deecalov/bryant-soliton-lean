import BryantSymmetry.CylinderInteriorHessian

noncomputable section
open MeasureTheory Set
open scoped ENNReal
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ

theorem restricted_heat_time (b : OrthonormalBasis (Fin 3) ℝ E3)
    (a : ST3 → M3) (f : SchwartzMap ST3 ℂ) (q : ST3 → ℂ) (Ω : Set ST3)
    (hΩ : MeasurableSet Ω) {M : ℝ} (hM : 0 ≤ M)
    (hq : MemLp (Ω.indicator q) 6 volume)
    (hPDE : ∀ z ∈ Ω, heatVariableOperator b a f z = q z)
    (ha : ∀ i j, AEStronglyMeasurable (fun z => (a z i j : ℂ)) volume)
    (hb : ∀ z ∈ Ω, ∀ i j, |a z i j| ≤ M) :
    lpNorm (Ω.indicator (heatTimeSchwartz f)) 6 volume ≤
      lpNorm (Ω.indicator q) 6 volume + M * heatSecondSixNormOn b f Ω := by
  classical
  let g (i j : Fin 3) : ST3 → ℂ := fun z => (a z i j : ℂ) * Ω.indicator (spaceSecondSchwartz (b i) (b j) f) z
  have hp (i j : Fin 3) : MemLp (g i j) 6 volume ∧ lpNorm (g i j) 6 volume ≤
      M * lpNorm (Ω.indicator (spaceSecondSchwartz (b i) (b j) f)) 6 volume := by
    apply lpNorm_bounded_mul (((spaceSecondSchwartz (b i) (b j) f).memLp 6 volume).indicator hΩ) (ha i j) hM
    intro z hz
    have hzΩ : z ∈ Ω := by
      by_contra hn
      rw [indicator_of_notMem hn] at hz
      exact hz rfl
    simpa only [Complex.norm_real, Real.norm_eq_abs] using hb z hzΩ i j
  have hs {k : Fin 3 → ST3 → ℂ} (hk : ∀ i, MemLp (k i) 6 volume) : MemLp (∑ i, k i) 6 volume :=
    memLp_finsetSum Finset.univ (fun i hi => hk i)
  have hsum : lpNorm (∑ i, ∑ j, g i j) 6 volume ≤ M * heatSecondSixNormOn b f Ω := by
    calc
      _ ≤ ∑ i, lpNorm (∑ j, g i j) 6 volume :=
        lpNorm_sum_le (fun i hi => hs (fun j => (hp i j).1)) (by norm_num)
      _ ≤ ∑ i, ∑ j, M * lpNorm (Ω.indicator (spaceSecondSchwartz (b i) (b j) f)) 6 volume := by
        apply Finset.sum_le_sum
        intro i hi
        exact (lpNorm_sum_le (fun j hj => (hp i j).1) (by norm_num)).trans
          (Finset.sum_le_sum (fun j hj => (hp i j).2))
      _ = _ := by simp only [heatSecondSixNormOn, Finset.mul_sum]
  have hid : Ω.indicator (heatTimeSchwartz f) = Ω.indicator q + ∑ i, ∑ j, g i j := by
    funext z
    by_cases hz : z ∈ Ω
    · have hh := hPDE z hz
      simp only [heatVariableOperator] at hh
      simp only [Pi.add_apply, Finset.sum_apply, g, indicator_of_mem hz]
      exact (sub_eq_iff_eq_add.mp hh)
    · simp only [Pi.add_apply, Finset.sum_apply, g, indicator_of_notMem hz, mul_zero,
        Finset.sum_const_zero, add_zero]
  rw [hid]
  exact (lpNorm_add_le hq (g := ∑ i, ∑ j, g i j) (by norm_num)).trans (add_le_add le_rfl hsum)

end BryantVerification.ParabolicLp
