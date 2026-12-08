import BryantVerification.MPFICenteredRangeSound

/-! Directional derivatives and the p96 centered enclosure of exact spline expressions. -/

noncomputable section
namespace BryantVerification.MPFIKernel.MPFICompactCertificate
open MPFIEvaluator

/-- Value, gradient and Hessian along the affine segment with direction `(dn, dc)`. -/
def ExactAD2.DifferentiatesAlong (j : ExactAD2 ℝ) (dn dc t : ℝ) : Prop :=
  HasDerivAt j.v (j.n t * dn + j.x t * dc) t ∧
  HasDerivAt j.n (j.nn t * dn + j.nx t * dc) t ∧
  HasDerivAt j.x (j.nx t * dn + j.xx t * dc) t

namespace ExactAD2.DifferentiatesAlong
variable {a b : ExactAD2 ℝ} {dn dc t : ℝ}

theorem add (ha : a.DifferentiatesAlong dn dc t) (hb : b.DifferentiatesAlong dn dc t) :
    (ExactAD2.add a b).DifferentiatesAlong dn dc t := by
  refine ⟨(ha.1.add hb.1).congr_deriv ?_, (ha.2.1.add hb.2.1).congr_deriv ?_,
    (ha.2.2.add hb.2.2).congr_deriv ?_⟩ <;> dsimp [ExactAD2.add] <;> ring

theorem neg (ha : a.DifferentiatesAlong dn dc t) :
    (ExactAD2.neg a).DifferentiatesAlong dn dc t := by
  refine ⟨ha.1.neg.congr_deriv ?_, ha.2.1.neg.congr_deriv ?_, ha.2.2.neg.congr_deriv ?_⟩ <;>
    dsimp [ExactAD2.neg] <;> ring

theorem mul (ha : a.DifferentiatesAlong dn dc t) (hb : b.DifferentiatesAlong dn dc t) :
    (ExactAD2.mul a b).DifferentiatesAlong dn dc t := by
  refine ⟨(ha.1.mul hb.1).congr_deriv ?_,
    ((ha.2.1.mul hb.1).add (ha.1.mul hb.2.1)).congr_deriv ?_,
    ((ha.2.2.mul hb.1).add (ha.1.mul hb.2.2)).congr_deriv ?_⟩ <;>
    dsimp [ExactAD2.mul] <;> ring

theorem inv (ha : a.DifferentiatesAlong dn dc t) (hne : a.v t ≠ 0) :
    (ExactAD2.inv a).DifferentiatesAlong dn dc t := by
  have h := ha.1.inv hne
  refine ⟨h.congr_deriv ?_, (ha.2.1.mul (h.pow 2)).neg.congr_deriv ?_,
    (ha.2.2.mul (h.pow 2)).neg.congr_deriv ?_⟩ <;>
    dsimp [ExactAD2.inv] <;> field_simp [hne] <;> ring

end ExactAD2.DifferentiatesAlong

/-- The arithmetic jet of an exact spline expression along the line through `(n₀, c₀)`. -/
noncomputable def jetOnLine (n₀ c₀ dn dc : ℝ) : ExactExpr → ExactAD2 ℝ
  | .const r => ⟨fun _ => r, 0, 0, 0, 0, 0⟩
  | .n => ⟨fun t => n₀ + t * dn, 1, 0, 0, 0, 0⟩
  | .coordinate => ⟨fun t => c₀ + t * dc, 0, 1, 0, 0, 0⟩
  | .add a b => (jetOnLine n₀ c₀ dn dc a).add (jetOnLine n₀ c₀ dn dc b)
  | .neg a => (jetOnLine n₀ c₀ dn dc a).neg
  | .mul a b => (jetOnLine n₀ c₀ dn dc a).mul (jetOnLine n₀ c₀ dn dc b)
  | .inv a => (jetOnLine n₀ c₀ dn dc a).inv

theorem jetOnLine_value (e : ExactExpr) (n₀ c₀ dn dc t : ℝ) :
    (jetOnLine n₀ c₀ dn dc e).v t = e.eval (n₀ + t * dn) (c₀ + t * dc) := by
  induction e <;> simp_all [jetOnLine, ExactExpr.eval, ExactAD2.add, ExactAD2.neg, ExactAD2.mul, ExactAD2.inv]

/-- Every denominator encountered by the exact arithmetic program is nonzero at this point. -/
def denominatorsNonzero (n c : ℝ) : ExactExpr → Prop
  | .const _ | .n | .coordinate => True
  | .add a b | .mul a b => denominatorsNonzero n c a ∧ denominatorsNonzero n c b
  | .neg a => denominatorsNonzero n c a
  | .inv a => denominatorsNonzero n c a ∧ a.eval n c ≠ 0

