import BryantVerification.ReconstructionTip
import BryantVerification.CartesianCoefficients
import BryantVerification.GlueTools

/-!
# The coefficient package of the reconstructed metric

Stage D6: from the reconstructed `ξ(r) = reconInv h r` and its tip expansion
`ξ(r) = r²·W(r²)` we build the primitive data `A, A₁, A₂, B, B₁, B₂` of the
Cartesian chart on all of `ℝ` and prove `CoefficientData`.

* **Far side** (`s > 0`): `A(s) = ξ(√s)/s`.  Everything is computed in the
  arclength variable `r` first (`farA r = ξ(r)/r²` with two derivatives from
  `Ξ' = 2√(ξh)` and `Ξ'' = 2(h + ξh')`) and then composed with `√`, so that
  the derivative algebra only ever sees `√s` as an opaque atom.
* **Tip side**: `A = W` on a ball around `0`, where `W` is analytic and
  `W > 1/2`.
* **Negative axis**: the exponential glue of `GlueTools` continues `W` to the
  left of `-c` positively and in `C²`.
* **`B`**: `(1 − A)/s` away from `0` and `−dslope W 0` at `0`; the two agree on
  a punctured neighbourhood, so `0` is the only point needing the analytic
  description.

The gluing is done by two general theorems (`glue_three`,
`coefficientData_of_glued`) that know nothing about Bryant, and one Bryant
theorem (`exists_coefficientData_of_profile`) that feeds them.
-/

namespace BryantVerification

open Set Filter

/-! ## The far side in the arclength variable -/

noncomputable def farA (h : ℝ → ℝ) (r : ℝ) : ℝ := reconInv h r / r ^ 2

noncomputable def farA1 (h : ℝ → ℝ) (r : ℝ) : ℝ :=
  (reconXd h r * r - 2 * reconInv h r) / r ^ 3

noncomputable def farXdd (h p : ℝ → ℝ) (r : ℝ) : ℝ :=
  2 * (h (reconInv h r) + reconInv h r * p (reconInv h r))

noncomputable def farA2 (h p : ℝ → ℝ) (r : ℝ) : ℝ :=
  ((farXdd h p r * r - reconXd h r) * r - 3 * (reconXd h r * r - 2 * reconInv h r)) / r ^ 4

variable {h p : ℝ → ℝ}

lemma farA_hasDerivAt (hc : ContinuousOn h (Ici 0))
    (hpos : ∀ η, 0 ≤ η → 0 < h η)
    (htail : Tendsto (fun ξ => ξ * h ξ) atTop (nhds 1))
    {r : ℝ} (hr : 0 < r) :
    HasDerivAt (farA h) (farA1 h r) r := by
  have hΞ := reconInv_hasDerivAt' hc hpos htail hr
  have hpow := hasDerivAt_pow 2 r
  have hne : r ^ 2 ≠ 0 := pow_ne_zero 2 hr.ne'
  have hdiv := hΞ.div hpow hne
  unfold farA farA1
  refine hdiv.congr_deriv ?_
  have e1 : ((2:ℕ):ℝ) * r ^ (2 - 1) = 2 * r := by norm_num
  rw [e1]
  field_simp

