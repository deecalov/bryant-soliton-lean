import BryantVerification.BryantTailBounds

/-!
# Quantitative first-order asymptotics on the Bryant tail

The unit first integral gives an exact error identity for the natural tail
scale `ξ * h`.  For a global trajectory satisfying the physical phase signs,
the identity and `h' = p` give a uniform dyadic bound on `ξ * h`, hence
`h → 0`.  An explicit stable Gronwall estimate then proves `ξ * h → 1`, and
the positive-root identity finally gives `ξ * p → 0`.

All three limits are therefore consequences of the global physical
unit-level trajectory hypotheses; no tail ansatz, monotone-slope premise, or
validated shadowing tube is assumed.  The pointwise estimates below retain
explicit certified remainder bounds in addition to the qualitative limits.
-/

namespace BryantVerification

/-- A quantitative chord lower bound for the square root on a compact
positive interval.  This is the elementary estimate used in the Gronwall
proof of unconditional tail-scale trapping below. -/
theorem sqrt_secant_lower
    {a y B : ℝ} (ha : 0 ≤ a) (hay : a ≤ y) (hyB : y ≤ B) (hB : 0 < B) :
    Real.sqrt a + (y - a) / (2 * Real.sqrt B) ≤ Real.sqrt y := by
  have hy : 0 ≤ y := ha.trans hay
  have hB0 : 0 ≤ B := hB.le
  have hsa2 : (Real.sqrt a) ^ 2 = a := Real.sq_sqrt ha
  have hsy2 : (Real.sqrt y) ^ 2 = y := Real.sq_sqrt hy
  have hsB2 : (Real.sqrt B) ^ 2 = B := Real.sq_sqrt hB0
  have hsay : Real.sqrt a ≤ Real.sqrt y := Real.sqrt_le_sqrt hay
  have hsyB : Real.sqrt y ≤ Real.sqrt B := Real.sqrt_le_sqrt hyB
  have hsaB : Real.sqrt a ≤ Real.sqrt B := hsay.trans hsyB
  have hsum : Real.sqrt y + Real.sqrt a ≤ 2 * Real.sqrt B := by linarith
  have hfactor : y - a =
      (Real.sqrt y - Real.sqrt a) * (Real.sqrt y + Real.sqrt a) := by
    nlinarith
  have hmul :
      (Real.sqrt y - Real.sqrt a) * (Real.sqrt y + Real.sqrt a) ≤
        (Real.sqrt y - Real.sqrt a) * (2 * Real.sqrt B) :=
    mul_le_mul_of_nonneg_left hsum (sub_nonneg.mpr hsay)
  have hden : 0 < 2 * Real.sqrt B := mul_pos (by norm_num) (Real.sqrt_pos.2 hB)
  have hfrac : (y - a) / (2 * Real.sqrt B) ≤
      Real.sqrt y - Real.sqrt a := by
    rw [div_le_iff₀ hden]
    nlinarith
  linarith

/-- On the physical branch the quadratic first-integral identity has a unique
positive square root.  Thus the derivative of the natural scale `ξ * h` is
governed by an exact scalar drift which tends formally to
`(n - 2) * (1 - √(ξ * h))` when `h → 0`.

This identity is the appropriate starting point for a first-exit/trapping
proof of the missing scale-slope premise below. -/
theorem bryantFirstIntegral_one_exactTailScaleDrift
    {n ξ h p : ℝ}
    (hn : 3 ≤ n) (hξ : 0 < ξ) (hh : 0 < h) (hp : p ≤ 0)
    (hI : bryantFirstIntegral n ξ h p = 1) :
    h + ξ * p =
      (n - 2) + 2 * h -
        Real.sqrt ((n - 2) ^ 2 * (ξ * h) +
          (n - 1) * h * (h + (n - 2))) := by
  have hm : 0 < n - 2 := by linarith
  have hquad := bryantFirstIntegral_one_quadraticIdentity hn hξ hh hI
  have hradicand :
      h * ((n - 1) * h + (n - 2) ^ 2 * ξ +
          (n - 2) ^ 2 + (n - 2)) =
        (n - 2) ^ 2 * (ξ * h) +
          (n - 1) * h * (h + (n - 2)) := by ring
  have hsquare :
      (-ξ * p + (n - 2) + h) ^ 2 =
        (n - 2) ^ 2 * (ξ * h) +
          (n - 1) * h * (h + (n - 2)) :=
    hquad.trans hradicand
  have hbase : 0 ≤ -ξ * p + (n - 2) + h := by
    have : 0 ≤ -ξ * p := mul_nonneg_of_nonpos_of_nonpos (by linarith) hp
    positivity
  have hsqrt :
      Real.sqrt ((n - 2) ^ 2 * (ξ * h) +
          (n - 1) * h * (h + (n - 2))) =
        -ξ * p + (n - 2) + h := by
    rw [← hsquare, Real.sqrt_sq_eq_abs, abs_of_nonneg hbase]
  rw [hsqrt]
  ring

/-- The exact scalar drift has a simple dissipative upper bound.  Once
`ξ * h` is bounded above and bounded away from zero, `sqrt_secant_lower`
turns this into a uniform negative linear coefficient for Gronwall. -/
theorem bryantFirstIntegral_one_tailScaleDrift_le_sqrt
    {n ξ h p : ℝ}
    (hn : 3 ≤ n) (hξ : 0 < ξ) (hh : 0 < h) (hp : p ≤ 0)
    (hI : bryantFirstIntegral n ξ h p = 1) :
    h + ξ * p ≤ (n - 2) + 2 * h - (n - 2) * Real.sqrt (ξ * h) := by
  have hm : 0 < n - 2 := by linarith
  have hy : 0 ≤ ξ * h := (mul_pos hξ hh).le
  have hextra : 0 ≤ (n - 1) * h * (h + (n - 2)) := by
    have hn1 : 0 < n - 1 := by linarith
    positivity
  have hsqrtBase :
      (n - 2) * Real.sqrt (ξ * h) =
        Real.sqrt ((n - 2) ^ 2 * (ξ * h)) := by
    rw [Real.sqrt_mul (sq_nonneg (n - 2))]
    rw [Real.sqrt_sq_eq_abs, abs_of_pos hm]
  have hsqrtle :
      (n - 2) * Real.sqrt (ξ * h) ≤
        Real.sqrt ((n - 2) ^ 2 * (ξ * h) +
          (n - 1) * h * (h + (n - 2))) := by
    rw [hsqrtBase]
    exact Real.sqrt_le_sqrt (by linarith)
  rw [bryantFirstIntegral_one_exactTailScaleDrift hn hξ hh hp hI]
  linarith

/-- Differential form of `bryantFirstIntegral_one_exactTailScaleDrift`.
It reduces tail trapping for an exact trajectory to a scalar differential
inequality for `ξ * h ξ`. -/
theorem bryantFirstIntegral_one_tailScale_hasDerivAt
    {n ξ : ℝ} {h p : ℝ → ℝ}
    (hn : 3 ≤ n) (hξ : 0 < ξ) (hh : 0 < h ξ) (hp : p ξ ≤ 0)
    (hI : bryantFirstIntegral n ξ (h ξ) (p ξ) = 1)
    (hhp : HasDerivAt h (p ξ) ξ) :
    HasDerivAt (fun x ↦ x * h x)
      ((n - 2) + 2 * h ξ -
        Real.sqrt ((n - 2) ^ 2 * (ξ * h ξ) +
          (n - 1) * h ξ * (h ξ + (n - 2)))) ξ := by
  have hprod := (hasDerivAt_id ξ).mul hhp
  have hdrift := bryantFirstIntegral_one_exactTailScaleDrift
    hn hξ hh hp hI
  have hprod' : HasDerivAt (fun x ↦ x * h x) (h ξ + ξ * p ξ) ξ := by
    simpa only [id_eq, one_mul] using! hprod
  exact hprod'.congr_deriv hdrift

