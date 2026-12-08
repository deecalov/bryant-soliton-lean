import BryantUpstreamAdapter.Curvature
import DifferentialGeometry.Geometry.Operator.Pullback
import DifferentialGeometry.Geometry.Metric.RicciSoliton.Defs

noncomputable section
open Bundle Manifold
open scoped Manifold ContDiff

namespace BryantVerification.UpstreamAdapter

open DifferentialGeometry
open DifferentialGeometry.Tensor.Coordinates
open DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ}

def conjugatedPotential (f : C^∞⟮model N, Model N; ℝ⟯) : C^∞⟮model N, Model N; ℝ⟯ :=
  f.comp (basisDiffeomorph N).symm.toContMDiffMap

theorem conjugatedPotential_apply (f : C^∞⟮model N, Model N; ℝ⟯) (x : Model N) :
    conjugatedPotential f (basisConjugacy N x) = f x := by
  change f ((basisConjugacy N).symm (basisConjugacy N x)) = _
  rw [(basisConjugacy N).symm_apply_apply]

theorem smoothPotential_contDiff (f : C^∞⟮model N, Model N; ℝ⟯) :
    ContDiff ℝ ∞ (f : Model N → ℝ) := f.contMDiff.contDiff

theorem conjugated_partialPotential
    (f : C^∞⟮model N, Model N; ℝ⟯) (x : Model N) (i : Fin N) :
    partialDeriv (modelIndexEquiv N i) (conjugatedPotential f) (basisConjugacy N x) =
      pderiv i f x := by
  have hd := (smoothPotential_contDiff (conjugatedPotential f)).differentiable (by simp)
  rw [← pderiv_comp_basisConjugacy _ x (hd _) i]
  have heq : ((conjugatedPotential f : Model N → ℝ) ∘ basisConjugacy N) = f :=
    funext fun y => conjugatedPotential_apply f y
  rw [heq]

theorem conjugated_secondPartialPotential
    (f : C^∞⟮model N, Model N; ℝ⟯) (x : Model N) (i j : Fin N) :
    partialDeriv (modelIndexEquiv N i)
      (partialDeriv (modelIndexEquiv N j) (conjugatedPotential f)) (basisConjugacy N x) =
      pderiv i (pderiv j f) x := by
  have hs : ContDiff ℝ ∞ (partialDeriv (modelIndexEquiv N j) (conjugatedPotential f)) := by
    unfold partialDeriv
    exact ((smoothPotential_contDiff (conjugatedPotential f)).fderiv_right (by simp)).clm_apply
      contDiff_const
  rw [← pderiv_comp_basisConjugacy _ x ((hs.differentiable (by simp)) _) i]
  have heq : ((partialDeriv (modelIndexEquiv N j) (conjugatedPotential f)) ∘
      basisConjugacy N) = pderiv j f :=
    funext fun y => conjugated_partialPotential f y j
  rw [heq]

theorem model_scalarOnE (a : Model N) (f : Model N → ℝ) :
    scalarOnE (I := model N) a f = f := by
  funext x
  simp [scalarOnE, model]

theorem conjugated_chartHessian
    (g : SmoothRiemannianMetric (model N) (Model N))
    (f : C^∞⟮model N, Model N; ℝ⟯) (x : Model N) (i j : Fin N) :
    chartHessianTensor (conjugatedMetric g) (basisConjugacy N x) (conjugatedPotential f)
      (modelIndexEquiv N i) (modelIndexEquiv N j) (basisConjugacy N x) =
      hess (coordinateMetric g) (fun y => (coordinateMetric g y)⁻¹) f x i j := by
  have hpoint : extChartAt (model N) (basisConjugacy N x) (basisConjugacy N x) =
      basisConjugacy N x := by simp [model]
  rw [chartHessianTensor_def, chartIteratedPartialDeriv_def, hpoint, model_scalarOnE,
    conjugated_secondPartialPotential, hess]
  congr 1
  rw [← (modelIndexEquiv N).sum_comp]
  apply Finset.sum_congr rfl
  intro k _
  rw [conjugated_christoffel, conjugated_partialPotential]

theorem conjugated_hessian_basis
    (g : SmoothRiemannianMetric (model N) (Model N))
    (f : C^∞⟮model N, Model N; ℝ⟯) (x : Model N) (i j : Fin N) :
    hessFun (conjugatedMetric g) (conjugatedPotential f) (basisConjugacy N x)
      (upstreamBasis N i) (upstreamBasis N j) =
      hess (coordinateMetric g) (fun y => (coordinateMetric g y)⁻¹) f x i j := by
  have hb (k : Fin N) : centeredChartTangentBasis (I := model N) (basisConjugacy N x)
      (modelIndexEquiv N k) = upstreamBasis N k := by
    simp only [centeredChartTangentBasis_apply, centeredChartTangentEquiv_symm_apply,
      upstreamBasis_apply]
  rw [← hb i, ← hb j, hessFun_basis_apply]
  exact conjugated_chartHessian g f x i j

