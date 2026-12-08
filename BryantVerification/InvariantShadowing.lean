import BryantVerification.BryantFirstIntegral
import Mathlib.Analysis.ODE.Gronwall

/-!
# Contractive shadowing on the unit-first-integral branch

The full Bryant phase field has a large positive max-norm Lipschitz constant
near the tip.  On the physical level set `I = 1`, however, the slope is a
single-valued scalar function of `(ξ,h)`, and that function is decreasing in
`h`.  This module supplies the algebraic bridge and a reusable one-sided
energy estimate with a *negative* Grönwall coefficient.

Concrete MPFI row budgets are generated separately.  In particular, this
file does not postulate that the frozen atlas has the required derivative or
first-integral enclosures.
-/

namespace BryantVerification

open Filter Real Set
open scoped Topology

/-- The radicand in the negative physical branch of the unit first integral. -/
noncomputable def unitFirstIntegralRadicand (n ξ h : ℝ) : ℝ :=
  (n - 2) ^ 2 * ξ * h + (n - 1) * h * (h + (n - 2))

/-- The nonpositive slope selected by `I=1`, `h>0`, `ξ>0`. -/
noncomputable def unitFirstIntegralSlope (n ξ h : ℝ) : ℝ :=
  ((n - 2) + h - Real.sqrt (unitFirstIntegralRadicand n ξ h)) / ξ

/-- Denominator-free identity valid also away from the unit level.  It is the
exact algebra behind the invariant-error shadowing estimate. -/
theorem bryantFirstIntegral_square_error_identity
    {n ξ h p : ℝ} (hn2 : n ≠ 2) (hξ : ξ ≠ 0) (hh : h ≠ 0) :
    (-ξ * p + (n - 2) + h) ^ 2 =
      unitFirstIntegralRadicand n ξ h +
        h * (n - 2) ^ 2 * ξ *
          (bryantFirstIntegral n ξ h p - 1) := by
  unfold unitFirstIntegralRadicand bryantFirstIntegral
  field_simp [hn2, hξ, hh]
  ring

/-- On the physical branch the first integral really selects
`unitFirstIntegralSlope`; the sign hypothesis removes the other square root. -/
theorem unitFirstIntegralSlope_eq
    {n ξ h p : ℝ} (hn : 3 ≤ n) (hξ : 0 < ξ) (hh : 0 < h)
    (hp : p ≤ 0) (hI : bryantFirstIntegral n ξ h p = 1) :
    unitFirstIntegralSlope n ξ h = p := by
  have hspos : 0 < -ξ * p + (n - 2) + h := by
    have hxp : ξ * p ≤ 0 := mul_nonpos_of_nonneg_of_nonpos hξ.le hp
    have : 0 ≤ -ξ * p := by linarith
    linarith
  have hsquare := bryantFirstIntegral_square_error_identity
    (n := n) (ξ := ξ) (h := h) (p := p) (by linarith)
    (ne_of_gt hξ) (ne_of_gt hh)
  rw [hI, sub_self, mul_zero, add_zero] at hsquare
  have hsqrt : Real.sqrt (unitFirstIntegralRadicand n ξ h) =
      -ξ * p + (n - 2) + h := by
    rw [← hsquare, Real.sqrt_sq_eq_abs, abs_of_pos hspos]
  unfold unitFirstIntegralSlope
  rw [hsqrt]
  field_simp [ne_of_gt hξ]
  ring

/-! ## A reusable negative-Grönwall energy estimate -/

/-- Young's inequality in the scaling used by the scalar energy proof. -/
theorem two_mul_abs_mul_le_scaled_sq
    {a d lam : ℝ} (hlam : 0 < lam) (_hd : 0 ≤ d) :
    2 * |a| * d ≤ lam * a ^ 2 + d ^ 2 / lam := by
  have h := two_mul_le_add_mul_sq (a := |a|) (b := d) hlam
  rw [inv_mul_eq_div] at h
  simpa only [sq_abs] using h

/-- A one-sided contraction estimate controls the squared distance between an
exact scalar trajectory and an approximate one.  Unlike the ordinary
Lipschitz theorem, `lam` appears with a negative sign in `gronwallBound`.