/-- Quantitative Gronwall trapping for the exact Bryant tail scale on a
finite interval.  If `A ≤ ξ h ξ ≤ B` and `h ≤ η`, then `ξ h ξ` is dominated
by a stable linear equation with the explicit negative coefficient
`-(n-2)/(2√B)`.

This theorem packages the analytic step needed to remove the eventual
monotone-slope premise: combine the unconditional bound below, the existing
eventual lower bound, and `h → 0`, then send the lower-barrier error and `η`
to zero. -/
theorem bryantFirstIntegral_one_tailScale_le_gronwallBound
    {n T X A B η : ℝ} {h p : ℝ → ℝ}
    (hn : 3 ≤ n)
    (hA : 0 ≤ A) (hB : 0 < B)
    (hξ : ∀ t ∈ Set.Icc T X, 0 < t)
    (hh : ∀ t ∈ Set.Icc T X, 0 < h t)
    (hp : ∀ t ∈ Set.Icc T X, p t ≤ 0)
    (hI : ∀ t ∈ Set.Icc T X,
      bryantFirstIntegral n t (h t) (p t) = 1)
    (hhp : ∀ t ∈ Set.Icc T X, HasDerivAt h (p t) t)
    (hlower : ∀ t ∈ Set.Icc T X, A ≤ t * h t)
    (hupper : ∀ t ∈ Set.Icc T X, t * h t ≤ B)
    (hsmall : ∀ t ∈ Set.Icc T X, h t ≤ η) :
    ∀ x ∈ Set.Icc T X,
      x * h x ≤
        gronwallBound (T * h T) (-((n - 2) / (2 * Real.sqrt B)))
          ((n - 2) + 2 * η - (n - 2) * Real.sqrt A +
            ((n - 2) / (2 * Real.sqrt B)) * A) (x - T) := by
  let y : ℝ → ℝ := fun t ↦ t * h t
  let yd : ℝ → ℝ := fun t ↦ h t + t * p t
  let c : ℝ := (n - 2) / (2 * Real.sqrt B)
  let E : ℝ := (n - 2) + 2 * η - (n - 2) * Real.sqrt A + c * A
  have hm : 0 < n - 2 := by linarith
  have hsB : 0 < Real.sqrt B := Real.sqrt_pos.2 hB
  have hyderiv : ∀ t ∈ Set.Icc T X, HasDerivAt y (yd t) t := by
    intro t ht
    have hprod := (hasDerivAt_id t).mul (hhp t ht)
    simpa only [y, yd, id_eq, one_mul] using! hprod
  have hycont : ContinuousOn y (Set.Icc T X) := by
    intro t ht
    exact (hyderiv t ht).continuousAt.continuousWithinAt
  have hbound : ∀ t ∈ Set.Ico T X, yd t ≤ (-c) * y t + E := by
    intro t ht
    have htIcc : t ∈ Set.Icc T X := ⟨ht.1, ht.2.le⟩
    have hdrift := bryantFirstIntegral_one_tailScaleDrift_le_sqrt
      hn (hξ t htIcc) (hh t htIcc) (hp t htIcc) (hI t htIcc)
    have hsqrt := sqrt_secant_lower hA (hlower t htIcc)
      (hupper t htIcc) hB
    have hlinear :
        (n - 2) * Real.sqrt A + c * (y t - A) ≤
          (n - 2) * Real.sqrt (y t) := by
      calc
        (n - 2) * Real.sqrt A + c * (y t - A) =
            (n - 2) *
              (Real.sqrt A + (y t - A) / (2 * Real.sqrt B)) := by
                dsimp [c]
                field_simp [ne_of_gt hsB]
        _ ≤ (n - 2) * Real.sqrt (y t) :=
          mul_le_mul_of_nonneg_left hsqrt hm.le
    dsimp [yd, y] at hdrift ⊢
    dsimp [c, E] at hlinear ⊢
    nlinarith [hsmall t htIcc]
  have hliminf : ∀ t ∈ Set.Ico T X, ∀ r, yd t < r →
      ∃ᶠ z in nhdsWithin t (Set.Ioi t), (z - t)⁻¹ * (y z - y t) < r := by
    intro t ht r hr
    have htIcc : t ∈ Set.Icc T X := ⟨ht.1, ht.2.le⟩
    exact (hyderiv t htIcc).hasDerivWithinAt.liminf_right_slope_le hr
  have hG := le_gronwallBound_of_liminf_deriv_right_le
    hycont hliminf (show y T ≤ y T from le_rfl) hbound
  intro x hx
  simpa [y, c, E] using hG x hx

/-- A dimension-explicit global bound for the natural tail scale.  This is a
genuine dynamical consequence: the mean value theorem, monotonicity of `h`,
and the unit first integral control `x * h x` on every dyadic interval
`[x / 2, x]`.

