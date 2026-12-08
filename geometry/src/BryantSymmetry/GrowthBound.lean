import Mathlib.Analysis.SpecialFunctions.Pow.Deriv
import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.Analysis.Calculus.MeanValue

/-!
A growth bound from a logarithmic derivative bound: if `A > 0` and `A' ≤ (1 + δ) A / (c - s)`
on `(a, ∞)` with `a > s`, then `A(c) ≤ A(c₀) ((c - s) / (c₀ - s))^(1 + δ)` for `a < c₀ ≤ c`.
-/

noncomputable section
open Filter Topology Set

namespace BryantVerification.LevelGeometry

/-- The growth bound. -/
theorem growth_bound_of_log_deriv {A : ℝ → ℝ} {a s δ : ℝ} (has : s ≤ a)
    (hpos : ∀ c, a < c → 0 < A c)
    (hd : ∀ c, a < c → ∃ D, HasDerivAt A D c ∧ D ≤ (1 + δ) * A c / (c - s)) :
    ∀ c₀ c, a < c₀ → c₀ ≤ c → A c ≤ A c₀ * ((c - s) / (c₀ - s)) ^ (1 + δ) := by
  classical
  set W : ℝ → ℝ := fun c => Real.log (A c) - (1 + δ) * Real.log (c - s) with hW
  have hWd (c : ℝ) (hc : a < c) :
      HasDerivAt W (Classical.choose (hd c hc) / A c - (1 + δ) * (1 / (c - s))) c := by
    have hA := (Classical.choose_spec (hd c hc)).1
    have hcs : 0 < c - s := by linarith
    have h1 := HasDerivAt.log hA (hpos c hc).ne'
    have h2 : HasDerivAt (fun x : ℝ => Real.log (x - s)) (1 / (c - s)) c := by
      have h3 := HasDerivAt.log ((hasDerivAt_id c).sub_const s) hcs.ne'
      simpa using h3
    have h := HasDerivAt.sub h1 (HasDerivAt.const_mul (1 + δ) h2)
    exact h
  have hanti : AntitoneOn W (Ioi a) := by
    apply antitoneOn_of_deriv_nonpos (convex_Ioi a)
    · intro x hx
      exact (hWd x hx).continuousAt.continuousWithinAt
    · rw [interior_Ioi]
      intro x hx
      exact (hWd x hx).differentiableAt.differentiableWithinAt
    · rw [interior_Ioi]
      intro x hx
      rw [(hWd x hx).deriv]
      have hD := (Classical.choose_spec (hd x hx)).2
      have hAx := hpos x hx
      have hxs : 0 < x - s := by
        have : a < x := hx
        linarith
      have h1 : Classical.choose (hd x hx) / A x ≤ (1 + δ) / (x - s) := by
        rw [div_le_iff₀ hAx]
        calc Classical.choose (hd x hx) ≤ (1 + δ) * A x / (x - s) := hD
          _ = (1 + δ) / (x - s) * A x := by ring
      have h2 : (1 + δ) * (1 / (x - s)) = (1 + δ) / (x - s) := by ring
      linarith
  intro c₀ c hc₀ hc
  have hc' : a < c := lt_of_lt_of_le hc₀ hc
  have hle : W c ≤ W c₀ := hanti hc₀ hc' hc
  have hA0 := hpos c₀ hc₀
  have hA1 := hpos c hc'
  have hs0 : 0 < c₀ - s := by linarith
  have hs1 : 0 < c - s := by linarith
  have hlog : Real.log (A c) ≤ Real.log (A c₀ * ((c - s) / (c₀ - s)) ^ (1 + δ)) := by
    rw [Real.log_mul hA0.ne' (Real.rpow_pos_of_pos (div_pos hs1 hs0) _).ne',
      Real.log_rpow (div_pos hs1 hs0), Real.log_div hs1.ne' hs0.ne']
    have : Real.log (A c) - (1 + δ) * Real.log (c - s) ≤
        Real.log (A c₀) - (1 + δ) * Real.log (c₀ - s) := hle
    linarith
  exact (Real.log_le_log_iff hA1 (mul_pos hA0 (Real.rpow_pos_of_pos (div_pos hs1 hs0) _))).mp hlog

end BryantVerification.LevelGeometry
