import BryantVerification.Geometry

/-!
# A first integral and elementary phase bounds for the Bryant ODE

This file isolates a rational first integral of `familyResidual`.  Its
derivative is a rational multiple of the residual, so the identity is useful
both for exact solutions and for certified trajectory segments.
-/

namespace BryantVerification

/-- The normalized rational first integral of the Bryant equation. -/
noncomputable def bryantFirstIntegral (n ξ h p : ℝ) : ℝ :=
  (n - 1) / (n - 2) ^ 2 *
      (-2 * p + (n - 2) * (1 - h) / ξ) +
    ((n - 2) * (1 - h) - ξ * p) ^ 2 /
      ((n - 2) ^ 2 * ξ * h)

/-- Differentiating the first integral produces exactly the Bryant residual. -/
theorem bryantFirstIntegral_hasDerivAt
    {n ξ : ℝ} {h p : ℝ → ℝ} {q : ℝ}
    (hn2 : n ≠ 2) (hξ : ξ ≠ 0) (hh : h ξ ≠ 0)
    (hhp : HasDerivAt h (p ξ) ξ)
    (hpq : HasDerivAt p q ξ) :
    HasDerivAt (fun x ↦ bryantFirstIntegral n x (h x) (p x))
      (((ξ * p ξ - h ξ - (n - 2)) /
          ((h ξ) ^ 2 * (n - 2) ^ 2 * ξ ^ 2)) *
        familyResidual n ξ (h ξ) (p ξ) q) ξ := by
  unfold bryantFirstIntegral
  have hone : HasDerivAt (fun x ↦ 1 - h x) (-p ξ) ξ := by
    simpa using! (hasDerivAt_const ξ (1 : ℝ)).sub hhp
  have hxmul : HasDerivAt (fun x ↦ x * p x) (p ξ + ξ * q) ξ := by
    simpa using! (hasDerivAt_id ξ).mul hpq
  have hlinear :
      HasDerivAt
        (fun x ↦ -2 * p x + (n - 2) * (1 - h x) / x)
        ((-2) * q +
          (((n - 2) * (-p ξ)) * ξ - (n - 2) * (1 - h ξ)) /
            ξ ^ 2) ξ := by
    simpa using! (hpq.const_mul (-2)).add
      ((hone.const_mul (n - 2)).div (hasDerivAt_id ξ) hξ)
  have hnumerator :
      HasDerivAt
        (fun x ↦ (n - 2) * (1 - h x) - x * p x)
        ((n - 2) * (-p ξ) - (p ξ + ξ * q)) ξ := by
    exact (hone.const_mul (n - 2)).sub hxmul
  have hdenominator :
      HasDerivAt (fun x ↦ (n - 2) ^ 2 * x * h x)
        ((n - 2) ^ 2 * (h ξ + ξ * p ξ)) ξ := by
    have hd := ((hasDerivAt_const ξ ((n - 2) ^ 2)).mul
      (hasDerivAt_id ξ)).mul hhp
    apply hd.congr_deriv
    change
      (0 * ξ + (n - 2) ^ 2 * 1) * h ξ +
          ((n - 2) ^ 2 * ξ) * p ξ =
        (n - 2) ^ 2 * (h ξ + ξ * p ξ)
    ring
  have hdenominator_ne : (n - 2) ^ 2 * ξ * h ξ ≠ 0 := by
    have hm : n - 2 ≠ 0 := sub_ne_zero.mpr hn2
    positivity
  have hfirst := hlinear.const_mul ((n - 1) / (n - 2) ^ 2)
  have hsecond := (hnumerator.pow 2).div hdenominator hdenominator_ne
  apply (hfirst.add hsecond).congr_deriv
  simp only [Pi.pow_apply]
  unfold familyResidual
  field_simp [hn2, hξ, hh]
  ring

