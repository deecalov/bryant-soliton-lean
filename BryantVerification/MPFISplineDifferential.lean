import BryantVerification.MPFIEvaluatorSemantics
import Mathlib.Analysis.Calculus.Deriv.Basic

/-!
# Differential semantics of the exact frozen spline cells

The MPFI evaluator stores a quintic value together with two expressions called
`first` and `second`.  This module proves that those expressions really are
the first two coordinate derivatives of the exact rational Horner polynomial.
The result is coefficient-agnostic and therefore applies to every generated
binary64 spline cell; physical file provenance remains a separate layer.
-/

namespace BryantVerification.MPFIKernel.MPFIEvaluator

open ExactSplineProgram

@[simp] private theorem exactExprEval_sub
    (left right : ExactExpr) (n coordinate : ℝ) :
    (left - right).eval n coordinate =
      left.eval n coordinate - right.eval n coordinate := by
  rfl

@[simp] private theorem exactExprEval_div
    (left right : ExactExpr) (n coordinate : ℝ) :
    (left / right).eval n coordinate =
      left.eval n coordinate / right.eval n coordinate := by
  rfl

private def quinticValueReal (a : Fin 6 → ℝ) (x : ℝ) : ℝ :=
  ((((a 0 * x + a 1) * x + a 2) * x + a 3) * x + a 4) * x + a 5

private def quinticFirstReal (a : Fin 6 → ℝ) (x : ℝ) : ℝ :=
  (((5 * a 0 * x + 4 * a 1) * x + 3 * a 2) * x + 2 * a 3) * x + a 4

private def quinticSecondReal (a : Fin 6 → ℝ) (x : ℝ) : ℝ :=
  ((20 * a 0 * x + 12 * a 1) * x + 6 * a 2) * x + 2 * a 3

private theorem quinticValueReal_hasDerivAt (a : Fin 6 → ℝ) (x : ℝ) :
    HasDerivAt (quinticValueReal a) (quinticFirstReal a x) x := by
  unfold quinticValueReal quinticFirstReal
  have hbase :=
    ((((hasDerivAt_pow 5 x).const_mul (a 0)).add
      ((hasDerivAt_pow 4 x).const_mul (a 1))).add
      ((hasDerivAt_pow 3 x).const_mul (a 2))).add
      ((hasDerivAt_pow 2 x).const_mul (a 3)) |>.add
      ((hasDerivAt_id x).const_mul (a 4))
  have h := HasDerivAt.add_const (a 5) hbase
  have hderiv :
      a 0 * (((5 : ℕ) : ℝ) * x ^ (5 - 1)) +
          a 1 * (((4 : ℕ) : ℝ) * x ^ (4 - 1)) +
          a 2 * (((3 : ℕ) : ℝ) * x ^ (3 - 1)) +
          a 3 * (((2 : ℕ) : ℝ) * x ^ (2 - 1)) + a 4 * 1 =
        (((5 * a 0 * x + 4 * a 1) * x + 3 * a 2) * x + 2 * a 3) * x + a 4 := by
    norm_num
    ring
  rw [hderiv] at h
  apply h.congr_of_eventuallyEq
  refine Filter.Eventually.of_forall ?_
  intro y
  change ((((a 0 * y + a 1) * y + a 2) * y + a 3) * y + a 4) * y + a 5 =
    a 0 * y ^ 5 + a 1 * y ^ 4 + a 2 * y ^ 3 + a 3 * y ^ 2 + a 4 * y + a 5
  ring

private theorem quinticFirstReal_hasDerivAt (a : Fin 6 → ℝ) (x : ℝ) :
    HasDerivAt (quinticFirstReal a) (quinticSecondReal a x) x := by
  unfold quinticFirstReal quinticSecondReal
  have hbase :=
    (((hasDerivAt_pow 4 x).const_mul (5 * a 0)).add
      ((hasDerivAt_pow 3 x).const_mul (4 * a 1))).add
      ((hasDerivAt_pow 2 x).const_mul (3 * a 2)) |>.add
      ((hasDerivAt_id x).const_mul (2 * a 3))
  have h := HasDerivAt.add_const (a 4) hbase
  have hderiv :
      5 * a 0 * (((4 : ℕ) : ℝ) * x ^ (4 - 1)) +
          4 * a 1 * (((3 : ℕ) : ℝ) * x ^ (3 - 1)) +
          3 * a 2 * (((2 : ℕ) : ℝ) * x ^ (2 - 1)) + 2 * a 3 * 1 =
        ((20 * a 0 * x + 12 * a 1) * x + 6 * a 2) * x + 2 * a 3 := by
    norm_num
    ring
  rw [hderiv] at h
  apply h.congr_of_eventuallyEq
  refine Filter.Eventually.of_forall ?_
  intro y
  change (((5 * a 0 * y + 4 * a 1) * y + 3 * a 2) * y + 2 * a 3) * y + a 4 =
    5 * a 0 * y ^ 4 + 4 * a 1 * y ^ 3 + 3 * a 2 * y ^ 2 + 2 * a 3 * y + a 4
  ring

