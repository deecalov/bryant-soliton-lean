import BryantSymmetry.CGHAxisDecay
import BryantSymmetry.CylindricalLimits
import BryantSymmetry.SteadyCGHCompactness

noncomputable section
set_option autoImplicit false
open Bundle Manifold MeasureTheory Set Filter
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.CGHCoordinates
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open BryantVerification.Symmetry BryantVerification.Killing
open BryantVerification.UpstreamAdapter BryantVerification.VectorTransport BryantVerification.ParabolicLp
set_option maxHeartbeats 1400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  cghSupCharted cghSup_isManifold
local notation "ST" => WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))
variable {τ₀ : ℝ}
variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

theorem steady_normalization_scale_diverges (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    (hescape : Tendsto (fun n => (riemannianEDistOf g p (x n)).toReal) atTop atTop) :
    Tendsto (fun n => (metricScalarAt g (x n))⁻¹) atTop atTop := by
  apply tendsto_inv_nhdsGT_zero.comp
  exact tendsto_nhdsWithin_iff.mpr ⟨steady_scalar_tendsto_zero_of_escape h p x hescape,
    Filter.Eventually.of_forall (fun n => steady_scalar_positive h (x n))⟩

/-- The common chart and vanishing true CGH defect are obtained from original
soliton data and an escaping sequence. No L6 membership certificate is assumed. -/
theorem steady_normalized_CGH_axis_defect (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    (hescape : Tendsto (fun n => (riemannianEDistOf g p (x n)).toReal) atTop atTop) :
    ∃ (P : PointedRiemannianManifold.{u,0,0} I3) (phi : ℕ → ℕ), StrictMono phi ∧
      ∃ (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
        (R : SmoothRiemannianMetric I3 P.M) (bf : BumpFamily Phi)
        (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
        (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt),
      ∀ (τ₀ : ℝ), τ₀ < 0 → ∀ (α : P.M) (y₀ : Model 3), y₀ ∈ (extChartAt (model 3) α).target →
      ∀ (b : OrthonormalBasis (Fin 3) ℝ (EuclideanSpace ℝ (Fin 3)))
        (V : ℕ → SmoothVectorField M) (d : ℕ → ℝ),
    let U := fun k t => cghSupVector Phi k
      (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)
    let Q := fun k t => cghSupVector Phi k
      (steadyNativeSource (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)
    ∃ a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b,
      ∀ (A S : ℝ), 0 ≤ A → 0 ≤ S →
      (∀ n j z, z ∈ parabolicCylinder a.radius →
        ‖vectorFamilyEuclidean (U (co.φ (a.start+n))) (a.center n) b τ₀ y₀ j z‖ ≤ A) →
      (∀ n j z, z ∈ parabolicCylinder a.radius →
        ‖vectorFamilyEuclidean (Q (co.φ (a.start+n))) (a.center n) b τ₀ y₀ j z‖ ≤ S) →
      let D := fun n j => vectorFamilyBracketEuclidean (steadyCGHAxis h p x Phi (co.φ (a.start+n)))
        (U (co.φ (a.start+n))) (a.center n) b τ₀ y₀ j
      (∀ n j, MemLp ((parabolicCylinder (a.radius/2)).indicator (D n j)) 6 volume) ∧
      ∀ j, Tendsto (fun n => lpNorm ((parabolicCylinder (a.radius/2)).indicator (D n j)) 6 volume) atTop (𝓝 0) := by
  obtain ⟨P,phi,hphi,Phi,R,bf,hsrc,htgt,co,_hbound,_heq⟩ := steady_normalized_common_bounds h p x
  refine ⟨P,phi,hphi,Phi,R,bf,hsrc,htgt,co,fun τ₀ hτ₀ α y₀ hy₀ b V d => ?_⟩
  exact steady_cgh_axis_defect_vanishes h p x Phi R bf hsrc htgt co
    ((steady_normalization_scale_diverges h p x hescape).comp hphi.tendsto_atTop) hτ₀ α y₀ hy₀ b V d

end BryantVerification.CGHCoordinates
