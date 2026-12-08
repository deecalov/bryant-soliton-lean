import DifferentialGeometry.Geometry.Metric.Basic

noncomputable section
open Bundle Manifold
open scoped Manifold ContDiff Bundle

namespace BryantVerification.UpstreamAdapter

variable {N : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Fin N → ℝ) M]
  [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]

set_option backward.isDefEq.respectTransparency false

/-- The actual ambient smooth metric, with no coefficient-equivalence premise. -/
def smoothMetric : DifferentialGeometry.SmoothRiemannianMetric 𝓘(ℝ, Fin N → ℝ) M where
  inner := (RiemannianBundle.g (E := fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)).inner
  symm := (RiemannianBundle.g (E := fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)).symm
  pos := (RiemannianBundle.g (E := fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)).pos
  isVonNBounded := (RiemannianBundle.g (E := fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)).isVonNBounded
  contMDiff := by
    obtain ⟨h, hs, hh⟩ := IsContMDiffRiemannianBundle.exists_contMDiff
      (IB := 𝓘(ℝ, Fin N → ℝ)) (n := ∞) (F := Fin N → ℝ)
      (E := fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)
    have heq : (RiemannianBundle.g
        (E := fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)).inner = h := by
      funext p
      apply ContinuousLinearMap.ext
      intro v
      apply ContinuousLinearMap.ext
      intro w
      exact hh p v w
    rw [heq]
    exact hs

theorem smoothMetric_inner (p : M)
    (v w : TangentSpace 𝓘(ℝ, Fin N → ℝ) p) :
    smoothMetric.inner p v w =
      (RiemannianBundle.g (E := fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)).inner p v w := rfl

end BryantVerification.UpstreamAdapter
