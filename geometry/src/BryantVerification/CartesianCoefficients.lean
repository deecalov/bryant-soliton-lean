import BryantVerification.CartesianConverse

/-!
# The coefficient package

`soliton_everywhere_of_residuals` takes the connection coefficients
`P, P₁, Q, Q₁, R, R₁` as data constrained by cleared relations.  Here they are
**defined** from the primitive metric data `A, A₁, A₂, B, B₁, B₂` as the
quotients the relations force, and every hypothesis about them is discharged
once and for all: the defining relations by `field_simp`, the derivatives by
the quotient rule, the two continuity conditions from the continuity of the
top derivatives.

The capstone `soliton_everywhere_of_profileData` then needs only the metric
data, the potential data and the profile obligations — all of the latter
division-free.
-/

namespace BryantVerification
namespace CartesianChart

variable {N : ℕ}

/-- The primitive metric data: `A` twice differentiable with continuous second
derivative, `B` twice differentiable, nowhere-vanishing `A`, and the arclength
normalisation. -/
structure CoefficientData (A A1 A2 B B1 B2 : ℝ → ℝ) : Prop where
  hAd : ∀ s, HasDerivAt A (A1 s) s
  hA1d : ∀ s, HasDerivAt A1 (A2 s) s
  hBd : ∀ s, HasDerivAt B (B1 s) s
  hB1d : ∀ s, HasDerivAt B1 (B2 s) s
  hA2c : Continuous A2
  hAne : ∀ s, A s ≠ 0
  hnorm : ∀ s, A s + s * B s = 1

/-! ## The coefficients, defined -/

noncomputable def coeffP (A A1 : ℝ → ℝ) : ℝ → ℝ := fun s => A1 s / A s

noncomputable def coeffP1 (A A1 A2 : ℝ → ℝ) : ℝ → ℝ :=
  fun s => (A2 s * A s - A1 s * A1 s) / A s ^ 2

def coeffQ (B A1 : ℝ → ℝ) : ℝ → ℝ := fun s => B s - A1 s

def coeffQ1 (B1 A2 : ℝ → ℝ) : ℝ → ℝ := fun s => B1 s - A2 s

noncomputable def coeffR (A A1 B B1 : ℝ → ℝ) : ℝ → ℝ :=
  fun s => B1 s - 2 * (A1 s * B s / A s)

noncomputable def coeffR1 (A A1 A2 B B1 B2 : ℝ → ℝ) : ℝ → ℝ :=
  fun s => B2 s
    - 2 * (((A2 s * B s + A1 s * B1 s) * A s - A1 s * B s * A1 s) / A s ^ 2)

section Facts

variable {A A1 A2 B B1 B2 : ℝ → ℝ}

/-! ## Derivatives -/

lemma coeffP_hasDeriv (hD : CoefficientData A A1 A2 B B1 B2) (s : ℝ) :
    HasDerivAt (coeffP A A1) (coeffP1 A A1 A2 s) s := by
  unfold coeffP coeffP1
  exact (hD.hA1d s).div (hD.hAd s) (hD.hAne s)

lemma coeffQ_hasDeriv (hD : CoefficientData A A1 A2 B B1 B2) (s : ℝ) :
    HasDerivAt (coeffQ B A1) (coeffQ1 B1 A2 s) s := by
  unfold coeffQ coeffQ1
  exact (hD.hBd s).sub (hD.hA1d s)

lemma coeffR_hasDeriv (hD : CoefficientData A A1 A2 B B1 B2) (s : ℝ) :
    HasDerivAt (coeffR A A1 B B1) (coeffR1 A A1 A2 B B1 B2 s) s := by
  unfold coeffR coeffR1
  have h1 := (((hD.hA1d s).mul (hD.hBd s)).div (hD.hAd s) (hD.hAne s)).const_mul 2
  exact (hD.hB1d s).sub h1

/-! ## The defining relations, cleared of denominators -/

lemma coeffP_rel (hD : CoefficientData A A1 A2 B B1 B2) (s : ℝ) :
    A s * coeffP A A1 s = A1 s := by
  unfold coeffP
  have hA := hD.hAne s
  field_simp

lemma coeffQ_rel (s : ℝ) : coeffQ B A1 s = B s - A1 s := rfl

lemma coeffR_rel (hD : CoefficientData A A1 A2 B B1 B2) (s : ℝ) :
    A s * coeffR A A1 B B1 s = A s * B1 s - 2 * A1 s * B s := by
  unfold coeffR
  have hA := hD.hAne s
  field_simp

/-! ## Continuity of the derivative coefficients -/

lemma coeffP1_cont (hD : CoefficientData A A1 A2 B B1 B2) :
    Continuous (coeffP1 A A1 A2) := by
  have hAc : Continuous A :=
    continuous_iff_continuousAt.mpr fun s => (hD.hAd s).continuousAt
  have hA1c : Continuous A1 :=
    continuous_iff_continuousAt.mpr fun s => (hD.hA1d s).continuousAt
  unfold coeffP1
  exact ((hD.hA2c.mul hAc).sub (hA1c.mul hA1c)).div (hAc.pow 2)
    fun s => pow_ne_zero 2 (hD.hAne s)