lemma farA1_hasDerivAt (hc : ContinuousOn h (Ici 0))
    (hpos : ∀ η, 0 ≤ η → 0 < h η)
    (htail : Tendsto (fun ξ => ξ * h ξ) atTop (nhds 1))
    (hpd : ∀ ξ, 0 < ξ → HasDerivAt h (p ξ) ξ)
    {r : ℝ} (hr : 0 < r) :
    HasDerivAt (farA1 h) (farA2 h p r) r := by
  have hΞ := reconInv_hasDerivAt' hc hpos htail hr
  have hXd := reconXd_hasDerivAt hc hpos htail hpd hr
  have hnum := (hXd.mul (hasDerivAt_id' (x := r))).sub (hΞ.const_mul 2)
  have hpow := hasDerivAt_pow 3 r
  have hne : r ^ 3 ≠ 0 := pow_ne_zero 3 hr.ne'
  have hdiv := hnum.div hpow hne
  unfold farA1 farA2 farXdd
  refine hdiv.congr_deriv ?_
  simp only [Pi.sub_apply, Pi.mul_apply]
  have e1 : ((3:ℕ):ℝ) * r ^ (3 - 1) = 3 * r ^ 2 := by norm_num
  rw [e1]
  field_simp
  ring

lemma farA2_continuousAt (hc : ContinuousOn h (Ici 0))
    (hpos : ∀ η, 0 ≤ η → 0 < h η)
    (htail : Tendsto (fun ξ => ξ * h ξ) atTop (nhds 1))
    (hpd : ∀ ξ, 0 < ξ → HasDerivAt h (p ξ) ξ)
    (hpc : ∀ ξ, 0 < ξ → ContinuousAt p ξ)
    {r : ℝ} (hr : 0 < r) :
    ContinuousAt (farA2 h p) r := by
  have hξ := reconInv_pos hc hpos htail hr
  have hΞc : ContinuousAt (reconInv h) r := reconInv_continuousAt hc hpos htail hr
  have hXdc : ContinuousAt (reconXd h) r :=
    (reconXd_hasDerivAt hc hpos htail hpd hr).continuousAt
  have hhc : ContinuousAt h (reconInv h r) := hc.continuousAt (Ici_mem_nhds hξ)
  have hpc' : ContinuousAt p (reconInv h r) := hpc _ hξ
  have hXddc : ContinuousAt (farXdd h p) r := by
    unfold farXdd
    exact continuousAt_const.mul ((hhc.comp hΞc).add (hΞc.mul (hpc'.comp hΞc)))
  unfold farA2
  refine ContinuousAt.div ?_ (continuousAt_id.pow 4) (pow_ne_zero 4 hr.ne')
  exact (((hXddc.mul continuousAt_id).sub hXdc).mul continuousAt_id).sub
    (continuousAt_const.mul ((hXdc.mul continuousAt_id).sub (continuousAt_const.mul hΞc)))

/-! ## The far side in the Cartesian variable `s = r²` -/

noncomputable def sfarA (h : ℝ → ℝ) (s : ℝ) : ℝ := farA h (Real.sqrt s)

noncomputable def sfarA1 (h : ℝ → ℝ) (s : ℝ) : ℝ :=
  farA1 h (Real.sqrt s) / (2 * Real.sqrt s)

noncomputable def sfarA2 (h p : ℝ → ℝ) (s : ℝ) : ℝ :=
  (farA2 h p (Real.sqrt s) - farA1 h (Real.sqrt s) / Real.sqrt s) / (4 * Real.sqrt s ^ 2)

lemma sfarA_hasDerivAt (hc : ContinuousOn h (Ici 0))
    (hpos : ∀ η, 0 ≤ η → 0 < h η)
    (htail : Tendsto (fun ξ => ξ * h ξ) atTop (nhds 1))
    {s : ℝ} (hs : 0 < s) :
    HasDerivAt (sfarA h) (sfarA1 h s) s := by
  have hsq := Real.sqrt_pos.mpr hs
  have hfa := farA_hasDerivAt hc hpos htail hsq
  have hroot := Real.hasDerivAt_sqrt (ne_of_gt hs)
  have hcomp := hfa.comp s hroot
  unfold sfarA sfarA1
  refine hcomp.congr_deriv ?_
  rw [mul_one_div]

lemma sfarA1_hasDerivAt (hc : ContinuousOn h (Ici 0))
    (hpos : ∀ η, 0 ≤ η → 0 < h η)
    (htail : Tendsto (fun ξ => ξ * h ξ) atTop (nhds 1))
    (hpd : ∀ ξ, 0 < ξ → HasDerivAt h (p ξ) ξ)
    {s : ℝ} (hs : 0 < s) :
    HasDerivAt (sfarA1 h) (sfarA2 h p s) s := by
  have hsq := Real.sqrt_pos.mpr hs
  have hsne : Real.sqrt s ≠ 0 := ne_of_gt hsq
  have hroot := Real.hasDerivAt_sqrt (ne_of_gt hs)
  have hnum := (farA1_hasDerivAt hc hpos htail hpd hsq).comp s hroot
  have hden : HasDerivAt (fun s : ℝ => 2 * Real.sqrt s) (2 * (1 / (2 * Real.sqrt s))) s :=
    hroot.const_mul 2
  have hdne : (2 * Real.sqrt s) ≠ 0 := by positivity
  have hdiv := hnum.div hden hdne
  unfold sfarA1 sfarA2
  refine hdiv.congr_deriv ?_
  simp only [Function.comp_apply]
  field_simp
  ring

lemma sfarA2_continuousAt (hc : ContinuousOn h (Ici 0))
    (hpos : ∀ η, 0 ≤ η → 0 < h η)
    (htail : Tendsto (fun ξ => ξ * h ξ) atTop (nhds 1))
    (hpd : ∀ ξ, 0 < ξ → HasDerivAt h (p ξ) ξ)
    (hpc : ∀ ξ, 0 < ξ → ContinuousAt p ξ)
    {s : ℝ} (hs : 0 < s) :
    ContinuousAt (sfarA2 h p) s := by
  have hsq := Real.sqrt_pos.mpr hs
  have hsne : Real.sqrt s ≠ 0 := ne_of_gt hsq
  have hroot : ContinuousAt Real.sqrt s := Real.continuous_sqrt.continuousAt
  have h2 : ContinuousAt (farA2 h p) (Real.sqrt s) :=
    farA2_continuousAt hc hpos htail hpd hpc hsq
  have h1 : ContinuousAt (farA1 h) (Real.sqrt s) :=
    (farA1_hasDerivAt hc hpos htail hpd hsq).continuousAt
  unfold sfarA2
  refine ContinuousAt.div ?_ (continuousAt_const.mul (hroot.pow 2)) (by positivity)
  exact (h2.comp hroot).sub ((h1.comp hroot).div hroot hsne)

lemma sfarA_pos (hc : ContinuousOn h (Ici 0))
    (hpos : ∀ η, 0 ≤ η → 0 < h η)
    (htail : Tendsto (fun ξ => ξ * h ξ) atTop (nhds 1))
    {s : ℝ} (hs : 0 < s) : 0 < sfarA h s := by
  have hsq := Real.sqrt_pos.mpr hs
  unfold sfarA farA
  exact div_pos (reconInv_pos hc hpos htail hsq) (pow_pos hsq 2)

/-- On the tip zone the far formula is the tip function `W`. -/
lemma sfarA_eq_tip {W : ℝ → ℝ} {ε : ℝ} (hε : 0 < ε)
    (hid : ∀ r, 0 ≤ r → r < ε → reconInv h r = r ^ 2 * W (r ^ 2))
    {s : ℝ} (hs : 0 < s) (hsε : s < ε ^ 2) : sfarA h s = W s := by
  have hr : Real.sqrt s < ε := (Real.sqrt_lt' hε).mpr hsε
  have h1 := hid (Real.sqrt s) (Real.sqrt_nonneg s) hr
  rw [Real.sq_sqrt hs.le] at h1
  unfold sfarA farA
  rw [h1, Real.sq_sqrt hs.le]
  field_simp

/-- The reconstructed profile through the far formula. -/
lemma reconInv_eq_sfarA {t : ℝ} (ht : 0 < t) :
    reconInv h t = t ^ 2 * sfarA h (t ^ 2) := by
  unfold sfarA farA
  rw [Real.sqrt_sq ht.le]
  field_simp

/-! ## The two structural relations of the far coefficient -/

lemma sfarA_mul_self {s : ℝ} (hs : 0 < s) :
    s * sfarA h s = reconInv h (Real.sqrt s) := by
  have hs' : s ≠ 0 := ne_of_gt hs
  unfold sfarA farA
  rw [Real.sq_sqrt hs.le]
  field_simp

/-- **The first structural relation**: `A + s·A' = √A·√h`.  It is the
derivative of `s·A(s) = ξ(√s)` divided by `2√s`. -/
lemma sfar_R1 (hc : ContinuousOn h (Ici 0)) (hpos : ∀ η, 0 ≤ η → 0 < h η)
    (htail : Tendsto (fun ξ => ξ * h ξ) atTop (nhds 1)) {s : ℝ} (hs : 0 < s) :
    sfarA h s + s * sfarA1 h s
      = Real.sqrt (sfarA h s) * Real.sqrt (h (s * sfarA h s)) := by
  obtain ⟨r, hrpos, rfl⟩ : ∃ r, 0 < r ∧ s = r ^ 2 :=
    ⟨Real.sqrt s, Real.sqrt_pos.mpr hs, (Real.sq_sqrt hs.le).symm⟩
  have hrne : r ≠ 0 := ne_of_gt hrpos
  have hrs : Real.sqrt (r ^ 2) = r := Real.sqrt_sq hrpos.le
  have hξ : 0 < reconInv h r := reconInv_pos hc hpos htail hrpos
  have hhv : 0 < h (reconInv h r) := hpos _ hξ.le
  have hA : sfarA h (r ^ 2) = reconInv h r / r ^ 2 := by
    unfold sfarA farA
    rw [hrs]
  have hsA : r ^ 2 * sfarA h (r ^ 2) = reconInv h r := by
    rw [hA]
    field_simp
  have hA1 : sfarA1 h (r ^ 2)
      = (reconXd h r * r - 2 * reconInv h r) / (2 * r ^ 4) := by
    unfold sfarA1 farA1
    rw [hrs]
    field_simp
  have hsqA : Real.sqrt (sfarA h (r ^ 2)) = Real.sqrt (reconInv h r) / r := by
    rw [hA, Real.sqrt_div hξ.le, hrs]
  rw [hsA, hsqA, hA, hA1]
  unfold reconXd
  rw [Real.sqrt_mul hξ.le]
  field_simp
  ring

/-- **The second structural relation**: `2s²A'' = sAp + h − 5√A√h + 4A`. -/
lemma sfar_R3 (hc : ContinuousOn h (Ici 0)) (hpos : ∀ η, 0 ≤ η → 0 < h η)
    (htail : Tendsto (fun ξ => ξ * h ξ) atTop (nhds 1)) {s : ℝ} (hs : 0 < s) :
    2 * s ^ 2 * sfarA2 h p s
      = s * sfarA h s * p (s * sfarA h s) + h (s * sfarA h s)
        - 5 * Real.sqrt (sfarA h s) * Real.sqrt (h (s * sfarA h s))
        + 4 * sfarA h s := by
  obtain ⟨r, hrpos, rfl⟩ : ∃ r, 0 < r ∧ s = r ^ 2 :=
    ⟨Real.sqrt s, Real.sqrt_pos.mpr hs, (Real.sq_sqrt hs.le).symm⟩
  have hrne : r ≠ 0 := ne_of_gt hrpos
  have hrs : Real.sqrt (r ^ 2) = r := Real.sqrt_sq hrpos.le
  have hξ : 0 < reconInv h r := reconInv_pos hc hpos htail hrpos
  have hhv : 0 < h (reconInv h r) := hpos _ hξ.le
  have hA : sfarA h (r ^ 2) = reconInv h r / r ^ 2 := by
    unfold sfarA farA
    rw [hrs]
  have hsA : r ^ 2 * sfarA h (r ^ 2) = reconInv h r := by
    rw [hA]
    field_simp
  have hsqA : Real.sqrt (sfarA h (r ^ 2)) = Real.sqrt (reconInv h r) / r := by
    rw [hA, Real.sqrt_div hξ.le, hrs]
  have hA2 : sfarA2 h p (r ^ 2)
      = (farXdd h p r * r ^ 2 - 5 * reconXd h r * r + 8 * reconInv h r)
        / (4 * r ^ 6) := by
    unfold sfarA2 farA2 farA1
    rw [hrs]
    field_simp
    ring
  rw [hsA, hsqA, hA, hA2]
  unfold reconXd farXdd
  rw [Real.sqrt_mul hξ.le]
  field_simp
  ring

/-! ## Three-piece gluing -/

/-- Left piece `L` on `(-∞, -c]`, middle piece `W` on `(-c, 0]`, right piece
`F` on `(0, ∞)`. -/
noncomputable def glue3 (L W F : ℝ → ℝ) (c s : ℝ) : ℝ :=
  if s ≤ -c then L s else if s ≤ 0 then W s else F s

lemma glue3_of_le {L W F : ℝ → ℝ} {c s : ℝ} (hs : s ≤ -c) : glue3 L W F c s = L s :=
  ite_of_pos hs

lemma glue3_of_mid {L W F : ℝ → ℝ} {c s : ℝ} (h1 : -c < s) (h2 : s ≤ 0) :
    glue3 L W F c s = W s := by
  unfold glue3
  rw [ite_of_neg (not_le.mpr h1), ite_of_pos h2]

lemma glue3_of_pos {L W F : ℝ → ℝ} {c s : ℝ} (hc : 0 < c) (hs : 0 < s) :
    glue3 L W F c s = F s := by
  unfold glue3
  rw [ite_of_neg (by linarith), ite_of_neg (not_le.mpr hs)]

lemma glue3_eventuallyEq_left {L W F : ℝ → ℝ} {c s : ℝ} (hs : s < -c) :
    glue3 L W F c =ᶠ[nhds s] L := by
  filter_upwards [Iio_mem_nhds hs] with x hx
  exact glue3_of_le (le_of_lt hx)

lemma glue3_eventuallyEq_mid {L W F : ℝ → ℝ} {c ρ₀ s : ℝ} (hc : 0 < c)
    (h1 : -c < s) (h2 : s < ρ₀)
    (hagree : ∀ x, 0 < x → x < ρ₀ → F x = W x) :
    glue3 L W F c =ᶠ[nhds s] W := by
  filter_upwards [Ioo_mem_nhds h1 h2] with x hx
  rcases le_or_gt x 0 with hx0 | hx0
  · exact glue3_of_mid hx.1 hx0
  · rw [glue3_of_pos hc hx0]
    exact hagree x hx0 hx.2

lemma glue3_eventuallyEq_pos {L W F : ℝ → ℝ} {c s : ℝ} (hc : 0 < c) (hs : 0 < s) :
    glue3 L W F c =ᶠ[nhds s] F := by
  filter_upwards [Ioi_mem_nhds hs] with x hx
  exact glue3_of_pos hc hx

lemma glue3_hasDerivAt_junction {L W F : ℝ → ℝ} {c d : ℝ} (hc : 0 < c)
    (hL : HasDerivAt L d (-c)) (hW : HasDerivAt W d (-c)) (heq : L (-c) = W (-c)) :
    HasDerivAt (glue3 L W F c) d (-c) := by
  have hinner : HasDerivAt (fun x => if x ≤ 0 then W x else F x) d (-c) :=
    hW.congr_of_eventuallyEq (ite_le_eventuallyEq_left (by linarith))
  have heq' : L (-c) = (fun x => if x ≤ 0 then W x else F x) (-c) := by
    show L (-c) = if -c ≤ 0 then W (-c) else F (-c)
    rw [ite_of_pos (neg_nonpos.mpr hc.le)]
    exact heq
  show HasDerivAt (fun x => if x ≤ -c then L x else if x ≤ 0 then W x else F x) d (-c)
  exact hasDerivAt_ite_le_junction hL hinner heq'

lemma glue3_continuousAt_junction {L W F : ℝ → ℝ} {c : ℝ} (hc : 0 < c)
    (hL : ContinuousAt L (-c)) (hW : ContinuousAt W (-c)) (heq : L (-c) = W (-c)) :
    ContinuousAt (glue3 L W F c) (-c) := by
  have hinner : ContinuousAt (fun x => if x ≤ 0 then W x else F x) (-c) :=
    hW.congr_of_eventuallyEq (ite_le_eventuallyEq_left (by linarith))
  have heq' : L (-c) = (fun x => if x ≤ 0 then W x else F x) (-c) := by
    show L (-c) = if -c ≤ 0 then W (-c) else F (-c)
    rw [ite_of_pos (neg_nonpos.mpr hc.le)]
    exact heq
  show ContinuousAt (fun x => if x ≤ -c then L x else if x ≤ 0 then W x else F x) (-c)
  exact continuousAt_ite_le_junction hL hinner heq'

/-- **Three-piece `C²` gluing with positivity.**  A positive `C²` function `W`
on a ball `|s| < ρ₀`, a positive `C²` function `F` on `s > 0` agreeing with
`W` on `(0, ρ₀)`, and the exponential glue on the left of `-c` produce a
positive `C²` function on `ℝ` equal to `F` on `s > 0` and to `W` near `0`. -/
theorem glue_three {W W1 W2 F F1 F2 : ℝ → ℝ} {c ρ₀ : ℝ} (hc : 0 < c) (hcρ : c < ρ₀)
    (hWd : ∀ s, |s| < ρ₀ → HasDerivAt W (W1 s) s)
    (hW1d : ∀ s, |s| < ρ₀ → HasDerivAt W1 (W2 s) s)
    (hW2c : ∀ s, |s| < ρ₀ → ContinuousAt W2 s)
    (hWpos : ∀ s, |s| < ρ₀ → 0 < W s)
    (hFd : ∀ s, 0 < s → HasDerivAt F (F1 s) s)
    (hF1d : ∀ s, 0 < s → HasDerivAt F1 (F2 s) s)
    (hF2c : ∀ s, 0 < s → ContinuousAt F2 s)
    (hFpos : ∀ s, 0 < s → 0 < F s)
    (hagree : ∀ s, 0 < s → s < ρ₀ → F s = W s) :
    ∃ A A1 A2 : ℝ → ℝ, (∀ s, HasDerivAt A (A1 s) s) ∧ (∀ s, HasDerivAt A1 (A2 s) s)
      ∧ Continuous A2 ∧ (∀ s, 0 < A s) ∧ (∀ s, 0 < s → A s = F s)
      ∧ (∀ s, 0 < s → A1 s = F1 s) ∧ (∀ s, 0 < s → A2 s = F2 s)
      ∧ A =ᶠ[nhds 0] W := by
  -- the agreements of the derivatives on the overlap
  have habs : ∀ s, 0 < s → s < ρ₀ → |s| < ρ₀ := fun s hs hsρ => by
    rw [abs_of_pos hs]; exact hsρ
  have hFW : ∀ s, 0 < s → s < ρ₀ → F =ᶠ[nhds s] W := fun s hs hsρ => by
    filter_upwards [Ioo_mem_nhds hs hsρ] with x hx
    exact hagree x hx.1 hx.2
  have hagree1 : ∀ s, 0 < s → s < ρ₀ → F1 s = W1 s := fun s hs hsρ =>
    (hFd s hs).unique ((hWd s (habs s hs hsρ)).congr_of_eventuallyEq (hFW s hs hsρ))
  have hF1W1 : ∀ s, 0 < s → s < ρ₀ → F1 =ᶠ[nhds s] W1 := fun s hs hsρ => by
    filter_upwards [Ioo_mem_nhds hs hsρ] with x hx
    exact hagree1 x hx.1 hx.2
  have hagree2 : ∀ s, 0 < s → s < ρ₀ → F2 s = W2 s := fun s hs hsρ =>
    (hF1d s hs).unique ((hW1d s (habs s hs hsρ)).congr_of_eventuallyEq (hF1W1 s hs hsρ))
  -- the left junction data
  have hcabs : |(-c)| < ρ₀ := by rw [abs_neg, abs_of_pos hc]; exact hcρ
  have hw₀ : 0 < W (-c) := hWpos _ hcabs
  set w₀ := W (-c) with hw₀def
  set w₁ := W1 (-c) with hw₁def
  set w₂ := W2 (-c) with hw₂def
  set a₁ := w₁ / w₀ with ha₁
  set a₂ := (w₂ * w₀ - w₁ ^ 2) / w₀ ^ 2 with ha₂
  obtain ⟨hm0, hm1, hm2⟩ := expGlue_match (w₁ := w₁) (w₂ := w₂) (ne_of_gt hw₀) (-c)
  have hmidabs : ∀ s, -c < s → s ≤ 0 → |s| < ρ₀ := fun s h1 h2 => by
    rw [abs_of_nonpos h2]; linarith
  refine ⟨glue3 (expGlue w₀ a₁ a₂ (-c)) W F c, glue3 (expGlue1 w₀ a₁ a₂ (-c)) W1 F1 c,
    glue3 (expGlue2 w₀ a₁ a₂ (-c)) W2 F2 c, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · -- first derivative
    intro s
    rcases lt_trichotomy s (-c) with hlt | heq | hgt
    · rw [glue3_of_le hlt.le]
      exact (expGlue_hasDerivAt w₀ a₁ a₂ (-c) s).congr_of_eventuallyEq
        (glue3_eventuallyEq_left hlt)
    · subst heq
      rw [glue3_of_le le_rfl, hm1]
      refine glue3_hasDerivAt_junction hc ?_ (hWd _ hcabs) hm0
      have := expGlue_hasDerivAt w₀ a₁ a₂ (-c) (-c)
      rwa [hm1] at this
    · rcases le_or_gt s 0 with hs0 | hs0
      · rw [glue3_of_mid hgt hs0]
        exact (hWd s (hmidabs s hgt hs0)).congr_of_eventuallyEq
          (glue3_eventuallyEq_mid hc hgt (by linarith) hagree)
      · rw [glue3_of_pos hc hs0]
        exact (hFd s hs0).congr_of_eventuallyEq (glue3_eventuallyEq_pos hc hs0)
  · -- second derivative
    intro s
    rcases lt_trichotomy s (-c) with hlt | heq | hgt
    · rw [glue3_of_le hlt.le]
      exact (expGlue1_hasDerivAt w₀ a₁ a₂ (-c) s).congr_of_eventuallyEq
        (glue3_eventuallyEq_left hlt)
    · subst heq
      rw [glue3_of_le le_rfl, hm2]
      refine glue3_hasDerivAt_junction hc ?_ (hW1d _ hcabs) hm1
      have := expGlue1_hasDerivAt w₀ a₁ a₂ (-c) (-c)
      rwa [hm2] at this
    · rcases le_or_gt s 0 with hs0 | hs0
      · rw [glue3_of_mid hgt hs0]
        exact (hW1d s (hmidabs s hgt hs0)).congr_of_eventuallyEq
          (glue3_eventuallyEq_mid hc hgt (by linarith) hagree1)
      · rw [glue3_of_pos hc hs0]
        exact (hF1d s hs0).congr_of_eventuallyEq (glue3_eventuallyEq_pos hc hs0)
  · -- continuity of the second derivative
    rw [continuous_iff_continuousAt]
    intro s
    rcases lt_trichotomy s (-c) with hlt | heq | hgt
    · exact (expGlue2_continuous w₀ a₁ a₂ (-c)).continuousAt.congr_of_eventuallyEq
        (glue3_eventuallyEq_left hlt)
    · subst heq
      exact glue3_continuousAt_junction hc
        (expGlue2_continuous w₀ a₁ a₂ (-c)).continuousAt (hW2c _ hcabs) hm2
    · rcases le_or_gt s 0 with hs0 | hs0
      · exact (hW2c s (hmidabs s hgt hs0)).congr_of_eventuallyEq
          (glue3_eventuallyEq_mid hc hgt (by linarith) hagree2)
      · exact (hF2c s hs0).congr_of_eventuallyEq (glue3_eventuallyEq_pos hc hs0)
  · -- positivity
    intro s
    unfold glue3
    split_ifs with h1 h2
    · exact expGlue_pos hw₀ _ _ _ _
    · exact hWpos s (hmidabs s (not_le.mp h1) h2)
    · exact hFpos s (not_le.mp h2)
  · -- agreement with `F` on the right
    intro s hs
    exact glue3_of_pos hc hs
  · -- the first derivative on the right
    intro s hs
    exact glue3_of_pos hc hs
  · -- the second derivative on the right
    intro s hs
    exact glue3_of_pos hc hs
  · -- agreement with `W` near `0`
    exact glue3_eventuallyEq_mid hc (by linarith) (by linarith) hagree

/-! ## The second coefficient `B` -/

noncomputable def glueB (A W : ℝ → ℝ) (s : ℝ) : ℝ :=
  if s = 0 then -(dslope W 0 0) else (1 - A s) / s

noncomputable def glueB1 (A A1 W : ℝ → ℝ) (s : ℝ) : ℝ :=
  if s = 0 then -(deriv (dslope W 0) 0) else (A s - 1 - s * A1 s) / s ^ 2

noncomputable def glueB2 (A A1 A2 W : ℝ → ℝ) (s : ℝ) : ℝ :=
  if s = 0 then -(deriv (deriv (dslope W 0)) 0)
  else (-(s ^ 2 * A2 s) - 2 * (A s - 1 - s * A1 s)) / s ^ 3

/-- **From the glued `A` to the full coefficient package.** -/
theorem coefficientData_of_glued {A A1 A2 W : ℝ → ℝ}
    (hAd : ∀ s, HasDerivAt A (A1 s) s) (hA1d : ∀ s, HasDerivAt A1 (A2 s) s)
    (hA2c : Continuous A2) (hApos : ∀ s, 0 < A s)
    (hAW : A =ᶠ[nhds 0] W) (hWan : AnalyticAt ℝ W 0) (hW0 : W 0 = 1) :
    ∃ B B1 B2 : ℝ → ℝ, CartesianChart.CoefficientData A A1 A2 B B1 B2 := by
  obtain ⟨pW, hpW⟩ := hWan
  have hDan0 : AnalyticAt ℝ (dslope W 0) 0 :=
    hpW.has_fpower_series_dslope_fslope.analyticAt
  have hA0 : A 0 = 1 := hAW.eq_of_nhds.trans hW0
  -- the far formulas and their derivatives away from `0`
  have hBfar_d : ∀ s, s ≠ 0 →
      HasDerivAt (fun x => (1 - A x) / x) ((A s - 1 - s * A1 s) / s ^ 2) s := by
    intro s hs
    have h := ((hasDerivAt_const s (1:ℝ)).sub (hAd s)).div (hasDerivAt_id' (x := s)) hs
    refine h.congr_deriv ?_
    simp only [Pi.sub_apply]
    field_simp
    ring
  have hBfar1_d : ∀ s, s ≠ 0 →
      HasDerivAt (fun x => (A x - 1 - x * A1 x) / x ^ 2)
        ((-(s ^ 2 * A2 s) - 2 * (A s - 1 - s * A1 s)) / s ^ 3) s := by
    intro s hs
    have hnum := ((hAd s).sub_const 1).sub ((hasDerivAt_id' (x := s)).mul (hA1d s))
    have h := hnum.div (hasDerivAt_pow 2 s) (pow_ne_zero 2 hs)
    refine h.congr_deriv ?_
    simp only [Pi.sub_apply, Pi.mul_apply]
    have e1 : ((2:ℕ):ℝ) * s ^ (2 - 1) = 2 * s := by norm_num
    rw [e1]
    field_simp
    ring
  -- the far formula agrees with `-dslope W 0` on a punctured neighbourhood of `0`
  have hfarD : ∀ᶠ s in nhds (0:ℝ), s ≠ 0 → (1 - A s) / s = -(dslope W 0 s) := by
    filter_upwards [hAW] with s hs
    intro hs0
    rw [hs, dslope_of_ne W hs0, slope_def_field, hW0, sub_zero]
    field_simp
    ring
  obtain ⟨δB, hδB, hballB⟩ := Metric.eventually_nhds_iff.mp hfarD
  obtain ⟨δD, hδD, hballD⟩ := Metric.eventually_nhds_iff.mp hDan0.eventually_analyticAt
  have hB_eqD : glueB A W =ᶠ[nhds 0] fun s => -(dslope W 0 s) := by
    filter_upwards [hfarD] with s hs
    by_cases hs0 : s = 0
    · subst hs0
      simp [glueB]
    · rw [glueB, ite_of_neg hs0]
      exact hs hs0
  -- the first derivative of `B1` at `0` needs `B1 = -deriv D` near `0`
  have hB1_eqD : glueB1 A A1 W =ᶠ[nhds 0] fun s => -(deriv (dslope W 0) s) := by
    filter_upwards [Metric.ball_mem_nhds (0:ℝ) hδB, Metric.ball_mem_nhds (0:ℝ) hδD]
      with s hsB hsD
    by_cases hs0 : s = 0
    · subst hs0
      simp [glueB1]
    · rw [glueB1, ite_of_neg hs0]
      have hDs : AnalyticAt ℝ (dslope W 0) s := hballD (Metric.mem_ball.mp hsD)
      have hfar_eq : (fun x => (1 - A x) / x) =ᶠ[nhds s] fun x => -(dslope W 0 x) := by
        filter_upwards [Metric.isOpen_ball.mem_nhds hsB, eventually_ne_nhds hs0] with x hx1 hx2
        exact hballB (Metric.mem_ball.mp hx1) hx2
      have h1 := hBfar_d s hs0
      have h2 := (hDs.differentiableAt.hasDerivAt.neg).congr_of_eventuallyEq hfar_eq
      exact h1.unique h2
  refine ⟨glueB A W, glueB1 A A1 W, glueB2 A A1 A2 W, ?_, ?_, ?_, ?_, hA2c, ?_, ?_⟩
  · exact hAd
  · exact hA1d
  · intro s
    by_cases hs : s = 0
    · subst hs
      rw [glueB1, ite_of_pos rfl]
      exact (hDan0.differentiableAt.hasDerivAt.neg).congr_of_eventuallyEq hB_eqD
    · rw [glueB1, ite_of_neg hs]
      have hev : glueB A W =ᶠ[nhds s] fun x => (1 - A x) / x := by
        filter_upwards [eventually_ne_nhds hs] with x hx
        rw [glueB, ite_of_neg hx]
      exact (hBfar_d s hs).congr_of_eventuallyEq hev
  · intro s
    by_cases hs : s = 0
    · subst hs
      rw [glueB2, ite_of_pos rfl]
      exact (hDan0.deriv.differentiableAt.hasDerivAt.neg).congr_of_eventuallyEq hB1_eqD
    · rw [glueB2, ite_of_neg hs]
      have hev : glueB1 A A1 W =ᶠ[nhds s] fun x => (A x - 1 - x * A1 x) / x ^ 2 := by
        filter_upwards [eventually_ne_nhds hs] with x hx
        rw [glueB1, ite_of_neg hx]
      exact (hBfar1_d s hs).congr_of_eventuallyEq hev
  · exact fun s => ne_of_gt (hApos s)
  · intro s
    by_cases hs : s = 0
    · subst hs
      rw [hA0]
      ring
    · rw [glueB, ite_of_neg hs]
      field_simp
      ring

/-! ## The Bryant instance -/

/-- **The coefficient package of the reconstructed Bryant metric.** -/
theorem exists_coefficientData_of_profile {n : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6)
    (hc : ContinuousOn h (Ici 0)) (hpos : ∀ η, 0 ≤ η → 0 < h η)
    (htail : Tendsto (fun ξ => ξ * h ξ) atTop (nhds 1))
    (hpd : ∀ ξ, 0 < ξ → HasDerivAt h (p ξ) ξ)
    (hpc : ∀ ξ, 0 < ξ → ContinuousAt p ξ)
    {δ : ℝ} (hδ : 0 < δ)
    (hgerm : ∀ ξ ∈ Icc (0:ℝ) δ, h ξ = tipProfile n ξ) :
    ∃ A A1 A2 B B1 B2 : ℝ → ℝ, CartesianChart.CoefficientData A A1 A2 B B1 B2
      ∧ (∀ s, 0 < A s) ∧ AnalyticAt ℝ A 0 ∧ A 0 = 1
      ∧ (∀ t, 0 < t → reconInv h t = t ^ 2 * A (t ^ 2))
      ∧ (∀ s, 0 < s → A s + s * A1 s
          = Real.sqrt (A s) * Real.sqrt (h (s * A s)))
      ∧ (∀ s, 0 < s → 2 * s ^ 2 * A2 s
          = s * A s * p (s * A s) + h (s * A s)
            - 5 * Real.sqrt (A s) * Real.sqrt (h (s * A s)) + 4 * A s) := by
  obtain ⟨W, hWan, hW0, ε, hε, hid⟩ := exists_tip_expansion hn3 hn6 hc hpos htail hδ hgerm
  -- a ball where `W` is analytic and larger than `1/2`
  have hWhalf : ∀ᶠ y in nhds (W 0), (1/2 : ℝ) < y :=
    lt_mem_nhds (by rw [hW0]; norm_num)
  have hWev : ∀ᶠ s in nhds (0:ℝ), AnalyticAt ℝ W s ∧ (1/2 : ℝ) < W s :=
    hWan.eventually_analyticAt.and (hWan.continuousAt.tendsto.eventually hWhalf)
  obtain ⟨ρ, hρ, hball⟩ := Metric.eventually_nhds_iff.mp hWev
  have hball' : ∀ s, |s| < ρ → AnalyticAt ℝ W s ∧ (1/2 : ℝ) < W s := fun s hs =>
    hball (by rwa [Real.dist_eq, sub_zero])
  set ρ₀ := min ρ (ε ^ 2) with hρ₀def
  have hρ₀ : 0 < ρ₀ := lt_min hρ (by positivity)
  have hρ₀ρ : ρ₀ ≤ ρ := min_le_left _ _
  have hρ₀ε : ρ₀ ≤ ε ^ 2 := min_le_right _ _
  have hglue := glue_three (W := W) (W1 := deriv W) (W2 := deriv (deriv W))
    (F := sfarA h) (F1 := sfarA1 h) (F2 := sfarA2 h p) (c := ρ₀ / 2) (ρ₀ := ρ₀)
    (by positivity) (by linarith)
    (fun s hs => ((hball' s (lt_of_lt_of_le hs hρ₀ρ)).1).differentiableAt.hasDerivAt)
    (fun s hs => ((hball' s (lt_of_lt_of_le hs hρ₀ρ)).1).deriv.differentiableAt.hasDerivAt)
    (fun s hs => ((hball' s (lt_of_lt_of_le hs hρ₀ρ)).1).deriv.deriv.continuousAt)
    (fun s hs => by linarith [(hball' s (lt_of_lt_of_le hs hρ₀ρ)).2])
    (fun s hs => sfarA_hasDerivAt hc hpos htail hs)
    (fun s hs => sfarA1_hasDerivAt hc hpos htail hpd hs)
    (fun s hs => sfarA2_continuousAt hc hpos htail hpd hpc hs)
    (fun s hs => sfarA_pos hc hpos htail hs)
    (fun s hs hsρ => sfarA_eq_tip hε hid hs (lt_of_lt_of_le hsρ hρ₀ε))
  obtain ⟨A, A1, A2, hAd, hA1d, hA2c, hApos, hAF, hA1F, hA2F, hAW⟩ := hglue
  obtain ⟨B, B1, B2, hD⟩ := coefficientData_of_glued hAd hA1d hA2c hApos hAW hWan hW0
  have hA0 : A 0 = 1 := hAW.eq_of_nhds.trans hW0
  refine ⟨A, A1, A2, B, B1, B2, hD, hApos, hWan.congr hAW.symm, hA0, ?_, ?_, ?_⟩
  · intro t ht
    rw [hAF _ (by positivity)]
    exact reconInv_eq_sfarA ht
  · intro s hs
    rw [hAF s hs, hA1F s hs]
    exact sfar_R1 hc hpos htail hs
  · intro s hs
    rw [hAF s hs, hA2F s hs]
    exact sfar_R3 hc hpos htail hs

end BryantVerification
