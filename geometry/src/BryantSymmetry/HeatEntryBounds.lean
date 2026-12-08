import BryantSymmetry.HeatUniformConstants

noncomputable section
open MeasureTheory
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ

def HeatEllipticUpper (b : OrthonormalBasis (Fin 3) ℝ E3) (A : M3) (upper : ℝ) : Prop :=
  ∀ x, inner ℝ x (heatPrincipalLinear b A x) ≤ upper * ‖x‖^2

theorem heatPrincipalLinear_entry (b : OrthonormalBasis (Fin 3) ℝ E3) (A : M3) (i j : Fin 3) :
    inner ℝ (b i) (heatPrincipalLinear b A (b j)) = A i j := by
  rw [show heatPrincipalLinear b A (b j) = ∑ k, A k j • b k from Matrix.toLin_self b.toBasis b.toBasis A j]
  simp [inner_sum, inner_smul_right,
    orthonormal_iff_ite.mp b.orthonormal]

theorem heatPrincipalLinear_symmetric (b : OrthonormalBasis (Fin 3) ℝ E3) (A : M3)
    (hA : A.IsHermitian) (x y : E3) :
    inner ℝ x (heatPrincipalLinear b A y) = inner ℝ (heatPrincipalLinear b A x) y := by
  have hadj : (heatPrincipalLinear b A).adjoint = heatPrincipalLinear b A := by
    dsimp [heatPrincipalLinear]
    rw [← Matrix.toLin_conjTranspose b b, hA.eq]
  simpa only [hadj] using (heatPrincipalLinear b A).adjoint_inner_right x y

theorem heatPrincipalLinear_polarization (b : OrthonormalBasis (Fin 3) ℝ E3) (A : M3)
    (hA : A.IsHermitian) (i j : Fin 3) :
    inner ℝ (b i+b j) (heatPrincipalLinear b A (b i+b j)) -
      inner ℝ (b i-b j) (heatPrincipalLinear b A (b i-b j)) = 4*A i j := by
  simp only [map_add, map_sub, inner_add_left, inner_add_right, inner_sub_left, inner_sub_right,
    heatPrincipalLinear_entry]
  have he : A j i = A i j := by
    simpa only [Matrix.conjTranspose_apply, star_trivial] using congrArg (fun T : M3 => T i j) hA.eq
  rw [he]
  ring

theorem heatMatrix_entry_bound (b : OrthonormalBasis (Fin 3) ℝ E3) (A : M3) (hA : A.IsHermitian)
    {ell upper : ℝ} (hell0 : 0 ≤ ell) (hupper0 : 0 ≤ upper)
    (hell : HeatEllipticLower b A ell) (hupper : HeatEllipticUpper b A upper) (i j : Fin 3) :
    |A i j| ≤ upper := by
  have hplus := norm_add_le (b i) (b j)
  have hminus := norm_sub_le (b i) (b j)
  rw [b.orthonormal.norm_eq_one, b.orthonormal.norm_eq_one] at hplus hminus
  have hp0 : 0 ≤ inner ℝ (b i+b j) (heatPrincipalLinear b A (b i+b j)) :=
    (mul_nonneg hell0 (sq_nonneg _)).trans (hell _)
  have hm0 : 0 ≤ inner ℝ (b i-b j) (heatPrincipalLinear b A (b i-b j)) :=
    (mul_nonneg hell0 (sq_nonneg _)).trans (hell _)
  have hp := hupper (b i+b j)
  have hm := hupper (b i-b j)
  have hpn : ‖b i+b j‖^2 ≤ 4 := by nlinarith [norm_nonneg (b i+b j)]
  have hmn : ‖b i-b j‖^2 ≤ 4 := by nlinarith [norm_nonneg (b i-b j)]
  have hp4 := mul_le_mul_of_nonneg_left hpn hupper0
  have hm4 := mul_le_mul_of_nonneg_left hmn hupper0
  have hid := heatPrincipalLinear_polarization b A hA i j
  rw [abs_le]
  constructor <;> linarith

end BryantVerification.ParabolicLp
