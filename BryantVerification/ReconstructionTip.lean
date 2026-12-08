import BryantVerification.ReconstructionConsistency
import BryantVerification.AnalyticTools
import BryantVerification.TipAnalytic

/-!
# The analytic layer at the tip

The reconstructed `ξ(r) = reconInv h r` is, near `r = 0`, of the form
`r²·W(r²)` with `W` analytic at `0` and `W 0 = 1`.  This is the fact that
makes the Cartesian metric coefficient `A(s) = ξ(√s)/s` twice differentiable
(indeed analytic) across the tip.

The chain, entirely at the point `0`:

* the germ of half I is `tipProfile n = tipAnalyticSolution n (slope)`, an
  analytic function with value `1`;
* substituting `η = ζ²` in the arclength integral produces the **odd**
  primitive `tipG n w = ∫₀^w dζ/√(tipProfile n (ζ²))` of an analytic even
  integrand — analytic at `0` by the primitive brick, with derivative `1`;
* `reconRadius h ξ = tipG n (√ξ)` on a right neighbourhood of `0`, by
  matching derivatives;
* the analytic local inverse `tipTau` of `tipG` is therefore `√(ξ(r))`, and
  it is odd;
* its square is even, so by the compression brick it is `θ(r²)` with `θ`
  analytic, and `W := dslope θ 0` divides out the double zero.
-/

namespace BryantVerification

open Set Filter intervalIntegral

/-! ## The tip data as analytic functions -/

/-- The half-I germ at the prescribed tip slope. -/
noncomputable def tipProfile (n : ℝ) : ℝ → ℝ :=
  fun ξ => tipAnalyticSolution n (normalizedTipSlope n) ξ

/-- The integrand of the arclength radius after the substitution `η = ζ²`. -/
noncomputable def tipIntegrand (n : ℝ) (w : ℝ) : ℝ :=
  1 / Real.sqrt (tipProfile n (w ^ 2))

/-- The arclength radius in the substituted variable: an odd primitive. -/
noncomputable def tipG (n : ℝ) (w : ℝ) : ℝ :=
  ∫ ζ in (0:ℝ)..w, tipIntegrand n ζ

lemma tipProfile_zero (n : ℝ) : tipProfile n 0 = 1 := by
  simp [tipProfile, tipAnalyticSolution, tipH]

lemma tipProfile_analyticAt {n : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6) :
    AnalyticAt ℝ (tipProfile n) 0 := by
  have hQ : AnalyticAt ℝ (tipUniversalSolution n)
      ((fun ξ : ℝ => normalizedTipSlope n * ξ) 0) := by
    simpa using tipUniversalSolution_analyticAt hn3 hn6
  have hinner : AnalyticAt ℝ (fun ξ : ℝ => normalizedTipSlope n * ξ) 0 :=
    analyticAt_const.mul analyticAt_id
  have hcomp := hQ.comp hinner
  have hall : AnalyticAt ℝ (fun ξ : ℝ => 1 + ξ * (normalizedTipSlope n
      * tipUniversalSolution n (normalizedTipSlope n * ξ))) 0 :=
    analyticAt_const.add (analyticAt_id.mul (analyticAt_const.mul hcomp))
  have hfe : tipProfile n = fun ξ : ℝ => 1 + ξ * (normalizedTipSlope n
      * tipUniversalSolution n (normalizedTipSlope n * ξ)) := by
    funext ξ
    simp [tipProfile, tipAnalyticSolution, tipAnalyticU, tipH]
  rw [hfe]
  exact hall

lemma tipIntegrand_zero (n : ℝ) : tipIntegrand n 0 = 1 := by
  norm_num [tipIntegrand, tipProfile_zero]

lemma tipIntegrand_neg (n : ℝ) (w : ℝ) : tipIntegrand n (-w) = tipIntegrand n w := by
  simp [tipIntegrand]

