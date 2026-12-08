import BryantSymmetry.SolitonTensorAxialShift
import BryantSymmetry.UniformNecks
import DifferentialGeometry.Geometry.Metric.PullbackScaling
noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RSTensor DifferentialGeometry.Tensor.Coordinates
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.EternalFlow
open BryantVerification.VectorTransport
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1800000
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
local notation "I₃" => model 3
local notation "T₂" => Tensor0SField (I := I₃) (M := M) (n := ∞) 2
variable {g : SmoothRiemannianMetric I₃ M} {f : C^∞⟮I₃,M;ℝ⟯}

open DifferentialGeometry.Geometry.Riemannian

omit [SigmaCompactSpace M] in
/-- Exact coordinate change from a flow based at time zero with scale S to the
marked-time flow at scale L. The same diffeomorphism works for all times. -/
theorem normalizedSolitonMetric_recenter (flow : EternalRicciFlow g f)
    {L S : ℝ} (hl : 0 < L) (hs : 0 < S) (t τ : ℝ) :
    normalizedSolitonMetric flow L hl (t-(1-τ)) =
      scaleMetric (S/L) (div_pos hs hl) (Diffeomorph.pullbackMetricCross
        (normalizedSolitonMetric flow S hs ((L/S)*t)) (flow.phi (-L*(1-τ)))) := by
  have htime : -L*(1-τ)+S*(L/S*t)=L*(t-(1-τ)) := by field_simp; ring
  unfold normalizedSolitonMetric
  simp only [flow.metric_pullback,← Diffeomorph.pullbackMetricCross_eq_pullbackMetric,
    Diffeomorph.pullbackMetricCross_scaleMetric,Diffeomorph.pullbackMetricCross_trans,← flow.phi_add,htime]
  apply SmoothRiemannianMetric.ext_inner
  intro x v w
  simp only [scaleMetric_inner]
  field_simp

omit [SigmaCompactSpace M] in
theorem parabolicSolitonTensor_recenter (flow : EternalRicciFlow g f) (H : T₂)
    {L S : ℝ} (hl : 0 < L) (hs : 0 < S) (t τ : ℝ) :
    parabolicSolitonTensor flow L H (t-(1-τ)) =
      (S/L) • pullbackTensor02FieldCross (flow.phi (-L*(1-τ)))
        (parabolicSolitonTensor flow S H ((L/S)*t)) := by
  rw [parabolicSolitonTensor_shift flow hs]
  unfold parabolicSolitonTensor
  rw [smul_smul]
  have htime : S*(L/S*t+ -L*(1-τ)/S) = L*(t-(1-τ)) := by field_simp; ring
  rw [htime,show S/L*S⁻¹=L⁻¹ by field_simp]

/-- The time-zero centers of the Part 22 normalization escape, and their own
potential radii are asymptotic to the original sequence. -/
theorem steady_tensor_recentered_marks {κ : ℝ} (h : SteadyNoncollapsed3 g f κ)
    (p : M) (hu : ∀ z, 1 ≤ shiftedPotential f p z)
    {C τ : ℝ} (hC : 0<C) (hτ : τ ∈ Ioo (0:ℝ) 1)
    (hid : ∀ z, metricScalarAt g z + g.inner z (gradFun g f z) (gradFun g f z) = C)
    (r : ℕ → ℝ) (hp : ∀ n, 0 < r n) (hr : Tendsto r atTop atTop)
    (q : ℕ → M) (hq : ∀ n, shiftedPotential f p (q n) = τ*r n) :
    let x := fun n => (tensorSequenceFlow h).phi (-(r n/C)*(1-τ)) (q n)
    let u := fun n => shiftedPotential f p (x n)
    Tendsto (fun n => u n/r n) atTop (𝓝 1) ∧ Tendsto u atTop atTop ∧
      Tendsto (fun n => (riemannianEDistOf g p (x n)).toReal) atTop atTop := by
  intro x u
  obtain ⟨_,b,_,hb,hcmp⟩ := steady_scalar_comparison_at_minimum h p hu
  let B := 2*b/(C*τ)
  have he (n : ℕ) : |u n - r n| ≤ B :=
    solitonTensor_recenter_potential (tensorSequenceFlow h) p (q n) (hp n) hC hb.le hτ
      (hq n) hid (fun z => ⟨(steady_scalar_positive h z).le,(hcmp z).2⟩)
  have htop : Tendsto u atTop atTop := by
    apply tendsto_atTop.mpr
    intro D
    filter_upwards [hr.eventually_ge_atTop (D+B)] with n hn
    linarith [(abs_le.mp (he n)).1]
  refine ⟨solitonTensor_scale_ratio hr (Eventually.of_forall he), htop,
    steady_escape_of_potential_tendsto h p x ?_⟩
  apply tendsto_atTop.mpr
  intro D
  filter_upwards [htop.eventually_ge_atTop (D+(1-paperPotential f p))] with n hn
  change D+(1-paperPotential f p) ≤ paperPotential f (x n)+(1-paperPotential f p) at hn
  linarith

end BryantVerification.Killing
