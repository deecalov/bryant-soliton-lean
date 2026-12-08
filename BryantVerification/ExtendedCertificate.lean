import Mathlib

/-!
# Exact checks of the continuous-atlas and ball-POU summaries

All decimal fields below are interpreted as exact rational numbers.  Their
origin (Chebyshev/Taylor-ball evaluation and CSV aggregation) remains external;
Lean checks the claimed counts, signs, and publication margins exactly.
-/

namespace BryantVerification

structure ContinuousAtlasSummary where
  boxes : Nat
  failedBoxes : Nat
  newtonBoxes : Nat
  failedNewtonBoxes : Nat
  supAbsResidual : ℚ
  supAbsInvariant : ℚ
  infH : ℚ
  supHXi : ℚ
  infKRad : ℚ
  infKOrb : ℚ
  supNewtonDefect : ℚ

/-- Exact decimals from `CERTIFICATE_SUMMARY.json`. -/
def continuousAtlasSummary : ContinuousAtlasSummary where
  boxes := 242
  failedBoxes := 0
  newtonBoxes := 11
  failedNewtonBoxes := 0
  supAbsResidual := 4912793934950037 / 100000000000000000
  supAbsInvariant := 6434631793081154 / 10000000000000000000
  infH := 2498435541838053 / 1000000000000000000
  supHXi := -6242172751426388 / 1000000000000000000000
  infKRad := 3901357400717293 / 10000000000000000000000
  infKOrb := 15585961074965056 / 100000000000000000000
  supNewtonDefect := 3699882338238667 / 100000000000000000000

def ContinuousAtlasSummary.MeetsThresholds (s : ContinuousAtlasSummary) : Prop :=
  s.boxes = 242 ∧ s.failedBoxes = 0 ∧
  s.newtonBoxes = 11 ∧ s.failedNewtonBoxes = 0 ∧
  s.supAbsResidual < 1 / 20 ∧
  s.supAbsInvariant < 1 / 100 ∧
  0 < s.infH ∧ s.supHXi < 0 ∧
  0 < s.infKRad ∧ 0 < s.infKOrb ∧
  s.supNewtonDefect < 1 / 10000

theorem continuousAtlasSummary_meetsThresholds :
    continuousAtlasSummary.MeetsThresholds := by
  norm_num [ContinuousAtlasSummary.MeetsThresholds, continuousAtlasSummary]

structure BallPOUSummary where
  knotsN : Nat
  tipKnots : Nat
  tailKnots : Nat
  splineDegree : Nat
  chartDegree : Nat
  boxes : Nat
  evaluations : Nat
  randomAuditViolations : Nat
  basisMin : ℚ
  partitionSumError : ℚ
  ppolyEquivalenceError : ℚ
  branchMismatch : ℚ
  supAbsResidual : ℚ
  supAbsInvariant : ℚ
  infH : ℚ
  supHXi : ℚ
  infKRad : ℚ
  infKOrb : ℚ

/-- Exact decimals from `BALL_POU_CERTIFICATE_SUMMARY.json`. -/
def ballPOUSummary : BallPOUSummary where
  knotsN := 409
  tipKnots := 35
  tailKnots := 51
  splineDegree := 3
  chartDegree := 5
  boxes := 33963
  evaluations := 33996
  randomAuditViolations := 0
  basisMin := 0
  partitionSumError := 2220446049250313 / 10000000000000000000000000000000
  ppolyEquivalenceError := 10391495345560785 / 100000000000000000000000000000
  branchMismatch := 4185795452820312 / 10000000000000000000000000
  supAbsResidual := 4950967318785277 / 100000000000000000
  supAbsInvariant := 7363314172826837 / 10000000000000000000
  infH := 24984212635971127 / 10000000000000000000
  supHXi := -3036855475232077 / 1000000000000000000000
  infKRad := 19311705449680974 / 100000000000000000000000
  infKOrb := 1555541198097045 / 10000000000000000000

def BallPOUSummary.MeetsThresholds (s : BallPOUSummary) : Prop :=
  s.knotsN = 409 ∧ s.tipKnots = 35 ∧ s.tailKnots = 51 ∧
  s.splineDegree = 3 ∧ s.chartDegree = 5 ∧
  s.boxes = 33963 ∧ s.evaluations = 33996 ∧
  s.randomAuditViolations = 0 ∧ s.basisMin = 0 ∧
  s.partitionSumError < 1 / 10 ^ 15 ∧
  s.ppolyEquivalenceError < 1 / 10 ^ 12 ∧
  s.branchMismatch < 1 / 10 ^ 9 ∧
  s.supAbsResidual < 1 / 20 ∧
  s.supAbsInvariant < 1 / 100 ∧
  0 < s.infH ∧ s.supHXi < 0 ∧
  0 < s.infKRad ∧ 0 < s.infKOrb

theorem ballPOUSummary_meetsThresholds : ballPOUSummary.MeetsThresholds := by
  norm_num [BallPOUSummary.MeetsThresholds, ballPOUSummary]

end BryantVerification
