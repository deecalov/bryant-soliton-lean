import BryantVerification.BryantFirstIntegral
import BryantVerification.TipAnalytic

/-!
# The normalized tip germ lies on the unit first-integral level

The rational first integral is singular at `ξ = 0`, so its value cannot be
obtained by direct substitution.  This module computes its right-hand limit
from the regular tip jet.  Only the value and first derivative of `h`, together
with continuity of `p`, enter the calculation.
-/

namespace BryantVerification

open Filter Set
open scoped Topology

/-- Right-limit of the Bryant first integral at a regular tip. -/
theorem bryantFirstIntegral_tendsto_tip
    {n a : ℝ} {h p : ℝ → ℝ}
    (hn2 : n ≠ 2)
    (hh0 : h 0 = 1)
    (hh' : HasDerivAt h a 0)
    (hp : Tendsto p (𝓝[>] (0 : ℝ)) (𝓝 a)) :
    Tendsto (fun ξ ↦ bryantFirstIntegral n ξ (h ξ) (p ξ))
      (𝓝[>] (0 : ℝ))
      (𝓝 (-n * (n - 1) * a / (n - 2) ^ 2)) := by
  let l : Filter ℝ := 𝓝[>] (0 : ℝ)
  have hl_le : l ≤ 𝓝 (0 : ℝ) := inf_le_left
  have hξ : Tendsto (fun ξ : ℝ ↦ ξ) l (𝓝 0) :=
    tendsto_id.mono_left hl_le
  have hh : Tendsto h l (𝓝 1) := by
    simpa [hh0] using hh'.continuousAt.tendsto.mono_left hl_le
  have hslope0 := hh'.tendsto_slope_zero_right
  have hslope :
      Tendsto (fun ξ : ℝ ↦ (h ξ - 1) / ξ) l (𝓝 a) := by
    simpa [l, hh0, div_eq_inv_mul, mul_comm] using hslope0
  have honeMinus :
      Tendsto (fun ξ : ℝ ↦ (1 - h ξ) / ξ) l (𝓝 (-a)) := by
    apply hslope.neg.congr'
    exact Filter.Eventually.of_forall fun ξ ↦ by ring
  have hlinear :
      Tendsto
        (fun ξ : ℝ ↦
          (n - 1) / (n - 2) ^ 2 *
            (-2 * p ξ + (n - 2) * ((1 - h ξ) / ξ))) l
        (𝓝 ((n - 1) / (n - 2) ^ 2 *
          (-2 * a + (n - 2) * (-a)))) := by
    exact (tendsto_const_nhds.mul
      ((tendsto_const_nhds.mul hp).add
        (tendsto_const_nhds.mul honeMinus)))
  let r : ℝ → ℝ := fun ξ ↦
    ((n - 2) * (1 - h ξ) - ξ * p ξ) / ξ
  have hr : Tendsto r l (𝓝 (-(n - 1) * a)) := by
    have hraw : Tendsto
        (fun ξ : ℝ ↦ (n - 2) * ((1 - h ξ) / ξ) - p ξ) l
        (𝓝 ((n - 2) * (-a) - a)) :=
      (tendsto_const_nhds.mul honeMinus).sub hp
    have hraw' : Tendsto
        (fun ξ : ℝ ↦ (n - 2) * ((1 - h ξ) / ξ) - p ξ) l
        (𝓝 (-(n - 1) * a)) := by
      convert hraw using 1
      ring_nf
    apply hraw'.congr'
    filter_upwards [show ∀ᶠ ξ : ℝ in l, 0 < ξ from self_mem_nhdsWithin]
      with ξ hξpos
    dsimp [r]
    field_simp [ne_of_gt hξpos]
  have hden : Tendsto (fun ξ : ℝ ↦ (n - 2) ^ 2 * h ξ) l
      (𝓝 ((n - 2) ^ 2)) := by
    simpa only [Pi.mul_apply, mul_one] using
      (tendsto_const_nhds.mul hh :
        Tendsto (fun ξ : ℝ ↦ (n - 2) ^ 2 * h ξ) l
          (𝓝 ((n - 2) ^ 2 * 1)))
  have hden0 : (n - 2) ^ 2 ≠ 0 := pow_ne_zero 2 (sub_ne_zero.mpr hn2)
  have hsecondModel : Tendsto
      (fun ξ : ℝ ↦ ξ * (r ξ) ^ 2 / ((n - 2) ^ 2 * h ξ)) l
      (𝓝 0) := by
    change Tendsto
      ((fun ξ : ℝ ↦ ξ * (r ξ) ^ 2) /
        (fun ξ : ℝ ↦ (n - 2) ^ 2 * h ξ)) l (𝓝 0)
    simpa only [Pi.mul_apply, Pi.pow_apply, zero_mul, zero_div] using
      (hξ.mul (hr.pow 2)).div hden hden0
  have hsecond : Tendsto
      (fun ξ : ℝ ↦
        ((n - 2) * (1 - h ξ) - ξ * p ξ) ^ 2 /
          ((n - 2) ^ 2 * ξ * h ξ)) l (𝓝 0) := by
    apply hsecondModel.congr'
    filter_upwards [show ∀ᶠ ξ : ℝ in l, 0 < ξ from self_mem_nhdsWithin]
      with ξ hξpos
    dsimp [r]
    field_simp [ne_of_gt hξpos]
  have hsum := hlinear.add hsecond
  convert hsum using 1
  · funext ξ
    rw [bryantFirstIntegral]
    congr 1
    ring
  · congr 1
    field_simp [hn2]
    ring

/-- For the normalized analytic tip solution the singular first integral has
right limit exactly one. -/
theorem tipAnalyticSolution_firstIntegral_tendsto_one
    {n : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6) :
    Tendsto
      (fun ξ ↦ bryantFirstIntegral n ξ
        (tipAnalyticSolution n (normalizedTipSlope n) ξ)
        (tipAnalyticSolutionD1 n (normalizedTipSlope n) ξ))
      (𝓝[>] (0 : ℝ)) (𝓝 1) := by
  have hn2 : n ≠ 2 := by linarith
  have hderiv := tipAnalyticSolution_hasDerivAt
    (a := normalizedTipSlope n) (ξ := 0) hn3 hn6 (by norm_num)
  have hpDeriv := tipAnalyticSolutionD1_hasDerivAt
    (a := normalizedTipSlope n) (ξ := 0) hn3 hn6 (by norm_num)
  have hderiv' : HasDerivAt
      (tipAnalyticSolution n (normalizedTipSlope n))
      (normalizedTipSlope n) 0 := by
    simpa only [tipAnalyticSolutionD1_zero] using hderiv
  have hp : Tendsto (tipAnalyticSolutionD1 n (normalizedTipSlope n))
      (𝓝[>] (0 : ℝ)) (𝓝 (normalizedTipSlope n)) := by
    change Tendsto (tipAnalyticSolutionD1 n (normalizedTipSlope n))
      (𝓝 (0 : ℝ) ⊓ 𝓟 (Ioi 0)) (𝓝 (normalizedTipSlope n))
    simpa only [tipAnalyticSolutionD1_zero] using
      hpDeriv.continuousAt.tendsto.mono_left
        (inf_le_left : 𝓝 (0 : ℝ) ⊓ 𝓟 (Ioi 0) ≤ 𝓝 0)
  have hlim := bryantFirstIntegral_tendsto_tip hn2
    (tipAnalyticSolution_zero n (normalizedTipSlope n)) hderiv' hp
  convert hlim using 1
  rw [normalizedTipSlope]
  have hn0 : n ≠ 0 := by linarith
  have hn1 : n - 1 ≠ 0 := by linarith
  have hn2' : n - 2 ≠ 0 := by linarith
  field_simp [hn0, hn1, hn2']

/-- On every nonsingular interval contained in the convergent analytic tip
disk, the normalized germ lies identically on `I = 1`.  The apparently extra
nonvanishing hypothesis is precisely what is needed to differentiate the
rational first integral; it follows from continuity after shrinking `r`. -/
theorem tipAnalyticSolution_firstIntegral_eq_one_on_Ioo
    {n r : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6) (hr : 0 < r)
    (hdomain : ∀ ξ ∈ Ioo (0 : ℝ) r,
      |normalizedTipSlope n * ξ| < 1 / 32)
    (hnonzero : ∀ ξ ∈ Ioo (0 : ℝ) r,
      tipAnalyticSolution n (normalizedTipSlope n) ξ ≠ 0) :
    ∀ ξ ∈ Ioo (0 : ℝ) r,
      bryantFirstIntegral n ξ
        (tipAnalyticSolution n (normalizedTipSlope n) ξ)
        (tipAnalyticSolutionD1 n (normalizedTipSlope n) ξ) = 1 := by
  let h := tipAnalyticSolution n (normalizedTipSlope n)
  let p := tipAnalyticSolutionD1 n (normalizedTipSlope n)
  let q := tipAnalyticSolutionD2 n (normalizedTipSlope n)
  let F : ℝ → ℝ := fun ξ ↦ bryantFirstIntegral n ξ (h ξ) (p ξ)
  have hn2 : n ≠ 2 := by linarith
  have hconst : ∀ {x y : ℝ}, x ∈ Ioo (0 : ℝ) r → y ∈ Ioo (0 : ℝ) r →
      F x = F y := by
    intro x y hx hy
    apply bryantFirstIntegral_eq_on_Ioo hn2
      (h := h) (p := p) (q := q) (hx := hx) (hy := hy)
    · intro z hz
      exact ne_of_gt hz.1
    · intro z hz
      exact hnonzero z hz
    · intro z hz
      exact tipAnalyticSolution_hasDerivAt hn3 hn6 (hdomain z hz)
    · intro z hz
      exact tipAnalyticSolutionD1_hasDerivAt hn3 hn6 (hdomain z hz)
    · intro z hz
      exact tipAnalyticSolution_familyResidual hn3 hn6 (hdomain z hz)
  have hlim : Tendsto F (𝓝[>] (0 : ℝ)) (𝓝 1) := by
    simpa [F, h, p] using
      tipAnalyticSolution_firstIntegral_tendsto_one hn3 hn6
  intro ξ hξ
  have heq : F =ᶠ[𝓝[>] (0 : ℝ)] (fun _ ↦ F ξ) := by
    filter_upwards [Ioo_mem_nhdsGT hr] with z hz
    exact hconst hz hξ
  have hconstlim : Tendsto F (𝓝[>] (0 : ℝ)) (𝓝 (F ξ)) :=
    tendsto_const_nhds.congr' heq.symm
  exact tendsto_nhds_unique hconstlim hlim

/-- The normalized analytic tip germ therefore supplies, without an extra
numerical premise, a nontrivial right interval on the unit first-integral
level. -/
theorem exists_tipAnalyticSolution_firstIntegral_one_interval
    {n : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6) :
    ∃ r > 0, ∀ ξ ∈ Ioo (0 : ℝ) r,
      bryantFirstIntegral n ξ
        (tipAnalyticSolution n (normalizedTipSlope n) ξ)
        (tipAnalyticSolutionD1 n (normalizedTipSlope n) ξ) = 1 := by
  let a := normalizedTipSlope n
  let h := tipAnalyticSolution n a
  have hh' := tipAnalyticSolution_hasDerivAt
    (a := a) (ξ := 0) hn3 hn6 (by norm_num)
  have hh0 : h 0 = 1 := by
    exact tipAnalyticSolution_zero n a
  have hposEventually : ∀ᶠ ξ in 𝓝 (0 : ℝ), (1 : ℝ) / 2 < h ξ := by
    have := continuousAt_const.eventually_lt hh'.continuousAt
      (show (1 : ℝ) / 2 < h 0 by rw [hh0]; norm_num)
    simpa using this
  rcases mem_nhds_iff_exists_Ioo_subset.mp hposEventually with
    ⟨lo, hi, hlohi, hpos⟩
  let rdom : ℝ := 1 / (64 * (|a| + 1))
  have hrdom : 0 < rdom := by
    dsimp [rdom]
    positivity
  let r := min hi rdom
  have hr : 0 < r := lt_min hlohi.2 hrdom
  refine ⟨r, hr, ?_⟩
  apply tipAnalyticSolution_firstIntegral_eq_one_on_Ioo hn3 hn6 hr
  · intro ξ hξ
    have hξrdom : ξ < rdom := hξ.2.trans_le (min_le_right hi rdom)
    have hax : |a * ξ| = |a| * ξ := by
      rw [abs_mul, abs_of_pos hξ.1]
    rw [hax]
    calc
      |a| * ξ ≤ (|a| + 1) * ξ := by
        exact mul_le_mul_of_nonneg_right (by linarith [abs_nonneg a]) hξ.1.le
      _ < (|a| + 1) * rdom := by
        exact mul_lt_mul_of_pos_left hξrdom (by positivity)
      _ = 1 / 64 := by
        dsimp [rdom]
        field_simp
      _ < 1 / 32 := by norm_num
  · intro ξ hξ
    have hξhi : ξ < hi := hξ.2.trans_le (min_le_left hi rdom)
    have hξlo : lo < ξ := hlohi.1.trans hξ.1
    have hhpos : (1 : ℝ) / 2 < h ξ := hpos ⟨hξlo, hξhi⟩
    exact ne_of_gt ((by norm_num : (0 : ℝ) < 1 / 2).trans hhpos)

end BryantVerification
