import BryantSymmetry.SolitonTensorParabolicSequence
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


omit [SigmaCompactSpace M] in
/-- Finite space-time equivariance for covariant tensors, including transport of both slots. -/
theorem parabolicSolitonTensor_shift (flow : EternalRicciFlow g f) {L : ℝ} (hL : 0 < L)
    (H : T₂) (t b : ℝ) :
    pullbackTensor02FieldCross (flow.phi b) (parabolicSolitonTensor flow L H t) =
      parabolicSolitonTensor flow L H (t + b/L) := by
  have htime : L*(t+b/L) = b+L*t := by field_simp; ring
  unfold parabolicSolitonTensor
  rw [htime, flow.phi_add]
  apply DFunLike.ext
  intro x
  apply ContinuousMultilinearMap.ext
  intro v
  rw [pullbackTensor02FieldCross_apply]
  change L⁻¹ * (pullbackTensor02FieldCross (flow.phi (L*t)) H (flow.phi b x) _) = L⁻¹ * (pullbackTensor02FieldCross ((flow.phi b).trans (flow.phi (L*t))) H x _)
  rw [pullbackTensor02FieldCross_apply,pullbackTensor02FieldCross_apply]
  have hd := mfderiv_comp x ((flow.phi (L*t)).contMDiff.mdifferentiableAt (by simp))
    ((flow.phi b).contMDiff.mdifferentiableAt (by simp))
  change _ = L⁻¹ * (H _ (fun i => mfderiv I₃ I₃ ((flow.phi (L*t)) ∘ (flow.phi b)) x (v i)))
  rw [hd]
  rfl

omit [SigmaCompactSpace M] in
theorem parabolicSolitonTensor_axialScale (flow : EternalRicciFlow g f) {L : ℝ} (hL : 0 < L)
    (H : T₂) (t τ s : ℝ) :
    pullbackTensor02FieldCross (flow.phi (Real.sqrt L*s))
      (parabolicSolitonTensor flow L H (t-(1-τ))) =
      parabolicSolitonTensor flow L H ((t+s/Real.sqrt L)-(1-τ)) := by
  rw [parabolicSolitonTensor_shift flow hL]
  congr 1
  have hs := Real.sq_sqrt hL.le
  have hp := (Real.sqrt_pos.mpr hL).ne'
  field_simp
  nlinarith [congrArg (fun a : ℝ => a*s) hs]

omit [SigmaCompactSpace M] in
/-- The time-zero marked point has potential within a fixed additive error of r. -/
theorem solitonTensor_recenter_potential (flow : EternalRicciFlow g f) (p q : M)
    {r C b τ : ℝ} (hr : 0 < r) (hC : 0 < C) (hb : 0 ≤ b) (hτ : τ ∈ Ioo (0:ℝ) 1)
    (hq : shiftedPotential f p q = τ*r)
    (hid : ∀ z, metricScalarAt g z + g.inner z (gradFun g f z) (gradFun g f z) = C)
    (hR : ∀ z, 0 ≤ metricScalarAt g z ∧ metricScalarAt g z ≤ b/shiftedPotential f p z) :
    |shiftedPotential f p (flow.phi (-(r/C)*(1-τ)) q) - r| ≤ 2*b/(C*τ) := by
  have h := solitonTensor_potential_clock flow p q hr hC hb hτ (t := 0) (by constructor <;> norm_num)
    hτ.1 le_rfl (by linarith [hτ.2]) (E := 0) (by rw [hq]; simp)
    (div_nonneg (mul_nonneg hτ.1.le hr.le) (by norm_num)) hid hR
  simpa only [zero_sub,sub_zero,mul_neg,neg_mul,mul_one,zero_add] using h

/-- The two normalizations of the pointed sequence have asymptotic ratio one. -/
theorem solitonTensor_scale_ratio {r u : ℕ → ℝ} (hr : Tendsto r atTop atTop)
    {B : ℝ} (hb : ∀ᶠ n in atTop, |u n - r n| ≤ B) :
    Tendsto (fun n => u n/r n) atTop (𝓝 1) := by
  have hi := (tendsto_inv_atTop_zero.comp hr)
  have hsmall : Tendsto (fun n => B * (r n)⁻¹) atTop (𝓝 0) := by
    simpa using hi.const_mul B
  rw [Metric.tendsto_nhds] at hsmall ⊢
  intro ε hε
  filter_upwards [hsmall ε hε, hb, hr.eventually_gt_atTop 0] with n hn hbn hnpos
  rw [Real.dist_eq, ← div_self hnpos.ne', ← sub_div,abs_div,abs_of_pos hnpos]
  rw [Real.dist_eq,sub_zero] at hn
  exact (div_le_div_of_nonneg_right hbn hnpos.le).trans_lt
    ((le_abs_self _).trans_lt (by simpa [div_eq_mul_inv] using hn))

end BryantVerification.Killing
