import BryantSymmetry.SteadyFieldNorm

/-! The potential in the CGH coordinates: its gradient is the normalized axis.

The normalized axis `X̂ = √r Φ_{rt}^* ∇F` was defined as a pullback of the gradient of the
potential. Here it is identified with a gradient: at every level of the construction the
pulled-back potential has, in the pulled-back and rescaled metric, the gradient `√r` times the
axis of that level.

* `gradFun_pullbackMetricCross`: the gradient of a function pulled back by a diffeomorphism,
  in the pulled-back metric, is the inverse-differential pullback of the gradient.
* `normalizedSoliton_potential_gradient`: for the normalized soliton metric
  `G_r(t) = r⁻¹ Φ_{rt}^* g` the gradient of `F ∘ Φ_{rt}` is `√r` times the normalized axis.
* `steadyNative_potential_gradient`: the same after the fixed identification of the manifold.
* `steady_cgh_potential_gradient`: through the CGH maps, in the source metric at the time `t`,
  the gradient of `y ↦ F (Φ_{rt} (Φ_k y))` is `√r` times the actual CGH axis.
* `steady_cgh_potential_pairing`: hence the differential of this function is
  `√r` times the source-metric pairing with the axis.

No convergence enters: these are identities for every index and every time. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.EternalFlow
open BryantVerification.Killing BryantVerification.ParabolicLp BryantVerification.CGHCoordinates
set_option maxHeartbeats 1600000
set_option synthInstance.maxHeartbeats 200000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

section Pullback

