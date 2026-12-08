import BryantVerification.CartesianGlobal
import BryantVerification.CartesianBridge

/-!
# From the ODE residuals to the soliton equation on all of `ℝⁿ`

The constructive direction.  `CartesianSoliton` went from the equation at an
axis point to the ODE; here the two warped residuals — the form in which the
ODE reaches the geometry — force the equation at every axis point, and
`soliton_global_of_axis` then spreads it over all of `ℝⁿ`.

The origin needs no data of its own: the diagonal components are continuous
functions of the radius that vanish on a punctured neighbourhood, hence at the
tip as well.  This is where the regularity of the equation at the tip comes
from — topology, not a computation.
-/

namespace BryantVerification
namespace CartesianChart

open Finset

variable {N : ℕ}

/-- A continuous function vanishing away from a point vanishes at it. -/
lemma eq_zero_at_zero_of_ne {f : ℝ → ℝ} (hf : Continuous f)
    (h : ∀ t : ℝ, t ≠ 0 → f t = 0) : f 0 = 0 := by
  have h1 : Filter.Tendsto f (nhdsWithin 0 {0}ᶜ) (nhds (f 0)) :=
    (hf.tendsto 0).mono_left nhdsWithin_le_nhds
  have hev : (fun _ : ℝ => (0 : ℝ)) =ᶠ[nhdsWithin 0 {0}ᶜ] f := by
    filter_upwards [self_mem_nhdsWithin] with t ht
    exact (h t (by simpa using ht)).symm
  have h2 : Filter.Tendsto f (nhdsWithin 0 {0}ᶜ) (nhds 0) :=
    Filter.Tendsto.congr' hev tendsto_const_nhds
  exact tendsto_nhds_unique h1 h2

section Converse

