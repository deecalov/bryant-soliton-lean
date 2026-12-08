import BryantVerification.TipFirstIntegral
import BryantVerification.FiniteHorizonExistence

/-!
# A physical seed extracted from the normalized analytic tip germ

The normalized analytic germ already solves the Bryant equation and lies on
the unit first-integral level.  This file shrinks its convergence interval so
that the strict physical signs also hold, and packages any sufficiently small
positive point as initial data for the finite-horizon construction.
-/

namespace BryantVerification

open Filter Set
open scoped Topology

/-- The exact phase point obtained by evaluating the normalized analytic tip
germ at a positive nonsingular time `δ`. -/
noncomputable def normalizedTipPhaseState (n δ : ℝ) : BryantPhaseSpace :=
  (δ,
    tipAnalyticSolution n (normalizedTipSlope n) δ,
    tipAnalyticSolutionD1 n (normalizedTipSlope n) δ)

@[simp] theorem normalizedTipPhaseState_time (n δ : ℝ) :
    (normalizedTipPhaseState n δ).1 = δ := rfl

@[simp] theorem normalizedTipPhaseState_value (n δ : ℝ) :
    (normalizedTipPhaseState n δ).2.1 =
      tipAnalyticSolution n (normalizedTipSlope n) δ := rfl

@[simp] theorem normalizedTipPhaseState_slope (n δ : ℝ) :
    (normalizedTipPhaseState n δ).2.2 =
      tipAnalyticSolutionD1 n (normalizedTipSlope n) δ := rfl

