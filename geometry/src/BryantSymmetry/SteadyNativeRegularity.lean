import BryantSymmetry.SteadyCGHFields
import BryantSymmetry.FixedVectorFamilySmooth

noncomputable section
set_option autoImplicit false
open Bundle Manifold
open scoped Manifold ContDiff
namespace BryantVerification.VectorTransport
open DifferentialGeometry
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

theorem steadyNativeVector_family_smooth (h : SteadyNoncollapsed3 g f κ)
    (r d : ℝ) (V : SmoothVectorField M) :
    ContMDiff (𝓘(ℝ).prod I3) I3.tangent ∞
      (fun p : ℝ × M => (⟨p.2,steadyNativeVector h r d V p.1 p.2⟩ : TangentBundle I3 M)) :=
  fixed_pullbackVector_family_smooth (r17ThreeEquiv M) _ (normalizedSolitonVector_family_smooth _ V r d)

theorem steadyNativeSource_family_smooth (h : SteadyNoncollapsed3 g f κ)
    (r d : ℝ) (V : SmoothVectorField M) :
    ContMDiff (𝓘(ℝ).prod I3) I3.tangent ∞
      (fun p : ℝ × M => (⟨p.2,steadyNativeSource h r d V p.1 p.2⟩ : TangentBundle I3 M)) :=
  fixed_pullbackVector_family_smooth (r17ThreeEquiv M) _ (normalizedSolitonSource_family_smooth _ V r d)

end BryantVerification.VectorTransport