variable {g ginv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
  {P P1 Q Q1 R R1 Fp F1 F2 : ℝ → ℝ}

/-- **The residuals force the equation at an axis point** (`t ≠ 0`).  The
diagonal components divide the two bridge identities by `φ` and `t²`; the
off-diagonal ones vanish unconditionally. -/
theorem axis_components_of_residuals (hΓ : ClosedForm g ginv P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s)
    (hFp : ∀ s, HasDerivAt Fp (F1 s) s) (hF1d : ∀ s, HasDerivAt F1 (F2 s) s)
    {z : Fin N} {t φv φ1v φ2v f1v f2v : ℝ}
    (ht : t ≠ 0) (hφ : φv ≠ 0)
    (hP : t ^ 2 * φv * P (t * t) = t * φ1v - φv)
    (hQ : t ^ 3 * Q (t * t) = t - φv * φ1v)
    (hR : t ^ 5 * φv * R (t * t) = -(2 * t ^ 2 * φ1v) + t * φv + φv ^ 2 * φ1v)
    (hP1 : 2 * t ^ 4 * φv ^ 2 * P1 (t * t)
      = t ^ 2 * φv * φ2v - t ^ 2 * φ1v ^ 2 - t * φv * φ1v + 2 * φv ^ 2)
    (hQ1 : 2 * t ^ 5 * Q1 (t * t)
      = -(t * (φv * φ2v + φ1v ^ 2 + 2)) + 3 * φv * φ1v)
    (hF1 : 2 * t * F1 (t * t) = f1v)
    (hF2 : 4 * t ^ 3 * F2 (t * t) = t * f2v - f1v)
    (hrad : warpedRadialResidual (N : ℝ) φv φ2v f2v = 0)
    (hsph : warpedSphericalResidual (N : ℝ) φv φ1v φ2v f1v = 0)
    (σ ν : Fin N) :
    ricci g ginv (axisPt z t) σ ν
      + hess g ginv (fun y => Fp (sq y)) (axisPt z t) σ ν = 0 := by
  by_cases hσν : σ = ν
  · subst ν
    by_cases hσz : σ = z
    · subst σ
      rw [axis_radial hΓ hPd hQd hRd hFp hF1d z t]
      have hbrid := CartesianBridge.bridge_radial (N : ℝ) φv φ1v φ2v f1v f2v t
        (P (t * t)) (Q (t * t)) (R (t * t)) (P1 (t * t)) (F1 (t * t)) (F2 (t * t))
        ht hφ hP hQ hR hP1 hF1 hF2
      have h0 := hrad
      rw [← hbrid] at h0
      have hX := (mul_eq_zero.mp h0).resolve_left hφ
      linear_combination hX
    · rw [axis_tangential hΓ hPd hQd hRd hFp hF1d hσz t]
      have hbrid := CartesianBridge.bridge_tangential (N : ℝ) φv φ1v φ2v f1v t
        (P (t * t)) (Q (t * t)) (R (t * t)) (Q1 (t * t)) (F1 (t * t))
        ht hφ hP hQ hR hQ1 hF1
      have h0 := hsph
      rw [← hbrid] at h0
      have hX := (mul_eq_zero.mp h0).resolve_left (pow_ne_zero 2 ht)
      linear_combination hX
  · exact axis_offdiag hΓ hPd hQd hRd hFp hF1d z t hσν

end Converse

/-- **The two ODE residuals along the radius force the soliton equation on all
of `ℝⁿ`** — the constructive capstone of the Cartesian route, conditional on
the coefficient data.

The residuals are required at every `t ≠ 0` of **both signs**: the negative
axis ray consists of genuine points of `ℝⁿ`, so the eventual profile has to
supply them there too (for an odd `φ` the bridge relations at `−t` follow from
those at `t`).  The origin is not an input: both diagonal components are
continuous in the radius and vanish on the punctured line, hence at `0`. -/
theorem soliton_everywhere_of_residuals
    {A A1 B B1 P P1 Q Q1 R R1 Fp F1 F2 : ℝ → ℝ} {z : Fin N}
    (hAd : ∀ s, HasDerivAt A (A1 s) s) (hBd : ∀ s, HasDerivAt B (B1 s) s)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s)
    (hFp : ∀ s, HasDerivAt Fp (F1 s) s) (hF1d : ∀ s, HasDerivAt F1 (F2 s) s)
    (hAne : ∀ s, A s ≠ 0) (hnorm : ∀ s, A s + s * B s = 1)
    (hPrel : ∀ s, A s * P s = A1 s) (hQrel : ∀ s, Q s = B s - A1 s)
    (hRrel : ∀ s, A s * R s = A s * B1 s - 2 * A1 s * B s)
    (hP1c : Continuous P1) (hQ1c : Continuous Q1) (hF2c : Continuous F2)
    {φf φ1f φ2f f1f f2f : ℝ → ℝ}
    (hφne : ∀ t : ℝ, t ≠ 0 → φf t ≠ 0)
    (hbr : ∀ t : ℝ, t ≠ 0 →
      t ^ 2 * φf t * P (t * t) = t * φ1f t - φf t
      ∧ t ^ 3 * Q (t * t) = t - φf t * φ1f t
      ∧ t ^ 5 * φf t * R (t * t)
          = -(2 * t ^ 2 * φ1f t) + t * φf t + φf t ^ 2 * φ1f t
      ∧ 2 * t ^ 4 * φf t ^ 2 * P1 (t * t)
          = t ^ 2 * φf t * φ2f t - t ^ 2 * φ1f t ^ 2 - t * φf t * φ1f t
            + 2 * φf t ^ 2
      ∧ 2 * t ^ 5 * Q1 (t * t)
          = -(t * (φf t * φ2f t + φ1f t ^ 2 + 2)) + 3 * φf t * φ1f t
      ∧ 2 * t * F1 (t * t) = f1f t
      ∧ 4 * t ^ 3 * F2 (t * t) = t * f2f t - f1f t)
    (hres : ∀ t : ℝ, t ≠ 0 →
      warpedRadialResidual (N : ℝ) (φf t) (φ2f t) (f2f t) = 0
      ∧ warpedSphericalResidual (N : ℝ) (φf t) (φ1f t) (φ2f t) (f1f t) = 0)
    (x : Fin N → ℝ) (σ ν : Fin N) :
    ricci (gCart A B) (ginvCart A B) x σ ν
      + hess (gCart A B) (ginvCart A B) (fun y => Fp (sq y)) x σ ν = 0 := by
  have hΓ : ClosedForm (N := N) (gCart A B) (ginvCart A B) P Q R :=
    fun y k i j => christoffel_gCart hAd hBd hAne hnorm hPrel hQrel hRrel y k i j
  have hPc : Continuous P := continuous_iff_continuousAt.mpr fun s => (hPd s).continuousAt
  have hQc : Continuous Q := continuous_iff_continuousAt.mpr fun s => (hQd s).continuousAt
  have hRc : Continuous R := continuous_iff_continuousAt.mpr fun s => (hRd s).continuousAt
  have hF1c : Continuous F1 := continuous_iff_continuousAt.mpr fun s => (hF1d s).continuousAt
  refine soliton_global_of_axis (z := z) hAd hBd hPd hQd hRd hFp hF1d hAne hnorm
    hPrel hQrel hRrel ?_ x σ ν
  intro t σ' ν'
  by_cases ht : t = 0
  · subst t
    by_cases hσν : σ' = ν'
    · subst ν'
      by_cases hσz : σ' = z
      · subst σ'
        rw [axis_radial hΓ hPd hQd hRd hFp hF1d z 0]
        have hzero : ∀ u : ℝ, u ≠ 0 →
            2 * F1 (u * u) + 4 * F2 (u * u) * (u * u)
              - 2 * F1 (u * u) * (u * u)
                  * (2 * P (u * u) + Q (u * u) + R (u * u) * (u * u))
              + ((N : ℝ) - 1)
                  * ((u * u) * (P (u * u) * P (u * u) + P (u * u) * Q (u * u)
                        + P (u * u) * R (u * u) * (u * u) + R (u * u))
                     - P (u * u) + Q (u * u) - 2 * P1 (u * u) * (u * u)) = 0 := by
          intro u hu
          obtain ⟨b1, b2, b3, b4, b5, b6, b7⟩ := hbr u hu
          have hbrid := CartesianBridge.bridge_radial (N : ℝ) (φf u) (φ1f u)
            (φ2f u) (f1f u) (f2f u) u (P (u * u)) (Q (u * u)) (R (u * u))
            (P1 (u * u)) (F1 (u * u)) (F2 (u * u)) hu (hφne u hu) b1 b2 b3 b4 b6 b7
          have h0 := (hres u hu).1
          rw [← hbrid] at h0
          have hX := (mul_eq_zero.mp h0).resolve_left (hφne u hu)
          linear_combination hX
        have hcont : Continuous (fun u : ℝ =>
            2 * F1 (u * u) + 4 * F2 (u * u) * (u * u)
              - 2 * F1 (u * u) * (u * u)
                  * (2 * P (u * u) + Q (u * u) + R (u * u) * (u * u))
              + ((N : ℝ) - 1)
                  * ((u * u) * (P (u * u) * P (u * u) + P (u * u) * Q (u * u)
                        + P (u * u) * R (u * u) * (u * u) + R (u * u))
                     - P (u * u) + Q (u * u) - 2 * P1 (u * u) * (u * u))) := by
          fun_prop
        exact eq_zero_at_zero_of_ne hcont hzero
      · rw [axis_tangential hΓ hPd hQd hRd hFp hF1d hσz 0]
        have hzero : ∀ u : ℝ, u ≠ 0 →
            2 * F1 (u * u) - 2 * F1 (u * u) * Q (u * u) * (u * u)
              + (u * u) * (Q (u * u) * Q (u * u)
                    + Q (u * u) * R (u * u) * (u * u) + 2 * Q1 (u * u) - R (u * u))
              + ((N : ℝ) - 1)
                  * (P (u * u) * Q (u * u) * (u * u) - P (u * u) + Q (u * u)) = 0 := by
          intro u hu
          obtain ⟨b1, b2, b3, b4, b5, b6, b7⟩ := hbr u hu
          have hbrid := CartesianBridge.bridge_tangential (N : ℝ) (φf u) (φ1f u)
            (φ2f u) (f1f u) u (P (u * u)) (Q (u * u)) (R (u * u)) (Q1 (u * u))
            (F1 (u * u)) hu (hφne u hu) b1 b2 b3 b5 b6
          have h0 := (hres u hu).2
          rw [← hbrid] at h0
          have hX := (mul_eq_zero.mp h0).resolve_left (pow_ne_zero 2 hu)
          linear_combination hX
        have hcont : Continuous (fun u : ℝ =>
            2 * F1 (u * u) - 2 * F1 (u * u) * Q (u * u) * (u * u)
              + (u * u) * (Q (u * u) * Q (u * u)
                    + Q (u * u) * R (u * u) * (u * u) + 2 * Q1 (u * u) - R (u * u))
              + ((N : ℝ) - 1)
                  * (P (u * u) * Q (u * u) * (u * u) - P (u * u) + Q (u * u))) := by
          fun_prop
        exact eq_zero_at_zero_of_ne hcont hzero
    · exact axis_offdiag hΓ hPd hQd hRd hFp hF1d z 0 hσν
  · obtain ⟨b1, b2, b3, b4, b5, b6, b7⟩ := hbr t ht
    exact axis_components_of_residuals hΓ hPd hQd hRd hFp hF1d ht (hφne t ht)
      b1 b2 b3 b4 b5 b6 b7 (hres t ht).1 (hres t ht).2 σ' ν'

end CartesianChart
end BryantVerification
