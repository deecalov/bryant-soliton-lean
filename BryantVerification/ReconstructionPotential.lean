import BryantVerification.ReconstructionCoefficients

/-!
# The potential of the reconstructed metric

Stage D7 (first half): the potential data `Fp, F₁, F₂` of the Cartesian chart.

The spherical equation *defines* the potential slope along the arclength
radius: `Sl r = 2(ξp + (n−2)(h−1))/Xd` — the function whose derivative the
consistency lemma `reconInv_potentialDeriv` computes.  In the Cartesian
variable `s = r²` the slope of `F ∘ sq` gives `F₁(s) = Sl(√s)/(2√s)`.

* **Far side** (`s > 0`): `potFar` with its derivative `potFar1`, continuous
  because the derivative of `Sl` is `(n−1)·p(ξ)`.
* **Tip side**: through the germ `h = 1 + ξ·U(ξ)` of half I and `ξ = s·A(s)`
  the same quantity is `potTip = (A·P(sA) + (n−2)·A·U(sA)) / (2√(A·h(sA)))`
  with `P` the derivative of the germ — an analytic function of `s` at `0`.
* The two agree on a right neighbourhood of `0`; a `C¹` three-piece glue
  with a linear left continuation produces `F₁` on `ℝ`, `F₂ = F₁'`
  continuous, and `Fp = ∫₀^s F₁` by the fundamental theorem.
-/

namespace BryantVerification

open Set Filter

variable {h p : ℝ → ℝ}

/-! ## The potential slope along the arclength radius -/

/-- The defined potential slope `f'` along `r`. -/
noncomputable def reconSlope (n : ℝ) (h p : ℝ → ℝ) (r : ℝ) : ℝ :=
  2 * (reconInv h r * p (reconInv h r) + (n - 2) * (h (reconInv h r) - 1)) / reconXd h r

lemma reconSlope_hasDerivAt {n : ℝ} (hc : ContinuousOn h (Ici 0))
    (hpos : ∀ η, 0 ≤ η → 0 < h η)
    (htail : Tendsto (fun ξ => ξ * h ξ) atTop (nhds 1))
    (hpd : ∀ ξ, 0 < ξ → HasDerivAt h (p ξ) ξ)
    (hq : ∀ ξ, 0 < ξ → ∃ q : ℝ, HasDerivAt p q ξ ∧ familyResidual n ξ (h ξ) (p ξ) q = 0)
    {r : ℝ} (hr : 0 < r) :
    HasDerivAt (reconSlope n h p) ((n - 1) * p (reconInv h r)) r := by
  obtain ⟨qv, hpq, hfam⟩ := hq _ (reconInv_pos hc hpos htail hr)
  unfold reconSlope
  exact reconInv_potentialDeriv hc hpos htail hpd hr hpq hfam

/-! ## The far side of `F₁` -/

noncomputable def potFar (n : ℝ) (h p : ℝ → ℝ) (s : ℝ) : ℝ :=
  reconSlope n h p (Real.sqrt s) / (2 * Real.sqrt s)

noncomputable def potFar1 (n : ℝ) (h p : ℝ → ℝ) (s : ℝ) : ℝ :=
  ((n - 1) * p (reconInv h (Real.sqrt s)) - reconSlope n h p (Real.sqrt s) / Real.sqrt s)
    / (4 * Real.sqrt s ^ 2)

lemma potFar_hasDerivAt {n : ℝ} (hc : ContinuousOn h (Ici 0))
    (hpos : ∀ η, 0 ≤ η → 0 < h η)
    (htail : Tendsto (fun ξ => ξ * h ξ) atTop (nhds 1))
    (hpd : ∀ ξ, 0 < ξ → HasDerivAt h (p ξ) ξ)
    (hq : ∀ ξ, 0 < ξ → ∃ q : ℝ, HasDerivAt p q ξ ∧ familyResidual n ξ (h ξ) (p ξ) q = 0)
    {s : ℝ} (hs : 0 < s) :
    HasDerivAt (potFar n h p) (potFar1 n h p s) s := by
  have hsq := Real.sqrt_pos.mpr hs
  have hsne : Real.sqrt s ≠ 0 := ne_of_gt hsq
  have hroot := Real.hasDerivAt_sqrt (ne_of_gt hs)
  have hnum := (reconSlope_hasDerivAt hc hpos htail hpd hq hsq).comp s hroot
  have hden : HasDerivAt (fun s : ℝ => 2 * Real.sqrt s) (2 * (1 / (2 * Real.sqrt s))) s :=
    hroot.const_mul 2
  have hdne : (2 * Real.sqrt s) ≠ 0 := by positivity
  have hdiv := hnum.div hden hdne
  unfold potFar potFar1
  refine hdiv.congr_deriv ?_
  simp only [Function.comp_apply]
  field_simp
  ring