lemma coeffQ1_cont (hD : CoefficientData A A1 A2 B B1 B2) :
    Continuous (coeffQ1 B1 A2) := by
  have hB1c : Continuous B1 :=
    continuous_iff_continuousAt.mpr fun s => (hD.hB1d s).continuousAt
  unfold coeffQ1
  exact hB1c.sub hD.hA2c

end Facts

/-- **The everywhere-theorem, from the primitive data.**  All connection
coefficients are internal; the profile obligations are division-free. -/
theorem soliton_everywhere_of_profileData
    {A A1 A2 B B1 B2 Fp F1 F2 : ℝ → ℝ} (z : Fin N)
    (hD : CoefficientData A A1 A2 B B1 B2)
    (hFp : ∀ s, HasDerivAt Fp (F1 s) s) (hF1d : ∀ s, HasDerivAt F1 (F2 s) s)
    (hF2c : Continuous F2)
    {φf φ1f φ2f f1f f2f : ℝ → ℝ}
    (hφne : ∀ t : ℝ, t ≠ 0 → φf t ≠ 0)
    (hbr : ∀ t : ℝ, t ≠ 0 →
      t ^ 2 * φf t * A1 (t * t) = (t * φ1f t - φf t) * A (t * t)
      ∧ t ^ 3 * (B (t * t) - A1 (t * t)) = t - φf t * φ1f t
      ∧ t ^ 5 * φf t * (A (t * t) * B1 (t * t) - 2 * A1 (t * t) * B (t * t))
          = (-(2 * t ^ 2 * φ1f t) + t * φf t + φf t ^ 2 * φ1f t) * A (t * t)
      ∧ 2 * t ^ 4 * φf t ^ 2 * (A2 (t * t) * A (t * t) - A1 (t * t) * A1 (t * t))
          = (t ^ 2 * φf t * φ2f t - t ^ 2 * φ1f t ^ 2 - t * φf t * φ1f t
              + 2 * φf t ^ 2) * A (t * t) ^ 2
      ∧ 2 * t ^ 5 * (B1 (t * t) - A2 (t * t))
          = -(t * (φf t * φ2f t + φ1f t ^ 2 + 2)) + 3 * φf t * φ1f t
      ∧ 2 * t * F1 (t * t) = f1f t
      ∧ 4 * t ^ 3 * F2 (t * t) = t * f2f t - f1f t)
    (hres : ∀ t : ℝ, t ≠ 0 →
      warpedRadialResidual (N : ℝ) (φf t) (φ2f t) (f2f t) = 0
      ∧ warpedSphericalResidual (N : ℝ) (φf t) (φ1f t) (φ2f t) (f1f t) = 0)
    (x : Fin N → ℝ) (σ ν : Fin N) :
    ricci (gCart A B) (ginvCart A B) x σ ν
      + hess (gCart A B) (ginvCart A B) (fun y => Fp (sq y)) x σ ν = 0 := by
  refine soliton_everywhere_of_residuals (z := z) hD.hAd hD.hBd
    (fun s => coeffP_hasDeriv hD s) (fun s => coeffQ_hasDeriv hD s)
    (fun s => coeffR_hasDeriv hD s) hFp hF1d hD.hAne hD.hnorm
    (fun s => coeffP_rel hD s) (fun s => coeffQ_rel s)
    (fun s => coeffR_rel hD s) (coeffP1_cont hD) (coeffQ1_cont hD) hF2c
    hφne ?_ hres x σ ν
  intro t ht
  have hA : A (t * t) ≠ 0 := hD.hAne (t * t)
  obtain ⟨b1, b2, b3, b4, b5, b6, b7⟩ := hbr t ht
  set av := A (t * t) with hav
  set a1v := A1 (t * t) with ha1v
  set a2v := A2 (t * t) with ha2v
  set bv := B (t * t) with hbv
  set b1v := B1 (t * t) with hb1v
  refine ⟨?_, ?_, ?_, ?_, ?_, b6, b7⟩
  · unfold coeffP
    rw [← hav, ← ha1v, ← mul_div_assoc, b1, mul_div_cancel_right₀ _ hA]
  · unfold coeffQ
    rw [← hbv, ← ha1v]
    exact b2
  · unfold coeffR
    rw [← hav, ← ha1v, ← hbv, ← hb1v]
    have hsplit : b1v - 2 * (a1v * bv / av) = (av * b1v - 2 * a1v * bv) / av := by
      field_simp
    rw [hsplit, ← mul_div_assoc, b3, mul_div_cancel_right₀ _ hA]
  · unfold coeffP1
    rw [← hav, ← ha1v, ← ha2v, ← mul_div_assoc, b4,
      mul_div_cancel_right₀ _ (pow_ne_zero 2 hA)]
  · unfold coeffQ1
    rw [← hb1v, ← ha2v]
    exact b5

end CartesianChart
end BryantVerification