Unlike the later limit `x * h x → 1`, this estimate needs no scale-slope
premise. -/
theorem bryantFirstIntegral_one_tailScaleBound_of_physicalDerivative
    {n R x : ℝ} {h p : ℝ → ℝ}
    (hn : 3 ≤ n) (hR : 0 < R) (hx : 2 * R ≤ x)
    (hh : ∀ ξ, R ≤ ξ → 0 < h ξ)
    (hh1 : ∀ ξ, R ≤ ξ → h ξ ≤ 1)
    (hp : ∀ ξ, R ≤ ξ → p ξ ≤ 0)
    (hI : ∀ ξ, R ≤ ξ → bryantFirstIntegral n ξ (h ξ) (p ξ) = 1)
    (hhp : ∀ ξ, R ≤ ξ → HasDerivAt h (p ξ) ξ) :
    x * h x ≤ 2 * ((n - 2) + 3) ^ 2 / (n - 2) ^ 2 := by
  have hm : 0 < n - 2 := by linarith
  have hm2 : 0 < (n - 2) ^ 2 := sq_pos_of_pos hm
  have hxpos : 0 < x := lt_of_lt_of_le (by positivity : 0 < 2 * R) hx
  have hhalfR : R ≤ x / 2 := by linarith
  have hxR : R ≤ x := by linarith
  have hcont : ContinuousOn h (Set.Ici R) := by
    intro t ht
    exact (hhp t ht).continuousAt.continuousWithinAt
  have hanti : AntitoneOn h (Set.Ici R) := by
    apply antitoneOn_of_deriv_nonpos (convex_Ici R) hcont
    · intro t ht
      have htR : R ≤ t := (by simpa only [interior_Ici, Set.mem_Ioi] using ht : R < t).le
      exact (hhp t htR).differentiableAt.differentiableWithinAt
    · intro t ht
      have htR : R ≤ t := (by simpa only [interior_Ici, Set.mem_Ioi] using ht : R < t).le
      rw [(hhp t htR).deriv]
      exact hp t htR
  have hcontIcc : ContinuousOn h (Set.Icc (x / 2) x) :=
    hcont.mono (by
      intro t ht
      exact hhalfR.trans ht.1)
  have hdiffIoo : DifferentiableOn ℝ h (Set.Ioo (x / 2) x) := by
    intro t ht
    exact (hhp t (hhalfR.trans ht.1.le)).differentiableAt.differentiableWithinAt
  obtain ⟨c, hc, hcderiv⟩ :=
    exists_deriv_eq_slope h (by linarith : x / 2 < x) hcontIcc hdiffIoo
  have hcR : R ≤ c := hhalfR.trans hc.1.le
  have hcDeriv : deriv h c = p c := (hhp c hcR).deriv
  have hcSlope : p c = (h x - h (x / 2)) / (x - x / 2) := by
    linarith
  have hden : x - x / 2 ≠ 0 := by linarith
  have hcSlopeMul : p c * (x - x / 2) = h x - h (x / 2) :=
    (eq_div_iff hden).mp hcSlope
  have hdrop_nonneg : 0 ≤ h (x / 2) - h x := by
    exact sub_nonneg.mpr (hanti hhalfR hxR (by linarith))
  have hdrop_one : h (x / 2) - h x ≤ 1 := by
    have := hh1 (x / 2) hhalfR
    have := hh x hxR
    linarith
  have hxpBound : x * (-p c) ≤ 2 := by
    nlinarith
  have hcpnonneg : 0 ≤ -p c := by linarith [hp c hcR]
  have hcpBound : -c * p c ≤ 2 := by
    have hcx : c ≤ x := hc.2.le
    have := mul_le_mul_of_nonneg_right hcx hcpnonneg
    nlinarith
  have hbase0 : 0 ≤ -c * p c + (n - 2) + h c := by
    have hcneg : 0 ≤ -c * p c := by
      have hcpos : 0 < c := lt_of_lt_of_le hR hcR
      exact mul_nonneg_of_nonpos_of_nonpos (by linarith) (hp c hcR)
    nlinarith [hh c hcR]
  have hbaseUpper : -c * p c + (n - 2) + h c ≤ (n - 2) + 3 := by
    have := hh1 c hcR
    linarith
  have hbaseSquare :
      (-c * p c + (n - 2) + h c) ^ 2 ≤ ((n - 2) + 3) ^ 2 := by
    have hprod : 0 ≤
        (((n - 2) + 3) - (-c * p c + (n - 2) + h c)) *
          (((n - 2) + 3) + (-c * p c + (n - 2) + h c)) := by
      exact mul_nonneg (by linarith) (by linarith)
    nlinarith
  have hcpos : 0 < c := lt_of_lt_of_le hR hcR
  have hquad := bryantFirstIntegral_one_quadraticIdentity
    hn hcpos (hh c hcR) (hI c hcR)
  have hextra :
      0 ≤ h c * ((n - 1) * h c + (n - 2) ^ 2 + (n - 2)) := by
    have hn1 : 0 < n - 1 := by linarith
    have hin : 0 ≤ (n - 1) * h c + (n - 2) ^ 2 + (n - 2) := by
      have hterm : 0 ≤ (n - 1) * h c :=
        mul_nonneg hn1.le (hh c hcR).le
      nlinarith [sq_nonneg (n - 2)]
    exact mul_nonneg (hh c hcR).le hin
  have hcMain :
      (n - 2) ^ 2 * c * h c ≤
        (-c * p c + (n - 2) + h c) ^ 2 := by
    nlinarith
  have hhcx : h x ≤ h c := hanti hcR hxR hc.2.le
  have hscaleHalf : (x / 2) * h x ≤ c * h c := by
    have hhalf_nonneg : 0 ≤ x / 2 := by positivity
    have hc_nonneg : 0 ≤ c := hcpos.le
    calc
      (x / 2) * h x ≤ (x / 2) * h c :=
        mul_le_mul_of_nonneg_left hhcx hhalf_nonneg
      _ ≤ c * h c := mul_le_mul_of_nonneg_right hc.1.le (hh c hcR).le
  rw [le_div_iff₀ hm2]
  have := mul_le_mul_of_nonneg_left hscaleHalf hm2.le
  nlinarith

/-- Every global physical unit-level trajectory with `h' = p` satisfies
`h ξ → 0`.  This closes the qualitative `h → 0` gap without assuming a
Newton tube or an a priori tail rate. -/
theorem bryantFirstIntegral_one_h_tendsto_zero_of_physicalDerivative
    {n R : ℝ} {h p : ℝ → ℝ}
    (hn : 3 ≤ n) (hR : 0 < R)
    (hh : ∀ ξ, R ≤ ξ → 0 < h ξ)
    (hh1 : ∀ ξ, R ≤ ξ → h ξ ≤ 1)
    (hp : ∀ ξ, R ≤ ξ → p ξ ≤ 0)
    (hI : ∀ ξ, R ≤ ξ → bryantFirstIntegral n ξ (h ξ) (p ξ) = 1)
    (hhp : ∀ ξ, R ≤ ξ → HasDerivAt h (p ξ) ξ) :
    Filter.Tendsto h Filter.atTop (nhds 0) := by
  let C : ℝ := 2 * ((n - 2) + 3) ^ 2 / (n - 2) ^ 2
  have hξ : ∀ᶠ ξ : ℝ in Filter.atTop, 2 * R ≤ ξ :=
    Filter.eventually_ge_atTop (2 * R)
  have hpos : ∀ᶠ ξ : ℝ in Filter.atTop, 0 ≤ h ξ := by
    filter_upwards [hξ] with ξ hξ'
    exact (hh ξ (by linarith)).le
  have hupper : ∀ᶠ ξ : ℝ in Filter.atTop, h ξ ≤ C / ξ := by
    filter_upwards [hξ] with ξ hξ'
    have hxpos : 0 < ξ := lt_of_lt_of_le (by positivity : 0 < 2 * R) hξ'
    have hscale := bryantFirstIntegral_one_tailScaleBound_of_physicalDerivative
      hn hR hξ' hh hh1 hp hI hhp
    apply (le_div_iff₀ hxpos).2
    simpa [C, mul_comm] using hscale
  apply squeeze_zero' hpos hupper
  exact Filter.Tendsto.const_div_atTop Filter.tendsto_id C

/-- A monotone nonpositive slope has a quantitative dyadic scale bound.
This elementary estimate is the precise Tauberian step which turns
`h → 0` into `ξ * p ξ → 0`. -/
theorem scaleSlope_abs_le_dyadicDrop_of_monotoneSlope
    {R x : ℝ} {h p : ℝ → ℝ}
    (hR : 0 < R) (hx : 2 * R ≤ x)
    (hp : ∀ ξ, R ≤ ξ → p ξ ≤ 0)
    (hhp : ∀ ξ, R ≤ ξ → HasDerivAt h (p ξ) ξ)
    (hpmono : MonotoneOn p (Set.Ici R)) :
    |x * p x| ≤ 2 * (h (x / 2) - h x) := by
  have hxpos : 0 < x := lt_of_lt_of_le (by positivity : 0 < 2 * R) hx
  have hhalfR : R ≤ x / 2 := by linarith
  have hxR : R ≤ x := by linarith
  have hcontIcc : ContinuousOn h (Set.Icc (x / 2) x) := by
    intro t ht
    exact (hhp t (hhalfR.trans ht.1)).continuousAt.continuousWithinAt
  have hdiffIoo : DifferentiableOn ℝ h (Set.Ioo (x / 2) x) := by
    intro t ht
    exact (hhp t (hhalfR.trans ht.1.le)).differentiableAt.differentiableWithinAt
  obtain ⟨c, hc, hcderiv⟩ :=
    exists_deriv_eq_slope h (by linarith : x / 2 < x) hcontIcc hdiffIoo
  have hcR : R ≤ c := hhalfR.trans hc.1.le
  have hcSlope : p c = (h x - h (x / 2)) / (x - x / 2) := by
    rw [← (hhp c hcR).deriv]
    exact hcderiv
  have hden : x - x / 2 ≠ 0 := by linarith
  have hcSlopeMul : p c * (x - x / 2) = h x - h (x / 2) :=
    (eq_div_iff hden).mp hcSlope
  have hpcx : p c ≤ p x := hpmono hcR hxR hc.2.le
  have hpx : p x ≤ 0 := hp x hxR
  rw [abs_of_nonpos (mul_nonpos_of_nonneg_of_nonpos hxpos.le hpx)]
  nlinarith

