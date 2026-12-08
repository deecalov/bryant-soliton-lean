import BryantVerification.CartesianComplete

/-!
# The chart as a Riemannian metric on the tangent bundle

The bridge from the matrix-valued coefficient field `gCart A B` to Mathlib's
`RiemannianMetric` on the tangent bundle of the coordinate domain
`Fin N → ℝ`.  Once this is in place, `Manifold.pathELength` and
`riemannianEDist` apply, and with them the triangle inequality — the
expensive part of any length-space development, already proved upstream.

Only the fiberwise structure is needed: `RiemannianMetric` asks for the
bilinear form, its symmetry, positivity, continuity in the fiber at `0`, and
von Neumann boundedness of `{v | g(v,v) < 1}`.  Continuity in the base point
is *not* required, because `riemannianEDist` needs only an `ENorm` on the
tangent spaces; it is required only for Mathlib's topology-agreement theorem,
which we do not use — the two comparisons with the Euclidean metric are
proved by hand instead.

Positivity is `gCart_posdef`, and von Neumann boundedness comes from the
eigenvalue bound `gCart_quadratic_bounds`.
-/

namespace BryantVerification
namespace CartesianChart

open Set Finset Bornology
open scoped Manifold

variable {N : ℕ}

/-! ## The bilinear form as a continuous linear map -/

/-- The quadratic form of the chart, packaged as a continuous bilinear map. -/
noncomputable def gCLM (A B : ℝ → ℝ) (x : Fin N → ℝ) :
    (Fin N → ℝ) →L[ℝ] (Fin N → ℝ) →L[ℝ] ℝ :=
  ∑ i, ∑ j, gCart A B x i j •
    ContinuousLinearMap.smulRight (ContinuousLinearMap.proj i)
      (ContinuousLinearMap.proj j : (Fin N → ℝ) →L[ℝ] ℝ)

@[simp] lemma gCLM_apply (A B : ℝ → ℝ) (x v w : Fin N → ℝ) :
    gCLM A B x v w = ∑ i, ∑ j, gCart A B x i j * v i * w j := by
  unfold gCLM
  simp only [_root_.sum_apply, FunLike.coe_smul,
    Pi.smul_apply, ContinuousLinearMap.smulRight_apply, ContinuousLinearMap.proj_apply,
    smul_eq_mul]
  refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
  ring

lemma gCLM_symm (A B : ℝ → ℝ) (x v w : Fin N → ℝ) :
    gCLM A B x v w = gCLM A B x w v := by
  rw [gCLM_apply, gCLM_apply, Finset.sum_comm]
  refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
  rw [gCart_symm A B x j i]
  ring

/-! ## Von Neumann boundedness -/

/-- Each coordinate is bounded by the Euclidean length. -/
lemma abs_le_sqrt_sq (v : Fin N → ℝ) (i : Fin N) : |v i| ≤ Real.sqrt (sq v) := by
  have hle : v i * v i ≤ sq v := by
    unfold sq
    exact Finset.single_le_sum (f := fun j => v j * v j)
      (fun j _ => mul_self_nonneg (v j)) (Finset.mem_univ i)
  have h2 : |v i| ^ 2 ≤ sq v := by
    rw [sq_abs]
    nlinarith
  rw [← Real.sqrt_sq (abs_nonneg (v i))]
  exact Real.sqrt_le_sqrt h2

lemma norm_le_sqrt_sq (v : Fin N → ℝ) : ‖v‖ ≤ Real.sqrt (sq v) := by
  refine pi_norm_le_iff_of_nonneg (Real.sqrt_nonneg _) |>.mpr fun i => ?_
  rw [Real.norm_eq_abs]
  exact abs_le_sqrt_sq v i

/-- The unit ball of the chart form is bounded. -/
lemma isVonNBounded_gCLM {A B : ℝ → ℝ} (hnorm : ∀ s, A s + s * B s = 1)
    (hApos : ∀ s, 0 < A s) (x : Fin N → ℝ) :
    IsVonNBounded ℝ {v : Fin N → ℝ | gCLM A B x v v < 1} := by
  set c := min 1 (A (sq x)) with hc
  have hcpos : 0 < c := lt_min one_pos (hApos _)
  refine Bornology.IsVonNBounded.subset (s₂ := Metric.ball (0 : Fin N → ℝ)
    (Real.sqrt (1 / c) + 1)) ?_ (NormedSpace.isVonNBounded_ball ℝ _ _)
  intro v hv
  have hq : gCLM A B x v v < 1 := hv
  have hlow : c * sq v ≤ gCLM A B x v v := by
    rw [gCLM_apply]
    exact (gCart_quadratic_bounds hnorm x v).1
  have hsv : sq v < 1 / c := by
    rw [lt_div_iff₀ hcpos, mul_comm]
    linarith
  have hnv : ‖v‖ ≤ Real.sqrt (sq v) := norm_le_sqrt_sq v
  have hlt : Real.sqrt (sq v) ≤ Real.sqrt (1 / c) :=
    Real.sqrt_le_sqrt hsv.le
  simp only [Metric.mem_ball, dist_zero_right]
  linarith

/-! ## The fields, proved in the plain coordinate world -/

lemma gCLM_pos {A B : ℝ → ℝ} (hApos : ∀ s, 0 < A s)
    (hnorm : ∀ s, A s + s * B s = 1) (x v : Fin N → ℝ) (hv : v ≠ 0) :
    0 < gCLM A B x v v := by
  rw [gCLM_apply]
  exact gCart_posdef hApos hnorm x v hv

lemma gCLM_continuousAt (A B : ℝ → ℝ) (x : Fin N → ℝ) :
    ContinuousAt (fun v : Fin N → ℝ => gCLM A B x v v) 0 := by
  have h : Continuous (fun v : Fin N → ℝ => gCLM A B x v v) := by
    simp only [gCLM_apply]
    fun_prop
  exact h.continuousAt

/-! ## The Riemannian metric -/

set_option backward.isDefEq.respectTransparency false in
/-- **The bridge.**  The chart coefficients define a Riemannian metric on the
tangent bundle of the coordinate domain. -/
noncomputable def cartRiemannianMetric {A B : ℝ → ℝ} (hApos : ∀ s, 0 < A s)
    (hnorm : ∀ s, A s + s * B s = 1) :
    Bundle.RiemannianMetric (fun (x : Fin N → ℝ) ↦ TangentSpace 𝓘(ℝ, Fin N → ℝ) x) where
  inner x := gCLM A B x
  symm x v w := gCLM_symm A B x v w
  pos x v hv := gCLM_pos hApos hnorm x v hv
  continuousAt x := gCLM_continuousAt A B x
  isVonNBounded x := isVonNBounded_gCLM hnorm hApos x

end CartesianChart
end BryantVerification