lemma tipIntegrand_analyticAt {n : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6) :
    AnalyticAt ℝ (tipIntegrand n) 0 := by
  have hsq : AnalyticAt ℝ (fun w : ℝ => w ^ 2) 0 := analyticAt_id.pow 2
  have hcomp : AnalyticAt ℝ (tipProfile n ∘ fun w : ℝ => w ^ 2) 0 :=
    (tipProfile_analyticAt hn3 hn6).comp_of_eq hsq (by norm_num)
  have hcomp2 : AnalyticAt ℝ (Real.sqrt ∘ (tipProfile n ∘ fun w : ℝ => w ^ 2)) 0 :=
    (analyticAt_sqrt one_pos).comp_of_eq hcomp (by norm_num [tipProfile_zero])
  have hne : (Real.sqrt ∘ (tipProfile n ∘ fun w : ℝ => w ^ 2)) 0 ≠ 0 := by
    norm_num [tipProfile_zero]
  have hinv := hcomp2.inv hne
  have hfe : tipIntegrand n = fun w : ℝ => (Real.sqrt (tipProfile n (w ^ 2)))⁻¹ := by
    funext w
    rw [tipIntegrand, one_div]
  rw [hfe]
  exact hinv

lemma tipIntegrand_eventually_continuousAt {n : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6) :
    ∀ᶠ x in nhds (0:ℝ), ContinuousAt (tipIntegrand n) x :=
  (tipIntegrand_analyticAt hn3 hn6).eventually_analyticAt.mono
    fun _ hx => hx.continuousAt

/-! ## The odd primitive and its analyticity -/

lemma tipG_zero (n : ℝ) : tipG n 0 = 0 :=
  intervalIntegral.integral_same

lemma tipG_hasDerivAt {n : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6) :
    ∀ᶠ w in nhds (0:ℝ), HasDerivAt (tipG n) (tipIntegrand n w) w := by
  obtain ⟨ρ, hρ, hball⟩ :=
    Metric.eventually_nhds_iff.mp (tipIntegrand_eventually_continuousAt hn3 hn6)
  filter_upwards [Metric.ball_mem_nhds (0:ℝ) hρ] with w hw
  have hwd : dist w (0:ℝ) < ρ := Metric.mem_ball.mp hw
  have hint : IntervalIntegrable (tipIntegrand n) MeasureTheory.volume 0 w := by
    apply ContinuousOn.intervalIntegrable
    intro x hx
    have hxw : |x| ≤ |w| := by
      rcases le_total 0 w with hcase | hcase
      · rw [uIcc_of_le hcase] at hx
        rw [abs_of_nonneg hx.1, abs_of_nonneg hcase]
        exact hx.2
      · rw [uIcc_of_ge hcase] at hx
        rw [abs_of_nonpos hx.2, abs_of_nonpos hcase]
        linarith [hx.1]
    have hxd : dist x (0:ℝ) < ρ := by
      rw [Real.dist_eq, sub_zero]
      rw [Real.dist_eq, sub_zero] at hwd
      exact lt_of_le_of_lt hxw hwd
    exact (hball hxd).continuousWithinAt
  have hmeas : StronglyMeasurableAtFilter (tipIntegrand n) (nhds w)
      MeasureTheory.volume := by
    refine ContinuousAt.stronglyMeasurableAtFilter Metric.isOpen_ball
      (fun x hx => hball ?_) w hw
    exact Metric.mem_ball.mp hx
  exact intervalIntegral.integral_hasDerivAt_right hint hmeas (hball hwd)

lemma tipG_neg (n : ℝ) (w : ℝ) : tipG n (-w) = -tipG n w := by
  have h2 := intervalIntegral.integral_comp_neg (a := (0:ℝ)) (b := w)
    (f := tipIntegrand n)
  rw [neg_zero] at h2
  have h3 : (∫ ζ in (-w)..(0:ℝ), tipIntegrand n ζ) = tipG n w := by
    unfold tipG
    rw [← h2]
    apply intervalIntegral.integral_congr
    intro x _
    exact tipIntegrand_neg n x
  have h4 : tipG n (-w) = -∫ ζ in (-w)..(0:ℝ), tipIntegrand n ζ := by
    rw [tipG, intervalIntegral.integral_symm]
  rw [h4, h3]

lemma tipG_analyticAt {n : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6) :
    AnalyticAt ℝ (tipG n) 0 :=
  analyticAt_zero_of_hasDerivAt_analyticAt (tipIntegrand_analyticAt hn3 hn6)
    (tipG_hasDerivAt hn3 hn6)

lemma tipG_deriv_zero {n : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6) :
    deriv (tipG n) 0 = 1 := by
  have h := (tipG_hasDerivAt hn3 hn6).self_of_nhds
  rw [h.deriv, tipIntegrand_zero]

