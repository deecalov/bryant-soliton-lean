import BryantSymmetry.CylindricalLimits
import DifferentialGeometry.Geometry.Operator.HessianExtrema
import DifferentialGeometry.Geometry.Metric.CurveSpeed

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology ENNReal
set_option backward.isDefEq.respectTransparency false

namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Operator
open BryantVerification.UpstreamAdapter BryantVerification.EternalFlow

attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

theorem steady_paperPotential_hessian_positive (h : SteadyNoncollapsed3 g f kappa)
    (x : M) (v : TangentSpace (model 3) x) (hv : v ≠ 0) :
    0 < hessFun g (paperPotential f) x v v := by
  rw [paperPotential_hessian g f h.steady]
  exact steady_ricciTensor_positive h x v hv

theorem steady_gradient_bounded (h : SteadyNoncollapsed3 g f kappa) :
    ∃ B : ℝ, 0 < B ∧ ∀ x : M,
      Real.sqrt (g.inner x (gradFun g f x) (gradFun g f x)) ≤ B := by
  obtain ⟨C, hC, hid⟩ := hamilton_constant_positive h
  refine ⟨Real.sqrt C, Real.sqrt_pos.mpr hC, fun x => ?_⟩
  apply Real.sqrt_le_sqrt
  have hp := steady_scalar_positive h x
  linarith [hid x]

theorem steady_grad_zero_of_scalar_localMax (h : SteadyNoncollapsed3 g f kappa)
    (x : M) (hx : IsLocalMax (fun y => metricScalarAt g y) x) :
    gradFun g f x = 0 := by
  by_contra hn
  have hp := steady_ricciTensor_positive h x (gradFun g f x) hn
  have hid := gradientRicciSoliton_differential_scalar h.steady x (gradFun g f x)
  rw [differential1FormFun_apply_eq_mvfderiv,
    hx.mvfderiv_eq_zero BoundarylessManifold.isInteriorPoint] at hid
  change (0 : ℝ) = 2 * ricciTensor g x (gradFun g f x) (gradFun g f x) at hid
  linarith

end BryantVerification.Symmetry

namespace BryantVerification.EternalFlow
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [CompleteSpace E]
  {N : Type*} [TopologicalSpace N] [ChartedSpace E N]
  [IsManifold 𝓘(ℝ, E) ∞ N] [T2Space N]
  {g : SmoothRiemannianMetric 𝓘(ℝ, E) N} {f : C^∞⟮𝓘(ℝ, E), N; ℝ⟯}

theorem EternalRicciFlow.phi_edist_bound (F : EternalRicciFlow g f)
    {B : ℝ} (hB : 0 ≤ B)
    (hgrad : ∀ x : N, Real.sqrt (g.inner x (gradFun g f x) (gradFun g f x)) ≤ B)
    (x : N) (s t : ℝ) :
    riemannianEDistOf g (F.phi s x) (F.phi t x) ≤ ENNReal.ofReal B * edist s t := by
  have hcurve : ContMDiff 𝓘(ℝ, ℝ) 𝓘(ℝ, E) ∞ (fun r : ℝ => F.phi r x) :=
    F.phi_smooth.comp (contMDiff_id.prodMk contMDiff_const)
  have hderiv (r : ℝ) : mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, E) (fun u : ℝ => F.phi u x) r 1 =
      gradFun g f (F.phi r x) := by
    rw [(F.phi_generator r x).mfderiv]
    change (1 : ℝ) • gradFun g f (F.phi r x) = _
    exact one_smul ℝ _
  have hbound := riemannian_curve_edist_le_of_speed_bound g (hcurve.of_le (by decide))
    (C := ⟨B, hB⟩) (fun r => by erw [hderiv r]; exact hgrad _) s t
  rw [ENNReal.ofReal_eq_coe_nnreal hB]
  exact hbound

theorem EternalRicciFlow.scalar_eq_initial_phi (F : EternalRicciFlow g f) (t : ℝ) (x : N) :
    F.solution.scalar t x = metricScalarAt g (F.phi t x) := by
  change metricScalarAt (F.solution.base.metric t) x = _
  rw [F.metric_pullback t, ← Diffeomorph.pullbackMetricCross_eq_pullbackMetric,
    DifferentialGeometry.CheegerGromovCompactness.metricScalar_cross]

end BryantVerification.EternalFlow
