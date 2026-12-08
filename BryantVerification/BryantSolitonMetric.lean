import BryantVerification.ReconstructionCapstone
import BryantVerification.CartesianComplete

/-!
# The public statement: a Bryant soliton metric on `ℝⁿ`

One predicate collecting everything the reconstruction delivers about the
metric it builds, and one theorem producing it for each certified dimension.

`BryantCartesianSolitonMetric N A B Fp` says that `g = A(|x|²)δ + B(|x|²)xxᵀ`
is regular at the tip, positive definite, in arclength gauge, solves the
steady gradient Ricci soliton equation with potential `Fp(|x|²)` at every
point of `ℝⁿ`, and that its radial coordinate measures length, so that a
curve running out to infinity has infinite length.

The last clause is the form of completeness available inside the coordinate
frame; the topological statement (convergence of Cauchy sequences for the
Riemannian distance) is proved separately in `CartesianDistance`
(`cartPathInf_complete`) and is not yet part of this predicate.  Nor does the
predicate retain the link to the Bryant profile `h, p` or non-flatness, so it
is also satisfied by flat space; the statement that pins the object down is
`BryantSolitonData` in `BryantSolitonComplete`.
-/

namespace BryantVerification

open Set CartesianChart

/-- Everything the reconstruction proves about the metric it builds. -/
def BryantCartesianSolitonMetric (N : ℕ) (A B Fp : ℝ → ℝ) : Prop :=
  A 0 = 1 ∧
  (∀ s, 0 < A s) ∧
  (∀ s, A s + s * B s = 1) ∧
  (∀ x v : Fin N → ℝ, v ≠ 0 → 0 < ∑ i, ∑ j, gCart A B x i j * v i * v j) ∧
  (∀ (x : Fin N → ℝ) (σ ν : Fin N),
    ricci (gCart A B) (ginvCart A B) x σ ν
      + hess (gCart A B) (ginvCart A B) (fun y => Fp (CartesianChart.sq y)) x σ ν = 0) ∧
  (∀ (γ V : ℝ → (Fin N → ℝ)) (a b : ℝ), a ≤ b →
    (∀ t ∈ Icc a b, ∀ i, HasDerivAt (fun u => γ u i) (V t i) t) →
    (∀ i, ContinuousOn (fun t => V t i) (Icc a b)) →
    Real.sqrt (CartesianChart.sq (γ b)) - Real.sqrt (CartesianChart.sq (γ a))
      ≤ ∫ t in a..b,
          Real.sqrt (∑ i, ∑ j, gCart A B (γ t) i j * V t i * V t j))

/-- **The metric exists for every certified dimension.** -/
theorem exists_bryantCartesianSolitonMetric {N : ℕ} (z : Fin N)
    (hN : SupportedBryantDimension (N : ℝ)) :
    ∃ A B Fp : ℝ → ℝ, BryantCartesianSolitonMetric N A B Fp := by
  obtain ⟨A, B, Fp, hA0, hApos, hAc, hBc, hnorm, hposdef, heq⟩ :=
    exists_bryantCartesianSoliton z hN
  exact ⟨A, B, Fp, hA0, hApos, hnorm, hposdef, heq,
    fun γ V a b hab hd hV =>
      curve_length_ge_radial_increment hApos hnorm hAc hBc hab hd hV⟩

theorem bryantCartesianSolitonMetric_dim3 :
    ∃ A B Fp : ℝ → ℝ, BryantCartesianSolitonMetric 3 A B Fp :=
  exists_bryantCartesianSolitonMetric ⟨0, by norm_num⟩ (Or.inl (by norm_num))

theorem bryantCartesianSolitonMetric_dim4 :
    ∃ A B Fp : ℝ → ℝ, BryantCartesianSolitonMetric 4 A B Fp :=
  exists_bryantCartesianSolitonMetric ⟨0, by norm_num⟩ (Or.inr (Or.inl (by norm_num)))

theorem bryantCartesianSolitonMetric_dim5 :
    ∃ A B Fp : ℝ → ℝ, BryantCartesianSolitonMetric 5 A B Fp :=
  exists_bryantCartesianSolitonMetric ⟨0, by norm_num⟩
    (Or.inr (Or.inr (Or.inl (by norm_num))))

theorem bryantCartesianSolitonMetric_dim6 :
    ∃ A B Fp : ℝ → ℝ, BryantCartesianSolitonMetric 6 A B Fp :=
  exists_bryantCartesianSolitonMetric ⟨0, by norm_num⟩
    (Or.inr (Or.inr (Or.inr (by norm_num))))

end BryantVerification
