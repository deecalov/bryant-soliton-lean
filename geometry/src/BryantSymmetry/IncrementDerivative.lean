import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.Asymptotics.Lemmas

/-!
A function whose increments are, up to a quadratic error, the increment of the argument times
a Lipschitz function at the upper end, is differentiable with that function as derivative.
This is the form in which the divergence theorem gives the derivative of an integral over
sublevels in the level.
-/

noncomputable section
open Filter Topology

namespace BryantVerification.LevelGeometry

/-- The two cases of the increment bound. -/
theorem increment_bound_two_sided {B J : ℝ → ℝ} {a b L : ℝ} (hL : 0 ≤ L)
    (hB : ∀ c c', a < c → c ≤ c' → c' < b →
      |B c' - B c - (c' - c) * J c'| ≤ L * (c' - c) ^ 2)
    (hJ : ∀ c c', a < c → c ≤ c' → c' < b → |J c' - J c| ≤ L * (c' - c))
    {c x : ℝ} (hac : a < c) (hcb : c < b) (hax : a < x) (hxb : x < b) :
    |B x - B c - (x - c) * J c| ≤ 2 * L * (x - c) ^ 2 := by
  rcases le_total c x with hcx | hxc
  · have h1 := hB c x hac hcx hxb
    have h2 := hJ c x hac hcx hxb
    have hd : 0 ≤ x - c := sub_nonneg.mpr hcx
    have e : B x - B c - (x - c) * J c =
        (B x - B c - (x - c) * J x) + (x - c) * (J x - J c) := by ring
    have h3 : |(x - c) * (J x - J c)| ≤ (x - c) * (L * (x - c)) := by
      rw [abs_mul, abs_of_nonneg hd]
      exact mul_le_mul_of_nonneg_left h2 hd
    rw [e]
    calc _ ≤ |B x - B c - (x - c) * J x| + |(x - c) * (J x - J c)| := abs_add_le _ _
      _ ≤ L * (x - c) ^ 2 + (x - c) * (L * (x - c)) := add_le_add h1 h3
      _ = 2 * L * (x - c) ^ 2 := by ring
  · have h1 := hB x c hax hxc hcb
    have e : B x - B c - (x - c) * J c = -(B c - B x - (c - x) * J c) := by ring
    have hsq : (c - x) ^ 2 = (x - c) ^ 2 := by ring
    rw [e, abs_neg]
    calc _ ≤ L * (c - x) ^ 2 := h1
      _ = L * (x - c) ^ 2 := by rw [hsq]
      _ ≤ 2 * L * (x - c) ^ 2 := by nlinarith [sq_nonneg (x - c)]

/-- If `B c' - B c = (c' - c) J(c') + O((c' - c)²)` for `c ≤ c'` in an interval and `J` is
Lipschitz there, then `B` has the derivative `J c` at every point of the interval. -/
theorem hasDerivAt_of_increment_bound {B J : ℝ → ℝ} {a b L : ℝ} (hL : 0 ≤ L)
    (hB : ∀ c c', a < c → c ≤ c' → c' < b →
      |B c' - B c - (c' - c) * J c'| ≤ L * (c' - c) ^ 2)
    (hJ : ∀ c c', a < c → c ≤ c' → c' < b → |J c' - J c| ≤ L * (c' - c))
    {c : ℝ} (hac : a < c) (hcb : c < b) : HasDerivAt B (J c) c := by
  rw [hasDerivAt_iff_isLittleO, Asymptotics.isLittleO_iff]
  intro ε hε
  have hδ : 0 < ε / (2 * L + 1) := div_pos hε (by linarith)
  have hopen : Set.Ioo a b ∈ 𝓝 c := Ioo_mem_nhds hac hcb
  have hball : Metric.ball c (ε / (2 * L + 1)) ∈ 𝓝 c := Metric.ball_mem_nhds c hδ
  filter_upwards [hopen, hball] with x hx hxball
  have hbound := increment_bound_two_sided hL hB hJ hac hcb hx.1 hx.2
  have hdist : |x - c| < ε / (2 * L + 1) := by
    rw [← Real.dist_eq]
    exact hxball
  have h2L : 2 * L * |x - c| ≤ ε := by
    have h1 : (2 * L + 1) * |x - c| ≤ ε := by
      have := (lt_div_iff₀ (by linarith : (0 : ℝ) < 2 * L + 1)).mp hdist
      linarith
    nlinarith [abs_nonneg (x - c)]
  rw [Real.norm_eq_abs, Real.norm_eq_abs, smul_eq_mul]
  calc |B x - B c - (x - c) * J c| ≤ 2 * L * (x - c) ^ 2 := hbound
    _ = 2 * L * |x - c| * |x - c| := by rw [← sq_abs]; ring
    _ ≤ ε * |x - c| := mul_le_mul_of_nonneg_right h2L (abs_nonneg _)

end BryantVerification.LevelGeometry