theorem cubicCoefficient_eval_coordinate_irrel
    (payload : ExactSplinePayload) (tail : Bool)
    (nCell polynomialPower coordinateCell : Nat) (n x y : ℝ) :
    (cubicCoefficient payload tail nCell polynomialPower coordinateCell).eval n x =
      (cubicCoefficient payload tail nCell polynomialPower coordinateCell).eval n y := by
  simp [cubicCoefficient, N, C, ExactExpr.eval, exactExprEval_sub]

private noncomputable def splineCoefficientValues
    (payload : ExactSplinePayload) (tail : Bool)
    (nCell coordinateCell : Nat) (n : ℝ) : Fin 6 → ℝ :=
  fun power =>
    (cubicCoefficient payload tail nCell power coordinateCell).eval n 0

private noncomputable def splineKnotValue
    (payload : ExactSplinePayload) (tail : Bool) (coordinateCell : Nat) : ℝ :=
  if tail then payload.tailKnot coordinateCell else payload.tipKnot coordinateCell

theorem splineJet_value_hasDerivAt
    (payload : ExactSplinePayload) (tail : Bool)
    (nCell coordinateCell : Nat) (n x : ℝ) :
    HasDerivAt
      (fun y => (splineJet payload tail nCell coordinateCell X).value.eval n y)
      ((splineJet payload tail nCell coordinateCell X).first.eval n x) x := by
  let a := splineCoefficientValues payload tail nCell coordinateCell n
  let knot := splineKnotValue payload tail coordinateCell
  have hlinear : HasDerivAt (fun y : ℝ => y - knot) 1 x := by
    simpa using (hasDerivAt_id x).sub_const knot
  have h := (quinticValueReal_hasDerivAt a (x - knot)).comp x hlinear
  have hderiv : quinticFirstReal a (x - knot) * 1 =
      (splineJet payload tail nCell coordinateCell X).first.eval n x := by
    cases tail <;>
      simp [quinticFirstReal, a, splineCoefficientValues, knot, splineKnotValue,
        splineJet, quinticJet, scale, N, C, X, ExactExpr.eval,
        exactExprEval_sub, cubicCoefficient]
  rw [hderiv] at h
  apply h.congr_of_eventuallyEq
  refine Filter.Eventually.of_forall ?_
  intro y
  cases tail <;>
    simp [quinticValueReal, a, splineCoefficientValues, knot, splineKnotValue,
      splineJet, quinticJet, scale, N, C, X, ExactExpr.eval,
      exactExprEval_sub, cubicCoefficient]

theorem splineJet_first_hasDerivAt
    (payload : ExactSplinePayload) (tail : Bool)
    (nCell coordinateCell : Nat) (n x : ℝ) :
    HasDerivAt
      (fun y => (splineJet payload tail nCell coordinateCell X).first.eval n y)
      ((splineJet payload tail nCell coordinateCell X).second.eval n x) x := by
  let a := splineCoefficientValues payload tail nCell coordinateCell n
  let knot := splineKnotValue payload tail coordinateCell
  have hlinear : HasDerivAt (fun y : ℝ => y - knot) 1 x := by
    simpa using (hasDerivAt_id x).sub_const knot
  have h := (quinticFirstReal_hasDerivAt a (x - knot)).comp x hlinear
  have hderiv : quinticSecondReal a (x - knot) * 1 =
      (splineJet payload tail nCell coordinateCell X).second.eval n x := by
    cases tail <;>
      simp [quinticSecondReal, a, splineCoefficientValues, knot, splineKnotValue,
        splineJet, quinticJet, scale, N, C, X, ExactExpr.eval,
        exactExprEval_sub, cubicCoefficient]
  rw [hderiv] at h
  apply h.congr_of_eventuallyEq
  refine Filter.Eventually.of_forall ?_
  intro y
  cases tail <;>
    simp [quinticFirstReal, a, splineCoefficientValues, knot, splineKnotValue,
      splineJet, quinticJet, scale, N, C, X, ExactExpr.eval,
      exactExprEval_sub, cubicCoefficient]