/-- On a solution of the Bryant equation the derivative of the first integral
is zero at every nonsingular point. -/
theorem bryantFirstIntegral_hasDerivAt_zero
    {n ξ : ℝ} {h p : ℝ → ℝ} {q : ℝ}
    (hn2 : n ≠ 2) (hξ : ξ ≠ 0) (hh : h ξ ≠ 0)
    (hhp : HasDerivAt h (p ξ) ξ)
    (hpq : HasDerivAt p q ξ)
    (hres : familyResidual n ξ (h ξ) (p ξ) q = 0) :
    HasDerivAt (fun x ↦ bryantFirstIntegral n x (h x) (p x)) 0 ξ := by
  convert bryantFirstIntegral_hasDerivAt hn2 hξ hh hhp hpq using 1
  rw [hres, mul_zero]

/-- The first integral is constant on every nonsingular connected solution
interval. -/
theorem bryantFirstIntegral_eq_on_Ioo
    {a b n : ℝ} {h p q : ℝ → ℝ}
    (hn2 : n ≠ 2)
    (hξ : ∀ x ∈ Set.Ioo a b, x ≠ 0)
    (hh : ∀ x ∈ Set.Ioo a b, h x ≠ 0)
    (hhp : ∀ x ∈ Set.Ioo a b, HasDerivAt h (p x) x)
    (hpq : ∀ x ∈ Set.Ioo a b, HasDerivAt p (q x) x)
    (hres : ∀ x ∈ Set.Ioo a b,
      familyResidual n x (h x) (p x) (q x) = 0)
    {x y : ℝ} (hx : x ∈ Set.Ioo a b) (hy : y ∈ Set.Ioo a b) :
    bryantFirstIntegral n x (h x) (p x) =
      bryantFirstIntegral n y (h y) (p y) := by
  let F : ℝ → ℝ := fun z ↦ bryantFirstIntegral n z (h z) (p z)
  have hFderiv : ∀ z ∈ Set.Ioo a b, HasDerivAt F 0 z := by
    intro z hz
    exact bryantFirstIntegral_hasDerivAt_zero hn2 (hξ z hz) (hh z hz)
      (hhp z hz) (hpq z hz) (hres z hz)
  have hFdiff : DifferentiableOn ℝ F (Set.Ioo a b) := by
    intro z hz
    exact (hFderiv z hz).differentiableAt.differentiableWithinAt
  have hFzero : Set.EqOn (deriv F) 0 (Set.Ioo a b) := by
    intro z hz
    exact (hFderiv z hz).deriv
  exact isOpen_Ioo.is_const_of_deriv_eq_zero isPreconnected_Ioo
    hFdiff hFzero hx hy

/-- A value of one at one point propagates across the whole nonsingular
solution interval. -/
theorem bryantFirstIntegral_one_on_Ioo
    {a b n x₀ : ℝ} {h p q : ℝ → ℝ}
    (hn2 : n ≠ 2)
    (hξ : ∀ x ∈ Set.Ioo a b, x ≠ 0)
    (hh : ∀ x ∈ Set.Ioo a b, h x ≠ 0)
    (hhp : ∀ x ∈ Set.Ioo a b, HasDerivAt h (p x) x)
    (hpq : ∀ x ∈ Set.Ioo a b, HasDerivAt p (q x) x)
    (hres : ∀ x ∈ Set.Ioo a b,
      familyResidual n x (h x) (p x) (q x) = 0)
    (hx₀ : x₀ ∈ Set.Ioo a b)
    (hI₀ : bryantFirstIntegral n x₀ (h x₀) (p x₀) = 1) :
    ∀ x ∈ Set.Ioo a b, bryantFirstIntegral n x (h x) (p x) = 1 := by
  intro x hx
  rw [bryantFirstIntegral_eq_on_Ioo hn2 hξ hh hhp hpq hres hx hx₀]
  exact hI₀