theorem pullback_conjugatedPotential (f : C^∞⟮model N, Model N; ℝ⟯) :
    (conjugatedPotential f).comp (basisDiffeomorph N).toContMDiffMap = f := by
  ext x
  exact conjugatedPotential_apply f x

/-- The genuine covariant Hessian equals our coordinate Hessian. -/
theorem hessFun_coordinate
    (g : SmoothRiemannianMetric (model N) (Model N))
    (f : C^∞⟮model N, Model N; ℝ⟯) (x : Model N) (i j : Fin N) :
    hessFun g f x (Pi.single i 1) (Pi.single j 1) =
      hess (coordinateMetric g) (fun y => (coordinateMetric g y)⁻¹) f x i j := by
  calc
    _ = hessFun (DifferentialGeometry.Diffeomorph.pullbackMetricCross
        (conjugatedMetric g) (basisDiffeomorph N))
        ((conjugatedPotential f).comp (basisDiffeomorph N).toContMDiffMap)
        x (Pi.single i 1) (Pi.single j 1) := by
      rw [pullback_conjugatedMetric, pullback_conjugatedPotential]
    _ = hessFun (conjugatedMetric g) (conjugatedPotential f) (basisConjugacy N x)
        (basisConjugacy N (Pi.single i 1)) (basisConjugacy N (Pi.single j 1)) := by
      rw [hessFun_pullbackCross, basisDiffeomorph_mfderiv, basisDiffeomorph_mfderiv]
      rfl
    _ = _ := by
      rw [basisConjugacy_single, basisConjugacy_single]
      exact conjugated_hessian_basis g f x i j

/-- The adapter requires the original soliton equation, not a new tensor-equivalence certificate. -/
theorem coordinate_steady_to_intrinsic
    (g : SmoothRiemannianMetric (model N) (Model N)) (f : C^∞⟮model N, Model N; ℝ⟯)
    (hcoord : ∀ x i j, ricci (coordinateMetric g) (fun y => (coordinateMetric g y)⁻¹) x i j +
      hess (coordinateMetric g) (fun y => (coordinateMetric g y)⁻¹) f x i j = 0) :
    DifferentialGeometry.Geometry.gradientRicciSoliton g f 0 := by
  intro x v w
  have heval (P : TangentSpace (model N) x →L[ℝ] TangentSpace (model N) x →L[ℝ] ℝ)
      (a b : TangentSpace (model N) x) :
      P.toBilinForm a b = P a b := rfl
  have hadd (A B : TangentSpace (model N) x →ₗ[ℝ] TangentSpace (model N) x →ₗ[ℝ] ℝ)
      (a b : TangentSpace (model N) x) : (A + B) a b = A a b + B a b := rfl
  have hzero (a b : TangentSpace (model N) x) :
      (0 : TangentSpace (model N) x →ₗ[ℝ] TangentSpace (model N) x →ₗ[ℝ] ℝ) a b = 0 := rfl
  let b : Module.Basis (Fin N) ℝ (TangentSpace (model N) x) := Pi.basisFun ℝ (Fin N)
  have hb (i : Fin N) : b i = Pi.single i 1 := by
    change ((Pi.basisFun ℝ (Fin N)) i : Fin N → ℝ) = Pi.single i 1
    funext j
    simp [Pi.single_apply, eq_comm]
  have haxes (i j : Fin N) : ricciTensor g x (Pi.single i 1) (Pi.single j 1) +
      hessFun g f x (Pi.single i 1) (Pi.single j 1) = 0 := by
    rw [ricciTensor_coordinate, hessFun_coordinate]
    exact hcoord x i j
  have heq : (ricciTensor g x).toBilinForm + hessFun g f x = 0 := by
    apply LinearMap.ext_basis b b
    intro i j
    simpa only [hadd, hzero, heval, hb] using haxes i j
  have hvw := congrArg
    (fun B : TangentSpace (model N) x →ₗ[ℝ] TangentSpace (model N) x →ₗ[ℝ] ℝ => B v w) heq
  simpa only [hadd, hzero, heval, zero_div, zero_mul] using hvw

end BryantVerification.UpstreamAdapter
