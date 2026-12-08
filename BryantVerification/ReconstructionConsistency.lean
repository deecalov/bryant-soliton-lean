import BryantVerification.ReconstructionInverse

/-!
# The reconstructed radius solves the consistency equation

The bridge from the inverse-function brick to the converse reduction.  The
derivative of the reconstructed `ξ(r)` is

`Xd r = 2·√(ξ(r)·h(ξ(r)))`,

named `reconXd` here.  Three facts make it exactly the `Xd` that
`hasDerivAt_definedPotentialDeriv` expects:

* `reconXd_sq` — the coupling `Xd² = 4ξh`, by `sq_sqrt`;
* `reconXd_pos` — nonvanishing;
* `reconXd_hasDerivAt` — the chain rule through `√`: `(Xd)' = 2(h + ξ·h')`.

`reconInv_potentialDeriv` then instantiates the stage-C consistency lemma:
along the reconstructed radius the defined potential slope has the defined
second derivative, provided only that `familyResidual = 0` at the point.
-/

namespace BryantVerification

open Set Filter

variable {h : ℝ → ℝ}

/-- The derivative of the reconstructed `ξ(r)`: the `Xd` of the converse
reduction. -/
noncomputable def reconXd (h : ℝ → ℝ) (r : ℝ) : ℝ :=
  2 * Real.sqrt (reconInv h r * h (reconInv h r))

/-- The derivative of the inverse, restated through `reconXd`. -/
lemma reconInv_hasDerivAt' (hc : ContinuousOn h (Ici 0))
    (hpos : ∀ η, 0 ≤ η → 0 < h η)
    (htail : Tendsto (fun ξ => ξ * h ξ) atTop (nhds 1))
    {r : ℝ} (hr : 0 < r) :
    HasDerivAt (reconInv h) (reconXd h r) r :=
  reconInv_hasDerivAt hc hpos htail hr

/-- The coupling `Xd² = 4ξh` of the converse reduction. -/
lemma reconXd_sq (hc : ContinuousOn h (Ici 0))
    (hpos : ∀ η, 0 ≤ η → 0 < h η)
    (htail : Tendsto (fun ξ => ξ * h ξ) atTop (nhds 1))
    {r : ℝ} (hr : 0 < r) :
    reconXd h r ^ 2 = 4 * reconInv h r * h (reconInv h r) := by
  have hξ := reconInv_pos hc hpos htail hr
  have hhξ := hpos _ hξ.le
  unfold reconXd
  rw [mul_pow, Real.sq_sqrt (by positivity)]
  ring

lemma reconXd_pos (hc : ContinuousOn h (Ici 0))
    (hpos : ∀ η, 0 ≤ η → 0 < h η)
    (htail : Tendsto (fun ξ => ξ * h ξ) atTop (nhds 1))
    {r : ℝ} (hr : 0 < r) :
    0 < reconXd h r := by
  have hξ := reconInv_pos hc hpos htail hr
  have hhξ := hpos _ hξ.le
  exact mul_pos two_pos (Real.sqrt_pos.mpr (mul_pos hξ hhξ))

/-- **The consistency derivative**: `(Xd)' = 2·(h + ξ·h')` along the
reconstructed radius — the chain rule through the square root, with the
square root itself cancelling against `Xd` in the denominator. -/
lemma reconXd_hasDerivAt (hc : ContinuousOn h (Ici 0))
    (hpos : ∀ η, 0 ≤ η → 0 < h η)
    (htail : Tendsto (fun ξ => ξ * h ξ) atTop (nhds 1))
    {p : ℝ → ℝ} (hpd : ∀ ξ, 0 < ξ → HasDerivAt h (p ξ) ξ)
    {r : ℝ} (hr : 0 < r) :
    HasDerivAt (reconXd h)
      (2 * (h (reconInv h r) + reconInv h r * p (reconInv h r))) r := by
  have hξ := reconInv_pos hc hpos htail hr
  have hhξ := hpos _ hξ.le
  have hX := reconInv_hasDerivAt hc hpos htail hr
  have hhX : HasDerivAt (fun r' => h (reconInv h r'))
      (p (reconInv h r) * (2 * Real.sqrt (reconInv h r * h (reconInv h r)))) r :=
    (hpd _ hξ).comp r hX
  have hu : HasDerivAt (fun r' => reconInv h r' * h (reconInv h r'))
      (2 * Real.sqrt (reconInv h r * h (reconInv h r)) * h (reconInv h r)
        + reconInv h r
          * (p (reconInv h r)
            * (2 * Real.sqrt (reconInv h r * h (reconInv h r))))) r :=
    hX.mul hhX
  have hune : reconInv h r * h (reconInv h r) ≠ 0 :=
    ne_of_gt (mul_pos hξ hhξ)
  have hs := (hu.sqrt hune).const_mul (2:ℝ)
  have hsp : 0 < Real.sqrt (reconInv h r * h (reconInv h r)) :=
    Real.sqrt_pos.mpr (mul_pos hξ hhξ)
  have hval : 2 * ((2 * Real.sqrt (reconInv h r * h (reconInv h r)) * h (reconInv h r)
        + reconInv h r
          * (p (reconInv h r)
            * (2 * Real.sqrt (reconInv h r * h (reconInv h r)))))
        / (2 * Real.sqrt (reconInv h r * h (reconInv h r))))
      = 2 * (h (reconInv h r) + reconInv h r * p (reconInv h r)) := by
    field_simp
  rw [hval] at hs
  unfold reconXd
  exact hs

/-- **The stage-C payoff**: along the reconstructed radius the defined
potential slope `2(ξp + (n−2)(h−1))/Xd` differentiates to the defined
second derivative `(n−1)p`, given only `familyResidual = 0` at the point. -/
theorem reconInv_potentialDeriv (hc : ContinuousOn h (Ici 0))
    (hpos : ∀ η, 0 ≤ η → 0 < h η)
    (htail : Tendsto (fun ξ => ξ * h ξ) atTop (nhds 1))
    {n : ℝ} {p : ℝ → ℝ} (hpd : ∀ ξ, 0 < ξ → HasDerivAt h (p ξ) ξ)
    {r₀ : ℝ} (hr₀ : 0 < r₀) {qv : ℝ}
    (hpq : HasDerivAt p qv (reconInv h r₀))
    (hfam : familyResidual n (reconInv h r₀) (h (reconInv h r₀))
      (p (reconInv h r₀)) qv = 0) :
    HasDerivAt (fun r => 2 * (reconInv h r * p (reconInv h r)
        + (n - 2) * (h (reconInv h r) - 1)) / reconXd h r)
      ((n - 1) * p (reconInv h r₀)) r₀ := by
  have hξ := reconInv_pos hc hpos htail hr₀
  exact hasDerivAt_definedPotentialDeriv (q := fun _ => qv)
    (reconInv_hasDerivAt' hc hpos htail hr₀)
    (reconXd_hasDerivAt hc hpos htail hpd hr₀)
    (ne_of_gt (reconXd_pos hc hpos htail hr₀))
    (hpd _ hξ) hpq (reconXd_sq hc hpos htail hr₀) hfam

end BryantVerification
