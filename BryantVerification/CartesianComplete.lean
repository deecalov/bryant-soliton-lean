import BryantVerification.CartesianPositive

/-!
# The radial coordinate is arclength

The arclength normalisation `A + |x|²·B = 1` says exactly that the radial
coordinate measures distance: the quadratic form splits as

`g(v,v) = ⟨x,v⟩²/|x|² + A·(|v|² − ⟨x,v⟩²/|x|²)`,

whose first summand is the squared radial speed and whose second is
nonnegative by Cauchy–Schwarz.  Hence the `g`-speed of a curve is at least
the rate at which its Euclidean radius changes, and integrating that gives

`length_g(γ) ≥ |γ(b)| − |γ(a)|`

for every `C¹` curve avoiding the origin.  A curve escaping to infinity
therefore has infinite length, which is the content of completeness that
lives inside the coordinate frame.

**What this does not do.**  The topological statement of completeness (every
Cauchy sequence converges) is not proved here: it is proved downstream in
`CartesianDistance` (`cartPathInf_complete`), on top of Mathlib's
`Manifold.riemannianEDist`, from the metric inequality established in this
module.
-/

namespace BryantVerification
namespace CartesianChart

open Set Finset MeasureTheory intervalIntegral

variable {N : ℕ}

/-! ## The radial split -/

/-- **The radial split of the quadratic form.**  The arclength normalisation
is used exactly once, here. -/
lemma gCart_radial_split {A B : ℝ → ℝ} (hnorm : ∀ s, A s + s * B s = 1)
    (x v : Fin N → ℝ) (hx : sq x ≠ 0) :
    ∑ i, ∑ j, gCart A B x i j * v i * v j
      = (∑ i, x i * v i) ^ 2 / sq x
        + A (sq x) * (sq v - (∑ i, x i * v i) ^ 2 / sq x) := by
  have h := hnorm (sq x)
  have hB : B (sq x) = (1 - A (sq x)) / sq x := by
    field_simp
    linear_combination h
  rw [gCart_quadratic, hB]
  field_simp
  ring

