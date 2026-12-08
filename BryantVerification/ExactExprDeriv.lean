import BryantVerification.ScalarAtlasCellWitness
import Mathlib.Analysis.Calculus.Deriv.Inv

/-!
# Formal coordinate derivatives of exact atlas expressions

The fixed-dimension centered certificates need, for every observable of a
cell's spline program, an honest first and second derivative together with
interval enclosures of both.  Writing those derivative chains by hand for
each chart would be a large and error-prone catalogue, and the blend chart —
the majority of tube cells — would be the worst of it.

This module removes the catalogue.  `ExactExpr.dCoord` is the *formal*
coordinate derivative, computed structurally on the expression tree, and one
induction (`hasDerivAt_eval_dCoord`) proves that it is the analytic
derivative of the evaluation wherever every reciprocal subterm has a
nonvanishing argument.  That side condition (`InvSafe`) is itself extracted
from a successful interval evaluation over the cell: `intervalEval` only
succeeds when every divisor interval excludes zero, so a cell-wide interval
evaluation of the expression certifies differentiability on the whole cell.

The final theorem `scalar_centered_enclosure_of_intervalEval` is the
workhorse of the certificate generator: five interval evaluations — the
observable and its formal derivative at the midpoint, plus the observable,
its derivative, and its second derivative over the cell — yield the
second-order centered enclosure on the entire cell.  All five are plain
kernel reductions of `intervalEval`; no per-chart calculus is left.
-/

namespace BryantVerification.MPFIKernel.MPFIEvaluator

namespace ExactExpr

/-- Formal derivative with respect to the coordinate variable.  The `inv`
rule mirrors `(t⁻¹)' = -(t' · t⁻¹ · t⁻¹)`, so no expression outside the
original tree is ever inverted. -/
def dCoord : ExactExpr → ExactExpr
  | .const _ => .const 0
  | .n => .const 0
  | .coordinate => .const 1
  | .add left right => .add (dCoord left) (dCoord right)
  | .neg term => .neg (dCoord term)
  | .mul left right =>
      .add (.mul (dCoord left) right) (.mul left (dCoord right))
  | .inv term =>
      .neg (.mul (dCoord term) (.mul (.inv term) (.inv term)))

/-- Every reciprocal subterm has a nonvanishing argument at the point. -/
def InvSafe (n x : ℝ) : ExactExpr → Prop
  | .const _ => True
  | .n => True
  | .coordinate => True
  | .add left right => InvSafe n x left ∧ InvSafe n x right
  | .neg term => InvSafe n x term
  | .mul left right => InvSafe n x left ∧ InvSafe n x right
  | .inv term => InvSafe n x term ∧ term.eval n x ≠ 0

/-- **The formal derivative is the analytic derivative.**  One induction
covers every observable of every chart, including the blend chart. -/
theorem hasDerivAt_eval_dCoord {n : ℝ} :
    ∀ (e : ExactExpr) {x : ℝ}, InvSafe n x e →
      HasDerivAt (fun y => e.eval n y) (e.dCoord.eval n x) x := by
  intro e
  induction e with
  | const value =>
      intro x _
      simpa [eval, dCoord] using hasDerivAt_const x ((value : ℚ) : ℝ)
  | n =>
      intro x _
      simpa [eval, dCoord] using hasDerivAt_const x n
  | coordinate =>
      intro x _
      simpa [eval, dCoord] using hasDerivAt_id' (𝕜 := ℝ) x
  | add left right ihLeft ihRight =>
      intro x hs
      exact (ihLeft hs.1).add (ihRight hs.2)
  | neg term ih =>
      intro x hs
      exact (ih hs).neg
  | mul left right ihLeft ihRight =>
      intro x hs
      exact (ihLeft hs.1).mul (ihRight hs.2)
  | inv term ih =>
      intro x hs
      have hderiv := (ih hs.1).inv hs.2
      apply hderiv.congr_deriv
      show -(term.dCoord.eval n x) / term.eval n x ^ 2 =
        -(term.dCoord.eval n x * ((term.eval n x)⁻¹ * (term.eval n x)⁻¹))
      ring

