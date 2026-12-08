import BryantVerification.MPFIEvaluatorSemantics
import BryantVerification.BryantFirstIntegral
import BryantVerification.ExactExprDeriv

/-!
# The atlas `invariantError` observable is exactly `I - 1`

`ScalarAtlasCellData.ofPointwiseBounds` consumes a pointwise bound on
`bryantFirstIntegral - 1` along the atlas, while a generated cell certificate
encloses the `invariantError` observable of the exact spline program.  This
module closes that gap for the tip and tail charts: away from the singular
hypersurfaces, the program's `invariantError` expression evaluates to exactly
`bryantFirstIntegral n ξ h hξ - 1` at the program's own `h` and `hXi` values.

The proofs never unfold the spline jet: the identity is algebraic in the
opaque jet values, so it applies to every payload and every cell.  For the
tail chart the program coordinate is `z = 1/ξ`, and the statement records the
physical evaluation point `ξ = z⁻¹` explicitly.  The blend chart mixes both
parametrizations and is left to a separate module.
-/

namespace BryantVerification.MPFIKernel.MPFIEvaluator

open ExactSplineProgram

@[simp] private theorem exactExprEval_sub
    (left right : ExactExpr) (n coordinate : ℝ) :
    (left - right).eval n coordinate =
      left.eval n coordinate - right.eval n coordinate := by
  show left.eval n coordinate + -right.eval n coordinate = _
  ring

@[simp] private theorem exactExprEval_div
    (left right : ExactExpr) (n coordinate : ℝ) :
    (left / right).eval n coordinate =
      left.eval n coordinate / right.eval n coordinate := by
  rfl

/-- **Tip chart.**  The `invariantError` output of the tip program is the
first integral minus one, evaluated at the program's own height and slope.
Only the tip ansatz `h = 1 + σξ + ξ²g`, `u = -σ - ξg` matters; the spline
jet and the slope expression stay opaque, so this holds for every payload,
cell, and dimension with `n ≠ 2`.  The height inverses on the two sides are
the same formal atom, so no nonvanishing hypothesis on `h` is needed. -/
theorem tipOutputs_invariantError_eval
    (payload : ExactSplinePayload) (nCell xCell : Nat) {n x : ℝ}
    (hn2 : n ≠ 2) (hx : x ≠ 0) :
    (tipOutputs payload nCell xCell).invariantError.eval n x =
      bryantFirstIntegral n x
        ((tipState payload nCell xCell).h.eval n x)
        ((tipState payload nCell xCell).hXi.eval n x) - 1 := by
  have hm : n - 2 ≠ 0 := sub_ne_zero.mpr hn2
  simp only [tipOutputs, tipState, scale, sqr, C, N, X, ExactExpr.eval,
    exactExprEval_sub, exactExprEval_div]
  push_cast
  unfold bryantFirstIntegral
  field_simp [hx, hm, mul_ne_zero hm hm]
  ring

/-- **Tail chart.**  In the reciprocal coordinate `z = 1/ξ` the tail program
evaluates its `invariantError` to the first integral minus one at the
physical point `ξ = z⁻¹`, with the program's own `h = zH` and
`hXi = -z²(H + zH_z)`.  The auxiliary `H` and its derivatives stay opaque,
and as in the tip chart no nonvanishing hypothesis on `H` is needed. -/
theorem tailOutputs_invariantError_eval
    (payload : ExactSplinePayload) (nCell zCell : Nat) {n z : ℝ}
    (hn2 : n ≠ 2) (hz : z ≠ 0) :
    (tailOutputs payload nCell zCell).invariantError.eval n z =
      bryantFirstIntegral n z⁻¹
        ((tailState payload nCell zCell).h.eval n z)
        ((tailState payload nCell zCell).hXi.eval n z) - 1 := by
  have hm : n - 2 ≠ 0 := sub_ne_zero.mpr hn2
  have hzinv : z⁻¹ ≠ 0 := inv_ne_zero hz
  simp only [tailOutputs, tailState, scale, sqr, C, N, X, ExactExpr.eval,
    exactExprEval_sub, exactExprEval_div]
  push_cast
  unfold bryantFirstIntegral
  field_simp [hz, hzinv, hm, mul_ne_zero hm hm]
  ring

/-! Constructor forms of the arithmetic instances, so that `dCoord` and
`eval` equations fire through the `-`/`/` notation of the programs. -/