variable {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [CompleteSpace E]
  [NormedAddCommGroup F] [NormedSpace ℝ F] [FiniteDimensional ℝ F] [CompleteSpace F]
  {H G : Type*} [TopologicalSpace H] [TopologicalSpace G]
  {I : ModelWithCorners ℝ E H} {J : ModelWithCorners ℝ F G}
  {M N : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]
  [TopologicalSpace N] [ChartedSpace G N] [IsManifold J ∞ N]

omit [CompleteSpace E] [CompleteSpace F] in
/-- **The gradient of a pulled-back function in the pulled-back metric** is the
inverse-differential pullback of the gradient. -/
theorem gradFun_pullbackMetricCross [T2Space M] (Gm : SmoothRiemannianMetric J N)
    (Φ : M ≃ₘ⟮I,J⟯ N) (f : N → ℝ) (x : M) (hf : MDifferentiableAt J 𝓘(ℝ, ℝ) f (Φ x)) :
    gradFun (Diffeomorph.pullbackMetricCross Gm Φ) (f ∘ Φ) x =
      (mfderiv I J Φ x).inverse (gradFun Gm f (Φ x)) := by
  have he : mfderiv I J (Φ : M → N) x =
      (Φ.mfderivToContinuousLinearEquiv (by simp) x :
        TangentSpace I x →L[ℝ] TangentSpace J (Φ x)) :=
    (Φ.mfderivToContinuousLinearEquiv_coe (by simp) (x := x)).symm
  rw [he, ContinuousLinearMap.inverse_equiv]
  exact gradientFun_pullbackCross Gm Φ f x hf

end Pullback

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

omit [SigmaCompactSpace M] in
/-- **The gradient of the pulled-back potential in the normalized soliton metric** is `√r`
times the normalized axis. -/
theorem normalizedSoliton_potential_gradient (flow : EternalRicciFlow g f) {r : ℝ} (hr : 0 < r)
    (t : ℝ) (x : M) :
    gradFun (normalizedSolitonMetric flow r hr t)
        (fun y => paperPotential f (flow.phi (r*t) y)) x =
      Real.sqrt r • normalizedSolitonAxis flow r t x := by
  have hF : MDifferentiableAt (model 3) 𝓘(ℝ, ℝ) (paperPotential f) (flow.phi (r*t) x) :=
    (paperPotential f).contMDiff.mdifferentiableAt (by simp)
  have h1 := gradFun_pullbackMetricCross g (flow.phi (r*t)) (paperPotential f) x hF
  unfold normalizedSolitonMetric normalizedSolitonAxis
  change gradientFun (scaleMetric r⁻¹ (inv_pos.mpr hr) (flow.solution.base.metric (r*t)))
    ((paperPotential f : M → ℝ) ∘ (flow.phi (r*t) : M → M)) x = _
  rw [gradientFun_scale, flow.metric_pullback, ← Diffeomorph.pullbackMetricCross_eq_pullbackMetric]
  change (r⁻¹)⁻¹ • gradFun (Diffeomorph.pullbackMetricCross g (flow.phi (r*t)))
    ((paperPotential f : M → ℝ) ∘ (flow.phi (r*t) : M → M)) x = _
  rw [h1, inv_inv]
  change r • (mfderiv (model 3) (model 3) (flow.phi (r*t)) x).inverse
      (gradFun g (paperPotential f) (flow.phi (r*t) x)) =
    Real.sqrt r • (Real.sqrt r • (mfderiv (model 3) (model 3) (flow.phi (r*t)) x).inverse
      (gradFun g (paperPotential f) (flow.phi (r*t) x)))
  rw [smul_smul, Real.mul_self_sqrt hr.le]

section Native
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

/-- **The gradient of the pulled-back potential after the identification of the manifold.** -/
theorem steadyNative_potential_gradient (h : SteadyNoncollapsed3 g f κ) {r : ℝ} (hr : 0 < r)
    (t : ℝ) (y : M) :
    gradFun (scaleMetric r⁻¹ (inv_pos.mpr hr) ((r17ThreeFlow h).solution.base.metric (r*t)))
        (fun z => paperPotential f ((compatibleSteadyFlow h).phi (r*t) ((r17ThreeEquiv M) z))) y =
      Real.sqrt r • steadyNativeAxis (M := M) h r t y := by
  have hF : MDifferentiableAt (model 3) 𝓘(ℝ, ℝ)
      (fun q : M => paperPotential f ((compatibleSteadyFlow h).phi (r*t) q))
      ((r17ThreeEquiv M) y) :=
    ((paperPotential f).contMDiff.comp
      ((compatibleSteadyFlow h).phi (r*t)).contMDiff).mdifferentiableAt (by simp)
  have h1 := gradFun_pullbackMetricCross
    (normalizedSolitonMetric (compatibleSteadyFlow h) r hr t) (r17ThreeEquiv M)
    (fun q : M => paperPotential f ((compatibleSteadyFlow h).phi (r*t) q)) y hF
  have h2 := normalizedSoliton_potential_gradient (compatibleSteadyFlow h) hr t
    ((r17ThreeEquiv M) y)
  rw [← compatibleSteadyFlow_metric h r hr t]
  change gradFun (Diffeomorph.pullbackMetricCross
      (normalizedSolitonMetric (compatibleSteadyFlow h) r hr t) (r17ThreeEquiv M))
    ((fun q : M => paperPotential f ((compatibleSteadyFlow h).phi (r*t) q)) ∘
      (r17ThreeEquiv M : M → M)) y = _
  rw [h1]
  change (mfderiv I3 (model 3) (r17ThreeEquiv M) y).inverse
      (gradFun (normalizedSolitonMetric (compatibleSteadyFlow h) r hr t)
        (fun q : M => paperPotential
          ((r17ThreePotential f).comp (r17ThreeEquiv M).symm.toContMDiffMap)
          ((compatibleSteadyFlow h).phi (r*t) q)) ((r17ThreeEquiv M) y)) =
    Real.sqrt r • (mfderiv I3 (model 3) (r17ThreeEquiv M) y).inverse
      (normalizedSolitonAxis (compatibleSteadyFlow h) r t ((r17ThreeEquiv M) y))
  rw [h2, map_smul]

/-- The pulled-back potential is smooth. -/
theorem steadyNative_potential_contMDiff (h : SteadyNoncollapsed3 g f κ) (r t : ℝ) :
    ContMDiff I3 𝓘(ℝ, ℝ) ∞
      (fun z : M => paperPotential f ((compatibleSteadyFlow h).phi (r*t) ((r17ThreeEquiv M) z))) :=
  (paperPotential f).contMDiff.comp
    (((compatibleSteadyFlow h).phi (r*t)).contMDiff.comp (r17ThreeEquiv M).contMDiff)

end Native

section CGH
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold

/-- **The gradient of the potential in the CGH coordinates.** In the source metric at the time
`t`, the function `y ↦ F (Φ_{rt} (Φ_k y))` on a source domain has the gradient `√r` times the
actual CGH axis. -/
theorem steady_cgh_potential_gradient (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (k : ℕ) (t : ℝ) (y : SourceDomain Phi k) :
    gradFun (supMetric (sourceMetric Phi hsrc htgt k t))
        (fun y' : SourceDomain Phi k => paperPotential f
          ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t)
            ((r17ThreeEquiv M) (Phi.map k (y' : P.M))))) y =
      Real.sqrt ((metricScalarAt g (x (phi k)))⁻¹) • steadyCGHAxis h p x Phi k t y := by
  have hr : 0 < (metricScalarAt g (x (phi k)))⁻¹ := inv_pos.mpr (steady_scalar_positive h _)
  have hF4 : ContMDiff I3 𝓘(ℝ, ℝ) ∞ (fun z : ((steadyNormalizedSeq h p x).term (phi k)).M => paperPotential f
      ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t) ((r17ThreeEquiv M) z))) :=
    steadyNative_potential_contMDiff h (metricScalarAt g (x (phi k)))⁻¹ t
  have hF3 : ContMDiff I3 𝓘(ℝ, ℝ) ∞ (fun z : TargetDomain Phi k => paperPotential f
      ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t) ((r17ThreeEquiv M) (z : ((steadyNormalizedSeq h p x).term (phi k)).M)))) :=
    hF4.comp contMDiff_subtype_val
  have hF2 : ContMDiff I3 𝓘(ℝ, ℝ) ∞ (fun y' : SourceDomain Phi k => paperPotential f
      ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t) ((r17ThreeEquiv M) (Phi.map k (y' : P.M))))) :=
    hF3.comp (sourceTargetDiff Phi k).contMDiff
  -- the supnorm chart structure
  have e1 : gradFun (Diffeomorph.pullbackMetricCross (sourceMetric Phi hsrc htgt k t)
      (cghSupEquiv (SourceDomain Phi k))) (fun y' : SourceDomain Phi k => paperPotential f
      ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t) ((r17ThreeEquiv M) (Phi.map k (y' : P.M))))) y =
      (mfderiv (model 3) I3 (cghSupEquiv (SourceDomain Phi k)) y).inverse
        (gradFun (sourceMetric Phi hsrc htgt k t) (fun y' : SourceDomain Phi k => paperPotential f
      ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t) ((r17ThreeEquiv M) (Phi.map k (y' : P.M))))) y) :=
    gradFun_pullbackMetricCross (sourceMetric Phi hsrc htgt k t)
      (cghSupEquiv (SourceDomain Phi k)) (fun y' : SourceDomain Phi k => paperPotential f
      ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t) ((r17ThreeEquiv M) (Phi.map k (y' : P.M))))) y (hF2.mdifferentiableAt (by simp))
  -- the diffeomorphism onto the target domain
  have e2 : gradFun (sourceMetric Phi hsrc htgt k t) (fun y' : SourceDomain Phi k => paperPotential f
      ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t) ((r17ThreeEquiv M) (Phi.map k (y' : P.M))))) y =
      (mfderiv I3 I3 (sourceTargetDiff Phi k) y).inverse
        (gradFun ((((steadyNormalizedSeq h p x).term (phi k)).S.base.metric t).restrictOpen (targetOpen Phi k)) (fun z : TargetDomain Phi k => paperPotential f
      ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t) ((r17ThreeEquiv M) (z : ((steadyNormalizedSeq h p x).term (phi k)).M))))
          (sourceTargetDiff Phi k y)) := by
    rw [sourceMetric_eq_vector_pullback]
    exact gradFun_pullbackMetricCross _ (sourceTargetDiff Phi k) (fun z : TargetDomain Phi k => paperPotential f
      ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t) ((r17ThreeEquiv M) (z : ((steadyNormalizedSeq h p x).term (phi k)).M)))) y
      (hF3.mdifferentiableAt (by simp))
  -- the open target domain
  have e3 := gradFun_restrictOpen (((steadyNormalizedSeq h p x).term (phi k)).S.base.metric t) (targetOpen Phi k) (fun z : ((steadyNormalizedSeq h p x).term (phi k)).M => paperPotential f
      ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t) ((r17ThreeEquiv M) z)))
    (sourceTargetDiff Phi k y) (hF4.mdifferentiableAt (by simp))
  rw [mfderiv_subtype_val_apply] at e3
  -- the term of the sequence
  have e4 : gradFun (((steadyNormalizedSeq h p x).term (phi k)).S.base.metric t) (fun z : ((steadyNormalizedSeq h p x).term (phi k)).M => paperPotential f
      ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t) ((r17ThreeEquiv M) z))) (Phi.map k (y : P.M)) =
      Real.sqrt (metricScalarAt g (x (phi k)))⁻¹ • steadyNativeAxis (M := M) h (metricScalarAt g (x (phi k)))⁻¹ t (Phi.map k (y : P.M)) := by
    rw [steadyNormalizedSeq_metric_scalar]
    have h4 := steadyNative_potential_gradient h hr t (Phi.map k (y : P.M))
    simp only [inv_inv] at h4
    exact h4
  unfold supMetric steadyCGHAxis
  rw [e1, e2, cghSupVector_apply]
  change (mfderiv (model 3) I3 (cghSupEquiv (SourceDomain Phi k)) y).inverse
      ((mfderiv I3 I3 (sourceTargetDiff Phi k) y).inverse
        (gradFun ((((steadyNormalizedSeq h p x).term (phi k)).S.base.metric t).restrictOpen (targetOpen Phi k)) (fun z : TargetDomain Phi k => paperPotential f
      ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t) ((r17ThreeEquiv M) (z : ((steadyNormalizedSeq h p x).term (phi k)).M))))
          (sourceTargetDiff Phi k y))) =
    Real.sqrt (metricScalarAt g (x (phi k)))⁻¹ • (mfderiv (model 3) I3 (cghSupEquiv (SourceDomain Phi k)) y).inverse
      ((mfderiv I3 I3 (sourceTargetDiff Phi k) y).inverse
        (steadyNativeAxis (M := M) h (metricScalarAt g (x (phi k)))⁻¹ t (Phi.map k (y : P.M))))
  rw [e3.trans e4, map_smul, map_smul]

/-- **The differential of the potential in the CGH coordinates** is `√r` times the pairing
with the actual CGH axis in the source metric. -/
theorem steady_cgh_potential_pairing (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (k : ℕ) (t : ℝ) (y : SourceDomain Phi k) (w : TangentSpace (model 3) y) :
    mfderiv (model 3) 𝓘(ℝ, ℝ) (fun y' : SourceDomain Phi k => paperPotential f
        ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t)
          ((r17ThreeEquiv M) (Phi.map k (y' : P.M))))) y w =
      Real.sqrt ((metricScalarAt g (x (phi k)))⁻¹) *
        (supMetric (sourceMetric Phi hsrc htgt k t)).inner y (steadyCGHAxis h p x Phi k t y) w := by
  rw [← inner_gradFun (supMetric (sourceMetric Phi hsrc htgt k t)),
    steady_cgh_potential_gradient h p x Phi hsrc htgt k t y, map_smul]
  rfl

end CGH

end BryantVerification.VectorTransport