/-- On a nontrivial right interval, the normalized analytic tip germ is
strictly physical, lies on `I = 1`, has its displayed first two derivatives,
and solves the exact polynomial Bryant equation. -/
theorem exists_normalizedTip_physical_germ
    {n : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6) :
    ∃ r > 0, ∀ ξ ∈ Ioo (0 : ℝ) r,
      0 < tipAnalyticSolution n (normalizedTipSlope n) ξ ∧
      tipAnalyticSolution n (normalizedTipSlope n) ξ < 1 ∧
      tipAnalyticSolutionD1 n (normalizedTipSlope n) ξ < 0 ∧
      bryantFirstIntegral n ξ
        (tipAnalyticSolution n (normalizedTipSlope n) ξ)
        (tipAnalyticSolutionD1 n (normalizedTipSlope n) ξ) = 1 ∧
      HasDerivAt
        (tipAnalyticSolution n (normalizedTipSlope n))
        (tipAnalyticSolutionD1 n (normalizedTipSlope n) ξ) ξ ∧
      HasDerivAt
        (tipAnalyticSolutionD1 n (normalizedTipSlope n))
        (tipAnalyticSolutionD2 n (normalizedTipSlope n) ξ) ξ ∧
      familyResidual n ξ
        (tipAnalyticSolution n (normalizedTipSlope n) ξ)
        (tipAnalyticSolutionD1 n (normalizedTipSlope n) ξ)
        (tipAnalyticSolutionD2 n (normalizedTipSlope n) ξ) = 0 := by
  let a := normalizedTipSlope n
  let h := tipAnalyticSolution n a
  let p := tipAnalyticSolutionD1 n a
  let q := tipAnalyticSolutionD2 n a
  let u := tipAnalyticU n a
  have ha : a < 0 := by
    dsimp [a, normalizedTipSlope]
    have hn : 0 < n := by linarith
    have hn1 : 0 < n - 1 := by linarith
    have hn2 : 0 < n - 2 := by linarith
    exact div_neg_of_neg_of_pos (neg_neg_of_pos (pow_pos hn2 2))
      (mul_pos hn hn1)
  have hh0 : h 0 = 1 := by
    exact tipAnalyticSolution_zero n a
  have hp0 : p 0 = a := by
    exact tipAnalyticSolutionD1_zero n a
  have hu0 : u 0 = a := by
    simp [u, tipAnalyticU, tipUniversalSolution_zero]
  have hhDeriv0 : HasDerivAt h (p 0) 0 := by
    exact tipAnalyticSolution_hasDerivAt hn3 hn6 (by norm_num)
  have hpDeriv0 : HasDerivAt p (q 0) 0 := by
    exact tipAnalyticSolutionD1_hasDerivAt hn3 hn6 (by norm_num)
  have huContinuous : ContinuousAt u 0 :=
    (tipAnalyticU_analyticAt (n := n) (a := a) hn3 hn6).continuousAt
  have hpositiveNhds : ∀ᶠ ξ in 𝓝 (0 : ℝ), 0 < h ξ := by
    have he := continuousAt_const.eventually_lt hhDeriv0.continuousAt
      (show (0 : ℝ) < h 0 by rw [hh0]; norm_num)
    simpa using he
  have hpNegativeNhds : ∀ᶠ ξ in 𝓝 (0 : ℝ), p ξ < 0 := by
    have he := hpDeriv0.continuousAt.eventually_lt continuousAt_const
      (show p 0 < (0 : ℝ) by rw [hp0]; exact ha)
    simpa using he
  have huNegativeNhds : ∀ᶠ ξ in 𝓝 (0 : ℝ), u ξ < 0 := by
    have he := huContinuous.eventually_lt continuousAt_const
      (show u 0 < (0 : ℝ) by rw [hu0]; exact ha)
    simpa using he
  have hdomainNhds :
      ∀ᶠ ξ in 𝓝 (0 : ℝ), |a * ξ| < 1 / 32 := by
    have hc : ContinuousAt (fun ξ : ℝ ↦ |a * ξ|) 0 := by fun_prop
    have he := hc.eventually_lt continuousAt_const
      (show |a * (0 : ℝ)| < (1 : ℝ) / 32 by norm_num)
    simpa using he
  obtain ⟨rI, hrI, hI⟩ :=
    exists_tipAnalyticSolution_firstIntegral_one_interval hn3 hn6
  have hfirstIntegral : ∀ᶠ ξ in 𝓝[>] (0 : ℝ),
      bryantFirstIntegral n ξ (h ξ) (p ξ) = 1 := by
    apply Filter.Eventually.mono
      (show ∀ᶠ ξ in 𝓝[>] (0 : ℝ), ξ ∈ Ioo (0 : ℝ) rI from
        Ioo_mem_nhdsGT hrI)
    intro ξ hξ
    show bryantFirstIntegral n ξ (h ξ) (p ξ) = 1
    simpa [h, p, a] using hI ξ hξ
  have hpositive : ∀ᶠ ξ in 𝓝[>] (0 : ℝ), 0 < h ξ :=
    hpositiveNhds.filter_mono inf_le_left
  have hpNegative : ∀ᶠ ξ in 𝓝[>] (0 : ℝ), p ξ < 0 :=
    hpNegativeNhds.filter_mono inf_le_left
  have huNegative : ∀ᶠ ξ in 𝓝[>] (0 : ℝ), u ξ < 0 :=
    huNegativeNhds.filter_mono inf_le_left
  have hdomain : ∀ᶠ ξ in 𝓝[>] (0 : ℝ), |a * ξ| < 1 / 32 :=
    hdomainNhds.filter_mono inf_le_left
  have hall : ∀ᶠ ξ in 𝓝[>] (0 : ℝ),
      0 < h ξ ∧ h ξ < 1 ∧ p ξ < 0 ∧
      bryantFirstIntegral n ξ (h ξ) (p ξ) = 1 ∧
      HasDerivAt h (p ξ) ξ ∧ HasDerivAt p (q ξ) ξ ∧
      familyResidual n ξ (h ξ) (p ξ) (q ξ) = 0 := by
    filter_upwards [hpositive, hpNegative, huNegative, hdomain,
      hfirstIntegral, self_mem_nhdsWithin]
      with ξ hh hp hu hdom hIξ hξpos
    have hh1 : h ξ < 1 := by
      change tipH ξ (u ξ) < 1
      unfold tipH
      nlinarith [mul_neg_of_pos_of_neg hξpos hu]
    exact ⟨hh, hh1, hp, hIξ,
      tipAnalyticSolution_hasDerivAt hn3 hn6 hdom,
      tipAnalyticSolutionD1_hasDerivAt hn3 hn6 hdom,
      tipAnalyticSolution_familyResidual hn3 hn6 hdom⟩
  rcases mem_nhdsGT_iff_exists_Ioo_subset.mp hall with ⟨r, hr, hrall⟩
  refine ⟨r, hr, ?_⟩
  intro ξ hξ
  simpa [h, p, q, a] using hrall hξ

