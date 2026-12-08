import BryantVerification.CoordinateGeodesicGauss

/-! # Mixed variation derivatives are computed from a smooth family

Schwarz symmetry supplies commutation of the actual mixed derivatives.
The Gauss theorem below therefore has no mixed-derivative certificate input.
-/

namespace BryantVerification
namespace GeodesicVariation

open scoped ContDiff

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

noncomputable def parameterPartial (F : ℝ × ℝ → E) (q : ℝ × ℝ) : E :=
  fderiv ℝ F q (1, 0)

noncomputable def timePartial (F : ℝ × ℝ → E) (q : ℝ × ℝ) : E :=
  fderiv ℝ F q (0, 1)

noncomputable def mixedPartial (F : ℝ × ℝ → E) (q : ℝ × ℝ) : E :=
  (fderiv ℝ (fderiv ℝ F) q) (1, 0) (0, 1)

theorem hasDerivAt_parameter_slice {F : ℝ × ℝ → E}
    (hF : ContDiff ℝ ∞ F) (s t : ℝ) :
    HasDerivAt (fun r => F (r, t)) (parameterPartial F (s, t)) s :=
  (hF.differentiable (by simp) (s, t)).hasFDerivAt.comp_hasDerivAt s
    ((hasDerivAt_id s).prodMk (hasDerivAt_const s t))

theorem hasDerivAt_time_slice {F : ℝ × ℝ → E}
    (hF : ContDiff ℝ ∞ F) (s t : ℝ) :
    HasDerivAt (fun r => F (s, r)) (timePartial F (s, t)) t :=
  (hF.differentiable (by simp) (s, t)).hasFDerivAt.comp_hasDerivAt t
    ((hasDerivAt_const t s).prodMk (hasDerivAt_id t))

theorem hasDerivAt_parameter_timePartial {F : ℝ × ℝ → E}
    (hF : ContDiff ℝ ∞ F) (s t : ℝ) :
    HasDerivAt (fun r => timePartial F (r, t)) (mixedPartial F (s, t)) s := by
  have hD := ((hF.fderiv_right (m := ∞) (by simp)).differentiable (by simp) (s, t)).hasFDerivAt
  have h := hD.comp_hasDerivAt s ((hasDerivAt_id s).prodMk (hasDerivAt_const s t))
  simpa only [timePartial, mixedPartial, map_zero, zero_add, add_zero, Function.comp_apply, id_eq] using
    h.clm_apply (hasDerivAt_const s (0, (1 : ℝ)))

theorem hasDerivAt_time_parameterPartial {F : ℝ × ℝ → E}
    (hF : ContDiff ℝ ∞ F) (s t : ℝ) :
    HasDerivAt (fun r => parameterPartial F (s, r)) (mixedPartial F (s, t)) t := by
  have hD := ((hF.fderiv_right (m := ∞) (by simp)).differentiable (by simp) (s, t)).hasFDerivAt
  have h := hD.comp_hasDerivAt t ((hasDerivAt_const t s).prodMk (hasDerivAt_id t))
  have hs := second_derivative_symmetric
    (fun q => (hF.differentiable (by simp) q).hasFDerivAt) hD (0, 1) (1, 0)
  simpa only [parameterPartial, mixedPartial, map_zero, zero_add, add_zero, hs, Function.comp_apply] using
    h.clm_apply (hasDerivAt_const t ((1 : ℝ), 0))

/-- Gauss' identity from a smooth family of actual geodesics with fixed
initial point and affine initial velocities. Mixed jets are derivatives of
F and their commutation is proved above. -/
theorem gauss_of_smooth_geodesic_variation {N : ℕ}
    {g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    (hg : ∀ i j, ContDiff ℝ ∞ (fun x => g x i j))
    (hsym : ∀ y i j, g y i j = g y j i)
    (hgisym : ∀ y i j, gi y i j = gi y j i)
    (hinv : ∀ y i j, ∑ k, gi y i k * g y j k = if i = j then 1 else 0)
    {F : ℝ × ℝ → (Fin N → ℝ)} (hF : ContDiff ℝ ∞ F)
    (p v w : Fin N → ℝ)
    (hgeodesic : ∀ s t, HasDerivAt (fun r => timePartial F (s, r))
      (geodesicAcceleration g gi (F (s, t)) (timePartial F (s, t))) t)
    (hposition : ∀ s, F (s, 0) = p)
    (hvelocity : ∀ s, timePartial F (s, 0) = v + s • w) :
    ∀ t, tensorEvaluation (g (F (0, t))) (timePartial F (0, t)) (parameterPartial F (0, t)) =
      t * tensorEvaluation (g p) v w :=
  gauss_of_geodesic_variation hg hsym hgisym hinv
    (fun s t => F (s, t)) (fun s t => timePartial F (s, t))
    (fun t => parameterPartial F (0, t)) (fun t => mixedPartial F (0, t)) p v w
    (hasDerivAt_time_slice hF) hgeodesic hposition hvelocity
    (fun t => hasDerivAt_parameter_slice hF 0 t)
    (fun t => hasDerivAt_parameter_timePartial hF 0 t)
    (fun t => hasDerivAt_time_parameterPartial hF 0 t)

end GeodesicVariation
end BryantVerification
