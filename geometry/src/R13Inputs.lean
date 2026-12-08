import BryantUpstreamAdapter

set_option pp.fullNames true
open scoped Manifold
namespace R13ScopeTest
variable {N : Nat} {M : Type} [TopologicalSpace M]
  [ChartedSpace (BryantVerification.UpstreamAdapter.Model N) M] (x : M)
#synth NormedAddCommGroup (TangentSpace (BryantVerification.UpstreamAdapter.model N) x)
#synth NormedSpace Real (TangentSpace (BryantVerification.UpstreamAdapter.model N) x)
end R13ScopeTest

run_cmd do
  let env ← Lean.getEnv
  let mods := env.header.modules.map (fun i => Lean.Json.str i.module.toString)
  Lean.logInfo m!"R13_MODULES={Lean.Json.arr mods}"
