import BryantSymmetry.SpacetimeGradientLp
import DifferentialGeometry.Analysis.Sobolev.Euclidean.Embedding.Morrey.SmoothInequality

noncomputable section
set_option autoImplicit false
open MeasureTheory Set
open scoped ENNReal ContDiff
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 1000000
set_option backward.isDefEq.respectTransparency false
local notation "ST" => WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))

theorem spacetime_isometry_precomp_norm {F : Type*} [NormedAddCommGroup F] [NormedSpace ℝ F]
    (L : ST →L[ℝ] F) :
    ‖L.comp spacetimeEuclidean.symm.toLinearIsometry.toContinuousLinearMap‖ = ‖L‖ := by
  apply le_antisymm
  · simpa using L.opNorm_comp_le spacetimeEuclidean.symm.toLinearIsometry.toContinuousLinearMap
  · have he : (L.comp spacetimeEuclidean.symm.toLinearIsometry.toContinuousLinearMap).comp
        spacetimeEuclidean.toLinearIsometry.toContinuousLinearMap = L := by ext z; simp
    have hh := (L.comp spacetimeEuclidean.symm.toLinearIsometry.toContinuousLinearMap).opNorm_comp_le
      spacetimeEuclidean.toLinearIsometry.toContinuousLinearMap
    simpa only [he, LinearIsometry.norm_toContinuousLinearMap, mul_one] using hh

theorem spacetime_morrey_uniform {z₀ : ST} {R : ℝ} (hR : 0 < R) :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ {u : ST → ℝ}, ContDiff ℝ ∞ u →
      ∀ {x y : ST}, x ∈ Metric.ball z₀ (R/2) → y ∈ Metric.ball z₀ (R/2) →
      ‖u x-u y‖ ≤ C*(dist x y)^(1/3 : ℝ)*
        (eLpNorm (fun z => ‖fderiv ℝ u z‖) 6 (volume.restrict (Metric.ball z₀ R))).toReal := by
  obtain ⟨C,hC,h⟩ :=
    DifferentialGeometry.Analysis.Sobolev.EuclideanMorrey.smooth_morrey_pair_bound_uniform
      (d := 4) (p := 6) (x₀ := spacetimeEuclidean z₀) (by norm_num) hR
  refine ⟨C,hC,?_⟩
  intro u hu x y hx hy
  let v := u ∘ spacetimeEuclidean.symm
  have hv : ContDiff ℝ ∞ v := hu.comp spacetimeEuclidean.symm.toContinuousLinearEquiv.contDiff
  have hd (z : EuclideanSpace ℝ (Fin 4)) :
      fderiv ℝ v z = (fderiv ℝ u (spacetimeEuclidean.symm z)).comp
        spacetimeEuclidean.symm.toLinearIsometry.toContinuousLinearMap := by
    exact ((hu.differentiable (by simp)).differentiableAt.hasFDerivAt.comp z
      spacetimeEuclidean.symm.toLinearIsometry.toContinuousLinearMap.hasFDerivAt).fderiv
  have hn : (fun z => ‖fderiv ℝ v z‖) =
      (fun z => ‖fderiv ℝ u z‖) ∘ spacetimeEuclidean.symm := by
    ext z
    rw [hd,spacetime_isometry_precomp_norm]
    rfl
  have hm := spacetimeEuclidean.symm.measurePreserving.restrict_preimage
    (Metric.isOpen_ball.measurableSet (s := Metric.ball z₀ R))
  rw [spacetimeEuclidean.symm.preimage_ball] at hm
  have he := eLpNorm_comp_measurePreserving
    (((hu.continuous_fderiv (by simp)).norm.aestronglyMeasurable).restrict) hm
      (p := (6 : ℝ≥0∞))
  have hh := h hv (x := spacetimeEuclidean x) (y := spacetimeEuclidean y)
    (by simpa only [Metric.mem_ball,spacetimeEuclidean.dist_map] using hx)
    (by simpa only [Metric.mem_ball,spacetimeEuclidean.dist_map] using hy)
  rw [hn] at hh
  norm_num only [ENNReal.ofReal_ofNat, show (1-(4:ℝ)/6) = 1/3 by norm_num] at hh
  simp only [LinearIsometryEquiv.symm_symm] at he
  rw [he] at hh
  simpa only [v,Function.comp_apply,spacetimeEuclidean.symm_apply_apply,
    spacetimeEuclidean.dist_map] using hh

end BryantVerification.ParabolicLp
