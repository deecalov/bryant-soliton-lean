import BryantVerification.GeometricDirectUniqueness
import BryantVerification.GeometricSolitonHomothety

/-! # Direct homothety of two arbitrary-scale solitons -/

namespace BryantVerification

open Set CartesianChart
open scoped ENNReal ContDiff

set_option backward.isDefEq.respectTransparency false

namespace UnscaledGeometricSoliton

variable {N : ℕ} (c e : UnscaledGeometricSoliton N)

theorem normalize_smooth_representative (hc : HasSmoothRadialRepresentative c.A) :
    HasSmoothRadialRepresentative c.normalize.toCompetitor.A := by
  obtain ⟨A, hA, hpos, hEq⟩ := hc
  refine ⟨fun s => A (c.normalizationFactor ^ 2 * s),
    hA.comp (contDiff_const.mul contDiff_id), fun s => hpos _, ?_⟩
  intro s hs
  change 0 ≤ s at hs
  exact hEq (mul_nonneg (sq_nonneg _) hs)

/-- No existence witness or certified reference profile is used. -/
theorem direct_homothetic (hc : HasSmoothRadialRepresentative c.A)
    (he : HasSmoothRadialRepresentative e.A) :
    CartesianSolitonHomothetic N c.A c.B c.Fp e.A e.B e.Fp := by
  obtain ⟨hg, hpot⟩ := c.normalize.toCompetitor.direct_unique e.normalize.toCompetitor
    (c.normalize_smooth_representative hc) (e.normalize_smooth_representative he)
  change gCart (N := N) c.normalize.A c.normalize.B =
    gCart e.normalize.A e.normalize.B at hg
  let a := c.normalizationFactor / e.normalizationFactor
  have ha : 0 < a := div_pos c.normalizationFactor_pos e.normalizationFactor_pos
  have hmetric : gCart (N := N) (fun s => c.A (a ^ 2 * s))
      (fun s => a ^ 2 * c.B (a ^ 2 * s)) = gCart e.A e.B := by
    funext x
    have hc := congrFun (gCart_rescale (N := N) c.A c.B c.normalizationFactor)
      (e.normalizationFactor⁻¹ • x)
    have he := congrFun (gCart_rescale (N := N) e.A e.B e.normalizationFactor)
      (e.normalizationFactor⁻¹ • x)
    change gCart c.normalize.A c.normalize.B (e.normalizationFactor⁻¹ • x) = _ at hc
    change gCart e.normalize.A e.normalize.B (e.normalizationFactor⁻¹ • x) = _ at he
    have hcarg : c.normalizationFactor • (e.normalizationFactor⁻¹ • x) = a • x := by
      rw [smul_smul]
      rfl
    have hearg : e.normalizationFactor • (e.normalizationFactor⁻¹ • x) = x := by
      simp only [smul_smul, mul_inv_cancel₀ e.normalizationFactor_pos.ne', one_smul]
    rw [hcarg] at hc
    rw [hearg] at he
    have h := congrFun hg (e.normalizationFactor⁻¹ • x)
    rw [hc, he] at h
    exact (congrFun (gCart_rescale (N := N) c.A c.B a) x).trans h
  refine ⟨a, ha, dilation_bijective ha.ne', ?_, ?_, c.Fp 0 - e.Fp 0, ?_⟩
  · intro x v w
    have h := gCLM_dilation c.A c.B a x v w
    simpa only [gCLM_apply, hmetric] using h
  · intro x y
    have h := cartPathInf_dilation c.A c.B ha x y
    rw [cartPathInf_eq_of_metric hmetric] at h
    exact h
  · intro x
    let z := e.normalizationFactor⁻¹ • x
    have hp := hpot (sq z) (sq_nonneg' z)
    change c.normalize.Fp (sq z) - e.normalize.Fp (sq z) =
      c.normalize.Fp 0 - e.normalize.Fp 0 at hp
    rw [c.normalize_potential, e.normalize_potential,
      c.normalize_potential, e.normalize_potential, mul_zero, mul_zero] at hp
    have hcarg : c.normalizationFactor • z = a • x := by
      dsimp only [z, a]
      rw [smul_smul]
      rfl
    have hearg : e.normalizationFactor • z = x := by
      simp only [z, smul_smul, mul_inv_cancel₀ e.normalizationFactor_pos.ne', one_smul]
    rw [← sq_smul, ← sq_smul, hcarg, hearg] at hp
    linarith

end UnscaledGeometricSoliton
end BryantVerification
