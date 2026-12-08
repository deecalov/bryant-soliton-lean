import BryantSymmetry.Noncompact
import BryantSymmetry.Conventions

/-! Proved initial layer of the symmetry program; no rotational conclusion. -/
noncomputable section
open Bundle Manifold
open scoped Manifold ContDiff

namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.PDE.RicciFlow.Perelman
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open BryantVerification.UpstreamAdapter BryantVerification.EternalFlow BryantVerification.Kappa

set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯}

private local instance : IsManifold (model 3) 1 M := IsManifold.of_le (n := ∞) (by decide)

theorem hamilton_constant_positive {kappa : ℝ} (h : SteadyNoncollapsed3 g f kappa) :
    ∃ C : ℝ, 0 < C ∧ ∀ x : M,
      metricScalarAt g x + g.inner x (gradFun g f x) (gradFun g f x) = C := by
  let : ConnectedSpace M := h.connected
  obtain ⟨C, hC⟩ := gradientRicciSoliton_hamilton_constant h.steady
  have hid : ∀ x : M, metricScalarAt g x + g.inner x (gradFun g f x) (gradFun g f x) = C := by
    intro x
    simpa only [zero_mul, sub_zero] using hC x
  let x : M := Classical.choice inferInstance
  refine ⟨C, ?_, hid⟩
  have hp := steady_scalar_positive h x
  have hn := metric_inner_self_nonneg g x (gradFun g f x)
  linarith [hid x]

theorem steady_symmetry_bootstrap {kappa : ℝ} (h : SteadyNoncollapsed3 g f kappa) :
    NoncompactSpace M ∧ (∀ x : M, 0 < metricScalarAt g x) ∧
      (∃ C : ℝ, 0 < C ∧ ∀ x : M,
        metricScalarAt g x + g.inner x (gradFun g f x) (gradFun g f x) = C) ∧
      ∃ F : EternalRicciFlow g f,
        KappaSolution (kappa := kappa) (ancientSolution F) ∧
        ∀ p : M, IsAncientKappaSolution kappa (pointedFlow F p) := by
  obtain ⟨F, hF⟩ := nonsymmetric_steady_kappa_model h
  exact ⟨steady_noncompact h, steady_scalar_positive h, hamilton_constant_positive h,
    F, hF, fun p => steady_pointed_model h F p⟩

end BryantVerification.Symmetry