lemma potFar1_continuousAt {n : ℝ} (hc : ContinuousOn h (Ici 0))
    (hpos : ∀ η, 0 ≤ η → 0 < h η)
    (htail : Tendsto (fun ξ => ξ * h ξ) atTop (nhds 1))
    (hpd : ∀ ξ, 0 < ξ → HasDerivAt h (p ξ) ξ)
    (hpc : ∀ ξ, 0 < ξ → ContinuousAt p ξ)
    (hq : ∀ ξ, 0 < ξ → ∃ q : ℝ, HasDerivAt p q ξ ∧ familyResidual n ξ (h ξ) (p ξ) q = 0)
    {s : ℝ} (hs : 0 < s) :
    ContinuousAt (potFar1 n h p) s := by
  have hsq := Real.sqrt_pos.mpr hs
  have hsne : Real.sqrt s ≠ 0 := ne_of_gt hsq
  have hroot : ContinuousAt Real.sqrt s := Real.continuous_sqrt.continuousAt
  have hΞ : ContinuousAt (reconInv h) (Real.sqrt s) := reconInv_continuousAt hc hpos htail hsq
  have hξ := reconInv_pos hc hpos htail hsq
  have hpΞ : ContinuousAt p (reconInv h (Real.sqrt s)) := hpc _ hξ
  have hSl : ContinuousAt (reconSlope n h p) (Real.sqrt s) :=
    (reconSlope_hasDerivAt hc hpos htail hpd hq hsq).continuousAt
  unfold potFar1
  refine ContinuousAt.div ?_ (continuousAt_const.mul (hroot.pow 2)) (by positivity)
  exact (continuousAt_const.mul ((hpΞ.comp hΞ).comp hroot)).sub
    ((hSl.comp hroot).div hroot hsne)

/-! ## The tip side of `F₁` -/

/-- The potential slope through the germ: `ξ = s·A(s)`, `h = 1 + ξ·U(ξ)`,
`p = P(ξ)` with `P` the derivative of the germ. -/
noncomputable def potTip (n : ℝ) (A : ℝ → ℝ) (s : ℝ) : ℝ :=
  (A s * deriv (tipProfile n) (s * A s)
      + (n - 2) * A s * tipAnalyticU n (normalizedTipSlope n) (s * A s))
    / (2 * Real.sqrt (A s * tipProfile n (s * A s)))

lemma potTip_analyticAt {n : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6)
    {A : ℝ → ℝ} (hAan : AnalyticAt ℝ A 0) (hA0 : 0 < A 0) :
    AnalyticAt ℝ (potTip n A) 0 := by
  have hsA : AnalyticAt ℝ (fun s => s * A s) 0 := analyticAt_id.mul hAan
  have hsA0 : (fun s => s * A s) 0 = 0 := by simp
  have hP : AnalyticAt ℝ (deriv (tipProfile n) ∘ fun s => s * A s) 0 :=
    ((tipProfile_analyticAt hn3 hn6).deriv).comp_of_eq hsA hsA0
  have hU : AnalyticAt ℝ (tipAnalyticU n (normalizedTipSlope n) ∘ fun s => s * A s) 0 :=
    (tipAnalyticU_analyticAt hn3 hn6).comp_of_eq hsA hsA0
  have hH : AnalyticAt ℝ (tipProfile n ∘ fun s => s * A s) 0 :=
    (tipProfile_analyticAt hn3 hn6).comp_of_eq hsA hsA0
  have hprod : AnalyticAt ℝ (fun s => A s * (tipProfile n ∘ fun s => s * A s) s) 0 :=
    hAan.mul hH
  have hprod0 : (fun s => A s * (tipProfile n ∘ fun s => s * A s) s) 0 = A 0 := by
    simp [tipProfile_zero]
  have hsqrt : AnalyticAt ℝ
      (Real.sqrt ∘ fun s => A s * (tipProfile n ∘ fun s => s * A s) s) 0 :=
    (analyticAt_sqrt hA0).comp_of_eq hprod hprod0
  have hden : AnalyticAt ℝ
      (fun s => 2 * (Real.sqrt ∘ fun s => A s * (tipProfile n ∘ fun s => s * A s) s) s) 0 :=
    analyticAt_const.mul hsqrt
  have hden0 : (fun s => 2 * (Real.sqrt ∘ fun s => A s * (tipProfile n ∘ fun s => s * A s) s) s) 0
      ≠ 0 := by
    have hs0 : 0 < Real.sqrt (A 0) := Real.sqrt_pos.mpr hA0
    simp only [Function.comp_apply, zero_mul, tipProfile_zero, mul_one]
    exact mul_ne_zero two_ne_zero (ne_of_gt hs0)
  have hnum : AnalyticAt ℝ (fun s => A s * (deriv (tipProfile n) ∘ fun s => s * A s) s
      + (n - 2) * A s * (tipAnalyticU n (normalizedTipSlope n) ∘ fun s => s * A s) s) 0 :=
    (hAan.mul hP).add ((analyticAt_const.mul hAan).mul hU)
  exact hnum.div hden hden0

