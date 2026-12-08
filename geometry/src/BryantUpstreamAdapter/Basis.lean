import DifferentialGeometry.Tensor.Coordinates.ModelBasis
import Mathlib.Geometry.Manifold.Diffeomorph

noncomputable section
open scoped Manifold ContDiff

namespace BryantVerification.UpstreamAdapter

abbrev Model (N : ℕ) := Fin N → ℝ

def modelIndexEquiv (N : ℕ) : Fin N ≃ Fin (Module.finrank ℝ (Model N)) :=
  finCongr (by simp [Model])

def upstreamBasis (N : ℕ) : Module.Basis (Fin N) ℝ (Model N) :=
  (DifferentialGeometry.Tensor.Coordinates.chartModelBasis (Model N)).reindex
    (modelIndexEquiv N).symm

def basisConjugacy (N : ℕ) : Model N ≃L[ℝ] Model N :=
  (upstreamBasis N).equivFun.symm.toContinuousLinearEquiv

theorem basisConjugacy_single (N : ℕ) (i : Fin N) :
    basisConjugacy N (Pi.single i 1) = upstreamBasis N i := by
  change (upstreamBasis N).equivFun.symm (Pi.single i 1) = upstreamBasis N i
  apply (upstreamBasis N).equivFun.injective
  simp

def basisDiffeomorph (N : ℕ) :
    Model N ≃ₘ⟮𝓘(ℝ, Model N), 𝓘(ℝ, Model N)⟯ Model N :=
  (basisConjugacy N).toDiffeomorph

end BryantVerification.UpstreamAdapter
