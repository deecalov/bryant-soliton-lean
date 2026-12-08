import BryantSymmetry.CGHPotentialWindow
import BryantSymmetry.CGHBracketTransport
import BryantSymmetry.SteadyCGHAxis

/-! The norm of a normalized field minus a multiple of the normalized axis.

The normalized field of `V` and the normalized axis are both inverse-differential pullbacks,
so a combination `Û - ℓ X̂` is the normalized field of `V - (ℓ d) ∇F`
(`steadyNativeVector_sub_axis`). The squared norm of a normalized field in the normalized
metric is the squared norm of the field at the point reached by the soliton flow, divided by
`d²` (`steadyNativeVector_inner`). Through the CGH maps (`steady_cgh_field_minus_axis_inner`):

    |Û - ℓ X̂|² at a point of a source domain, in the source metric at time t
      = |V - (ℓ d) ∇F|² / d²  at the flowed image of the point in the soliton. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Connection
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

omit [FiniteDimensional ℝ E] [FiniteDimensional ℝ F] [CompleteSpace F] in
/-- The inverse-differential pullback is linear, pointwise. -/
theorem pullbackVector_sub_smul (Φ : M ≃ₘ⟮I,J⟯ N) (A B : VectorSection J N) (c : ℝ) (x : M) :
    pullbackVector Φ (A - c • B) x = pullbackVector Φ A x - c • pullbackVector Φ B x := by
  change (mfderiv I J Φ x).inverse ((A - c • B) (Φ x)) =
    (mfderiv I J Φ x).inverse (A (Φ x)) - c • (mfderiv I J Φ x).inverse (B (Φ x))
  rw [← map_smul, ← map_sub]
  rfl

omit [FiniteDimensional ℝ E] [FiniteDimensional ℝ F] [CompleteSpace F] in
/-- The inverse-differential pullback commutes with scalars, pointwise. -/
theorem pullbackVector_smul (Φ : M ≃ₘ⟮I,J⟯ N) (c : ℝ) (A : VectorSection J N) (x : M) :
    pullbackVector Φ (c • A) x = c • pullbackVector Φ A x := by
  change (mfderiv I J Φ x).inverse ((c • A) (Φ x)) = c • (mfderiv I J Φ x).inverse (A (Φ x))
  rw [← map_smul]
  rfl

end Pullback

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

section Native
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

/-- **A normalized field minus a multiple of a field normalized with `d = 1`** is the
normalized field of the corresponding combination. -/
theorem steadyNativeVector_sub_axis (h : SteadyNoncollapsed3 g f κ) {r d : ℝ} (hr : 0 < r)
    (hd : d ≠ 0) (ℓ t : ℝ) (V W : SmoothVectorField M) (y : M) :
    steadyNativeVector (M := M) h r d V t y - ℓ • steadyNativeVector (M := M) h r 1 W t y =
      steadyNativeVector (M := M) h r d (V - (ℓ*d) • W) t y := by
  have hs : Real.sqrt r⁻¹ ≠ 0 := (Real.sqrt_pos.mpr (inv_pos.mpr hr)).ne'
  have hP : pullbackVector ((compatibleSteadyFlow h).phi (r*t)) (V - (ℓ*d) • W) =
      pullbackVector ((compatibleSteadyFlow h).phi (r*t)) V -
        (ℓ*d) • pullbackVector ((compatibleSteadyFlow h).phi (r*t)) W := by
    ext z
    exact pullbackVector_sub_smul _ V W (ℓ*d) z
  unfold steadyNativeVector normalizedSolitonVector normalizedPullbackVector
  rw [hP, pullbackVector_smul, pullbackVector_smul, pullbackVector_smul, pullbackVector_sub_smul,
    smul_sub, smul_smul, smul_smul]
  congr 2
  field_simp

