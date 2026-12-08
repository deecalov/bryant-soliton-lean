import BryantVerification.CartesianRiemann
import BryantVerification.CartesianPlaneAlgebra
import BryantVerification.CartesianPositive

/-!
# Sectional curvature from the coordinate Riemann tensor

The numerator is `g(R(u,v)v,u)` and the denominator is the metric Gram
determinant. The contractions below identify these quantities on every plane.
-/

namespace BryantVerification.CartesianChart

variable {N : ℕ}
variable {g ginv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
variable {P P1 Q Q1 R R1 A B : ℝ → ℝ}

noncomputable def curvatureVector
    (g ginv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ) (x u v : Fin N → ℝ) : Fin N → ℝ :=
  fun ρ => cartDot (fun σ => cartDot (fun μ => cartDot (fun ν => riemann g ginv x ρ σ μ ν) v) u) v

noncomputable def metricPair (g : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ)
    (x u v : Fin N → ℝ) : ℝ := cartDot (fun i => cartDot (g x i) v) u

noncomputable def sectionalNumerator
    (g ginv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ) (x u v : Fin N → ℝ) : ℝ :=
  metricPair g x u (curvatureVector g ginv x u v)

noncomputable def planeMetricAreaSq
    (g : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ) (x u v : Fin N → ℝ) : ℝ :=
  metricPair g x u u * metricPair g x v v - metricPair g x u v ^ 2

noncomputable def sectionalCurvature
    (g ginv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ) (x u v : Fin N → ℝ) : ℝ :=
  sectionalNumerator g ginv x u v / planeMetricAreaSq g x u v

noncomputable def ricciQuadratic
    (g ginv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ) (x v : Fin N → ℝ) : ℝ :=
  metricPair (fun y σ ν => ricci g ginv y σ ν) x v v

lemma riemann_contract_last (hΓ : ClosedForm g ginv P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s) (x v : Fin N → ℝ) (ρ σ μ : Fin N) :
    cartDot (fun ν => riemann g ginv x ρ σ μ ν) v =
      curvatureC P Q (sq x) * ((if ρ = μ then 1 else 0) * v σ - (if σ = μ then 1 else 0) * v ρ)
      + curvatureD Q Q1 R (sq x) * x ρ * (v σ * x μ - (if σ = μ then 1 else 0) * cartDot x v)
      + curvatureE P P1 R (sq x) * x σ * (v ρ * x μ - (if ρ = μ then 1 else 0) * cartDot x v) := by
  have heq : (fun ν => riemann g ginv x ρ σ μ ν) = fun ν =>
      (curvatureC P Q (sq x) * (if ρ = μ then 1 else 0) + curvatureD Q Q1 R (sq x) * x ρ * x μ)
        * (if ν = σ then 1 else 0)
      + (-curvatureC P Q (sq x) * (if σ = μ then 1 else 0) + curvatureE P P1 R (sq x) * x σ * x μ)
        * (if ν = ρ then 1 else 0)
      + (-(curvatureD Q Q1 R (sq x) * x ρ * (if σ = μ then 1 else 0)
          + curvatureE P P1 R (sq x) * x σ * (if ρ = μ then 1 else 0))) * x ν := by
    funext ν
    rw [riemann_closed hΓ hPd hQd hRd, ite_eq_symm σ ν, ite_eq_symm ρ ν]
    ring
  rw [heq, cartDot_lincomb, cartDot_delta, cartDot_delta]
  ring

lemma riemann_contract_last_two (hΓ : ClosedForm g ginv P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s) (x u v : Fin N → ℝ) (ρ σ : Fin N) :
    cartDot (fun μ => cartDot (fun ν => riemann g ginv x ρ σ μ ν) v) u =
      curvatureC P Q (sq x) * (u ρ * v σ - u σ * v ρ)
      + curvatureD Q Q1 R (sq x) * x ρ * (v σ * cartDot x u - u σ * cartDot x v)
      + curvatureE P P1 R (sq x) * x σ * (v ρ * cartDot x u - u ρ * cartDot x v) := by
  have heq : (fun μ => cartDot (fun ν => riemann g ginv x ρ σ μ ν) v) = fun μ =>
      (curvatureC P Q (sq x) * v σ - curvatureE P P1 R (sq x) * x σ * cartDot x v)
        * (if μ = ρ then 1 else 0)
      + (-curvatureC P Q (sq x) * v ρ - curvatureD Q Q1 R (sq x) * x ρ * cartDot x v)
        * (if μ = σ then 1 else 0)
      + (curvatureD Q Q1 R (sq x) * x ρ * v σ + curvatureE P P1 R (sq x) * x σ * v ρ) * x μ := by
    funext μ
    rw [riemann_contract_last hΓ hPd hQd hRd, ite_eq_symm ρ μ, ite_eq_symm σ μ]
    ring
  rw [heq, cartDot_lincomb, cartDot_delta, cartDot_delta]
  ring

theorem curvatureVector_closed (hΓ : ClosedForm g ginv P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s) (x u v : Fin N → ℝ) :
    curvatureVector g ginv x u v = fun ρ =>
      (curvatureC P Q (sq x) * sq v - curvatureE P P1 R (sq x) * cartDot x v ^ 2) * u ρ
      + (-curvatureC P Q (sq x) * cartDot u v
          + curvatureE P P1 R (sq x) * cartDot x u * cartDot x v) * v ρ
      + (curvatureD Q Q1 R (sq x) * (sq v * cartDot x u - cartDot u v * cartDot x v)) * x ρ := by
  funext ρ
  unfold curvatureVector
  have heq : (fun σ => cartDot (fun μ => cartDot (fun ν => riemann g ginv x ρ σ μ ν) v) u) = fun σ =>
      (curvatureC P Q (sq x) * u ρ + curvatureD Q Q1 R (sq x) * x ρ * cartDot x u) * v σ
      + (-curvatureC P Q (sq x) * v ρ - curvatureD Q Q1 R (sq x) * x ρ * cartDot x v) * u σ
      + (curvatureE P P1 R (sq x) * (v ρ * cartDot x u - u ρ * cartDot x v)) * x σ := by
    funext σ
    rw [riemann_contract_last_two hΓ hPd hQd hRd]
    ring
  rw [heq, cartDot_lincomb, cartDot_self]
  ring

theorem metricPair_gCart (A B : ℝ → ℝ) (x u v : Fin N → ℝ) :
    metricPair (gCart A B) x u v = A (sq x) * cartDot u v + B (sq x) * cartDot x u * cartDot x v := by
  have hrow (i : Fin N) : cartDot (gCart A B x i) v = A (sq x) * v i + B (sq x) * cartDot x v * x i := by
    have heq : gCart A B x i = fun j => A (sq x) * (if j = i then 1 else 0) + (B (sq x) * x i) * x j := by
      funext j
      simp only [gCart, Matrix.of_apply, ite_eq_symm i j]
      ring
    rw [heq, cartDot_lincomb₂, cartDot_delta]
    ring
  unfold metricPair
  simp only [hrow]
  rw [cartDot_lincomb₂, cartDot_comm v u]
  ring

theorem planeMetricAreaSq_gCart (A B : ℝ → ℝ) (x u v : Fin N → ℝ) :
    planeMetricAreaSq (gCart A B) x u v =
      A (sq x) ^ 2 * planeAreaSq u v + A (sq x) * B (sq x) * radialPlaneWeight x u v := by
  unfold planeMetricAreaSq
  rw [metricPair_gCart, metricPair_gCart, metricPair_gCart, cartDot_self, cartDot_self]
  unfold planeAreaSq radialPlaneWeight
  ring

theorem sectionalNumerator_gCart_closed (hΓ : ClosedForm (gCart (N := N) A B) (ginvCart A B) P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s) (x u v : Fin N → ℝ)
    (hnorm : A (sq x) + sq x * B (sq x) = 1)
    (hcompat : curvatureD Q Q1 R (sq x) + B (sq x) * curvatureC P Q (sq x) =
      -A (sq x) * curvatureE P P1 R (sq x)) :
    sectionalNumerator (gCart A B) (ginvCart A B) x u v =
      A (sq x) * curvatureC P Q (sq x) * planeAreaSq u v
        - A (sq x) * curvatureE P P1 R (sq x) * radialPlaneWeight x u v := by
  unfold sectionalNumerator
  rw [metricPair_gCart, curvatureVector_closed hΓ hPd hQd hRd]
  rw [cartDot_lincomb_right, cartDot_lincomb_right]
  simp only [cartDot_self, cartDot_comm u x]
  unfold planeAreaSq radialPlaneWeight
  linear_combination
    (curvatureD Q Q1 R (sq x) * (cartDot x u ^ 2 * sq v - cartDot x u * cartDot x v * cartDot u v)) * hnorm
    + (cartDot x u ^ 2 * sq v - cartDot x u * cartDot x v * cartDot u v) * hcompat

lemma radialPlaneWeight_eq_zero_of_sq_eq_zero {x : Fin N → ℝ} (hx : sq x = 0)
    (u v : Fin N → ℝ) : radialPlaneWeight x u v = 0 := by
  have hx0 : x = 0 := funext fun i => sq_eq_zero' hx i
  simp [hx0, radialPlaneWeight, cartDot]

theorem planeMetricAreaSq_pos {A B : ℝ → ℝ} (x u v : Fin N → ℝ)
    (huv : LinearIndependent ℝ ![u, v]) (hA : 0 < A (sq x))
    (hnorm : A (sq x) + sq x * B (sq x) = 1) :
    0 < planeMetricAreaSq (gCart A B) x u v := by
  rw [planeMetricAreaSq_gCart]
  have hG := planeAreaSq_pos huv
  rcases eq_or_lt_of_le (sq_nonneg' x) with hzero | hpos
  · rw [radialPlaneWeight_eq_zero_of_sq_eq_zero hzero.symm, mul_zero, add_zero]
    exact mul_pos (sq_pos_of_pos hA) hG
  · have hb : B (sq x) = (1 - A (sq x)) / sq x :=
      (eq_div_iff hpos.ne').mpr (by linarith)
    have hw := weighted_plane_pos hpos hG (radialPlaneWeight_nonneg x u v)
      (radialPlaneWeight_le x u v) (sq_pos_of_pos hA) hA
    rw [hb]
    convert hw using 1
    field_simp
    ring

theorem sectionalCurvature_pos_of_coefficients
    (hΓ : ClosedForm (gCart (N := N) A B) (ginvCart A B) P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s) (x u v : Fin N → ℝ)
    (huv : LinearIndependent ℝ ![u, v]) (hA : 0 < A (sq x))
    (hnorm : A (sq x) + sq x * B (sq x) = 1)
    (hcompat : curvatureD Q Q1 R (sq x) + B (sq x) * curvatureC P Q (sq x) =
      -A (sq x) * curvatureE P P1 R (sq x))
    (hC : 0 < curvatureC P Q (sq x))
    (hK : 0 < curvatureC P Q (sq x) - sq x * curvatureE P P1 R (sq x)) :
    0 < sectionalCurvature (gCart A B) (ginvCart A B) x u v := by
  apply div_pos _ (planeMetricAreaSq_pos x u v huv hA hnorm)
  rw [sectionalNumerator_gCart_closed hΓ hPd hQd hRd x u v hnorm hcompat]
  have hG := planeAreaSq_pos huv
  rcases eq_or_lt_of_le (sq_nonneg' x) with hzero | hpos
  · rw [radialPlaneWeight_eq_zero_of_sq_eq_zero hzero.symm, mul_zero, sub_zero]
    exact mul_pos (mul_pos hA hC) hG
  · have hw := weighted_plane_pos hpos hG (radialPlaneWeight_nonneg x u v)
      (radialPlaneWeight_le x u v) (mul_pos hA hC) (mul_pos hA hK)
    have heq : A (sq x) * curvatureC P Q (sq x) * planeAreaSq u v
        - A (sq x) * curvatureE P P1 R (sq x) * radialPlaneWeight x u v =
        A (sq x) * curvatureC P Q (sq x) * (planeAreaSq u v - radialPlaneWeight x u v / sq x)
          + A (sq x) * (curvatureC P Q (sq x) - sq x * curvatureE P P1 R (sq x))
            * (radialPlaneWeight x u v / sq x) := by
      field_simp
      ring
    rw [heq]
    exact hw

theorem ricciQuadratic_closed (hΓ : ClosedForm g ginv P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s) (x v : Fin N → ℝ) :
    ricciQuadratic g ginv x v =
      (((N : ℝ) - 1) * curvatureC P Q (sq x) + curvatureD Q Q1 R (sq x) * sq x) * sq v
        - (curvatureD Q Q1 R (sq x) + ((N : ℝ) - 1) * curvatureE P P1 R (sq x)) * cartDot x v ^ 2 := by
  have heq : (fun y σ ν => ricci g ginv y σ ν) =
      gCart (fun s => ((N : ℝ) - 1) * curvatureC P Q s + curvatureD Q Q1 R s * s)
        (fun s => -(curvatureD Q Q1 R s + ((N : ℝ) - 1) * curvatureE P P1 R s)) := by
    funext y σ ν
    rw [ricci_closed hΓ hPd hQd hRd]
    simp only [gCart, Matrix.of_apply]
    ring
  unfold ricciQuadratic
  rw [heq, metricPair_gCart, cartDot_self]
  ring

theorem ricciQuadratic_pos_of_coefficients
    (hΓ : ClosedForm (gCart (N := N) A B) (ginvCart A B) P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s) (hN : 2 ≤ N) (x v : Fin N → ℝ) (hv : v ≠ 0)
    (hA : 0 < A (sq x)) (hnorm : A (sq x) + sq x * B (sq x) = 1)
    (hcompat : curvatureD Q Q1 R (sq x) + B (sq x) * curvatureC P Q (sq x) =
      -A (sq x) * curvatureE P P1 R (sq x))
    (hC : 0 < curvatureC P Q (sq x))
    (hK : 0 < curvatureC P Q (sq x) - sq x * curvatureE P P1 R (sq x)) :
    0 < ricciQuadratic (gCart A B) (ginvCart A B) x v := by
  rw [ricciQuadratic_closed hΓ hPd hQd hRd]
  have hNr : (2 : ℝ) ≤ N := by exact_mod_cast hN
  have hV := CartesianChart.sq_pos_of_ne_zero hv
  have hN1 : 0 < (N : ℝ) - 1 := by linarith
  rcases eq_or_lt_of_le (sq_nonneg' x) with hzero | hpos
  · have hx0 : x = 0 := funext fun i => sq_eq_zero' hzero.symm i
    have hd : cartDot x v = 0 := by simp [hx0, cartDot]
    have hDs : curvatureD Q Q1 R (sq x) * sq x = 0 := by rw [hzero.symm, mul_zero]
    rw [hd, zero_pow (by decide : (2 : ℕ) ≠ 0), mul_zero, sub_zero, hDs, add_zero]
    exact mul_pos (mul_pos hN1 hC) hV
  · have halpha : ((N : ℝ) - 1) * curvatureC P Q (sq x) + curvatureD Q Q1 R (sq x) * sq x =
        ((N : ℝ) - 2) * curvatureC P Q (sq x)
          + A (sq x) * (curvatureC P Q (sq x) - sq x * curvatureE P P1 R (sq x)) := by
      linear_combination (-curvatureC P Q (sq x)) * hnorm + sq x * hcompat
    have ha : 0 < ((N : ℝ) - 1) * curvatureC P Q (sq x) + curvatureD Q Q1 R (sq x) * sq x := by
      rw [halpha]
      exact add_pos_of_nonneg_of_pos (mul_nonneg (by linarith) hC.le) (mul_pos hA hK)
    have hk : 0 < (((N : ℝ) - 1) * curvatureC P Q (sq x) + curvatureD Q Q1 R (sq x) * sq x)
        - (curvatureD Q Q1 R (sq x) + ((N : ℝ) - 1) * curvatureE P P1 R (sq x)) * sq x := by
      have heq : (((N : ℝ) - 1) * curvatureC P Q (sq x) + curvatureD Q Q1 R (sq x) * sq x)
          - (curvatureD Q Q1 R (sq x) + ((N : ℝ) - 1) * curvatureE P P1 R (sq x)) * sq x =
          ((N : ℝ) - 1) * (curvatureC P Q (sq x) - sq x * curvatureE P P1 R (sq x)) := by ring
      rw [heq]
      exact mul_pos hN1 hK
    have hw := weighted_plane_pos hpos hV (sq_nonneg (cartDot x v)) (cartDot_sq_le x v) ha hk
    convert hw using 1
    field_simp
    ring

end BryantVerification.CartesianChart