The assumptions use right derivatives so the theorem can be applied one
spline cell at a time. -/
theorem sq_error_le_gronwall_of_strong_contraction
    {exact approx exactVelocity approxVelocity : ℝ → ℝ}
    {field : ℝ → ℝ → ℝ} {a b initialEnergy lam defect : ℝ}
    (hlam : 0 < lam) (hdefect : 0 ≤ defect)
    (hexactCont : ContinuousOn exact (Icc a b))
    (happroxCont : ContinuousOn approx (Icc a b))
    (hexact : ∀ t ∈ Ico a b,
      HasDerivWithinAt exact (exactVelocity t) (Ici t) t)
    (happrox : ∀ t ∈ Ico a b,
      HasDerivWithinAt approx (approxVelocity t) (Ici t) t)
    (hexactField : ∀ t ∈ Ico a b,
      exactVelocity t = field t (exact t))
    (happroxDefect : ∀ t ∈ Ico a b,
      |approxVelocity t - field t (approx t)| ≤ defect)
    (hcontract : ∀ t ∈ Ico a b,
      (exact t - approx t) *
          (field t (exact t) - field t (approx t)) ≤
        -lam * (exact t - approx t) ^ 2)
    (hinitial : (exact a - approx a) ^ 2 ≤ initialEnergy) :
    ∀ t ∈ Icc a b,
      (exact t - approx t) ^ 2 ≤
        gronwallBound initialEnergy (-lam) (defect ^ 2 / lam) (t - a) := by
  let error : ℝ → ℝ := fun t => exact t - approx t
  let energy : ℝ → ℝ := fun t => (error t) ^ 2
  let energyVelocity : ℝ → ℝ := fun t =>
    2 * error t * (exactVelocity t - approxVelocity t)
  have henergyCont : ContinuousOn energy (Icc a b) := by
    exact (hexactCont.sub happroxCont).pow 2
  have henergyDeriv : ∀ t ∈ Ico a b,
      HasDerivWithinAt energy (energyVelocity t) (Ici t) t := by
    intro t ht
    have herr := (hexact t ht).sub (happrox t ht)
    change HasDerivWithinAt (fun x => (exact x - approx x) ^ 2)
      (2 * (exact t - approx t) *
        (exactVelocity t - approxVelocity t)) (Ici t) t
    convert herr.fun_pow 2 using 1 <;> try rfl
    norm_num [Pi.sub_apply]
  have henergyBound : ∀ t ∈ Ico a b,
      energyVelocity t ≤ -lam * energy t + defect ^ 2 / lam := by
    intro t ht
    let e := exact t - approx t
    let vf := field t (exact t) - field t (approx t)
    let r := field t (approx t) - approxVelocity t
    have hvelocity : exactVelocity t - approxVelocity t = vf + r := by
      dsimp [vf, r]
      rw [hexactField t ht]
      ring
    have hc : e * vf ≤ -lam * e ^ 2 := by
      simpa only [e, vf] using hcontract t ht
    have hrabs : |r| ≤ defect := by
      dsimp [r]
      simpa only [abs_sub_comm] using happroxDefect t ht
    have her : e * r ≤ |e| * defect := calc
      e * r ≤ |e * r| := le_abs_self _
      _ = |e| * |r| := abs_mul e r
      _ ≤ |e| * defect :=
        mul_le_mul_of_nonneg_left hrabs (abs_nonneg e)
    have hyoung := two_mul_abs_mul_le_scaled_sq
      (a := e) (d := defect) hlam hdefect
    dsimp only [energyVelocity, energy, error]
    rw [hvelocity]
    nlinarith
  exact le_gronwallBound_of_liminf_deriv_right_le henergyCont
    (fun t ht _r hr => (henergyDeriv t ht).liminf_right_slope_le hr)
    hinitial henergyBound

/-! ## Rational upper bounds for the negative exponential -/

/-- A kernel-side replacement for numerical evaluation of a negative
exponential.  It follows from `log(1+u) ≤ u`. -/
theorem exp_neg_le_one_div_one_add {u : ℝ} (hu : 0 ≤ u) :
    Real.exp (-u) ≤ 1 / (1 + u) := by
  have hpos : 0 < 1 + u := by linarith
  have hlog : Real.log (1 + u) ≤ u := by
    nlinarith [Real.log_le_sub_one_of_pos hpos]
  have hone : 1 + u ≤ Real.exp u :=
    (Real.log_le_iff_le_exp hpos).mp hlog
  rw [Real.exp_neg]
  simpa only [one_div] using one_div_le_one_div_of_le hpos hone

/-- If the current energy is above the forced equilibrium, one rational
implicit-Euler factor bounds the exact negative-Grönwall step. -/
theorem gronwallBound_neg_le_rational_of_equilibrium_le
    {energy lam defect dt : ℝ}
    (hlam : 0 < lam) (_hdefect : 0 ≤ defect) (hdt : 0 ≤ dt)
    (heq : defect ^ 2 / lam ^ 2 ≤ energy) :
    gronwallBound energy (-lam) (defect ^ 2 / lam) dt ≤
      defect ^ 2 / lam ^ 2 +
        (energy - defect ^ 2 / lam ^ 2) / (1 + lam * dt) := by
  have hlam0 : -lam ≠ 0 := neg_ne_zero.mpr (ne_of_gt hlam)
  have hcoeff : 0 ≤ energy - defect ^ 2 / lam ^ 2 := sub_nonneg.mpr heq
  have hexp := exp_neg_le_one_div_one_add (mul_nonneg hlam.le hdt)
  rw [gronwallBound_of_K_ne_0 hlam0]
  change energy * Real.exp (-lam * dt) +
      (defect ^ 2 / lam) / -lam * (Real.exp (-lam * dt) - 1) ≤ _
  have hrearrange :
      energy * Real.exp (-lam * dt) +
          (defect ^ 2 / lam) / -lam *
            (Real.exp (-lam * dt) - 1) =
        defect ^ 2 / lam ^ 2 +
          (energy - defect ^ 2 / lam ^ 2) *
            Real.exp (-(lam * dt)) := by
    field_simp [ne_of_gt hlam]
    ring
  rw [hrearrange]
  calc
    defect ^ 2 / lam ^ 2 +
          (energy - defect ^ 2 / lam ^ 2) * Real.exp (-(lam * dt)) ≤
        defect ^ 2 / lam ^ 2 +
          (energy - defect ^ 2 / lam ^ 2) * (1 / (1 + lam * dt)) := by
      gcongr
    _ = defect ^ 2 / lam ^ 2 +
        (energy - defect ^ 2 / lam ^ 2) / (1 + lam * dt) := by
      simp only [div_eq_mul_inv, one_mul]

