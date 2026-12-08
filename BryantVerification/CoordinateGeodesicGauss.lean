import BryantVerification.CoordinateGeodesicVariation

/-! # Gauss' identity from a genuine geodesic variation

The first variation of energy is proved using the computed Levi-Civita
connection. The initial position is fixed and the initial velocity varies
affinely. No radial metric pairing is an input.
-/

namespace BryantVerification
namespace GeodesicVariation

open scoped ContDiff

variable {N : ℕ}

theorem gauss_of_geodesic_variation
    {g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    (hg : ∀ i j, ContDiff ℝ ∞ (fun x => g x i j))
    (hsym : ∀ y i j, g y i j = g y j i)
    (hgisym : ∀ y i j, gi y i j = gi y j i)
    (hinv : ∀ y i j, ∑ k, gi y i k * g y j k = if i = j then 1 else 0)
    (γ velocity : ℝ → ℝ → (Fin N → ℝ)) (variation mixed : ℝ → (Fin N → ℝ))
    (p v w : Fin N → ℝ)
    (hγ : ∀ s t, HasDerivAt (γ s) (velocity s t) t)
    (hv : ∀ s t, HasDerivAt (velocity s) (geodesicAcceleration g gi (γ s t) (velocity s t)) t)
    (hposition : ∀ s, γ s 0 = p)
    (hvelocity : ∀ s, velocity s 0 = v + s • w)
    (hvar : ∀ t, HasDerivAt (fun s => γ s t) (variation t) 0)
    (hmixed : ∀ t, HasDerivAt (fun s => velocity s t) (mixed t) 0)
    (hcommute : ∀ t, HasDerivAt variation (mixed t) t) :
    ∀ t, tensorEvaluation (g (γ 0 t)) (velocity 0 t) (variation t) =
      t * tensorEvaluation (g p) v w := by
  let C : ℝ := tensorEvaluation (g p) v w
  have henergy (s r) :
      HasDerivAt (fun t => tensorEvaluation (g (γ s t)) (velocity s t) (velocity s t)) 0 r :=
    hasDerivAt_geodesic_energy_zero hsym (hgisym _) (hinv _)
      (fun i j => (hg i j).differentiable (by simp) _) (hγ s r) (hv s r)
  have hconstant (s t) :
      tensorEvaluation (g (γ s t)) (velocity s t) (velocity s t) =
        tensorEvaluation (g p) (v + s • w) (v + s • w) := by
    have h := is_const_of_deriv_eq_zero (fun r => (henergy s r).differentiableAt)
      (fun r => (henergy s r).deriv) t 0
    simpa only [hposition, hvelocity] using h
  have hline : HasDerivAt (fun s : ℝ => v + s • w) w 0 := by
    simpa using ((hasDerivAt_id (0 : ℝ)).smul_const w).const_add v
  have hinit : HasDerivAt
      (fun s : ℝ => tensorEvaluation (g p) (v + s • w) (v + s • w)) (2 * C) 0 := by
    have h := hasDerivAt_metric_pairing
      (fun i j => (hg i j).differentiable (by simp) p)
      (hasDerivAt_const (0 : ℝ) p) hline hline
    convert! h using 1
    simp only [zero_smul, add_zero, metricDerivative, Pi.zero_apply, mul_zero,
      zero_mul, Finset.sum_const_zero, zero_add]
    rw [tensorEvaluation_symm (hsym p) w v]
    dsimp only [C]
    ring
  have henergyVariation (t) :
      metricDerivative g (γ 0 t) (variation t) (velocity 0 t) (velocity 0 t) +
        tensorEvaluation (g (γ 0 t)) (mixed t) (velocity 0 t) +
        tensorEvaluation (g (γ 0 t)) (velocity 0 t) (mixed t) = 2 * C := by
    have h := hasDerivAt_metric_pairing
      (fun i j => (hg i j).differentiable (by simp) _) (hvar t) (hmixed t) (hmixed t)
    have heq : (fun s => tensorEvaluation (g (γ s t)) (velocity s t) (velocity s t)) =
        (fun s => tensorEvaluation (g p) (v + s • w) (v + s • w)) :=
      funext (fun s => hconstant s t)
    rw [heq] at h
    exact h.unique hinit
  let H : ℝ → ℝ := fun t => tensorEvaluation (g (γ 0 t)) (velocity 0 t) (variation t)
  have hH (t) : HasDerivAt H C t := by
    have h := hasDerivAt_metric_pairing
      (fun i j => (hg i j).differentiable (by simp) _) (hγ 0 t) (hv 0 t) (hcommute t)
    convert! h using 1
    rw [first_variation_identity hsym (γ 0 t) (velocity 0 t) (variation t) (mixed t)
      (hgisym _) (hinv _), henergyVariation]
    ring
  have hvar0 : variation 0 = 0 := by
    have h := hvar 0
    have heq : (fun s => γ s 0) = (fun _ : ℝ => p) := funext hposition
    rw [heq] at h
    exact h.unique (hasDerivAt_const 0 p)
  have hH0 : H 0 = 0 := by simp [H, hvar0, tensorEvaluation]
  have hK (t) : HasDerivAt (fun r => H r - r * C) 0 t := by
    convert! (hH t).sub ((hasDerivAt_id t).mul_const C) using 1
    simp
  intro t
  have hc := is_const_of_deriv_eq_zero (fun r => (hK r).differentiableAt)
    (fun r => (hK r).deriv) t 0
  have heq : H t - t * C = 0 := by simpa only [hH0, zero_mul, sub_self] using hc
  change H t = t * C
  linarith

end GeodesicVariation
end BryantVerification