@[simp] theorem bryantFirstIntegral_flat (n ξ : ℝ) :
    bryantFirstIntegral n ξ 1 0 = 0 := by
  simp [bryantFirstIntegral]

/-- The unit level set admits a denominator-free quadratic description. -/
theorem bryantFirstIntegral_one_quadraticIdentity
    {n ξ h p : ℝ}
    (hn : 3 ≤ n) (hξ : 0 < ξ) (hh : 0 < h)
    (hI : bryantFirstIntegral n ξ h p = 1) :
    (-ξ * p + (n - 2) + h) ^ 2 =
      h * ((n - 1) * h + (n - 2) ^ 2 * ξ +
        (n - 2) ^ 2 + (n - 2)) := by
  have hn2 : n - 2 ≠ 0 := by linarith
  have hξ0 : ξ ≠ 0 := ne_of_gt hξ
  have hh0 : h ≠ 0 := ne_of_gt hh
  rw [bryantFirstIntegral] at hI
  field_simp [hn2, hξ0, hh0] at hI
  nlinarith

/-- The square term in the first integral is at most one on the unit level
set, provided the other summand has the phase-region sign. -/
theorem bryantFirstIntegral_one_squareBound
    {n ξ h p : ℝ}
    (hn : 3 ≤ n) (hξ : 0 < ξ) (hh : 0 < h)
    (hh1 : h ≤ 1) (hp : p ≤ 0)
    (hI : bryantFirstIntegral n ξ h p = 1) :
    ((n - 2) * (1 - h) - ξ * p) ^ 2 ≤
      (n - 2) ^ 2 * ξ * h := by
  have hm : 0 < n - 2 := by linarith
  have hn1 : 0 < n - 1 := by linarith
  have hm2 : 0 < (n - 2) ^ 2 := sq_pos_of_pos hm
  have hden : 0 < (n - 2) ^ 2 * ξ * h := by positivity
  have hlin : 0 ≤ -2 * p + (n - 2) * (1 - h) / ξ := by
    have hp0 : 0 ≤ -2 * p := by linarith
    have hratio : 0 ≤ (n - 2) * (1 - h) / ξ := by positivity
    linarith
  have hfirst :
      0 ≤ (n - 1) / (n - 2) ^ 2 *
        (-2 * p + (n - 2) * (1 - h) / ξ) := by
    positivity
  have hsquare :
      ((n - 2) * (1 - h) - ξ * p) ^ 2 /
          ((n - 2) ^ 2 * ξ * h) ≤ 1 := by
    rw [bryantFirstIntegral] at hI
    linarith
  exact (div_le_one hden).mp hsquare

/-- A dimension-independent consequence of the square bound.  It is the
strong quadratic form of the finite-distance nonvanishing estimate. -/
theorem bryantFirstIntegral_one_hQuadraticBound
    {n ξ h p : ℝ}
    (hn : 3 ≤ n) (hξ : 0 < ξ) (hh : 0 < h)
    (hh1 : h ≤ 1) (hp : p ≤ 0)
    (hI : bryantFirstIntegral n ξ h p = 1) :
    (1 - h) ^ 2 ≤ ξ * h := by
  have hm : 0 < n - 2 := by linarith
  have hm2 : 0 < (n - 2) ^ 2 := sq_pos_of_pos hm
  have hsquare := bryantFirstIntegral_one_squareBound hn hξ hh hh1 hp hI
  have hbase : 0 ≤ (n - 2) * (1 - h) := by positivity
  have hextra : 0 ≤ -ξ * p := by
    exact mul_nonneg_of_nonpos_of_nonpos (by linarith) hp
  have hmono :
      ((n - 2) * (1 - h)) ^ 2 ≤
        ((n - 2) * (1 - h) - ξ * p) ^ 2 := by
    nlinarith
  nlinarith