/-- The direct-tip program's stored `hXi` is the physical-coordinate
derivative of its stored `h`.  This theorem combines the coefficient-agnostic
spline result with the exact regularized tip ansatz
`h = 1 + sigma*x + x^2*v`. -/
theorem tipState_h_hasDerivAt
    (payload : ExactSplinePayload) (nCell xCell : Nat) (n x : ℝ) :
    HasDerivAt
      (fun y => (tipState payload nCell xCell X).h.eval n y)
      ((tipState payload nCell xCell X).hXi.eval n x) x := by
  let jet := splineJet payload false nCell xCell X
  let s : ℝ := sigma.eval n x
  have hv : HasDerivAt (fun y => jet.value.eval n y)
      (jet.first.eval n x) x := by
    exact splineJet_value_hasDerivAt payload false nCell xCell n x
  have hid : HasDerivAt (fun y : ℝ => y) 1 x := hasDerivAt_id x
  have hs : HasDerivAt (fun _ : ℝ => s) 0 x := hasDerivAt_const x s
  have hone : HasDerivAt (fun _ : ℝ => (1 : ℝ)) 0 x :=
    hasDerivAt_const x 1
  have hcalc := (hone.add (hs.mul hid)).add ((hid.mul hid).mul hv)
  simp only [Pi.mul_apply] at hcalc
  have hderiv :
      (0 + (0 * x + s * 1) +
        ((1 * x + x * 1) * jet.value.eval n x +
          (x * x) * jet.first.eval n x)) =
        (tipState payload nCell xCell X).hXi.eval n x := by
    simp [s, jet, tipState, sigma, sqr, scale, N, C, X,
      ExactExpr.eval, exactExprEval_sub, exactExprEval_div]
    ring
  rw [hderiv] at hcalc
  apply hcalc.congr_of_eventuallyEq
  refine Filter.Eventually.of_forall ?_
  intro y
  simp [s, jet, tipState, sigma, sqr, scale, N, C, X,
    ExactExpr.eval, exactExprEval_sub, exactExprEval_div]

/-- The direct-tip program's stored `hXiXi` is the derivative of its stored
`hXi`; together with `tipState_h_hasDerivAt` this validates the complete
second-order physical jet used by the tip evaluator. -/
theorem tipState_hXi_hasDerivAt
    (payload : ExactSplinePayload) (nCell xCell : Nat) (n x : ℝ) :
    HasDerivAt
      (fun y => (tipState payload nCell xCell X).hXi.eval n y)
      ((tipState payload nCell xCell X).hXiXi.eval n x) x := by
  let jet := splineJet payload false nCell xCell X
  let s : ℝ := sigma.eval n x
  have hv : HasDerivAt (fun y => jet.value.eval n y)
      (jet.first.eval n x) x := by
    exact splineJet_value_hasDerivAt payload false nCell xCell n x
  have hvFirst : HasDerivAt (fun y => jet.first.eval n y)
      (jet.second.eval n x) x := by
    exact splineJet_first_hasDerivAt payload false nCell xCell n x
  have hid : HasDerivAt (fun y : ℝ => y) 1 x := hasDerivAt_id x
  have hs : HasDerivAt (fun _ : ℝ => s) 0 x := hasDerivAt_const x s
  have htwo : HasDerivAt (fun _ : ℝ => (2 : ℝ)) 0 x :=
    hasDerivAt_const x 2
  have hcalc :=
    (hs.add (htwo.mul (hid.mul hv))).add ((hid.mul hid).mul hvFirst)
  simp only [Pi.mul_apply] at hcalc
  have hderiv :
      (0 + (0 * (x * jet.value.eval n x) +
          2 * (1 * jet.value.eval n x + x * jet.first.eval n x)) +
        ((1 * x + x * 1) * jet.first.eval n x +
          (x * x) * jet.second.eval n x)) =
        (tipState payload nCell xCell X).hXiXi.eval n x := by
    simp [jet, tipState, sqr, scale, C, X, ExactExpr.eval]
    ring
  rw [hderiv] at hcalc
  apply hcalc.congr_of_eventuallyEq
  refine Filter.Eventually.of_forall ?_
  intro y
  simp [s, jet, tipState, sigma, sqr, scale, N, C, X,
    ExactExpr.eval, exactExprEval_sub, exactExprEval_div]