/-- Below the forced equilibrium the negative-Grönwall step cannot cross that
equilibrium. -/
theorem gronwallBound_neg_le_equilibrium
    {energy lam defect dt : ℝ}
    (hlam : 0 < lam) (_hdefect : 0 ≤ defect) (_hdt : 0 ≤ dt)
    (_henergy : 0 ≤ energy)
    (hle : energy ≤ defect ^ 2 / lam ^ 2) :
    gronwallBound energy (-lam) (defect ^ 2 / lam) dt ≤
      defect ^ 2 / lam ^ 2 := by
  have hlam0 : -lam ≠ 0 := neg_ne_zero.mpr (ne_of_gt hlam)
  have hexp0 : 0 ≤ Real.exp (-(lam * dt)) := (Real.exp_pos _).le
  rw [gronwallBound_of_K_ne_0 hlam0]
  change energy * Real.exp (-lam * dt) +
      (defect ^ 2 / lam) / -lam * (Real.exp (-lam * dt) - 1) ≤ _
  have hrearrange :
      energy * Real.exp (-lam * dt) +
          (defect ^ 2 / lam) / -lam *
            (Real.exp (-lam * dt) - 1) =
        defect ^ 2 / lam ^ 2 +
          (energy - defect ^ 2 / lam ^ 2) *
            Real.exp (-(lam * dt)) := by
    field_simp [ne_of_gt hlam]
    ring
  rw [hrearrange]
  have hcoeff : energy - defect ^ 2 / lam ^ 2 ≤ 0 := sub_nonpos.mpr hle
  have hmul := mul_nonpos_of_nonpos_of_nonneg hcoeff hexp0
  calc
    defect ^ 2 / lam ^ 2 +
        (energy - defect ^ 2 / lam ^ 2) * Real.exp (-(lam * dt)) ≤
      defect ^ 2 / lam ^ 2 + 0 := by
        simpa only [add_comm] using
          add_le_add_right hmul (defect ^ 2 / lam ^ 2)
    _ = defect ^ 2 / lam ^ 2 := add_zero _

/-- Below equilibrium, simply ignoring contraction gives a second rational
upper bound.  The concrete audit takes the minimum of this and the preceding
equilibrium barrier. -/
theorem gronwallBound_neg_le_linear_step
    {energy lam defect dt : ℝ}
    (hlam : 0 < lam) (_hdefect : 0 ≤ defect) (hdt : 0 ≤ dt)
    (henergy : 0 ≤ energy)
    (hle : energy ≤ defect ^ 2 / lam ^ 2) :
    gronwallBound energy (-lam) (defect ^ 2 / lam) dt ≤
      energy + (defect ^ 2 / lam) * dt := by
  have hlam0 : -lam ≠ 0 := neg_ne_zero.mpr (ne_of_gt hlam)
  have hone : 1 - lam * dt ≤ Real.exp (-(lam * dt)) :=
    Real.one_sub_le_exp_neg _
  rw [gronwallBound_of_K_ne_0 hlam0]
  change energy * Real.exp (-lam * dt) +
      (defect ^ 2 / lam) / -lam * (Real.exp (-lam * dt) - 1) ≤ _
  have hrearrange :
      energy * Real.exp (-lam * dt) +
          (defect ^ 2 / lam) / -lam *
            (Real.exp (-lam * dt) - 1) =
        energy + (defect ^ 2 / lam ^ 2 - energy) *
          (1 - Real.exp (-(lam * dt))) := by
    field_simp [ne_of_gt hlam]
    ring
  rw [hrearrange]
  have hcoeff : 0 ≤ defect ^ 2 / lam ^ 2 - energy := sub_nonneg.mpr hle
  have hdiff : 1 - Real.exp (-(lam * dt)) ≤ lam * dt := by linarith
  have hscaled := mul_le_mul_of_nonneg_left hdiff hcoeff
  have htarget :
      (defect ^ 2 / lam ^ 2 - energy) * (lam * dt) ≤
        (defect ^ 2 / lam) * dt := by
    have hdrop : defect ^ 2 / lam ^ 2 - energy ≤ defect ^ 2 / lam ^ 2 := by
      linarith
    calc
      (defect ^ 2 / lam ^ 2 - energy) * (lam * dt) ≤
          (defect ^ 2 / lam ^ 2) * (lam * dt) := by
        gcongr
      _ = (defect ^ 2 / lam) * dt := by
        field_simp [ne_of_gt hlam]
  nlinarith

end BryantVerification
