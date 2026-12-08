import BryantVerification.BryantTailAsymptotics
import BryantVerification.Asymptotics

/-!
# Higher-order Poincare control on the Bryant tail

This module isolates a quantitative stable-ODE bootstrap and applies the
algebraic tail equation to the first coefficients beyond `ξ h ξ → 1`.
-/

namespace BryantVerification

open Filter Set Asymptotics
open scoped Topology

set_option maxHeartbeats 1200000

/-! ## A reusable stable dyadic bootstrap -/

/-- A stable scalar energy with forcing `D / x^k` inherits the same inverse
power decay.  The proof applies the finite-interval Gronwall estimate on the
dyadic interval `[x/2,x]`; the initial transient is exponentially small. -/
theorem stableEnergy_eventually_invPow
    {w wd : ℝ → ℝ} {lam D : ℝ} (k : ℕ)
    (hlam : 0 < lam) (hD : 0 ≤ D)
    (hw0 : Tendsto w atTop (nhds 0))
    (hwNonneg : ∀ᶠ x : ℝ in atTop, 0 ≤ w x)
    (hwd : ∀ᶠ x : ℝ in atTop, HasDerivAt w (wd x) x)
    (hstable : ∀ᶠ x : ℝ in atTop,
      wd x ≤ -lam * w x + D / x ^ k) :
    ∃ M > 0, ∀ᶠ x : ℝ in atTop, w x ≤ M / x ^ k := by
  have hwSmall : ∀ᶠ x : ℝ in atTop, w x ≤ 1 := by
    have he := (Metric.tendsto_nhds.1 hw0) 1 (by norm_num)
    filter_upwards [he] with x hx
    rw [Real.dist_eq, sub_zero] at hx
    exact (le_abs_self (w x)).trans hx.le
  have hbase : ∀ᶠ x : ℝ in atTop,
      1 ≤ x ∧ 0 ≤ w x ∧ w x ≤ 1 ∧
        HasDerivAt w (wd x) x ∧
        wd x ≤ -lam * w x + D / x ^ k := by
    filter_upwards [eventually_ge_atTop (1 : ℝ), hwNonneg, hwSmall, hwd,
      hstable] with x hx hw0' hw1' hderiv hineq
    exact ⟨hx, hw0', hw1', hderiv, hineq⟩
  rcases eventually_atTop.1 hbase with ⟨X, hX⟩
  have hX1 : 1 ≤ X := (hX X le_rfl).1
  let M : ℝ := 1 + D * (2 : ℝ) ^ k / lam
  have hM : 0 < M := by
    dsimp [M]
    positivity
  have hexp0 : Tendsto
      (fun x : ℝ ↦ x ^ k * Real.exp (-(lam / 2) * x))
      atTop (nhds 0) := by
    simpa [Real.rpow_natCast] using
      tendsto_rpow_mul_exp_neg_mul_atTop_nhds_zero
        (k : ℝ) (lam / 2) (half_pos hlam)
  have hexpSmall : ∀ᶠ x : ℝ in atTop,
      x ^ k * Real.exp (-(lam / 2) * x) < 1 :=
    (tendsto_order.1 hexp0).2 1 (by norm_num)
  refine ⟨M, hM, ?_⟩
  filter_upwards [eventually_ge_atTop (2 * X), hexpSmall] with x hxX hexp
  have hx : 0 < x := by linarith [hX1]
  have hxhalfX : X ≤ x / 2 := by linarith
  have hxpow : 0 < x ^ k := pow_pos hx k
  have hintervalDeriv : ∀ t ∈ Icc (x / 2) x, HasDerivAt w (wd t) t := by
    intro t ht
    exact (hX t (hxhalfX.trans ht.1)).2.2.2.1
  have hwCont : ContinuousOn w (Icc (x / 2) x) := by
    intro t ht
    exact (hintervalDeriv t ht).continuousAt.continuousWithinAt
  have hforcing : ∀ t ∈ Ico (x / 2) x,
      wd t ≤ -lam * w t + (D * (2 : ℝ) ^ k / x ^ k) := by
    intro t ht
    have htIcc : t ∈ Icc (x / 2) x := ⟨ht.1, ht.2.le⟩
    have htX : X ≤ t := hxhalfX.trans ht.1
    have htpos : 0 < t := lt_of_lt_of_le (half_pos hx) ht.1
    have hraw := (hX t htX).2.2.2.2
    have hpow : (x / 2) ^ k ≤ t ^ k := by
      exact pow_le_pow_left₀ (by positivity) ht.1 k
    have hinv : 1 / t ^ k ≤ 1 / (x / 2) ^ k := by
      exact one_div_le_one_div_of_le (pow_pos (half_pos hx) k) hpow
    have hscaled : D / t ^ k ≤ D / (x / 2) ^ k := by
      simpa [div_eq_mul_inv] using mul_le_mul_of_nonneg_left hinv hD
    have hrewrite : D / (x / 2) ^ k = D * (2 : ℝ) ^ k / x ^ k := by
      rw [div_pow]
      field_simp [ne_of_gt hx]
    rw [hrewrite] at hscaled
    linarith
  have hliminf : ∀ t ∈ Ico (x / 2) x, ∀ r, wd t < r →
      ∃ᶠ z in 𝓝[>] t, (z - t)⁻¹ * (w z - w t) < r := by
    intro t ht r hr
    exact (hintervalDeriv t ⟨ht.1, ht.2.le⟩).hasDerivWithinAt
      |>.liminf_right_slope_le hr
  have hinit : w (x / 2) ≤ 1 :=
    (hX (x / 2) hxhalfX).2.2.1
  have hG := le_gronwallBound_of_liminf_deriv_right_le
    hwCont hliminf hinit hforcing x ⟨by linarith, le_rfl⟩
  rw [gronwallBound_of_K_ne_0
    (neg_ne_zero.mpr (ne_of_gt hlam))] at hG
  let q : ℝ := Real.exp (-lam * (x - x / 2))
  have hq0 : 0 ≤ q := (Real.exp_pos _).le
  have hq1 : q ≤ 1 := by
    dsimp [q]
    exact Real.exp_le_one_iff.mpr (by nlinarith)
  have hqexp : q = Real.exp (-(lam / 2) * x) := by
    dsimp [q]
    congr 1
    ring
  have hqpow : q ≤ 1 / x ^ k := by
    rw [hqexp]
    apply (le_div_iff₀ hxpow).2
    nlinarith
  have hsecond :
      (D * 2 ^ k / x ^ k) / -lam * (q - 1) =
        (D * 2 ^ k / (lam * x ^ k)) * (1 - q) := by
    field_simp [ne_of_gt hlam, ne_of_gt hx]
    ring
  change w x ≤ 1 * q +
    (D * 2 ^ k / x ^ k) / -lam * (q - 1) at hG
  rw [hsecond] at hG
  have hcoef : 0 ≤ D * 2 ^ k / (lam * x ^ k) := by positivity
  have hterm :
      (D * 2 ^ k / (lam * x ^ k)) * (1 - q) ≤
        D * 2 ^ k / (lam * x ^ k) := by
    nlinarith [mul_nonneg hcoef hq0]
  calc
    w x ≤ q + D * 2 ^ k / (lam * x ^ k) := by linarith
    _ ≤ 1 / x ^ k + D * 2 ^ k / (lam * x ^ k) := by linarith
    _ = M / x ^ k := by
      dsimp [M]
      field_simp [ne_of_gt hlam, ne_of_gt hx]

/-! ## Exact linearization of the physical tail drift -/

/-- Radicand in the positive-root representation of the scale drift. -/
def tailScaleRadicand (n y h : ℝ) : ℝ :=
  (n - 2) ^ 2 * y + (n - 1) * h * (h + (n - 2))

/-- Exact scalar drift of `y = ξ h` on the physical unit-level branch. -/
noncomputable def tailScaleDrift (n y h : ℝ) : ℝ :=
  (n - 2) + 2 * h - Real.sqrt (tailScaleRadicand n y h)

/-- Quadratic remainder after linearizing the exact scale drift at
`(y,h)=(1,0)`.  Its explicit rationalized form avoids any appeal to a
non-formal Taylor expansion of `sqrt`. -/
noncomputable def tailScaleDriftRemainder (n y h : ℝ) : ℝ :=
  let m := n - 2
  let d := m ^ 2 * (y - 1) + (n - 1) * m * h + (n - 1) * h ^ 2
  let s := Real.sqrt (tailScaleRadicand n y h)
  (-(n - 1) * h ^ 2 / (2 * m) +
    d ^ 2 / (2 * m * (s + m) ^ 2))

/-- Exact first-order Taylor formula for the physical square-root drift. -/
theorem tailScaleDrift_eq_linear_add_remainder
    {n y h : ℝ} (hn : 3 ≤ n) (hy : 0 ≤ y) (hh : 0 ≤ h) :
    tailScaleDrift n y h =
      -((n - 2) / 2) * (y - 1) + ((5 - n) / 2) * h +
        tailScaleDriftRemainder n y h := by
  let m := n - 2
  let d := m ^ 2 * (y - 1) + (n - 1) * m * h + (n - 1) * h ^ 2
  let rad := tailScaleRadicand n y h
  let s := Real.sqrt rad
  have hm : 0 < m := by dsimp [m]; linarith
  have hn1 : 0 ≤ n - 1 := by linarith
  have hrad : 0 ≤ rad := by
    dsimp [rad, tailScaleRadicand, m]
    positivity
  have hs0 : 0 ≤ s := by dsimp [s]; exact Real.sqrt_nonneg _
  have hs2 : s ^ 2 = rad := by
    dsimp [s]
    exact Real.sq_sqrt hrad
  have hradd : rad = m ^ 2 + d := by
    dsimp [rad, d, tailScaleRadicand, m]
    ring
  have hdfactor : d = (s - m) * (s + m) := by
    nlinarith
  have hsp : s + m ≠ 0 := ne_of_gt (add_pos_of_nonneg_of_pos hs0 hm)
  have hddiv : d / (s + m) = s - m :=
    (div_eq_iff hsp).2 hdfactor
  have hterm : d ^ 2 / (2 * m * (s + m) ^ 2) =
      (s - m) ^ 2 / (2 * m) := by
    rw [show d ^ 2 / (2 * m * (s + m) ^ 2) =
      (d / (s + m)) ^ 2 / (2 * m) by
        field_simp [ne_of_gt hm, hsp]]
    rw [hddiv]
  simp only [tailScaleDrift, tailScaleDriftRemainder]
  change m + 2 * h - s =
    -(m / 2) * (y - 1) + ((5 - n) / 2) * h +
      (-(n - 1) * h ^ 2 / (2 * m) +
        d ^ 2 / (2 * m * (s + m) ^ 2))
  rw [hterm]
  field_simp [ne_of_gt hm]
  dsimp [d, m] at hradd
  dsimp [rad, m] at hs2
  nlinarith [hradd, hs2]

