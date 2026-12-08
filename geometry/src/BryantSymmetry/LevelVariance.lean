import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Analysis.Calculus.Deriv.Inv
import Mathlib.Analysis.Calculus.Deriv.Pow

/-!
The weighted variance of a function and its derivative in a parameter.

For a weight `n` with `A = ∫ n ≠ 0`, `B = ∫ r n` and `Q = ∫ r² n`, the weighted variance
`Q - B² / A` is `∫ (r - m)² n` with the weighted mean `m = B / A`. If `A`, `B`, `Q` depend on
a parameter with derivatives `∫ a`, `∫ b`, `∫ q`, the variance has the derivative
`∫ (q - 2 m b + m² a)`.
-/

noncomputable section
open MeasureTheory

namespace BryantVerification.LevelGeometry

variable {X : Type*} [MeasurableSpace X] {μ : Measure X}

/-- The weighted variance is the integral of the squared deviation from the weighted mean. -/
theorem variance_eq_integral {n r : X → ℝ} (hn : Integrable n μ)
    (hrn : Integrable (fun x => r x * n x) μ) (hr2n : Integrable (fun x => r x ^ 2 * n x) μ)
    (hA : ∫ x, n x ∂μ ≠ 0) :
    (∫ x, r x ^ 2 * n x ∂μ) - (∫ x, r x * n x ∂μ) ^ 2 / ∫ x, n x ∂μ =
      ∫ x, (r x - (∫ y, r y * n y ∂μ) / ∫ y, n y ∂μ) ^ 2 * n x ∂μ := by
  set A := ∫ x, n x ∂μ with hAdef
  set B := ∫ x, r x * n x ∂μ with hBdef
  set Q := ∫ x, r x ^ 2 * n x ∂μ with hQdef
  have hs : Integrable (fun x => r x ^ 2 * n x + (-(2 * (B / A))) * (r x * n x)) μ :=
    hr2n.add (hrn.const_mul _)
  have h1 : ∫ x, (r x - B / A) ^ 2 * n x ∂μ =
      ∫ x, (r x ^ 2 * n x + (-(2 * (B / A))) * (r x * n x) + (B / A) ^ 2 * n x) ∂μ := by
    congr 1
    funext x
    ring
  have h2 : ∫ x, (r x ^ 2 * n x + (-(2 * (B / A))) * (r x * n x) + (B / A) ^ 2 * n x) ∂μ =
      Q + (-(2 * (B / A))) * B + (B / A) ^ 2 * A := by
    rw [integral_add hs (hn.const_mul _), integral_add hr2n (hrn.const_mul _),
      integral_const_mul, integral_const_mul]
  rw [h1, h2]
  field_simp
  ring

/-- The derivative of the weighted variance `Q - B² / A` in a parameter. -/
theorem variance_hasDerivAt {A B Q : ℝ → ℝ} {A' B' Q' c : ℝ}
    (hA : HasDerivAt A A' c) (hB : HasDerivAt B B' c) (hQ : HasDerivAt Q Q' c)
    (hA0 : A c ≠ 0) :
    HasDerivAt (fun t => Q t - B t ^ 2 / A t)
      (Q' - 2 * (B c / A c) * B' + (B c / A c) ^ 2 * A') c := by
  have h := HasDerivAt.sub hQ (HasDerivAt.div (HasDerivAt.pow hB 2) hA hA0)
  have h' : HasDerivAt (fun t => Q t - B t ^ 2 / A t)
      (Q' - (((2 : ℕ) : ℝ) * B c ^ (2 - 1) * B' * A c - B c ^ 2 * A') / A c ^ 2) c := h
  refine h'.congr_deriv ?_
  norm_num
  field_simp
  ring

/-- The derivative of the weighted variance as one integral. -/
theorem variance_hasDerivAt_integral {A B Q : ℝ → ℝ} {a b q : X → ℝ} {c : ℝ}
    (ha : Integrable a μ) (hb : Integrable b μ) (hq : Integrable q μ)
    (hA : HasDerivAt A (∫ x, a x ∂μ) c) (hB : HasDerivAt B (∫ x, b x ∂μ) c)
    (hQ : HasDerivAt Q (∫ x, q x ∂μ) c) (hA0 : A c ≠ 0) :
    HasDerivAt (fun t => Q t - B t ^ 2 / A t)
      (∫ x, (q x - 2 * (B c / A c) * b x + (B c / A c) ^ 2 * a x) ∂μ) c := by
  have hd := variance_hasDerivAt hA hB hQ hA0
  have hs : Integrable (fun x => q x + (-(2 * (B c / A c))) * b x) μ :=
    hq.add (hb.const_mul _)
  have h1 : ∫ x, (q x - 2 * (B c / A c) * b x + (B c / A c) ^ 2 * a x) ∂μ =
      ∫ x, (q x + (-(2 * (B c / A c))) * b x + (B c / A c) ^ 2 * a x) ∂μ := by
    congr 1
    funext x
    ring
  have h2 : ∫ x, (q x + (-(2 * (B c / A c))) * b x + (B c / A c) ^ 2 * a x) ∂μ =
      (∫ x, q x ∂μ) + (-(2 * (B c / A c))) * (∫ x, b x ∂μ) +
        (B c / A c) ^ 2 * ∫ x, a x ∂μ := by
    rw [integral_add hs (ha.const_mul _), integral_add hq (hb.const_mul _),
      integral_const_mul, integral_const_mul]
  rw [h1, h2]
  convert hd using 1
  ring

end BryantVerification.LevelGeometry
