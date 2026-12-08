import BryantSymmetry.CylinderAbsorption

noncomputable section
open Filter
namespace BryantVerification.ParabolicLp

/-- A bounded sequence with contraction 1/8 absorbs errors growing as 4^n. -/
theorem geometric_iteration (h : ℕ → ℝ) (M u v : ℝ)
    (hu : 0 ≤ u) (hv : 0 ≤ v) (hM : ∀ n, h n ≤ M)
    (hstep : ∀ n, h n ≤ (1/8:ℝ) * h (n+1) + u + v * 4^n) :
    h 0 ≤ (8/7:ℝ) * u + 2*v := by
  let z : ℕ → ℝ := fun n => h n - (8/7:ℝ)*u - 2*v*4^n
  have hz : ∀ n, z n ≤ (1/8:ℝ)*z (n+1) := by
    intro n
    have hn := hstep n
    dsimp [z]
    rw [pow_succ]
    linarith
  have hi : ∀ n, z 0 ≤ (1/8:ℝ)^n * z n := by
    intro n
    induction n with
    | zero => simp
    | succ n ih =>
      calc
        z 0 ≤ (1/8:ℝ)^n * z n := ih
        _ ≤ (1/8:ℝ)^n * ((1/8:ℝ)*z (n+1)) :=
          mul_le_mul_of_nonneg_left (hz n) (by positivity)
        _ = (1/8:ℝ)^(n+1) * z (n+1) := by rw [pow_succ]; ring
  have hzM : ∀ n, z n ≤ M := by
    intro n
    have hn := hM n
    have hvn : 0 ≤ v * (4:ℝ)^n := by positivity
    dsimp [z]
    linarith
  have hbound : ∀ n, z 0 ≤ (1/8:ℝ)^n * M := fun n =>
    (hi n).trans (mul_le_mul_of_nonneg_left (hzM n) (by positivity))
  have hlim : Tendsto (fun n : ℕ => (1/8:ℝ)^n * M) atTop (nhds 0) := by
    simpa using (tendsto_pow_atTop_nhds_zero_of_lt_one (by norm_num : (0:ℝ) ≤ 1/8)
      (by norm_num : (1/8:ℝ) < 1)).mul_const M
  have hz0 : z 0 ≤ 0 := ge_of_tendsto hlim (Filter.Eventually.of_forall hbound)
  simpa [z, add_comm] using hz0

end BryantVerification.ParabolicLp
