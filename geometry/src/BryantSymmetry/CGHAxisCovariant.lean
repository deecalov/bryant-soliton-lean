import BryantSymmetry.SteadyCGHAxisEnergy
import BryantSymmetry.SolitonAxisDefect
import BryantSymmetry.VectorHeatOpenRestriction

/-! The covariant derivative of the actual axis in the CGH charts.

`normalizedSolitonAxis_covariant` gives ∇X_r = r^{-1/2} Ric♯ for the normalized soliton axis.
The identity ∇V = c·Ric♯ is natural under diffeomorphism pullback and restriction to open
sets, so it holds for the axis transported by `r17ThreeEquiv`, the restriction to the CGH
target, `sourceTargetDiff` and `cghSupEquiv`, for the source metrics of the same maps. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set
open scoped Manifold ContDiff
universe u
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.CGHCoordinates
open BryantVerification.ParabolicLp BryantVerification.Killing BryantVerification.EternalFlow
set_option maxHeartbeats 1200000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

section Generic
variable {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [CompleteSpace E]
  [NormedAddCommGroup F] [NormedSpace ℝ F] [FiniteDimensional ℝ F] [CompleteSpace F]
  {H G : Type*} [TopologicalSpace H] [TopologicalSpace G]
  {I : ModelWithCorners ℝ E H} {J : ModelWithCorners ℝ F G}
  {M N : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]
  [TopologicalSpace N] [ChartedSpace G N] [IsManifold J ∞ N]

/-- ∇V = c·Ric♯ is preserved by pullback along a diffeomorphism. -/
theorem pullbackVector_covariant_of [T2Space M] [T2Space N] [BoundarylessManifold I M]
    [BoundarylessManifold J N]
    (g : SmoothRiemannianMetric J N) (Φ : M ≃ₘ⟮I,J⟯ N) (V : VectorSection J N) (c : ℝ)
    (hV : ∀ x (v : TangentSpace J x), LeviCivita g V x v = c • ricciSharp g x v) :
    ∀ x (v : TangentSpace I x), LeviCivita (Diffeomorph.pullbackMetricCross g Φ)
      (pullbackVector Φ V) x v = c • ricciSharp (Diffeomorph.pullbackMetricCross g Φ) x v := by
  intro x v
  apply (diffeomorph_derivative_isInvertible Φ x).injective
  rw [pullbackVector_covariance, map_smul, ricciSharp_pullbackMetricCross]
  exact hV (Φ x) (mfderiv I J Φ x v)

/-- ∇V = c·Ric♯ is preserved by restriction to an open subset. -/
theorem openVector_covariant_of [T2Space M] [BoundarylessManifold I M]
    (g : SmoothRiemannianMetric I M) (U : TopologicalSpace.Opens M) (V : VectorSection I M) (c : ℝ)
    (hV : ∀ x (v : TangentSpace I x), LeviCivita g V x v = c • ricciSharp g x v) :
    ∀ (z : U) (w : TangentSpace I z), LeviCivita (g.restrictOpen U) (openVector U V) z w =
      c • ricciSharp (g.restrictOpen U) z w := by
  intro z w
  have h1 : LeviCivita (g.restrictOpen U) (openVector U V) z w = LeviCivita g V z w := by
    simpa only [openVector, ContMDiffSection.coeFn_mk, restrictOpenTangentSection,
      restrictOpenTangentField_apply, LeviCivita, metricCov] using!
      metricCov_restrictOpen_globalSection g U V z w
  have h2 : ricciSharp (g.restrictOpen U) z w = ricciSharp g z w := by
    simpa only [mfderiv_subtype_val_apply] using ricciSharp_restrictOpen g U z w
  rw [h1, h2]
  exact hV z w

end Generic

attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold

section Transport
variable {X : PointedFlowSeq.{u,0,0} (I := I3)} {P : PointedRiemannianManifold.{u,0,0} I3}
  {phi : ℕ → ℕ} (Phi : PointedCGHMaps X P phi)

/-- ∇V = c·Ric♯ on the source metric of the same CGH map. -/
theorem cghSupVector_covariant_of (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (k : ℕ) (t : ℝ) (V : VectorSection I3 (X.term (phi k)).M) (c : ℝ)
    (hV : ∀ x (v : TangentSpace I3 x), LeviCivita ((X.term (phi k)).S.base.metric t) V x v =
      c • ricciSharp ((X.term (phi k)).S.base.metric t) x v) :
    ∀ (y : SourceDomain Phi k) (v : TangentSpace (model 3) y),
      LeviCivita (supMetric (sourceMetric Phi hsrc htgt k t)) (cghSupVector Phi k V) y v =
        c • ricciSharp (supMetric (sourceMetric Phi hsrc htgt k t)) y v := by
  have h1 := openVector_covariant_of ((X.term (phi k)).S.base.metric t) (targetOpen Phi k) V c hV
  have h2 := pullbackVector_covariant_of _ (sourceTargetDiff Phi k) _ c h1
  rw [← sourceMetric_eq_vector_pullback Phi hsrc htgt k t] at h2
  exact pullbackVector_covariant_of (sourceMetric Phi hsrc htgt k t)
    (cghSupEquiv (SourceDomain Phi k)) (cghVector Phi k V) c h2

end Transport

section Steady
variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

section Native
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace I3 x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (EuclideanSpace ℝ (Fin 3)))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace I3 x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (EuclideanSpace ℝ (Fin 3)))

/-- The native normalized axis: ∇Z = r^{-1/2}·Ric♯ for the rescaled flow metric. -/
theorem steadyNativeAxis_covariant (h : SteadyNoncollapsed3 g f κ) {r : ℝ} (hr : 0 < r) (t : ℝ) :
    ∀ x (v : TangentSpace I3 x),
      LeviCivita (scaleMetric r⁻¹ (inv_pos.mpr hr) ((r17ThreeFlow h).solution.base.metric (r*t)))
        (steadyNativeAxis h r t) x v =
      (Real.sqrt r)⁻¹ • ricciSharp
        (scaleMetric r⁻¹ (inv_pos.mpr hr) ((r17ThreeFlow h).solution.base.metric (r*t))) x v := by
  rw [← compatibleSteadyFlow_metric h r hr t]
  have hs := gradientRicciSoliton_pullbackCross (steady_three_soliton h) (r17ThreeEquiv M).symm
  exact pullbackVector_covariant_of _ (r17ThreeEquiv M) _ _
    (normalizedSolitonAxis_covariant (compatibleSteadyFlow h) hs hr t)

end Native

/-- The actual axis in the CGH charts: ∇Z = r^{-1/2}·Ric♯ for the actual source metrics. -/
theorem steady_cgh_axis_covariant (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi) (k : ℕ) (t : ℝ) :
    ∀ (y : SourceDomain Phi k) (v : TangentSpace (model 3) y),
      LeviCivita (supMetric (sourceMetric Phi hsrc htgt k t)) (steadyCGHAxis h p x Phi k t) y v =
        (Real.sqrt (metricScalarAt g (x (phi k)))⁻¹)⁻¹ •
          ricciSharp (supMetric (sourceMetric Phi hsrc htgt k t)) y v := by
  have hr : 0 < (metricScalarAt g (x (phi k)))⁻¹ := inv_pos.mpr (steady_scalar_positive h _)
  apply cghSupVector_covariant_of Phi hsrc htgt k t
  have hn := steadyNativeAxis_covariant h hr t
  rw [steadyNormalizedSeq_metric_scalar]
  simp only [inv_inv] at hn
  exact hn

end Steady
end BryantVerification.VectorTransport
