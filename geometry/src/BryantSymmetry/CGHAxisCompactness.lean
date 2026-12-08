import BryantSymmetry.CGHAxisBounds
import BryantSymmetry.SteadyAxisAsField
import BryantSymmetry.CoordinateMetricEnergy
import BryantSymmetry.SteadyCGHCompactness
import BryantSymmetry.CGHVectorEuclidean

noncomputable section
set_option autoImplicit false
open Bundle Manifold Filter
open scoped Manifold ContDiff
universe u
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open BryantVerification.ParabolicLp BryantVerification.Killing
open BryantVerification.CGHCoordinates BryantVerification.UpstreamAdapter BryantVerification.Symmetry
set_option maxHeartbeats 1200000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold
variable {τ₀ : ℝ}
variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}


local notation "ST" => WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))

theorem cghSupVector_zero
    {X : PointedFlowSeq.{u,0,0} (I := I3)} {P : PointedRiemannianManifold.{u,0,0} I3}
    {phi : ℕ → ℕ} (Phi : PointedCGHMaps X P phi) (k : ℕ) :
    cghSupVector Phi k (0 : VectorSection I3 (X.term (phi k)).M)=0 := by
  ext y
  rw [cghSupVector_apply]
  simp

/-- Actual axis compactness with no assumed field or source C0 certificate. -/
theorem steady_cgh_axis_countable_compactness (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (R : SmoothRiemannianMetric I3 P.M) (bf : BumpFamily Phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)
    (hτ₀ : τ₀ < 0) (α : P.M) (y₀ : Model 3) (hy₀ : y₀ ∈ (extChartAt (model 3) α).target)
    (b : OrthonormalBasis (Fin 3) ℝ (EuclideanSpace ℝ (Fin 3))) :
    ∃ a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b,
      ∀ K : ℕ → Set ST, (∀ j, IsCompact (K j)) →
      (∀ j, K j ⊆ parabolicCylinder (a.radius/2)) →
      ∃ σ : ℕ → ℕ, StrictMono σ ∧ ∀ j, ∃ v : K j → (Fin 3 → ℂ), Continuous v ∧
        TendstoUniformly (fun n (z : K j) k =>
          vectorFamilyEuclidean (steadyCGHAxis h p x Phi (co.φ (a.start+σ n)))
            (a.center (σ n)) b τ₀ y₀ k z) v atTop := by
  obtain ⟨C,hC,hbound⟩ := steady_cgh_axis_common_C0 h p x Phi R bf hsrc htgt co
  obtain ⟨a,hcomp⟩ := steady_cgh_family_countable_compactness h p x Phi R bf hsrc htgt co
    hτ₀ α y₀ hy₀ b (fun _ => potentialGradientSection g f) (fun _ => 1)
  refine ⟨a,?_⟩
  intro K hK hKR
  have hval : ∀ n j z, z ∈ parabolicCylinder a.radius →
      ‖vectorFamilyEuclidean (fun t => cghSupVector Phi (co.φ (a.start+n))
        (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹)
          1 (potentialGradientSection g f) t)) (a.center n) b τ₀ y₀ j z‖ ≤ Real.sqrt (9*a.A*C) := by
    intro n j z hz
    have hh := hbound τ₀ α y₀ b a n j z hz
    change ‖vectorFamilyEuclidean (fun t => cghSupVector Phi (co.φ (a.start+n))
      (steadyNativeAxis (M := M) h _ t)) _ _ _ _ _ _‖ ≤ _ at hh
    simpa only [steadyNativeAxis_eq_vector] using hh
  have hsource : ∀ n j z, z ∈ parabolicCylinder a.radius →
      ‖vectorFamilyEuclidean (fun t => cghSupVector Phi (co.φ (a.start+n))
        (steadyNativeSource (M := M) h ((metricScalarAt g (x (phi (co.φ (a.start+n)))) )⁻¹)
          1 (potentialGradientSection g f) t)) (a.center n) b τ₀ y₀ j z‖ ≤ 0 := by
    intro n j z _
    simp only [steadyNativeAxis_source_zero,cghSupVector_zero,vectorFamilyEuclidean,
      complexCoordinateLift,localVectorCoordinates,Function.comp_apply]
    simp [DifferentialGeometry.Geometry.Connection.chartESectionRepr]
  have hc := hcomp (Real.sqrt (9*a.A*C)) 0 (Real.sqrt_nonneg _) le_rfl
    hval hsource K hK hKR
  have haxis (k : ℕ) : steadyCGHAxis h p x Phi k =
      (fun t => cghSupVector Phi k (steadyNativeVector (M := M) h
        ((metricScalarAt g (x (phi k)))⁻¹) 1 (potentialGradientSection g f) t)) := by
    funext t
    unfold steadyCGHAxis
    rw [steadyNativeAxis_eq_vector]
  simp_rw [← haxis] at hc
  exact hc

end BryantVerification.VectorTransport
