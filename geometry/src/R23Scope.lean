import BryantSymmetry.CylindricalAsymptotics
open scoped Manifold
namespace R23ImportScope
variable {M : Type*} [TopologicalSpace M]
  [ChartedSpace (BryantVerification.UpstreamAdapter.Model 3) M] (x : M)
#synth NormedAddCommGroup (TangentSpace (BryantVerification.UpstreamAdapter.model 3) x)
#synth NormedSpace Real (TangentSpace (BryantVerification.UpstreamAdapter.model 3) x)
end R23ImportScope
