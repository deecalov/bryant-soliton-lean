import Mathlib.Analysis.Calculus.MeanValue

noncomputable section
open Set
namespace BryantVerification.ParabolicLp

variable {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [NormedAddCommGroup F] [NormedSpace ℝ F]

/-- Freeze both variables only after controlling both derivatives. Spatial
regularity alone supplies no temporal modulus. -/
theorem coefficient_parabolic_oscillation (a : ℝ → E → F)
    (dx : ℝ → E → E →L[ℝ] F) (dt : ℝ → E → F)
    {Ω : Set E} {J : Set ℝ} (hΩ : Convex ℝ Ω) (hJ : Convex ℝ J)
    {Lx Lt rho : ℝ} (hLx : 0≤Lx) (hLt : 0≤Lt)
    (hxder : ∀ t ∈ J, ∀ x ∈ Ω, HasFDerivAt (a t) (dx t x) x)
    (htder : ∀ x ∈ Ω, ∀ t ∈ J, HasDerivAt (fun s => a s x) (dt t x) t)
    (hxb : ∀ t ∈ J, ∀ x ∈ Ω, ‖dx t x‖≤Lx)
    (htb : ∀ t ∈ J, ∀ x ∈ Ω, ‖dt t x‖≤Lt)
    {s t : ℝ} (hs : s ∈ J) (ht : t ∈ J)
    {x y : E} (hx : x ∈ Ω) (hy : y ∈ Ω)
    (hxy : ‖y-x‖≤rho) (hst : |t-s|≤rho^2) :
    ‖a t y-a s x‖≤Lx*rho+Lt*rho^2 := by
  have hspace := Convex.norm_image_sub_le_of_norm_hasFDerivWithin_le
    (fun z hz => (hxder t ht z hz).hasFDerivWithinAt) (hxb t ht) hΩ hx hy
  have htime := Convex.norm_image_sub_le_of_norm_hasDerivWithin_le
    (fun u hu => (htder x hx u hu).hasDerivWithinAt) (fun u hu => htb u hu x hx) hJ hs ht
  calc
    ‖a t y-a s x‖=‖(a t y-a t x)+(a t x-a s x)‖ := by congr 1; abel
    _ ≤ ‖a t y-a t x‖+‖a t x-a s x‖ := norm_add_le _ _
    _ ≤ Lx*‖y-x‖+Lt*‖t-s‖ := add_le_add hspace htime
    _ ≤ Lx*rho+Lt*rho^2 := by
      rw [Real.norm_eq_abs]
      exact add_le_add (mul_le_mul_of_nonneg_left hxy hLx)
        (mul_le_mul_of_nonneg_left hst hLt)

/-- An explicit radius shared by an entire family with the same constants. -/
def coefficientFreezingRadius (C Lx Lt : ℝ) : ℝ :=
  (4*(C+1)*(Lx+Lt+1))⁻¹

theorem coefficientFreezingRadius_control {C Lx Lt : ℝ}
    (hC : 0≤C) (hLx : 0≤Lx) (hLt : 0≤Lt) :
    0<coefficientFreezingRadius C Lx Lt ∧
    coefficientFreezingRadius C Lx Lt≤1 ∧
    C*(Lx*coefficientFreezingRadius C Lx Lt+
      Lt*(coefficientFreezingRadius C Lx Lt)^2)<1/2 := by
  let S := Lx+Lt
  let rho := coefficientFreezingRadius C Lx Lt
  have hS : 0≤S := add_nonneg hLx hLt
  have hd : 0<4*(C+1)*(S+1) := by positivity
  have hrho : 0<rho := inv_pos.mpr hd
  have hunit : 4*(C+1)*(S+1)*rho=1 := mul_inv_cancel₀ hd.ne'
  have hden : 1≤4*(C+1)*(S+1) := by nlinarith
  have hrho1 : rho≤1 := by
    change (4*(C+1)*(S+1))⁻¹≤1
    exact inv_le_one_of_one_le₀ hden
  have hsq : rho^2≤rho := by nlinarith
  have hprod : C*S<(C+1)*(S+1) := by nlinarith
  have hmul := mul_lt_mul_of_pos_right hprod hrho
  have hsmall : C*S*rho<1/2 := by nlinarith [hunit]
  refine ⟨hrho,hrho1,?_⟩
  change C*(Lx*rho+Lt*rho^2)<1/2
  calc
    C*(Lx*rho+Lt*rho^2)≤C*(S*rho) := by
      apply mul_le_mul_of_nonneg_left _ hC
      dsimp only [S]
      nlinarith [mul_le_mul_of_nonneg_left hsq hLt]
    _ < 1/2 := by simpa only [mul_assoc] using hsmall

end BryantVerification.ParabolicLp