/-- The non-square summand itself is bounded by the unit level.  Unlike the
phase-box bounds below, this estimate needs no sign assumption on `p`. -/
theorem bryantFirstIntegral_one_linearBound
    {n ξ h p : ℝ}
    (hn : 3 ≤ n) (hξ : 0 < ξ) (hh : 0 < h)
    (hI : bryantFirstIntegral n ξ h p = 1) :
    -2 * p + (n - 2) * (1 - h) / ξ ≤
      (n - 2) ^ 2 / (n - 1) := by
  have hn1 : 0 < n - 1 := by linarith
  have hm : 0 < n - 2 := by linarith
  have hm2 : 0 < (n - 2) ^ 2 := sq_pos_of_pos hm
  have hden : 0 < (n - 2) ^ 2 * ξ * h := by positivity
  have hsecond :
      0 ≤ ((n - 2) * (1 - h) - ξ * p) ^ 2 /
        ((n - 2) ^ 2 * ξ * h) := by positivity
  have hfirst :
      (n - 1) / (n - 2) ^ 2 *
          (-2 * p + (n - 2) * (1 - h) / ξ) ≤ 1 := by
    rw [bryantFirstIntegral] at hI
    linarith
  have hscaled :
      (n - 1) * (-2 * p + (n - 2) * (1 - h) / ξ) ≤
        (n - 2) ^ 2 := by
    have hdiv :
        (n - 1) * (-2 * p + (n - 2) * (1 - h) / ξ) /
            (n - 2) ^ 2 ≤ 1 := by
      calc
        (n - 1) * (-2 * p + (n - 2) * (1 - h) / ξ) /
              (n - 2) ^ 2 =
            (n - 1) / (n - 2) ^ 2 *
              (-2 * p + (n - 2) * (1 - h) / ξ) := by ring
        _ ≤ 1 := hfirst
    have := (div_le_iff₀ hm2).mp hdiv
    simpa using this
  exact (le_div_iff₀ hn1).2 (by simpa [mul_comm] using hscaled)

/-- The square term also controls the scale-sensitive slope.  In particular,
if `h ≤ 1`, this implies `p = O(ξ⁻¹/²)` without any tail ansatz. -/
theorem bryantFirstIntegral_one_slopeSquareBound
    {n ξ h p : ℝ}
    (hn : 3 ≤ n) (hξ : 0 < ξ) (hh : 0 < h)
    (hh1 : h ≤ 1) (hp : p ≤ 0)
    (hI : bryantFirstIntegral n ξ h p = 1) :
    ξ * p ^ 2 ≤ (n - 2) ^ 2 * h := by
  have hsquare := bryantFirstIntegral_one_squareBound hn hξ hh hh1 hp hI
  have hbase : 0 ≤ (n - 2) * (1 - h) := by
    exact mul_nonneg (by linarith) (by linarith)
  have hslope : 0 ≤ -ξ * p := by
    exact mul_nonneg_of_nonpos_of_nonpos (by linarith) hp
  have hmono :
      (-ξ * p) ^ 2 ≤ ((n - 2) * (1 - h) - ξ * p) ^ 2 := by
    nlinarith
  apply le_of_mul_le_mul_left ?_ hξ
  calc
    ξ * (ξ * p ^ 2) = (-ξ * p) ^ 2 := by ring
    _ ≤ ((n - 2) * (1 - h) - ξ * p) ^ 2 := hmono
    _ ≤ (n - 2) ^ 2 * ξ * h := hsquare
    _ = ξ * ((n - 2) ^ 2 * h) := by ring

