import BryantUpstreamAdapter.Metric
import DifferentialGeometry.Geometry.Metric.Completeness

/-! # The original complete Riemannian distance is the bundled metric distance -/

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Bundle Topology ENNReal

namespace BryantVerification.EternalFlow

open BryantVerification.UpstreamAdapter
open DifferentialGeometry

set_option backward.isDefEq.respectTransparency false

attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {N : ℕ} {M : Type*} [MetricSpace M]
  [ChartedSpace (Fin N → ℝ) M] [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsRiemannianManifold 𝓘(ℝ, Fin N → ℝ) M]

theorem smoothMetric_edist (x y : M) :
    riemannianEDistOf (I := 𝓘(ℝ, Fin N → ℝ)) (smoothMetric (N := N) (M := M)) x y =
      edist x y := by
  exact (IsRiemannianManifold.out (I := 𝓘(ℝ, Fin N → ℝ)) x y).symm

theorem smoothMetric_complete [CompleteSpace M] [SigmaCompactSpace M] :
    RiemannianMetricComplete (I := 𝓘(ℝ, Fin N → ℝ))
      (smoothMetric (N := N) (M := M)) := by
  have hsource : ∀ s : ℕ → M,
      (∀ ε > (0 : ENNReal), ∃ k, ∀ m, k ≤ m → ∀ n, k ≤ n →
        riemannianEDistOf (I := 𝓘(ℝ, Fin N → ℝ))
          (smoothMetric (N := N) (M := M)) (s m) (s n) < ε) →
      ∃ x, Tendsto s atTop (𝓝 x) := by
    intro s hs
    have hc : CauchySeq s := EMetric.cauchySeq_iff.mpr (by
      intro ε hε
      obtain ⟨k, hk⟩ := hs ε hε
      refine ⟨k, fun m hm n hn => ?_⟩
      rw [← smoothMetric_edist (N := N)]
      exact hk m hm n hn)
    exact cauchySeq_tendsto_of_complete hc
  constructor
  let g := smoothMetric (N := N) (M := M)
  let : RiemannianBundle (fun x : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) x) :=
    ⟨g.toRiemannianMetric⟩
  let : IsContinuousRiemannianBundle (Fin N → ℝ)
      (fun x : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) x) :=
    ⟨⟨g.inner, g.contMDiff.continuous, by intro x v w; rfl⟩⟩
  let : EMetricSpace M := EMetricSpace.ofRiemannianMetric 𝓘(ℝ, Fin N → ℝ) M
  apply EMetric.complete_of_cauchySeq_tendsto
  intro s hs
  apply hsource s
  intro ε hε
  obtain ⟨k, hk⟩ := EMetric.cauchySeq_iff.mp hs ε hε
  exact ⟨k, fun m hm n hn => hk m hm n hn⟩

end BryantVerification.EternalFlow
