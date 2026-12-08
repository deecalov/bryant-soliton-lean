import BryantVerification.RadialTensorIsotropy
import BryantVerification.RadialRotationAlgebra

/-! # The radial Cartesian tensor form is derived from isotropy and Gauss -/

namespace BryantVerification.GlobalRadialChart

open CartesianChart

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ}

theorem IsOrthogonallyInvariantTensor.axis_pairing
    {G : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ} (hG : IsOrthogonallyInvariantTensor G)
    (hgauss : ∀ x w, tensorEvaluation (G x) x w = ∑ i, x i * w i)
    (z a : Fin N) (haz : a ≠ z) {r : ℝ} (hr : r ≠ 0) (v w : Fin N → ℝ) :
    tensorEvaluation (G (axisPt z r)) v w =
      G (axisPt z r) a a * (∑ i, v i * w i) + (1 - G (axisPt z r) a a) * v z * w z := by
  have hform := hG.axis_form hgauss z a haz hr
  have hmat : G (axisPt z r) = fun i j =>
      if i = j then (if i = z then 1 else G (axisPt z r) a a) else 0 := by
    ext i j
    exact hform i j
  conv_lhs => rw [hmat]
  simp only [tensorEvaluation, ite_mul, zero_mul, Finset.sum_ite_eq,
    Finset.mem_univ, ite_true]
  have hterm (i : Fin N) : (if i = z then 1 * v i * w i else G (axisPt z r) a a * v i * w i) =
      G (axisPt z r) a a * (v i * w i) +
        (if i = z then (1 - G (axisPt z r) a a) * v z * w z else 0) := by
    by_cases hiz : i = z
    · subst i
      simp only [ite_true]
      ring
    · simp only [hiz, ite_false, add_zero]
      ring
  simp_rw [hterm]
  rw [Finset.sum_add_distrib, ← Finset.mul_sum]
  simp

theorem IsOrthogonallyInvariantTensor.radial_pairing
    {G : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ} (hG : IsOrthogonallyInvariantTensor G)
    (hgauss : ∀ x w, tensorEvaluation (G x) x w = ∑ i, x i * w i)
    (z a : Fin N) (haz : a ≠ z) {x : Fin N → ℝ} (hx : x ≠ 0) (v w : Fin N → ℝ) :
    tensorEvaluation (G x) v w =
      G (axisPt z (Real.sqrt (CartesianChart.sq x))) a a * (∑ i, v i * w i) +
        (1 - G (axisPt z (Real.sqrt (CartesianChart.sq x))) a a) / CartesianChart.sq x *
          (∑ i, x i * v i) * (∑ i, x i * w i) := by
  have hsq : 0 < CartesianChart.sq x := by
    apply lt_of_le_of_ne (sq_nonneg' x)
    intro h
    apply hx
    ext i
    exact sq_eq_zero' h.symm i
  let r := Real.sqrt (CartesianChart.sq x)
  have hr : 0 < r := Real.sqrt_pos.mpr hsq
  have hrr : r ^ 2 = CartesianChart.sq x := Real.sq_sqrt hsq.le
  let Q := hous z x
  have hQ := hous_mul_self' z x
  have h := hG Q hQ x v w
  rw [orthoMap_hous] at h
  have haxis := hG.axis_pairing hgauss z a haz hr.ne' (orthoMap Q v) (orthoMap Q w)
  have hv := orthogonal_dot_product hQ x v
  have hw := orthogonal_dot_product hQ x w
  rw [orthoMap_hous] at hv hw
  have hv' : ∑ i, x i * v i = r * orthoMap Q v z := by
    simpa [axisPt, Q, r] using hv.symm
  have hw' : ∑ i, x i * w i = r * orthoMap Q w z := by
    simpa [axisPt, Q, r] using hw.symm
  have hdot := orthogonal_dot_product hQ v w
  rw [hdot] at haxis
  rw [← h, haxis, hv', hw', ← hrr]
  rw [Real.sqrt_sq hr.le]
  field_simp [hr.ne']

noncomputable def radialAngularCoefficient
    (G : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ) (z a : Fin N) (s : ℝ) : ℝ :=
  G (axisPt z (Real.sqrt s)) a a

noncomputable def radialLongitudinalCoefficient
    (G : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ) (z a : Fin N) (s : ℝ) : ℝ :=
  (1 - radialAngularCoefficient G z a s) / s

theorem IsOrthogonallyInvariantTensor.cartesian_form
    {G : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ} (hG : IsOrthogonallyInvariantTensor G)
    (hgauss : ∀ x w, tensorEvaluation (G x) x w = ∑ i, x i * w i)
    (hzero : ∀ i j, G 0 i j = if i = j then 1 else 0)
    (z a : Fin N) (haz : a ≠ z) (x : Fin N → ℝ) :
    G x = gCart (radialAngularCoefficient G z a) (radialLongitudinalCoefficient G z a) x := by
  ext i j
  by_cases hx : x = 0
  · subst x
    have haxis0 : axisPt z 0 = (0 : Fin N → ℝ) := by ext i; simp [axisPt]
    have hA : radialAngularCoefficient G z a 0 = 1 := by
      simpa only [radialAngularCoefficient, Real.sqrt_zero, haxis0, ite_true] using hzero a a
    simp only [gCart, Matrix.of_apply, Pi.zero_apply, mul_zero, add_zero]
    have hs : CartesianChart.sq (0 : Fin N → ℝ) = 0 := by simp [CartesianChart.sq]
    rw [hs, hA, one_mul]
    exact hzero i j
  · have h := hG.radial_pairing hgauss z a haz hx (Pi.single i 1) (Pi.single j 1)
    simpa [tensorEvaluation, gCart, radialAngularCoefficient, radialLongitudinalCoefficient,
      Pi.single_apply, mul_ite, ite_mul, eq_comm, mul_assoc] using h

end BryantVerification.GlobalRadialChart