/-- In the reciprocal tail coordinate, `auxiliaryFirst` is exactly the
derivative of `auxiliary = H`. -/
theorem tailState_auxiliary_hasDerivAt
    (payload : ExactSplinePayload) (nCell zCell : Nat) (n z : ℝ) :
    HasDerivAt
      (fun y => (tailState payload nCell zCell X).auxiliary.eval n y)
      ((tailState payload nCell zCell X).auxiliaryFirst.eval n z) z := by
  let jet := splineJet payload true nCell zCell X
  let slope : ℝ := b1.eval n z
  have hv : HasDerivAt (fun y => jet.value.eval n y)
      (jet.first.eval n z) z := by
    exact splineJet_value_hasDerivAt payload true nCell zCell n z
  have hid : HasDerivAt (fun y : ℝ => y) 1 z := hasDerivAt_id z
  have hslope : HasDerivAt (fun _ : ℝ => slope) 0 z :=
    hasDerivAt_const z slope
  have hone : HasDerivAt (fun _ : ℝ => (1 : ℝ)) 0 z :=
    hasDerivAt_const z 1
  have hcalc := (hone.add (hslope.mul hid)).add ((hid.mul hid).mul hv)
  simp only [Pi.mul_apply] at hcalc
  have hderiv :
      (0 + (0 * z + slope * 1) +
        ((1 * z + z * 1) * jet.value.eval n z +
          (z * z) * jet.first.eval n z)) =
        (tailState payload nCell zCell X).auxiliaryFirst.eval n z := by
    simp [slope, jet, tailState, b1, sqr, scale, N, C, X,
      ExactExpr.eval, exactExprEval_sub, exactExprEval_div]
    ring
  rw [hderiv] at hcalc
  apply hcalc.congr_of_eventuallyEq
  refine Filter.Eventually.of_forall ?_
  intro y
  simp [slope, jet, tailState, b1, sqr, scale, N, C, X,
    ExactExpr.eval, exactExprEval_sub, exactExprEval_div]

/-- In the reciprocal tail coordinate, `auxiliarySecond` is exactly the
derivative of `auxiliaryFirst`. -/
theorem tailState_auxiliaryFirst_hasDerivAt
    (payload : ExactSplinePayload) (nCell zCell : Nat) (n z : ℝ) :
    HasDerivAt
      (fun y => (tailState payload nCell zCell X).auxiliaryFirst.eval n y)
      ((tailState payload nCell zCell X).auxiliarySecond.eval n z) z := by
  let jet := splineJet payload true nCell zCell X
  let slope : ℝ := b1.eval n z
  have hv : HasDerivAt (fun y => jet.value.eval n y)
      (jet.first.eval n z) z := by
    exact splineJet_value_hasDerivAt payload true nCell zCell n z
  have hvFirst : HasDerivAt (fun y => jet.first.eval n y)
      (jet.second.eval n z) z := by
    exact splineJet_first_hasDerivAt payload true nCell zCell n z
  have hid : HasDerivAt (fun y : ℝ => y) 1 z := hasDerivAt_id z
  have hslope : HasDerivAt (fun _ : ℝ => slope) 0 z :=
    hasDerivAt_const z slope
  have htwo : HasDerivAt (fun _ : ℝ => (2 : ℝ)) 0 z :=
    hasDerivAt_const z 2
  have hcalc :=
    (hslope.add (htwo.mul (hid.mul hv))).add ((hid.mul hid).mul hvFirst)
  simp only [Pi.mul_apply] at hcalc
  have hderiv :
      (0 + (0 * (z * jet.value.eval n z) +
          2 * (1 * jet.value.eval n z + z * jet.first.eval n z)) +
        ((1 * z + z * 1) * jet.first.eval n z +
          (z * z) * jet.second.eval n z)) =
        (tailState payload nCell zCell X).auxiliarySecond.eval n z := by
    simp [jet, tailState, sqr, scale, C, X, ExactExpr.eval]
    ring
  rw [hderiv] at hcalc
  apply hcalc.congr_of_eventuallyEq
  refine Filter.Eventually.of_forall ?_
  intro y
  simp [slope, jet, tailState, b1, sqr, scale, N, C, X,
    ExactExpr.eval, exactExprEval_sub, exactExprEval_div]

end BryantVerification.MPFIKernel.MPFIEvaluator