/-- The radial speed is bounded by the `g`-speed. -/
lemma radial_le_speed {A B : ℝ → ℝ} (hApos : ∀ s, 0 < A s)
    (hnorm : ∀ s, A s + s * B s = 1) (x v : Fin N → ℝ) (hx : sq x ≠ 0) :
    (∑ i, x i * v i) / Real.sqrt (sq x)
      ≤ Real.sqrt (∑ i, ∑ j, gCart A B x i j * v i * v j) := by
  have hpos : 0 < sq x := lt_of_le_of_ne (sq_nonneg' x) (Ne.symm hx)
  have hsroot : 0 < Real.sqrt (sq x) := Real.sqrt_pos.mpr hpos
  have hperp : 0 ≤ sq v - (∑ i, x i * v i) ^ 2 / sq x := by
    rw [sub_nonneg, div_le_iff₀ hpos]
    nlinarith [inner_sq_le x v]
  have hquad : (∑ i, x i * v i) ^ 2 / sq x
      ≤ ∑ i, ∑ j, gCart A B x i j * v i * v j := by
    rw [gCart_radial_split hnorm x v hx]
    linarith [mul_nonneg (hApos (sq x)).le hperp]
  have hgnn : 0 ≤ ∑ i, ∑ j, gCart A B x i j * v i * v j := by
    refine le_trans ?_ hquad
    positivity
  rcases le_or_gt ((∑ i, x i * v i) / Real.sqrt (sq x)) 0 with hle | hgt
  · exact le_trans hle (Real.sqrt_nonneg _)
  · rw [Real.le_sqrt hgt.le hgnn]
    calc ((∑ i, x i * v i) / Real.sqrt (sq x)) ^ 2
        = (∑ i, x i * v i) ^ 2 / sq x := by
          rw [div_pow, Real.sq_sqrt hpos.le]
      _ ≤ _ := hquad

/-! ## The radius of a curve -/

/-- The Euclidean radius of a curve is differentiable away from the origin. -/
lemma hasDerivAt_curveNorm {γ V : ℝ → (Fin N → ℝ)} {t : ℝ}
    (hd : ∀ i, HasDerivAt (fun u => γ u i) (V t i) t) (hne : sq (γ t) ≠ 0) :
    HasDerivAt (fun u => Real.sqrt (sq (γ u)))
      ((∑ i, γ t i * V t i) / Real.sqrt (sq (γ t))) t := by
  have hpos : 0 < sq (γ t) := lt_of_le_of_ne (sq_nonneg' _) (Ne.symm hne)
  have hsroot : 0 < Real.sqrt (sq (γ t)) := Real.sqrt_pos.mpr hpos
  have hsq : HasDerivAt (fun u => sq (γ u)) (2 * ∑ i, γ t i * V t i) t := by
    have h1 : HasDerivAt (fun u => ∑ i, γ u i * γ u i)
        (∑ i, (V t i * γ t i + γ t i * V t i)) t :=
      HasDerivAt.fun_sum fun i _ => (hd i).fun_mul (hd i)
    refine h1.congr_deriv ?_
    rw [Finset.mul_sum]
    exact Finset.sum_congr rfl fun i _ => by ring
  refine (hsq.sqrt hne).congr_deriv ?_
  field_simp

/-! ## Two-sided comparison with the Euclidean form -/

lemma eq_zero_of_sq_eq_zero {x : Fin N → ℝ} (h : sq x = 0) : x = 0 := by
  by_contra hx
  exact absurd h (ne_of_gt (sq_pos_of_ne_zero hx))

/-- **The eigenvalues of the chart.**  The quadratic form is squeezed between
`min 1 A` and `max 1 A` times the Euclidean one: the radial direction has
eigenvalue exactly `1` by the normalisation, the tangential ones `A`. -/
lemma gCart_quadratic_bounds {A B : ℝ → ℝ} (hnorm : ∀ s, A s + s * B s = 1)
    (x v : Fin N → ℝ) :
    min 1 (A (sq x)) * sq v ≤ ∑ i, ∑ j, gCart A B x i j * v i * v j
      ∧ ∑ i, ∑ j, gCart A B x i j * v i * v j ≤ max 1 (A (sq x)) * sq v := by
  have hvnn : 0 ≤ sq v := sq_nonneg' v
  by_cases hx : sq x = 0
  · have hx0 : x = 0 := eq_zero_of_sq_eq_zero hx
    have hval : ∑ i, ∑ j, gCart A B x i j * v i * v j = A (sq x) * sq v := by
      rw [gCart_quadratic, hx0]
      simp
    rw [hval]
    constructor
    · exact mul_le_mul_of_nonneg_right (min_le_right _ _) hvnn
    · exact mul_le_mul_of_nonneg_right (le_max_right _ _) hvnn
  · have hpos : 0 < sq x := lt_of_le_of_ne (sq_nonneg' x) (Ne.symm hx)
    have hperp : 0 ≤ sq v - (∑ i, x i * v i) ^ 2 / sq x := by
      rw [sub_nonneg, div_le_iff₀ hpos]
      nlinarith [inner_sq_le x v]
    have hrad : 0 ≤ (∑ i, x i * v i) ^ 2 / sq x := by positivity
    rw [gCart_radial_split hnorm x v hx]
    have hsum : sq v = (∑ i, x i * v i) ^ 2 / sq x
        + (sq v - (∑ i, x i * v i) ^ 2 / sq x) := by ring
    constructor
    · rw [hsum]
      nlinarith [min_le_left (1 : ℝ) (A (sq x)), min_le_right (1 : ℝ) (A (sq x))]
    · rw [hsum]
      nlinarith [le_max_left (1 : ℝ) (A (sq x)), le_max_right (1 : ℝ) (A (sq x))]

/-! ## The regularised radial bound -/

/-- The radial bound with the origin regularised away: no hypothesis on `x`.
The function `√(|x|² + ε²)` is smooth everywhere, and its differential still
has `g`-dual norm at most one. -/
lemma radial_le_speed_reg {A B : ℝ → ℝ} (hApos : ∀ s, 0 < A s)
    (hnorm : ∀ s, A s + s * B s = 1) (x v : Fin N → ℝ) {ε : ℝ} (hε : 0 < ε) :
    (∑ i, x i * v i) / Real.sqrt (sq x + ε ^ 2)
      ≤ Real.sqrt (∑ i, ∑ j, gCart A B x i j * v i * v j) := by
  have hden : 0 < Real.sqrt (sq x + ε ^ 2) := by
    refine Real.sqrt_pos.mpr ?_
    have := sq_nonneg' x
    positivity
  by_cases hx : sq x = 0
  · have hx0 : x = 0 := eq_zero_of_sq_eq_zero hx
    have hnum : (∑ i, x i * v i) = 0 := by
      rw [hx0]
      simp
    rw [hnum, zero_div]
    exact Real.sqrt_nonneg _
  · rcases le_or_gt (∑ i, x i * v i) 0 with hu | hu
    · exact le_trans (div_nonpos_of_nonpos_of_nonneg hu hden.le) (Real.sqrt_nonneg _)
    · refine le_trans ?_ (radial_le_speed hApos hnorm x v hx)
      have hsx : 0 < Real.sqrt (sq x) :=
        Real.sqrt_pos.mpr (lt_of_le_of_ne (sq_nonneg' x) (Ne.symm hx))
      have hmono : Real.sqrt (sq x) ≤ Real.sqrt (sq x + ε ^ 2) := by
        apply Real.sqrt_le_sqrt
        nlinarith
      gcongr

/-- The regularised radius is differentiable everywhere. -/
lemma hasDerivAt_curveNormReg {γ V : ℝ → (Fin N → ℝ)} {t ε : ℝ} (hε : 0 < ε)
    (hd : ∀ i, HasDerivAt (fun u => γ u i) (V t i) t) :
    HasDerivAt (fun u => Real.sqrt (sq (γ u) + ε ^ 2))
      ((∑ i, γ t i * V t i) / Real.sqrt (sq (γ t) + ε ^ 2)) t := by
  have hnn := sq_nonneg' (γ t)
  have hpos : 0 < sq (γ t) + ε ^ 2 := by positivity
  have hsroot : 0 < Real.sqrt (sq (γ t) + ε ^ 2) := Real.sqrt_pos.mpr hpos
  have hsq : HasDerivAt (fun u => sq (γ u) + ε ^ 2) (2 * ∑ i, γ t i * V t i) t := by
    have h1 : HasDerivAt (fun u => ∑ i, γ u i * γ u i)
        (∑ i, (V t i * γ t i + γ t i * V t i)) t :=
      HasDerivAt.fun_sum fun i _ => (hd i).fun_mul (hd i)
    have h2 : HasDerivAt (fun u => sq (γ u)) (2 * ∑ i, γ t i * V t i) t := by
      refine h1.congr_deriv ?_
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun i _ => by ring
    simpa using h2.add_const (ε ^ 2)
  refine (hsq.sqrt (ne_of_gt hpos)).congr_deriv ?_
  field_simp

/-! ## Continuity of the speed -/

lemma continuousOn_curveSpeed {A B : ℝ → ℝ} (hAc : Continuous A) (hBc : Continuous B)
    {γ V : ℝ → (Fin N → ℝ)} {S : Set ℝ}
    (hγ : ∀ i, ContinuousOn (fun t => γ t i) S)
    (hV : ∀ i, ContinuousOn (fun t => V t i) S) :
    ContinuousOn
      (fun t => Real.sqrt (∑ i, ∑ j, gCart A B (γ t) i j * V t i * V t j)) S := by
  have hsq : ContinuousOn (fun t => sq (γ t)) S := by
    unfold sq
    exact continuousOn_finsetSum _ fun i _ => (hγ i).mul (hγ i)
  refine Real.continuous_sqrt.comp_continuousOn ?_
  refine continuousOn_finsetSum _ fun i _ => continuousOn_finsetSum _ fun j _ => ?_
  have hg : ContinuousOn (fun t => gCart A B (γ t) i j) S := by
    unfold gCart
    simp only [Matrix.of_apply]
    exact ((hAc.comp_continuousOn hsq).mul continuousOn_const).add
      ((hBc.comp_continuousOn hsq).mul ((hγ i).mul (hγ j)))
  exact (hg.mul (hV i)).mul (hV j)

/-! ## The length bound -/

/-- The regularised length bound, valid for every curve. -/
theorem curve_length_ge_radial_increment_reg {A B : ℝ → ℝ} (hApos : ∀ s, 0 < A s)
    (hnorm : ∀ s, A s + s * B s = 1) (hAc : Continuous A) (hBc : Continuous B)
    {γ V : ℝ → (Fin N → ℝ)} {a b : ℝ} (hab : a ≤ b)
    (hd : ∀ t ∈ Icc a b, ∀ i, HasDerivAt (fun u => γ u i) (V t i) t)
    (hV : ∀ i, ContinuousOn (fun t => V t i) (Icc a b))
    {ε : ℝ} (hε : 0 < ε) :
    Real.sqrt (sq (γ b) + ε ^ 2) - Real.sqrt (sq (γ a) + ε ^ 2)
      ≤ ∫ t in a..b,
          Real.sqrt (∑ i, ∑ j, gCart A B (γ t) i j * V t i * V t j) := by
  have hγc : ∀ i, ContinuousOn (fun t => γ t i) (Icc a b) := fun i t ht =>
    ((hd t ht i).continuousAt).continuousWithinAt
  have hsqc : ContinuousOn (fun t => sq (γ t) + ε ^ 2) (Icc a b) := by
    refine ContinuousOn.add ?_ continuousOn_const
    unfold sq
    exact continuousOn_finsetSum _ fun i _ => (hγc i).mul (hγc i)
  have hrootpos : ∀ t : ℝ, 0 < Real.sqrt (sq (γ t) + ε ^ 2) := fun t => by
    refine Real.sqrt_pos.mpr ?_
    have := sq_nonneg' (γ t)
    positivity
  -- the radial derivative and its integrability
  have hDc : ContinuousOn
      (fun t => (∑ i, γ t i * V t i) / Real.sqrt (sq (γ t) + ε ^ 2)) (Icc a b) := by
    refine ContinuousOn.div
      (continuousOn_finsetSum _ fun i _ => (hγc i).mul (hV i))
      (Real.continuous_sqrt.comp_continuousOn hsqc) ?_
    exact fun t _ => ne_of_gt (hrootpos t)
  have huIcc : uIcc a b = Icc a b := uIcc_of_le hab
  have hDint : IntervalIntegrable
      (fun t => (∑ i, γ t i * V t i) / Real.sqrt (sq (γ t) + ε ^ 2)) volume a b := by
    refine ContinuousOn.intervalIntegrable ?_
    rw [huIcc]
    exact hDc
  have hSint : IntervalIntegrable
      (fun t => Real.sqrt (∑ i, ∑ j, gCart A B (γ t) i j * V t i * V t j))
      volume a b := by
    refine ContinuousOn.intervalIntegrable ?_
    rw [huIcc]
    exact continuousOn_curveSpeed hAc hBc hγc hV
  -- the fundamental theorem
  have hFTC : (∫ t in a..b, (∑ i, γ t i * V t i) / Real.sqrt (sq (γ t) + ε ^ 2))
      = Real.sqrt (sq (γ b) + ε ^ 2) - Real.sqrt (sq (γ a) + ε ^ 2) := by
    refine intervalIntegral.integral_eq_sub_of_hasDerivAt
      (f := fun u => Real.sqrt (sq (γ u) + ε ^ 2)) ?_ hDint
    intro t ht
    rw [huIcc] at ht
    exact hasDerivAt_curveNormReg hε (fun i => hd t ht i)
  rw [← hFTC]
  refine intervalIntegral.integral_mono_on hab hDint hSint ?_
  intro t _
  exact radial_le_speed_reg hApos hnorm (γ t) (V t) hε

/-- **The `g`-length of a curve is at least its radial increment.**  No
hypothesis on the curve beyond `C¹`: the origin is handled by the
regularisation `√(|x|² + ε²)` and a limit. -/
theorem curve_length_ge_radial_increment {A B : ℝ → ℝ} (hApos : ∀ s, 0 < A s)
    (hnorm : ∀ s, A s + s * B s = 1) (hAc : Continuous A) (hBc : Continuous B)
    {γ V : ℝ → (Fin N → ℝ)} {a b : ℝ} (hab : a ≤ b)
    (hd : ∀ t ∈ Icc a b, ∀ i, HasDerivAt (fun u => γ u i) (V t i) t)
    (hV : ∀ i, ContinuousOn (fun t => V t i) (Icc a b)) :
    Real.sqrt (sq (γ b)) - Real.sqrt (sq (γ a))
      ≤ ∫ t in a..b,
          Real.sqrt (∑ i, ∑ j, gCart A B (γ t) i j * V t i * V t j) := by
  have hlim : Filter.Tendsto
      (fun ε : ℝ => Real.sqrt (sq (γ b) + ε ^ 2) - Real.sqrt (sq (γ a) + ε ^ 2))
      (nhdsWithin 0 (Ioi 0))
      (nhds (Real.sqrt (sq (γ b)) - Real.sqrt (sq (γ a)))) := by
    have hb : Filter.Tendsto (fun ε : ℝ => Real.sqrt (sq (γ b) + ε ^ 2))
        (nhds 0) (nhds (Real.sqrt (sq (γ b)))) := by
      have : Continuous (fun ε : ℝ => Real.sqrt (sq (γ b) + ε ^ 2)) := by fun_prop
      simpa using this.tendsto 0
    have ha : Filter.Tendsto (fun ε : ℝ => Real.sqrt (sq (γ a) + ε ^ 2))
        (nhds 0) (nhds (Real.sqrt (sq (γ a)))) := by
      have : Continuous (fun ε : ℝ => Real.sqrt (sq (γ a) + ε ^ 2)) := by fun_prop
      simpa using this.tendsto 0
    exact (hb.sub ha).mono_left nhdsWithin_le_nhds
  refine le_of_tendsto hlim ?_
  filter_upwards [self_mem_nhdsWithin] with ε hε
  exact curve_length_ge_radial_increment_reg hApos hnorm hAc hBc hab hd hV hε

end CartesianChart
end BryantVerification
