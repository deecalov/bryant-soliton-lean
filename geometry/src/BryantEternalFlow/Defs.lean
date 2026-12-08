import DifferentialGeometry.Geometry.Flow.RicciFlow.Soliton.Solution

/-! # An eternal Ricci flow with its actual potential-generated diffeomorphisms -/

noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff Topology

namespace BryantVerification.EternalFlow

open DifferentialGeometry
open DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.PDE.RicciFlow

set_option backward.isDefEq.respectTransparency false

attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

def eternalTime : RealTimeInterval where
  carrier := univ
  regular := univ
  initial := 0
  initial_mem := mem_univ _
  regular_subset := Subset.rfl
  regular_isOpen := isOpen_univ
  regular_mem_nhds := by intro t _; exact Filter.univ_mem

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [CompleteSpace E]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  {M : Type*} [TopologicalSpace M] [ChartedSpace H M]
  [IsManifold I ∞ M] [T2Space M]

/-- The time interval is all of R. Topological countability and completeness
are output data, rather than additional assumptions on an ordinary soliton. -/
structure EternalRicciFlow (g : SmoothRiemannianMetric I M) (f : C^∞⟮I, M; ℝ⟯) where
  solution : SolutionOn (I := I) (M := M) eternalTime
  isSolution : IsSolutionOn (I := I) solution
  initial : solution.base.metric 0 = g
  phi : ℝ → M ≃ₘ⟮I, I⟯ M
  phi_zero : phi 0 = Diffeomorph.refl I M ∞
  phi_add : ∀ s t, phi (s + t) = (phi s).trans (phi t)
  phi_symm : ∀ t, (phi t).symm = phi (-t)
  phi_smooth : ContMDiff (𝓘(ℝ, ℝ).prod I) I ∞ (fun q : ℝ × M => phi q.1 q.2)
  phi_generator : ∀ t x,
    HasMFDerivAt 𝓘(ℝ, ℝ) I (fun s : ℝ => phi s x) t
      ((1 : ℝ →L[ℝ] ℝ).smulRight (gradFun (I := I) g f (phi t x)))
  metric_pullback : ∀ t, solution.base.metric t =
    DifferentialGeometry.Diffeomorph.pullbackMetric g (phi t)
  equation : ∀ t x (v w : TangentSpace I x),
    HasDerivAt (fun s => (solution.base.metric s).inner x v w)
      ((-2 : ℝ) * ricciTensor (I := I) (solution.base.metric t) x v w) t
  sigmaCompact : SigmaCompactSpace M
  complete : letI : SigmaCompactSpace M := sigmaCompact
    ∀ t, RiemannianMetricComplete (I := I) (solution.base.metric t)

end BryantVerification.EternalFlow
