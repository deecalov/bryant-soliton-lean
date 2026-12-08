import BryantSymmetry.WeakAxialConstancy

/-! A continuous weak solution of a scalar linear ODE is the explicit solution.

A continuous `c` on an interval with `∫ c χ' = ∫ k c χ` for every smooth test function `χ`
supported in the interval, `k` smooth: then `c(t) = c(t₀) exp(-∫_{t₀}^t k)`. The integrating
factor `E = exp ∫ k` turns the identity into `∫ (cE) ψ' = 0`, and a continuous function with
vanishing weak derivative is constant.

This is the equation of every spectral coefficient of a weak solution of the vector heat
equation on the shrinking cylinder: no regularity of the solution in time is used. -/
noncomputable section
set_option autoImplicit false
open Set Filter MeasureTheory Metric
open scoped Topology ContDiff
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 800000

theorem bump1_contDiff_top {ε : ℝ} (hε : 0 < ε) : ContDiff ℝ ∞ (bump1 hε) :=
  ContDiffBump.contDiff_normed _

theorem axialProfile_contDiff_top {ε : ℝ} (hε : 0 < ε) (a b : ℝ) :
    ContDiff ℝ ∞ (axialProfile hε a b) := by
  rw [contDiff_infty_iff_deriv]
  refine ⟨fun r => (axialProfile_hasDerivAt hε a b r).differentiableAt, ?_⟩
  have hd : deriv (axialProfile hε a b) = fun r => bump1 hε (r - a) - bump1 hε (r - b) :=
    funext fun r => (axialProfile_hasDerivAt hε a b r).deriv
  rw [hd]
  exact ((bump1_contDiff_top hε).comp (contDiff_id.sub contDiff_const)).sub
    ((bump1_contDiff_top hε).comp (contDiff_id.sub contDiff_const))

/-- A function continuous on an open set and vanishing outside a compact subset is
integrable. -/
theorem integrable_of_continuousOn_compact {U K : Set ℝ} {f : ℝ → ℝ} (hf : ContinuousOn f U)
    (hK : IsCompact K) (hKU : K ⊆ U) (h0 : ∀ x, x ∉ K → f x = 0) : Integrable f := by
  have hs : Function.support f ⊆ K := fun x hx => by
    by_contra h
    exact hx (h0 x h)
  exact (integrableOn_iff_integrable_of_support_subset hs).mp
    ((hf.mono hKU).integrableOn_compact hK)