/-- If the physical slope is eventually monotone increasing, the scale slope
`ξ * p ξ` tends to zero.  The hypothesis is weaker and more geometric than
assuming the desired scale-slope limit directly; it can in principle be
certified by a tail trapping/curvature argument. -/
theorem scaleSlope_tendsto_zero_of_monotoneSlope
    {R : ℝ} {h p : ℝ → ℝ}
    (hR : 0 < R)
    (hp : ∀ ξ, R ≤ ξ → p ξ ≤ 0)
    (hhp : ∀ ξ, R ≤ ξ → HasDerivAt h (p ξ) ξ)
    (hpmono : MonotoneOn p (Set.Ici R))
    (hh0 : Filter.Tendsto h Filter.atTop (nhds 0)) :
    Filter.Tendsto (fun ξ ↦ ξ * p ξ) Filter.atTop (nhds 0) := by
  have hhalfTop : Filter.Tendsto (fun ξ : ℝ ↦ ξ / 2)
      Filter.atTop Filter.atTop := by
    simpa [div_eq_mul_inv, mul_comm] using
      (Filter.tendsto_id.const_mul_atTop (by norm_num : 0 < (2 : ℝ)⁻¹))
  have hhhalf0 : Filter.Tendsto (fun ξ : ℝ ↦ h (ξ / 2))
      Filter.atTop (nhds 0) := hh0.comp hhalfTop
  have hright : Filter.Tendsto
      (fun ξ : ℝ ↦ 2 * (h (ξ / 2) - h ξ)) Filter.atTop (nhds 0) := by
    simpa using (hhhalf0.sub hh0).const_mul 2
  have hx : ∀ᶠ ξ : ℝ in Filter.atTop, 2 * R ≤ ξ :=
    Filter.eventually_ge_atTop (2 * R)
  have hbound : ∀ᶠ ξ : ℝ in Filter.atTop,
      |ξ * p ξ| ≤ 2 * (h (ξ / 2) - h ξ) := by
    filter_upwards [hx] with ξ hξ
    exact scaleSlope_abs_le_dyadicDrop_of_monotoneSlope
      hR hξ hp hhp hpmono
  have habs0 : Filter.Tendsto (fun ξ : ℝ ↦ |ξ * p ξ|)
      Filter.atTop (nhds 0) :=
    squeeze_zero' (Filter.Eventually.of_forall fun ξ ↦ abs_nonneg _)
      hbound hright
  rw [tendsto_iff_dist_tendsto_zero]
  simpa [Real.dist_eq] using habs0

/-- Exact denominator-free remainder identity at the unit first-integral
level.  It is the algebraic source of all estimates in this file. -/
theorem bryantFirstIntegral_one_exactTailRemainder
    {n ξ h p : ℝ}
    (hn : 3 ≤ n) (hξ : 0 < ξ) (hh : 0 < h)
    (hI : bryantFirstIntegral n ξ h p = 1) :
    (n - 2) ^ 2 * (ξ * h - 1) =
      (ξ * p) ^ 2 - 2 * (ξ * p) * (n - 2 + h) -
        (n - 2) * (n - 3) * h - (n - 2) * h ^ 2 := by
  have hquad := bryantFirstIntegral_one_quadraticIdentity hn hξ hh hI
  nlinarith

/-- A sharp first-order absolute remainder bound.  The right-hand side
contains only `h` and the scale slope `ξ * p`; it tends to zero as soon as
both of those quantities do. -/
theorem bryantFirstIntegral_one_tailRemainderBound
    {n ξ h p : ℝ}
    (hn : 3 ≤ n) (hξ : 0 < ξ) (hh : 0 < h) (hh1 : h ≤ 1)
    (hI : bryantFirstIntegral n ξ h p = 1) :
    |ξ * h - 1| ≤
      h + ((ξ * p) ^ 2 + 2 * (n - 1) * |ξ * p|) / (n - 2) ^ 2 := by
  have hm : 0 < n - 2 := by linarith
  have hm2 : 0 < (n - 2) ^ 2 := sq_pos_of_pos hm
  have hexact := bryantFirstIntegral_one_exactTailRemainder hn hξ hh hI
  have habs :
      (n - 2) ^ 2 * |ξ * h - 1| =
        |(ξ * p) ^ 2 - 2 * (ξ * p) * (n - 2 + h) -
          (n - 2) * (n - 3) * h - (n - 2) * h ^ 2| := by
    calc
      (n - 2) ^ 2 * |ξ * h - 1| =
          |(n - 2) ^ 2| * |ξ * h - 1| := by rw [abs_of_pos hm2]
      _ = |(n - 2) ^ 2 * (ξ * h - 1)| := (abs_mul _ _).symm
      _ = |(ξ * p) ^ 2 - 2 * (ξ * p) * (n - 2 + h) -
          (n - 2) * (n - 3) * h - (n - 2) * h ^ 2| :=
        congrArg abs hexact
  have hnp : 0 ≤ n - 3 := by linarith
  have hmh : 0 ≤ n - 2 + h := by positivity
  have hbound :
      |(ξ * p) ^ 2 - 2 * (ξ * p) * (n - 2 + h) -
          (n - 2) * (n - 3) * h - (n - 2) * h ^ 2| ≤
        (ξ * p) ^ 2 + 2 * (n - 1) * |ξ * p| + (n - 2) ^ 2 * h := by
    let a : ℝ := (ξ * p) ^ 2
    let b : ℝ := 2 * (ξ * p) * (n - 2 + h)
    let c : ℝ := (n - 2) * (n - 3) * h
    let d : ℝ := (n - 2) * h ^ 2
    calc
      |(ξ * p) ^ 2 - 2 * (ξ * p) * (n - 2 + h) -
          (n - 2) * (n - 3) * h - (n - 2) * h ^ 2| ≤
          |(ξ * p) ^ 2| + |2 * (ξ * p) * (n - 2 + h)| +
            |(n - 2) * (n - 3) * h| + |(n - 2) * h ^ 2| := by
              change |a - b - c - d| ≤ |a| + |b| + |c| + |d|
              calc
                |a - b - c - d| ≤ |a - b - c| + |d| := abs_sub _ _
                _ ≤ (|a - b| + |c|) + |d| :=
                  by linarith [abs_sub (a - b) c]
                _ ≤ ((|a| + |b|) + |c|) + |d| :=
                  by linarith [abs_sub a b]
      _ = (ξ * p) ^ 2 + 2 * |ξ * p| * (n - 2 + h) +
            (n - 2) * (n - 3) * h + (n - 2) * h ^ 2 := by
              rw [abs_sq]
              simp only [abs_mul, abs_of_nonneg (show 0 ≤ (2 : ℝ) by norm_num),
                abs_of_nonneg hmh, abs_of_nonneg hm.le, abs_of_nonneg hnp,
                abs_of_nonneg hh.le, abs_sq]
      _ ≤ (ξ * p) ^ 2 + 2 * (n - 1) * |ξ * p| +
            (n - 2) ^ 2 * h := by
              have hpabs : 0 ≤ |ξ * p| := abs_nonneg _
              have hh2 : h ^ 2 ≤ h := by nlinarith
              nlinarith
  rw [show h + ((ξ * p) ^ 2 + 2 * (n - 1) * |ξ * p|) / (n - 2) ^ 2 =
      ((n - 2) ^ 2 * h + ((ξ * p) ^ 2 + 2 * (n - 1) * |ξ * p|)) /
        (n - 2) ^ 2 by field_simp]
  apply (le_div_iff₀ hm2).2
  calc
    |ξ * h - 1| * (n - 2) ^ 2 =
        (n - 2) ^ 2 * |ξ * h - 1| := by ring
    _ =
        |(ξ * p) ^ 2 - 2 * (ξ * p) * (n - 2 + h) -
          (n - 2) * (n - 3) * h - (n - 2) * h ^ 2| := habs
    _ ≤ (ξ * p) ^ 2 + 2 * (n - 1) * |ξ * p| +
          (n - 2) ^ 2 * h := hbound
    _ = (n - 2) ^ 2 * h +
          ((ξ * p) ^ 2 + 2 * (n - 1) * |ξ * p|) := by ring