/-- A reciprocal interval evaluation only succeeds away from zero. -/
theorem ne_zero_of_inv?_isSome {interval : RatInterval} {x : ℝ}
    (hsome : (ExactInterval.inv? interval).isSome = true)
    (hx : interval.Contains x) : x ≠ 0 := by
  unfold ExactInterval.inv? at hsome
  split at hsome
  · rename_i hnegative
    have hreal : (interval.upper : ℝ) < 0 := by exact_mod_cast hnegative
    intro hzero
    rw [hzero] at hx
    exact absurd hx.2 (by linarith)
  · split at hsome
    · rename_i hpositive
      have hreal : (0 : ℝ) < (interval.lower : ℝ) := by
        exact_mod_cast hpositive
      intro hzero
      rw [hzero] at hx
      exact absurd hx.1 (by linarith)
    · simp at hsome

/-- **Differentiability from a successful interval evaluation.**  A cell-wide
`intervalEval` succeeds only when every divisor interval excludes zero, and
by soundness the divisor values lie in those intervals, so the expression is
`InvSafe` at every point of the cell. -/
theorem invSafe_of_intervalEval_isSome
    {nRange coordinateRange : RatInterval} {n x : ℝ}
    (hn : nRange.Contains n) (hx : coordinateRange.Contains x) :
    ∀ (e : ExactExpr),
      (intervalEval nRange coordinateRange e).isSome = true →
      InvSafe n x e := by
  intro e
  induction e with
  | const value => intro _; trivial
  | n => intro _; trivial
  | coordinate => intro _; trivial
  | add left right ihLeft ihRight =>
      intro hsome
      cases hleft : intervalEval nRange coordinateRange left with
      | none => simp [intervalEval, hleft] at hsome
      | some leftInterval =>
          cases hright : intervalEval nRange coordinateRange right with
          | none => simp [intervalEval, hleft, hright] at hsome
          | some rightInterval =>
              exact ⟨ihLeft (by rw [hleft]; rfl),
                ihRight (by rw [hright]; rfl)⟩
  | neg term ih =>
      intro hsome
      cases hterm : intervalEval nRange coordinateRange term with
      | none => simp [intervalEval, hterm] at hsome
      | some interval => exact ih (by rw [hterm]; rfl)
  | mul left right ihLeft ihRight =>
      intro hsome
      cases hleft : intervalEval nRange coordinateRange left with
      | none => simp [intervalEval, hleft] at hsome
      | some leftInterval =>
          cases hright : intervalEval nRange coordinateRange right with
          | none => simp [intervalEval, hleft, hright] at hsome
          | some rightInterval =>
              exact ⟨ihLeft (by rw [hleft]; rfl),
                ihRight (by rw [hright]; rfl)⟩
  | inv term ih =>
      intro hsome
      cases hterm : intervalEval nRange coordinateRange term with
      | none => simp [intervalEval, hterm] at hsome
      | some interval =>
          have hinner : (intervalEval nRange coordinateRange term).isSome
              = true := by rw [hterm]; rfl
          have hinv : (ExactInterval.inv? interval).isSome = true := by
            simp only [intervalEval, hterm] at hsome
            exact hsome
          refine ⟨ih hinner, ?_⟩
          exact ne_zero_of_inv?_isSome hinv
            (intervalEval_sound term nRange coordinateRange interval
              n x hterm hn hx)

/-- A degenerate rational interval contains its rational point. -/
theorem point_contains (q : ℚ) :
    (RatInterval.mk q q).Contains ((q : ℚ) : ℝ) :=
  ⟨le_rfl, le_rfl⟩

/-- A rational cell interval contains every real point of the cell. -/
theorem cell_contains {a b : ℚ} {x : ℝ}
    (hx : x ∈ Set.Icc (a : ℝ) (b : ℝ)) :
    (RatInterval.mk a b).Contains x :=
  ⟨hx.1, hx.2⟩

