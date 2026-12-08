import BryantVerification.InvariantShadowingConcrete

/-!
# Exact-rational invariant-tube recurrence certificates

This module is deliberately independent of file provenance.  It specifies
the rational arithmetic which turns one already audited atlas cell into the
next scalar shadowing radius, together with the positive `h` and negative
`p` margins.  Generated modules may instantiate this schema, but a literal
digest stored next to generated data is not a proof that a JSON, CSV, or NPZ
file was read correctly.
-/

namespace BryantVerification

open scoped BigOperators

/-- One exact-rational step of the scalar invariant shadowing tube. -/
structure InvariantTubeRecurrenceCellQ where
  index : ℕ
  rootId : ℕ
  piece : ℤ × ℤ × ℤ × ℤ
  xiLower : ℚ
  xiUpper : ℚ
  enteringJump : ℚ
  invariantRadius : ℚ
  atlasHLower : ℚ
  atlasHUpper : ℚ
  atlasPUpper : ℚ
  branchLower : ℚ
  defect : ℚ
  radiusBeforeJump : ℚ
  radiusAtEntry : ℚ
  bootstrapRadius : ℚ
  expandedHLower : ℚ
  expandedHUpper : ℚ
  contraction : ℚ
  initialEnergy : ℚ
  forcingEnergy : ℚ
  equilibriumEnergy : ℚ
  belowEquilibrium : Bool
  energyAfterRaw : ℚ
  radiusAfter : ℚ
  cellRadius : ℚ
  hMargin : ℚ
  rLower : ℚ
  sqrtRLower : ℚ
  aUpper : ℚ
  slopeLipschitz : ℚ
  pError : ℚ
  pMargin : ℚ
  deriving DecidableEq, Repr

namespace InvariantTubeRecurrenceCellQ

def dt (c : InvariantTubeRecurrenceCellQ) : ℚ :=
  c.xiUpper - c.xiLower

def energyRecurrence (c : InvariantTubeRecurrenceCellQ) : ℚ :=
  if c.belowEquilibrium then
    min (c.initialEnergy + c.forcingEnergy * c.dt) c.equilibriumEnergy
  else
    c.equilibriumEnergy +
      (c.initialEnergy - c.equilibriumEnergy) /
        (1 + c.contraction * c.dt)

def lowerRadicand (n : ℚ) (c : InvariantTubeRecurrenceCellQ) : ℚ :=
  (n - 2) ^ 2 * c.xiLower * c.expandedHLower +
    (n - 1) * c.expandedHLower * (c.expandedHLower + (n - 2))

/-- Exact arithmetic obligations for one recurrence cell.

The first disjunct in the final field is the singular tip cell.  Its
`p`-certificate payload is canonically zero; all positive-coordinate cells
carry the lower-square-root and slope-Lipschitz certificate used to prove a
strict negative-`p` margin. -/
def Valid (n : ℚ) (c : InvariantTubeRecurrenceCellQ) : Prop :=
  3 ≤ n ∧
  0 ≤ c.xiLower ∧ c.xiLower < c.xiUpper ∧
  0 ≤ c.enteringJump ∧ 0 ≤ c.invariantRadius ∧
  0 < c.atlasHLower ∧ c.atlasHLower ≤ c.atlasHUpper ∧
  c.atlasPUpper < 0 ∧ 0 < c.branchLower ∧ 0 ≤ c.defect ∧
  c.defect * c.branchLower =
    c.atlasHUpper * (n - 2) ^ 2 * c.invariantRadius ∧
  0 ≤ c.radiusBeforeJump ∧ 0 ≤ c.radiusAtEntry ∧
  c.radiusBeforeJump + c.enteringJump ≤ c.radiusAtEntry ∧
  c.radiusAtEntry ≤ c.radiusBeforeJump + c.enteringJump +
    (1 : ℚ) / 2 ^ 120 ∧
  0 ≤ c.bootstrapRadius ∧
  c.expandedHLower = c.atlasHLower - c.bootstrapRadius ∧
  c.expandedHUpper = c.atlasHUpper + c.bootstrapRadius ∧
  0 < c.expandedHLower ∧
  0 < c.contraction ∧
  c.initialEnergy = c.radiusAtEntry ^ 2 ∧
  c.contraction * c.forcingEnergy = c.defect ^ 2 ∧
  c.contraction ^ 2 * c.equilibriumEnergy = c.defect ^ 2 ∧
  c.belowEquilibrium = decide (c.initialEnergy ≤ c.equilibriumEnergy) ∧
  c.energyAfterRaw = c.energyRecurrence ∧
  0 ≤ c.energyAfterRaw ∧ 0 ≤ c.radiusAfter ∧
  c.energyAfterRaw ≤ c.radiusAfter ^ 2 ∧
  c.cellRadius = max c.radiusAtEntry c.radiusAfter ∧
  c.cellRadius ≤ c.bootstrapRadius ∧
  c.hMargin = c.atlasHLower - c.cellRadius ∧ 0 < c.hMargin ∧
  ((c.xiLower = 0 ∧ c.rLower = 0 ∧ c.sqrtRLower = 0 ∧
      c.slopeLipschitz = 0 ∧ c.pError = 0 ∧ c.pMargin = 0) ∨
    (0 < c.xiLower ∧
      c.rLower = lowerRadicand n c ∧
      0 < c.sqrtRLower ∧ c.sqrtRLower ^ 2 ≤ c.rLower ∧
      c.slopeLipschitz *
          (2 * c.sqrtRLower * c.xiLower) = c.aUpper ∧
      c.pError = c.defect + c.slopeLipschitz * c.cellRadius ∧
      c.pMargin = -c.atlasPUpper - c.pError ∧ 0 < c.pMargin))