/-- One-dimensional approximate identity at a point of continuity. -/
theorem bump1_approx {U : Set ℝ} (hU : IsOpen U) {w : ℝ → ℝ} (hw : ContinuousOn w U) {q : ℝ}
    (hq : q ∈ U) {ε' : ℝ} (hε' : 0 < ε') :
    ∃ δ, 0 < δ ∧ ∀ (ε : ℝ) (hε : 0 < ε), ε < δ →
      Integrable (fun x => w x * bump1 hε (x - q)) ∧
        |(∫ x, w x * bump1 hε (x - q)) - w q| ≤ ε' := by
  obtain ⟨δ₁, hδ₁, hball⟩ := Metric.isOpen_iff.mp hU q hq
  have hc : ContinuousAt w q := (hw q hq).continuousAt (hU.mem_nhds hq)
  obtain ⟨δ₂, hδ₂, hcont⟩ := Metric.continuousAt_iff.mp hc ε' hε'
  refine ⟨min δ₁ δ₂, lt_min hδ₁ hδ₂, fun ε hε hεδ => ?_⟩
  have hε1 : ε < δ₁ := hεδ.trans_le (min_le_left _ _)
  have hε2 : ε < δ₂ := hεδ.trans_le (min_le_right _ _)
  have hβc : Continuous fun x => bump1 hε (x - q) :=
    (bump1_contDiff hε).continuous.comp (continuous_id.sub continuous_const)
  have hsub : Icc (q - ε) (q + ε) ⊆ U := fun x hx => hball (by
    rw [mem_ball, Real.dist_eq, abs_lt]
    constructor <;> linarith [hx.1, hx.2])
  have hzero : ∀ x, x ∉ Icc (q - ε) (q + ε) → bump1 hε (x - q) = 0 := fun x hx =>
    bump1_eq_zero hε (by
      by_contra h
      rw [not_le, abs_lt] at h
      exact hx ⟨by linarith [h.1], by linarith [h.2]⟩)
  have hint : Integrable (fun x => w x * bump1 hε (x - q)) :=
    integrable_of_continuousOn_compact (hw.mul hβc.continuousOn) isCompact_Icc hsub
      (fun x hx => by rw [hzero x hx, mul_zero])
  refine ⟨hint, ?_⟩
  have hβi : Integrable (fun x => bump1 hε (x - q)) :=
    integrable_of_continuousOn_compact (U := univ) hβc.continuousOn isCompact_Icc
      (subset_univ _) hzero
  have h1 : ∫ x, bump1 hε (x - q) = 1 := by rw [integral_sub_right_eq_self, bump1_integral]
  have hdiff : (∫ x, w x * bump1 hε (x - q)) - w q = ∫ x, (w x - w q) * bump1 hε (x - q) := by
    have he : (fun x => (w x - w q) * bump1 hε (x - q)) =
        fun x => w x * bump1 hε (x - q) - w q * bump1 hε (x - q) := by
      funext x
      ring
    rw [he, integral_sub hint (hβi.const_mul _), integral_const_mul, h1, mul_one]
  rw [hdiff]
  have hbound : ∀ x, ‖(w x - w q) * bump1 hε (x - q)‖ ≤ ε' * bump1 hε (x - q) := by
    intro x
    rw [norm_mul, Real.norm_of_nonneg (bump1_nonneg hε _)]
    by_cases hx : bump1 hε (x - q) = 0
    · rw [hx, mul_zero, mul_zero]
    · have hlt : |x - q| < ε := bump1_ne_zero hε hx
      have hd : dist x q < δ₂ := by
        rw [Real.dist_eq]
        exact hlt.trans hε2
      have hwd := hcont hd
      rw [Real.dist_eq] at hwd
      exact mul_le_mul_of_nonneg_right (by rw [Real.norm_eq_abs]; exact hwd.le)
        (bump1_nonneg hε _)
  have hfin := norm_integral_le_of_norm_le (hβi.const_mul ε') (Eventually.of_forall hbound)
  rw [integral_const_mul, h1, mul_one, Real.norm_eq_abs] at hfin
  exact hfin

/-- **A continuous function with vanishing weak derivative on an interval is constant.** -/
theorem eq_of_weak_deriv_zero {a b : ℝ} {w : ℝ → ℝ} (hw : ContinuousOn w (Ioo a b))
    (hweak : ∀ ψ : ℝ → ℝ, ContDiff ℝ ∞ ψ → HasCompactSupport ψ → tsupport ψ ⊆ Ioo a b →
      ∫ x, w x * deriv ψ x = 0)
    {p q : ℝ} (hp : p ∈ Ioo a b) (hq : q ∈ Ioo a b) : w p = w q := by
  refine eq_of_forall_dist_le fun ε' hε' => ?_
  have hε2 : 0 < ε'/2 := half_pos hε'
  obtain ⟨δp, hδp, Hp⟩ := bump1_approx isOpen_Ioo hw hp hε2
  obtain ⟨δq, hδq, Hq⟩ := bump1_approx isOpen_Ioo hw hq hε2
  have hm1 : 0 < min p q - a := by
    rw [sub_pos, lt_min_iff]
    exact ⟨hp.1, hq.1⟩
  have hm2 : 0 < b - max p q := by
    rw [sub_pos, max_lt_iff]
    exact ⟨hp.2, hq.2⟩
  have hmin : 0 < min (min δp δq) (min (min (min p q - a) (b - max p q)) 1) :=
    lt_min (lt_min hδp hδq) (lt_min (lt_min hm1 hm2) one_pos)
  obtain ⟨ε, hε, hεlt⟩ : ∃ ε : ℝ, 0 < ε ∧
      ε < min (min δp δq) (min (min (min p q - a) (b - max p q)) 1) :=
    ⟨_, half_pos hmin, half_lt_self hmin⟩
  have hεp : ε < δp := hεlt.trans_le ((min_le_left _ _).trans (min_le_left _ _))
  have hεq : ε < δq := hεlt.trans_le ((min_le_left _ _).trans (min_le_right _ _))
  have hε1 : ε < 1 := hεlt.trans_le ((min_le_right _ _).trans (min_le_right _ _))
  have hma : ε < min p q - a :=
    hεlt.trans_le (((min_le_right _ _).trans (min_le_left _ _)).trans (min_le_left _ _))
  have hmb : ε < b - max p q :=
    hεlt.trans_le (((min_le_right _ _).trans (min_le_left _ _)).trans (min_le_right _ _))
  obtain ⟨hip, hap⟩ := Hp ε hε hεp
  obtain ⟨hiq, haq⟩ := Hq ε hε hεq
  have hψne : ∀ r, axialProfile hε p q r ≠ 0 → r ∈ Icc (min p q - ε) (max p q + ε) :=
    fun r hr => ⟨(axialProfile_ne_zero hε hε1 p q hr).1.le,
      (axialProfile_ne_zero hε hε1 p q hr).2.le⟩
  have hts : tsupport (axialProfile hε p q) ⊆ Icc (min p q - ε) (max p q + ε) :=
    closure_minimal (fun r hr => hψne r hr) isClosed_Icc
  have hIcc : Icc (min p q - ε) (max p q + ε) ⊆ Ioo a b := fun r hr =>
    ⟨by linarith [hr.1], by linarith [hr.2]⟩
  have hcs : HasCompactSupport (axialProfile hε p q) :=
    HasCompactSupport.intro isCompact_Icc fun r hr => by
      by_contra h
      exact hr (hψne r h)
  have h0 := hweak _ (axialProfile_contDiff_top hε p q) hcs (hts.trans hIcc)
  have hder : ∀ x, w x * deriv (axialProfile hε p q) x =
      w x * bump1 hε (x - p) - w x * bump1 hε (x - q) := by
    intro x
    rw [(axialProfile_hasDerivAt hε p q x).deriv]
    ring
  simp_rw [hder] at h0
  rw [integral_sub hip hiq] at h0
  rw [Real.dist_eq, abs_le]
  have h1 := abs_le.mp hap
  have h2 := abs_le.mp haq
  constructor <;> linarith [h1.1, h1.2, h2.1, h2.2, h0]

/-- **A continuous weak solution of `c' = -k c` is the explicit solution.** -/
theorem weak_scalar_ode {a b : ℝ} {c k : ℝ → ℝ} (hc : ContinuousOn c (Ioo a b))
    (hk : ContDiffOn ℝ ∞ k (Ioo a b))
    (hweak : ∀ χ : ℝ → ℝ, ContDiff ℝ ∞ χ → HasCompactSupport χ → tsupport χ ⊆ Ioo a b →
      ∫ s, c s * deriv χ s = ∫ s, k s * c s * χ s)
    {t₀ t : ℝ} (ht₀ : t₀ ∈ Ioo a b) (ht : t ∈ Ioo a b) :
    c t = c t₀ * Real.exp (-∫ s in t₀..t, k s) := by
  have hU : IsOpen (Ioo a b) := isOpen_Ioo
  have hkc : ContinuousOn k (Ioo a b) := hk.continuousOn
  let K : ℝ → ℝ := fun s => ∫ r in t₀..s, k r
  have hK : ∀ s ∈ Ioo a b, HasDerivAt K (k s) s := by
    intro s hs
    have hsub : uIcc t₀ s ⊆ Ioo a b := by
      intro r hr
      rcases le_total t₀ s with h | h
      · rw [uIcc_of_le h] at hr
        exact ⟨ht₀.1.trans_le hr.1, hr.2.trans_lt hs.2⟩
      · rw [uIcc_of_ge h] at hr
        exact ⟨hs.1.trans_le hr.1, hr.2.trans_lt ht₀.2⟩
    exact intervalIntegral.integral_hasDerivAt_right ((hkc.mono hsub).intervalIntegrable)
      (hkc.stronglyMeasurableAtFilter hU s hs) ((hkc s hs).continuousAt (hU.mem_nhds hs))
  have hKs : ContDiffOn ℝ ∞ K (Ioo a b) := by
    rw [contDiffOn_infty_iff_deriv_of_isOpen hU]
    exact ⟨fun s hs => (hK s hs).differentiableAt.differentiableWithinAt,
      hk.congr fun s hs => (hK s hs).deriv⟩
  let E : ℝ → ℝ := fun s => Real.exp (K s)
  have hEs : ContDiffOn ℝ ∞ E (Ioo a b) := Real.contDiff_exp.comp_contDiffOn hKs
  have hE : ∀ s ∈ Ioo a b, HasDerivAt E (k s * E s) s := fun s hs =>
    (hK s hs).exp.congr_deriv (mul_comm _ _)
  have hw : ContinuousOn (fun s => c s * E s) (Ioo a b) := hc.mul hEs.continuousOn
  have key : ∀ ψ : ℝ → ℝ, ContDiff ℝ ∞ ψ → HasCompactSupport ψ → tsupport ψ ⊆ Ioo a b →
      ∫ x, (c x * E x) * deriv ψ x = 0 := by
    intro ψ hψ hψc hψU
    let χ : ℝ → ℝ := fun s => E s * ψ s
    have hχ0 : ∀ s, s ∉ tsupport ψ → χ =ᶠ[𝓝 s] 0 := by
      intro s hs
      filter_upwards [notMem_tsupport_iff_eventuallyEq.mp hs] with r hr
      have hr0 : ψ r = 0 := hr
      show E r * ψ r = 0
      rw [hr0, mul_zero]
    have hχ : ContDiff ℝ ∞ χ := by
      rw [contDiff_iff_contDiffAt]
      intro s
      by_cases hs : s ∈ tsupport ψ
      · exact (hEs.contDiffAt (hU.mem_nhds (hψU hs))).mul hψ.contDiffAt
      · exact contDiffAt_const.congr_of_eventuallyEq (hχ0 s hs)
    have hsupp : Function.support χ ⊆ tsupport ψ := fun s hs =>
      subset_tsupport _ (fun h0 : ψ s = 0 => hs (by
        show E s * ψ s = 0
        rw [h0, mul_zero]))
    have hχts : tsupport χ ⊆ tsupport ψ := closure_minimal hsupp (isClosed_tsupport ψ)
    have hχc : HasCompactSupport χ := hψc.mono' hsupp
    have h := hweak χ hχ hχc (hχts.trans hψU)
    have hχz : ∀ s, s ∉ tsupport ψ → χ s = 0 ∧ deriv χ s = 0 := by
      intro s hs
      refine ⟨(hχ0 s hs).self_of_nhds, ?_⟩
      rw [(hχ0 s hs).deriv_eq]
      exact deriv_const s (0:ℝ)
    have hpt : ∀ s, c s * E s * deriv ψ s = c s * deriv χ s - k s * c s * χ s := by
      intro s
      by_cases hs : s ∈ tsupport ψ
      · have hd := (hE s (hψU hs)).mul (hψ.differentiable (by simp) s).hasDerivAt
        have hd' : deriv χ s = k s * E s * ψ s + E s * deriv ψ s := hd.deriv
        rw [hd']
        show c s * E s * deriv ψ s =
          c s * (k s * E s * ψ s + E s * deriv ψ s) - k s * c s * (E s * ψ s)
        ring
      · have h2 : ψ s = 0 := image_eq_zero_of_notMem_tsupport hs
        have h3 : deriv ψ s = 0 := by
          rw [(notMem_tsupport_iff_eventuallyEq.mp hs).deriv_eq]
          exact deriv_const s (0:ℝ)
        rw [(hχz s hs).1, (hχz s hs).2, h3]
        ring
    have hi1 : Integrable (fun s => c s * deriv χ s) :=
      integrable_of_continuousOn_compact (hc.mul (hχ.continuous_deriv (by simp)).continuousOn)
        hψc (hψU) (fun s hs => by rw [(hχz s hs).2, mul_zero])
    have hi2 : Integrable (fun s => k s * c s * χ s) :=
      integrable_of_continuousOn_compact ((hkc.mul hc).mul hχ.continuous.continuousOn)
        hψc (hψU) (fun s hs => by rw [(hχz s hs).1, mul_zero])
    simp_rw [hpt]
    rw [integral_sub hi1 hi2, h, sub_self]
  have hconst := eq_of_weak_deriv_zero hw key ht ht₀
  have hE0 : E t₀ = 1 := by
    show Real.exp (∫ r in t₀..t₀, k r) = 1
    rw [intervalIntegral.integral_same, Real.exp_zero]
  have hconst' : c t * Real.exp (∫ r in t₀..t, k r) = c t₀ := by
    have h1 : c t * E t = c t₀ * E t₀ := hconst
    rw [hE0, mul_one] at h1
    exact h1
  rw [← hconst', mul_assoc, ← Real.exp_add, add_neg_cancel, Real.exp_zero, mul_one]

end BryantVerification.ParabolicLp
