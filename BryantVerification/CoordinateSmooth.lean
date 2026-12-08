import BryantVerification.Covariance

/-!
# Smoothness of coordinate curvature

Partial derivatives are Frechet derivatives on constant basis vectors, so
the coordinate connection and curvature of smooth metric entries are smooth.
The inverse is supplied explicitly, as in the coordinate curvature API.
-/

namespace BryantVerification

open scoped ContDiff

variable {N : ℕ}

theorem contDiff_pderiv {F : (Fin N → ℝ) → ℝ} (hF : ContDiff ℝ ∞ F) (i : Fin N) :
    ContDiff ℝ ∞ (pderiv i F) := by
  have heq : pderiv i F = fun x => fderiv ℝ F x (Pi.single i 1) := by
    funext x
    exact pderiv_eq_fderiv_single ((hF.differentiable (by simp) x).hasFDerivAt) i
  rw [heq]
  exact (hF.fderiv_right (by simp)).clm_apply contDiff_const

theorem christoffel_contDiff
    {g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    (hg : ∀ i j, ContDiff ℝ ∞ (fun x => g x i j))
    (hgi : ∀ i j, ContDiff ℝ ∞ (fun x => gi x i j)) (k i j : Fin N) :
    ContDiff ℝ ∞ (fun x => christoffel g gi x k i j) := by
  unfold christoffel
  apply ContDiff.div_const
  apply ContDiff.sum
  intro l _
  exact (hgi k l).mul (((contDiff_pderiv (hg j l) i).add
    (contDiff_pderiv (hg i l) j)).sub (contDiff_pderiv (hg i j) l))

theorem riemann_contDiff
    {g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    (hg : ∀ i j, ContDiff ℝ ∞ (fun x => g x i j))
    (hgi : ∀ i j, ContDiff ℝ ∞ (fun x => gi x i j)) (r s i j : Fin N) :
    ContDiff ℝ ∞ (fun x => riemann g gi x r s i j) := by
  have hc := christoffel_contDiff hg hgi
  unfold riemann
  refine ((contDiff_pderiv (hc r j s) i).sub (contDiff_pderiv (hc r i s) j)).add ?_
  apply ContDiff.sum
  intro l _
  exact ((hc r i l).mul (hc l j s)).sub ((hc r j l).mul (hc l i s))

theorem ricci_contDiff
    {g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    (hg : ∀ i j, ContDiff ℝ ∞ (fun x => g x i j))
    (hgi : ∀ i j, ContDiff ℝ ∞ (fun x => gi x i j)) (i j : Fin N) :
    ContDiff ℝ ∞ (fun x => ricci g gi x i j) := by
  unfold ricci
  exact ContDiff.sum (fun k _ => riemann_contDiff hg hgi k i k j)

end BryantVerification