set_option maxRecDepth 100000 in
def validB (n : ℚ) (c : InvariantTubeRecurrenceCellQ) : Bool :=
  @decide (c.Valid n) (by unfold Valid; infer_instance)

theorem validB_eq_true_iff {n : ℚ} {c : InvariantTubeRecurrenceCellQ} :
    c.validB n = true ↔ c.Valid n := by
  simp [validB]

/-- Consecutive records form one ordered radius chain. -/
def Adjacent (a b : InvariantTubeRecurrenceCellQ) : Prop :=
  b.index = a.index + 1 ∧
  b.xiLower = a.xiUpper ∧
  b.radiusBeforeJump = a.radiusAfter ∧
  (a.piece = b.piece → b.enteringJump = 0)

set_option maxRecDepth 100000 in
def adjacentB (a b : InvariantTubeRecurrenceCellQ) : Bool :=
  @decide (Adjacent a b) (by unfold Adjacent; infer_instance)

theorem adjacentB_eq_true_iff {a b : InvariantTubeRecurrenceCellQ} :
    adjacentB a b = true ↔ Adjacent a b := by
  simp [adjacentB]

def chainB : List InvariantTubeRecurrenceCellQ → Bool
  | [] | [_] => true
  | a :: b :: rest => adjacentB a b && chainB (b :: rest)

theorem chainB_eq_true_iff :
    ∀ {cells : List InvariantTubeRecurrenceCellQ},
      chainB cells = true ↔ cells.IsChain Adjacent
  | [] => by simp [chainB]
  | [_] => by simp [chainB]
  | a :: b :: rest => by
      rw [List.isChain_cons_cons]
      simp only [chainB, Bool.and_eq_true, adjacentB_eq_true_iff,
        chainB_eq_true_iff]

theorem valid_of_mem_of_all_validB {n : ℚ}
    {cells : List InvariantTubeRecurrenceCellQ}
    (hall : cells.all (validB n) = true)
    {c : InvariantTubeRecurrenceCellQ} (hc : c ∈ cells) : c.Valid n := by
  exact validB_eq_true_iff.mp ((List.all_eq_true.mp hall) c hc)

theorem chain_of_chainB {cells : List InvariantTubeRecurrenceCellQ}
    (h : chainB cells = true) : cells.IsChain Adjacent :=
  chainB_eq_true_iff.mp h

theorem isChain_append_of_endpoints
    {xs ys : List InvariantTubeRecurrenceCellQ}
    {x y : InvariantTubeRecurrenceCellQ}
    (hxs : xs.IsChain Adjacent) (hys : ys.IsChain Adjacent)
    (hlast : xs.getLast? = some x) (hhead : ys.head? = some y)
    (hxy : Adjacent x y) : (xs ++ ys).IsChain Adjacent := by
  apply hxs.append hys
  intro x' hx' y' hy'
  rw [hlast] at hx'
  rw [hhead] at hy'
  simp only [Option.mem_def, Option.some.injEq] at hx' hy'
  simpa [hx', hy'] using hxy

/-- A per-cell positive `h` margin and, away from the tip, a positive
negative-slope margin follow directly from `Valid`. -/
theorem Valid.margins {n : ℚ} {c : InvariantTubeRecurrenceCellQ}
    (hc : c.Valid n) :
    0 < c.hMargin ∧ (c.xiLower = 0 ∨ 0 < c.pMargin) := by
  unfold Valid at hc
  aesop

/-- A complete finite tube path: every cell passes the rational recurrence,
adjacent cells glue their coordinate/radius endpoints, the chain starts at
the exact tip, and it reaches coordinate `400`. -/
def PathValid (n : ℚ) (cells : List InvariantTubeRecurrenceCellQ) : Prop :=
  (∀ c ∈ cells, c.Valid n) ∧
  cells.IsChain Adjacent ∧
  (∃ first, cells.head? = some first ∧ first.index = 0 ∧
    first.xiLower = 0 ∧ first.radiusBeforeJump = 0 ∧
    first.radiusAtEntry = 0) ∧
  ∃ last, cells.getLast? = some last ∧ last.xiUpper = 400

theorem PathValid.margins {n : ℚ} {cells : List InvariantTubeRecurrenceCellQ}
    (h : PathValid n cells) {c : InvariantTubeRecurrenceCellQ}
    (hc : c ∈ cells) :
    0 < c.hMargin ∧ (c.xiLower = 0 ∨ 0 < c.pMargin) :=
  (h.1 c hc).margins

end InvariantTubeRecurrenceCellQ

end BryantVerification