/-- An explicit dimension-dependent constant controlling the quadratic drift
remainder on `|y-1| ≤ 1`, `0 ≤ h ≤ 1`. -/
noncomputable def tailScaleQuadraticConstant (n : ℝ) : ℝ :=
  let m := n - 2
  let M := m ^ 2 + (n - 1) * m + (n - 1)
  (n - 1) / (2 * m) + M ^ 2 / m ^ 3

theorem tailScaleQuadraticConstant_pos {n : ℝ} (hn : 3 ≤ n) :
    0 < tailScaleQuadraticConstant n := by
  dsimp [tailScaleQuadraticConstant]
  have hm : 0 < n - 2 := by linarith
  have hn1 : 0 < n - 1 := by linarith
  apply add_pos_of_pos_of_nonneg
  · exact div_pos hn1 (mul_pos (by norm_num) hm)
  · positivity

/-- The rationalized remainder is genuinely quadratic, with a completely
explicit bound uniform on a fixed neighbourhood of the limiting state. -/
theorem tailScaleDriftRemainder_bound
    {n y h : ℝ} (hn : 3 ≤ n)
    (_hy : 0 ≤ y) (_he : |y - 1| ≤ 1) (hh : 0 ≤ h) (hh1 : h ≤ 1) :
    |tailScaleDriftRemainder n y h| ≤
      tailScaleQuadraticConstant n * ((y - 1) ^ 2 + h ^ 2) := by
  let m := n - 2
  let e := y - 1
  let d := m ^ 2 * e + (n - 1) * m * h + (n - 1) * h ^ 2
  let s := Real.sqrt (tailScaleRadicand n y h)
  let M := m ^ 2 + (n - 1) * m + (n - 1)
  have hm : 0 < m := by dsimp [m]; linarith
  have hn1 : 0 ≤ n - 1 := by linarith
  have hs0 : 0 ≤ s := by dsimp [s]; exact Real.sqrt_nonneg _
  have hM : 0 ≤ M := by
    dsimp [M]
    positivity
  have hh2 : h ^ 2 ≤ h := by nlinarith
  have hdabs : |d| ≤ M * (|e| + h) := by
    calc
      |d| ≤ |m ^ 2 * e| + |(n - 1) * m * h| + |(n - 1) * h ^ 2| := by
        dsimp [d]
        linarith [abs_add_le (m ^ 2 * e + (n - 1) * m * h)
          ((n - 1) * h ^ 2), abs_add_le (m ^ 2 * e) ((n - 1) * m * h)]
      _ = m ^ 2 * |e| + (n - 1) * m * h + (n - 1) * h ^ 2 := by
        rw [abs_mul, abs_mul, abs_mul, abs_mul]
        simp only [abs_sq, abs_of_pos hm, abs_of_nonneg hn1,
          abs_of_nonneg hh]
      _ ≤ M * (|e| + h) := by
        have he0 : 0 ≤ |e| := abs_nonneg e
        dsimp [M]
        nlinarith [sq_nonneg m]
  have hd2 : d ^ 2 ≤ 2 * M ^ 2 * (e ^ 2 + h ^ 2) := by
    have hsq : d ^ 2 ≤ (M * (|e| + h)) ^ 2 := by
      rw [show d ^ 2 = |d| ^ 2 by rw [sq_abs]]
      exact (sq_le_sq₀ (abs_nonneg d)
        (mul_nonneg hM (add_nonneg (abs_nonneg e) hh))).2 hdabs
    have hsum : (|e| + h) ^ 2 ≤ 2 * (e ^ 2 + h ^ 2) := by
      rw [show e ^ 2 = |e| ^ 2 by rw [sq_abs]]
      nlinarith [sq_nonneg (|e| - h)]
    nlinarith [sq_nonneg M]
  have hsquare : m ^ 2 ≤ (s + m) ^ 2 := by
    exact (sq_le_sq₀ hm.le (add_nonneg hs0 hm.le)).2 (by linarith)
  have hdenLower : 2 * m * m ^ 2 ≤ 2 * m * (s + m) ^ 2 :=
    mul_le_mul_of_nonneg_left hsquare (by positivity)
  have hdenPos : 0 < 2 * m * m ^ 2 := by positivity
  have hfrac1 :
      d ^ 2 / (2 * m * (s + m) ^ 2) ≤ d ^ 2 / (2 * m * m ^ 2) :=
    div_le_div_of_nonneg_left (sq_nonneg d) hdenPos hdenLower
  have hfrac2 :
      d ^ 2 / (2 * m * m ^ 2) ≤
        (2 * M ^ 2 * (e ^ 2 + h ^ 2)) / (2 * m * m ^ 2) :=
    div_le_div_of_nonneg_right hd2 hdenPos.le
  have hfrac :
      d ^ 2 / (2 * m * (s + m) ^ 2) ≤
        (M ^ 2 / m ^ 3) * (e ^ 2 + h ^ 2) := by
    calc
      d ^ 2 / (2 * m * (s + m) ^ 2) ≤
          d ^ 2 / (2 * m * m ^ 2) := hfrac1
      _ ≤ (2 * M ^ 2 * (e ^ 2 + h ^ 2)) / (2 * m * m ^ 2) := hfrac2
      _ = (M ^ 2 / m ^ 3) * (e ^ 2 + h ^ 2) := by
        field_simp [ne_of_gt hm]
  have hfirst :
      |-(n - 1) * h ^ 2 / (2 * m)| = (n - 1) / (2 * m) * h ^ 2 := by
    rw [abs_div, abs_mul, abs_neg, abs_of_nonneg hn1, abs_sq,
      abs_of_pos (mul_pos (by norm_num) hm)]
    ring
  have hfracNonneg : 0 ≤ d ^ 2 / (2 * m * (s + m) ^ 2) := by positivity
  change |-(n - 1) * h ^ 2 / (2 * m) +
      d ^ 2 / (2 * m * (s + m) ^ 2)| ≤
    ((n - 1) / (2 * m) + M ^ 2 / m ^ 3) * (e ^ 2 + h ^ 2)
  calc
    |-(n - 1) * h ^ 2 / (2 * m) +
        d ^ 2 / (2 * m * (s + m) ^ 2)| ≤
      |-(n - 1) * h ^ 2 / (2 * m)| +
        |d ^ 2 / (2 * m * (s + m) ^ 2)| := abs_add_le _ _
    _ = (n - 1) / (2 * m) * h ^ 2 +
        d ^ 2 / (2 * m * (s + m) ^ 2) := by
      rw [hfirst, abs_of_nonneg hfracNonneg]
    _ ≤ (n - 1) / (2 * m) * h ^ 2 +
        (M ^ 2 / m ^ 3) * (e ^ 2 + h ^ 2) := by linarith
    _ ≤ ((n - 1) / (2 * m) + M ^ 2 / m ^ 3) *
        (e ^ 2 + h ^ 2) := by
      have hc : 0 ≤ (n - 1) / (2 * m) := by positivity
      nlinarith [sq_nonneg e]

/-! ## The first unconditional inverse-power bootstrap -/