private theorem expr_add_def (l r : ExactExpr) : l + r = .add l r := rfl
private theorem expr_mul_def (l r : ExactExpr) : l * r = .mul l r := rfl
private theorem expr_neg_def (t : ExactExpr) : -t = .neg t := rfl
private theorem expr_sub_def (l r : ExactExpr) : l - r = .add l (.neg r) := rfl
private theorem expr_div_def (l r : ExactExpr) : l / r = .mul l (.inv r) := rfl

/-! ## The slope observable is the formal derivative of the height

With `ExactExpr.dCoord` proven to be the analytic derivative, the remaining
per-chart fact is purely algebraic: each program's `hXi` expression evaluates
to the formal derivative of its `h` expression (with the reciprocal-chart
factor `-z²` for tail).  The proofs unfold the spline jets down to their
opaque payload coefficients and close by `ring`; no analysis is involved. -/

set_option maxRecDepth 100000 in
set_option maxHeartbeats 2000000 in
theorem tipOutputs_dCoord_h_eval
    (payload : ExactSplinePayload) (nCell xCell : Nat) (n x : ℝ) :
    ((tipOutputs payload nCell xCell).h.dCoord).eval n x =
      (tipOutputs payload nCell xCell).hXi.eval n x := by
  simp only [tipOutputs, tipState, splineJet, quinticJet, cubicCoefficient,
    sigma, scale, sqr, C, N, X, expr_add_def, expr_mul_def, expr_neg_def,
    expr_sub_def, expr_div_def, ExactExpr.dCoord,
    ExactExpr.eval]
  push_cast
  ring

set_option maxRecDepth 100000 in
set_option maxHeartbeats 2000000 in
theorem tailOutputs_dCoord_h_eval
    (payload : ExactSplinePayload) (nCell zCell : Nat) (n z : ℝ) :
    (tailOutputs payload nCell zCell).hXi.eval n z =
      -(z * z) * ((tailOutputs payload nCell zCell).h.dCoord).eval n z := by
  simp only [tailOutputs, tailState, splineJet, quinticJet, cubicCoefficient,
    b1, scale, sqr, C, N, X, expr_add_def, expr_mul_def, expr_neg_def,
    expr_sub_def, expr_div_def, ExactExpr.dCoord,
    ExactExpr.eval]
  push_cast
  ring

set_option maxRecDepth 100000 in
set_option maxHeartbeats 2000000 in
theorem blendOutputs_dCoord_h_eval
    (payload : ExactSplinePayload) (nCell xCell zCell : Nat) (n x : ℝ) :
    ((blendOutputs payload nCell xCell zCell).h.dCoord).eval n x =
      (blendOutputs payload nCell xCell zCell).hXi.eval n x := by
  simp only [blendOutputs, tipState, tailState, splineJet, quinticJet,
    cubicCoefficient, sigma, b1, scale, sqr, C, N, X, expr_add_def,
    expr_mul_def, expr_neg_def, expr_sub_def, expr_div_def,
    ExactExpr.dCoord, ExactExpr.eval]
  push_cast
  ring

set_option maxRecDepth 100000 in
set_option maxHeartbeats 2000000 in
/-- **Blend chart.**  The blend program defines its orbital term through
`u = (1 - h)/x` directly, so its `invariantError` is the first integral
minus one at the blended height and slope.  The two spline jets stay
opaque. -/
theorem blendOutputs_invariantError_eval
    (payload : ExactSplinePayload) (nCell xCell zCell : Nat) {n x : ℝ}
    (hn2 : n ≠ 2) (hx : x ≠ 0) :
    (blendOutputs payload nCell xCell zCell).invariantError.eval n x =
      bryantFirstIntegral n x
        ((blendOutputs payload nCell xCell zCell).h.eval n x)
        ((blendOutputs payload nCell xCell zCell).hXi.eval n x) - 1 := by
  have hm : n - 2 ≠ 0 := sub_ne_zero.mpr hn2
  simp only [blendOutputs, scale, sqr, C, N, X, ExactExpr.eval,
    exactExprEval_sub, exactExprEval_div]
  push_cast
  unfold bryantFirstIntegral
  field_simp [hx, hm, mul_ne_zero hm hm]

end BryantVerification.MPFIKernel.MPFIEvaluator