/-- **The squared norm of a normalized field**: the squared norm of the field at the point
reached by the soliton flow, divided by `d²`. -/
theorem steadyNativeVector_inner (h : SteadyNoncollapsed3 g f κ) {r d : ℝ} (hr : 0 < r)
    (hd : 0 < d) (V : SmoothVectorField M) (t : ℝ) (y : M) :
    (scaleMetric r⁻¹ (inv_pos.mpr hr) ((r17ThreeFlow h).solution.base.metric (r*t))).inner y
      (steadyNativeVector h r d V t y) (steadyNativeVector h r d V t y) =
      (metricFieldNorm g V ((compatibleSteadyFlow h).phi (r*t) ((r17ThreeEquiv M) y)))^2/d^2 := by
  have hG : ∀ q : M, metricFieldNorm
      (Diffeomorph.pullbackMetricCross (r17ThreeMetric g) (r17ThreeEquiv M).symm) V q =
      metricFieldNorm g V q := by
    intro q
    rw [compatibleSteadyMetric_eq]
  rw [← compatibleSteadyFlow_metric h r hr t]
  change (Diffeomorph.pullbackMetricCross
      (normalizedSolitonMetric (compatibleSteadyFlow h) r hr t) (r17ThreeEquiv M)).inner y
      (pullbackVector (r17ThreeEquiv M) (normalizedSolitonVector (compatibleSteadyFlow h) r d V t) y)
      (pullbackVector (r17ThreeEquiv M) (normalizedSolitonVector (compatibleSteadyFlow h) r d V t) y)
      = _
  rw [pullbackVector_inner]
  have hn := normalizedSolitonVector_norm (compatibleSteadyFlow h) hr hd V t ((r17ThreeEquiv M) y)
  have hnn := metric_inner_self_nonneg (normalizedSolitonMetric (compatibleSteadyFlow h) r hr t)
    ((r17ThreeEquiv M) y) (normalizedSolitonVector (compatibleSteadyFlow h) r d V t
      ((r17ThreeEquiv M) y))
  rw [← Real.sq_sqrt hnn, hn, hG, div_pow]

end Native

section CGH
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold

/-- **The squared norm of a normalized field minus a multiple of the normalized axis, through
the CGH maps.** At a point of a source domain and a time `t`, in the source metric, it is the
squared norm of `V - (ℓ d) ∇F` at the flowed image of the point in the soliton, divided by
`d²`. -/
theorem steady_cgh_field_minus_axis_inner (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (V : SmoothVectorField M) {d : ℝ} (hd : 0 < d) (ℓ : ℝ) (k : ℕ) (t : ℝ)
    (y : SourceDomain Phi k) :
    (supMetric (sourceMetric Phi hsrc htgt k t)).inner y
      (cghSupVector Phi k (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) d V t) y -
        ℓ • steadyCGHAxis h p x Phi k t y)
      (cghSupVector Phi k (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) d V t) y -
        ℓ • steadyCGHAxis h p x Phi k t y) =
      (metricFieldNorm g (V - (ℓ*d) • potentialGradientSection g f)
        ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t)
          ((r17ThreeEquiv M) (Phi.map k (y : P.M)))))^2/d^2 := by
  have hr : 0 < (metricScalarAt g (x (phi k)))⁻¹ := inv_pos.mpr (steady_scalar_positive h _)
  have hcomb : cghSupVector Phi k
      (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) d V t) y -
      ℓ • steadyCGHAxis h p x Phi k t y =
      cghSupVector Phi k (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) d
        (V - (ℓ*d) • potentialGradientSection g f) t) y := by
    unfold steadyCGHAxis
    rw [steadyNativeAxis_eq_vector, cghSupVector_apply, cghSupVector_apply, cghSupVector_apply,
      ← map_smul, ← map_sub, steadyNativeVector_sub_axis h hr hd.ne' ℓ t V
        (potentialGradientSection g f)]
  rw [hcomb, cghSupVector_inner, steadyNormalizedSeq_metric_scalar]
  simpa only [inv_inv] using steadyNativeVector_inner h hr hd
    (V - (ℓ*d) • potentialGradientSection g f) t (Phi.map k (y : P.M))

/-- The same, with the point of the limit manifold under the point of the source domain
given separately. -/
theorem steady_cgh_field_minus_axis_inner_at (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (V : SmoothVectorField M) {d : ℝ} (hd : 0 < d) (ℓ : ℝ) (k : ℕ) (t : ℝ)
    (y : SourceDomain Phi k) {yP : P.M} (hy : (y : P.M) = yP) :
    (supMetric (sourceMetric Phi hsrc htgt k t)).inner y
      (cghSupVector Phi k (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) d V t) y -
        ℓ • steadyCGHAxis h p x Phi k t y)
      (cghSupVector Phi k (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) d V t) y -
        ℓ • steadyCGHAxis h p x Phi k t y) =
      (metricFieldNorm g (V - (ℓ*d) • potentialGradientSection g f)
        ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t)
          ((r17ThreeEquiv M) (Phi.map k yP))))^2/d^2 := by
  subst hy
  exact steady_cgh_field_minus_axis_inner h p x Phi hsrc htgt V hd ℓ k t y

end CGH

end BryantVerification.VectorTransport
