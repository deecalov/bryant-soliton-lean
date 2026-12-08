import Lake
open Lake DSL

package bryant_geometry where
  version := v!"0.1.0"

require mathlib from git "https://github.com/leanprover-community/mathlib4" @ "0df444a360eaa60ab8c11dca51a86af692955474"
require DifferentialGeometry from git "https://github.com/qinz1yang/differential-geometry.git" @ "7a48598d35109aa99d1cc678e2724c213cdf4ff3"

@[default_target]
lean_lib BryantGeometry where
  srcDir := "src"
  roots := #[`BryantWorkspace]
  globs := #[
    .one `BryantWorkspace,
    .submodules `BryantEternalFlow,
    .submodules `BryantKappa,
    .submodules `BryantSymmetry,
    .submodules `BryantUpstreamAdapter,
    .submodules `BryantVerification,
    .one `BryantEternalFlow,
    .one `BryantKappa,
    .one `BryantSymmetry,
    .one `BryantUpstreamAdapter,
    .one `R13Contracts,
    .one `R13Inputs,
    .one `R15Contracts,
    .one `R15Inputs,
    .one `R15Scope,
    .one `R16Contracts,
    .one `R16Inputs,
    .one `R16Scope,
    .one `R17Contracts,
    .one `R17Inputs,
    .one `R17Scope,
    .one `R18Contracts,
    .one `R18Inputs,
    .one `R18Scope,
    .one `R19Contracts,
    .one `R19Inputs,
    .one `R19Scope,
    .one `R20Contracts,
    .one `R20Inputs,
    .one `R20Scope,
    .one `R21Contracts,
    .one `R21Inputs,
    .one `R21Scope,
    .one `R22Contracts,
    .one `R22Inputs,
    .one `R22Scope,
    .one `R23Contracts,
    .one `R23Inputs,
    .one `R23Scope]
