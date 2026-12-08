import Lean.CoreM
import Lean.Replay

/-! Replay the actual theorem dependency closure into an empty environment
using the pinned official Lean kernel and its standard replay implementation.
This helper is separate from the mathematical library. -/

open Lean

unsafe def main : IO Unit := do
  initSearchPath (← findSysroot)
  let started ← IO.monoMsNow
  let output := (← IO.getEnv "R14_FRESH_OUTPUT").getD ".lake/r14/FRESH_PROOF_REPLAY.json"
  Lean.withImportModules #[{module := `BryantVerification.RadialOrdinaryDirectHomothety}] {} fun imported => do
    let env := imported.setExporting false
    let root := `BryantVerification.GlobalRadialChart.ordinary_rotational_solitons_direct_unique
    let mut seen : NameSet := {}
    let mut pending : Array Name := #[root]
    let mut selected : Std.HashMap Name ConstantInfo := {}
    while !pending.isEmpty do
      let n := pending.back!
      pending := pending.pop
      if seen.contains n then continue
      seen := seen.insert n
      let some info := env.find? n | throw <| IO.userError s!"Missing dependency {n}"
      selected := selected.insert n info
      for dep in info.getUsedConstantsAsSet do
        if !seen.contains dep then pending := pending.push dep
      if let .inductInfo val := info then
        for other in val.all do
          if !seen.contains other then pending := pending.push other
    IO.println s!"Replaying {selected.size} declarations into the empty kernel environment"
    let checked ← (← mkEmptyEnvironment).toKernelEnv.replay selected
    unless (checked.find? root).isSome do
      throw <| IO.userError "The target theorem was not replayed"
    let report := Json.mkObj [
      ("pass", toJson true), ("target", toJson root.toString),
      ("mode", toJson "official Lean.Kernel.Environment.replay into mkEmptyEnvironment"),
      ("scope", toJson "transitive type/value proof dependencies, including complete mutual inductive blocks"),
      ("independent_kernel_implementation", toJson false),
      ("whole_import_closure_replayed", toJson false),
      ("declarations", toJson selected.size),
      ("target_present_in_checked_environment", toJson true),
      ("elapsed_milliseconds", toJson ((← IO.monoMsNow) - started))]
    IO.FS.createDirAll ((System.FilePath.mk output).parent.getD ".")
    IO.FS.writeFile output (report.pretty ++ "\n")
    IO.println report.compress