/-- A bounded scale slope gives an explicit `O(ξ⁻¹)` bound for `h`.
No sign assumption on `p` is needed. -/
theorem bryantFirstIntegral_one_hDecayBound
    {n ξ h p B : ℝ}
    (hn : 3 ≤ n) (hξ : 0 < ξ) (hh : 0 < h) (hh1 : h ≤ 1)
    (hB : |ξ * p| ≤ B)
    (hI : bryantFirstIntegral n ξ h p = 1) :
    h ≤ (B + (n - 2) + 1) ^ 2 / ((n - 2) ^ 2 * ξ) := by
  have hm : 0 < n - 2 := by linarith
  have hm2 : 0 < (n - 2) ^ 2 := sq_pos_of_pos hm
  have hB0 : 0 ≤ B := (abs_nonneg _).trans hB
  have hquad := bryantFirstIntegral_one_quadraticIdentity hn hξ hh hI
  have hnonneg :
      0 ≤ h * ((n - 1) * h + (n - 2) ^ 2 + (n - 2)) := by
    have hn1 : 0 < n - 1 := by linarith
    have : 0 ≤ (n - 1) * h + (n - 2) ^ 2 + (n - 2) := by
      positivity
    exact mul_nonneg hh.le this
  have hmain :
      (n - 2) ^ 2 * ξ * h ≤ (-ξ * p + (n - 2) + h) ^ 2 := by
    nlinarith
  have habslinear :
      |-ξ * p + (n - 2) + h| ≤ B + (n - 2) + 1 := by
    calc
      |-ξ * p + (n - 2) + h| ≤ |-ξ * p + (n - 2)| + |h| := abs_add_le _ _
      _ ≤ (|-ξ * p| + |n - 2|) + |h| :=
        by linarith [abs_add_le (-ξ * p) (n - 2)]
      _ = |ξ * p| + (n - 2) + h := by
        have hneg : -ξ * p = -(ξ * p) := by ring
        rw [hneg, abs_neg, abs_of_pos hm, abs_of_pos hh]
      _ ≤ B + (n - 2) + 1 := by linarith
  have hsquare :
      (-ξ * p + (n - 2) + h) ^ 2 ≤ (B + (n - 2) + 1) ^ 2 := by
    have hC : 0 ≤ B + (n - 2) + 1 := by positivity
    have ha_le : -ξ * p + (n - 2) + h ≤ B + (n - 2) + 1 :=
      (le_abs_self _).trans habslinear
    have ha_ge : -(B + (n - 2) + 1) ≤ -ξ * p + (n - 2) + h :=
      (neg_le_neg habslinear).trans (neg_abs_le _)
    have hprod : 0 ≤
        ((B + (n - 2) + 1) - (-ξ * p + (n - 2) + h)) *
          ((B + (n - 2) + 1) + (-ξ * p + (n - 2) + h)) := by
      exact mul_nonneg (by linarith) (by linarith)
    nlinarith
  rw [le_div_iff₀ (mul_pos hm2 hξ)]
  nlinarith

/-- Eventual boundedness of `ξ * p ξ` is the precise extra trapping input
needed here to deduce `h ξ → 0` algebraically from the unit first integral. -/
theorem bryantFirstIntegral_one_h_tendsto_zero_of_scaleSlopeBound
    {n B : ℝ} {h p : ℝ → ℝ}
    (hn : 3 ≤ n)
    (hh : ∀ᶠ ξ : ℝ in Filter.atTop, 0 < h ξ)
    (hh1 : ∀ᶠ ξ : ℝ in Filter.atTop, h ξ ≤ 1)
    (hB : ∀ᶠ ξ : ℝ in Filter.atTop, |ξ * p ξ| ≤ B)
    (hI : ∀ᶠ ξ : ℝ in Filter.atTop,
      bryantFirstIntegral n ξ (h ξ) (p ξ) = 1) :
    Filter.Tendsto h Filter.atTop (nhds 0) := by
  have hξ : ∀ᶠ ξ : ℝ in Filter.atTop, 0 < ξ := Filter.eventually_gt_atTop 0
  let C : ℝ := (B + (n - 2) + 1) ^ 2 / (n - 2) ^ 2
  have hupper : ∀ᶠ ξ : ℝ in Filter.atTop, h ξ ≤ C / ξ := by
    filter_upwards [hξ, hh, hh1, hB, hI] with ξ hξ' hh' hh1' hB' hI'
    have hd := bryantFirstIntegral_one_hDecayBound hn hξ' hh' hh1' hB' hI'
    dsimp [C]
    have hm0 : n - 2 ≠ 0 := ne_of_gt (by linarith)
    have hξ0 : ξ ≠ 0 := ne_of_gt hξ'
    calc
      h ξ ≤ (B + (n - 2) + 1) ^ 2 / ((n - 2) ^ 2 * ξ) := hd
      _ = ((B + (n - 2) + 1) ^ 2 / (n - 2) ^ 2) / ξ := by
        field_simp [hm0, hξ0]
  apply squeeze_zero' (hh.mono fun _ hx ↦ hx.le) hupper
  exact Filter.Tendsto.const_div_atTop Filter.tendsto_id C

/-- The first-order Bryant asymptotics, conditional on the minimal scale-slope
limit used by the exact remainder identity.  The theorem supplies both limits
and retains the quantitative eventual error bound. -/
theorem bryantFirstIntegral_one_tailAsymptotics_of_scaleSlope_tendsto_zero
    {n : ℝ} {h p : ℝ → ℝ}
    (hn : 3 ≤ n)
    (hh : ∀ᶠ ξ : ℝ in Filter.atTop, 0 < h ξ)
    (hh1 : ∀ᶠ ξ : ℝ in Filter.atTop, h ξ ≤ 1)
    (hI : ∀ᶠ ξ : ℝ in Filter.atTop,
      bryantFirstIntegral n ξ (h ξ) (p ξ) = 1)
    (hp0 : Filter.Tendsto (fun ξ ↦ ξ * p ξ) Filter.atTop (nhds 0)) :
    Filter.Tendsto h Filter.atTop (nhds 0) ∧
      Filter.Tendsto (fun ξ ↦ ξ * h ξ) Filter.atTop (nhds 1) ∧
      (∀ᶠ ξ : ℝ in Filter.atTop,
        |ξ * h ξ - 1| ≤ h ξ +
          ((ξ * p ξ) ^ 2 + 2 * (n - 1) * |ξ * p ξ|) / (n - 2) ^ 2) := by
  have hpB : ∀ᶠ ξ : ℝ in Filter.atTop, |ξ * p ξ| ≤ 1 := by
    have := (Metric.tendsto_nhds.1 hp0) 1 (by norm_num)
    filter_upwards [this] with ξ hdist
    simpa [Real.dist_eq] using hdist.le
  have hh0 := bryantFirstIntegral_one_h_tendsto_zero_of_scaleSlopeBound
    hn hh hh1 hpB hI
  have hξ : ∀ᶠ ξ : ℝ in Filter.atTop, 0 < ξ := Filter.eventually_gt_atTop 0
  have hrem : ∀ᶠ ξ : ℝ in Filter.atTop,
      |ξ * h ξ - 1| ≤ h ξ +
        ((ξ * p ξ) ^ 2 + 2 * (n - 1) * |ξ * p ξ|) / (n - 2) ^ 2 := by
    filter_upwards [hξ, hh, hh1, hI] with ξ hξ' hh' hh1' hI'
    exact bryantFirstIntegral_one_tailRemainderBound hn hξ' hh' hh1' hI'
  have hq2 : Filter.Tendsto (fun ξ ↦ (ξ * p ξ) ^ 2)
      Filter.atTop (nhds 0) := by simpa using hp0.pow 2
  have habsq : Filter.Tendsto (fun ξ ↦ |ξ * p ξ|)
      Filter.atTop (nhds 0) := by simpa using hp0.abs
  have hright : Filter.Tendsto
      (fun ξ ↦ h ξ +
        ((ξ * p ξ) ^ 2 + 2 * (n - 1) * |ξ * p ξ|) / (n - 2) ^ 2)
      Filter.atTop (nhds 0) := by
    convert hh0.add ((hq2.add (habsq.const_mul (2 * (n - 1)))).div_const
      ((n - 2) ^ 2)) using 1
    all_goals simp
  have habserr : Filter.Tendsto (fun ξ ↦ |ξ * h ξ - 1|)
      Filter.atTop (nhds 0) :=
    squeeze_zero' (Filter.Eventually.of_forall fun ξ ↦ abs_nonneg _)
      hrem hright
  have hscale : Filter.Tendsto (fun ξ ↦ ξ * h ξ)
      Filter.atTop (nhds 1) := by
    rw [tendsto_iff_dist_tendsto_zero]
    simpa [Real.dist_eq] using habserr
  exact ⟨hh0, hscale, hrem⟩

