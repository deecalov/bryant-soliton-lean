import BryantVerification.CartesianRiemannian

/-!
# The dictionary: Mathlib's path length is our integral

`Manifold.pathELength` is a Lebesgue integral of `‖mfderiv γ t 1‖ₑ` over
`Icc a b`; our length is an interval integral of `√(g(γ',γ'))`.  This module
identifies the two for `C¹` curves in the coordinate domain, which is what
lets the upstream machinery — above all `riemannianEDist_triangle` — be used
on the reconstructed metric.

The chain is: the tangent-space norm of the chart metric is `√(g(v,v))`
(`enorm_tangent_cart`); `mfderivWithin` in a vector space is `fderivWithin`;
`fderivWithin` on `Icc a b` applied to `1` is the velocity; and the Lebesgue
integral of `ENNReal.ofReal` of a continuous nonnegative function is
`ENNReal.ofReal` of its integral.

Everything is stated for an abstract `RiemannianBundle` instance pinned by a
hypothesis `hinner`, so that no global instance is created; the instance is
introduced with `letI` at the point of use, and `cart_inner_eq` shows the
hypothesis then holds by `rfl`.
-/

namespace BryantVerification
namespace CartesianChart

open Set Finset Bundle MeasureTheory
open scoped Manifold ENNReal

variable {N : ℕ} {A B : ℝ → ℝ}

/-! ## The tangent-space norm -/

section Norm

variable [RiemannianBundle (fun (x : Fin N → ℝ) ↦ TangentSpace 𝓘(ℝ, Fin N → ℝ) x)]

lemma norm_tangent_cart
    (hinner : ∀ (x : Fin N → ℝ) (v w : TangentSpace 𝓘(ℝ, Fin N → ℝ) x),
      inner ℝ v w = gCLM A B x v w)
    (x : Fin N → ℝ) (v : TangentSpace 𝓘(ℝ, Fin N → ℝ) x) :
    ‖v‖ = Real.sqrt (gCLM A B x v v) := by
  rw [norm_eq_sqrt_real_inner, hinner]

lemma enorm_tangent_cart
    (hinner : ∀ (x : Fin N → ℝ) (v w : TangentSpace 𝓘(ℝ, Fin N → ℝ) x),
      inner ℝ v w = gCLM A B x v w)
    (x : Fin N → ℝ) (v : TangentSpace 𝓘(ℝ, Fin N → ℝ) x) :
    ‖v‖ₑ = ENNReal.ofReal (Real.sqrt (gCLM A B x v v)) := by
  rw [← ofReal_norm, norm_tangent_cart hinner]

end Norm

set_option backward.isDefEq.respectTransparency false in
/-- Under the instance built from the chart, the inner product *is* the chart
form, by definitional unfolding. -/
lemma cart_inner_eq {A B : ℝ → ℝ} (hApos : ∀ s, 0 < A s)
    (hnorm : ∀ s, A s + s * B s = 1) :
    letI : RiemannianBundle (fun (x : Fin N → ℝ) ↦ TangentSpace 𝓘(ℝ, Fin N → ℝ) x) :=
      ⟨cartRiemannianMetric hApos hnorm⟩
    ∀ (x : Fin N → ℝ) (v w : TangentSpace 𝓘(ℝ, Fin N → ℝ) x),
      inner ℝ v w = gCLM A B x v w := by
  intro x v w
  rfl

/-! ## The speed of a curve -/

/-- The speed of a curve in the chart metric. -/
noncomputable def cartSpeed (A B : ℝ → ℝ) (γ V : ℝ → (Fin N → ℝ)) (t : ℝ) : ℝ :=
  Real.sqrt (∑ i, ∑ j, gCart A B (γ t) i j * V t i * V t j)

lemma cartSpeed_nonneg (A B : ℝ → ℝ) (γ V : ℝ → (Fin N → ℝ)) (t : ℝ) :
    0 ≤ cartSpeed A B γ V t := Real.sqrt_nonneg _

/-- The velocity of a curve as a Fréchet derivative on `Icc a b`. -/
lemma fderivWithin_curve {γ V : ℝ → (Fin N → ℝ)} {a b t : ℝ} (hab : a < b)
    (ht : t ∈ Icc a b) (hd : ∀ i, HasDerivAt (fun u => γ u i) (V t i) t) :
    fderivWithin ℝ γ (Icc a b) t 1 = V t := by
  have hD : HasDerivAt γ (V t) t := by
    rw [hasDerivAt_pi]
    exact fun i => hd i
  have hF := hasDerivAt_iff_hasFDerivAt.mp hD
  rw [fderivWithin_eq_fderiv (uniqueDiffOn_Icc hab t ht) hD.differentiableAt,
    HasFDerivAt.fderiv hF]
  simp

/-! ## The dictionary -/

section Length

variable [RiemannianBundle (fun (x : Fin N → ℝ) ↦ TangentSpace 𝓘(ℝ, Fin N → ℝ) x)]

set_option backward.isDefEq.respectTransparency false in
/-- **Mathlib's path length is our integral.** -/
theorem pathELength_eq_ofReal_integral
    (hinner : ∀ (x : Fin N → ℝ) (v w : TangentSpace 𝓘(ℝ, Fin N → ℝ) x),
      inner ℝ v w = gCLM A B x v w)
    {γ V : ℝ → (Fin N → ℝ)} {a b : ℝ} (hab : a < b)
    (hd : ∀ t ∈ Icc a b, ∀ i, HasDerivAt (fun u => γ u i) (V t i) t)
    (hspeed : ContinuousOn (cartSpeed A B γ V) (Icc a b)) :
    Manifold.pathELength 𝓘(ℝ, Fin N → ℝ) γ a b
      = ENNReal.ofReal (∫ t in a..b, cartSpeed A B γ V t) := by
  have hint : IntegrableOn (cartSpeed A B γ V) (Icc a b) volume :=
    hspeed.integrableOn_Icc
  have hpt : ∀ t ∈ Icc a b,
      ‖mfderivWithin 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) γ (Icc a b) t 1‖ₑ
        = ENNReal.ofReal (cartSpeed A B γ V t) := by
    intro t ht
    have hv : mfderivWithin 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) γ (Icc a b) t 1 = V t := by
      rw [mfderivWithin_eq_fderivWithin]
      exact fderivWithin_curve hab ht (hd t ht)
    rw [hv, enorm_tangent_cart hinner]
    unfold cartSpeed
    congr 2
    exact gCLM_apply A B (γ t) (V t) (V t)
  rw [Manifold.pathELength_eq_lintegral_mfderivWithin_Icc,
    setLIntegral_congr_fun measurableSet_Icc hpt,
    ← ofReal_integral_eq_lintegral_ofReal hint
      (Filter.Eventually.of_forall fun t => cartSpeed_nonneg A B γ V t),
    intervalIntegral.integral_of_le hab.le, integral_Icc_eq_integral_Ioc]

end Length

end CartesianChart
end BryantVerification