/-- **Certificate workhorse.**  Five plain interval evaluations of an
observable expression — value and formal derivative at the cell midpoint,
plus expression, derivative, and second derivative over the cell — produce
the second-order centered enclosure at every point of the cell.  The two
cell-wide evaluations of the lower orders are consumed only through their
success, which certifies differentiability. -/
theorem scalar_centered_enclosure_of_intervalEval
    (e : ExactExpr) {n : ℝ} {nRange : RatInterval} (hn : nRange.Contains n)
    {a b c : ℚ} (hac : a ≤ c) (hcb : c ≤ b)
    {value first second : RatInterval}
    (hvalue : intervalEval nRange ⟨c, c⟩ e = some value)
    (hfirst : intervalEval nRange ⟨c, c⟩ e.dCoord = some first)
    (hbox : (intervalEval nRange ⟨a, b⟩ e).isSome = true)
    (hboxFirst : (intervalEval nRange ⟨a, b⟩ e.dCoord).isSome = true)
    (hsecond : intervalEval nRange ⟨a, b⟩ e.dCoord.dCoord = some second) :
    ∀ t ∈ Set.Icc (a : ℝ) (b : ℝ),
      (scalarCenteredRange value first second
        (cellDelta a b c) (cellDeltaSq a b c)).Contains (e.eval n t) := by
  have hacR : (a : ℝ) ≤ (c : ℝ) := by exact_mod_cast hac
  have hcbR : (c : ℝ) ≤ (b : ℝ) := by exact_mod_cast hcb
  have hcmem : (c : ℝ) ∈ Set.Icc (a : ℝ) (b : ℝ) := ⟨hacR, hcbR⟩
  exact scalar_centered_enclosure (f := fun y => e.eval n y)
    (f' := fun t => e.dCoord.eval n t)
    (f'' := fun t => e.dCoord.dCoord.eval n t)
    hacR hcbR
    (fun t ht => hasDerivAt_eval_dCoord e
      (invSafe_of_intervalEval_isSome hn (cell_contains ht) e hbox))
    (fun t ht => hasDerivAt_eval_dCoord e.dCoord
      (invSafe_of_intervalEval_isSome hn (cell_contains ht) e.dCoord
        hboxFirst))
    (intervalEval_sound e nRange ⟨c, c⟩ value n c hvalue hn
      (point_contains c))
    (intervalEval_sound e.dCoord nRange ⟨c, c⟩ first n c hfirst hn
      (point_contains c))
    (fun t ht => intervalEval_sound e.dCoord.dCoord nRange ⟨a, b⟩ second
      n t hsecond hn (cell_contains ht))
    (fun t ht => cellDelta_contains ht)
    (fun t ht => cellDeltaSq_contains ht)

/-! ## Folding the zero branches of formal derivatives

At a fixed integer dimension every `n`-directional branch of a formal
derivative is a tree of zeros.  Folding them (and the units produced by
`dCoord coordinate`) shrinks the second-derivative trees severalfold before
the kernel evaluates them.  The folding is interval-exact, so certificates
lose nothing by evaluating the folded trees. -/

/-- Recognizer for the zero constant.  `ExactExpr` has no `DecidableEq`, so
the folding tests constants through Boolean recognizers. -/
def isZeroC : ExactExpr → Bool
  | .const q => q == 0
  | _ => false

/-- Recognizer for the unit constant. -/
def isOneC : ExactExpr → Bool
  | .const q => q == 1
  | _ => false

theorem eval_of_isZeroC {e : ExactExpr} (h : isZeroC e = true) (n x : ℝ) :
    e.eval n x = 0 := by
  cases e <;> simp [isZeroC] at h
  rename_i q
  simp [eval, show q = 0 from h]

theorem eval_of_isOneC {e : ExactExpr} (h : isOneC e = true) (n x : ℝ) :
    e.eval n x = 1 := by
  cases e <;> simp [isOneC] at h
  rename_i q
  simp [eval, show q = 1 from h]

/-- Bottom-up folding of zero and one constants. -/
def simpZero : ExactExpr → ExactExpr
  | .const q => .const q
  | .n => .n
  | .coordinate => .coordinate
  | .add left right =>
      let left' := simpZero left
      let right' := simpZero right
      if isZeroC left' then right'
      else if isZeroC right' then left'
      else .add left' right'
  | .neg term =>
      let term' := simpZero term
      if isZeroC term' then .const 0 else .neg term'
  | .mul left right =>
      let left' := simpZero left
      let right' := simpZero right
      if isZeroC left' then .const 0
      else if isZeroC right' then .const 0
      else if isOneC left' then right'
      else if isOneC right' then left'
      else .mul left' right'
  | .inv term => .inv (simpZero term)

/-- Folding is evaluation-exact. -/
theorem simpZero_eval (n x : ℝ) :
    ∀ e : ExactExpr, (simpZero e).eval n x = e.eval n x := by
  intro e
  induction e with
  | const q => rfl
  | n => rfl
  | coordinate => rfl
  | add left right ihLeft ihRight =>
      simp only [simpZero]
      split
      · rename_i hzero
        have hl : left.eval n x = 0 := by
          rw [← ihLeft]; exact eval_of_isZeroC hzero n x
        simp [eval, ihRight, hl]
      · split
        · rename_i hzero
          have hr : right.eval n x = 0 := by
            rw [← ihRight]; exact eval_of_isZeroC hzero n x
          simp [eval, ihLeft, hr]
        · simp [eval, ihLeft, ihRight]
  | neg term ih =>
      simp only [simpZero]
      split
      · rename_i hzero
        have ht : term.eval n x = 0 := by
          rw [← ih]; exact eval_of_isZeroC hzero n x
        simp [eval, ht]
      · simp [eval, ih]
  | mul left right ihLeft ihRight =>
      simp only [simpZero]
      split
      · rename_i hzero
        have hl : left.eval n x = 0 := by
          rw [← ihLeft]; exact eval_of_isZeroC hzero n x
        simp [eval, hl]
      · split
        · rename_i hzero
          have hr : right.eval n x = 0 := by
            rw [← ihRight]; exact eval_of_isZeroC hzero n x
          simp [eval, hr]
        · split
          · rename_i hone
            have hl : left.eval n x = 1 := by
              rw [← ihLeft]; exact eval_of_isOneC hone n x
            simp [eval, ihRight, hl]
          · split
            · rename_i hone
              have hr : right.eval n x = 1 := by
                rw [← ihRight]; exact eval_of_isOneC hone n x
              simp [eval, ihLeft, hr]
            · simp [eval, ihLeft, ihRight]
  | inv term ih =>
      simp [simpZero, eval, ih]

/-- Variant of the certificate workhorse whose derivative trees are folded.
The folded evaluations are what a generated certificate actually reduces. -/
theorem scalar_centered_enclosure_of_intervalEval_simpZero
    (e : ExactExpr) {n : ℝ} {nRange : RatInterval} (hn : nRange.Contains n)
    {a b c : ℚ} (hac : a ≤ c) (hcb : c ≤ b)
    {value first second : RatInterval}
    (hvalue : intervalEval nRange ⟨c, c⟩ e = some value)
    (hfirst : intervalEval nRange ⟨c, c⟩ e.dCoord.simpZero = some first)
    (hbox : (intervalEval nRange ⟨a, b⟩ e).isSome = true)
    (hboxFirst :
      (intervalEval nRange ⟨a, b⟩ e.dCoord.simpZero).isSome = true)
    (hsecond : intervalEval nRange ⟨a, b⟩
      e.dCoord.simpZero.dCoord.simpZero = some second) :
    ∀ t ∈ Set.Icc (a : ℝ) (b : ℝ),
      (scalarCenteredRange value first second
        (cellDelta a b c) (cellDeltaSq a b c)).Contains (e.eval n t) := by
  have hacR : (a : ℝ) ≤ (c : ℝ) := by exact_mod_cast hac
  have hcbR : (c : ℝ) ≤ (b : ℝ) := by exact_mod_cast hcb
  exact scalar_centered_enclosure (f := fun y => e.eval n y)
    (f' := fun t => e.dCoord.simpZero.eval n t)
    (f'' := fun t => e.dCoord.simpZero.dCoord.simpZero.eval n t)
    hacR hcbR
    (fun t ht => by
      have hderiv := hasDerivAt_eval_dCoord e
        (invSafe_of_intervalEval_isSome hn (cell_contains ht) e hbox)
      exact hderiv.congr_deriv (simpZero_eval n t e.dCoord).symm)
    (fun t ht => by
      have hderiv := hasDerivAt_eval_dCoord e.dCoord.simpZero
        (invSafe_of_intervalEval_isSome hn (cell_contains ht)
          e.dCoord.simpZero hboxFirst)
      exact hderiv.congr_deriv
        (simpZero_eval n t e.dCoord.simpZero.dCoord).symm)
    (intervalEval_sound e nRange ⟨c, c⟩ value n c hvalue hn
      (point_contains c))
    (intervalEval_sound e.dCoord.simpZero nRange ⟨c, c⟩ first n c hfirst hn
      (point_contains c))
    (fun t ht => intervalEval_sound e.dCoord.simpZero.dCoord.simpZero
      nRange ⟨a, b⟩ second n t hsecond hn (cell_contains ht))
    (fun t ht => cellDelta_contains ht)
    (fun t ht => cellDeltaSq_contains ht)

/-! ## A one-reduction Boolean certificate per observable -/

/-- Executable certificate for one observable on one cell: the five interval
evaluations plus the final budget comparison, as a single Boolean the kernel
evaluates by reduction.  A generated cell certificate is one `rfl` per
observable; every number inside is recomputed by the kernel. -/
def centeredFitsB (nRange : RatInterval) (a b c : ℚ) (e : ExactExpr)
    (target : RatInterval) : Bool :=
  match intervalEval nRange ⟨c, c⟩ e,
      intervalEval nRange ⟨c, c⟩ e.dCoord.simpZero,
      intervalEval nRange ⟨a, b⟩ e,
      intervalEval nRange ⟨a, b⟩ e.dCoord.simpZero,
      intervalEval nRange ⟨a, b⟩ e.dCoord.simpZero.dCoord.simpZero with
  | some value, some first, some _, some _, some second =>
      let range := scalarCenteredRange value first second
        (cellDelta a b c) (cellDeltaSq a b c)
      decide (a ≤ c ∧ c ≤ b ∧
        target.lower ≤ range.lower ∧ range.upper ≤ target.upper)
  | _, _, _, _, _ => false

/-- Soundness of the Boolean certificate: the observable is enclosed by the
target budget at every real point of the cell. -/
theorem contains_of_centeredFitsB
    {nRange : RatInterval} {a b c : ℚ} {e : ExactExpr}
    {target : RatInterval}
    (hfits : centeredFitsB nRange a b c e target = true)
    {n : ℝ} (hn : nRange.Contains n) :
    ∀ t ∈ Set.Icc (a : ℝ) (b : ℝ), target.Contains (e.eval n t) := by
  unfold centeredFitsB at hfits
  cases hvalue : intervalEval nRange ⟨c, c⟩ e with
  | none => rw [hvalue] at hfits; simp at hfits
  | some value =>
  cases hfirst : intervalEval nRange ⟨c, c⟩ e.dCoord.simpZero with
  | none => rw [hvalue, hfirst] at hfits; simp at hfits
  | some first =>
  cases hbox : intervalEval nRange ⟨a, b⟩ e with
  | none => rw [hvalue, hfirst, hbox] at hfits; simp at hfits
  | some box =>
  cases hboxFirst : intervalEval nRange ⟨a, b⟩ e.dCoord.simpZero with
  | none => rw [hvalue, hfirst, hbox, hboxFirst] at hfits; simp at hfits
  | some boxFirst =>
  cases hsecond : intervalEval nRange ⟨a, b⟩
      e.dCoord.simpZero.dCoord.simpZero with
  | none =>
      rw [hvalue, hfirst, hbox, hboxFirst, hsecond] at hfits
      simp at hfits
  | some second =>
  rw [hvalue, hfirst, hbox, hboxFirst, hsecond] at hfits
  simp only [decide_eq_true_eq] at hfits
  obtain ⟨hac, hcb, hlower, hupper⟩ := hfits
  intro t ht
  have hrange := scalar_centered_enclosure_of_intervalEval_simpZero e hn
    hac hcb hvalue hfirst (by rw [hbox]; rfl) (by rw [hboxFirst]; rfl)
    hsecond t ht
  exact ⟨le_trans (by exact_mod_cast hlower) hrange.1,
    le_trans hrange.2 (by exact_mod_cast hupper)⟩

end ExactExpr

end BryantVerification.MPFIKernel.MPFIEvaluator
