import BryantVerification.CoordinateGeodesicMixed

/-! # Gauss' identity for a smooth normal endpoint map

The metric pairing is derived from the geodesic equation for the rays of
the map, with all variation jets computed from the map itself.
-/

namespace BryantVerification
namespace GeodesicVariation

open scoped ContDiff

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ}

theorem gauss_normal_map
    {g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    (hg : ∀ i j, ContDiff ℝ ∞ (fun x => g x i j))
    (hsym : ∀ y i j, g y i j = g y j i)
    (hgisym : ∀ y i j, gi y i j = gi y j i)
    (hinv : ∀ y i j, ∑ k, gi y i k * g y j k = if i = j then 1 else 0)
    {normal : (Fin N → ℝ) → (Fin N → ℝ)} (hn : ContDiff ℝ ∞ normal)
    (hrays : ∀ (x : Fin N → ℝ) (t : ℝ), HasDerivAt (fun r => fderiv ℝ normal (r • x) x)
      (geodesicAcceleration g gi (normal (t • x)) (fderiv ℝ normal (t • x) x)) t)
    (x w : Fin N → ℝ) :
    tensorEvaluation (g (normal x)) (fderiv ℝ normal x x) (fderiv ℝ normal x w) =
      tensorEvaluation (g (normal 0)) (fderiv ℝ normal 0 x) (fderiv ℝ normal 0 w) := by
  let F : ℝ × ℝ → (Fin N → ℝ) := fun q => normal (q.2 • (x + q.1 • w))
  have hF : ContDiff ℝ ∞ F := hn.comp
    (contDiff_snd.smul (contDiff_const.add (contDiff_fst.smul contDiff_const)))
  have htime (s t : ℝ) : timePartial F (s, t) =
      fderiv ℝ normal (t • (x + s • w)) (x + s • w) := by
    have hc := (hn.differentiable (by simp) (t • (x + s • w))).hasFDerivAt.comp_hasDerivAt t
      ((hasDerivAt_id t).smul_const (x + s • w))
    apply (hasDerivAt_time_slice hF s t).unique
    convert! hc using 1
    simp only [one_smul]
  have hparameter (t : ℝ) : parameterPartial F (0, t) =
      fderiv ℝ normal (t • x) (t • w) := by
    have hd : HasDerivAt (fun s : ℝ => t • (x + s • w)) (t • w) 0 := by
      convert! (((hasDerivAt_id (0 : ℝ)).smul_const w).const_add x).const_smul t using 1
      simp only [one_smul]
    have hc := (hn.differentiable (by simp) (t • (x + (0 : ℝ) • w))).hasFDerivAt.comp_hasDerivAt 0 hd
    have h := (hasDerivAt_parameter_slice hF 0 t).unique hc
    simpa only [zero_smul, add_zero] using h
  have hgeo (s t : ℝ) : HasDerivAt (fun r => timePartial F (s, r))
      (geodesicAcceleration g gi (F (s, t)) (timePartial F (s, t))) t := by
    simpa only [htime] using hrays (x + s • w) t
  have hpos (s : ℝ) : F (s, 0) = normal 0 := by simp [F]
  have hvel (s : ℝ) : timePartial F (s, 0) =
      fderiv ℝ normal 0 x + s • fderiv ℝ normal 0 w := by
    rw [htime, zero_smul, map_add, map_smul]
  have h := gauss_of_smooth_geodesic_variation hg hsym hgisym hinv hF (normal 0)
    (fderiv ℝ normal 0 x) (fderiv ℝ normal 0 w) hgeo hpos hvel 1
  simpa only [htime, hparameter, zero_smul, add_zero, one_smul, one_mul, F] using h

/-- The derivative at the tip is determined by initial velocities of the
normal geodesics, rather than supplied as a regularity certificate. -/
theorem normal_fderiv_zero_of_initial_velocities
    {normal : (Fin N → ℝ) → (Fin N → ℝ)} (hn : DifferentiableAt ℝ normal 0)
    (J : (Fin N → ℝ) →L[ℝ] (Fin N → ℝ))
    (hinitial : ∀ x, HasDerivAt (fun r : ℝ => normal (r • x)) (J x) 0) :
    fderiv ℝ normal 0 = J := by
  apply ContinuousLinearMap.ext
  intro x
  have h := (hn.hasFDerivAt.comp_hasDerivAt_of_eq 0
    ((hasDerivAt_id (0 : ℝ)).smul_const x) (by simp)).unique (hinitial x)
  simpa only [one_smul] using h

end GeodesicVariation
end BryantVerification
