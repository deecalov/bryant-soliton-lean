import BryantKappa

open scoped Manifold
namespace R16ImportScope
variable {N : Nat} {M : Type*} [TopologicalSpace M]
  [ChartedSpace (BryantVerification.UpstreamAdapter.Model N) M] (x : M)
#synth NormedAddCommGroup (TangentSpace (BryantVerification.UpstreamAdapter.model N) x)
#synth NormedSpace Real (TangentSpace (BryantVerification.UpstreamAdapter.model N) x)
end R16ImportScope
