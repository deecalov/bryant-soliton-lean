import BryantSymmetry.CGHBracketTransport
import BryantSymmetry.SolitonAncientAxis
import BryantSymmetry.SteadyNativeRegularity
import BryantSymmetry.CGHModelConvergence
import BryantSymmetry.VectorFamilyEuclideanPDE

noncomputable section
set_option autoImplicit false
open Bundle Manifold Set
open scoped Manifold ContDiff
universe u
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.CGHCoordinates
open BryantVerification.ParabolicLp BryantVerification.Killing BryantVerification.EternalFlow
set_option maxHeartbeats 300000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold
variable {X : PointedFlowSeq.{u,0,0} (I := I3)} {P : PointedRiemannianManifold.{u,0,0} I3}
  {phi : ℕ → ℕ} (Phi : PointedCGHMaps X P phi)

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

def steadyNativeAxis (h : SteadyNoncollapsed3 g f κ) (r t : ℝ) : VectorSection I3 M :=
  pullbackVector (r17ThreeEquiv M) (normalizedSolitonAxis (compatibleSteadyFlow h) r t)

theorem steadyNativeVector_axis_bracket (h : SteadyNoncollapsed3 g f κ)
    (V : SmoothVectorField M) {r : ℝ} (hr : 0 < r) (d t : ℝ) (x : M) :
    VectorField.mlieBracket I3 (steadyNativeAxis h r t) (steadyNativeVector h r d V t) x =
      -(Real.sqrt r)⁻¹ • deriv (fun s => steadyNativeVector h r d V s x) t := by
  let : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩
  have hs := gradientRicciSoliton_pullbackCross (steady_three_soliton h) (r17ThreeEquiv M).symm
  exact pullbackVector_bracket_time (r17ThreeEquiv M)
    (normalizedSolitonAxis (compatibleSteadyFlow h) r)
    (normalizedSolitonVector (compatibleSteadyFlow h) r d V) x t _
    (normalizedSolitonVector_hasDerivAt_all_time (compatibleSteadyFlow h) hs V hr d x t).differentiableAt
    (normalizedSolitonVector_axis_bracket_all_time (compatibleSteadyFlow h) V hr d x t)

end Native

def steadyCGHAxis (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi) (k : ℕ) (t : ℝ) :
    SmoothVectorField (SourceDomain Phi k) :=
  cghSupVector Phi k (steadyNativeAxis (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) t)

/-- The actual axial commutator in exactly the CGH maps used for the PDE and W6 estimate. -/
theorem steady_cgh_axis_bracket (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (V : SmoothVectorField M) (d : ℝ) (k : ℕ) (t : ℝ) (z : SourceDomain Phi k) :
    let r := (metricScalarAt g (x (phi k)))⁻¹
    let U := fun s => cghSupVector Phi k (steadyNativeVector (M := M) h r d V s)
    VectorField.mlieBracket (model 3) (steadyCGHAxis h p x Phi k t) (U t) z =
      -(Real.sqrt r)⁻¹ • deriv (fun s => U s z) t := by
  dsimp only
  let r := (metricScalarAt g (x (phi k)))⁻¹
  have hr : 0 < r := inv_pos.mpr (steady_scalar_positive h _)
  let : NormedAddCommGroup (TangentSpace I3 (Phi.map k (z : P.M))) :=
    inferInstanceAs (NormedAddCommGroup (EuclideanSpace ℝ (Fin 3)))
  let : NormedSpace ℝ (TangentSpace I3 (Phi.map k (z : P.M))) :=
    inferInstanceAs (NormedSpace ℝ (EuclideanSpace ℝ (Fin 3)))

  apply cghSupVector_bracket_time Phi k (steadyNativeAxis (M := M) h r) (steadyNativeVector (M := M) h r d V) z t _
  · exact (steadyNativeVector_heat_family (M := M) h V r hr d t (Phi.map k (z : P.M))).differentiableAt
  · exact steadyNativeVector_axis_bracket h V hr d t _

end Steady
end BryantVerification.VectorTransport
