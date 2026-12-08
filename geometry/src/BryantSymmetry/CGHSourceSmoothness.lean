import BryantSymmetry.CGHCoefficientCompatibility
import BryantSymmetry.GeometricCoefficientSmoothness

noncomputable section
set_option autoImplicit false
open Bundle Manifold Set
open scoped Manifold ContDiff
universe u
namespace BryantVerification.CGHCoordinates
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open BryantVerification.UpstreamAdapter
set_option maxHeartbeats 600000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  cghSupCharted cghSup_isManifold
variable {X : PointedFlowSeq.{u,0,0} (I := I3)} {P : PointedRiemannianManifold.{u,0,0} I3}
  {phi : ℕ → ℕ} (Phi : PointedCGHMaps X P phi)
  (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)

theorem cgh_source_metric_smooth (k : ℕ) :
    MetricFamilySmoothOn X.D (fun t => supMetric (sourceMetric Phi hsrc htgt k t)) := by
  let _ := sourceDomSigmaOf Phi k (hsrc k)
  exact supMetric_smooth _ (isSolutionOn_sourceFlow Phi k (hsrc k) (htgt k)).smoothMetric

theorem metric_smooth_gram_joint {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
    [IsManifold (model 3) ∞ M] (g : ℝ → SmoothRiemannianMetric (model 3) M)
    {D : RealTimeInterval} (hg : MetricFamilySmoothOn D g) (α : M) :
    chartGramFamilyJointSmoothOn g α D.regular := by
  intro i j t y ht hy
  exact (hg.chartGramOnE_contDiffOn Subset.rfl α i j (t,y) ⟨ht,hy⟩).contDiffAt
    (prod_mem_nhds (D.regular_isOpen.mem_nhds ht) (isOpen_interior.mem_nhds hy))

end BryantVerification.CGHCoordinates
