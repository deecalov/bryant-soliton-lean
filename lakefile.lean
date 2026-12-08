import Lake
open Lake DSL

package «bryant_lean_verification» where
  version := v!"0.1.0"

require mathlib from git "https://github.com/leanprover-community/mathlib4" @ "de5ce8a9a66a4aa68a9bdbb35b63a06d34d9ca11"

@[default_target]
lean_lib «BryantVerification» where
  roots := #[`BryantVerification]

lean_lib FrozenAtlasChecks where
  srcDir := ".lake/frozen-atlas-checks"
  moreLeanArgs := #["--trust=0", "-s", "262144"]

lean_exe «bryant_verify» where
  root := `Main
