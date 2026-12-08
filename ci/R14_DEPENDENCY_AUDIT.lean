import BryantVerification.RadialOrdinaryDirectHomothety
import Lean.Util.FoldConsts
import Lean.Util.CollectAxioms

open Lean Elab Command

set_option maxRecDepth 100000
set_option maxHeartbeats 0

run_cmd do
  let env := (← getEnv).setExporting false
  let root := `BryantVerification.GlobalRadialChart.ordinary_rotational_solitons_direct_unique
  let mut seen : NameSet := {}
  let mut pending : Array Name := #[root]
  let mut modules : NameSet := {}
  let mut missing : Array Name := #[]
  while !pending.isEmpty do
    let n := pending.back!
    pending := pending.pop
    if seen.contains n then continue
    seen := seen.insert n
    let some info := env.find? n | missing := missing.push n; continue
    if let some idx := env.getModuleIdxFor? n then
      modules := modules.insert env.header.moduleNames[idx.toNat]!
    for dep in info.getUsedConstantsAsSet do
      if !seen.contains dep then pending := pending.push dep
  let deps := seen.toArray.map (fun n => Json.str n.toString)
  let mods := modules.toArray.map (fun n => Json.str n.toString)
  let axioms ← collectAxioms root
  let report := Json.mkObj [
    ("root", toJson root.toString), ("declaration_count", toJson seen.size),
    ("dependencies", Json.arr deps), ("modules", Json.arr mods),
    ("missing", toJson (missing.map Name.toString)),
    ("axioms", toJson (axioms.map Name.toString))]
  let output ← liftIO <| IO.getEnv "R14_DEPENDENCY_OUTPUT"
  let output := output.getD ".lake/r14/DEPENDENCY_AUDIT.json"
  liftIO <| IO.FS.createDirAll ((System.FilePath.mk output).parent.getD ".")
  liftIO <| IO.FS.writeFile output (report.pretty ++ "\n")

#print axioms BryantVerification.GlobalRadialChart.ordinary_rotational_solitons_direct_unique
