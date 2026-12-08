import BryantSymmetry.CGHAxisCoordinates
import BryantSymmetry.LocalVectorLp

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
variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

/-- Genuine L6 membership and exact defect norm in the SAME CGH charts as the actual PDE. -/
theorem steady_cgh_axis_Lsix (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (V : SmoothVectorField M) (d : ℝ) (k : ℕ) (α : SourceDomain Phi k)
    (b : OrthonormalBasis (Fin 3) ℝ (EuclideanSpace ℝ (Fin 3))) (τ : ℝ) (y₀ : Model 3)
    {R s : ℝ} (hR : 0 ≤ R) (hRs : R < s)
    (hy : ∀ z ∈ parabolicCylinder s,
      (shiftedRealCoordinates b τ y₀ z).2 ∈ (extChartAt (model 3) α).target) (j : Fin 3) :
    let r := (metricScalarAt g (x (phi k)))⁻¹
    let U := fun t => cghSupVector Phi k (steadyNativeVector (M := M) h r d V t)
    let D := vectorFamilyBracketEuclidean (steadyCGHAxis h p x Phi k) U α b τ y₀ j
    let q := rawHeatTime (vectorFamilyEuclidean U α b τ y₀ j)
    MemLp ((parabolicCylinder R).indicator D) 6 volume ∧
      lpNorm ((parabolicCylinder R).indicator D) 6 volume =
        (Real.sqrt r)⁻¹ * lpNorm ((parabolicCylinder R).indicator q) 6 volume := by
  dsimp only
  let r := (metricScalarAt g (x (phi k)))⁻¹
  let U := fun t => cghSupVector Phi k (steadyNativeVector (M := M) h r d V t)
  have hU := cghSupVector_family_smooth Phi k _ (steadyNativeVector_family_smooth (M := M) h r d V)
  have hu := vectorFamilyEuclidean_smoothOn U hU α b τ y₀ (parabolicCylinder s) hy j
  have hq := (local_smooth_memLp hR hRs (vectorFamilyEuclidean U α b τ y₀ j) hu).2.1
  apply restricted_scaled_Lsix (parabolicCylinder R) (inv_nonneg.mpr (Real.sqrt_nonneg r)) _ hq
  intro z hz
  exact steady_cgh_axis_coordinates h p x Phi V d k α b τ y₀ j z
    (hy z (parabolicCylinder_mono hR hRs.le hz))

end BryantVerification.CGHCoordinates
