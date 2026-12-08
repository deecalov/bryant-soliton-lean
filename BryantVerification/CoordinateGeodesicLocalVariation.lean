import BryantVerification.CoordinateGeodesicMixed

/-! # First variation from local smoothness in one actual chart -/

namespace BryantVerification.GeodesicVariation

open scoped ContDiff

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

theorem hasDerivAt_parameter_slice_local {F : ℝ × ℝ → E} {s t : ℝ}
    (hF : ContDiffAt ℝ ∞ F (s, t)) :
    HasDerivAt (fun r => F (r, t)) (parameterPartial F (s, t)) s :=
  (hF.differentiableAt (by simp)).hasFDerivAt.comp_hasDerivAt s
    ((hasDerivAt_id s).prodMk (hasDerivAt_const s t))

theorem hasDerivAt_time_slice_local {F : ℝ × ℝ → E} {s t : ℝ}
    (hF : ContDiffAt ℝ ∞ F (s, t)) :
    HasDerivAt (fun r => F (s, r)) (timePartial F (s, t)) t :=
  (hF.differentiableAt (by simp)).hasFDerivAt.comp_hasDerivAt t
    ((hasDerivAt_const t s).prodMk (hasDerivAt_id t))

theorem hasDerivAt_parameter_timePartial_local {F : ℝ × ℝ → E} {s t : ℝ}
    (hF : ContDiffAt ℝ ∞ F (s, t)) :
    HasDerivAt (fun r => timePartial F (r, t)) (mixedPartial F (s, t)) s := by
  have hD := ((hF.fderiv_right (m := ∞) (by simp)).differentiableAt (by simp)).hasFDerivAt
  have h := hD.comp_hasDerivAt s ((hasDerivAt_id s).prodMk (hasDerivAt_const s t))
  simpa only [timePartial, mixedPartial, map_zero, zero_add, add_zero, Function.comp_apply, id_eq] using
    h.clm_apply (hasDerivAt_const s (0, (1 : ℝ)))

theorem hasDerivAt_time_parameterPartial_local {F : ℝ × ℝ → E} {s t : ℝ}
    (hF : ContDiffAt ℝ ∞ F (s, t)) :
    HasDerivAt (fun r => parameterPartial F (s, r)) (mixedPartial F (s, t)) t := by
  have hD := ((hF.fderiv_right (m := ∞) (by simp)).differentiableAt (by simp)).hasFDerivAt
  have h := hD.comp_hasDerivAt t ((hasDerivAt_const t s).prodMk (hasDerivAt_id t))
  have htwo : (2 : ℕ∞ω) ≤ ∞ := WithTop.coe_le_coe.mpr (le_top : (2 : ℕ∞) ≤ ⊤)
  have hs := hF.isSymmSndFDerivAt (by simpa [minSmoothness] using htwo) (0, 1) (1, 0)
  simpa only [parameterPartial, mixedPartial, map_zero, zero_add, add_zero, hs, Function.comp_apply] using
    h.clm_apply (hasDerivAt_const t ((1 : ℝ), 0))

theorem hasDerivAt_gauss_pairing_local {N : ℕ}
    {g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    (hsym : ∀ y i j, g y i j = g y j i)
    {F : ℝ × ℝ → (Fin N → ℝ)} {s t C : ℝ} (hF : ContDiffAt ℝ ∞ F (s, t))
    (hg : ∀ i j, DifferentiableAt ℝ (fun y => g y i j) (F (s, t)))
    (hgisym : ∀ i j, gi (F (s, t)) i j = gi (F (s, t)) j i)
    (hinv : ∀ i j, ∑ k, gi (F (s, t)) i k * g (F (s, t)) j k = if i = j then 1 else 0)
    (hgeo : HasDerivAt (fun r => timePartial F (s, r))
      (geodesicAcceleration g gi (F (s, t)) (timePartial F (s, t))) t)
    (henergy : HasDerivAt
      (fun r => tensorEvaluation (g (F (r, t))) (timePartial F (r, t)) (timePartial F (r, t))) C s) :
    HasDerivAt (fun r => tensorEvaluation (g (F (s, r)))
      (timePartial F (s, r)) (parameterPartial F (s, r))) (C / 2) t := by
  have he := hasDerivAt_metric_pairing hg (hasDerivAt_parameter_slice_local hF)
    (hasDerivAt_parameter_timePartial_local hF) (hasDerivAt_parameter_timePartial_local hF)
  have heq := he.unique henergy
  have hp := hasDerivAt_metric_pairing hg (hasDerivAt_time_slice_local hF) hgeo
    (hasDerivAt_time_parameterPartial_local hF)
  rw [first_variation_identity hsym (F (s, t)) (timePartial F (s, t))
    (parameterPartial F (s, t)) (mixedPartial F (s, t)) hgisym hinv, heq] at hp
  exact hp

end BryantVerification.GeodesicVariation
