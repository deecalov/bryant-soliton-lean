import BryantUpstreamAdapter.Conjugacy
import DifferentialGeometry.Geometry.Operator.Gradient.Basic
import DifferentialGeometry.Geometry.Connection.ChartBridge.Connection.Christoffel

noncomputable section
open Bundle Manifold
open scoped Manifold ContDiff

namespace BryantVerification.UpstreamAdapter

open DifferentialGeometry
open DifferentialGeometry.Tensor.Coordinates
open DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ}

theorem conjugated_gramMatrix
    (g : SmoothRiemannianMetric (model N) (Model N)) (a x : Model N) :
    (chartGramMatrix (conjugatedMetric g) a (basisConjugacy N x)).submatrix
      (modelIndexEquiv N) (modelIndexEquiv N) = coordinateMetric g x := by
  ext i j
  exact conjugated_chartGram g a x i j

theorem conjugated_invGram
    (g : SmoothRiemannianMetric (model N) (Model N)) (a x : Model N) (i j : Fin N) :
    chartInvGramMatrix (conjugatedMetric g) a (basisConjugacy N x)
      (modelIndexEquiv N i) (modelIndexEquiv N j) = (coordinateMetric g x)⁻¹ i j := by
  have h := Matrix.inv_submatrix_equiv
    (chartGramMatrix (conjugatedMetric g) a (basisConjugacy N x))
    (modelIndexEquiv N) (modelIndexEquiv N)
  rw [conjugated_gramMatrix] at h
  exact (congrArg (fun A : Matrix (Fin N) (Fin N) ℝ => A i j) h).symm

theorem model_chartGram_contDiff
    (g : SmoothRiemannianMetric (model N) (Model N)) (a : Model N)
    (i j : Fin (Module.finrank ℝ (Model N))) :
    ContDiff ℝ ∞ (chartGramOnE g a i j) := by
  have h := chartGramOnE_contDiffOn (I := model N) g a i j
  apply contDiffOn_univ.mp
  simpa [model] using h

theorem conjugated_partialGram
    (g : SmoothRiemannianMetric (model N) (Model N)) (a x : Model N) (i j k : Fin N) :
    partialDeriv (modelIndexEquiv N i)
      (chartGramOnE (conjugatedMetric g) a (modelIndexEquiv N j) (modelIndexEquiv N k))
      (basisConjugacy N x) = pderiv i (fun y => coordinateMetric g y j k) x := by
  have hd := (model_chartGram_contDiff (conjugatedMetric g) a
    (modelIndexEquiv N j) (modelIndexEquiv N k)).differentiable (by simp)
  rw [← pderiv_comp_basisConjugacy _ x (hd _) i]
  have heq : (chartGramOnE (conjugatedMetric g) a
      (modelIndexEquiv N j) (modelIndexEquiv N k) ∘ basisConjugacy N) =
      (fun y => coordinateMetric g y j k) :=
    funext fun y => conjugated_chartGram g a y j k
  rw [heq]

theorem coordinateMetric_symm
    (g : SmoothRiemannianMetric (model N) (Model N)) (x : Model N) (i j : Fin N) :
    coordinateMetric g x i j = coordinateMetric g x j i := g.symm x _ _

theorem conjugated_christoffel
    (g : SmoothRiemannianMetric (model N) (Model N)) (a x : Model N) (k i j : Fin N) :
    chartChristoffel (conjugatedMetric g) a
      (modelIndexEquiv N i) (modelIndexEquiv N j) (modelIndexEquiv N k)
      (basisConjugacy N x) =
      christoffel (coordinateMetric g) (fun y => (coordinateMetric g y)⁻¹) x k i j := by
  have hsymm (i j : Fin N) : (fun y => coordinateMetric g y i j) =
      (fun y => coordinateMetric g y j i) :=
    funext fun y => coordinateMetric_symm g y i j
  rw [chartChristoffel_def, christoffel]
  have hpoint : (extChartAt (model N) a).symm (basisConjugacy N x) =
      basisConjugacy N x := by simp [model]
  simp only [hpoint]
  have hsum :
      (∑ l : Fin (Module.finrank ℝ (Model N)),
        chartInvGramMatrix (conjugatedMetric g) a (basisConjugacy N x)
            (modelIndexEquiv N k) l *
          (partialDeriv (modelIndexEquiv N i)
              (chartGramOnE (conjugatedMetric g) a l (modelIndexEquiv N j))
              (basisConjugacy N x) +
            partialDeriv (modelIndexEquiv N j)
              (chartGramOnE (conjugatedMetric g) a l (modelIndexEquiv N i))
              (basisConjugacy N x) -
            partialDeriv l
              (chartGramOnE (conjugatedMetric g) a (modelIndexEquiv N i) (modelIndexEquiv N j))
              (basisConjugacy N x))) =
      ∑ l : Fin N, (coordinateMetric g x)⁻¹ k l *
        (pderiv i (fun y => coordinateMetric g y j l) x +
          pderiv j (fun y => coordinateMetric g y i l) x -
          pderiv l (fun y => coordinateMetric g y i j) x) := by
    rw [← (modelIndexEquiv N).sum_comp]
    apply Finset.sum_congr rfl
    intro l _
    rw [conjugated_invGram, conjugated_partialGram, conjugated_partialGram,
      conjugated_partialGram, hsymm l j, hsymm l i]
  rw [hsum]
  ring

end BryantVerification.UpstreamAdapter
