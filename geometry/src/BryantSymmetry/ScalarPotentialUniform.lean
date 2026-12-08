import BryantSymmetry.ScalarPotentialLimit

/-!
The product of the scalar curvature and the shifted potential tends to Hamilton's constant
uniformly: for every `ε > 0` there is a level above which `|R u - C| ≤ ε`. This is the form
`μ(r) = (1 + o(1)) / r` used in Section 2 of Brendle, arXiv 1202.1264.
-/

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold Topology ContDiff
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.Roundness
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

/-- `R u → C` uniformly at infinity. -/
theorem steady_scalar_mul_potential_uniform (h : SteadyNoncollapsed3 g f kappa) (p : M)
    {a b C : ℝ} (ha : 0 < a) (hb : 0 ≤ b) (hC : 0 < C)
    (hid : ∀ z, metricScalarAt g z + g.inner z (gradFun g f z) (gradFun g f z) = C)
    (hRl : ∀ z, a / shiftedPotential f p z ≤ metricScalarAt g z)
    (hR : ∀ z, 0 ≤ metricScalarAt g z ∧ metricScalarAt g z ≤ b / shiftedPotential f p z)
    {ε : ℝ} (hε : 0 < ε) :
    ∃ A : ℝ, ∀ x : M, A ≤ shiftedPotential f p x →
      |metricScalarAt g x * shiftedPotential f p x - C| ≤ ε := by
  by_contra hcon
  push Not at hcon
  choose x hx hbad using fun n : ℕ => hcon (n : ℝ)
  have hesc : Tendsto (fun n => shiftedPotential f p (x n)) atTop atTop :=
    tendsto_atTop_mono hx tendsto_natCast_atTop_atTop
  have hlim := BryantVerification.TensorChart.steady_scalar_mul_potential_tendsto h p ha hb hC
    hid hRl hR x hesc
  have hev := (Metric.tendsto_nhds.mp hlim) ε hε
  obtain ⟨n, hn⟩ := hev.exists
  rw [Real.dist_eq] at hn
  exact absurd (hbad n) (not_lt.mpr hn.le)

end BryantVerification.Roundness