/-- The first integral gives a uniform lower bound for the decreasing slope. -/
theorem bryantFirstIntegral_one_slopeLowerBound
    {n ξ h p : ℝ}
    (hn : 3 ≤ n) (hξ : 0 < ξ) (hh : 0 < h)
    (hh1 : h ≤ 1)
    (hI : bryantFirstIntegral n ξ h p = 1) :
    -((n - 2) ^ 2) / (2 * (n - 1)) ≤ p := by
  have hm : 0 < n - 2 := by linarith
  have hn1 : 0 < n - 1 := by linarith
  have hm2 : 0 < (n - 2) ^ 2 := sq_pos_of_pos hm
  have hden : 0 < (n - 2) ^ 2 * ξ * h := by positivity
  have hsecond :
      0 ≤ ((n - 2) * (1 - h) - ξ * p) ^ 2 /
        ((n - 2) ^ 2 * ξ * h) := by positivity
  have hfirst :
      (n - 1) / (n - 2) ^ 2 *
          (-2 * p + (n - 2) * (1 - h) / ξ) ≤ 1 := by
    rw [bryantFirstIntegral] at hI
    linarith
  have hscaled :
      (n - 1) * (-2 * p + (n - 2) * (1 - h) / ξ) ≤
        (n - 2) ^ 2 := by
    have := (div_le_iff₀ hm2).mp (show
      (n - 1) * (-2 * p + (n - 2) * (1 - h) / ξ) /
          (n - 2) ^ 2 ≤ 1 by
        calc
          (n - 1) * (-2 * p + (n - 2) * (1 - h) / ξ) /
                (n - 2) ^ 2 =
              (n - 1) / (n - 2) ^ 2 *
                (-2 * p + (n - 2) * (1 - h) / ξ) := by ring
          _ ≤ 1 := hfirst)
    simpa using this
  have hnonneg : 0 ≤ (n - 2) * (1 - h) / ξ := by positivity
  have hpraw : (n - 1) * (-2 * p) ≤ (n - 2) ^ 2 := by
    nlinarith
  apply (div_le_iff₀ (by positivity : 0 < 2 * (n - 1))).2
  nlinarith

/-- On the physical phase region, the unit first integral prevents `h` from
approaching zero at a finite positive value of `ξ`. -/
theorem bryantFirstIntegral_one_hLowerBound
    {n ξ h p : ℝ}
    (hn : 3 ≤ n) (hξ : 0 < ξ) (hh : 0 < h)
    (hh1 : h ≤ 1) (hp : p ≤ 0)
    (hI : bryantFirstIntegral n ξ h p = 1) :
    1 / (ξ + 2) ≤ h := by
  have hbasic := bryantFirstIntegral_one_hQuadraticBound hn hξ hh hh1 hp hI
  have hprod : 1 ≤ (ξ + 2) * h := by
    nlinarith [sq_nonneg h]
  exact (div_le_iff₀ (by linarith : 0 < ξ + 2)).2 (by nlinarith)

/-- The slope is bounded in absolute value throughout the physical phase
region. -/
theorem bryantFirstIntegral_one_slopeAbsBound
    {n ξ h p : ℝ}
    (hn : 3 ≤ n) (hξ : 0 < ξ) (hh : 0 < h)
    (hh1 : h ≤ 1) (hp : p ≤ 0)
    (hI : bryantFirstIntegral n ξ h p = 1) :
    |p| ≤ (n - 2) ^ 2 / (2 * (n - 1)) := by
  have hlower := bryantFirstIntegral_one_slopeLowerBound hn hξ hh hh1 hI
  have hlower' :
      -((n - 2) ^ 2 / (2 * (n - 1))) ≤ p := by
    simpa only [neg_div] using hlower
  rw [abs_of_nonpos hp]
  linarith

/-- A compact collection of phase bounds supplied by the unit first
integral. -/
theorem bryantFirstIntegral_one_phaseBounds
    {n ξ h p : ℝ}
    (hn : 3 ≤ n) (hξ : 0 < ξ) (hh : 0 < h)
    (hh1 : h ≤ 1) (hp : p ≤ 0)
    (hI : bryantFirstIntegral n ξ h p = 1) :
    1 / (ξ + 2) ≤ h ∧
      -((n - 2) ^ 2) / (2 * (n - 1)) ≤ p ∧ p ≤ 0 := by
  exact ⟨bryantFirstIntegral_one_hLowerBound hn hξ hh hh1 hp hI,
    bryantFirstIntegral_one_slopeLowerBound hn hξ hh hh1 hI, hp⟩

