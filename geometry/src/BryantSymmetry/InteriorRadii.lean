import BryantSymmetry.GeometricIteration

noncomputable section
namespace BryantVerification.ParabolicLp

def interiorRadius (r R : ℝ) (n : ℕ) : ℝ := R - (R-r)*(1/2)^n

theorem interiorRadius_zero (r R : ℝ) : interiorRadius r R 0 = r := by
  simp [interiorRadius]

theorem interiorRadius_properties {r R : ℝ} (hr : 0 ≤ r) (hrR : r < R) (n : ℕ) :
    0 ≤ interiorRadius r R n ∧ interiorRadius r R n < interiorRadius r R (n+1) ∧
      interiorRadius r R (n+1) < R := by
  have hp : 0 < (1/2:ℝ)^n := by positivity
  have hp1 : (1/2:ℝ)^n ≤ 1 := pow_le_one₀ (by norm_num) (by norm_num)
  have hg : 0 < R-r := sub_pos.mpr hrR
  have hgp := mul_pos hg hp
  have hgle := mul_le_mul_of_nonneg_left hp1 hg.le
  dsimp [interiorRadius]
  rw [pow_succ]
  constructor
  · nlinarith
  · constructor <;> nlinarith

theorem interiorRadius_gap (r R : ℝ) (n : ℕ) :
    interiorRadius r R (n+1) - interiorRadius r R n = (R-r)/2*(1/2)^n := by
  simp only [interiorRadius, pow_succ]
  ring

theorem interiorRadius_inverse_gap {r R : ℝ} (hrR : r < R) (n : ℕ) :
    1 / (interiorRadius r R (n+1) - interiorRadius r R n)^2 =
      4/(R-r)^2 * (4:ℝ)^n := by
  have hp : (1/2:ℝ)^n ≠ 0 := by positivity
  have hg : R-r ≠ 0 := (sub_pos.mpr hrR).ne'
  have hpow : (4:ℝ)^n * ((1/2:ℝ)^n)^2 = 1 := by
    rw [← pow_mul, Nat.mul_comm n 2, pow_mul, ← mul_pow]
    norm_num
  rw [interiorRadius_gap]
  field_simp
  nlinarith [hpow]

end BryantVerification.ParabolicLp
