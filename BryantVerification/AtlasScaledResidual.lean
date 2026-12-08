import BryantVerification.AtlasShadowing

/-!
# The residual scaling used by the frozen MPFI atlas

The C++ evaluator does not export `familyResidual` itself.  In all three
charts it exports the dimensionless scaled residual

`S = (ξ + 1)² / (n - 2) * familyResidual n ξ h p q`.

In the tail chart the evaluator first writes the equation in `z = 1 / ξ`,
but direct algebra gives the same quantity.  This module records the exact
conversion and the resulting, substantially sharper, phase-defect bound.
The spline evaluator still has to prove that its residual observable equals
`atlasScaledResidual`; no numerical semantics are hidden here.
-/

namespace BryantVerification

open Set

/-- Exact residual normalization emitted by the frozen atlas evaluator. -/
noncomputable def atlasScaledResidual
    (n ξ h p q : ℝ) : ℝ :=
  (ξ + 1) ^ 2 / (n - 2) * familyResidual n ξ h p q

/-- The polynomial `F` evaluated by the C++ tail chart before multiplying by
`(1+z)²/(n-2)`.  Naming it here makes the `z = 1/ξ` semantics an exact
Lean statement instead of a comment about the external evaluator. -/
noncomputable def atlasTailResidualPolynomial
    (n z H Hz Hzz : ℝ) : ℝ :=
  2 * z ^ 2 * H * Hzz + 6 * z * H * Hz + (5 - n) * H ^ 2 -
    ((n - 2) * Hz + z ^ 2 * Hz ^ 2)

/-- Exact tail substitution used by `tail_state` and `outputs` in the C++
evaluator.  In particular the unscaled Bryant residual becomes `z² * F`,
so the exported observable is `(1+z)²/(n-2) * F`. -/
theorem atlasScaledResidual_tailState
    {n z H Hz Hzz : ℝ} (hn : n ≠ 2) (hz : z ≠ 0) :
    atlasScaledResidual n (1 / z) (z * H)
        (-z ^ 2 * (H + z * Hz))
        (2 * z ^ 3 * H + 4 * z ^ 4 * Hz + z ^ 5 * Hzz) =
      (1 + z) ^ 2 / (n - 2) *
        atlasTailResidualPolynomial n z H Hz Hzz := by
  have hm : n - 2 ≠ 0 := sub_ne_zero.mpr hn
  unfold atlasScaledResidual atlasTailResidualPolynomial familyResidual
  field_simp [hm, hz]
  ring

/-- Undo the atlas normalization away from `n = 2` and `ξ = -1`. -/
theorem familyResidual_eq_scale_mul_atlasScaledResidual
    {n ξ h p q : ℝ} (hn2 : n ≠ 2) (hξm1 : ξ ≠ -1) :
    familyResidual n ξ h p q =
      (n - 2) / (ξ + 1) ^ 2 * atlasScaledResidual n ξ h p q := by
  have hm : n - 2 ≠ 0 := sub_ne_zero.mpr hn2
  have hxp : ξ + 1 ≠ 0 := by
    intro hzero
    apply hξm1
    linarith
  unfold atlasScaledResidual
  field_simp [hm, hxp]

/-- A scaled-residual enclosure implies an enclosure for the polynomial
residual.  The displayed right-hand side uses only lower bounds on `ξ` and
the exact dimension parameter. -/
theorem abs_familyResidual_le_of_atlasScaledResidual_bound
    {n ξ h p q ξLower scaledRadius : ℝ}
    (hn : 3 ≤ n) (hξLower : 0 < ξLower) (hξ : ξLower ≤ ξ)
    (hscaledRadius : 0 ≤ scaledRadius)
    (hscaled : |atlasScaledResidual n ξ h p q| ≤ scaledRadius) :
    |familyResidual n ξ h p q| ≤
      (n - 2) * scaledRadius / (ξLower + 1) ^ 2 := by
  have hm : 0 < n - 2 := by linarith
  have hξpos : 0 < ξ := hξLower.trans_le hξ
  have hξm1 : ξ ≠ -1 := by linarith
  have hn2 : n ≠ 2 := by linarith
  have hden : 0 < (ξ + 1) ^ 2 := sq_pos_of_ne_zero (by linarith)
  have hdenLower : 0 < (ξLower + 1) ^ 2 := sq_pos_of_ne_zero (by linarith)
  have hden_mono : (ξLower + 1) ^ 2 ≤ (ξ + 1) ^ 2 := by
    nlinarith
  have hfactor_nonneg : 0 ≤ (n - 2) / (ξ + 1) ^ 2 := by positivity
  have hfactor :
      (n - 2) / (ξ + 1) ^ 2 ≤
        (n - 2) / (ξLower + 1) ^ 2 := by
    exact div_le_div_of_nonneg_left hm.le hdenLower hden_mono
  rw [familyResidual_eq_scale_mul_atlasScaledResidual hn2 hξm1,
    abs_mul, abs_of_nonneg hfactor_nonneg]
  calc
    (n - 2) / (ξ + 1) ^ 2 *
        |atlasScaledResidual n ξ h p q| ≤
        (n - 2) / (ξ + 1) ^ 2 * scaledRadius :=
      mul_le_mul_of_nonneg_left hscaled hfactor_nonneg
    _ ≤ (n - 2) / (ξLower + 1) ^ 2 * scaledRadius :=
      mul_le_mul_of_nonneg_right hfactor hscaledRadius
    _ = (n - 2) * scaledRadius / (ξLower + 1) ^ 2 := by ring

