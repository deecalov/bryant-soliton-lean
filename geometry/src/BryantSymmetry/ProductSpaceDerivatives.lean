import BryantSymmetry.TemporalCutoff

noncomputable section
open MeasureTheory
open scoped ContDiff
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean
set_option maxHeartbeats 1200000
set_option backward.isDefEq.respectTransparency false
variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]

def heatFstMap : WithLp 2 (ℝ × V) →L[ℝ] ℝ :=
  (ContinuousLinearMap.fst ℝ ℝ V).comp (WithLp.prodContinuousLinearEquiv 2 ℝ ℝ V).toContinuousLinearMap

def heatSndMap : WithLp 2 (ℝ × V) →L[ℝ] V :=
  (ContinuousLinearMap.snd ℝ ℝ V).comp (WithLp.prodContinuousLinearEquiv 2 ℝ ℝ V).toContinuousLinearMap

theorem splitProduct_hasFDeriv (T : ℝ → ℝ) (φ : V → ℝ) (z : WithLp 2 (ℝ × V))
    (hT : DifferentiableAt ℝ T z.fst) (hφ : DifferentiableAt ℝ φ z.snd) :
    HasFDerivAt (fun q : WithLp 2 (ℝ × V) => T q.fst * φ q.snd)
      (T z.fst • ((fderiv ℝ φ z.snd).comp heatSndMap) +
        φ z.snd • (deriv T z.fst • heatFstMap)) z := by
  have ht := hT.hasDerivAt.comp_hasFDerivAt z (heatFstMap (V := V)).hasFDerivAt
  have hx := hφ.hasFDerivAt.comp z (heatSndMap (V := V)).hasFDerivAt
  exact ht.mul hx

theorem splitProduct_time (T : ℝ → ℝ) (φ : V → ℝ) (z : WithLp 2 (ℝ × V))
    (hT : DifferentiableAt ℝ T z.fst) (hφ : DifferentiableAt ℝ φ z.snd) :
    fderiv ℝ (fun q : WithLp 2 (ℝ × V) => T q.fst * φ q.snd) z heatTimeDirection =
      deriv T z.fst * φ z.snd := by
  rw [(splitProduct_hasFDeriv T φ z hT hφ).fderiv]
  change T z.fst * (fderiv ℝ φ z.snd) 0 + φ z.snd * (deriv T z.fst * 1) = _
  rw [map_zero]
  ring

theorem splitProduct_space (T : ℝ → ℝ) (φ : V → ℝ) (z : WithLp 2 (ℝ × V)) (v : V)
    (hT : DifferentiableAt ℝ T z.fst) (hφ : DifferentiableAt ℝ φ z.snd) :
    fderiv ℝ (fun q : WithLp 2 (ℝ × V) => T q.fst * φ q.snd) z (heatSpaceDirection v) =
      T z.fst * fderiv ℝ φ z.snd v := by
  rw [(splitProduct_hasFDeriv T φ z hT hφ).fderiv]
  change T z.fst * (fderiv ℝ φ z.snd) v + φ z.snd * (deriv T z.fst * 0) = _
  simp only [mul_zero, add_zero]

theorem splitProduct_space_second (T : ℝ → ℝ) (φ : V → ℝ) (z : WithLp 2 (ℝ × V)) (v w : V)
    (hT : ContDiff ℝ ∞ T) (hφ : ContDiff ℝ ∞ φ) :
    fderiv ℝ (fun p : WithLp 2 (ℝ × V) =>
      fderiv ℝ (fun q : WithLp 2 (ℝ × V) => T q.fst * φ q.snd) p (heatSpaceDirection w)) z (heatSpaceDirection v) =
      T z.fst * fderiv ℝ (fun y => fderiv ℝ φ y w) z.snd v := by
  have he : (fun p : WithLp 2 (ℝ × V) =>
      fderiv ℝ (fun q : WithLp 2 (ℝ × V) => T q.fst * φ q.snd) p (heatSpaceDirection w)) =
      (fun p : WithLp 2 (ℝ × V) => T p.fst * fderiv ℝ φ p.snd w) := by
    funext p
    exact splitProduct_space T φ p w (hT.differentiable (by simp) _) (hφ.differentiable (by simp) _)
  rw [he]
  apply splitProduct_space T (fun y => fderiv ℝ φ y w) z v (hT.differentiable (by simp) _)
  exact ((hφ.fderiv_right (m := ∞) (by simp)).differentiable (by simp) _).clm_apply (differentiableAt_const _)

end BryantVerification.ParabolicLp