/-- For every positive target horizon, one can choose a positive exact tip
state strictly before that horizon.  It belongs to the canonical unit-level
finite-horizon box and carries the exact derivative and residual data needed
to initialize the viability argument. -/
theorem exists_normalizedTip_physical_seed
    {n T : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6) (hT : 0 < T) :
    ∃ δ > 0, δ < T ∧
      0 < (normalizedTipPhaseState n δ).2.1 ∧
      (normalizedTipPhaseState n δ).2.1 < 1 ∧
      (normalizedTipPhaseState n δ).2.2 < 0 ∧
      bryantFirstIntegral n δ
        (normalizedTipPhaseState n δ).2.1
        (normalizedTipPhaseState n δ).2.2 = 1 ∧
      normalizedTipPhaseState n δ ∈
        positiveBryantBox δ T (1 / (T + 2)) 1
          ((n - 2) ^ 2 / (2 * (n - 1))) ∧
      HasDerivAt
        (tipAnalyticSolution n (normalizedTipSlope n))
        (tipAnalyticSolutionD1 n (normalizedTipSlope n) δ) δ ∧
      HasDerivAt
        (tipAnalyticSolutionD1 n (normalizedTipSlope n))
        (tipAnalyticSolutionD2 n (normalizedTipSlope n) δ) δ ∧
      familyResidual n δ
        (tipAnalyticSolution n (normalizedTipSlope n) δ)
        (tipAnalyticSolutionD1 n (normalizedTipSlope n) δ)
        (tipAnalyticSolutionD2 n (normalizedTipSlope n) δ) = 0 := by
  obtain ⟨r, hr, hgerm⟩ := exists_normalizedTip_physical_germ hn3 hn6
  let δ := min (r / 2) (T / 2)
  have hδ : 0 < δ := by
    dsimp [δ]
    exact lt_min (half_pos hr) (half_pos hT)
  have hδr : δ < r := by
    calc
      δ ≤ r / 2 := min_le_left _ _
      _ < r := half_lt_self hr
  have hδT : δ < T := by
    calc
      δ ≤ T / 2 := min_le_right _ _
      _ < T := half_lt_self hT
  obtain ⟨hh, hh1, hp, hI, hhDeriv, hpDeriv, hres⟩ :=
    hgerm δ ⟨hδ, hδr⟩
  have hbox := unitFirstIntegral_phase_mem_finiteHorizonBox
    (n := n) (δ := δ) (t := δ) (T := T)
    (h := tipAnalyticSolution n (normalizedTipSlope n) δ)
    (p := tipAnalyticSolutionD1 n (normalizedTipSlope n) δ)
    hn3 le_rfl hδT.le hδ hh hh1.le hp.le hI
  refine ⟨δ, hδ, hδT, ?_, ?_, ?_, ?_, ?_, hhDeriv, hpDeriv, hres⟩
  · simpa using hh
  · simpa using hh1
  · simpa using hp
  · simpa using hI
  · simpa [normalizedTipPhaseState] using hbox

end BryantVerification