/-- The Gronwall trapping argument removes the scale-slope premise from the
upper tail estimate: every number strictly larger than one is eventually an
upper bound for `ξ * h ξ`. -/
theorem bryantFirstIntegral_one_eventually_tailScale_lt_of_physicalDerivative
    {n R L : ℝ} {h p : ℝ → ℝ}
    (hn : 3 ≤ n) (hR : 0 < R) (hL : 1 < L)
    (hh : ∀ ξ, R ≤ ξ → 0 < h ξ)
    (hh1 : ∀ ξ, R ≤ ξ → h ξ ≤ 1)
    (hp : ∀ ξ, R ≤ ξ → p ξ ≤ 0)
    (hI : ∀ ξ, R ≤ ξ → bryantFirstIntegral n ξ (h ξ) (p ξ) = 1)
    (hhp : ∀ ξ, R ≤ ξ → HasDerivAt h (p ξ) ξ) :
    ∀ᶠ ξ : ℝ in Filter.atTop, ξ * h ξ < L := by
  let m : ℝ := n - 2
  let B : ℝ := 2 * (m + 3) ^ 2 / m ^ 2
  have hm : 0 < m := by dsimp [m]; linarith
  have hm2 : 0 < m ^ 2 := sq_pos_of_pos hm
  have hB : 0 < B := by
    dsimp [B]
    positivity
  have hsB : 0 < Real.sqrt B := Real.sqrt_pos.2 hB
  let gap : ℝ := L - 1
  have hgap : 0 < gap := by dsimp [gap]; linarith
  let δ : ℝ := min (1 / 2) (gap / (8 * Real.sqrt B))
  have hδ : 0 < δ := by
    dsimp [δ]
    exact lt_min (by norm_num) (div_pos hgap (mul_pos (by norm_num) hsB))
  have hδhalf : δ ≤ 1 / 2 := by
    dsimp [δ]
    exact min_le_left _ _
  have hδ1 : δ ≤ 1 := by linarith
  have hδgap : δ ≤ gap / (8 * Real.sqrt B) := by
    dsimp [δ]
    exact min_le_right _ _
  let c : ℝ := m / (2 * Real.sqrt B)
  have hc : 0 < c := by
    dsimp [c]
    exact div_pos hm (mul_pos (by norm_num) hsB)
  let η : ℝ := c * gap / 8
  have hη : 0 < η := by
    dsimp [η]
    positivity
  let A : ℝ := (1 - δ) ^ 2
  have hA : 0 ≤ A := by dsimp [A]; positivity
  have hsqrtA : Real.sqrt A = 1 - δ := by
    dsimp [A]
    rw [Real.sqrt_sq_eq_abs, abs_of_nonneg (by linarith)]
  have hh0 := bryantFirstIntegral_one_h_tendsto_zero_of_physicalDerivative
    hn hR hh hh1 hp hI hhp
  have hRtop : ∀ᶠ ξ : ℝ in Filter.atTop, R ≤ ξ :=
    Filter.eventually_ge_atTop R
  have hhe : ∀ᶠ ξ : ℝ in Filter.atTop, 0 < h ξ :=
    hRtop.mono fun ξ hξ ↦ hh ξ hξ
  have hh1e : ∀ᶠ ξ : ℝ in Filter.atTop, h ξ ≤ 1 :=
    hRtop.mono fun ξ hξ ↦ hh1 ξ hξ
  have hpe : ∀ᶠ ξ : ℝ in Filter.atTop, p ξ ≤ 0 :=
    hRtop.mono fun ξ hξ ↦ hp ξ hξ
  have hIe : ∀ᶠ ξ : ℝ in Filter.atTop,
      bryantFirstIntegral n ξ (h ξ) (p ξ) = 1 :=
    hRtop.mono fun ξ hξ ↦ hI ξ hξ
  have hlower : ∀ᶠ ξ : ℝ in Filter.atTop, A ≤ ξ * h ξ := by
    simpa [A] using bryantFirstIntegral_one_eventually_tailScaleLower
      hn hhe hh1e hpe hIe hh0 hδ hδ1
  have hsmall : ∀ᶠ ξ : ℝ in Filter.atTop, h ξ ≤ η := by
    have he := (Metric.tendsto_nhds.1 hh0) η hη
    filter_upwards [he] with ξ hdist
    rw [Real.dist_eq, sub_zero] at hdist
    exact (le_abs_self (h ξ)).trans hdist.le
  have htwoR : ∀ᶠ ξ : ℝ in Filter.atTop, 2 * R ≤ ξ :=
    Filter.eventually_ge_atTop (2 * R)
  have htail : ∀ᶠ ξ : ℝ in Filter.atTop,
      2 * R ≤ ξ ∧ h ξ ≤ η ∧ A ≤ ξ * h ξ := by
    filter_upwards [htwoR, hsmall, hlower] with ξ h2 hη' hA'
    exact ⟨h2, hη', hA'⟩
  rcases Filter.eventually_atTop.1 htail with ⟨T, hT⟩
  have hTdata := hT T le_rfl
  have hTpos : 0 < T := lt_of_lt_of_le (by positivity : 0 < 2 * R) hTdata.1
  have hTscale : T * h T ≤ B := by
    simpa [B, m] using
      (bryantFirstIntegral_one_tailScaleBound_of_physicalDerivative
        hn hR hTdata.1 hh hh1 hp hI hhp)
  let E : ℝ := m + 2 * η - m * Real.sqrt A + c * A
  have hE : 0 ≤ E := by
    have hA1 : A ≤ 1 := by
      dsimp [A]
      nlinarith
    dsimp [E]
    rw [hsqrtA]
    have : 0 ≤ c * A := mul_nonneg hc.le hA
    nlinarith
  have hEdiv : E / c = A + 2 * Real.sqrt B * δ + 2 * η / c := by
    have hmc : m = 2 * Real.sqrt B * c := by
      dsimp [c]
      field_simp [ne_of_gt hsB]
    apply (div_eq_iff (ne_of_gt hc)).2
    calc
      E = m * δ + 2 * η + c * A := by
        dsimp [E]
        rw [hsqrtA]
        ring
      _ = (A + 2 * Real.sqrt B * δ + 2 * η / c) * c := by
        rw [hmc]
        field_simp [ne_of_gt hc]
        ring
  have hAle : A ≤ 1 := by
    dsimp [A]
    nlinarith
  have hδterm : 2 * Real.sqrt B * δ ≤ gap / 4 := by
    have hden : 0 < 8 * Real.sqrt B := mul_pos (by norm_num) hsB
    have := (le_div_iff₀ hden).mp hδgap
    nlinarith
  have hηterm : 2 * η / c = gap / 4 := by
    dsimp [η]
    field_simp [ne_of_gt hc]
    ring
  have hEquilibrium : E / c ≤ 1 + gap / 2 := by
    rw [hEdiv, hηterm]
    linarith
  have hshift : Filter.Tendsto (fun ξ : ℝ ↦ ξ - T)
      Filter.atTop Filter.atTop := by
    simpa [sub_eq_add_neg] using
      (Filter.tendsto_atTop_add_const_right Filter.atTop (-T) Filter.tendsto_id)
  have hcshift : Filter.Tendsto (fun ξ : ℝ ↦ c * (ξ - T))
      Filter.atTop Filter.atTop := hshift.const_mul_atTop hc
  have hexp0 : Filter.Tendsto
      (fun ξ : ℝ ↦ B * Real.exp (-c * (ξ - T)))
      Filter.atTop (nhds 0) := by
    have he := Real.tendsto_exp_neg_atTop_nhds_zero.comp hcshift
    have he' : Filter.Tendsto (fun ξ : ℝ ↦ Real.exp (-c * (ξ - T)))
        Filter.atTop (nhds 0) := by
      simpa [Function.comp_def] using he
    simpa using he'.const_mul B
  have hexpsmall : ∀ᶠ ξ : ℝ in Filter.atTop,
      B * Real.exp (-c * (ξ - T)) < gap / 2 :=
    (tendsto_order.1 hexp0).2 (gap / 2) (by linarith)
  have hafterT : ∀ᶠ ξ : ℝ in Filter.atTop, T ≤ ξ :=
    Filter.eventually_ge_atTop T
  filter_upwards [hafterT, hexpsmall] with x hxT hexpsmall'
  have hGraw := bryantFirstIntegral_one_tailScale_le_gronwallBound
    (n := n) (T := T) (X := x) (A := A) (B := B) (η := η)
    hn hA hB
    (fun t ht ↦ lt_of_lt_of_le hTpos ht.1)
    (fun t ht ↦ hh t (by linarith [hTdata.1, ht.1]))
    (fun t ht ↦ hp t (by linarith [hTdata.1, ht.1]))
    (fun t ht ↦ hI t (by linarith [hTdata.1, ht.1]))
    (fun t ht ↦ hhp t (by linarith [hTdata.1, ht.1]))
    (fun t ht ↦ (hT t ht.1).2.2)
    (fun t ht ↦ by
      simpa [B, m] using
        (bryantFirstIntegral_one_tailScaleBound_of_physicalDerivative
          hn hR (hT t ht.1).1 hh hh1 hp hI hhp))
    (fun t ht ↦ (hT t ht.1).2.1) x ⟨hxT, le_rfl⟩
  have hG : x * h x ≤ gronwallBound (T * h T) (-c) E (x - T) := by
    simpa [c, E, m] using hGraw
  rw [gronwallBound_of_K_ne_0 (neg_ne_zero.mpr (ne_of_gt hc))] at hG
  let q : ℝ := Real.exp (-c * (x - T))
  have hq0 : 0 ≤ q := by dsimp [q]; exact (Real.exp_pos _).le
  have hq1 : q ≤ 1 := by
    dsimp [q]
    exact Real.exp_le_one_iff.mpr (by nlinarith)
  have hterm : E / -c * (q - 1) = E / c * (1 - q) := by
    field_simp [ne_of_gt hc]
    ring
  change x * h x ≤ T * h T * q + E / -c * (q - 1) at hG
  rw [hterm] at hG
  have hfirst : T * h T * q ≤ B * q :=
    mul_le_mul_of_nonneg_right hTscale hq0
  have hEdiv0 : 0 ≤ E / c := div_nonneg hE hc.le
  have hsecond : E / c * (1 - q) ≤ E / c := by
    nlinarith [mul_nonneg hEdiv0 hq0]
  have hupperG : x * h x ≤ B * q + E / c := by linarith
  have hqexp : B * q < gap / 2 := by simpa [q] using hexpsmall'
  dsimp [gap] at hgap ⊢
  dsimp [gap] at hqexp hEquilibrium
  linarith

