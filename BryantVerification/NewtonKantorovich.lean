import Mathlib.Analysis.Calculus.Taylor
import Mathlib.Topology.MetricSpace.Contracting

/-!
# Conditional Newton--Kantorovich bridge

The interval program still has to establish the hypotheses below (self-mapping,
contraction, and derivative bounds).  Once supplied, Mathlib proves existence,
uniqueness, convergence, and the Taylor remainder implication.
-/

namespace BryantVerification

open scoped NNReal

/-- A globally contracting Newton map has exactly one fixed point. -/
theorem contractingMap_existsUnique_fixedPoint
    {E : Type*} [MetricSpace E] [CompleteSpace E] [Nonempty E]
    {N : E → E} {K : ℝ≥0} (hN : ContractingWith K N) :
    ∃! x, Function.IsFixedPt N x := by
  refine ⟨hN.fixedPoint N, hN.fixedPoint_isFixedPt, ?_⟩
  intro y hy
  exact hN.fixedPoint_unique hy

/-- If fixed points of the certified Newton map are exactly zeros of the
residual, contraction gives existence and uniqueness of an exact zero. -/
theorem contractingNewton_existsUnique_zero
    {E : Type*} [MetricSpace E] [CompleteSpace E] [Nonempty E]
    {N : E → E} {F : E → ℝ} {K : ℝ≥0}
    (hN : ContractingWith K N)
    (hbridge : ∀ x, Function.IsFixedPt N x ↔ F x = 0) :
    ∃! x, F x = 0 := by
  rcases contractingMap_existsUnique_fixedPoint hN with ⟨x, hx, hunique⟩
  refine ⟨x, (hbridge x).mp hx, ?_⟩
  intro y hy
  exact hunique y ((hbridge y).mpr hy)

/-- A posteriori error bound supplied by Mathlib's Banach fixed-point theorem. -/
theorem contractingNewton_aposteriori_bound
    {E : Type*} [MetricSpace E] [CompleteSpace E] [Nonempty E]
    {N : E → E} {K : ℝ≥0} (hN : ContractingWith K N) (x : E) :
    dist x (hN.fixedPoint N) ≤ dist x (N x) / (1 - K) :=
  hN.dist_fixedPoint_le x

/-- A one-dimensional Hessian bound implies a rigorous first-order Taylor
remainder bound.  The bound on `iteratedDerivWithin 2` is the premise that an
interval Hessian computation must provide. -/
theorem scalarTaylorRemainder_of_hessianBound
    {f : ℝ → ℝ} {a b C x : ℝ}
    (hab : a ≤ b)
    (hf : ContDiffOn ℝ 2 f (Set.Icc a b))
    (hx : x ∈ Set.Icc a b)
    (hC : ∀ y ∈ Set.Icc a b,
      ‖iteratedDerivWithin 2 f (Set.Icc a b) y‖ ≤ C) :
    ‖f x - taylorWithinEval f 1 (Set.Icc a b) a x‖ ≤
      C * (x - a) ^ 2 := by
  simpa using
    (taylor_mean_remainder_bound (E := ℝ) (n := 1) hab hf hx hC)

end BryantVerification
