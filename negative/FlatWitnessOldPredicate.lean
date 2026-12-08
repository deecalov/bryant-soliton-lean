import BryantVerification.BryantSolitonMetric
import BryantVerification.CovarianceWitness

/-!
# Positive control: flat space satisfies the old public predicate

This file is **not** part of the library.  It is compiled by
`scripts/run_negative_controls.py` with `expect: ok`, and documents the
weakness recorded by the audit of 4 September 2026: the predicate
`BryantCartesianSolitonMetric` (regularity at the tip, positivity, the
arclength gauge, positive definiteness, the soliton equation and the radial
length bound) is satisfied by Euclidean space `A ≡ 1`, `B ≡ 0`, `Fp ≡ 0`.
That is why the public object is `BryantSolitonData`, which keeps the profile
and non-flatness and rejects exactly this witness
(`flat_not_bryantSolitonData`).
-/

namespace BryantVerification
namespace NegativeControls

open CartesianChart ShearWitness

/-- The flat tangential coefficient. -/
def oneF : ℝ → ℝ := fun _ => 1

/-- The flat radial correction and the flat potential. -/
def zeroF : ℝ → ℝ := fun _ => 0

lemma gCart_flat (x : Fin 3 → ℝ) (i j : Fin 3) :
    gCart oneF zeroF x i j = if i = j then 1 else 0 := by
  simp [gCart, oneF, zeroF]

lemma christoffel_flat (z : Fin 3 → ℝ) (c a b : Fin 3) :
    christoffel (gCart oneF zeroF) (ginvCart oneF zeroF) z c a b = 0 := by
  unfold christoffel
  have hz : ∀ (i j k : Fin 3), pderiv i (fun y => gCart oneF zeroF y j k) z = 0 := by
    intro i j k
    exact pderiv_of_eq_const (if j = k then (1 : ℝ) else 0) (fun y => gCart_flat y j k)
  simp [hz]

lemma riemann_flat (z : Fin 3 → ℝ) (ρ σ μ ν : Fin 3) :
    riemann (gCart oneF zeroF) (ginvCart oneF zeroF) z ρ σ μ ν = 0 := by
  unfold riemann
  simp only [christoffel_flat, pderiv_const, mul_zero, sub_self,
    Finset.sum_const_zero, add_zero]

lemma ricci_flat (z : Fin 3 → ℝ) (σ ν : Fin 3) :
    ricci (gCart oneF zeroF) (ginvCart oneF zeroF) z σ ν = 0 := by
  unfold ricci
  simp [riemann_flat]

lemma hess_flat (z : Fin 3 → ℝ) (i j : Fin 3) :
    hess (gCart oneF zeroF) (ginvCart oneF zeroF) (fun y => zeroF (sq y)) z i j = 0 := by
  unfold hess
  simp [christoffel_flat, zeroF]

/-- **Flat space satisfies the old predicate.** -/
theorem flat_satisfies_old_predicate :
    BryantCartesianSolitonMetric 3 oneF zeroF zeroF := by
  have hApos : ∀ s, 0 < oneF s := fun _ => one_pos
  have hnorm : ∀ s, oneF s + s * zeroF s = 1 := fun s => by simp [oneF, zeroF]
  have hAc : Continuous oneF := by unfold oneF; exact continuous_const
  have hBc : Continuous zeroF := by unfold zeroF; exact continuous_const
  refine ⟨rfl, hApos, hnorm, fun x v hv => gCart_posdef hApos hnorm x v hv, ?_, ?_⟩
  · intro x σ ν
    rw [ricci_flat, hess_flat]
    norm_num
  · intro γ V a b hab hd hV
    exact curve_length_ge_radial_increment hApos hnorm hAc hBc hab hd hV

end NegativeControls
end BryantVerification