lemma tipG_deriv_ne {n : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6) :
    deriv (tipG n) 0 ≠ 0 := by
  rw [tipG_deriv_zero hn3 hn6]
  exact one_ne_zero

/-! ## The analytic local inverse -/

/-- The local inverse of the substituted radius: `√(ξ(r))` as an analytic
function of `r`. -/
noncomputable def tipTau (n : ℝ) (hn3 : 3 ≤ n) (hn6 : n ≤ 6) : ℝ → ℝ :=
  ((tipG_analyticAt hn3 hn6).hasStrictDerivAt).localInverse _ _ _
    (tipG_deriv_ne hn3 hn6)

lemma tipTau_analyticAt {n : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6) :
    AnalyticAt ℝ (tipTau n hn3 hn6) 0 := by
  have h := (tipG_analyticAt hn3 hn6).analyticAt_localInverse (tipG_deriv_ne hn3 hn6)
  rw [tipG_zero] at h
  unfold tipTau
  exact h

lemma tipTau_right_inverse {n : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6) :
    ∀ᶠ y in nhds (0:ℝ), tipG n (tipTau n hn3 hn6 y) = y := by
  have h := ((tipG_analyticAt hn3 hn6).hasStrictDerivAt).eventually_right_inverse
    (hf' := tipG_deriv_ne hn3 hn6)
  rw [tipG_zero] at h
  unfold tipTau
  exact h

lemma tipTau_left_inverse {n : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6) :
    ∀ᶠ x in nhds (0:ℝ), tipTau n hn3 hn6 (tipG n x) = x := by
  unfold tipTau
  exact ((tipG_analyticAt hn3 hn6).hasStrictDerivAt).eventually_left_inverse
    (hf' := tipG_deriv_ne hn3 hn6)

lemma tipTau_zero {n : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6) :
    tipTau n hn3 hn6 0 = 0 := by
  have h := (tipTau_left_inverse hn3 hn6).self_of_nhds
  rwa [tipG_zero] at h

lemma tipTau_hasStrictDerivAt {n : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6) :
    HasStrictDerivAt (tipTau n hn3 hn6) 1 0 := by
  have h := ((tipG_analyticAt hn3 hn6).hasStrictDerivAt).to_localInverse
    (hf' := tipG_deriv_ne hn3 hn6)
  have e : (deriv (tipG n) 0)⁻¹ = 1 := by
    rw [tipG_deriv_zero hn3 hn6, inv_one]
  rw [tipG_zero, e] at h
  unfold tipTau
  exact h

lemma tipTau_continuousAt {n : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6) :
    ContinuousAt (tipTau n hn3 hn6) 0 :=
  (tipTau_hasStrictDerivAt hn3 hn6).hasDerivAt.continuousAt

lemma tipTau_eventually_small {n : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6)
    {ρ : ℝ} (hρ : 0 < ρ) :
    ∀ᶠ y in nhds (0:ℝ), |tipTau n hn3 hn6 y| < ρ := by
  have hmem : ∀ᶠ t in nhds (tipTau n hn3 hn6 0), |t| < ρ := by
    rw [tipTau_zero hn3 hn6]
    refine Filter.eventually_of_mem (Metric.ball_mem_nhds (0:ℝ) hρ) fun t ht => ?_
    have := Metric.mem_ball.mp ht
    rwa [Real.dist_eq, sub_zero] at this
  exact (tipTau_continuousAt hn3 hn6).tendsto.eventually hmem

/-- **`tipTau` is odd**: the inverse of the odd `tipG` is odd near `0`. -/
lemma tipTau_odd {n : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6) :
    ∀ᶠ y in nhds (0:ℝ), tipTau n hn3 hn6 (-y) = -tipTau n hn3 hn6 y := by
  obtain ⟨ρ, hρ, hLI⟩ := Metric.eventually_nhds_iff.mp (tipTau_left_inverse hn3 hn6)
  have hneg : Tendsto (fun y : ℝ => -y) (nhds 0) (nhds (0:ℝ)) := by
    simpa using continuous_neg.tendsto (0:ℝ)
  have hev1 := tipTau_eventually_small hn3 hn6 hρ
  have hev2 : ∀ᶠ y in nhds (0:ℝ), |tipTau n hn3 hn6 (-y)| < ρ :=
    hneg.eventually hev1
  have hri2 : ∀ᶠ y in nhds (0:ℝ), tipG n (tipTau n hn3 hn6 (-y)) = -y :=
    hneg.eventually (tipTau_right_inverse hn3 hn6)
  filter_upwards [tipTau_right_inverse hn3 hn6, hri2, hev1, hev2]
    with y hry hry2 h1 h2
  have hGx2 : tipG n (-(tipTau n hn3 hn6 y)) = -y := by
    rw [tipG_neg, hry]
  have e1 : tipTau n hn3 hn6 (tipG n (tipTau n hn3 hn6 (-y)))
      = tipTau n hn3 hn6 (-y) := by
    refine hLI ?_
    rw [Real.dist_eq, sub_zero]
    exact h2
  have e2 : tipTau n hn3 hn6 (tipG n (-(tipTau n hn3 hn6 y)))
      = -(tipTau n hn3 hn6 y) := by
    refine hLI ?_
    rw [Real.dist_eq, sub_zero, abs_neg]
    exact h1
  rw [hry2] at e1
  rw [hGx2] at e2
  rw [← e1, ← e2]

/-! ## Identification with the arclength radius -/

variable {h : ℝ → ℝ}

/-- On a right neighbourhood of the tip the arclength radius is the odd
primitive in the substituted variable: `r(ξ) = tipG n (√ξ)`. -/
lemma reconRadius_eq_tipG {n : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6)
    (hc : ContinuousOn h (Ici 0)) (hpos : ∀ η, 0 ≤ η → 0 < h η)
    {δ : ℝ} (hδ : 0 < δ)
    (hgerm : ∀ ξ ∈ Icc (0:ℝ) δ, h ξ = tipProfile n ξ) :
    ∃ δ' > 0, ∀ ξ, 0 ≤ ξ → ξ < δ' → reconRadius h ξ = tipG n (Real.sqrt ξ) := by
  obtain ⟨ρ₁, hρ₁, hGd⟩ := Metric.eventually_nhds_iff.mp (tipG_hasDerivAt hn3 hn6)
  refine ⟨min δ (ρ₁ ^ 2), lt_min hδ (by positivity), ?_⟩
  have hkey : ∀ ξ, 0 < ξ → ξ < min δ (ρ₁ ^ 2) →
      HasDerivAt (fun ξ' => tipG n (Real.sqrt ξ')) (reconIntegrand h ξ) ξ := by
    intro ξ hξpos hξlt
    have hξδ : ξ ≤ δ := le_of_lt (lt_of_lt_of_le hξlt (min_le_left _ _))
    have hsρ : dist (Real.sqrt ξ) (0:ℝ) < ρ₁ := by
      rw [Real.dist_eq, sub_zero, abs_of_nonneg (Real.sqrt_nonneg ξ)]
      rw [Real.sqrt_lt' hρ₁]
      exact lt_of_lt_of_le hξlt (min_le_right _ _)
    have hGd' := hGd hsρ
    have hs := Real.hasDerivAt_sqrt (ne_of_gt hξpos)
    have hcomp := hGd'.comp ξ hs
    have hval : tipIntegrand n (Real.sqrt ξ) * (1 / (2 * Real.sqrt ξ))
        = reconIntegrand h ξ := by
      unfold tipIntegrand reconIntegrand
      rw [Real.sq_sqrt hξpos.le, ← hgerm ξ ⟨hξpos.le, hξδ⟩,
        Real.sqrt_mul hξpos.le]
      have h1 : Real.sqrt ξ ≠ 0 := ne_of_gt (Real.sqrt_pos.mpr hξpos)
      have h2 : Real.sqrt (h ξ) ≠ 0 :=
        ne_of_gt (Real.sqrt_pos.mpr (hpos ξ hξpos.le))
      field_simp
    rw [hval] at hcomp
    exact hcomp
  -- the difference has zero derivative on the open interval, hence is
  -- constant there; continuity at the tip pins the constant to zero
  intro ξ hξ0 hξlt
  rcases eq_or_lt_of_le hξ0 with rfl | hξpos
  · rw [reconRadius_zero, Real.sqrt_zero, tipG_zero]
  · set D := fun ξ' => tipG n (Real.sqrt ξ') - reconRadius h ξ' with hD
    have hDd : ∀ x ∈ Ioo (0:ℝ) (min δ (ρ₁ ^ 2)), HasDerivAt D 0 x := by
      intro x hx
      have h1 := hkey x hx.1 hx.2
      have h2 := reconRadius_hasDerivAt hc hpos hx.1
      have h3 := h1.sub h2
      rw [sub_self] at h3
      exact h3
    have hconst : ∀ x ∈ Ioo (0:ℝ) (min δ (ρ₁ ^ 2)),
        ∀ y ∈ Ioo (0:ℝ) (min δ (ρ₁ ^ 2)), D x = D y := by
      intro x hx y hy
      have hdiff : DifferentiableOn ℝ D (Ioo (0:ℝ) (min δ (ρ₁ ^ 2))) :=
        fun z hz => ((hDd z hz).differentiableAt).differentiableWithinAt
      have hzero : ∀ z ∈ Ioo (0:ℝ) (min δ (ρ₁ ^ 2)),
          fderivWithin ℝ D (Ioo (0:ℝ) (min δ (ρ₁ ^ 2))) z = 0 := by
        intro z hz
        have hF := hasDerivAt_iff_hasFDerivAt.mp (hDd z hz)
        rw [fderivWithin_of_isOpen isOpen_Ioo hz, HasFDerivAt.fderiv hF]
        ext
        simp
      exact (convex_Ioo _ _).is_const_of_fderivWithin_eq_zero hdiff hzero hx hy
    -- the tip limit of `D` is zero
    have htend : Tendsto D (nhdsWithin (0:ℝ) (Ioi 0)) (nhds 0) := by
      have h1 : Tendsto (fun ξ' => tipG n (Real.sqrt ξ'))
          (nhdsWithin (0:ℝ) (Ioi 0)) (nhds 0) := by
        have hGc : ContinuousAt (tipG n) 0 :=
          ((tipG_hasDerivAt hn3 hn6).self_of_nhds).continuousAt
        have hsc : Tendsto (fun ξ' : ℝ => Real.sqrt ξ') (nhds 0) (nhds 0) := by
          simpa [Real.sqrt_zero] using Real.continuous_sqrt.tendsto (0:ℝ)
        have := hGc.tendsto.comp hsc
        rw [tipG_zero] at this
        exact this.mono_left nhdsWithin_le_nhds
      have h2 : Tendsto (reconRadius h) (nhdsWithin (0:ℝ) (Ioi 0)) (nhds 0) := by
        have hcw := reconRadius_continuousOn hc hpos 0 (le_refl (0:ℝ))
        unfold ContinuousWithinAt at hcw
        rw [reconRadius_zero] at hcw
        exact hcw.mono_left (nhdsWithin_mono _ Ioi_subset_Ici_self)
      simpa using h1.sub h2
    have hCval : D ξ = 0 := by
      have hmem : ξ ∈ Ioo (0:ℝ) (min δ (ρ₁ ^ 2)) := ⟨hξpos, hξlt⟩
      have hevc : (fun _ : ℝ => D ξ) =ᶠ[nhdsWithin (0:ℝ) (Ioi 0)] D := by
        filter_upwards [Ioo_mem_nhdsGT (lt_min hδ (by positivity : (0:ℝ) < ρ₁ ^ 2))]
          with x hx
        exact (hconst x hx ξ hmem).symm
      have htend2 : Tendsto D (nhdsWithin (0:ℝ) (Ioi 0)) (nhds (D ξ)) :=
        Tendsto.congr' hevc tendsto_const_nhds
      exact tendsto_nhds_unique htend2 htend
    have : tipG n (Real.sqrt ξ) - reconRadius h ξ = 0 := hCval
    linarith

/-- Strict monotonicity bounds the reconstructed `ξ` by the radius. -/
lemma reconInv_lt (hc : ContinuousOn h (Ici 0))
    (hpos : ∀ η, 0 ≤ η → 0 < h η)
    (htail : Tendsto (fun ξ => ξ * h ξ) atTop (nhds 1))
    {ξ₀ r : ℝ} (hξ₀ : 0 < ξ₀) (hr : 0 ≤ r)
    (hlt : r < reconRadius h ξ₀) :
    reconInv h r < ξ₀ := by
  by_contra hge'
  have hge : ξ₀ ≤ reconInv h r := not_lt.mp hge'
  have h2 : reconRadius h ξ₀ ≤ reconRadius h (reconInv h r) := by
    rcases eq_or_lt_of_le hge with heq | hlt'
    · rw [heq]
    · exact ((reconRadius_strictMonoOn hc hpos) (mem_Ici.mpr hξ₀.le)
        (mem_Ici.mpr (le_trans hξ₀.le hge)) hlt').le
  rw [reconRadius_reconInv hc hpos htail hr] at h2
  linarith

/-! ## The main expansion at the tip -/

/-- **The tip expansion of the reconstructed profile.**  Near `r = 0`,

`ξ(r) = r² · W(r²)`

with `W` analytic at `0` and `W 0 = 1`. -/
theorem exists_tip_expansion {n : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6)
    (hc : ContinuousOn h (Ici 0)) (hpos : ∀ η, 0 ≤ η → 0 < h η)
    (htail : Tendsto (fun ξ => ξ * h ξ) atTop (nhds 1))
    {δ : ℝ} (hδ : 0 < δ)
    (hgerm : ∀ ξ ∈ Icc (0:ℝ) δ, h ξ = tipProfile n ξ) :
    ∃ W : ℝ → ℝ, AnalyticAt ℝ W 0 ∧ W 0 = 1 ∧
      ∃ ε > 0, ∀ r, 0 ≤ r → r < ε → reconInv h r = r ^ 2 * W (r ^ 2) := by
  -- the even square of the odd inverse, compressed
  have hΨ : AnalyticAt ℝ (fun w => tipTau n hn3 hn6 w ^ 2) 0 :=
    (tipTau_analyticAt hn3 hn6).pow 2
  have heven : ∀ᶠ w in nhds (0:ℝ),
      (fun w => tipTau n hn3 hn6 w ^ 2) (-w) = (fun w => tipTau n hn3 hn6 w ^ 2) w := by
    filter_upwards [tipTau_odd hn3 hn6] with w hw
    rw [hw, neg_sq]
  obtain ⟨θ, hθan, hθeq⟩ := exists_analyticAt_comp_sq_of_even hΨ heven
  have hθ0 : θ 0 = 0 := by
    have h1 : tipTau n hn3 hn6 0 ^ 2 = θ ((0:ℝ) ^ 2) := hθeq.self_of_nhds
    rw [tipTau_zero hn3 hn6] at h1
    norm_num at h1
    linarith
  obtain ⟨pθ, hpθ⟩ := hθan
  have hWan : AnalyticAt ℝ (dslope θ 0) 0 :=
    hpθ.has_fpower_series_dslope_fslope.analyticAt
  have hsw : ∀ s : ℝ, s * dslope θ 0 s = θ s := by
    intro s
    have h1 := sub_smul_dslope θ 0 s
    rw [sub_zero, hθ0, sub_zero, smul_eq_mul] at h1
    exact h1
  -- the identification thresholds
  obtain ⟨δ', hδ', hRR⟩ := reconRadius_eq_tipG hn3 hn6 hc hpos hδ hgerm
  obtain ⟨ρ, hρ, hLI⟩ := Metric.eventually_nhds_iff.mp (tipTau_left_inverse hn3 hn6)
  obtain ⟨ε₄, hε₄, hθb⟩ := Metric.eventually_nhds_iff.mp hθeq
  set ξs := min δ' (ρ ^ 2)
  have hξspos : 0 < ξs := lt_min hδ' (by positivity)
  set ε₁ := reconRadius h ξs
  have hε₁ : 0 < ε₁ := by
    have := reconRadius_strictMonoOn hc hpos (le_refl (0:ℝ))
      (mem_Ici.mpr hξspos.le) hξspos
    rw [reconRadius_zero] at this
    exact this
  set ε := min ε₁ ε₄
  have hεpos : 0 < ε := lt_min hε₁ hε₄
  -- the core identification: `tipTau r = √(ξ(r))`, and its square is `θ (r²)`
  have hcore : ∀ r, 0 ≤ r → r < ε →
      reconInv h r = tipTau n hn3 hn6 r ^ 2
        ∧ tipTau n hn3 hn6 r ^ 2 = θ (r ^ 2) := by
    intro r hr0 hrε
    have hrε₁ : r < ε₁ := lt_of_lt_of_le hrε (min_le_left _ _)
    have hrε₄ : r < ε₄ := lt_of_lt_of_le hrε (min_le_right _ _)
    have hrd4 : dist r (0:ℝ) < ε₄ := by
      rw [Real.dist_eq, sub_zero, abs_of_nonneg hr0]; exact hrε₄
    -- the reconstructed `ξ` is small
    have hΞlt : reconInv h r < ξs :=
      reconInv_lt hc hpos htail hξspos hr0 hrε₁
    have hΞ0 : 0 ≤ reconInv h r := reconInv_nonneg hc hpos htail hr0
    -- `tipG` at `√ξ(r)` gives back `r`
    have hG1 : tipG n (Real.sqrt (reconInv h r)) = r := by
      have h1 := hRR (reconInv h r) hΞ0
        (lt_of_lt_of_le hΞlt (min_le_left _ _))
      rw [← h1, reconRadius_reconInv hc hpos htail hr0]
    -- `√ξ(r)` lies in the ball where `tipTau ∘ tipG = id`
    have hsρ : dist (Real.sqrt (reconInv h r)) (0:ℝ) < ρ := by
      rw [Real.dist_eq, sub_zero, abs_of_nonneg (Real.sqrt_nonneg _),
        Real.sqrt_lt' hρ]
      exact lt_of_lt_of_le hΞlt (min_le_right _ _)
    have e1 : tipTau n hn3 hn6 (tipG n (Real.sqrt (reconInv h r)))
        = Real.sqrt (reconInv h r) := hLI hsρ
    rw [hG1] at e1
    refine ⟨?_, hθb hrd4⟩
    rw [e1, Real.sq_sqrt hΞ0]
  have hid : ∀ r, 0 ≤ r → r < ε → reconInv h r = r ^ 2 * dslope θ 0 (r ^ 2) := by
    intro r hr0 hrε
    obtain ⟨h1, h2⟩ := hcore r hr0 hrε
    rw [h1, h2, ← hsw (r ^ 2)]
  -- the value `W 0 = 1`, read off the slope of `tipTau` at `0`
  have hW0 : dslope θ 0 0 = 1 := by
    have hslope : Tendsto (fun r => tipTau n hn3 hn6 r / r)
        (nhdsWithin (0:ℝ) (Ioi 0)) (nhds 1) := by
      have h1 := hasDerivAt_iff_tendsto_slope.mp
        (tipTau_hasStrictDerivAt hn3 hn6).hasDerivAt
      have h2 : Tendsto (slope (tipTau n hn3 hn6) 0)
          (nhdsWithin (0:ℝ) (Ioi 0)) (nhds 1) :=
        h1.mono_left (nhdsWithin_mono _ fun x hx => ne_of_gt hx)
      refine h2.congr' ?_
      filter_upwards [self_mem_nhdsWithin] with r _
      rw [slope_def_field, tipTau_zero hn3 hn6, sub_zero, sub_zero]
    have hWeq : (fun r => (tipTau n hn3 hn6 r / r) ^ 2)
        =ᶠ[nhdsWithin (0:ℝ) (Ioi 0)] fun r => dslope θ 0 (r ^ 2) := by
      filter_upwards [Ioo_mem_nhdsGT hεpos] with r hr
      have hr2 : r ^ 2 ≠ 0 := pow_ne_zero 2 (ne_of_gt hr.1)
      obtain ⟨_, h2⟩ := hcore r hr.1.le hr.2
      have h3 := hsw (r ^ 2)
      rw [← h2] at h3
      have h4 : dslope θ 0 (r ^ 2) = tipTau n hn3 hn6 r ^ 2 / r ^ 2 := by
        rw [eq_div_iff hr2]
        linear_combination h3
      rw [h4, div_pow]
    have hlim1 : Tendsto (fun r => (tipTau n hn3 hn6 r / r) ^ 2)
        (nhdsWithin (0:ℝ) (Ioi 0)) (nhds 1) := by
      have := hslope.pow 2
      simpa using this
    have hlim2 : Tendsto (fun r => dslope θ 0 (r ^ 2))
        (nhdsWithin (0:ℝ) (Ioi 0)) (nhds (dslope θ 0 0)) := by
      have hsq0 : Tendsto (fun r : ℝ => r ^ 2) (nhds 0) (nhds 0) := by
        simpa using (continuous_pow 2).tendsto (0:ℝ)
      exact (hWan.continuousAt.tendsto.comp hsq0).mono_left nhdsWithin_le_nhds
    exact tendsto_nhds_unique hlim2 (Tendsto.congr' hWeq hlim1)
  exact ⟨dslope θ 0, hWan, hW0, ε, hεpos, hid⟩

end BryantVerification
