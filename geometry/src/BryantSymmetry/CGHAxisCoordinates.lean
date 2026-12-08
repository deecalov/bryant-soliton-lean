import BryantSymmetry.FamilyAxisCoordinates
import BryantSymmetry.SteadyCGHAxis
import BryantSymmetry.SteadyCGHWsix
import BryantSymmetry.CGHVectorEuclidean
import BryantSymmetry.CountableFieldCompactness

noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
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

theorem steady_cgh_axis_coordinates (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (V : SmoothVectorField M) (d : ℝ) (k : ℕ) (α : SourceDomain Phi k)
    (b : OrthonormalBasis (Fin 3) ℝ (EuclideanSpace ℝ (Fin 3))) (τ : ℝ) (y₀ : Model 3)
    (j : Fin 3) (z : ST)
    (hy : (shiftedRealCoordinates b τ y₀ z).2 ∈ (extChartAt (model 3) α).target) :
    let r := (metricScalarAt g (x (phi k)))⁻¹
    let U := fun t => cghSupVector Phi k (steadyNativeVector (M := M) h r d V t)
    vectorFamilyBracketEuclidean (steadyCGHAxis h p x Phi k) U α b τ y₀ j z =
      -(Real.sqrt r)⁻¹ • rawHeatTime (vectorFamilyEuclidean U α b τ y₀ j) z := by
  dsimp only
  let r := (metricScalarAt g (x (phi k)))⁻¹
  have hr : 0 < r := inv_pos.mpr (steady_scalar_positive h _)
  have hu := cghSupVector_family_smooth Phi k _ (steadyNativeVector_family_smooth (M := M) h r d V)
  apply vectorFamilyBracketEuclidean_eq _ _ hu _ _ _ α b τ y₀ j z hy
  · intro t w
    let : NormedAddCommGroup (TangentSpace I3 (Phi.map k (w : P.M))) :=
      inferInstanceAs (NormedAddCommGroup (EuclideanSpace ℝ (Fin 3)))
    let : NormedSpace ℝ (TangentSpace I3 (Phi.map k (w : P.M))) :=
      inferInstanceAs (NormedSpace ℝ (EuclideanSpace ℝ (Fin 3)))
    let : NormedAddCommGroup (TangentSpace (model 3) w) := inferInstanceAs (NormedAddCommGroup (Model 3))
    let : NormedSpace ℝ (TangentSpace (model 3) w) := inferInstanceAs (NormedSpace ℝ (Model 3))
    exact (cghSupVector_hasDerivAt Phi k _ w t _
      (steadyNativeVector_heat_family (M := M) h V r hr d t (Phi.map k (w : P.M)))).differentiableAt
  · intro t w
    exact steady_cgh_axis_bracket h p x Phi V d k t w

end BryantVerification.CGHCoordinates