/-- Unconditional first-order tail scale for every global physical unit-level
trajectory.  No monotonicity of `p`, scale-slope limit, or tail ansatz is
assumed. -/
theorem bryantFirstIntegral_one_tailScale_tendsto_one_of_physicalDerivative
    {n R : ℝ} {h p : ℝ → ℝ}
    (hn : 3 ≤ n) (hR : 0 < R)
    (hh : ∀ ξ, R ≤ ξ → 0 < h ξ)
    (hh1 : ∀ ξ, R ≤ ξ → h ξ ≤ 1)
    (hp : ∀ ξ, R ≤ ξ → p ξ ≤ 0)
    (hI : ∀ ξ, R ≤ ξ → bryantFirstIntegral n ξ (h ξ) (p ξ) = 1)
    (hhp : ∀ ξ, R ≤ ξ → HasDerivAt h (p ξ) ξ) :
    Filter.Tendsto (fun ξ ↦ ξ * h ξ) Filter.atTop (nhds 1) := by
  have hh0 := bryantFirstIntegral_one_h_tendsto_zero_of_physicalDerivative
    hn hR hh hh1 hp hI hhp
  have hRtop : ∀ᶠ ξ : ℝ in Filter.atTop, R ≤ ξ :=
    Filter.eventually_ge_atTop R
  have hquad : ∀ᶠ ξ : ℝ in Filter.atTop,
      (1 - h ξ) ^ 2 ≤ ξ * h ξ := by
    filter_upwards [hRtop] with ξ hξ
    exact bryantFirstIntegral_one_hQuadraticBound hn (lt_of_lt_of_le hR hξ)
      (hh ξ hξ) (hh1 ξ hξ) (hp ξ hξ) (hI ξ hξ)
  have hlowerLimit : Filter.Tendsto (fun ξ ↦ (1 - h ξ) ^ 2)
      Filter.atTop (nhds 1) := by
    simpa using (hh0.const_sub 1).pow 2
  refine tendsto_order.2 ⟨?_, ?_⟩
  · intro l hl
    have he := (tendsto_order.1 hlowerLimit).1 l hl
    filter_upwards [he, hquad] with ξ hlower hq
    exact hlower.trans_le hq
  · intro L hL
    exact bryantFirstIntegral_one_eventually_tailScale_lt_of_physicalDerivative
      hn hR hL hh hh1 hp hI hhp

