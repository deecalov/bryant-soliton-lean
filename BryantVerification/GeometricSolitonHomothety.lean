import BryantVerification.GeometricSolitonNormalize
import BryantVerification.CartesianDilationDistance

/-! # Geometric uniqueness up to positive homothety

Both the coordinate dilation and its effect on lengths are explicit.  The
potential is composed with the same map and retains its additive constant.
-/

namespace BryantVerification

open CartesianChart
open scoped ENNReal

/-- A genuine homothety of the coordinate metrics and their path distances. -/
def CartesianSolitonHomothetic (N : ℕ) (A B Fp C D Gp : ℝ → ℝ) : Prop :=
  ∃ a : ℝ, 0 < a ∧ Function.Bijective (fun x : Fin N → ℝ => a • x) ∧
    (∀ x v w : Fin N → ℝ,
      gCLM A B (a • x) (a • v) (a • w) = a ^ 2 * gCLM C D x v w) ∧
    (∀ x y : Fin N → ℝ,
      cartPathInf A B (a • x) (a • y) = ENNReal.ofReal a * cartPathInf C D x y) ∧
    ∃ k : ℝ, ∀ x : Fin N → ℝ, Fp (sq (a • x)) = Gp (sq x) + k

namespace UnscaledGeometricSoliton

variable {N : ℕ} (c : UnscaledGeometricSoliton N)

theorem model_metric_eq (d : BryantSolitonData N) :
    (fun x => gCart (N := N) c.A c.B (c.normalizationFactor • x)) = gCart d.A d.B := by
  have h := (c.normalize.unique d).1
  have he : gCart (N := N) c.normalize.A c.normalize.B =
      fun x => gCart c.A c.B (c.normalizationFactor • x) :=
    gCart_rescale c.A c.B c.normalizationFactor
  exact he.symm.trans h

theorem model_metric_form (d : BryantSolitonData N) (x v w : Fin N → ℝ) :
    gCLM c.A c.B (c.normalizationFactor • x)
        (c.normalizationFactor • v) (c.normalizationFactor • w) =
      c.normalizationFactor ^ 2 * gCLM d.A d.B x v w := by
  have h := gCLM_dilation c.A c.B c.normalizationFactor x v w
  change gCLM c.A c.B (c.normalizationFactor • x)
      (c.normalizationFactor • v) (c.normalizationFactor • w) =
    c.normalizationFactor ^ 2 * gCLM c.normalize.A c.normalize.B x v w at h
  have hg := (c.normalize.unique d).1
  simpa only [gCLM_apply, hg] using h

theorem model_distance (d : BryantSolitonData N) (x y : Fin N → ℝ) :
    cartPathInf c.A c.B (c.normalizationFactor • x) (c.normalizationFactor • y) =
      ENNReal.ofReal c.normalizationFactor * cartPathInf d.A d.B x y := by
  have h := cartPathInf_dilation c.A c.B c.normalizationFactor_pos x y
  change cartPathInf c.A c.B (c.normalizationFactor • x) (c.normalizationFactor • y) =
    ENNReal.ofReal c.normalizationFactor * cartPathInf c.normalize.A c.normalize.B x y at h
  rw [(c.normalize.unique d).2.1] at h
  exact h