theorem jetOnLine_differentiates (e : ExactExpr) (n₀ c₀ dn dc t : ℝ)
    (h : denominatorsNonzero (n₀ + t * dn) (c₀ + t * dc) e) :
    (jetOnLine n₀ c₀ dn dc e).DifferentiatesAlong dn dc t := by
  induction e with
  | const r =>
    simp [jetOnLine, ExactAD2.DifferentiatesAlong, hasDerivAt_const]
  | n =>
    simp [jetOnLine, ExactAD2.DifferentiatesAlong]
    exact ⟨by simpa using (((hasDerivAt_id' t).mul_const dn).const_add n₀), hasDerivAt_const t 1⟩
  | coordinate =>
    simp [jetOnLine, ExactAD2.DifferentiatesAlong]
    exact ⟨by simpa using (((hasDerivAt_id' t).mul_const dc).const_add c₀), hasDerivAt_const t 1⟩
  | add a b ia ib => exact (ia h.1).add (ib h.2)
  | neg a ia => exact (ia h).neg
  | mul a b ia ib => exact (ia h.1).mul (ib h.2)
  | inv a ia =>
    apply (ia h.1).inv
    rw [jetOnLine_value]
    exact h.2

open MPFIFixedCentered

/-- The actual p96 Taylor range contains the value of the exact rational expression.
Only the midpoint and Hessian enclosures and the domain of the reciprocals are needed. -/
theorem exactExpr_centeredRange_contains (e : ExactExpr) (n₀ c₀ dn dc : ℝ)
    (mid full : AD2) (nRange cRange : Interval)
    (hreg : ∀ t ∈ Set.Icc (0:ℝ) 1, denominatorsNonzero (n₀ + t * dn) (c₀ + t * dc) e)
    (hv : (toRat mid.v).Contains ((jetOnLine n₀ c₀ dn dc e).v 0))
    (hn : (toRat mid.n).Contains ((jetOnLine n₀ c₀ dn dc e).n 0))
    (hc : (toRat mid.x).Contains ((jetOnLine n₀ c₀ dn dc e).x 0))
    (hh : ∀ t ∈ Set.Ioo (0:ℝ) 1,
      (toRat full.nn).Contains ((jetOnLine n₀ c₀ dn dc e).nn t) ∧
      (toRat full.nx).Contains ((jetOnLine n₀ c₀ dn dc e).nx t) ∧
      (toRat full.xx).Contains ((jetOnLine n₀ c₀ dn dc e).xx t))
    (hdn : (toRat nRange).Contains dn) (hdc : (toRat cRange).Contains dc) :
    (toRat (centeredRange full mid nRange cRange (Interval.sqr nRange)
      (Interval.sqr cRange) (Interval.mul nRange cRange))).Contains (e.eval (n₀ + dn) (c₀ + dc)) := by
  let j := jetOnLine n₀ c₀ dn dc e
  let first := fun t => j.n t * dn + j.x t * dc
  let second := fun t => (j.nn t * dn + j.nx t * dc) * dn + (j.nx t * dn + j.xx t * dc) * dc
  have hj (t : ℝ) (ht : t ∈ Set.Icc (0:ℝ) 1) : j.DifferentiatesAlong dn dc t :=
    jetOnLine_differentiates e n₀ c₀ dn dc t (hreg t ht)
  have hfirst (t : ℝ) (ht : t ∈ Set.Icc (0:ℝ) 1) : HasDerivAt first (second t) t :=
    ((hj t ht).2.1.mul_const dn).add ((hj t ht).2.2.mul_const dc)
  obtain ⟨t, ht, hvalue⟩ := MPFIEvaluator.exists_secondOrderTaylor_on_segment j.v first second
    (fun s hs => (hj s hs).1.continuousAt.continuousWithinAt)
    (fun s hs => (hfirst s hs).continuousAt.continuousWithinAt)
    (fun s hs => (hj s ⟨hs.1.le, hs.2.le⟩).1)
    (fun s hs => hfirst s ⟨hs.1.le, hs.2.le⟩)
  have he : j.v 1 = e.eval (n₀ + dn) (c₀ + dc) := by
    simpa [j] using jetOnLine_value e n₀ c₀ dn dc 1
  rw [← he, hvalue]
  have hbound := centeredRange_contains hv hn hc (hh t ht).1 (hh t ht).2.1 (hh t ht).2.2 hdn hdc
  convert hbound using 1
  dsimp only [first, second, j]
  ring

/-- An interval evaluation that succeeds proves regularity throughout its input rectangle,
even when its output interval is wider than the centered Taylor result. -/
theorem denominatorsNonzero_of_intervalEval (e : ExactExpr) (nBox cBox : RatInterval) {n c : ℝ}
    (hn : nBox.Contains n) (hc : cBox.Contains c) {r : RatInterval}
    (h : e.intervalEval nBox cBox = some r) : denominatorsNonzero n c e := by
  induction e generalizing r with
  | const _ | n | coordinate => trivial
  | add a b ia ib | mul a b ia ib =>
    cases ha : a.intervalEval nBox cBox with
    | none => simp [ExactExpr.intervalEval, ha] at h
    | some ra =>
      cases hb : b.intervalEval nBox cBox with
      | none => simp [ExactExpr.intervalEval, ha, hb] at h
      | some rb => exact ⟨ia ha, ib hb⟩
  | neg a ia =>
    cases ha : a.intervalEval nBox cBox with
    | none => simp [ExactExpr.intervalEval, ha] at h
    | some ra => exact ia ha
  | inv a ia =>
    cases ha : a.intervalEval nBox cBox with
    | none => simp [ExactExpr.intervalEval, ha] at h
    | some ra =>
      refine ⟨ia ha, ?_⟩
      have hv := a.intervalEval_sound nBox cBox ra n c ha hn hc
      have hInv : ExactInterval.inv? ra = some r := by simpa [ExactExpr.intervalEval, ha] using h
      unfold ExactInterval.inv? at hInv
      split at hInv
      · rename_i hneg
        exact (lt_of_le_of_lt hv.2 (by exact_mod_cast hneg : (ra.upper : ℝ) < 0)).ne
      · split at hInv
        · rename_i hpos
          exact (lt_of_lt_of_le (by exact_mod_cast hpos : (0 : ℝ) < ra.lower) hv.1).ne'
        · contradiction

end BryantVerification.MPFIKernel.MPFICompactCertificate
