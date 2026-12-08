import BryantVerification.CoordinateGeodesic

/-! # The geodesic spray only requires local metric regularity

These statements concern jets at one coordinate point. They do not require
smooth extensions of a chart metric to the entire model space.
-/

namespace BryantVerification

open Filter
open scoped Topology ContDiff

variable {N : ℕ}

theorem contDiffAt_pderiv {F : (Fin N → ℝ) → ℝ} {x : Fin N → ℝ}
    (hF : ContDiffAt ℝ ∞ F x) (i : Fin N) : ContDiffAt ℝ ∞ (pderiv i F) x := by
  have h₁ : ContDiffAt ℝ 1 F x := hF.of_le (by simp)
  have hd : ∀ᶠ y in 𝓝 x, DifferentiableAt ℝ F y :=
    (h₁.eventually (by simp)).mono (fun _ h => h.differentiableAt one_ne_zero)
  have heq : pderiv i F =ᶠ[𝓝 x] fun y => fderiv ℝ F y (Pi.single i 1) :=
    hd.mono (fun _ h => pderiv_eq_fderiv_single h.hasFDerivAt i)
  exact ((hF.fderiv_right (by simp)).clm_apply contDiffAt_const).congr_of_eventuallyEq heq

theorem christoffel_contDiffAt
    {g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ} {x : Fin N → ℝ}
    (hg : ∀ i j, ContDiffAt ℝ ∞ (fun y => g y i j) x)
    (hgi : ∀ i j, ContDiffAt ℝ ∞ (fun y => gi y i j) x) (k i j : Fin N) :
    ContDiffAt ℝ ∞ (fun y => christoffel g gi y k i j) x := by
  unfold christoffel
  apply ContDiffAt.div_const
  apply ContDiffAt.sum
  intro l _
  exact (hgi k l).mul (((contDiffAt_pderiv (hg j l) i).add
    (contDiffAt_pderiv (hg i l) j)).sub (contDiffAt_pderiv (hg i j) l))

theorem geodesicSpray_contDiffAt
    {g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ} {x : Fin N → ℝ}
    (hg : ∀ i j, ContDiffAt ℝ ∞ (fun y => g y i j) x)
    (hgi : ∀ i j, ContDiffAt ℝ ∞ (fun y => gi y i j) x) (v : Fin N → ℝ) :
    ContDiffAt ℝ ∞ (geodesicSpray g gi) (x, v) := by
  apply ContDiffAt.prodMk contDiffAt_snd
  apply contDiffAt_pi.mpr
  intro k
  apply ContDiffAt.neg
  apply ContDiffAt.sum
  intro i _
  apply ContDiffAt.sum
  intro j _
  exact (((christoffel_contDiffAt hg hgi k i j).comp (x, v) contDiffAt_fst).mul
    ((contDiff_apply ℝ ℝ i).contDiffAt.comp (x, v) contDiffAt_snd)).mul
    ((contDiff_apply ℝ ℝ j).contDiffAt.comp (x, v) contDiffAt_snd)

end BryantVerification