theorem model_potential (d : BryantSolitonData N) (x : Fin N → ℝ) :
    c.Fp (sq (c.normalizationFactor • x)) =
      d.Fp (sq x) + (c.Fp 0 - d.Fp 0) := by
  have h := c.normalize.toCompetitor.potential_sub_eq d (sq_nonneg' x)
  change c.normalize.Fp (sq x) - d.Fp (sq x) = c.normalize.Fp 0 - d.Fp 0 at h
  rw [c.normalize_potential, c.normalize_potential, mul_zero] at h
  rw [sq_smul]
  linarith

/-- No magnitude of the tip slope is prescribed for the competitor. -/
theorem homothetic_model (d : BryantSolitonData N) :
    CartesianSolitonHomothetic N c.A c.B c.Fp d.A d.B d.Fp := by
  refine ⟨c.normalizationFactor, c.normalizationFactor_pos,
    dilation_bijective c.normalizationFactor_pos.ne', c.model_metric_form d,
    c.model_distance d, c.Fp 0 - d.Fp 0, c.model_potential d⟩

theorem comparison_metric (e : UnscaledGeometricSoliton N) (d : BryantSolitonData N) :
    gCart (N := N)
      (fun s => c.A ((c.normalizationFactor / e.normalizationFactor) ^ 2 * s))
      (fun s => (c.normalizationFactor / e.normalizationFactor) ^ 2 *
        c.B ((c.normalizationFactor / e.normalizationFactor) ^ 2 * s)) = gCart e.A e.B := by
  let a := c.normalizationFactor / e.normalizationFactor
  funext x
  have hc := congrFun (c.model_metric_eq d) (e.normalizationFactor⁻¹ • x)
  have he := congrFun (e.model_metric_eq d) (e.normalizationFactor⁻¹ • x)
  have hcarg : c.normalizationFactor • (e.normalizationFactor⁻¹ • x) = a • x := by
    rw [smul_smul]
    rfl
  have hearg : e.normalizationFactor • (e.normalizationFactor⁻¹ • x) = x := by
    simp only [smul_smul, mul_inv_cancel₀ e.normalizationFactor_pos.ne', one_smul]
  rw [hcarg] at hc
  rw [hearg] at he
  exact (congrFun (gCart_rescale (N := N) c.A c.B a) x).trans (hc.trans he.symm)

/-- Pairwise uniqueness of arbitrary negative-tip competitors, once a certified
model in the dimension is available. -/
theorem homothetic (e : UnscaledGeometricSoliton N) (d : BryantSolitonData N) :
    CartesianSolitonHomothetic N c.A c.B c.Fp e.A e.B e.Fp := by
  let a := c.normalizationFactor / e.normalizationFactor
  have ha : 0 < a := div_pos c.normalizationFactor_pos e.normalizationFactor_pos
  have hg := c.comparison_metric e d
  change gCart (N := N) (fun s => c.A (a ^ 2 * s))
    (fun s => a ^ 2 * c.B (a ^ 2 * s)) = gCart e.A e.B at hg
  refine ⟨a, ha, dilation_bijective ha.ne', ?_, ?_, c.Fp 0 - e.Fp 0, ?_⟩
  · intro x v w
    have h := gCLM_dilation c.A c.B a x v w
    simpa only [gCLM_apply, hg] using h
  · intro x y
    have h := cartPathInf_dilation c.A c.B ha x y
    rw [cartPathInf_eq_of_metric hg] at h
    exact h
  · intro x
    let z := e.normalizationFactor⁻¹ • x
    have hc := c.model_potential d z
    have he := e.model_potential d z
    have hcarg : c.normalizationFactor • z = a • x := by
      dsimp only [z, a]
      rw [smul_smul]
      rfl
    have hearg : e.normalizationFactor • z = x := by
      simp only [z, smul_smul, mul_inv_cancel₀ e.normalizationFactor_pos.ne', one_smul]
    rw [hcarg] at hc
    rw [hearg] at he
    linarith

end UnscaledGeometricSoliton

theorem exists_unscaledGeometricSoliton {N : ℕ} (hN : SupportedBryantDimension (N : ℝ)) :
    Nonempty (UnscaledGeometricSoliton N) := by
  obtain ⟨c⟩ := exists_regularGeometricSoliton hN
  exact ⟨UnscaledGeometricSoliton.ofNormalized c⟩

/-- Every negative tip slope occurs: no fixed numerical normalization is hidden
in the new input class. -/
theorem exists_unscaledGeometricSoliton_tip {N : ℕ}
    (hN : SupportedBryantDimension (N : ℝ)) {t : ℝ} (ht : t < 0) :
    ∃ c : UnscaledGeometricSoliton N, 3 * c.A1 0 = t := by
  obtain ⟨c⟩ := exists_regularGeometricSoliton hN
  let e := UnscaledGeometricSoliton.ofNormalized c
  have hn := normalizedTipSlope_neg e.dimension_real
  have hr : 0 < t / normalizedTipSlope (N : ℝ) := div_pos_of_neg_of_neg ht hn
  let a := Real.sqrt (t / normalizedTipSlope (N : ℝ))
  have ha : 0 < a := Real.sqrt_pos.mpr hr
  refine ⟨e.rescale a ha, ?_⟩
  rw [e.rescale_tip_slope]
  change a ^ 2 * (3 * c.A1 0) = t
  rw [c.scale, Real.sq_sqrt hr.le, div_mul_cancel₀ _ hn.ne]

theorem unscaledGeometricSoliton_unique {N : ℕ}
    (hN : SupportedBryantDimension (N : ℝ)) (c e : UnscaledGeometricSoliton N) :
    CartesianSolitonHomothetic N c.A c.B c.Fp e.A e.B e.Fp := by
  let z : Fin N := ⟨0, by have hn := c.dimension; omega⟩
  obtain ⟨d⟩ := exists_bryantSolitonData z hN
  exact c.homothetic e d

end BryantVerification
