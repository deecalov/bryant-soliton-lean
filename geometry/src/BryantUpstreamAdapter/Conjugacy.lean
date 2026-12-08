import BryantUpstreamAdapter.Basis
import BryantVerification.Covariance
import DifferentialGeometry.Geometry.Metric.Pullback.Cross
import DifferentialGeometry.Geometry.Metric.Coordinates.ChartGram
import DifferentialGeometry.Tensor.Coordinates.PartialDerivative

noncomputable section
open Bundle Manifold
open scoped Manifold ContDiff

namespace BryantVerification.UpstreamAdapter

open DifferentialGeometry
open DifferentialGeometry.Tensor.Coordinates
open DifferentialGeometry.Geometry.Operator

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ}

abbrev model (N : ℕ) := 𝓘(ℝ, Model N)

theorem upstreamBasis_apply (i : Fin N) :
    upstreamBasis N i = chartModelBasis (Model N) (modelIndexEquiv N i) := by
  simp [upstreamBasis]

theorem basisDiffeomorph_mfderiv (x v : Model N) :
    mfderiv (model N) (model N) (basisDiffeomorph N) x v = basisConjugacy N v := by
  change mfderiv (model N) (model N) (basisConjugacy N) x v = _
  rw [mfderiv_eq_fderiv, (basisConjugacy N).hasFDerivAt.fderiv]
  rfl

theorem basisDiffeomorph_symm_mfderiv (x v : Model N) :
    mfderiv (model N) (model N) (basisDiffeomorph N).symm x v =
      (basisConjugacy N).symm v := by
  change mfderiv (model N) (model N) (basisConjugacy N).symm x v = _
  rw [mfderiv_eq_fderiv, (basisConjugacy N).symm.hasFDerivAt.fderiv]
  rfl

def coordinateMetric (g : SmoothRiemannianMetric (model N) (Model N))
    (x : Model N) : Matrix (Fin N) (Fin N) ℝ :=
  fun i j => g.inner x (Pi.single i 1) (Pi.single j 1)

def conjugatedMetric (g : SmoothRiemannianMetric (model N) (Model N)) :
    SmoothRiemannianMetric (model N) (Model N) :=
  DifferentialGeometry.Diffeomorph.pullbackMetricCross g (basisDiffeomorph N).symm

theorem conjugatedMetric_inner
    (g : SmoothRiemannianMetric (model N) (Model N)) (x v w : Model N) :
    (conjugatedMetric g).inner (basisConjugacy N x)
      (basisConjugacy N v) (basisConjugacy N w) = g.inner x v w := by
  rw [conjugatedMetric, DifferentialGeometry.Diffeomorph.pullbackMetricCross_inner,
    basisDiffeomorph_symm_mfderiv, basisDiffeomorph_symm_mfderiv]
  change g.inner ((basisConjugacy N).symm (basisConjugacy N x))
    ((basisConjugacy N).symm (basisConjugacy N v))
    ((basisConjugacy N).symm (basisConjugacy N w)) = _
  rw [(basisConjugacy N).symm_apply_apply v, (basisConjugacy N).symm_apply_apply w]
  exact congrArg (fun z : Model N => g.inner z v w)
    ((basisConjugacy N).symm_apply_apply x)

theorem model_chartBasisVec (a x : Model N) (i : Fin (Module.finrank ℝ (Model N))) :
    chartBasisVecFiber (I := model N) a i x = chartModelBasis (Model N) i := by
  simp [chartBasisVecFiber, model]
  rfl

theorem conjugated_chartGram
    (g : SmoothRiemannianMetric (model N) (Model N)) (a x : Model N) (i j : Fin N) :
    chartGramOnE (conjugatedMetric g) a (modelIndexEquiv N i) (modelIndexEquiv N j)
      (basisConjugacy N x) = coordinateMetric g x i j := by
  simp only [chartGramOnE_def, chartGramMatrix_apply, model_chartBasisVec]
  change (conjugatedMetric g).inner (basisConjugacy N x)
    (chartModelBasis (Model N) (modelIndexEquiv N i))
    (chartModelBasis (Model N) (modelIndexEquiv N j)) = _
  rw [← upstreamBasis_apply, ← upstreamBasis_apply,
    ← basisConjugacy_single, ← basisConjugacy_single, conjugatedMetric_inner]
  rfl

theorem pderiv_comp_basisConjugacy (u : Model N → ℝ) (x : Model N)
    (hu : DifferentiableAt ℝ u (basisConjugacy N x)) (i : Fin N) :
    pderiv i (u ∘ basisConjugacy N) x =
      partialDeriv (modelIndexEquiv N i) u (basisConjugacy N x) := by
  have hB : DifferentiableAt ℝ (basisConjugacy N) x := (basisConjugacy N).differentiableAt
  rw [pderiv_eq_fderiv_single (hu.comp x hB).hasFDerivAt i,
    fderiv_comp x hu hB]
  simp only [partialDeriv, ContinuousLinearMap.comp_apply]
  rw [(basisConjugacy N).hasFDerivAt.fderiv]
  change fderiv ℝ u (basisConjugacy N x) (basisConjugacy N (Pi.single i 1)) = _
  exact congrArg (fderiv ℝ u (basisConjugacy N x))
    ((basisConjugacy_single N i).trans (upstreamBasis_apply i))

end BryantVerification.UpstreamAdapter
