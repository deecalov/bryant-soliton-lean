import BryantVerification.CoordinateGeodesic
import BryantVerification.RadialPotentialGrowth

/-! # The soliton potential along actual coordinate geodesics

The second derivative identity below is obtained by differentiating the
potential and using the geodesic equation. It is not an additional radial
Hessian certificate.
-/

namespace BryantVerification

open Finset Set

variable {N : ℕ}

/-- Contraction of a coordinate two-tensor with two vectors. -/
def tensorEvaluation (T : Matrix (Fin N) (Fin N) ℝ) (v w : Fin N → ℝ) : ℝ :=
  ∑ i, ∑ j, T i j * v i * w j

/-- The actual directional derivative, written in the coordinate basis. -/
noncomputable def potentialSlope (F : (Fin N → ℝ) → ℝ)
    (x v : Fin N → ℝ) : ℝ := ∑ i, pderiv i F x * v i

theorem hasDerivAt_potential_along_curve
    {F : (Fin N → ℝ) → ℝ} {γ : ℝ → (Fin N → ℝ)}
    {t : ℝ} {v : Fin N → ℝ}
    (hF : DifferentiableAt ℝ F (γ t)) (hγ : HasDerivAt γ v t) :
    HasDerivAt (fun s => F (γ s)) (potentialSlope F (γ t) v) t := by
  have h := hF.hasFDerivAt.comp_hasDerivAt t hγ
  convert! h using 1
  rw [clm_apply_eq_sum]
  unfold potentialSlope
  apply Finset.sum_congr rfl
  intro i _
  rw [pderiv_eq_fderiv_single hF.hasFDerivAt]
  ring

/-- Differentiating `dF(velocity)` along a geodesic gives its connection
Hessian. All derivatives refer to the original scalar function F. -/
theorem hasDerivAt_potentialSlope_geodesic
    {g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    {F : (Fin N → ℝ) → ℝ} {γ velocity : ℝ → (Fin N → ℝ)} {t : ℝ}
    (hF : ∀ i, DifferentiableAt ℝ (pderiv i F) (γ t))
    (hγ : HasDerivAt γ (velocity t) t)
    (hv : HasDerivAt velocity (geodesicAcceleration g gi (γ t) (velocity t)) t) :
    HasDerivAt (fun s => potentialSlope F (γ s) (velocity s))
      (tensorEvaluation (hess g gi F (γ t)) (velocity t) (velocity t)) t := by
  have h := HasDerivAt.fun_sum (u := Finset.univ) (fun i _ =>
    (hasDerivAt_potential_along_curve (hF i) hγ).mul ((hasDerivAt_pi.mp hv) i))
  convert! h using 1
  unfold tensorEvaluation hess potentialSlope geodesicAcceleration
  simp only [sub_mul, Finset.sum_add_distrib, Finset.sum_sub_distrib, Finset.sum_mul,
    Finset.mul_sum, mul_neg]
  have hfirst :
      (∑ i, ∑ j, pderiv i (fun y => pderiv j F y) (γ t) * velocity t i * velocity t j) =
      ∑ i, ∑ j, pderiv j (pderiv i F) (γ t) * velocity t j * velocity t i := by
    rw [Finset.sum_comm]
  have hsecond :
      (∑ i, ∑ j, ∑ k,
        christoffel g gi (γ t) k i j * pderiv k F (γ t) * velocity t i * velocity t j) =
      ∑ k, ∑ i, ∑ j,
        pderiv k F (γ t) * (christoffel g gi (γ t) k i j * velocity t i * velocity t j) := by
    calc
      _ = ∑ i, ∑ k, ∑ j,
          christoffel g gi (γ t) k i j * pderiv k F (γ t) * velocity t i * velocity t j :=
        Finset.sum_congr rfl (fun i _ => Finset.sum_comm)
      _ = ∑ k, ∑ i, ∑ j,
          christoffel g gi (γ t) k i j * pderiv k F (γ t) * velocity t i * velocity t j :=
        Finset.sum_comm
      _ = _ := ?_
    apply Finset.sum_congr rfl
    intro k _
    apply Finset.sum_congr rfl
    intro i _
    apply Finset.sum_congr rfl
    intro j _
    ring
  rw [hfirst, hsecond]
  simp only [Finset.sum_neg_distrib]
  ring

/-- With the convention `Ric + Hess F = 0`, the negative potential has
second derivative `Ric(velocity, velocity)` along an affine geodesic. -/
theorem hasDerivAt_negative_potentialSlope_soliton
    {g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    {F : (Fin N → ℝ) → ℝ} {γ velocity : ℝ → (Fin N → ℝ)} {t : ℝ}
    (hF : ∀ i, DifferentiableAt ℝ (pderiv i F) (γ t))
    (hγ : HasDerivAt γ (velocity t) t)
    (hv : HasDerivAt velocity (geodesicAcceleration g gi (γ t) (velocity t)) t)
    (hsol : ∀ i j, ricci g gi (γ t) i j + hess g gi F (γ t) i j = 0) :
    HasDerivAt (fun s => -potentialSlope F (γ s) (velocity s))
      (tensorEvaluation (ricci g gi (γ t)) (velocity t) (velocity t)) t := by
  convert! (hasDerivAt_potentialSlope_geodesic hF hγ hv).neg using 1
  unfold tensorEvaluation
  simp only [← Finset.sum_neg_distrib]
  apply Finset.sum_congr rfl
  intro i _
  apply Finset.sum_congr rfl
  intro j _
  have hij := hsol i j
  have heq : ricci g gi (γ t) i j = -hess g gi F (γ t) i j := by linarith
  rw [heq]
  ring

end BryantVerification
