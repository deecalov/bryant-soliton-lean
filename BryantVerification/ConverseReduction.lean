import BryantVerification.SolitonReduction

/-!
# The converse reduction: from the scalar solution to the two residuals

`SolitonReduction` went from the two warped residuals to
`familyResidual = 0`.  The constructive direction runs the other way, and it
splits into algebra and calculus:

* **Algebra** (`residuals_of_scalarData`): the spherical equation *defines*
  the potential slope `f'` and the radial equation *defines* `f''` — with
  those definitions both residuals vanish identically.  No `familyResidual`
  needed, no nonvanishing hypotheses.

* **Calculus** (`hasDerivAt_definedPotentialDeriv`): the two definitions are
  consistent — the derivative of the defined `f'` along the radius is the
  defined `f''` — **exactly when** `familyResidual = 0`.  This is the single
  place where the ODE of half I enters the reconstruction: written through
  `ξ(r)` and its derivative, the quotient-rule computation reduces to the
  Bryant residual via the coupling `(ξ')² = 4·ξ·h`.
-/

namespace BryantVerification

/-- **The defined potential data kills both residuals.**  The spherical
equation is read as the definition of `f'`, the radial one as the definition
of `f''`. -/
theorem residuals_of_scalarData {n φv φ1v φ2v dh f1v f2v : ℝ}
    (hφ2 : φ2v = φv * dh)
    (hf1 : φv * φ1v * f1v = φv ^ 2 * dh + (n - 2) * (φ1v ^ 2 - 1))
    (hf2 : f2v = (n - 1) * dh) :
    warpedRadialResidual n φv φ2v f2v = 0
      ∧ warpedSphericalResidual n φv φ1v φ2v f1v = 0 := by
  constructor
  · unfold warpedRadialResidual
    linear_combination φv * hf2 - (n - 1) * hφ2
  · unfold warpedSphericalResidual
    linear_combination hf1 - φv * hφ2

/-- **The two definitions are consistent exactly by the Bryant equation.**

`X` is `r ↦ ξ(r)` with derivative function `Xd = 2φφ'`; `h, p, q` are the
scalar solution and its two derivative layers.  The function differentiated is
the defined `f'` — the spherical bracket over `φφ' = Xd/2` — and its
derivative at `r₀` is the defined `f''`, i.e. `(n−1)·p(ξ)`.  The proof is the
quotient rule plus the coupling `(ξ')² = 4ξh`, and the remaining polynomial
identity is `familyResidual = 0` on the nose. -/
theorem hasDerivAt_definedPotentialDeriv
    {n : ℝ} {X Xd h p q : ℝ → ℝ} {r₀ : ℝ}
    (hX : HasDerivAt X (Xd r₀) r₀)
    (hXd : HasDerivAt Xd (2 * (h (X r₀) + X r₀ * p (X r₀))) r₀)
    (hXne : Xd r₀ ≠ 0)
    (hh : HasDerivAt h (p (X r₀)) (X r₀))
    (hp : HasDerivAt p (q (X r₀)) (X r₀))
    (hsq : Xd r₀ ^ 2 = 4 * X r₀ * h (X r₀))
    (hfam : familyResidual n (X r₀) (h (X r₀)) (p (X r₀)) (q (X r₀)) = 0) :
    HasDerivAt (fun r => 2 * (X r * p (X r) + (n - 2) * (h (X r) - 1)) / Xd r)
      ((n - 1) * p (X r₀)) r₀ := by
  have hhX : HasDerivAt (fun r => h (X r)) (p (X r₀) * Xd r₀) r₀ := hh.comp r₀ hX
  have hpX : HasDerivAt (fun r => p (X r)) (q (X r₀) * Xd r₀) r₀ := hp.comp r₀ hX
  have hnum : HasDerivAt
      (fun r => 2 * (X r * p (X r) + (n - 2) * (h (X r) - 1)))
      (2 * ((Xd r₀ * p (X r₀) + X r₀ * (q (X r₀) * Xd r₀))
        + (n - 2) * (p (X r₀) * Xd r₀))) r₀ :=
    ((hX.mul hpX).add ((hhX.sub_const 1).const_mul (n - 2))).const_mul 2
  have hquot := hnum.div hXd hXne
  have hval : (2 * (Xd r₀ * p (X r₀) + X r₀ * (q (X r₀) * Xd r₀)
        + (n - 2) * (p (X r₀) * Xd r₀)) * Xd r₀
      - 2 * (X r₀ * p (X r₀) + (n - 2) * (h (X r₀) - 1))
          * (2 * (h (X r₀) + X r₀ * p (X r₀)))) / Xd r₀ ^ 2
      = (n - 1) * p (X r₀) := by
    unfold familyResidual at hfam
    field_simp
    linear_combination (4 : ℝ) * hfam
      + (2 * X r₀ * q (X r₀) + (n - 1) * p (X r₀)) * hsq
  exact hval ▸ hquot

end BryantVerification