/-- Phase-defect radius obtained from a scaled atlas residual. -/
noncomputable def scaledResidualDefectRadius
    (n ξLower hLower scaledRadius : ℝ) : ℝ :=
  ((n - 2) * scaledRadius / (ξLower + 1) ^ 2) /
    (2 * ξLower ^ 2 * hLower)

theorem scaledResidualDefectRadius_nonneg
    {n ξLower hLower scaledRadius : ℝ}
    (hn : 3 ≤ n) (hξLower : 0 < ξLower) (hhLower : 0 < hLower)
  (hscaledRadius : 0 ≤ scaledRadius) :
    0 ≤ scaledResidualDefectRadius n ξLower hLower scaledRadius := by
  unfold scaledResidualDefectRadius
  have hm : 0 ≤ n - 2 := by linarith
  positivity

/-- Correct residual-to-defect conversion for the quantity exported by the
MPFI/C++ pipeline. -/
theorem scalarApproxBryant_defect_le_of_scaledResidual_bound
    {n ξ h p q ξLower hLower scaledRadius : ℝ}
    (hn : 3 ≤ n)
    (hξLower : 0 < ξLower) (hξ : ξLower ≤ ξ)
    (hhLower : 0 < hLower) (hh : hLower ≤ h)
    (hscaledRadius : 0 ≤ scaledRadius)
    (hscaled : |atlasScaledResidual n ξ h p q| ≤ scaledRadius) :
    dist (1, p, q)
        (bryantVectorField n (ξ, h, p)) ≤
      scaledResidualDefectRadius n ξLower hLower scaledRadius := by
  apply scalarApproxBryant_defect_le_of_residual_bound
    hξLower hξ hhLower hh
  exact abs_familyResidual_le_of_atlasScaledResidual_bound
    hn hξLower hξ hscaledRadius hscaled

/-- Differential semantics for the *actual scaled* residual observable of
the frozen atlas. -/
structure FrozenAtlasScaledDifferentialWitness
    (n : ℝ) (D : Set ℝ) (atlas : FrozenAtlas)
    (point : ℝ → FrozenAtlasPoint) where
  hXiXi : ℝ → ℝ
  hasDeriv_h : ∀ ξ ∈ D,
    HasDerivWithinAt (fun t => atlas.observables.h (point t))
      (atlas.observables.hXi (point ξ)) D ξ
  hasDeriv_hXi : ∀ ξ ∈ D,
    HasDerivWithinAt (fun t => atlas.observables.hXi (point t))
      (hXiXi ξ) D ξ
  scaled_residual_semantics : ∀ ξ ∈ D,
    atlas.observables.residual (point ξ) =
      atlasScaledResidual n ξ (atlas.observables.h (point ξ))
        (atlas.observables.hXi (point ξ)) (hXiXi ξ)

namespace FrozenAtlasScaledDifferentialWitness

def phase {n : ℝ} {D : Set ℝ} {atlas : FrozenAtlas}
    {point : ℝ → FrozenAtlasPoint}
    (_w : FrozenAtlasScaledDifferentialWitness n D atlas point) :
    ℝ → BryantPhaseSpace :=
  fun ξ => (ξ, atlas.observables.h (point ξ), atlas.observables.hXi (point ξ))

def velocity {n : ℝ} {D : Set ℝ} {atlas : FrozenAtlas}
    {point : ℝ → FrozenAtlasPoint}
    (w : FrozenAtlasScaledDifferentialWitness n D atlas point) :
    ℝ → BryantPhaseSpace :=
  fun ξ => (1, atlas.observables.hXi (point ξ), w.hXiXi ξ)

theorem phase_hasDerivWithinAt
    {n : ℝ} {D : Set ℝ} {atlas : FrozenAtlas}
    {point : ℝ → FrozenAtlasPoint}
    (w : FrozenAtlasScaledDifferentialWitness n D atlas point)
    {ξ : ℝ} (hξ : ξ ∈ D) :
    HasDerivWithinAt w.phase (w.velocity ξ) D ξ := by
  exact (hasDerivAt_id ξ).hasDerivWithinAt.prodMk
    ((w.hasDeriv_h ξ hξ).prodMk (w.hasDeriv_hXi ξ hξ))

/-- A row-wise bound on the exported scaled residual now gives the correct
ODE defect, including the extra `(ξLower + 1)⁻²` factor. -/
theorem phase_defect_le_of_scaledResidual_bound
    {n ξLower hLower scaledRadius : ℝ} {D : Set ℝ}
    {atlas : FrozenAtlas} {point : ℝ → FrozenAtlasPoint}
    (w : FrozenAtlasScaledDifferentialWitness n D atlas point)
    (hn : 3 ≤ n)
    (hξLower : 0 < ξLower)
    (hDLower : ∀ ξ ∈ D, ξLower ≤ ξ)
    (hhLower : 0 < hLower)
    (hatlasLower : ∀ ξ ∈ D, hLower ≤ atlas.observables.h (point ξ))
    (hscaledRadius : 0 ≤ scaledRadius)
    (hresidual : ∀ ξ ∈ D,
      |atlas.observables.residual (point ξ)| ≤ scaledRadius) :
    ∀ ξ ∈ D,
      dist (w.velocity ξ) (bryantVectorField n (w.phase ξ)) ≤
        scaledResidualDefectRadius n ξLower hLower scaledRadius := by
  intro ξ hξ
  apply scalarApproxBryant_defect_le_of_scaledResidual_bound
    hn hξLower (hDLower ξ hξ) hhLower (hatlasLower ξ hξ)
    hscaledRadius
  rw [← w.scaled_residual_semantics ξ hξ]
  exact hresidual ξ hξ

end FrozenAtlasScaledDifferentialWitness

end BryantVerification
