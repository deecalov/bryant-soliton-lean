import BryantUpstreamAdapter.Coefficients
import DifferentialGeometry.Geometry.Connection.ChartBridge.Curvature.BasisIdentityOffCenter
import DifferentialGeometry.Geometry.Curvature.CurvatureOperator.RicciNaturalityCross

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

theorem model_christoffel_contDiff
    (g : SmoothRiemannianMetric (model N) (Model N)) (a : Model N)
    (i j k : Fin (Module.finrank ℝ (Model N))) :
    ContDiff ℝ ∞ (chartChristoffel g a i j k) := by
  apply contDiffOn_univ.mp
  simpa [model] using chartChristoffel_contDiffOn_interior (I := model N) g a i j k

theorem conjugated_partialChristoffel
    (g : SmoothRiemannianMetric (model N) (Model N)) (a x : Model N)
    (m k i j : Fin N) :
    partialDeriv (modelIndexEquiv N m)
      (chartChristoffel (conjugatedMetric g) a
        (modelIndexEquiv N i) (modelIndexEquiv N j) (modelIndexEquiv N k))
      (basisConjugacy N x) =
      pderiv m (fun y => christoffel (coordinateMetric g)
        (fun z => (coordinateMetric g z)⁻¹) y k i j) x := by
  have hd := (model_christoffel_contDiff (conjugatedMetric g) a
    (modelIndexEquiv N i) (modelIndexEquiv N j) (modelIndexEquiv N k)).differentiable (by simp)
  rw [← pderiv_comp_basisConjugacy _ x (hd _) m]
  have heq : (chartChristoffel (conjugatedMetric g) a
      (modelIndexEquiv N i) (modelIndexEquiv N j) (modelIndexEquiv N k) ∘ basisConjugacy N) =
      (fun y => christoffel (coordinateMetric g) (fun z => (coordinateMetric g z)⁻¹) y k i j) :=
    funext fun y => conjugated_christoffel g a y k i j
  rw [heq]

theorem conjugated_riemann
    (g : SmoothRiemannianMetric (model N) (Model N)) (a x : Model N)
    (rho sigma mu nu : Fin N) :
    chartRiemannTensor (conjugatedMetric g) a
      (modelIndexEquiv N sigma) (modelIndexEquiv N mu)
      (modelIndexEquiv N nu) (modelIndexEquiv N rho) (basisConjugacy N x) =
      riemann (coordinateMetric g) (fun y => (coordinateMetric g y)⁻¹) x rho sigma mu nu := by
  have hsymm (r i j : Fin N) :
      (fun y => christoffel (coordinateMetric g) (fun z => (coordinateMetric g z)⁻¹) y r i j) =
      (fun y => christoffel (coordinateMetric g) (fun z => (coordinateMetric g z)⁻¹) y r j i) :=
    funext fun y => christoffel_symm _ _ (coordinateMetric_symm g) y r i j
  rw [chartRiemannTensor_def, riemann,
    conjugated_partialChristoffel, conjugated_partialChristoffel,
    hsymm rho sigma nu, hsymm rho sigma mu]
  congr 1
  rw [← (modelIndexEquiv N).sum_comp]
  apply Finset.sum_congr rfl
  intro l _
  rw [conjugated_christoffel, conjugated_christoffel,
    conjugated_christoffel, conjugated_christoffel]
  rw [christoffel_symm _ _ (coordinateMetric_symm g) x l sigma nu,
    christoffel_symm _ _ (coordinateMetric_symm g) x l sigma mu]

theorem conjugated_chartRicci
    (g : SmoothRiemannianMetric (model N) (Model N)) (a x : Model N) (i j : Fin N) :
    chartRicciTensor (conjugatedMetric g) a
      (modelIndexEquiv N i) (modelIndexEquiv N j) (basisConjugacy N x) =
      ricci (coordinateMetric g) (fun y => (coordinateMetric g y)⁻¹) x i j := by
  rw [chartRicciTensor_def, ricci, ← (modelIndexEquiv N).sum_comp]
  apply Finset.sum_congr rfl
  intro l _
  exact conjugated_riemann g a x l i l j

theorem conjugated_ricci_basis
    (g : SmoothRiemannianMetric (model N) (Model N)) (x : Model N) (i j : Fin N) :
    ricciTensor (conjugatedMetric g) (basisConjugacy N x)
      (upstreamBasis N i) (upstreamBasis N j) =
      ricci (coordinateMetric g) (fun y => (coordinateMetric g y)⁻¹) x i j := by
  have hx : basisConjugacy N x ∈ chartLeviCivitaGoodSet (I := model N) (basisConjugacy N x) := by
    rw [chartLeviCivitaGoodSet_eq_extChartAt_source]
    exact mem_extChartAt_source _
  have h := ricciTensor_chartBasisVec_alpha_eq (I := model N) (conjugatedMetric g)
    (basisConjugacy N x) (modelIndexEquiv N i) (modelIndexEquiv N j) hx
  have hpoint : extChartAt (model N) (basisConjugacy N x) (basisConjugacy N x) =
      basisConjugacy N x := by simp [model]
  rw [upstreamBasis_apply, upstreamBasis_apply]
  calc
    _ = chartRicciTensor (conjugatedMetric g) (basisConjugacy N x)
        (modelIndexEquiv N i) (modelIndexEquiv N j) (basisConjugacy N x) := by
      simpa only [model_chartBasisVec, hpoint] using h
    _ = _ := conjugated_chartRicci g (basisConjugacy N x) x i j

theorem pullback_conjugatedMetric
    (g : SmoothRiemannianMetric (model N) (Model N)) :
    DifferentialGeometry.Diffeomorph.pullbackMetricCross (conjugatedMetric g)
      (basisDiffeomorph N) = g := by
  apply SmoothRiemannianMetric.ext_inner
  intro x v w
  rw [DifferentialGeometry.Diffeomorph.pullbackMetricCross_inner,
    basisDiffeomorph_mfderiv, basisDiffeomorph_mfderiv]
  exact conjugatedMetric_inner g x v w

/-- The upstream metric-derived Ricci tensor equals our coordinate Ricci tensor. -/
theorem ricciTensor_coordinate
    (g : SmoothRiemannianMetric (model N) (Model N)) (x : Model N) (i j : Fin N) :
    ricciTensor g x (Pi.single i 1) (Pi.single j 1) =
      ricci (coordinateMetric g) (fun y => (coordinateMetric g y)⁻¹) x i j := by
  calc
    _ = ricciTensor (DifferentialGeometry.Diffeomorph.pullbackMetricCross
        (conjugatedMetric g) (basisDiffeomorph N)) x (Pi.single i 1) (Pi.single j 1) := by
      rw [pullback_conjugatedMetric]
    _ = ricciTensor (conjugatedMetric g) (basisConjugacy N x)
        (basisConjugacy N (Pi.single i 1)) (basisConjugacy N (Pi.single j 1)) := by
      rw [ricciTensor_pullbackCross, basisDiffeomorph_mfderiv, basisDiffeomorph_mfderiv]
      rfl
    _ = _ := by
      rw [basisConjugacy_single, basisConjugacy_single]
      exact conjugated_ricci_basis g x i j

end BryantVerification.UpstreamAdapter