/-- The same nonvanishing estimate, made uniform on a bounded interval. -/
theorem bryantFirstIntegral_one_finiteHorizonLowerBound
    {n ξ T h p : ℝ}
    (hn : 3 ≤ n) (hξ : 0 < ξ) (hξT : ξ ≤ T)
    (hh : 0 < h) (hh1 : h ≤ 1) (hp : p ≤ 0)
    (hI : bryantFirstIntegral n ξ h p = 1) :
    1 / (T + 2) ≤ h := by
  have hT : 0 < T + 2 := by linarith
  have hlocal := bryantFirstIntegral_one_hLowerBound hn hξ hh hh1 hp hI
  have hden : ξ + 2 ≤ T + 2 := by linarith
  have hrecip : 1 / (T + 2) ≤ 1 / (ξ + 2) := by
    exact one_div_le_one_div_of_le (by linarith) hden
  exact hrecip.trans hlocal

/-- A closed phase-space box on every positive finite horizon.  This is the
form used by standard maximal-ODE continuation criteria. -/
theorem bryantFirstIntegral_one_finiteHorizonBox
    {n ξ T h p : ℝ}
    (hn : 3 ≤ n) (hξ : 0 < ξ) (hξT : ξ ≤ T)
    (hh : 0 < h) (hh1 : h ≤ 1) (hp : p ≤ 0)
    (hI : bryantFirstIntegral n ξ h p = 1) :
    1 / (T + 2) ≤ h ∧ h ≤ 1 ∧
      |p| ≤ (n - 2) ^ 2 / (2 * (n - 1)) := by
  exact ⟨bryantFirstIntegral_one_finiteHorizonLowerBound
      hn hξ hξT hh hh1 hp hI,
    hh1, bryantFirstIntegral_one_slopeAbsBound hn hξ hh hh1 hp hI⟩

/-- At a stationary slope strictly below the upper barrier, the ODE points
strictly back into the region `p < 0`. -/
theorem familyResidual_stationarySlope_deriv_negative
    {n ξ h q : ℝ}
    (hn : 3 ≤ n) (hξ : 0 < ξ) (hh : 0 < h) (hh1 : h < 1)
    (hres : familyResidual n ξ h 0 q = 0) :
    q < 0 := by
  have hcoefficient : 0 < 2 * ξ ^ 2 * h := by positivity
  have hright : (n - 2) * h * (h - 1) < 0 := by
    exact mul_neg_of_pos_of_neg (mul_pos (by linarith) hh) (by linarith)
  simp [familyResidual] at hres
  nlinarith

/-- The local contradiction needed at a hypothetical first crossing of the
slope barrier. -/
theorem familyResidual_slopeFirstCrossing_forbidden
    {n ξ h q : ℝ}
    (hn : 3 ≤ n) (hξ : 0 < ξ) (hh : 0 < h) (hh1 : h < 1)
    (hres : familyResidual n ξ h 0 q = 0) (hq : 0 ≤ q) :
    False := by
  have := familyResidual_stationarySlope_deriv_negative hn hξ hh hh1 hres
  linarith

/-- On the unit level set, the upper `h` barrier cannot be met with zero
slope.  This closes the other boundary case in a first-crossing argument. -/
theorem bryantFirstIntegral_hFirstCrossing_forbidden
    {n ξ h p : ℝ}
    (hI : bryantFirstIntegral n ξ h p = 1)
    (hhit : h = 1) (hpLeft : p ≤ 0) (hpCrossing : 0 ≤ p) :
    False := by
  have hpzero : p = 0 := le_antisymm hpLeft hpCrossing
  subst h
  subst p
  simp at hI

end BryantVerification