/-- Once the unconditional scale limit is known, the positive square-root
branch of the first integral forces the scale slope `ξ * p ξ` to vanish. -/
theorem bryantFirstIntegral_one_scaleSlope_tendsto_zero_of_physicalDerivative
    {n R : ℝ} {h p : ℝ → ℝ}
    (hn : 3 ≤ n) (hR : 0 < R)
    (hh : ∀ ξ, R ≤ ξ → 0 < h ξ)
    (hh1 : ∀ ξ, R ≤ ξ → h ξ ≤ 1)
    (hp : ∀ ξ, R ≤ ξ → p ξ ≤ 0)
    (hI : ∀ ξ, R ≤ ξ → bryantFirstIntegral n ξ (h ξ) (p ξ) = 1)
    (hhp : ∀ ξ, R ≤ ξ → HasDerivAt h (p ξ) ξ) :
    Filter.Tendsto (fun ξ ↦ ξ * p ξ) Filter.atTop (nhds 0) := by
  let m : ℝ := n - 2
  have hm : 0 < m := by dsimp [m]; linarith
  have hh0 := bryantFirstIntegral_one_h_tendsto_zero_of_physicalDerivative
    hn hR hh hh1 hp hI hhp
  have hy1 := bryantFirstIntegral_one_tailScale_tendsto_one_of_physicalDerivative
    hn hR hh hh1 hp hI hhp
  let rad : ℝ → ℝ := fun ξ ↦
    m ^ 2 * (ξ * h ξ) + (n - 1) * h ξ * (h ξ + m)
  have hrad : Filter.Tendsto rad Filter.atTop (nhds (m ^ 2)) := by
    have hfirst := hy1.const_mul (m ^ 2)
    have hsecond := (hh0.mul (hh0.add_const m)).const_mul (n - 1)
    convert hfirst.add hsecond using 1
    · funext ξ
      dsimp [rad]
      ring
    · ring_nf
  have hsqrt : Filter.Tendsto (fun ξ ↦ Real.sqrt (rad ξ))
      Filter.atTop (nhds m) := by
    have hs := (Real.continuous_sqrt.tendsto (m ^ 2)).comp hrad
    simpa [Function.comp_def, Real.sqrt_sq_eq_abs, abs_of_pos hm] using hs
  have hrhs : Filter.Tendsto (fun ξ ↦ m + h ξ - Real.sqrt (rad ξ))
      Filter.atTop (nhds 0) := by
    simpa using (hh0.const_add m).sub hsqrt
  have hRtop : ∀ᶠ ξ : ℝ in Filter.atTop, R ≤ ξ :=
    Filter.eventually_ge_atTop R
  have heq : (fun ξ ↦ ξ * p ξ) =ᶠ[Filter.atTop]
      (fun ξ ↦ m + h ξ - Real.sqrt (rad ξ)) := by
    filter_upwards [hRtop] with ξ hξ
    have hdrift := bryantFirstIntegral_one_exactTailScaleDrift
      hn (lt_of_lt_of_le hR hξ) (hh ξ hξ) (hp ξ hξ) (hI ξ hξ)
    dsimp [rad, m]
    linarith
  exact hrhs.congr' heq.symm

/-- Complete first-order tail package for a global physical unit-level
trajectory: both scaled limits and the explicit pointwise remainder bound. -/
theorem bryantFirstIntegral_one_tailAsymptotics_of_physicalDerivative
    {n R : ℝ} {h p : ℝ → ℝ}
    (hn : 3 ≤ n) (hR : 0 < R)
    (hh : ∀ ξ, R ≤ ξ → 0 < h ξ)
    (hh1 : ∀ ξ, R ≤ ξ → h ξ ≤ 1)
    (hp : ∀ ξ, R ≤ ξ → p ξ ≤ 0)
    (hI : ∀ ξ, R ≤ ξ → bryantFirstIntegral n ξ (h ξ) (p ξ) = 1)
    (hhp : ∀ ξ, R ≤ ξ → HasDerivAt h (p ξ) ξ) :
    Filter.Tendsto h Filter.atTop (nhds 0) ∧
      Filter.Tendsto (fun ξ ↦ ξ * p ξ) Filter.atTop (nhds 0) ∧
      Filter.Tendsto (fun ξ ↦ ξ * h ξ) Filter.atTop (nhds 1) ∧
      (∀ᶠ ξ : ℝ in Filter.atTop,
        |ξ * h ξ - 1| ≤ h ξ +
          ((ξ * p ξ) ^ 2 + 2 * (n - 1) * |ξ * p ξ|) / (n - 2) ^ 2) := by
  have hh0 := bryantFirstIntegral_one_h_tendsto_zero_of_physicalDerivative
    hn hR hh hh1 hp hI hhp
  have hp0 := bryantFirstIntegral_one_scaleSlope_tendsto_zero_of_physicalDerivative
    hn hR hh hh1 hp hI hhp
  have hy1 := bryantFirstIntegral_one_tailScale_tendsto_one_of_physicalDerivative
    hn hR hh hh1 hp hI hhp
  have hRtop : ∀ᶠ ξ : ℝ in Filter.atTop, R ≤ ξ :=
    Filter.eventually_ge_atTop R
  have hrem : ∀ᶠ ξ : ℝ in Filter.atTop,
      |ξ * h ξ - 1| ≤ h ξ +
        ((ξ * p ξ) ^ 2 + 2 * (n - 1) * |ξ * p ξ|) / (n - 2) ^ 2 := by
    filter_upwards [hRtop] with ξ hξ
    exact bryantFirstIntegral_one_tailRemainderBound hn
      (lt_of_lt_of_le hR hξ) (hh ξ hξ) (hh1 ξ hξ) (hI ξ hξ)
  exact ⟨hh0, hp0, hy1, hrem⟩

/-- A complete first-order tail theorem under the concrete eventual-curvature
condition that `p` is monotone increasing.  All other hypotheses are exactly
the physical unit-level trajectory conditions.  In particular, neither
`h → 0` nor `ξ * p ξ → 0` nor `ξ * h ξ → 1` is assumed. -/
theorem bryantFirstIntegral_one_tailAsymptotics_of_monotoneSlope
    {n R : ℝ} {h p : ℝ → ℝ}
    (hn : 3 ≤ n) (hR : 0 < R)
    (hh : ∀ ξ, R ≤ ξ → 0 < h ξ)
    (hh1 : ∀ ξ, R ≤ ξ → h ξ ≤ 1)
    (hp : ∀ ξ, R ≤ ξ → p ξ ≤ 0)
    (hI : ∀ ξ, R ≤ ξ → bryantFirstIntegral n ξ (h ξ) (p ξ) = 1)
    (hhp : ∀ ξ, R ≤ ξ → HasDerivAt h (p ξ) ξ)
    (hpmono : MonotoneOn p (Set.Ici R)) :
    Filter.Tendsto h Filter.atTop (nhds 0) ∧
      Filter.Tendsto (fun ξ ↦ ξ * p ξ) Filter.atTop (nhds 0) ∧
      Filter.Tendsto (fun ξ ↦ ξ * h ξ) Filter.atTop (nhds 1) ∧
      (∀ᶠ ξ : ℝ in Filter.atTop,
        |ξ * h ξ - 1| ≤ h ξ +
          ((ξ * p ξ) ^ 2 + 2 * (n - 1) * |ξ * p ξ|) / (n - 2) ^ 2) := by
  have hh0 := bryantFirstIntegral_one_h_tendsto_zero_of_physicalDerivative
    hn hR hh hh1 hp hI hhp
  have hp0 := scaleSlope_tendsto_zero_of_monotoneSlope
    hR hp hhp hpmono hh0
  have hRtop : ∀ᶠ ξ : ℝ in Filter.atTop, R ≤ ξ :=
    Filter.eventually_ge_atTop R
  have hhe : ∀ᶠ ξ : ℝ in Filter.atTop, 0 < h ξ :=
    hRtop.mono fun ξ hξ ↦ hh ξ hξ
  have hh1e : ∀ᶠ ξ : ℝ in Filter.atTop, h ξ ≤ 1 :=
    hRtop.mono fun ξ hξ ↦ hh1 ξ hξ
  have hIe : ∀ᶠ ξ : ℝ in Filter.atTop,
      bryantFirstIntegral n ξ (h ξ) (p ξ) = 1 :=
    hRtop.mono fun ξ hξ ↦ hI ξ hξ
  obtain ⟨_, hscale, hrem⟩ :=
    bryantFirstIntegral_one_tailAsymptotics_of_scaleSlope_tendsto_zero
      hn hhe hh1e hIe hp0
  exact ⟨hh0, hp0, hscale, hrem⟩

end BryantVerification