/-- The germ structure `h = 1 + ξ·U(ξ)`. -/
lemma tipProfile_sub_one (n ξ : ℝ) :
    tipProfile n ξ - 1 = ξ * tipAnalyticU n (normalizedTipSlope n) ξ := by
  unfold tipProfile tipAnalyticSolution tipH
  ring

/-- **The far and the tip formulas agree** at `s = y²` close to the tip. -/
lemma potFar_eq_potTip {n : ℝ}
    (_hc : ContinuousOn h (Ici 0)) (hpos : ∀ η, 0 ≤ η → 0 < h η)
    (hpd : ∀ ξ, 0 < ξ → HasDerivAt h (p ξ) ξ)
    {δ : ℝ} (hgerm : ∀ ξ ∈ Icc (0:ℝ) δ, h ξ = tipProfile n ξ)
    {ρT : ℝ} (hT : ∀ ξ, |ξ| < ρT → AnalyticAt ℝ (tipProfile n) ξ)
    {A : ℝ → ℝ} (hApos : ∀ s, 0 < A s)
    (hAΞ : ∀ t, 0 < t → reconInv h t = t ^ 2 * A (t ^ 2))
    {y : ℝ} (hy : 0 < y) (hyδ : y ^ 2 * A (y ^ 2) < δ) (hyρ : y ^ 2 * A (y ^ 2) < ρT) :
    potFar n h p (y ^ 2) = potTip n A (y ^ 2) := by
  have hξpos : 0 < y ^ 2 * A (y ^ 2) := by have := hApos (y ^ 2); positivity
  have hΞy : reconInv h y = y ^ 2 * A (y ^ 2) := hAΞ y hy
  have hhξ : h (y ^ 2 * A (y ^ 2)) = tipProfile n (y ^ 2 * A (y ^ 2)) :=
    hgerm _ ⟨hξpos.le, hyδ.le⟩
  have hev : h =ᶠ[nhds (y ^ 2 * A (y ^ 2))] tipProfile n := by
    filter_upwards [Ioo_mem_nhds hξpos hyδ] with x hx
    exact hgerm x ⟨hx.1.le, hx.2.le⟩
  have hTd : HasDerivAt (tipProfile n) (deriv (tipProfile n) (y ^ 2 * A (y ^ 2)))
      (y ^ 2 * A (y ^ 2)) :=
    (hT _ (by rw [abs_of_pos hξpos]; exact hyρ)).differentiableAt.hasDerivAt
  have hpξ : p (y ^ 2 * A (y ^ 2)) = deriv (tipProfile n) (y ^ 2 * A (y ^ 2)) :=
    (hpd _ hξpos).unique (hTd.congr_of_eventuallyEq hev)
  have hHpos : 0 < tipProfile n (y ^ 2 * A (y ^ 2)) := by
    rw [← hhξ]; exact hpos _ hξpos.le
  have hApos' := hApos (y ^ 2)
  have hsqAH : 0 < Real.sqrt (A (y ^ 2) * tipProfile n (y ^ 2 * A (y ^ 2))) :=
    Real.sqrt_pos.mpr (mul_pos hApos' hHpos)
  have hsplit : Real.sqrt (y ^ 2 * A (y ^ 2) * tipProfile n (y ^ 2 * A (y ^ 2)))
      = y * Real.sqrt (A (y ^ 2) * tipProfile n (y ^ 2 * A (y ^ 2))) := by
    rw [mul_assoc, Real.sqrt_mul (sq_nonneg y), Real.sqrt_sq hy.le]
  unfold potFar reconSlope reconXd potTip
  rw [Real.sqrt_sq hy.le, hΞy, hhξ, hpξ, tipProfile_sub_one, hsplit]
  have hyne : y ≠ 0 := ne_of_gt hy
  have hsne : Real.sqrt (A (y ^ 2) * tipProfile n (y ^ 2 * A (y ^ 2))) ≠ 0 := ne_of_gt hsqAH
  field_simp

/-! ## `C¹` three-piece gluing with a linear left continuation -/

theorem glue_three_c1 {W W1 F F1 : ℝ → ℝ} {c ρ₀ : ℝ} (hc : 0 < c) (hcρ : c < ρ₀)
    (hWd : ∀ s, |s| < ρ₀ → HasDerivAt W (W1 s) s)
    (hW1c : ∀ s, |s| < ρ₀ → ContinuousAt W1 s)
    (hFd : ∀ s, 0 < s → HasDerivAt F (F1 s) s)
    (hF1c : ∀ s, 0 < s → ContinuousAt F1 s)
    (hagree : ∀ s, 0 < s → s < ρ₀ → F s = W s) :
    ∃ G G1 : ℝ → ℝ, (∀ s, HasDerivAt G (G1 s) s) ∧ Continuous G1
      ∧ (∀ s, 0 < s → G s = F s) ∧ G =ᶠ[nhds 0] W := by
  have habs : ∀ s, 0 < s → s < ρ₀ → |s| < ρ₀ := fun s hs hsρ => by
    rw [abs_of_pos hs]; exact hsρ
  have hFW : ∀ s, 0 < s → s < ρ₀ → F =ᶠ[nhds s] W := fun s hs hsρ => by
    filter_upwards [Ioo_mem_nhds hs hsρ] with x hx
    exact hagree x hx.1 hx.2
  have hagree1 : ∀ s, 0 < s → s < ρ₀ → F1 s = W1 s := fun s hs hsρ =>
    (hFd s hs).unique ((hWd s (habs s hs hsρ)).congr_of_eventuallyEq (hFW s hs hsρ))
  have hcabs : |(-c)| < ρ₀ := by rw [abs_neg, abs_of_pos hc]; exact hcρ
  have hmidabs : ∀ s, -c < s → s ≤ 0 → |s| < ρ₀ := fun s h1 h2 => by
    rw [abs_of_nonpos h2]; linarith
  -- the linear continuation
  set L : ℝ → ℝ := fun s => W (-c) + W1 (-c) * (s + c) with hLdef
  have hLd : ∀ s, HasDerivAt L (W1 (-c)) s := fun s => by
    have h := (((hasDerivAt_id' (x := s)).add_const c).const_mul (W1 (-c))).const_add (W (-c))
    rw [hLdef]
    exact h.congr_deriv (mul_one _)
  have hLc : L (-c) = W (-c) := by
    rw [hLdef]
    simp
  refine ⟨glue3 L W F c, glue3 (fun _ => W1 (-c)) W1 F1 c, ?_, ?_, ?_, ?_⟩
  · intro s
    rcases lt_trichotomy s (-c) with hlt | heq | hgt
    · rw [glue3_of_le hlt.le]
      exact (hLd s).congr_of_eventuallyEq (glue3_eventuallyEq_left hlt)
    · subst heq
      rw [glue3_of_le le_rfl]
      exact glue3_hasDerivAt_junction hc (hLd _) (hWd _ hcabs) hLc
    · rcases le_or_gt s 0 with hs0 | hs0
      · rw [glue3_of_mid hgt hs0]
        exact (hWd s (hmidabs s hgt hs0)).congr_of_eventuallyEq
          (glue3_eventuallyEq_mid hc hgt (by linarith) hagree)
      · rw [glue3_of_pos hc hs0]
        exact (hFd s hs0).congr_of_eventuallyEq (glue3_eventuallyEq_pos hc hs0)
  · rw [continuous_iff_continuousAt]
    intro s
    rcases lt_trichotomy s (-c) with hlt | heq | hgt
    · exact continuousAt_const.congr_of_eventuallyEq (glue3_eventuallyEq_left hlt)
    · subst heq
      exact glue3_continuousAt_junction hc continuousAt_const (hW1c _ hcabs) rfl
    · rcases le_or_gt s 0 with hs0 | hs0
      · exact (hW1c s (hmidabs s hgt hs0)).congr_of_eventuallyEq
          (glue3_eventuallyEq_mid hc hgt (by linarith) hagree1)
      · exact (hF1c s hs0).congr_of_eventuallyEq (glue3_eventuallyEq_pos hc hs0)
  · intro s hs
    exact glue3_of_pos hc hs
  · exact glue3_eventuallyEq_mid hc (by linarith) (by linarith) hagree

/-! ## The potential data -/

/-- **The potential of the reconstructed metric.**  `F₁` is `C¹` on `ℝ`
with continuous derivative `F₂`, `Fp` is a primitive, and on the positive
axis `2t·F₁(t²)` is the defined potential slope along the arclength radius. -/
theorem exists_potential_of_profile_analytic_tip {n : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6)
    (hc : ContinuousOn h (Ici 0)) (hpos : ∀ η, 0 ≤ η → 0 < h η)
    (htail : Tendsto (fun ξ => ξ * h ξ) atTop (nhds 1))
    (hpd : ∀ ξ, 0 < ξ → HasDerivAt h (p ξ) ξ)
    (hpc : ∀ ξ, 0 < ξ → ContinuousAt p ξ)
    (hq : ∀ ξ, 0 < ξ → ∃ q : ℝ, HasDerivAt p q ξ ∧ familyResidual n ξ (h ξ) (p ξ) q = 0)
    {δ : ℝ} (hδ : 0 < δ)
    (hgerm : ∀ ξ ∈ Icc (0:ℝ) δ, h ξ = tipProfile n ξ)
    {A : ℝ → ℝ} (hAan : AnalyticAt ℝ A 0) (hApos : ∀ s, 0 < A s)
    (hAΞ : ∀ t, 0 < t → reconInv h t = t ^ 2 * A (t ^ 2)) :
    ∃ Fp F1 F2 : ℝ → ℝ, (∀ s, HasDerivAt Fp (F1 s) s) ∧ (∀ s, HasDerivAt F1 (F2 s) s)
      ∧ Continuous F2 ∧ (∀ t, 0 < t → 2 * t * F1 (t * t) = reconSlope n h p t)
      ∧ AnalyticAt ℝ Fp 0 := by
  -- the analytic ball of the germ
  obtain ⟨ρT, hρT, hTball⟩ :=
    Metric.eventually_nhds_iff.mp (tipProfile_analyticAt hn3 hn6).eventually_analyticAt
  have hT : ∀ ξ, |ξ| < ρT → AnalyticAt ℝ (tipProfile n) ξ := fun ξ hξ =>
    hTball (by rwa [Real.dist_eq, sub_zero])
  -- the analytic ball of the tip formula
  obtain ⟨ρF, hρF, hFball⟩ :=
    Metric.eventually_nhds_iff.mp (potTip_analyticAt hn3 hn6 hAan (hApos 0)).eventually_analyticAt
  have hF : ∀ s, |s| < ρF → AnalyticAt ℝ (potTip n A) s := fun s hs =>
    hFball (by rwa [Real.dist_eq, sub_zero])
  -- the zone where `s·A(s)` is small
  have hsAc : ContinuousAt (fun s => s * A s) 0 := continuousAt_id.mul hAan.continuousAt
  have hsmall : ∀ᶠ s in nhds (0:ℝ), s * A s < δ ∧ s * A s < ρT := by
    have h1 : ∀ᶠ y in nhds ((fun s => s * A s) 0), y < δ ∧ y < ρT := by
      simp only [zero_mul]
      exact (gt_mem_nhds hδ).and (gt_mem_nhds hρT)
    exact hsAc.tendsto.eventually h1
  obtain ⟨εF, hεF, hεball⟩ := Metric.eventually_nhds_iff.mp hsmall
  set ρ₀ := min ρF εF with hρ₀def
  have hρ₀ : 0 < ρ₀ := lt_min hρF hεF
  -- agreement on `(0, ρ₀)`
  have hagree : ∀ s, 0 < s → s < ρ₀ → potFar n h p s = potTip n A s := by
    intro s hs hsρ
    have hsε : s < εF := lt_of_lt_of_le hsρ (min_le_right _ _)
    have hsmall' := hεball (y := s) (by rw [Real.dist_eq, sub_zero, abs_of_pos hs]; exact hsε)
    have hy : 0 < Real.sqrt s := Real.sqrt_pos.mpr hs
    have hsq : Real.sqrt s ^ 2 = s := Real.sq_sqrt hs.le
    have h := potFar_eq_potTip hc hpos hpd hgerm hT hApos hAΞ hy
      (by rw [hsq]; exact hsmall'.1) (by rw [hsq]; exact hsmall'.2)
    rwa [hsq] at h
  obtain ⟨G, G1, hGd, hG1c, hGF, hGW⟩ := glue_three_c1 (W := potTip n A)
    (W1 := deriv (potTip n A)) (F := potFar n h p) (F1 := potFar1 n h p)
    (c := ρ₀ / 2) (ρ₀ := ρ₀) (by positivity) (by linarith)
    (fun s hs => (hF s (lt_of_lt_of_le hs (min_le_left _ _))).differentiableAt.hasDerivAt)
    (fun s hs => (hF s (lt_of_lt_of_le hs (min_le_left _ _))).deriv.continuousAt)
    (fun s hs => potFar_hasDerivAt hc hpos htail hpd hq hs)
    (fun s hs => potFar1_continuousAt hc hpos htail hpd hpc hq hs)
    hagree
  have hGc : Continuous G := continuous_iff_continuousAt.mpr fun s => (hGd s).continuousAt
  refine ⟨fun s => ∫ x in (0:ℝ)..s, G x, G, G1, ?_, hGd, hG1c, ?_, ?_⟩
  · intro s
    exact intervalIntegral.integral_hasDerivAt_right (hGc.intervalIntegrable 0 s)
      (hGc.stronglyMeasurableAtFilter MeasureTheory.volume (nhds s)) hGc.continuousAt
  · intro t ht
    rw [hGF _ (by positivity)]
    unfold potFar
    rw [Real.sqrt_mul_self ht.le]
    field_simp
  · apply analyticAt_zero_of_hasDerivAt_analyticAt
      ((potTip_analyticAt hn3 hn6 hAan (hApos 0)).congr hGW.symm)
    exact Filter.Eventually.of_forall fun s =>
      intervalIntegral.integral_hasDerivAt_right (hGc.intervalIntegrable 0 s)
        (hGc.stronglyMeasurableAtFilter MeasureTheory.volume (nhds s)) hGc.continuousAt

/-- The original potential interface, obtained by forgetting the analytic tip germ. -/
theorem exists_potential_of_profile {n : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6)
    (hc : ContinuousOn h (Ici 0)) (hpos : ∀ η, 0 ≤ η → 0 < h η)
    (htail : Tendsto (fun ξ => ξ * h ξ) atTop (nhds 1))
    (hpd : ∀ ξ, 0 < ξ → HasDerivAt h (p ξ) ξ)
    (hpc : ∀ ξ, 0 < ξ → ContinuousAt p ξ)
    (hq : ∀ ξ, 0 < ξ → ∃ q : ℝ, HasDerivAt p q ξ ∧ familyResidual n ξ (h ξ) (p ξ) q = 0)
    {δ : ℝ} (hδ : 0 < δ)
    (hgerm : ∀ ξ ∈ Icc (0:ℝ) δ, h ξ = tipProfile n ξ)
    {A : ℝ → ℝ} (hAan : AnalyticAt ℝ A 0) (hApos : ∀ s, 0 < A s)
    (hAΞ : ∀ t, 0 < t → reconInv h t = t ^ 2 * A (t ^ 2)) :
    ∃ Fp F1 F2 : ℝ → ℝ, (∀ s, HasDerivAt Fp (F1 s) s) ∧ (∀ s, HasDerivAt F1 (F2 s) s)
      ∧ Continuous F2 ∧ ∀ t, 0 < t → 2 * t * F1 (t * t) = reconSlope n h p t := by
  obtain ⟨Fp, F1, F2, hFd, hF1d, hF2c, hsl, -⟩ :=
    exists_potential_of_profile_analytic_tip hn3 hn6 hc hpos htail hpd hpc hq
      hδ hgerm hAan hApos hAΞ
  exact ⟨Fp, F1, F2, hFd, hF1d, hF2c, hsl⟩

end BryantVerification
