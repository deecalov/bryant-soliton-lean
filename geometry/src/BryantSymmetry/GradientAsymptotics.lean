import BryantSymmetry.PotentialGeometry
import DifferentialGeometry.Geometry.Operator.Scalar.Calculus
import DifferentialGeometry.Geometry.Connection.ChartBridge.Scalar.Hessian
import DifferentialGeometry.Geometry.Curvature.Bounds.RicciUpper

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 0
namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.EternalFlow
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

omit [T2Space M] [SigmaCompactSpace M] in
theorem paperPotential_gradient (x : M) :
    gradFun g (paperPotential f) x = -gradFun g f x := by
  exact gradientFun_neg g (f.contMDiff.mdifferentiable (by simp) x)

theorem steady_scalar_small_on_high_potential (h : SteadyNoncollapsed3 g f kappa)
    {ε : ℝ} (hε : 0 < ε) :
    ∃ a : ℝ, ∀ x : M, a ≤ paperPotential f x → metricScalarAt g x ≤ ε := by
  let _ : ConnectedSpace M := h.connected
  let _ : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩
  let _ : T2Space (TangentBundle (model 3) M) :=
    BryantVerification.GlobalRadialChart.tangentBundle_t2Space
  let p : M := Classical.choice inferInstance
  obtain ⟨D, _hD, hK, hout⟩ := exists_compact_exceptional_ball_of_scalar_decay
    g h.complete p (steady_scalar_decay h p) hε
  obtain ⟨A, hA⟩ := hK.bddAbove_image (paperPotential f).contMDiff.continuous.continuousOn
  refine ⟨A + 1, fun x hx => hout x ?_⟩
  intro hxK
  have hle : paperPotential f x ≤ A := hA ⟨x, hxK, rfl⟩
  linarith

theorem steady_potential_gradient_energy (h : SteadyNoncollapsed3 g f kappa) :
    ∃ C : ℝ, 0 < C ∧
      (∀ x : M, metricScalarAt g x +
        g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C) ∧
      ∀ ε : ℝ, 0 < ε → ∃ a : ℝ, ∀ x : M, a ≤ paperPotential f x →
        |g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) - C| ≤ ε := by
  obtain ⟨C, hC, hid⟩ := hamilton_constant_positive h
  have hidF (x : M) : metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C := by
    rw [paperPotential_gradient]
    simpa only [map_neg, neg_apply, neg_neg] using hid x
  refine ⟨C, hC, hidF, ?_⟩
  intro ε hε
  obtain ⟨a, ha⟩ := steady_scalar_small_on_high_potential h hε
  refine ⟨a, fun x hx => ?_⟩
  have hpos := steady_scalar_positive h x
  have heq : g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) - C =
      -metricScalarAt g x := by linarith [hidF x]
  rw [heq, abs_neg, abs_of_pos hpos]
  exact ha x hx

theorem steady_cov_gradient_quad_bound (h : SteadyNoncollapsed3 g f kappa)
    (x : M) (v : TangentSpace (model 3) x) :
    0 ≤ g.inner x ((LeviCivita g) (fun y => gradFun g (paperPotential f) y) x v) v ∧
      g.inner x ((LeviCivita g) (fun y => gradFun g (paperPotential f) y) x v) v ≤
        metricScalarAt g x / 2 * g.inner x v v := by
  rw [← hessFun_eq_cov_grad g (paperPotential f).contMDiff,
    paperPotential_hessian g f h.steady]
  let _ : ConnectedSpace M := h.connected
  have hcone := initial_operator_nonnegative (steadyEternalRicciFlow g f h.complete h.steady) x
  constructor
  · rw [← metricRicciAt_apply_eq_ricciTensor]
    exact metricRicciAt_nonnegative_of_curvatureOperator_nonnegative g x hcone v
  · rw [← metricRicciAt_apply_eq_ricciTensor]
    exact metricRicciAt_le_half_scalar_mul_inner_of_curvatureOperator_nonnegative g x hcone v

end BryantVerification.Symmetry

