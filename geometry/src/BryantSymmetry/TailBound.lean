import Mathlib.Analysis.SpecialFunctions.Pow.Deriv
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Analysis.SpecialFunctions.Pow.Asymptotics

/-!
A bound for a function from a lower bound of its derivative and its limit at infinity.

If `V → 0` at infinity and `V' ≥ -K c^(-q)` on `(a, ∞)` with `q > 1`, then
`V(c) ≤ K c^(1 - q) / (q - 1)` there. This is the last step of the proof of Proposition 2.11
of Brendle, arXiv 1202.1264 (with `q = 3` it gives `V = O(c^(-2))`).
-/

noncomputable section
open Filter Topology Set

namespace BryantVerification.LevelGeometry

/-- The tail bound. -/
theorem tail_bound_of_deriv_lower {V : ℝ → ℝ} {a K q : ℝ} (hq : 1 < q) (ha : 0 ≤ a)
    (hd : ∀ c, a < c → ∃ D, HasDerivAt V D c ∧ -(K * c ^ (-q)) ≤ D)
    (hlim : Tendsto V atTop (𝓝 0)) :
    ∀ c, a < c → V c ≤ K / (q - 1) * c ^ (1 - q) := by
  classical
  have hq1 : 0 < q - 1 := by linarith
  set W : ℝ → ℝ := fun c => V c - K / (q - 1) * c ^ (1 - q) with hW
  have hWd (c : ℝ) (hc : a < c) :
      HasDerivAt W (Classical.choose (hd c hc) + K * c ^ (-q)) c := by
    have hc0 : 0 < c := lt_of_le_of_lt ha hc
    have hV := (Classical.choose_spec (hd c hc)).1
    have hp : HasDerivAt (fun x : ℝ => x ^ (1 - q)) ((1 - q) * c ^ (1 - q - 1)) c :=
      Real.hasDerivAt_rpow_const (Or.inl hc0.ne')
    have h := HasDerivAt.sub hV (HasDerivAt.const_mul (K / (q - 1)) hp)
    have h' : HasDerivAt W
        (Classical.choose (hd c hc) - K / (q - 1) * ((1 - q) * c ^ (1 - q - 1))) c := h
    refine h'.congr_deriv ?_
    have he : 1 - q - 1 = -q := by ring
    rw [he]
    field_simp
    ring
  have hmono : MonotoneOn W (Ioi a) := by
    apply monotoneOn_of_deriv_nonneg (convex_Ioi a)
    · intro x hx
      exact (hWd x hx).continuousAt.continuousWithinAt
    · rw [interior_Ioi]
      intro x hx
      exact (hWd x hx).differentiableAt.differentiableWithinAt
    · rw [interior_Ioi]
      intro x hx
      rw [(hWd x hx).deriv]
      have hD := (Classical.choose_spec (hd x hx)).2
      linarith
  have hWlim : Tendsto W atTop (𝓝 0) := by
    have hpow : Tendsto (fun x : ℝ => x ^ (1 - q)) atTop (𝓝 0) := by
      have := tendsto_rpow_neg_atTop (y := q - 1) hq1
      refine this.congr' ?_
      filter_upwards [eventually_gt_atTop 0] with x hx
      congr 1
      ring
    have h := hlim.sub (hpow.const_mul (K / (q - 1)))
    simpa using h
  intro c hc
  have hle : W c ≤ 0 := by
    refine ge_of_tendsto hWlim ?_
    filter_upwards [eventually_gt_atTop c] with d hd'
    exact hmono hc (lt_trans hc hd') hd'.le
  have : V c - K / (q - 1) * c ^ (1 - q) ≤ 0 := hle
  linarith

end BryantVerification.LevelGeometry