/-- The already established qualitative limit `ξ h ξ → 1`, combined with
the exact physical drift, improves automatically to the quantitative bound
`ξ h ξ - 1 = O(ξ⁻¹)`. -/
theorem bryantFirstIntegral_one_tailScaleError_eventually_inv
    {n R : ℝ} {h p : ℝ → ℝ}
    (hn : 3 ≤ n) (hR : 0 < R)
    (hh : ∀ ξ, R ≤ ξ → 0 < h ξ)
    (hh1 : ∀ ξ, R ≤ ξ → h ξ ≤ 1)
    (hp : ∀ ξ, R ≤ ξ → p ξ ≤ 0)
    (hI : ∀ ξ, R ≤ ξ → bryantFirstIntegral n ξ (h ξ) (p ξ) = 1)
    (hhp : ∀ ξ, R ≤ ξ → HasDerivAt h (p ξ) ξ) :
    ∃ K > 0, ∀ᶠ ξ : ℝ in atTop,
      |ξ * h ξ - 1| ≤ K / ξ := by
  let m := n - 2
  let lam := m / 2
  let b := (5 - n) / 2
  let C := tailScaleQuadraticConstant n
  let y : ℝ → ℝ := fun ξ ↦ ξ * h ξ
  let e : ℝ → ℝ := fun ξ ↦ y ξ - 1
  let ed : ℝ → ℝ := fun ξ ↦ tailScaleDrift n (y ξ) (h ξ)
  let w : ℝ → ℝ := fun ξ ↦ (e ξ) ^ 2
  let wd : ℝ → ℝ := fun ξ ↦ 2 * e ξ * ed ξ
  have hm : 0 < m := by dsimp [m]; linarith
  have hlam : 0 < lam := by dsimp [lam]; positivity
  have hC : 0 < C := tailScaleQuadraticConstant_pos hn
  have hy1 :=
    bryantFirstIntegral_one_tailScale_tendsto_one_of_physicalDerivative
      hn hR hh hh1 hp hI hhp
  have he0 : Tendsto e atTop (nhds 0) := by
    simpa [e, y] using hy1.sub_const 1
  have hw0 : Tendsto w atTop (nhds 0) := by
    simpa [w] using he0.pow 2
  let eta : ℝ := min 1 (lam / (4 * C))
  have heta : 0 < eta := by
    dsimp [eta]
    exact lt_min one_pos (div_pos hlam (mul_pos (by norm_num) hC))
  have heSmall : ∀ᶠ ξ : ℝ in atTop, |e ξ| ≤ eta := by
    have heclose := (Metric.tendsto_nhds.1 he0) eta heta
    filter_upwards [heclose] with ξ hξ
    simpa [Real.dist_eq] using hξ.le
  have hRtop : ∀ᶠ ξ : ℝ in atTop, R ≤ ξ := eventually_ge_atTop R
  have hxpos : ∀ᶠ ξ : ℝ in atTop, 0 < ξ := eventually_gt_atTop 0
  have hwdDeriv : ∀ᶠ ξ : ℝ in atTop, HasDerivAt w (wd ξ) ξ := by
    filter_upwards [hRtop] with ξ hξR
    have hyDeriv := bryantFirstIntegral_one_tailScale_hasDerivAt
      hn (hR.trans_le hξR) (hh ξ hξR) (hp ξ hξR)
        (hI ξ hξR) (hhp ξ hξR)
    have heDeriv : HasDerivAt e (ed ξ) ξ := by
      simpa [e, y, ed, tailScaleDrift, tailScaleRadicand] using
        hyDeriv.sub_const 1
    have hwDeriv' : HasDerivAt (fun t : ℝ ↦ e t * e t)
        (ed ξ * e ξ + e ξ * ed ξ) ξ := heDeriv.mul heDeriv
    have hwDeriv'' : HasDerivAt (fun t : ℝ ↦ (e t) ^ 2)
        (2 * e ξ * ed ξ) ξ := by
      convert hwDeriv' using 1 <;> ring_nf
    exact hwDeriv''
  let D : ℝ := 4 * (2 * b ^ 2 / lam + lam / 2)
  have hD : 0 ≤ D := by
    dsimp [D]
    positivity
  have hstable : ∀ᶠ ξ : ℝ in atTop,
      wd ξ ≤ -lam * w ξ + D / ξ ^ 2 := by
    filter_upwards [hRtop, hxpos, heSmall] with ξ hξR hξ heSmall'
    have hhx := hh ξ hξR
    have hhx1 := hh1 ξ hξR
    have heta1 : eta ≤ 1 := min_le_left _ _
    have hetaC : eta ≤ lam / (4 * C) := min_le_right _ _
    have he1 : |e ξ| ≤ 1 := heSmall'.trans heta1
    have hy0 : 0 ≤ y ξ := (mul_pos hξ hhx).le
    have hy2 : y ξ ≤ 2 := by
      have := le_abs_self (e ξ)
      dsimp [e] at heSmall' he1 ⊢
      linarith
    have hhInv : h ξ ≤ 2 / ξ := by
      apply (le_div_iff₀ hξ).2
      simpa [y, mul_comm] using hy2
    have hhSq : (h ξ) ^ 2 ≤ 4 / ξ ^ 2 := by
      have hs := (sq_le_sq₀ hhx.le (by positivity)).2 hhInv
      calc
        (h ξ) ^ 2 ≤ (2 / ξ) ^ 2 := hs
        _ = 4 / ξ ^ 2 := by
          field_simp [ne_of_gt hξ]
          norm_num
    let rem := tailScaleDriftRemainder n (y ξ) (h ξ)
    have hlin := tailScaleDrift_eq_linear_add_remainder hn hy0 hhx.le
    have hedEq : ed ξ = -lam * e ξ + b * h ξ + rem := by
      simpa [ed, e, lam, b, m, rem] using hlin
    have hrem := tailScaleDriftRemainder_bound hn hy0 he1 hhx.le hhx1
    have hrem' : |rem| ≤ C * ((e ξ) ^ 2 + (h ξ) ^ 2) := by
      simpa [rem, C, e] using hrem
    have hcross :
        2 * b * e ξ * h ξ ≤
          lam / 2 * (e ξ) ^ 2 + (2 * b ^ 2 / lam) * (h ξ) ^ 2 := by
      have hs := sq_nonneg (lam * e ξ - 2 * b * h ξ)
      field_simp [ne_of_gt hlam]
      nlinarith
    have hcoef : 2 * |e ξ| * C ≤ lam / 2 := by
      have heBound : |e ξ| ≤ lam / (4 * C) := heSmall'.trans hetaC
      have hmul := (le_div_iff₀ (mul_pos (by norm_num) hC)).1 heBound
      nlinarith
    have herem0 : 2 * e ξ * rem ≤ 2 * |e ξ| * |rem| := by
      calc
        2 * e ξ * rem ≤ |2 * e ξ * rem| := le_abs_self _
        _ = 2 * |e ξ| * |rem| := by
          rw [abs_mul, abs_mul, abs_of_nonneg (by norm_num : (0 : ℝ) ≤ 2)]
    have herem1 : 2 * |e ξ| * |rem| ≤
        2 * |e ξ| * C * ((e ξ) ^ 2 + (h ξ) ^ 2) := by
      simpa [mul_assoc] using mul_le_mul_of_nonneg_left hrem'
        (mul_nonneg (by norm_num : (0 : ℝ) ≤ 2) (abs_nonneg (e ξ)))
    have herem2 : 2 * e ξ * rem ≤
        lam / 2 * ((e ξ) ^ 2 + (h ξ) ^ 2) := by
      have hsum : 0 ≤ (e ξ) ^ 2 + (h ξ) ^ 2 := by positivity
      have hcScaled := mul_le_mul_of_nonneg_right hcoef hsum
      linarith
    dsimp [wd, w]
    rw [hedEq]
    have henergy :
        2 * e ξ * (-lam * e ξ + b * h ξ + rem) =
          -2 * lam * (e ξ) ^ 2 + 2 * b * e ξ * h ξ + 2 * e ξ * rem := by
      ring
    rw [henergy]
    have hhcoef : 0 ≤ 2 * b ^ 2 / lam + lam / 2 := by positivity
    have hhD := mul_le_mul_of_nonneg_left hhSq hhcoef
    have hhD' :
        (2 * b ^ 2 / lam + lam / 2) * (h ξ) ^ 2 ≤ D / ξ ^ 2 := by
      calc
        (2 * b ^ 2 / lam + lam / 2) * (h ξ) ^ 2 ≤
            (2 * b ^ 2 / lam + lam / 2) * (4 / ξ ^ 2) := hhD
        _ = D / ξ ^ 2 := by dsimp [D]; ring
    nlinarith [hcross, herem2, hhD']
  obtain ⟨M, hM, hMbound⟩ := stableEnergy_eventually_invPow
    (w := w) (wd := wd) (lam := lam) (D := D) 2
      hlam hD hw0 (Eventually.of_forall fun ξ ↦ sq_nonneg (e ξ))
      hwdDeriv hstable
  let K : ℝ := M + 1
  have hK : 0 < K := by dsimp [K]; linarith
  refine ⟨K, hK, ?_⟩
  filter_upwards [hMbound, eventually_gt_atTop (0 : ℝ)] with ξ hwBound hξ
  have hsq : |e ξ| ^ 2 ≤ M / ξ ^ 2 := by
    simpa [w, sq_abs] using hwBound
  have hK0 : 0 ≤ K := hK.le
  have hMleK2 : M ≤ K ^ 2 := by
    dsimp [K]
    nlinarith [sq_nonneg M]
  have hrightSq : M / ξ ^ 2 ≤ (K / ξ) ^ 2 := by
    rw [div_pow]
    exact div_le_div_of_nonneg_right hMleK2 (sq_nonneg ξ)
  have habs : |e ξ| ≤ K / ξ := by
    apply (sq_le_sq₀ (abs_nonneg _) (div_nonneg hK0 hξ.le)).1
    exact hsq.trans hrightSq
  simpa [e, y] using habs

/-! ## The first Poincare coefficient with a second-order remainder -/

/-- The first non-flat tail coefficient is forced in every admissible
dimension, with a rigorous next-order bound:

`ξ h ξ = 1 + firstTailCoefficient n / ξ + O(ξ⁻²)`.

Equivalently, `h ξ = ξ⁻¹ + firstTailCoefficient n * ξ⁻² + O(ξ⁻³)`.
-/
theorem bryantFirstIntegral_one_tailFirstCorrection_eventually
    {n R : ℝ} {h p : ℝ → ℝ}
    (hn : 3 ≤ n) (hR : 0 < R)
    (hh : ∀ ξ, R ≤ ξ → 0 < h ξ)
    (hh1 : ∀ ξ, R ≤ ξ → h ξ ≤ 1)
    (hp : ∀ ξ, R ≤ ξ → p ξ ≤ 0)
    (hI : ∀ ξ, R ≤ ξ → bryantFirstIntegral n ξ (h ξ) (p ξ) = 1)
    (hhp : ∀ ξ, R ≤ ξ → HasDerivAt h (p ξ) ξ) :
    ∃ K > 0, ∀ᶠ ξ : ℝ in atTop,
      |ξ * h ξ - 1 - firstTailCoefficient n / ξ| ≤ K / ξ ^ 2 := by
  let m := n - 2
  let lam := m / 2
  let b := (5 - n) / 2
  let A := firstTailCoefficient n
  let C := tailScaleQuadraticConstant n
  let y : ℝ → ℝ := fun ξ ↦ ξ * h ξ
  let e : ℝ → ℝ := fun ξ ↦ y ξ - 1
  let ed : ℝ → ℝ := fun ξ ↦ tailScaleDrift n (y ξ) (h ξ)
  let r : ℝ → ℝ := fun ξ ↦ e ξ - A / ξ
  let rd : ℝ → ℝ := fun ξ ↦ ed ξ + A / ξ ^ 2
  let v : ℝ → ℝ := fun ξ ↦ (r ξ) ^ 2
  let vd : ℝ → ℝ := fun ξ ↦ 2 * r ξ * rd ξ
  have hm : 0 < m := by dsimp [m]; linarith
  have hlam : 0 < lam := by dsimp [lam]; positivity
  have hC : 0 < C := tailScaleQuadraticConstant_pos hn
  have hA : A = b / lam := by
    dsimp [A, b, lam, m, firstTailCoefficient]
    field_simp [ne_of_gt hm]
  have hy1 :=
    bryantFirstIntegral_one_tailScale_tendsto_one_of_physicalDerivative
      hn hR hh hh1 hp hI hhp
  have he0 : Tendsto e atTop (nhds 0) := by
    simpa [e, y] using hy1.sub_const 1
  have hAdiv0 : Tendsto (fun ξ : ℝ ↦ A / ξ) atTop (nhds 0) :=
    Tendsto.const_div_atTop tendsto_id A
  have hr0 : Tendsto r atTop (nhds 0) := by
    simpa [r] using he0.sub hAdiv0
  have hv0 : Tendsto v atTop (nhds 0) := by
    simpa [v] using hr0.pow 2
  obtain ⟨K₁, hK₁, heInv⟩ :=
    bryantFirstIntegral_one_tailScaleError_eventually_inv
      hn hR hh hh1 hp hI hhp
  have heOne : ∀ᶠ ξ : ℝ in atTop, |e ξ| ≤ 1 := by
    have heclose := (Metric.tendsto_nhds.1 he0) 1 (by norm_num)
    filter_upwards [heclose] with ξ hξ
    simpa [Real.dist_eq] using hξ.le
  have hRtop : ∀ᶠ ξ : ℝ in atTop, R ≤ ξ := eventually_ge_atTop R
  have hxpos : ∀ᶠ ξ : ℝ in atTop, 0 < ξ := eventually_gt_atTop 0
  have heInv' : ∀ᶠ ξ : ℝ in atTop, |e ξ| ≤ K₁ / ξ := by
    simpa [e, y] using heInv
  have hvDeriv : ∀ᶠ ξ : ℝ in atTop, HasDerivAt v (vd ξ) ξ := by
    filter_upwards [hRtop, hxpos] with ξ hξR hξ
    have hyDeriv := bryantFirstIntegral_one_tailScale_hasDerivAt
      hn (hR.trans_le hξR) (hh ξ hξR) (hp ξ hξR)
        (hI ξ hξR) (hhp ξ hξR)
    have heDeriv : HasDerivAt e (ed ξ) ξ := by
      simpa [e, y, ed, tailScaleDrift, tailScaleRadicand] using
        hyDeriv.sub_const 1
    have hAderiv : HasDerivAt (fun t : ℝ ↦ A / t) (-A / ξ ^ 2) ξ := by
      have hi := (hasDerivAt_inv (ne_of_gt hξ)).const_mul A
      simpa only [div_eq_mul_inv, mul_neg, neg_mul] using hi
    have hrDeriv : HasDerivAt r (rd ξ) ξ := by
      change HasDerivAt (fun t : ℝ ↦ e t - A / t) (ed ξ + A / ξ ^ 2) ξ
      exact (heDeriv.sub hAderiv).congr_deriv (by ring)
    have hvDeriv' : HasDerivAt (fun t : ℝ ↦ r t * r t)
        (rd ξ * r ξ + r ξ * rd ξ) ξ := hrDeriv.mul hrDeriv
    have hvDeriv'' : HasDerivAt (fun t : ℝ ↦ (r t) ^ 2)
        (2 * r ξ * rd ξ) ξ := by
      convert hvDeriv' using 1 <;> ring_nf
    exact hvDeriv''
  let F : ℝ := |b| * K₁ + C * (K₁ ^ 2 + 4) + |A|
  have hF : 0 ≤ F := by
    dsimp [F]
    positivity
  let D : ℝ := F ^ 2 / lam
  have hD : 0 ≤ D := by dsimp [D]; positivity
  have hstable : ∀ᶠ ξ : ℝ in atTop,
      vd ξ ≤ -lam * v ξ + D / ξ ^ 4 := by
    filter_upwards [hRtop, hxpos, heOne, heInv']
      with ξ hξR hξ heOne' heInvξ
    have hhx := hh ξ hξR
    have hhx1 := hh1 ξ hξR
    have hy0 : 0 ≤ y ξ := (mul_pos hξ hhx).le
    have hy2 : y ξ ≤ 2 := by
      have := le_abs_self (e ξ)
      dsimp [e] at heOne' ⊢
      linarith
    have hhInv : h ξ ≤ 2 / ξ := by
      apply (le_div_iff₀ hξ).2
      simpa [y, mul_comm] using hy2
    have hhSq : (h ξ) ^ 2 ≤ 4 / ξ ^ 2 := by
      have hs := (sq_le_sq₀ hhx.le (by positivity)).2 hhInv
      calc
        (h ξ) ^ 2 ≤ (2 / ξ) ^ 2 := hs
        _ = 4 / ξ ^ 2 := by
          field_simp [ne_of_gt hξ]
          norm_num
    have heSq : (e ξ) ^ 2 ≤ K₁ ^ 2 / ξ ^ 2 := by
      have hs := (sq_le_sq₀ (abs_nonneg _) (div_nonneg hK₁.le hξ.le)).2 heInvξ
      rw [sq_abs] at hs
      simpa [div_pow] using hs
    let rem := tailScaleDriftRemainder n (y ξ) (h ξ)
    have hlin := tailScaleDrift_eq_linear_add_remainder hn hy0 hhx.le
    have hedEq : ed ξ = -lam * e ξ + b * h ξ + rem := by
      simpa [ed, e, lam, b, m, rem] using hlin
    have hhRel : h ξ = (1 + e ξ) / ξ := by
      apply (eq_div_iff (ne_of_gt hξ)).2
      dsimp [e, y]
      ring
    let force : ℝ := b * e ξ / ξ + rem + A / ξ ^ 2
    have hrdEq : rd ξ = -lam * r ξ + force := by
      dsimp [rd, r, force]
      rw [hedEq, hhRel, hA]
      field_simp [ne_of_gt hξ, ne_of_gt hlam]
      ring
    have hrem := tailScaleDriftRemainder_bound hn hy0 heOne' hhx.le hhx1
    have hrem' : |rem| ≤ C * ((e ξ) ^ 2 + (h ξ) ^ 2) := by
      simpa [rem, C, e] using hrem
    have hbterm : |b * e ξ / ξ| ≤ |b| * K₁ / ξ ^ 2 := by
      rw [abs_div, abs_mul, abs_of_pos hξ]
      have hmul := mul_le_mul_of_nonneg_left heInvξ (abs_nonneg b)
      calc
        |b| * |e ξ| / ξ ≤ (|b| * (K₁ / ξ)) / ξ :=
          div_le_div_of_nonneg_right hmul hξ.le
        _ = |b| * K₁ / ξ ^ 2 := by field_simp [ne_of_gt hξ]
    have hremBound : |rem| ≤ C * (K₁ ^ 2 + 4) / ξ ^ 2 := by
      calc
        |rem| ≤ C * ((e ξ) ^ 2 + (h ξ) ^ 2) := hrem'
        _ ≤ C * (K₁ ^ 2 / ξ ^ 2 + 4 / ξ ^ 2) := by
          exact mul_le_mul_of_nonneg_left (add_le_add heSq hhSq) hC.le
        _ = C * (K₁ ^ 2 + 4) / ξ ^ 2 := by ring
    have hAterm : |A / ξ ^ 2| = |A| / ξ ^ 2 := by
      rw [abs_div, abs_sq]
    have hforce : |force| ≤ F / ξ ^ 2 := by
      calc
        |force| ≤ |b * e ξ / ξ| + |rem| + |A / ξ ^ 2| := by
          dsimp [force]
          linarith [abs_add_le (b * e ξ / ξ + rem) (A / ξ ^ 2),
            abs_add_le (b * e ξ / ξ) rem]
        _ ≤ |b| * K₁ / ξ ^ 2 + C * (K₁ ^ 2 + 4) / ξ ^ 2 +
            |A| / ξ ^ 2 := by rw [hAterm]; linarith
        _ = F / ξ ^ 2 := by dsimp [F]; ring
    have hforceSq : force ^ 2 ≤ F ^ 2 / ξ ^ 4 := by
      have hs := (sq_le_sq₀ (abs_nonneg force)
        (div_nonneg hF (sq_nonneg ξ))).2 hforce
      calc
        force ^ 2 = |force| ^ 2 := by rw [sq_abs]
        _ ≤ (F / ξ ^ 2) ^ 2 := hs
        _ = F ^ 2 / ξ ^ 4 := by field_simp [ne_of_gt hξ]
    have hyoung : 2 * r ξ * force ≤
        lam * (r ξ) ^ 2 + force ^ 2 / lam := by
      have hs := sq_nonneg (lam * r ξ - force)
      rw [show lam * (r ξ) ^ 2 + force ^ 2 / lam =
        (lam ^ 2 * (r ξ) ^ 2 + force ^ 2) / lam by
          field_simp [ne_of_gt hlam]]
      apply (le_div_iff₀ hlam).2
      nlinarith
    dsimp [vd, v]
    rw [hrdEq]
    have henergy :
        2 * r ξ * (-lam * r ξ + force) =
          -2 * lam * (r ξ) ^ 2 + 2 * r ξ * force := by ring
    rw [henergy]
    have hforceD : force ^ 2 / lam ≤ D / ξ ^ 4 := by
      calc
        force ^ 2 / lam ≤ (F ^ 2 / ξ ^ 4) / lam :=
          div_le_div_of_nonneg_right hforceSq hlam.le
        _ = D / ξ ^ 4 := by dsimp [D]; ring
    nlinarith [hyoung, hforceD]
  obtain ⟨M, hM, hMbound⟩ := stableEnergy_eventually_invPow
    (w := v) (wd := vd) (lam := lam) (D := D) 4
      hlam hD hv0 (Eventually.of_forall fun ξ ↦ sq_nonneg (r ξ))
      hvDeriv hstable
  let K : ℝ := M + 1
  have hK : 0 < K := by dsimp [K]; linarith
  refine ⟨K, hK, ?_⟩
  filter_upwards [hMbound, eventually_gt_atTop (0 : ℝ)] with ξ hvBound hξ
  have hsq : |r ξ| ^ 2 ≤ M / ξ ^ 4 := by
    simpa [v, sq_abs] using hvBound
  have hMleK2 : M ≤ K ^ 2 := by
    dsimp [K]
    nlinarith [sq_nonneg M]
  have hrightSq : M / ξ ^ 4 ≤ (K / ξ ^ 2) ^ 2 := by
    have hden : 0 ≤ ξ ^ 4 := by positivity
    rw [show (K / ξ ^ 2) ^ 2 = K ^ 2 / ξ ^ 4 by
      field_simp [ne_of_gt hξ]]
    exact div_le_div_of_nonneg_right hMleK2 hden
  have habs : |r ξ| ≤ K / ξ ^ 2 := by
    apply (sq_le_sq₀ (abs_nonneg _) (div_nonneg hK.le (sq_nonneg ξ))).1
    exact hsq.trans hrightSq
  simpa [r, e, y, A] using habs

/-- Limit form of the first forced Poincare coefficient. -/
theorem bryantFirstIntegral_one_tailFirstCorrection_tendsto
    {n R : ℝ} {h p : ℝ → ℝ}
    (hn : 3 ≤ n) (hR : 0 < R)
    (hh : ∀ ξ, R ≤ ξ → 0 < h ξ)
    (hh1 : ∀ ξ, R ≤ ξ → h ξ ≤ 1)
    (hp : ∀ ξ, R ≤ ξ → p ξ ≤ 0)
    (hI : ∀ ξ, R ≤ ξ → bryantFirstIntegral n ξ (h ξ) (p ξ) = 1)
    (hhp : ∀ ξ, R ≤ ξ → HasDerivAt h (p ξ) ξ) :
    Tendsto (fun ξ ↦ ξ * (ξ * h ξ - 1)) atTop
      (nhds (firstTailCoefficient n)) := by
  obtain ⟨K, hK, hrem⟩ :=
    bryantFirstIntegral_one_tailFirstCorrection_eventually
      hn hR hh hh1 hp hI hhp
  have hxpos : ∀ᶠ ξ : ℝ in atTop, 0 < ξ := eventually_gt_atTop 0
  have habs : ∀ᶠ ξ : ℝ in atTop,
      |ξ * (ξ * h ξ - 1) - firstTailCoefficient n| ≤ K / ξ := by
    filter_upwards [hrem, hxpos] with ξ hbound hξ
    have hid : ξ * (ξ * h ξ - 1) - firstTailCoefficient n =
        ξ * (ξ * h ξ - 1 - firstTailCoefficient n / ξ) := by
      field_simp [ne_of_gt hξ]
    rw [hid, abs_mul, abs_of_pos hξ]
    have hmul := mul_le_mul_of_nonneg_left hbound hξ.le
    calc
      ξ * |ξ * h ξ - 1 - firstTailCoefficient n / ξ| ≤
          ξ * (K / ξ ^ 2) := hmul
      _ = K / ξ := by field_simp [ne_of_gt hξ]
  have hright : Tendsto (fun ξ : ℝ ↦ K / ξ) atTop (nhds 0) :=
    Tendsto.const_div_atTop tendsto_id K
  have habs0 : Tendsto
      (fun ξ ↦ |ξ * (ξ * h ξ - 1) - firstTailCoefficient n|)
      atTop (nhds 0) :=
    squeeze_zero' (Eventually.of_forall fun ξ ↦ abs_nonneg _) habs hright
  rw [tendsto_iff_dist_tendsto_zero]
  simpa [Real.dist_eq] using habs0

/-- The same first correction in the original variable `h`, with the power
of the remainder shifted by one exact factor of `ξ`. -/
theorem bryantFirstIntegral_one_h_firstCorrection_eventually
    {n R : ℝ} {h p : ℝ → ℝ}
    (hn : 3 ≤ n) (hR : 0 < R)
    (hh : ∀ ξ, R ≤ ξ → 0 < h ξ)
    (hh1 : ∀ ξ, R ≤ ξ → h ξ ≤ 1)
    (hp : ∀ ξ, R ≤ ξ → p ξ ≤ 0)
    (hI : ∀ ξ, R ≤ ξ → bryantFirstIntegral n ξ (h ξ) (p ξ) = 1)
    (hhp : ∀ ξ, R ≤ ξ → HasDerivAt h (p ξ) ξ) :
    ∃ K > 0, ∀ᶠ ξ : ℝ in atTop,
      |h ξ - 1 / ξ - firstTailCoefficient n / ξ ^ 2| ≤ K / ξ ^ 3 := by
  obtain ⟨K, hK, hrem⟩ :=
    bryantFirstIntegral_one_tailFirstCorrection_eventually
      hn hR hh hh1 hp hI hhp
  refine ⟨K, hK, ?_⟩
  filter_upwards [hrem, eventually_gt_atTop (0 : ℝ)] with ξ hbound hξ
  have hid : h ξ - 1 / ξ - firstTailCoefficient n / ξ ^ 2 =
      (ξ * h ξ - 1 - firstTailCoefficient n / ξ) / ξ := by
    field_simp [ne_of_gt hξ]
  rw [hid, abs_div, abs_of_pos hξ]
  calc
    |ξ * h ξ - 1 - firstTailCoefficient n / ξ| / ξ ≤
        (K / ξ ^ 2) / ξ := div_le_div_of_nonneg_right hbound hξ.le
    _ = K / ξ ^ 3 := by field_simp [ne_of_gt hξ]

/-! ## Algebraic preview of the next coefficient -/

/-- The second coefficient of `H(z)=ξh(ξ)` after `z=1/ξ`.  Its strict
`O(ξ⁻³)` remainder is established below by a third stable bootstrap. -/
noncomputable def secondTailCoefficient (n : ℝ) : ℝ :=
  (5 - n) * (8 - n) / (n - 2) ^ 2

/-- The constant and linear coefficients of `tailResidual` force the first
two formal Poincare coefficients in every nonsingular dimension. -/
theorem first_second_tail_coefficients_compatible
    {n : ℝ} (hn : 3 ≤ n) :
    (5 - n) - (n - 2) * firstTailCoefficient n = 0 ∧
    6 * firstTailCoefficient n +
        2 * (5 - n) * firstTailCoefficient n -
        2 * (n - 2) * secondTailCoefficient n = 0 := by
  have hm : n - 2 ≠ 0 := ne_of_gt (by linarith)
  constructor
  · dsimp [firstTailCoefficient]
    field_simp [hm]
    ring
  · dsimp [firstTailCoefficient, secondTailCoefficient]
    field_simp [hm]
    ring

theorem secondTailCoefficient_at_three : secondTailCoefficient 3 = 10 := by
  norm_num [secondTailCoefficient]

/-! ## Exact quadratic identity behind the second correction -/

/-- The rationalized square-root remainder also satisfies a denominator-free
quadratic identity.  This is the key observation for the next bootstrap: once
the first correction is known, the scale drift is `O(ξ⁻²)`, so the last two
terms below are one order smaller than the leading `h²` term. -/
theorem tailScaleDriftRemainder_quadraticIdentity
    {n y h : ℝ} (hn : 3 ≤ n) (hy : 0 ≤ y) (hh : 0 ≤ h) :
    2 * (n - 2) * tailScaleDriftRemainder n y h =
      (5 - n) * h ^ 2 - 4 * h * tailScaleDrift n y h +
        tailScaleDrift n y h ^ 2 := by
  let m := n - 2
  let e := y - 1
  let f := tailScaleDrift n y h
  let rem := tailScaleDriftRemainder n y h
  let rad := tailScaleRadicand n y h
  let s := Real.sqrt rad
  have hm : 0 < m := by dsimp [m]; linarith
  have hn1 : 0 ≤ n - 1 := by linarith
  have hrad : 0 ≤ rad := by
    dsimp [rad, tailScaleRadicand, m]
    positivity
  have hs2 : s ^ 2 = rad := by
    dsimp [s]
    exact Real.sq_sqrt hrad
  have hf : f = m + 2 * h - s := by
    rfl
  have hlin := tailScaleDrift_eq_linear_add_remainder hn hy hh
  have hrem : rem = f + (m / 2) * e - ((5 - n) / 2) * h := by
    dsimp [f, rem, m, e] at hlin ⊢
    linarith
  change 2 * m * rem = (5 - n) * h ^ 2 - 4 * h * f + f ^ 2
  rw [hrem]
  dsimp [rad, tailScaleRadicand, m] at hs2
  dsimp [f, m, e] at hf ⊢
  rw [hf]
  nlinarith [hs2]

/-- Along a physical unit-level trajectory, the exact square-root remainder
has a forced leading term.  The estimate is quantitative and uses only the
first correction already proved above. -/
theorem tailScaleDriftRemainder_secondOrder_eventually
    {n R : ℝ} {h p : ℝ → ℝ}
    (hn : 3 ≤ n) (hR : 0 < R)
    (hh : ∀ ξ, R ≤ ξ → 0 < h ξ)
    (hh1 : ∀ ξ, R ≤ ξ → h ξ ≤ 1)
    (hp : ∀ ξ, R ≤ ξ → p ξ ≤ 0)
    (hI : ∀ ξ, R ≤ ξ → bryantFirstIntegral n ξ (h ξ) (p ξ) = 1)
    (hhp : ∀ ξ, R ≤ ξ → HasDerivAt h (p ξ) ξ) :
    ∃ K > 0, ∀ᶠ ξ : ℝ in atTop,
      |tailScaleDriftRemainder n (ξ * h ξ) (h ξ) -
          ((5 - n) / (2 * (n - 2))) / ξ ^ 2| ≤ K / ξ ^ 3 := by
  let m := n - 2
  let lam := m / 2
  let b := (5 - n) / 2
  let A := firstTailCoefficient n
  let C := tailScaleQuadraticConstant n
  let y : ℝ → ℝ := fun ξ ↦ ξ * h ξ
  let e : ℝ → ℝ := fun ξ ↦ y ξ - 1
  let r : ℝ → ℝ := fun ξ ↦ e ξ - A / ξ
  let f : ℝ → ℝ := fun ξ ↦ tailScaleDrift n (y ξ) (h ξ)
  let rem : ℝ → ℝ := fun ξ ↦ tailScaleDriftRemainder n (y ξ) (h ξ)
  have hm : 0 < m := by dsimp [m]; linarith
  have hlam : 0 < lam := by dsimp [lam]; positivity
  have hC : 0 < C := tailScaleQuadraticConstant_pos hn
  have hcancel : -lam * A + b = 0 := by
    change -(m / 2) * ((5 - n) / m) + (5 - n) / 2 = 0
    field_simp [ne_of_gt hm]
    ring
  obtain ⟨K₁, hK₁, heInvRaw⟩ :=
    bryantFirstIntegral_one_tailScaleError_eventually_inv
      hn hR hh hh1 hp hI hhp
  obtain ⟨K₂, hK₂, hrInvRaw⟩ :=
    bryantFirstIntegral_one_tailFirstCorrection_eventually
      hn hR hh hh1 hp hI hhp
  have heInv : ∀ᶠ ξ : ℝ in atTop, |e ξ| ≤ K₁ / ξ := by
    simpa [e, y] using heInvRaw
  have hrInv : ∀ᶠ ξ : ℝ in atTop, |r ξ| ≤ K₂ / ξ ^ 2 := by
    simpa [r, e, y, A] using hrInvRaw
  have he0 : Tendsto e atTop (nhds 0) := by
    have hy1 :=
      bryantFirstIntegral_one_tailScale_tendsto_one_of_physicalDerivative
        hn hR hh hh1 hp hI hhp
    simpa [e, y] using hy1.sub_const 1
  have heOne : ∀ᶠ ξ : ℝ in atTop, |e ξ| ≤ 1 := by
    have heclose := (Metric.tendsto_nhds.1 he0) 1 (by norm_num)
    filter_upwards [heclose] with ξ hξ
    simpa [Real.dist_eq] using hξ.le
  let H : ℝ := 1 + K₁
  let L : ℝ := C * (K₁ ^ 2 + H ^ 2)
  let F : ℝ := lam * K₂ + |b| * K₁ + L
  let Q : ℝ := |5 - n| * K₁ * (H + 1) + 4 * H * F + F ^ 2
  let K : ℝ := Q / (2 * m) + 1
  have hH : 0 < H := by dsimp [H]; linarith
  have hL : 0 ≤ L := by dsimp [L]; positivity
  have hF : 0 ≤ F := by dsimp [F]; positivity
  have hQ : 0 ≤ Q := by dsimp [Q]; positivity
  have hK : 0 < K := by dsimp [K]; positivity
  refine ⟨K, hK, ?_⟩
  filter_upwards [eventually_ge_atTop (1 : ℝ), eventually_ge_atTop R,
      heOne, heInv, hrInv]
      with ξ hξ1 hξR heOneξ heInvξ hrInvξ
  have hξ : 0 < ξ := lt_of_lt_of_le one_pos hξ1
  have hhξ := hh ξ hξR
  have hhξ1 := hh1 ξ hξR
  have hy0 : 0 ≤ y ξ := (mul_pos hξ hhξ).le
  have hhRel : h ξ = (1 + e ξ) / ξ := by
    apply (eq_div_iff (ne_of_gt hξ)).2
    dsimp [e, y]
    ring
  have hK₁div : K₁ / ξ ≤ K₁ := by
    apply (div_le_iff₀ hξ).2
    nlinarith [hK₁]
  have hhBound : h ξ ≤ H / ξ := by
    rw [hhRel]
    apply (div_le_div_iff_of_pos_right hξ).2
    have heUpper : e ξ ≤ K₁ / ξ := (le_abs_self _).trans heInvξ
    dsimp [H]
    linarith
  have hhDiffEq : h ξ - 1 / ξ = e ξ / ξ := by
    rw [hhRel]
    ring
  have hhDiff : |h ξ - 1 / ξ| ≤ K₁ / ξ ^ 2 := by
    rw [hhDiffEq, abs_div, abs_of_pos hξ]
    have hdiv := div_le_div_of_nonneg_right heInvξ hξ.le
    calc
      |e ξ| / ξ ≤ (K₁ / ξ) / ξ := hdiv
      _ = K₁ / ξ ^ 2 := by field_simp [ne_of_gt hξ]
  have hhSum : h ξ + 1 / ξ ≤ (H + 1) / ξ := by
    calc
      h ξ + 1 / ξ ≤ H / ξ + 1 / ξ :=
        by linarith
      _ = (H + 1) / ξ := by ring
  have hhSqDiff : |(h ξ) ^ 2 - 1 / ξ ^ 2| ≤
      K₁ * (H + 1) / ξ ^ 3 := by
    have hsum0 : 0 ≤ h ξ + 1 / ξ := by positivity
    have hprod₁ := mul_le_mul_of_nonneg_right hhDiff hsum0
    have hprod₂ := mul_le_mul_of_nonneg_left hhSum
      (div_nonneg hK₁.le (sq_nonneg ξ))
    calc
      |(h ξ) ^ 2 - 1 / ξ ^ 2| =
          |h ξ - 1 / ξ| * (h ξ + 1 / ξ) := by
        rw [show (h ξ) ^ 2 - 1 / ξ ^ 2 =
          (h ξ - 1 / ξ) * (h ξ + 1 / ξ) by ring,
          abs_mul, abs_of_nonneg hsum0]
      _ ≤ (K₁ / ξ ^ 2) * ((H + 1) / ξ) := hprod₁.trans hprod₂
      _ = K₁ * (H + 1) / ξ ^ 3 := by field_simp [ne_of_gt hξ]
  have heSq : (e ξ) ^ 2 ≤ K₁ ^ 2 / ξ ^ 2 := by
    have hs := (sq_le_sq₀ (abs_nonneg _) (div_nonneg hK₁.le hξ.le)).2 heInvξ
    rw [sq_abs] at hs
    simpa [div_pow] using hs
  have hhSq : (h ξ) ^ 2 ≤ H ^ 2 / ξ ^ 2 := by
    have hs := (sq_le_sq₀ hhξ.le (div_nonneg hH.le hξ.le)).2 hhBound
    simpa [div_pow] using hs
  have hremRaw := tailScaleDriftRemainder_bound hn hy0 heOneξ hhξ.le hhξ1
  have hremBound : |rem ξ| ≤ L / ξ ^ 2 := by
    have hraw : |rem ξ| ≤ C * ((e ξ) ^ 2 + (h ξ) ^ 2) := by
      simpa [rem, C, e] using hremRaw
    calc
      |rem ξ| ≤ C * ((e ξ) ^ 2 + (h ξ) ^ 2) := hraw
      _ ≤ C * (K₁ ^ 2 / ξ ^ 2 + H ^ 2 / ξ ^ 2) := by
        exact mul_le_mul_of_nonneg_left (add_le_add heSq hhSq) hC.le
      _ = L / ξ ^ 2 := by dsimp [L]; ring
  have hlin := tailScaleDrift_eq_linear_add_remainder hn hy0 hhξ.le
  have hfLinear : f ξ = -lam * e ξ + b * h ξ + rem ξ := by
    simpa [f, e, lam, b, m, rem] using hlin
  have hfEq : f ξ = -lam * r ξ + b * (h ξ - 1 / ξ) + rem ξ := by
    rw [hfLinear]
    dsimp [r]
    have hξ0 := ne_of_gt hξ
    field_simp [hξ0]
    nlinarith [hcancel]
  have hfBound : |f ξ| ≤ F / ξ ^ 2 := by
    have hlamabs : |lam| = lam := abs_of_pos hlam
    calc
      |f ξ| = |-lam * r ξ + b * (h ξ - 1 / ξ) + rem ξ| := by rw [hfEq]
      _ ≤ |-lam * r ξ| + |b * (h ξ - 1 / ξ)| + |rem ξ| := by
        linarith [abs_add_le (-lam * r ξ + b * (h ξ - 1 / ξ)) (rem ξ),
          abs_add_le (-lam * r ξ) (b * (h ξ - 1 / ξ))]
      _ = lam * |r ξ| + |b| * |h ξ - 1 / ξ| + |rem ξ| := by
        rw [abs_mul, abs_neg, hlamabs, abs_mul]
      _ ≤ lam * (K₂ / ξ ^ 2) + |b| * (K₁ / ξ ^ 2) + L / ξ ^ 2 := by
        gcongr
      _ = F / ξ ^ 2 := by dsimp [F]; ring
  have hquad := tailScaleDriftRemainder_quadraticIdentity hn hy0 hhξ.le
  have hquad' : 2 * m * rem ξ =
      (5 - n) * (h ξ) ^ 2 - 4 * h ξ * f ξ + (f ξ) ^ 2 := by
    simpa [m, rem, f, y] using hquad
  have hremEq : rem ξ - ((5 - n) / (2 * m)) / ξ ^ 2 =
      ((5 - n) * ((h ξ) ^ 2 - 1 / ξ ^ 2) -
          4 * h ξ * f ξ + (f ξ) ^ 2) / (2 * m) := by
    have hm0 := ne_of_gt hm
    apply (eq_div_iff (mul_ne_zero (by norm_num) hm0)).2
    calc
      (rem ξ - (5 - n) / (2 * m) / ξ ^ 2) * (2 * m) =
          2 * m * rem ξ - (5 - n) / ξ ^ 2 := by
        field_simp [hm0, ne_of_gt hξ]
      _ = (5 - n) * ((h ξ) ^ 2 - 1 / ξ ^ 2) -
          4 * h ξ * f ξ + (f ξ) ^ 2 := by rw [hquad']; ring
  have hhf : |h ξ * f ξ| ≤ H * F / ξ ^ 3 := by
    rw [abs_mul, abs_of_pos hhξ]
    have hmul₁ := mul_le_mul_of_nonneg_right hhBound (abs_nonneg (f ξ))
    have hmul₂ := mul_le_mul_of_nonneg_left hfBound
      (div_nonneg hH.le hξ.le)
    calc
      h ξ * |f ξ| ≤ (H / ξ) * |f ξ| := hmul₁
      _ ≤ (H / ξ) * (F / ξ ^ 2) := hmul₂
      _ = H * F / ξ ^ 3 := by field_simp [ne_of_gt hξ]
  have hfSq : (f ξ) ^ 2 ≤ F ^ 2 / ξ ^ 4 := by
    have hs := (sq_le_sq₀ (abs_nonneg _) (div_nonneg hF (sq_nonneg ξ))).2 hfBound
    calc
      (f ξ) ^ 2 = |f ξ| ^ 2 := by rw [sq_abs]
      _ ≤ (F / ξ ^ 2) ^ 2 := hs
      _ = F ^ 2 / ξ ^ 4 := by field_simp [ne_of_gt hξ]
  have hfSq' : (f ξ) ^ 2 ≤ F ^ 2 / ξ ^ 3 := by
    calc
      (f ξ) ^ 2 ≤ F ^ 2 / ξ ^ 4 := hfSq
      _ ≤ F ^ 2 / ξ ^ 3 := by
        have hxle : ξ ≤ ξ ^ 2 := by
          calc
            ξ = ξ * 1 := by ring
            _ ≤ ξ * ξ := mul_le_mul_of_nonneg_left hξ1 hξ.le
            _ = ξ ^ 2 := by ring
        have hpows : ξ ^ 3 ≤ ξ ^ 4 := by
          calc
            ξ ^ 3 = ξ ^ 2 * ξ := by ring
            _ ≤ ξ ^ 2 * ξ ^ 2 :=
              mul_le_mul_of_nonneg_left hxle (sq_nonneg ξ)
            _ = ξ ^ 4 := by ring
        exact div_le_div_of_nonneg_left (sq_nonneg F) (pow_pos hξ 3) hpows
  rw [hremEq, abs_div, abs_of_pos (mul_pos (by norm_num) hm)]
  have hnum : |(5 - n) * ((h ξ) ^ 2 - 1 / ξ ^ 2) -
        4 * h ξ * f ξ + (f ξ) ^ 2| ≤ Q / ξ ^ 3 := by
    calc
      |(5 - n) * ((h ξ) ^ 2 - 1 / ξ ^ 2) -
          4 * h ξ * f ξ + (f ξ) ^ 2| ≤
          |5 - n| * |(h ξ) ^ 2 - 1 / ξ ^ 2| +
            4 * |h ξ * f ξ| + (f ξ) ^ 2 := by
        calc
          |(5 - n) * ((h ξ) ^ 2 - 1 / ξ ^ 2) -
              4 * h ξ * f ξ + (f ξ) ^ 2| ≤
              |(5 - n) * ((h ξ) ^ 2 - 1 / ξ ^ 2) -
                4 * h ξ * f ξ| + |(f ξ) ^ 2| := abs_add_le _ _
          _ ≤ (|(5 - n) * ((h ξ) ^ 2 - 1 / ξ ^ 2)| +
                |4 * h ξ * f ξ|) + |(f ξ) ^ 2| := by
              have hab := abs_add_le
                ((5 - n) * ((h ξ) ^ 2 - 1 / ξ ^ 2))
                (-(4 * h ξ * f ξ))
              have hab' : |(5 - n) * ((h ξ) ^ 2 - 1 / ξ ^ 2) -
                    4 * h ξ * f ξ| ≤
                  |(5 - n) * ((h ξ) ^ 2 - 1 / ξ ^ 2)| +
                    |4 * h ξ * f ξ| := by
                simpa [sub_eq_add_neg] using hab
              exact add_le_add hab' le_rfl
          _ = |5 - n| * |(h ξ) ^ 2 - 1 / ξ ^ 2| +
                4 * |h ξ * f ξ| + (f ξ) ^ 2 := by
              simp only [abs_mul, abs_sq]
              norm_num
              ring
      _ ≤ |5 - n| * (K₁ * (H + 1) / ξ ^ 3) +
          4 * (H * F / ξ ^ 3) + F ^ 2 / ξ ^ 3 := by
            exact add_le_add
              (add_le_add
                (mul_le_mul_of_nonneg_left hhSqDiff (abs_nonneg (5 - n)))
                (mul_le_mul_of_nonneg_left hhf (by norm_num)))
              hfSq'
      _ = Q / ξ ^ 3 := by dsimp [Q]; ring
  have hdiv :
      |(5 - n) * ((h ξ) ^ 2 - 1 / ξ ^ 2) - 4 * h ξ * f ξ +
          (f ξ) ^ 2| / (2 * m) ≤ (Q / ξ ^ 3) / (2 * m) :=
    div_le_div_of_nonneg_right hnum (mul_pos (by norm_num) hm).le
  calc
    |(5 - n) * ((h ξ) ^ 2 - 1 / ξ ^ 2) - 4 * h ξ * f ξ +
          (f ξ) ^ 2| / (2 * m) ≤ (Q / ξ ^ 3) / (2 * m) := hdiv
    _ ≤ K / ξ ^ 3 := by
      dsimp [K]
      calc
        (Q / ξ ^ 3) / (2 * m) = (Q / (2 * m)) / ξ ^ 3 := by ring
        _ ≤ (Q / (2 * m) + 1) / ξ ^ 3 :=
          div_le_div_of_nonneg_right (by linarith) (pow_pos hξ 3).le

/-! ## The second Poincare coefficient with a third-order remainder -/

/-- The second tail coefficient is forced without any additional analytic
premise:

` ξ h(ξ) = 1 + A/ξ + B/ξ² + O(ξ⁻³) `,

where `A = firstTailCoefficient n` and `B = secondTailCoefficient n`. -/
theorem bryantFirstIntegral_one_tailSecondCorrection_eventually
    {n R : ℝ} {h p : ℝ → ℝ}
    (hn : 3 ≤ n) (hR : 0 < R)
    (hh : ∀ ξ, R ≤ ξ → 0 < h ξ)
    (hh1 : ∀ ξ, R ≤ ξ → h ξ ≤ 1)
    (hp : ∀ ξ, R ≤ ξ → p ξ ≤ 0)
    (hI : ∀ ξ, R ≤ ξ → bryantFirstIntegral n ξ (h ξ) (p ξ) = 1)
    (hhp : ∀ ξ, R ≤ ξ → HasDerivAt h (p ξ) ξ) :
    ∃ K > 0, ∀ᶠ ξ : ℝ in atTop,
      |ξ * h ξ - 1 - firstTailCoefficient n / ξ -
          secondTailCoefficient n / ξ ^ 2| ≤ K / ξ ^ 3 := by
  let m := n - 2
  let lam := m / 2
  let b := (5 - n) / 2
  let q := (5 - n) / (2 * m)
  let A := firstTailCoefficient n
  let B := secondTailCoefficient n
  let y : ℝ → ℝ := fun ξ ↦ ξ * h ξ
  let e : ℝ → ℝ := fun ξ ↦ y ξ - 1
  let r : ℝ → ℝ := fun ξ ↦ e ξ - A / ξ
  let s : ℝ → ℝ := fun ξ ↦ r ξ - B / ξ ^ 2
  let f : ℝ → ℝ := fun ξ ↦ tailScaleDrift n (y ξ) (h ξ)
  let rem : ℝ → ℝ := fun ξ ↦ tailScaleDriftRemainder n (y ξ) (h ξ)
  let sd : ℝ → ℝ := fun ξ ↦ f ξ + A / ξ ^ 2 + 2 * B / ξ ^ 3
  let u : ℝ → ℝ := fun ξ ↦ (s ξ) ^ 2
  let ud : ℝ → ℝ := fun ξ ↦ 2 * s ξ * sd ξ
  have hm : 0 < m := by dsimp [m]; linarith
  have hlam : 0 < lam := by dsimp [lam]; positivity
  have hcancel : -lam * A + b = 0 := by
    change -(m / 2) * ((5 - n) / m) + (5 - n) / 2 = 0
    field_simp [ne_of_gt hm]
    ring
  have hcoeff : b * A + A - lam * B + q = 0 := by
    dsimp [b, A, B, q, lam, firstTailCoefficient, secondTailCoefficient]
    change ((5 - n) / 2) * ((5 - n) / m) + (5 - n) / m -
        (m / 2) * ((5 - n) * (8 - n) / m ^ 2) +
          (5 - n) / (2 * m) = 0
    have hm0 := ne_of_gt hm
    field_simp [hm0]
    dsimp [m]
    ring
  have hy1 :=
    bryantFirstIntegral_one_tailScale_tendsto_one_of_physicalDerivative
      hn hR hh hh1 hp hI hhp
  have he0 : Tendsto e atTop (nhds 0) := by
    simpa [e, y] using hy1.sub_const 1
  have hAdiv0 : Tendsto (fun ξ : ℝ ↦ A / ξ) atTop (nhds 0) :=
    Tendsto.const_div_atTop tendsto_id A
  have hr0 : Tendsto r atTop (nhds 0) := by
    simpa [r] using he0.sub hAdiv0
  have hBdiv0 : Tendsto (fun ξ : ℝ ↦ B / ξ) atTop (nhds 0) :=
    Tendsto.const_div_atTop tendsto_id B
  have honeDiv0 : Tendsto (fun ξ : ℝ ↦ 1 / ξ) atTop (nhds 0) :=
    Tendsto.const_div_atTop tendsto_id 1
  have hBdivSq0 : Tendsto (fun ξ : ℝ ↦ B / ξ ^ 2) atTop (nhds 0) := by
    have ht := hBdiv0.mul honeDiv0
    convert ht using 1
    · funext ξ
      ring
    · norm_num
  have hs0 : Tendsto s atTop (nhds 0) := by
    simpa [s] using hr0.sub hBdivSq0
  have hu0 : Tendsto u atTop (nhds 0) := by
    simpa [u] using hs0.pow 2
  obtain ⟨K₂, hK₂, hrInvRaw⟩ :=
    bryantFirstIntegral_one_tailFirstCorrection_eventually
      hn hR hh hh1 hp hI hhp
  have hrInv : ∀ᶠ ξ : ℝ in atTop, |r ξ| ≤ K₂ / ξ ^ 2 := by
    simpa [r, e, y, A] using hrInvRaw
  obtain ⟨K₃, hK₃, hremRaw⟩ :=
    tailScaleDriftRemainder_secondOrder_eventually
      hn hR hh hh1 hp hI hhp
  have hrem : ∀ᶠ ξ : ℝ in atTop, |rem ξ - q / ξ ^ 2| ≤ K₃ / ξ ^ 3 := by
    simpa [rem, q, m, y] using hremRaw
  have hRtop : ∀ᶠ ξ : ℝ in atTop, R ≤ ξ := eventually_ge_atTop R
  have hξpos : ∀ᶠ ξ : ℝ in atTop, 0 < ξ := eventually_gt_atTop 0
  have huDeriv : ∀ᶠ ξ : ℝ in atTop, HasDerivAt u (ud ξ) ξ := by
    filter_upwards [hRtop, hξpos] with ξ hξR hξ
    have hyDeriv := bryantFirstIntegral_one_tailScale_hasDerivAt
      hn (hR.trans_le hξR) (hh ξ hξR) (hp ξ hξR)
        (hI ξ hξR) (hhp ξ hξR)
    have heDeriv : HasDerivAt e (f ξ) ξ := by
      simpa [e, y, f, tailScaleDrift, tailScaleRadicand] using
        hyDeriv.sub_const 1
    have hAderiv : HasDerivAt (fun t : ℝ ↦ A / t) (-A / ξ ^ 2) ξ := by
      have hi := (hasDerivAt_inv (ne_of_gt hξ)).const_mul A
      simpa only [div_eq_mul_inv, mul_neg, neg_mul] using hi
    have hrDeriv : HasDerivAt r (f ξ + A / ξ ^ 2) ξ := by
      change HasDerivAt (fun t : ℝ ↦ e t - A / t) (f ξ + A / ξ ^ 2) ξ
      exact (heDeriv.sub hAderiv).congr_deriv (by ring)
    have hInvSqDeriv : HasDerivAt (fun t : ℝ ↦ 1 / t ^ 2) (-2 / ξ ^ 3) ξ := by
      have hquot := (hasDerivAt_const ξ (1 : ℝ)).div
        ((hasDerivAt_id ξ).pow 2) (pow_ne_zero 2 (ne_of_gt hξ))
      simp only [Function.id_def, Pi.pow_apply, one_mul, zero_mul, zero_sub] at hquot
      exact hquot.congr_deriv (by
        field_simp [ne_of_gt hξ]
        ring)
    have hBderiv : HasDerivAt (fun t : ℝ ↦ B / t ^ 2) (-2 * B / ξ ^ 3) ξ := by
      have hb := hInvSqDeriv.const_mul B
      simp only [div_eq_mul_inv, one_mul] at hb ⊢
      exact hb.congr_deriv (by ring)
    have hsDeriv : HasDerivAt s (sd ξ) ξ := by
      change HasDerivAt (fun t : ℝ ↦ r t - B / t ^ 2)
        (f ξ + A / ξ ^ 2 + 2 * B / ξ ^ 3) ξ
      exact (hrDeriv.sub hBderiv).congr_deriv (by ring)
    have huDeriv' : HasDerivAt (fun t : ℝ ↦ s t * s t)
        (sd ξ * s ξ + s ξ * sd ξ) ξ := hsDeriv.mul hsDeriv
    have huDeriv'' : HasDerivAt (fun t : ℝ ↦ (s t) ^ 2)
        (2 * s ξ * sd ξ) ξ := by
      convert huDeriv' using 1 <;> ring_nf
    exact huDeriv''
  let G : ℝ := |b| * K₂ + K₃ + 2 * |B|
  have hG : 0 ≤ G := by dsimp [G]; positivity
  let D : ℝ := G ^ 2 / lam
  have hD : 0 ≤ D := by dsimp [D]; positivity
  have hstable : ∀ᶠ ξ : ℝ in atTop,
      ud ξ ≤ -lam * u ξ + D / ξ ^ 6 := by
    filter_upwards [hRtop, hξpos, hrInv, hrem]
      with ξ hξR hξ hrInvξ hremξ
    have hhξ := hh ξ hξR
    have hy0 : 0 ≤ y ξ := (mul_pos hξ hhξ).le
    have hhRel : h ξ = (1 + e ξ) / ξ := by
      apply (eq_div_iff (ne_of_gt hξ)).2
      dsimp [e, y]
      ring
    have hlin := tailScaleDrift_eq_linear_add_remainder hn hy0 hhξ.le
    have hfLinear : f ξ = -lam * e ξ + b * h ξ + rem ξ := by
      simpa [f, e, lam, b, m, rem] using hlin
    let force : ℝ := b * r ξ / ξ + (rem ξ - q / ξ ^ 2) +
      2 * B / ξ ^ 3
    have hsdEq : sd ξ = -lam * s ξ + force := by
      dsimp [sd, s, force]
      rw [hfLinear, hhRel]
      dsimp [r]
      field_simp [ne_of_gt hξ]
      linear_combination ξ ^ 2 * hcancel + ξ * hcoeff
    have hbterm : |b * r ξ / ξ| ≤ |b| * K₂ / ξ ^ 3 := by
      rw [abs_div, abs_mul, abs_of_pos hξ]
      have hmul := mul_le_mul_of_nonneg_left hrInvξ (abs_nonneg b)
      have hdiv := div_le_div_of_nonneg_right hmul hξ.le
      calc
        |b| * |r ξ| / ξ ≤ (|b| * (K₂ / ξ ^ 2)) / ξ := hdiv
        _ = |b| * K₂ / ξ ^ 3 := by field_simp [ne_of_gt hξ]
    have hBterm : |2 * B / ξ ^ 3| = 2 * |B| / ξ ^ 3 := by
      rw [abs_div, abs_mul, abs_of_pos (pow_pos hξ 3)]
      norm_num
    have hforce : |force| ≤ G / ξ ^ 3 := by
      calc
        |force| ≤ |b * r ξ / ξ| + |rem ξ - q / ξ ^ 2| +
            |2 * B / ξ ^ 3| := by
          dsimp [force]
          linarith [abs_add_le (b * r ξ / ξ + (rem ξ - q / ξ ^ 2))
            (2 * B / ξ ^ 3),
            abs_add_le (b * r ξ / ξ) (rem ξ - q / ξ ^ 2)]
        _ ≤ |b| * K₂ / ξ ^ 3 + K₃ / ξ ^ 3 +
            2 * |B| / ξ ^ 3 := by rw [hBterm]; linarith
        _ = G / ξ ^ 3 := by dsimp [G]; ring
    have hforceSq : force ^ 2 ≤ G ^ 2 / ξ ^ 6 := by
      have hs := (sq_le_sq₀ (abs_nonneg force)
        (div_nonneg hG (by positivity : 0 ≤ ξ ^ 3))).2 hforce
      calc
        force ^ 2 = |force| ^ 2 := by rw [sq_abs]
        _ ≤ (G / ξ ^ 3) ^ 2 := hs
        _ = G ^ 2 / ξ ^ 6 := by field_simp [ne_of_gt hξ]
    have hyoung : 2 * s ξ * force ≤
        lam * (s ξ) ^ 2 + force ^ 2 / lam := by
      have hs := sq_nonneg (lam * s ξ - force)
      rw [show lam * (s ξ) ^ 2 + force ^ 2 / lam =
        (lam ^ 2 * (s ξ) ^ 2 + force ^ 2) / lam by
          field_simp [ne_of_gt hlam]]
      apply (le_div_iff₀ hlam).2
      nlinarith
    dsimp [ud, u]
    rw [hsdEq]
    have henergy :
        2 * s ξ * (-lam * s ξ + force) =
          -2 * lam * (s ξ) ^ 2 + 2 * s ξ * force := by ring
    rw [henergy]
    have hforceD : force ^ 2 / lam ≤ D / ξ ^ 6 := by
      calc
        force ^ 2 / lam ≤ (G ^ 2 / ξ ^ 6) / lam :=
          div_le_div_of_nonneg_right hforceSq hlam.le
        _ = D / ξ ^ 6 := by dsimp [D]; ring
    nlinarith [hyoung, hforceD]
  obtain ⟨M, hM, hMbound⟩ := stableEnergy_eventually_invPow
    (w := u) (wd := ud) (lam := lam) (D := D) 6
      hlam hD hu0 (Eventually.of_forall fun ξ ↦ sq_nonneg (s ξ))
      huDeriv hstable
  let K : ℝ := M + 1
  have hK : 0 < K := by dsimp [K]; linarith
  refine ⟨K, hK, ?_⟩
  filter_upwards [hMbound, eventually_gt_atTop (0 : ℝ)] with ξ huBound hξ
  have hsq : |s ξ| ^ 2 ≤ M / ξ ^ 6 := by
    simpa [u, sq_abs] using huBound
  have hMleK2 : M ≤ K ^ 2 := by
    dsimp [K]
    nlinarith [sq_nonneg M]
  have hrightSq : M / ξ ^ 6 ≤ (K / ξ ^ 3) ^ 2 := by
    rw [show (K / ξ ^ 3) ^ 2 = K ^ 2 / ξ ^ 6 by
      field_simp [ne_of_gt hξ]]
    exact div_le_div_of_nonneg_right hMleK2 (by positivity)
  have habs : |s ξ| ≤ K / ξ ^ 3 := by
    apply (sq_le_sq₀ (abs_nonneg _) (div_nonneg hK.le (by positivity))).1
    exact hsq.trans hrightSq
  simpa [s, r, e, y, A, B] using habs

/-- The second correction in the original variable `h`; division by the
positive tail coordinate shifts the rigorous remainder from `O(ξ⁻³)` to
`O(ξ⁻⁴)`. -/
theorem bryantFirstIntegral_one_h_secondCorrection_eventually
    {n R : ℝ} {h p : ℝ → ℝ}
    (hn : 3 ≤ n) (hR : 0 < R)
    (hh : ∀ ξ, R ≤ ξ → 0 < h ξ)
    (hh1 : ∀ ξ, R ≤ ξ → h ξ ≤ 1)
    (hp : ∀ ξ, R ≤ ξ → p ξ ≤ 0)
    (hI : ∀ ξ, R ≤ ξ → bryantFirstIntegral n ξ (h ξ) (p ξ) = 1)
    (hhp : ∀ ξ, R ≤ ξ → HasDerivAt h (p ξ) ξ) :
    ∃ K > 0, ∀ᶠ ξ : ℝ in atTop,
      |h ξ - 1 / ξ - firstTailCoefficient n / ξ ^ 2 -
          secondTailCoefficient n / ξ ^ 3| ≤ K / ξ ^ 4 := by
  obtain ⟨K, hK, hrem⟩ :=
    bryantFirstIntegral_one_tailSecondCorrection_eventually
      hn hR hh hh1 hp hI hhp
  refine ⟨K, hK, ?_⟩
  filter_upwards [hrem, eventually_gt_atTop (0 : ℝ)] with ξ hbound hξ
  have hid : h ξ - 1 / ξ - firstTailCoefficient n / ξ ^ 2 -
        secondTailCoefficient n / ξ ^ 3 =
      (ξ * h ξ - 1 - firstTailCoefficient n / ξ -
        secondTailCoefficient n / ξ ^ 2) / ξ := by
    field_simp [ne_of_gt hξ]
  rw [hid, abs_div, abs_of_pos hξ]
  calc
    |ξ * h ξ - 1 - firstTailCoefficient n / ξ -
        secondTailCoefficient n / ξ ^ 2| / ξ ≤
        (K / ξ ^ 3) / ξ := div_le_div_of_nonneg_right hbound hξ.le
    _ = K / ξ ^ 4 := by field_simp [ne_of_gt hξ]

end BryantVerification
